package com.neosenth.vihi

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Rect
import android.hardware.camera2.CameraCaptureSession
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.hardware.camera2.CameraMetadata
import android.hardware.camera2.CaptureRequest
import android.hardware.camera2.CaptureResult
import android.hardware.camera2.TotalCaptureResult
import android.os.Handler
import android.os.Looper
import android.util.Size
import android.view.View
import androidx.camera.camera2.interop.Camera2Interop
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.video.FallbackStrategy
import androidx.camera.video.FileOutputOptions
import androidx.camera.video.Quality
import androidx.camera.video.QualitySelector
import androidx.camera.video.Recorder
import androidx.camera.video.Recording
import androidx.camera.video.VideoCapture
import androidx.camera.video.VideoRecordEvent
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.Face
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetector
import com.google.mlkit.vision.face.FaceDetectorOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import io.flutter.plugin.platform.PlatformViewRegistry
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

class SelfieCapturePlugin(
  private val activity: FlutterActivity,
  messenger: BinaryMessenger,
  registry: PlatformViewRegistry
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
  private val mainHandler = Handler(Looper.getMainLooper())
  private val views = mutableMapOf<Int, SelfieCaptureView>()
  @Volatile private var eventSink: EventChannel.EventSink? = null

  init {
    registry.registerViewFactory(
      SelfieCaptureViewType,
      object : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
        override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
          return SelfieCaptureView(
            context = context,
            activity = activity,
            viewId = viewId,
            emit = ::emit
          ).also { views[viewId] = it }
        }
      }
    )
    MethodChannel(messenger, MethodChannelName).setMethodCallHandler(this)
    EventChannel(messenger, EventChannelName).setStreamHandler(this)
  }

  override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
    eventSink = events
  }

  override fun onCancel(arguments: Any?) {
    eventSink = null
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    val viewId = call.argument<Int>("viewId")
    val view = viewId?.let { views[it] }
    if (viewId == null || view == null) {
      result.error("SELFIE_VIEW_MISSING", "Selfie preview is not ready.", null)
      return
    }
    when (call.method) {
      "initialize" -> view.initialize(result)
      "startPreview" -> view.startPreview(result)
      "startPrecheck" -> view.startPrecheck(result)
      "startRecording" -> {
        val seconds = call.argument<Int>("durationSeconds") ?: 10
        view.startRecording(seconds.coerceIn(3, 15), result)
      }
      "stopRecording" -> view.stopRecording(result)
      "dispose" -> {
        view.dispose()
        views.remove(viewId)
        result.success(emptyMap<String, Any?>())
      }
      else -> result.notImplemented()
    }
  }

  fun shutdown() {
    views.values.forEach { it.dispose() }
    views.clear()
  }

  private fun emit(event: Map<String, Any?>) {
    mainHandler.post {
      eventSink?.success(event)
    }
  }

  private companion object {
    const val SelfieCaptureViewType = "com.neosenth.vihi/selfie_capture_preview"
    const val MethodChannelName = "com.neosenth.vihi/selfie_capture"
    const val EventChannelName = "com.neosenth.vihi/selfie_capture_events"
  }
}

