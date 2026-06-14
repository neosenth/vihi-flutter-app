import AVFoundation
import Flutter
import MLKitFaceDetection
import MLKitVision
import UIKit

private let selfieCaptureViewType = "com.neosenth.vihi/selfie_capture_preview"
private let selfieCaptureMethodChannelName = "com.neosenth.vihi/selfie_capture"
private let selfieCaptureEventChannelName = "com.neosenth.vihi/selfie_capture_events"

final class SelfieCapturePlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private static var shared: SelfieCapturePlugin?
  private var eventSink: FlutterEventSink?
  private var views: [Int64: SelfieCapturePlatformView] = [:]

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = SelfieCapturePlugin()
    shared = instance

    let methodChannel = FlutterMethodChannel(
      name: selfieCaptureMethodChannelName,
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(instance, channel: methodChannel)

    let eventChannel = FlutterEventChannel(
      name: selfieCaptureEventChannelName,
      binaryMessenger: registrar.messenger()
    )
    eventChannel.setStreamHandler(instance)

    registrar.register(
      SelfieCaptureViewFactory(plugin: instance),
      withId: selfieCaptureViewType
    )
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let viewId = Self.int64Value(args["viewId"]),
          let view = views[viewId] else {
      result(FlutterError(code: "SELFIE_VIEW_MISSING", message: "Selfie preview is not ready.", details: nil))
      return
    }

    switch call.method {
    case "initialize":
      view.initialize(result: result)
    case "startPreview":
      view.startPreview(result: result)
    case "startPrecheck":
      view.startPrecheck(result: result)
    case "startRecording":
      let durationSeconds = Self.intValue(args["durationSeconds"], defaultValue: 10).clamped(to: 3...15)
      view.startRecording(durationSeconds: durationSeconds, result: result)
    case "stopRecording":
      view.stopRecording(result: result)
    case "dispose":
      view.dispose()
      views.removeValue(forKey: viewId)
      result([:])
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  fileprivate func createView(frame: CGRect, viewId: Int64) -> FlutterPlatformView {
    let view = SelfieCapturePlatformView(frame: frame, viewId: viewId, emit: emit)
    views[viewId] = view
    return view
  }

  private func emit(_ event: [String: Any?]) {
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(event.compactMapValues { $0 })
    }
  }

  private static func intValue(_ value: Any?, defaultValue: Int) -> Int {
    if let value = value as? Int { return value }
    if let value = value as? NSNumber { return value.intValue }
    return defaultValue
  }

  private static func int64Value(_ value: Any?) -> Int64? {
    if let value = value as? Int64 { return value }
    if let value = value as? Int { return Int64(value) }
    if let value = value as? NSNumber { return value.int64Value }
    return nil
  }
}

private final class SelfieCaptureViewFactory: NSObject, FlutterPlatformViewFactory {
  private weak var plugin: SelfieCapturePlugin?

  init(plugin: SelfieCapturePlugin) {
    self.plugin = plugin
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    plugin?.createView(frame: frame, viewId: viewId) ??
      SelfieCapturePlatformView(frame: frame, viewId: viewId, emit: { _ in })
  }
}

private final class SelfiePreviewView: UIView {
  override class var layerClass: AnyClass {
    AVCaptureVideoPreviewLayer.self
  }

  var previewLayer: AVCaptureVideoPreviewLayer {
    layer as! AVCaptureVideoPreviewLayer
  }
}

private final class SelfieCapturePlatformView: NSObject, FlutterPlatformView, AVCaptureVideoDataOutputSampleBufferDelegate, AVCaptureMetadataOutputObjectsDelegate, AVCaptureFileOutputRecordingDelegate {
  private let container: SelfiePreviewView
  private let session = AVCaptureSession()
  private let sessionQueue = DispatchQueue(label: "com.neosenth.vihi.selfie_capture.session", qos: .userInitiated)
  private let analysisQueue = DispatchQueue(label: "com.neosenth.vihi.selfie_capture.analysis", qos: .userInitiated)
  private let videoDataOutput = AVCaptureVideoDataOutput()
  private let metadataOutput = AVCaptureMetadataOutput()
  private let movieOutput = AVCaptureMovieFileOutput()
  private let photoOutput = AVCapturePhotoOutput()
  private let viewId: Int64
  private let emit: ([String: Any?]) -> Void
  private let detector: FaceDetector
  private var selectedProfile = CaptureQualityProfile.preferred
  private var captureMode = CaptureMode.parallelMlkit
  private var detectorProvider = DetectorProvider.mlkit
  private var lastKnownImageOrientation: UIImage.Orientation = .leftMirrored
  private var fallbackReason: String?
  private var phase = "idle"
  private var phaseStartedAtMs: Int64 = 0
  private var lastAnalysisAtMs: Int64 = 0
  private var lastMLKitCompletedAtMs: Int64 = 0
  private var consecutiveMLKitFailures = 0
  private var lastNativeFaceMetadataAtMs: Int64 = 0
  private var isProcessingFrame = false
  private var recordingStartedAtUnix: Int64 = 0
  private var recordingToken: Int64 = 0
  private var recordingCompletedResult: FlutterResult?
  private var stillPath = ""
  private var activeVideoPath = ""
  private var photoDelegates: [Int64: PhotoCaptureDelegate] = [:]

  init(frame: CGRect, viewId: Int64, emit: @escaping ([String: Any?]) -> Void) {
    self.container = SelfiePreviewView(frame: frame)
    self.viewId = viewId
    self.emit = emit
    let options = FaceDetectorOptions()
    options.performanceMode = .fast
    options.classificationMode = .all
    options.isTrackingEnabled = true
    options.minFaceSize = 0.10
    self.detector = FaceDetector.faceDetector(options: options)
    super.init()
    self.phaseStartedAtMs = Self.nowMs()
    container.previewLayer.videoGravity = .resizeAspectFill
    container.previewLayer.session = session
  }

  func view() -> UIView {
    container
  }

  func dispose() {
    sessionQueue.async { [weak self] in
      guard let self else { return }
      self.recordingToken += 1
      self.phase = "idle"
      self.detectorProvider = .none
      self.recordingCompletedResult = nil
      self.activeVideoPath = ""
      self.videoDataOutput.setSampleBufferDelegate(nil, queue: nil)
      self.metadataOutput.setMetadataObjectsDelegate(nil, queue: nil)
      if self.movieOutput.isRecording {
        self.movieOutput.stopRecording()
      }
      self.session.stopRunning()
      self.session.beginConfiguration()
      self.session.inputs.forEach { self.session.removeInput($0) }
      self.session.outputs.forEach { self.session.removeOutput($0) }
      self.session.commitConfiguration()
    }
  }

  func initialize(result: @escaping FlutterResult) {
    sessionQueue.async { [weak self] in
      guard let self else { return }
      do {
        try self.probeCapabilities()
        self.emitCapability(type: "capability")
        DispatchQueue.main.async { result(self.capabilityMap()) }
      } catch {
        self.captureMode = .unsupported
        self.fallbackReason = error.localizedDescription
        self.emitCapability(type: "capability")
        DispatchQueue.main.async { result(self.capabilityMap()) }
      }
    }
  }

  func startPreview(result: @escaping FlutterResult) {
    sessionQueue.async { [weak self] in
      guard let self else { return }
      if !self.session.isRunning {
        self.session.startRunning()
      }
      DispatchQueue.main.async { result([:]) }
    }
  }