private class SelfieCaptureView(
  context: Context,
  private val activity: FlutterActivity,
  private val viewId: Int,
  private val emit: (Map<String, Any?>) -> Unit
) : PlatformView {
  private val appContext = context.applicationContext
  private val previewView = PreviewView(context).apply {
    scaleType = PreviewView.ScaleType.FILL_CENTER
    implementationMode = PreviewView.ImplementationMode.COMPATIBLE
  }
  private val mainExecutor = ContextCompat.getMainExecutor(context)
  private val analysisExecutor: ExecutorService = Executors.newSingleThreadExecutor()
  private val mainHandler = Handler(Looper.getMainLooper())
  private val detector: FaceDetector = FaceDetection.getClient(
    FaceDetectorOptions.Builder()
      .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
      .setClassificationMode(FaceDetectorOptions.CLASSIFICATION_MODE_ALL)
      .enableTracking()
      .setMinFaceSize(0.10f)
      .build()
  )
  private val processingFrame = AtomicBoolean(false)
  private var cameraProvider: ProcessCameraProvider? = null
  private var activeRecording: Recording? = null
  private var imageCapture: ImageCapture? = null
  private var videoCapture: VideoCapture<Recorder>? = null
  private var selectedProfile: CaptureQualityProfile = CaptureQualityProfile.Preferred
  private var captureMode: CaptureMode = CaptureMode.Unsupported
  private var detectorProvider: DetectorProvider = DetectorProvider.None
  private var fallbackReason: String? = null
  private var phase: String = "idle"
  private var phaseStartedAtMs: Long = System.currentTimeMillis()
  private var lastAnalysisAtMs: Long = 0
  private var lastMlkitCompletedAtMs: Long = 0
  private var consecutiveMlkitFailures = 0
  private var precheckFallbackRunnable: Runnable? = null
  private var camera2FaceDetectMode: Int? = null
  private var camera2ActiveArray: Rect? = null
  private var lastNativeFaceStatsAtMs: Long = 0
  private var recordingStartedAtUnix: Long = 0
  private var recordingToken: Long = 0
  private var stillPath: String = ""
  private var recordingFinalized = false

  override fun getView(): View = previewView

  override fun dispose() {
    cancelMlkitPrecheckFallback()
    recordingToken++
    phase = "idle"
    detectorProvider = DetectorProvider.None
    try {
      activeRecording?.stop()
    } catch (_: Exception) {
    }
    activeRecording = null
    try {
      cameraProvider?.unbindAll()
    } catch (_: Exception) {
    }
    detector.close()
    analysisExecutor.shutdown()
  }

  fun initialize(result: MethodChannel.Result) {
    val lifecycleOwner = activity as? LifecycleOwner
    if (lifecycleOwner == null) {
      result.error("SELFIE_LIFECYCLE_MISSING", "Camera lifecycle is unavailable.", null)
      return
    }
    val providerFuture = ProcessCameraProvider.getInstance(appContext)
    providerFuture.addListener({
      try {
        cameraProvider = providerFuture.get()
        probeCapabilities(lifecycleOwner)
        emitCapability("capability")
        result.success(capabilityMap())
      } catch (error: Exception) {
        captureMode = CaptureMode.Unsupported
        fallbackReason = error.message ?: "Camera capability check failed."
        emitCapability("capability")
        result.success(capabilityMap())
      }
    }, mainExecutor)
  }

  fun startPreview(result: MethodChannel.Result) {
    if (cameraProvider == null) {
      result.error("SELFIE_CAMERA_NOT_READY", "Selfie camera is not initialized.", null)
      return
    }
    result.success(emptyMap<String, Any?>())
  }

  fun startPrecheck(result: MethodChannel.Result) {
    val lifecycleOwner = activity as? LifecycleOwner
    val provider = cameraProvider
    if (lifecycleOwner == null || provider == null) {
      result.error("SELFIE_CAMERA_NOT_READY", "Selfie camera is not initialized.", null)
      return
    }
    try {
      phase = "precheck"
      phaseStartedAtMs = System.currentTimeMillis()
      lastAnalysisAtMs = 0
      lastMlkitCompletedAtMs = 0
      consecutiveMlkitFailures = 0
      bindPrecheck(lifecycleOwner, provider)
      emitCapability("captureModeChanged")
      if (detectorProvider == DetectorProvider.Mlkit) {
        scheduleMlkitPrecheckFallback()
      } else {
        cancelMlkitPrecheckFallback()
      }
      result.success(emptyMap<String, Any?>())
    } catch (error: Exception) {
      result.error("SELFIE_PRECHECK_FAILED", error.message ?: "Could not start precheck.", null)
    }
  }

  fun startRecording(durationSeconds: Int, result: MethodChannel.Result) {
    val imageCapture = imageCapture
    if (imageCapture == null) {
      result.error("SELFIE_PRECHECK_REQUIRED", "Start precheck before recording.", null)
      return
    }
    stillPath = ""
    val photoFile = File(appContext.cacheDir, "selfie_native_${System.currentTimeMillis()}.jpg")
    val outputOptions = ImageCapture.OutputFileOptions.Builder(photoFile).build()
    imageCapture.takePicture(
      outputOptions,
      mainExecutor,
      object : ImageCapture.OnImageSavedCallback {
        override fun onImageSaved(outputFileResults: ImageCapture.OutputFileResults) {
          stillPath = photoFile.absolutePath
          startVideoAfterStill(durationSeconds, result)
        }

        override fun onError(exception: ImageCaptureException) {
          result.error(
            "SELFIE_STILL_FAILED",
            exception.message ?: "Could not capture selfie photo.",
            null
          )
        }
      }
    )
  }

  fun stopRecording(result: MethodChannel.Result) {
    try {
      activeRecording?.stop()
    } catch (_: Exception) {
    }
    result.success(emptyMap<String, Any?>())
  }

  private fun probeCapabilities(lifecycleOwner: LifecycleOwner) {
    val provider = cameraProvider ?: return
    captureMode = CaptureMode.Unsupported
    detectorProvider = DetectorProvider.None
    fallbackReason = null
    refreshCamera2FaceStatsSupport()
    for (profile in CaptureQualityProfile.All) {
      try {
        selectedProfile = profile
        detectorProvider = DetectorProvider.Mlkit
        val preview = buildPreview()
        val analysis = buildAnalysis(profile, "probe")
        val video = buildVideoCapture(profile)
        provider.unbindAll()
        provider.bindToLifecycle(
          lifecycleOwner,
          CameraSelector.DEFAULT_FRONT_CAMERA,
          preview,
          video,
          analysis
        )
        provider.unbindAll()
        captureMode = CaptureMode.ParallelMlkit
        fallbackReason = null
        return
      } catch (error: Exception) {
        detectorProvider = DetectorProvider.None
        fallbackReason = error.message ?: "Parallel camera binding failed."
        try {
          provider.unbindAll()
        } catch (_: Exception) {
        }
      }
    }

    for (profile in CaptureQualityProfile.All) {
      try {
        selectedProfile = profile
        detectorProvider = DetectorProvider.Mlkit
        val preview = buildPreview()
        val analysis = buildAnalysis(profile, "probe")
        val capture = ImageCapture.Builder()
          .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
          .build()
        provider.unbindAll()
        provider.bindToLifecycle(
          lifecycleOwner,
          CameraSelector.DEFAULT_FRONT_CAMERA,
          preview,
          capture,
          analysis
        )
        provider.unbindAll()
        val videoPreview = buildPreview()
        val video = buildVideoCapture(profile)
        provider.bindToLifecycle(
          lifecycleOwner,
          CameraSelector.DEFAULT_FRONT_CAMERA,
          videoPreview,
          video
        )
        provider.unbindAll()
        captureMode = CaptureMode.PrecheckOnlyBackendValidation
        fallbackReason = "Parallel ML Kit recording analysis is not supported on this device."
        return
      } catch (error: Exception) {
        detectorProvider = DetectorProvider.None
        fallbackReason = error.message ?: "ML Kit precheck binding failed."
        try {
          provider.unbindAll()
        } catch (_: Exception) {
        }
      }
    }

    if (camera2FaceDetectMode != null) {
      for (profile in CaptureQualityProfile.All) {
        try {
          selectedProfile = profile
          detectorProvider = DetectorProvider.AndroidCamera2FaceStats
          val preview = buildNativeFaceStatsPreview(profile, "probe", emitTelemetry = false)
          val capture = ImageCapture.Builder()
            .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
            .build()
          provider.unbindAll()
          provider.bindToLifecycle(
            lifecycleOwner,
            CameraSelector.DEFAULT_FRONT_CAMERA,
            preview,
            capture
          )
          provider.unbindAll()
          val videoPreview = buildPreview()
          val video = buildVideoCapture(profile)
          provider.bindToLifecycle(
            lifecycleOwner,
            CameraSelector.DEFAULT_FRONT_CAMERA,
            videoPreview,
            video
          )
          provider.unbindAll()
          captureMode = CaptureMode.PrecheckOnlyBackendValidation
          fallbackReason = fallbackReason ?: "ML Kit face detection is not supported on this device."
          return
        } catch (error: Exception) {
          detectorProvider = DetectorProvider.None
          fallbackReason = error.message ?: "Native face precheck binding failed."
          try {
            provider.unbindAll()
          } catch (_: Exception) {
          }
        }
      }
    }

    captureMode = CaptureMode.Unsupported
    detectorProvider = DetectorProvider.None
  }

  private fun bindPrecheck(lifecycleOwner: LifecycleOwner, provider: ProcessCameraProvider) {
    if (detectorProvider == DetectorProvider.AndroidCamera2FaceStats) {
      bindNativeFaceStatsPrecheck(lifecycleOwner, provider)
      return
    }
    try {
      detectorProvider = DetectorProvider.Mlkit
      bindMlkitPrecheck(lifecycleOwner, provider)
    } catch (mlkitError: Exception) {
      if (camera2FaceDetectMode == null) throw mlkitError
      captureMode = CaptureMode.PrecheckOnlyBackendValidation
      detectorProvider = DetectorProvider.AndroidCamera2FaceStats
      fallbackReason = mlkitError.message ?: "ML Kit precheck failed; using native face framing."
      bindNativeFaceStatsPrecheck(lifecycleOwner, provider)
    }
  }

  private fun bindMlkitPrecheck(lifecycleOwner: LifecycleOwner, provider: ProcessCameraProvider) {
    val preview = buildPreview()
    val analysis = buildAnalysis(selectedProfile, "precheck")
    val capture = ImageCapture.Builder()
      .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
      .build()
    provider.unbindAll()
    provider.bindToLifecycle(
      lifecycleOwner,
      CameraSelector.DEFAULT_FRONT_CAMERA,
      preview,
      capture,
      analysis
    )
    imageCapture = capture
    videoCapture = null
  }

  private fun bindNativeFaceStatsPrecheck(
    lifecycleOwner: LifecycleOwner,
    provider: ProcessCameraProvider
  ) {
    val preview = buildNativeFaceStatsPreview(selectedProfile, "precheck")
    val capture = ImageCapture.Builder()
      .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
      .build()
    provider.unbindAll()
    provider.bindToLifecycle(
      lifecycleOwner,
      CameraSelector.DEFAULT_FRONT_CAMERA,
      preview,
      capture
    )
    imageCapture = capture
    videoCapture = null
  }

  private fun refreshCamera2FaceStatsSupport(): Boolean {
    camera2FaceDetectMode = null
    camera2ActiveArray = null
    val cameraManager = appContext.getSystemService(Context.CAMERA_SERVICE) as? CameraManager
      ?: return false
    return try {
      for (cameraId in cameraManager.cameraIdList) {
        val characteristics = cameraManager.getCameraCharacteristics(cameraId)
        val lensFacing = characteristics.get(CameraCharacteristics.LENS_FACING)
        if (lensFacing != CameraCharacteristics.LENS_FACING_FRONT) continue
        val modes = characteristics.get(
          CameraCharacteristics.STATISTICS_INFO_AVAILABLE_FACE_DETECT_MODES
        ) ?: continue
        val preferredMode = when {
          modes.contains(CameraMetadata.STATISTICS_FACE_DETECT_MODE_SIMPLE) ->
            CameraMetadata.STATISTICS_FACE_DETECT_MODE_SIMPLE
          modes.contains(CameraMetadata.STATISTICS_FACE_DETECT_MODE_FULL) ->
            CameraMetadata.STATISTICS_FACE_DETECT_MODE_FULL
          else -> null
        }
        if (preferredMode != null) {
          camera2FaceDetectMode = preferredMode
          camera2ActiveArray = characteristics.get(
            CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE
          )
          return true
        }
      }
      false
    } catch (_: Exception) {
      camera2FaceDetectMode = null
      camera2ActiveArray = null
      false
    }
  }

  @SuppressLint("MissingPermission")
  private fun startVideoAfterStill(durationSeconds: Int, result: MethodChannel.Result) {
    val lifecycleOwner = activity as? LifecycleOwner
    val provider = cameraProvider
    if (lifecycleOwner == null || provider == null) {
      result.error("SELFIE_CAMERA_NOT_READY", "Selfie camera is not initialized.", null)
      return
    }
    try {
      val video = bindRecording(lifecycleOwner, provider)
      val videoFile = File(appContext.cacheDir, "selfie_native_${System.currentTimeMillis()}.mp4")
      val fileOptions = FileOutputOptions.Builder(videoFile).build()
      val token = ++recordingToken
      recordingFinalized = false
      phase = "recording"
      phaseStartedAtMs = System.currentTimeMillis()
      recordingStartedAtUnix = System.currentTimeMillis() / 1000
      val recording = video.output
        .prepareRecording(appContext, fileOptions)
        .start(mainExecutor) { event ->
          when (event) {
            is VideoRecordEvent.Start -> {
              if (token != recordingToken) return@start
              emit(
                mapOf(
                  "type" to "recordingStarted",
                  "viewId" to viewId
                )
              )
            }
            is VideoRecordEvent.Finalize -> {
              if (token != recordingToken) return@start
              if (recordingFinalized) return@start
              recordingFinalized = true
              activeRecording = null
              val error = event.error
              if (error == VideoRecordEvent.Finalize.ERROR_NONE) {
                emit(
                  capabilityMap().plus(
                    mapOf(
                      "type" to "recordingCompleted",
                      "viewId" to viewId,
                      "videoPath" to videoFile.absolutePath,
                      "stillPath" to stillPath,
                      "startedAtUnix" to recordingStartedAtUnix,
                      "completedAtUnix" to System.currentTimeMillis() / 1000
                    )
                  )
                )
              } else {
                emit(
                  mapOf(
                    "type" to "recordingFailed",
                    "viewId" to viewId,
                    "message" to (event.cause?.message ?: "Recording failed.")
                  )
                )
              }
            }
          }
        }
      activeRecording = recording
      mainHandler.postDelayed({
        try {
          if (token == recordingToken && activeRecording === recording) {
            recording.stop()
          }
        } catch (_: Exception) {
        }
      }, durationSeconds * 1000L)
      result.success(emptyMap<String, Any?>())
    } catch (error: Exception) {
      result.error("SELFIE_RECORDING_FAILED", error.message ?: "Could not start recording.", null)
    }
  }

  private fun bindRecording(
    lifecycleOwner: LifecycleOwner,
    provider: ProcessCameraProvider
  ): VideoCapture<Recorder> {
    val preview = buildPreview()
    val video = buildVideoCapture(selectedProfile)
    try {
      if (captureMode == CaptureMode.ParallelMlkit) {
        val analysis = buildAnalysis(selectedProfile, "recording")
        provider.unbindAll()
        provider.bindToLifecycle(
          lifecycleOwner,
          CameraSelector.DEFAULT_FRONT_CAMERA,
          preview,
          video,
          analysis
        )
      } else {
        provider.unbindAll()
        provider.bindToLifecycle(
          lifecycleOwner,
          CameraSelector.DEFAULT_FRONT_CAMERA,
          preview,
          video
        )
      }
    } catch (parallelError: Exception) {
      if (captureMode != CaptureMode.ParallelMlkit) throw parallelError
      captureMode = CaptureMode.PrecheckOnlyBackendValidation
      fallbackReason = parallelError.message ?: "Parallel recording analysis failed."
      emitCapability("captureModeChanged")
      val fallbackPreview = buildPreview()
      val fallbackVideo = buildVideoCapture(selectedProfile)
      provider.unbindAll()
      provider.bindToLifecycle(
        lifecycleOwner,
        CameraSelector.DEFAULT_FRONT_CAMERA,
        fallbackPreview,
        fallbackVideo
      )
      videoCapture = fallbackVideo
      return fallbackVideo
    }
    videoCapture = video
    return video
  }

  private fun buildPreview(): Preview {
    return Preview.Builder().build().also {
      it.setSurfaceProvider(previewView.surfaceProvider)
    }
  }

  private fun buildNativeFaceStatsPreview(
    profile: CaptureQualityProfile,
    analysisPhase: String,
    emitTelemetry: Boolean = true
  ): Preview {
    val faceDetectMode = camera2FaceDetectMode
      ?: throw IllegalStateException("Native camera face detection is unavailable.")
    val builder = Preview.Builder()
    val extender = Camera2Interop.Extender(builder)
    extender.setCaptureRequestOption(
      CaptureRequest.STATISTICS_FACE_DETECT_MODE,
      faceDetectMode
    )
    extender.setSessionCaptureCallback(
      object : CameraCaptureSession.CaptureCallback() {
        override fun onCaptureCompleted(
          session: CameraCaptureSession,
          request: CaptureRequest,
          result: TotalCaptureResult
        ) {
          if (!emitTelemetry || phase != "precheck") return
          val now = System.currentTimeMillis()
          if (now - lastNativeFaceStatsAtMs < profile.analysisIntervalMs) return
          lastNativeFaceStatsAtMs = now
          val faces = result.get(CaptureResult.STATISTICS_FACES)?.toList() ?: emptyList()
          emit(nativeFaceStatsTelemetryMap(faces, analysisPhase))
        }
      }
    )
    return builder.build().also {
      it.setSurfaceProvider(previewView.surfaceProvider)
    }
  }

  private fun buildVideoCapture(profile: CaptureQualityProfile): VideoCapture<Recorder> {
    val qualitySelector = QualitySelector.from(
      profile.quality,
      FallbackStrategy.lowerQualityOrHigherThan(Quality.SD)
    )
    val recorder = Recorder.Builder()
      .setQualitySelector(qualitySelector)
      .build()
    return VideoCapture.withOutput(recorder)
  }

  private fun buildAnalysis(profile: CaptureQualityProfile, analysisPhase: String): ImageAnalysis {
    return ImageAnalysis.Builder()
      .setTargetResolution(profile.analysisSize)
      .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
      .build()
      .also { analysis ->
        analysis.setAnalyzer(analysisExecutor) { imageProxy ->
          analyzeFrame(imageProxy, analysisPhase, profile.analysisIntervalMs)
        }
      }
  }

  private fun analyzeFrame(imageProxy: ImageProxy, analysisPhase: String, intervalMs: Long) {
    val now = System.currentTimeMillis()
    if (now - lastAnalysisAtMs < intervalMs || !processingFrame.compareAndSet(false, true)) {
      imageProxy.close()
      return
    }
    lastAnalysisAtMs = now
    val mediaImage = imageProxy.image
    if (mediaImage == null) {
      processingFrame.set(false)
      imageProxy.close()
      return
    }
    val inputImage = InputImage.fromMediaImage(
      mediaImage,
      imageProxy.imageInfo.rotationDegrees
    )
    val framePhaseStartedAtMs = phaseStartedAtMs
    detector.process(inputImage)
      .addOnSuccessListener { faces ->
        if (phaseStartedAtMs != framePhaseStartedAtMs) return@addOnSuccessListener
        consecutiveMlkitFailures = 0
        lastMlkitCompletedAtMs = System.currentTimeMillis()
        emit(telemetryMap(faces, imageProxy, analysisPhase))
      }
      .addOnFailureListener { error ->
        if (phaseStartedAtMs != framePhaseStartedAtMs) return@addOnFailureListener
        consecutiveMlkitFailures++
        lastMlkitCompletedAtMs = System.currentTimeMillis()
        handleMlkitAnalysisFailure(error, analysisPhase)
      }
      .addOnCompleteListener {
        processingFrame.set(false)
        imageProxy.close()
      }
  }

  private fun scheduleMlkitPrecheckFallback() {
    cancelMlkitPrecheckFallback()
    val startedAtMs = phaseStartedAtMs
    val fallback = Runnable {
      if (phase != "precheck" ||
        phaseStartedAtMs != startedAtMs ||
        detectorProvider != DetectorProvider.Mlkit ||
        lastMlkitCompletedAtMs >= startedAtMs
      ) {
        return@Runnable
      }
      downgradePrecheckToNativeFaceStats("ML Kit did not produce face telemetry on this device.")
    }
    precheckFallbackRunnable = fallback
    mainHandler.postDelayed(fallback, MlkitPrecheckStallFallbackMs)
  }

  private fun cancelMlkitPrecheckFallback() {
    precheckFallbackRunnable?.let { mainHandler.removeCallbacks(it) }
    precheckFallbackRunnable = null
  }

  private fun handleMlkitAnalysisFailure(error: Exception, analysisPhase: String) {
    val message = error.message ?: "ML Kit face detection failed on this device."
    if (analysisPhase == "precheck" && consecutiveMlkitFailures >= MlkitFailureFallbackThreshold) {
      mainHandler.post {
        downgradePrecheckToNativeFaceStats(message)
      }
      return
    }
    if (analysisPhase == "recording" && captureMode == CaptureMode.ParallelMlkit) {
      captureMode = CaptureMode.PrecheckOnlyBackendValidation
      fallbackReason = message
      emitCapability("captureModeChanged")
    }
  }

  private fun downgradePrecheckToNativeFaceStats(reason: String) {
    if (phase != "precheck" || detectorProvider == DetectorProvider.AndroidCamera2FaceStats) {
      return
    }
    val lifecycleOwner = activity as? LifecycleOwner
    val provider = cameraProvider
    if (lifecycleOwner == null || provider == null || camera2FaceDetectMode == null) {
      emit(
        mapOf(
          "type" to "error",
          "viewId" to viewId,
          "message" to "Selfie face detection is unavailable on this device."
        )
      )
      return
    }
    try {
      cancelMlkitPrecheckFallback()
      processingFrame.set(false)
      captureMode = CaptureMode.PrecheckOnlyBackendValidation
      detectorProvider = DetectorProvider.AndroidCamera2FaceStats
      fallbackReason = reason
      lastNativeFaceStatsAtMs = 0
      bindNativeFaceStatsPrecheck(lifecycleOwner, provider)
      emitCapability("captureModeChanged")
    } catch (fallbackError: Exception) {
      captureMode = CaptureMode.Unsupported
      detectorProvider = DetectorProvider.None
      fallbackReason = fallbackError.message ?: "Native face detection is unavailable."
      emitCapability("captureModeChanged")
      emit(
        mapOf(
          "type" to "error",
          "viewId" to viewId,
          "message" to "Selfie face detection is unavailable on this device."
        )
      )
    }
  }

  private fun telemetryMap(
    faces: List<Face>,
    imageProxy: ImageProxy,
    analysisPhase: String
  ): Map<String, Any?> {
    val elapsed = (System.currentTimeMillis() - phaseStartedAtMs).coerceAtLeast(0)
    val base = mutableMapOf<String, Any?>(
      "type" to "frameTelemetry",
      "viewId" to viewId,
      "phase" to analysisPhase,
      "tMs" to elapsed.toInt(),
      "faceCount" to faces.size,
      "faceWidthRatio" to 0.0,
      "centerOffsetX" to 0.0,
      "centerOffsetY" to 0.0,
      "yaw" to 0.0,
      "pitch" to 0.0,
      "roll" to 0.0,
      "detectorProvider" to detectorProvider.wireValue,
      "leftEyeOpenProbability" to null,
      "rightEyeOpenProbability" to null
    )
    if (faces.size != 1) return base
    val face = faces.first()
    val frame = NormalizedFaceFrame.bestFor(
      box = face.boundingBox,
      imageWidth = imageProxy.width.toDouble(),
      imageHeight = imageProxy.height.toDouble()
    )
    base["faceWidthRatio"] = frame.faceWidthRatio
    base["centerOffsetX"] = frame.centerOffsetX
    base["centerOffsetY"] = frame.centerOffsetY
    base["yaw"] = face.headEulerAngleY.toDouble()
    base["pitch"] = face.headEulerAngleX.toDouble()
    base["roll"] = face.headEulerAngleZ.toDouble()
    base["leftEyeOpenProbability"] = face.leftEyeOpenProbability?.toDouble()
    base["rightEyeOpenProbability"] = face.rightEyeOpenProbability?.toDouble()
    return base
  }

  private fun nativeFaceStatsTelemetryMap(
    faces: List<android.hardware.camera2.params.Face>,
    analysisPhase: String
  ): Map<String, Any?> {
    val elapsed = (System.currentTimeMillis() - phaseStartedAtMs).coerceAtLeast(0)
    val base = mutableMapOf<String, Any?>(
      "type" to "frameTelemetry",
      "viewId" to viewId,
      "phase" to analysisPhase,
      "tMs" to elapsed.toInt(),
      "faceCount" to faces.size,
      "faceWidthRatio" to 0.0,
      "centerOffsetX" to 0.0,
      "centerOffsetY" to 0.0,
      "yaw" to 0.0,
      "pitch" to 0.0,
      "roll" to 0.0,
      "detectorProvider" to detectorProvider.wireValue,
      "leftEyeOpenProbability" to null,
      "rightEyeOpenProbability" to null
    )
    val activeArray = camera2ActiveArray
    if (faces.size != 1 || activeArray == null) return base
    val frame = NormalizedFaceFrame.bestFor(
      box = faces.first().bounds,
      imageWidth = activeArray.width().toDouble(),
      imageHeight = activeArray.height().toDouble()
    )
    base["faceWidthRatio"] = frame.faceWidthRatio
    base["centerOffsetX"] = frame.centerOffsetX
    base["centerOffsetY"] = frame.centerOffsetY
    return base
  }

  private fun emitCapability(type: String) {
    emit(capabilityMap().plus(mapOf("type" to type, "viewId" to viewId)))
  }

  private fun capabilityMap(): Map<String, Any?> {
    return mapOf(
      "mode" to captureMode.wireValue,
      "qualityProfile" to selectedProfile.label,
      "parallelMlkitSupported" to (captureMode == CaptureMode.ParallelMlkit),
      "detectorProvider" to detectorProvider.wireValue,
      "fallbackReason" to fallbackReason
    )
  }
}