  func startPrecheck(result: @escaping FlutterResult) {
    sessionQueue.async { [weak self] in
      guard let self else { return }
      do {
        self.phase = "precheck"
        self.phaseStartedAtMs = Self.nowMs()
        self.lastAnalysisAtMs = 0
        self.lastMLKitCompletedAtMs = 0
        self.consecutiveMLKitFailures = 0
        try self.configureSession(includeMovie: false, includeAnalysis: true)
        if !self.session.isRunning {
          self.session.startRunning()
        }
        self.emitCapability(type: "captureModeChanged")
        if self.detectorProvider == .mlkit {
          self.scheduleMLKitPrecheckFallback(startedAtMs: self.phaseStartedAtMs)
        }
        DispatchQueue.main.async { result([:]) }
      } catch {
        do {
          try self.startNativeFaceMetadataPrecheck(reason: error.localizedDescription)
          DispatchQueue.main.async { result([:]) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(code: "SELFIE_PRECHECK_FAILED", message: error.localizedDescription, details: nil))
          }
        }
      }
    }
  }

  func startRecording(durationSeconds: Int, result: @escaping FlutterResult) {
    sessionQueue.async { [weak self] in
      guard let self else { return }
      self.recordingCompletedResult = result
      self.captureStillThenRecord(durationSeconds: durationSeconds)
    }
  }

  func stopRecording(result: @escaping FlutterResult) {
    sessionQueue.async { [weak self] in
      guard let self else { return }
      if self.movieOutput.isRecording {
        self.movieOutput.stopRecording()
      }
      DispatchQueue.main.async { result([:]) }
    }
  }

  private func configureSession(includeMovie: Bool, includeAnalysis: Bool) throws {
    session.beginConfiguration()
    session.sessionPreset = selectedProfile.preset
    session.inputs.forEach { session.removeInput($0) }
    session.outputs.forEach { session.removeOutput($0) }

    guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
      session.commitConfiguration()
      throw CaptureError.cameraUnavailable
    }
    let input = try AVCaptureDeviceInput(device: camera)
    guard session.canAddInput(input) else {
      session.commitConfiguration()
      throw CaptureError.cameraInputUnavailable
    }
    session.addInput(input)
    configureFrameRate(camera, fps: selectedProfile.frameRate)

    if includeAnalysis && detectorProvider == .mlkit {
      videoDataOutput.alwaysDiscardsLateVideoFrames = true
      videoDataOutput.videoSettings = [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
      ]
      videoDataOutput.setSampleBufferDelegate(self, queue: analysisQueue)
      guard session.canAddOutput(videoDataOutput) else {
        session.commitConfiguration()
        throw CaptureError.analysisOutputUnavailable
      }
      session.addOutput(videoDataOutput)
      if let connection = videoDataOutput.connection(with: .video) {
        // ML Kit receives the raw camera buffer and uses VisionImage.orientation
        // below to interpret it. Physically rotating/mirroring this output here
        // can double-apply orientation and make face detection fail on iOS.
        Self.setVideoMirrored(connection, false)
      }
    } else if includeAnalysis && detectorProvider == .iosAVMetadataFace {
      metadataOutput.setMetadataObjectsDelegate(self, queue: analysisQueue)
      guard session.canAddOutput(metadataOutput) else {
        session.commitConfiguration()
        throw CaptureError.metadataOutputUnavailable
      }
      session.addOutput(metadataOutput)
      guard metadataOutput.availableMetadataObjectTypes.contains(.face) else {
        session.commitConfiguration()
        throw CaptureError.metadataFaceDetectionUnavailable
      }
      metadataOutput.metadataObjectTypes = [.face]
      if let connection = metadataOutput.connection(with: .metadata) {
        Self.setVideoOrientationPortrait(connection)
        Self.setVideoMirrored(connection, true)
      }
    } else if includeAnalysis {
      session.commitConfiguration()
      throw CaptureError.analysisOutputUnavailable
    }

    if session.canAddOutput(photoOutput) {
      session.addOutput(photoOutput)
    }

    if includeMovie {
      guard session.canAddOutput(movieOutput) else {
        session.commitConfiguration()
        throw CaptureError.movieOutputUnavailable
      }
      session.addOutput(movieOutput)
      if let connection = movieOutput.connection(with: .video) {
        Self.setVideoOrientationPortrait(connection)
        Self.setVideoMirrored(connection, true)
      }
    }

    session.commitConfiguration()
    configurePreviewConnection()
  }

  private func configurePreviewConnection() {
    DispatchQueue.main.async { [weak self] in
      guard let self,
            let connection = self.container.previewLayer.connection else {
        return
      }
      Self.setVideoOrientationPortrait(connection)
      Self.setVideoMirrored(connection, true)
    }
  }

  /// Sets mirroring on a capture connection without crashing.
  ///
  /// `isVideoMirrored` may only be assigned once `automaticallyAdjustsVideoMirroring`
  /// is `false`; assigning it while auto-adjust is still `true` (the default for the
  /// preview-layer and movie-output connections on the front camera) raises an
  /// uncaught `NSInvalidArgumentException` that aborts the process. We clear the
  /// auto-adjust flag first and route the whole assignment through the Obj-C
  /// exception catcher as defense-in-depth.
  private static func setVideoMirrored(_ connection: AVCaptureConnection, _ mirrored: Bool) {
    guard connection.isVideoMirroringSupported else { return }
    runCatching("setVideoMirrored") {
      if connection.automaticallyAdjustsVideoMirroring {
        connection.automaticallyAdjustsVideoMirroring = false
      }
      connection.isVideoMirrored = mirrored
    }
  }

  /// Sets portrait orientation on a capture connection without crashing.
  /// `videoOrientation` throws if the connection doesn't support it.
  private static func setVideoOrientationPortrait(_ connection: AVCaptureConnection) {
    guard connection.isVideoOrientationSupported else { return }
    runCatching("setVideoOrientation") {
      connection.videoOrientation = .portrait
    }
  }

  /// Runs an AVFoundation configuration block, swallowing any Obj-C `NSException`
  /// (which Swift cannot otherwise catch) so a precondition violation degrades
  /// gracefully instead of terminating the app.
  @discardableResult
  private static func runCatching(_ label: String, _ block: () -> Void) -> Bool {
    do {
      try VihiExceptionCatcher.run(block)
      return true
    } catch {
      NSLog("[SelfieCapture] %@ raised: %@", label, error.localizedDescription)
      return false
    }
  }

  private func probeCapabilities() throws {
    var lastError: Error?
    for profile in CaptureQualityProfile.all {
      selectedProfile = profile
      detectorProvider = .mlkit
      do {
        try configureSession(includeMovie: true, includeAnalysis: true)
        captureMode = .parallelMlkit
        fallbackReason = nil
        return
      } catch {
        lastError = error
      }
    }

    for profile in CaptureQualityProfile.all {
      selectedProfile = profile
      do {
        detectorProvider = .mlkit
        try configureSession(includeMovie: false, includeAnalysis: true)
        try configureSession(includeMovie: true, includeAnalysis: false)
        captureMode = .precheckOnlyBackendValidation
        fallbackReason = "Parallel ML Kit recording analysis is not supported on this device."
        return
      } catch {
        lastError = error
      }
    }

    for profile in CaptureQualityProfile.all {
      selectedProfile = profile
      do {
        detectorProvider = .iosAVMetadataFace
        try configureSession(includeMovie: false, includeAnalysis: true)
        try configureSession(includeMovie: true, includeAnalysis: false)
        captureMode = .precheckOnlyBackendValidation
        fallbackReason = "ML Kit face detection is not supported on this device."
        return
      } catch {
        lastError = error
      }
    }

    detectorProvider = .none
    throw lastError ?? CaptureError.cameraUnavailable
  }

  private func configureFrameRate(_ camera: AVCaptureDevice, fps: Int) {
    do {
      try camera.lockForConfiguration()
      let duration = CMTime(value: 1, timescale: CMTimeScale(max(1, fps)))
      camera.activeVideoMinFrameDuration = duration
      camera.activeVideoMaxFrameDuration = duration
      camera.unlockForConfiguration()
    } catch {
      try? camera.unlockForConfiguration()
    }
  }

  private func captureStillThenRecord(durationSeconds: Int) {
    stillPath = ""
    activeVideoPath = ""
    guard session.outputs.contains(photoOutput) else {
      startMovieRecording(durationSeconds: durationSeconds)
      return
    }
    let settings = AVCapturePhotoSettings()
    let delegateId = Self.nowMs()
    let delegate = PhotoCaptureDelegate { [weak self] data in
      guard let self else { return }
      self.photoDelegates.removeValue(forKey: delegateId)
      if let data {
        let path = FileManager.default.temporaryDirectory
          .appendingPathComponent("selfie_native_\(Self.nowMs()).jpg")
        try? data.write(to: path)
        self.stillPath = path.path
      }
      self.startMovieRecording(durationSeconds: durationSeconds)
    }
    photoDelegates[delegateId] = delegate
    photoOutput.capturePhoto(with: settings, delegate: delegate)
  }

  private func startMovieRecording(durationSeconds: Int) {
    do {
      do {
        try configureSession(includeMovie: true, includeAnalysis: captureMode == .parallelMlkit)
      } catch {
        captureMode = .precheckOnlyBackendValidation
        fallbackReason = error.localizedDescription
        emitCapability(type: "captureModeChanged")
        var fallbackError: Error = error
        var configuredFallback = false
        for profile in CaptureQualityProfile.all {
          selectedProfile = profile
          do {
            try configureSession(includeMovie: true, includeAnalysis: false)
            configuredFallback = true
            break
          } catch {
            fallbackError = error
          }
        }
        if !configuredFallback {
          throw fallbackError
        }
      }
      if !session.isRunning {
        session.startRunning()
      }
      phase = "recording"
      phaseStartedAtMs = Self.nowMs()
      recordingStartedAtUnix = Self.nowMs() / 1000
      recordingToken += 1
      let token = recordingToken
      activeVideoPath = FileManager.default.temporaryDirectory
        .appendingPathComponent("selfie_native_\(Self.nowMs()).mp4")
        .path
      let recordingPath = activeVideoPath
      movieOutput.startRecording(to: URL(fileURLWithPath: activeVideoPath), recordingDelegate: self)
      DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(durationSeconds)) { [weak self] in
        guard let self,
              self.recordingToken == token,
              self.activeVideoPath == recordingPath,
              self.movieOutput.isRecording else { return }
        self.movieOutput.stopRecording()
      }
      DispatchQueue.main.async { [weak self] in
        self?.recordingCompletedResult?([:])
        self?.recordingCompletedResult = nil
      }
    } catch {
      DispatchQueue.main.async { [weak self] in
        self?.recordingCompletedResult?(
          FlutterError(code: "SELFIE_RECORDING_FAILED", message: error.localizedDescription, details: nil)
        )
        self?.recordingCompletedResult = nil
      }
    }
  }

  func fileOutput(
    _ output: AVCaptureFileOutput,
    didStartRecordingTo fileURL: URL,
    from connections: [AVCaptureConnection]
  ) {
    guard fileURL.path == activeVideoPath else {
      return
    }
    emit([
      "type": "recordingStarted",
      "viewId": viewId,
    ])
  }

  func fileOutput(
    _ output: AVCaptureFileOutput,
    didFinishRecordingTo outputFileURL: URL,
    from connections: [AVCaptureConnection],
    error: Error?
  ) {
    guard outputFileURL.path == activeVideoPath else {
      return
    }
    if let error {
      emit([
        "type": "recordingFailed",
        "viewId": viewId,
        "message": error.localizedDescription,
      ])
      return
    }
    emit(capabilityMap().merging([
      "type": "recordingCompleted",
      "viewId": viewId,
      "videoPath": outputFileURL.path,
      "stillPath": stillPath,
      "startedAtUnix": recordingStartedAtUnix,
      "completedAtUnix": Self.nowMs() / 1000,
    ]) { _, new in new })
  }

  func captureOutput(
    _ output: AVCaptureOutput,
    didOutput sampleBuffer: CMSampleBuffer,
    from connection: AVCaptureConnection
  ) {
    let now = Self.nowMs()
    guard now - lastAnalysisAtMs >= selectedProfile.analysisIntervalMs,
          !isProcessingFrame else {
      return
    }
    lastAnalysisAtMs = now
    isProcessingFrame = true
    let framePhase = phase
    let framePhaseStartedAtMs = phaseStartedAtMs

    let image = VisionImage(buffer: sampleBuffer)
    image.orientation = mlKitImageOrientation()
    detector.process(image) { [weak self] faces, error in
      guard let self else { return }
      guard self.phase == framePhase,
            self.phaseStartedAtMs == framePhaseStartedAtMs else {
        self.isProcessingFrame = false
        return
      }
      self.lastMLKitCompletedAtMs = Self.nowMs()
      if let error {
        self.consecutiveMLKitFailures += 1
        self.handleMLKitAnalysisFailure(error)
      } else {
        self.consecutiveMLKitFailures = 0
        self.emit(self.telemetryMap(faces: faces ?? [], sampleBuffer: sampleBuffer))
      }
      self.isProcessingFrame = false
    }
  }

  func metadataOutput(
    _ output: AVCaptureMetadataOutput,
    didOutput metadataObjects: [AVMetadataObject],
    from connection: AVCaptureConnection
  ) {
    let now = Self.nowMs()
    guard phase == "precheck",
          now - lastNativeFaceMetadataAtMs >= selectedProfile.analysisIntervalMs else {
      return
    }
    lastNativeFaceMetadataAtMs = now
    let faces = metadataObjects.compactMap { $0 as? AVMetadataFaceObject }
    emit(nativeFaceMetadataTelemetryMap(faces: faces))
  }

  private func mlKitImageOrientation() -> UIImage.Orientation {
    let orientation: UIImage.Orientation
    switch UIDevice.current.orientation {
    case .portrait:
      orientation = .leftMirrored
    case .landscapeLeft:
      orientation = .downMirrored
    case .portraitUpsideDown:
      orientation = .rightMirrored
    case .landscapeRight:
      orientation = .upMirrored
    case .faceDown, .faceUp, .unknown:
      orientation = lastKnownImageOrientation
    @unknown default:
      orientation = lastKnownImageOrientation
    }
    lastKnownImageOrientation = orientation
    return orientation
  }

  private func scheduleMLKitPrecheckFallback(startedAtMs: Int64) {
    analysisQueue.asyncAfter(deadline: .now() + .milliseconds(Int(mlKitPrecheckStallFallbackMs))) { [weak self] in
      guard let self,
            self.phase == "precheck",
            self.phaseStartedAtMs == startedAtMs,
            self.detectorProvider == .mlkit,
            self.lastMLKitCompletedAtMs < startedAtMs else {
        return
      }
      self.sessionQueue.async { [weak self] in
        do {
          try self?.startNativeFaceMetadataPrecheck(
            reason: "ML Kit did not produce face telemetry on this device."
          )
        } catch {
          self?.emit([
            "type": "error",
            "viewId": self?.viewId,
            "message": "Selfie face detection is unavailable on this device.",
          ])
        }
      }
    }
  }

  private func handleMLKitAnalysisFailure(_ error: Error) {
    let reason = error.localizedDescription
    if phase == "precheck", consecutiveMLKitFailures >= mlKitFailureFallbackThreshold {
      sessionQueue.async { [weak self] in
        do {
          try self?.startNativeFaceMetadataPrecheck(reason: reason)
        } catch {
          self?.emit([
            "type": "error",
            "viewId": self?.viewId,
            "message": "Selfie face detection is unavailable on this device.",
          ])
        }
      }
      return
    }
    if phase == "recording", captureMode == .parallelMlkit {
      captureMode = .precheckOnlyBackendValidation
      fallbackReason = reason
      emitCapability(type: "captureModeChanged")
    }
  }

  private func startNativeFaceMetadataPrecheck(reason: String) throws {
    guard phase == "precheck", detectorProvider != .iosAVMetadataFace else {
      return
    }
    captureMode = .precheckOnlyBackendValidation
    detectorProvider = .iosAVMetadataFace
    fallbackReason = reason
    isProcessingFrame = false
    lastNativeFaceMetadataAtMs = 0
    try configureSession(includeMovie: false, includeAnalysis: true)
    if !session.isRunning {
      session.startRunning()
    }
    emitCapability(type: "captureModeChanged")
  }

  private func telemetryMap(faces: [Face], sampleBuffer: CMSampleBuffer) -> [String: Any?] {
    let elapsed = max(0, Self.nowMs() - phaseStartedAtMs)
    var out: [String: Any?] = [
      "type": "frameTelemetry",
      "viewId": viewId,
      "phase": phase,
      "tMs": Int(elapsed),
      "faceCount": faces.count,
      "faceWidthRatio": 0.0,
      "centerOffsetX": 0.0,
      "centerOffsetY": 0.0,
      "yaw": 0.0,
      "pitch": 0.0,
      "roll": 0.0,
      "detectorProvider": detectorProvider.rawValue,
    ]
    guard faces.count == 1,
          let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
      return out
    }
    let width = Double(CVPixelBufferGetWidth(buffer))
    let height = Double(CVPixelBufferGetHeight(buffer))
    let face = faces[0]
    let frame = NormalizedFaceFrame.bestFor(box: face.frame, imageWidth: width, imageHeight: height)
    out["faceWidthRatio"] = frame.faceWidthRatio
    out["centerOffsetX"] = frame.centerOffsetX
    out["centerOffsetY"] = frame.centerOffsetY
    out["yaw"] = face.hasHeadEulerAngleY ? Double(face.headEulerAngleY) : 0.0
    out["pitch"] = face.hasHeadEulerAngleX ? Double(face.headEulerAngleX) : 0.0
    out["roll"] = face.hasHeadEulerAngleZ ? Double(face.headEulerAngleZ) : 0.0
    out["leftEyeOpenProbability"] = face.hasLeftEyeOpenProbability ? Double(face.leftEyeOpenProbability) : nil
    out["rightEyeOpenProbability"] = face.hasRightEyeOpenProbability ? Double(face.rightEyeOpenProbability) : nil
    return out
  }

  private func nativeFaceMetadataTelemetryMap(faces: [AVMetadataFaceObject]) -> [String: Any?] {
    let elapsed = max(0, Self.nowMs() - phaseStartedAtMs)
    var out: [String: Any?] = [
      "type": "frameTelemetry",
      "viewId": viewId,
      "phase": phase,
      "tMs": Int(elapsed),
      "faceCount": faces.count,
      "faceWidthRatio": 0.0,
      "centerOffsetX": 0.0,
      "centerOffsetY": 0.0,
      "yaw": 0.0,
      "pitch": 0.0,
      "roll": 0.0,
      "detectorProvider": detectorProvider.rawValue,
    ]
    guard faces.count == 1 else {
      return out
    }
    let face = faces[0]
    let frame = NormalizedFaceFrame.bestFor(box: face.bounds, imageWidth: 1, imageHeight: 1)
    out["faceWidthRatio"] = frame.faceWidthRatio
    out["centerOffsetX"] = frame.centerOffsetX
    out["centerOffsetY"] = frame.centerOffsetY
    out["yaw"] = face.hasYawAngle ? Double(face.yawAngle) : 0.0
    out["roll"] = face.hasRollAngle ? Double(face.rollAngle) : 0.0
    return out
  }

  private func emitCapability(type: String) {
    emit(capabilityMap().merging([
      "type": type,
      "viewId": viewId,
    ]) { _, new in new })
  }

  private func capabilityMap() -> [String: Any?] {
    [
      "mode": captureMode.rawValue,
      "qualityProfile": selectedProfile.label,
      "parallelMlkitSupported": captureMode == .parallelMlkit,
      "detectorProvider": detectorProvider.rawValue,
      "fallbackReason": fallbackReason,
    ]
  }

  private static func nowMs() -> Int64 {
    Int64(Date().timeIntervalSince1970 * 1000)
  }
}

private final class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate {
  private let completion: (Data?) -> Void

  init(completion: @escaping (Data?) -> Void) {
    self.completion = completion
  }

  func photoOutput(
    _ output: AVCapturePhotoOutput,
    didFinishProcessingPhoto photo: AVCapturePhoto,
    error: Error?
  ) {
    completion(error == nil ? photo.fileDataRepresentation() : nil)
  }
}

private struct CaptureQualityProfile {
  let label: String
  let preset: AVCaptureSession.Preset
  let frameRate: Int
  let analysisIntervalMs: Int64

  static let preferred = CaptureQualityProfile(
    label: "720p_24fps_analysis_480p_10fps",
    preset: .hd1280x720,
    frameRate: 24,
    analysisIntervalMs: 100
  )
  static let balanced = CaptureQualityProfile(
    label: "540p_20fps_analysis_360p_8fps",
    preset: .iFrame960x540,
    frameRate: 20,
    analysisIntervalMs: 125
  )
  static let fallback = CaptureQualityProfile(
    label: "480p_15fps_analysis_320p_6fps",
    preset: .vga640x480,
    frameRate: 15,
    analysisIntervalMs: 166
  )
  static let all = [preferred, balanced, fallback]
}

private enum CaptureMode: String {
  case parallelMlkit = "parallel_mlkit"
  case precheckOnlyBackendValidation = "precheck_only_backend_validation"
  case unsupported = "unsupported"
}