private data class CaptureQualityProfile(
  val label: String,
  val quality: Quality,
  val analysisSize: Size,
  val analysisIntervalMs: Long
) {
  companion object {
    val Preferred = CaptureQualityProfile(
      label = "720p_24fps_analysis_480p_10fps",
      quality = Quality.HD,
      analysisSize = Size(640, 480),
      analysisIntervalMs = 100L
    )
    private val Balanced = CaptureQualityProfile(
      label = "540p_20fps_analysis_360p_8fps",
      quality = Quality.SD,
      analysisSize = Size(480, 360),
      analysisIntervalMs = 125L
    )
    private val Fallback = CaptureQualityProfile(
      label = "480p_15fps_analysis_320p_6fps",
      quality = Quality.SD,
      analysisSize = Size(320, 240),
      analysisIntervalMs = 166L
    )
    val All = listOf(Preferred, Balanced, Fallback)
  }
}

private enum class CaptureMode(val wireValue: String) {
  ParallelMlkit("parallel_mlkit"),
  PrecheckOnlyBackendValidation("precheck_only_backend_validation"),
  Unsupported("unsupported")
}

private enum class DetectorProvider(val wireValue: String) {
  Mlkit("mlkit"),
  AndroidCamera2FaceStats("android_camera2_face_stats"),
  None("none")
}