private enum DetectorProvider: String {
  case mlkit
  case iosAVMetadataFace = "ios_avmetadata_face"
  case none
}

private let mlKitFailureFallbackThreshold = 2
private let mlKitPrecheckStallFallbackMs: Int64 = 2000

private enum CaptureError: LocalizedError {
  case cameraUnavailable
  case cameraInputUnavailable
  case analysisOutputUnavailable
  case metadataOutputUnavailable
  case metadataFaceDetectionUnavailable
  case movieOutputUnavailable

  var errorDescription: String? {
    switch self {
    case .cameraUnavailable:
      return "Front camera is unavailable."
    case .cameraInputUnavailable:
      return "Front camera input is unavailable."
    case .analysisOutputUnavailable:
      return "Face analysis output is unavailable."
    case .metadataOutputUnavailable:
      return "Native face metadata output is unavailable."
    case .metadataFaceDetectionUnavailable:
      return "Native face metadata detection is unavailable."
    case .movieOutputUnavailable:
      return "Video recording output is unavailable."
    }
  }
}

private struct NormalizedFaceFrame {
  let faceWidthRatio: Double
  let centerOffsetX: Double
  let centerOffsetY: Double
  let score: Double

  static func bestFor(box: CGRect, imageWidth: Double, imageHeight: Double) -> NormalizedFaceFrame {
    let raw = fromBox(box: box, imageWidth: imageWidth, imageHeight: imageHeight)
    let swapped = fromBox(box: box, imageWidth: imageHeight, imageHeight: imageWidth)
    return swapped.score < raw.score ? swapped : raw
  }

  private static func fromBox(box: CGRect, imageWidth: Double, imageHeight: Double) -> NormalizedFaceFrame {
    guard imageWidth > 0, imageHeight > 0 else {
      return NormalizedFaceFrame(faceWidthRatio: 0, centerOffsetX: 1, centerOffsetY: 1, score: .infinity)
    }
    let centerX = Double(box.minX + box.width / 2)
    let centerY = Double(box.minY + box.height / 2)
    let faceWidthRatio = Double(box.width) / imageWidth
    let centerOffsetX = ((centerX / imageWidth) - 0.5) * 2.0
    let centerOffsetY = ((centerY / imageHeight) - 0.5) * 2.0
    let overflow =
      positiveRatio(-Double(box.minX), imageWidth) +
      positiveRatio(Double(box.maxX) - imageWidth, imageWidth) +
      positiveRatio(-Double(box.minY), imageHeight) +
      positiveRatio(Double(box.maxY) - imageHeight, imageHeight)
    let sizePenalty: Double
    if faceWidthRatio < 0.16 {
      sizePenalty = (0.16 - faceWidthRatio) * 3
    } else if faceWidthRatio > 0.88 {
      sizePenalty = (faceWidthRatio - 0.88) * 3
    } else {
      sizePenalty = 0
    }
    return NormalizedFaceFrame(
      faceWidthRatio: faceWidthRatio.clamped(to: 0...2),
      centerOffsetX: centerOffsetX.clamped(to: -2...2),
      centerOffsetY: centerOffsetY.clamped(to: -2...2),
      score: abs(centerOffsetX) + abs(centerOffsetY) * 0.8 + overflow * 4 + sizePenalty
    )
  }

  private static func positiveRatio(_ value: Double, _ total: Double) -> Double {
    value <= 0 || total <= 0 ? 0 : value / total
  }
}

private extension Comparable {
  func clamped(to range: ClosedRange<Self>) -> Self {
    min(max(self, range.lowerBound), range.upperBound)
  }
}