private const val MlkitFailureFallbackThreshold = 2
private const val MlkitPrecheckStallFallbackMs = 2000L

private data class NormalizedFaceFrame(
  val faceWidthRatio: Double,
  val centerOffsetX: Double,
  val centerOffsetY: Double,
  val score: Double
) {
  companion object {
    fun bestFor(box: Rect, imageWidth: Double, imageHeight: Double): NormalizedFaceFrame {
      val raw = fromBox(box, imageWidth, imageHeight)
      val swapped = fromBox(box, imageHeight, imageWidth)
      return if (swapped.score < raw.score) swapped else raw
    }

    private fun fromBox(box: Rect, imageWidth: Double, imageHeight: Double): NormalizedFaceFrame {
      if (imageWidth <= 0.0 || imageHeight <= 0.0) {
        return NormalizedFaceFrame(0.0, 1.0, 1.0, Double.POSITIVE_INFINITY)
      }
      val centerX = box.left + box.width() / 2.0
      val centerY = box.top + box.height() / 2.0
      val faceWidthRatio = box.width() / imageWidth
      val centerOffsetX = ((centerX / imageWidth) - 0.5) * 2.0
      val centerOffsetY = ((centerY / imageHeight) - 0.5) * 2.0
      val overflow =
        positiveRatio(-box.left.toDouble(), imageWidth) +
          positiveRatio(box.right - imageWidth, imageWidth) +
          positiveRatio(-box.top.toDouble(), imageHeight) +
          positiveRatio(box.bottom - imageHeight, imageHeight)
      val sizePenalty = when {
        faceWidthRatio < 0.16 -> (0.16 - faceWidthRatio) * 3.0
        faceWidthRatio > 0.88 -> (faceWidthRatio - 0.88) * 3.0
        else -> 0.0
      }
      return NormalizedFaceFrame(
        faceWidthRatio = faceWidthRatio.coerceIn(0.0, 2.0),
        centerOffsetX = centerOffsetX.coerceIn(-2.0, 2.0),
        centerOffsetY = centerOffsetY.coerceIn(-2.0, 2.0),
        score = abs(centerOffsetX) + abs(centerOffsetY) * 0.8 + overflow * 4.0 + sizePenalty
      )
    }

    private fun positiveRatio(value: Double, total: Double): Double {
      if (value <= 0.0 || total <= 0.0) return 0.0
      return value / total
    }
  }
}
