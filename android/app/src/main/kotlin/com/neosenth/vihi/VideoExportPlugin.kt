package com.neosenth.vihi

import android.content.Context
import android.content.Intent
import android.media.MediaMetadataRetriever
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.BinaryMessenger
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

/**
 * Native video export. Replaces FFmpeg with MediaCodec/MediaMuxer.
 * Channel: com.neosenth.vihi/video_export
 * EventChannel: com.neosenth.vihi/video_export_progress (progress 0..1, path, error, cancelled)
 */
class VideoExportPlugin(
    messenger: BinaryMessenger,
    private val appContext: Context
) : MethodCallHandler {
    init {
        setFrameExtractorAppContext(appContext)
    }
    private val activeExportCount = AtomicInteger(0)
    private val stopForegroundServiceRunnable = Runnable {
        if (activeExportCount.get() == 0) {
            stopExportForegroundService()
        }
    }
    private fun startExportForegroundService(phase: String = "exporting") {
        val intent = Intent(appContext, MediaProcessingForegroundService::class.java).apply {
            putExtra(MediaProcessingForegroundService.EXTRA_PHASE, phase)
        }
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                appContext.startForegroundService(intent)
            } else {
                appContext.startService(intent)
            }
        } catch (t: Throwable) {
            // Android 12+: ForegroundServiceStartNotAllowedException if app is in background
            android.util.Log.e(
                "VideoExportPlugin",
                "Failed to start foreground service (app may be in background): ${t.javaClass.simpleName}",
                t
            )
        }
    }

    private fun stopExportForegroundService() {
        val intent = Intent(appContext, MediaProcessingForegroundService::class.java)
        try {
            appContext.stopService(intent)
        } catch (t: Throwable) {
            android.util.Log.e("VideoExportPlugin", "Failed to stop foreground service", t)
        }
    }

    private fun updateForegroundServicePhase(phase: String) {
        try {
            MediaProcessingForegroundService.updateNotificationPhaseAndProgress(appContext, phase)
        } catch (t: Throwable) {
            android.util.Log.e("VideoExportPlugin", "Failed to update foreground service phase", t)
        }
    }

    private fun acquireForegroundService(phase: String = "exporting") {
        val newCount = activeExportCount.incrementAndGet()
        mainHandler.removeCallbacks(stopForegroundServiceRunnable)
        if (newCount == 1) {
            // Don't overwrite AI analysis notification when user is waiting for AI.
            if (mediaProcessingWakeLockCount.get() > 0) return
            if (Looper.myLooper() == Looper.getMainLooper()) {
                startExportForegroundService(phase)
            } else {
                mainHandler.post { startExportForegroundService(phase) }
            }
        }
    }

    private fun releaseForegroundService() {
        val current = activeExportCount.decrementAndGet()
        if (current <= 0) {
            activeExportCount.set(0)
            mainHandler.removeCallbacks(stopForegroundServiceRunnable)
            // Delay stop to avoid start/stop races and ensure notification is visible for fast tasks.
            mainHandler.postDelayed(stopForegroundServiceRunnable, 3000L)
        }
    }

    private fun isUnderRoot(path: String, root: String): Boolean {
        val normalizedPath = if (path.endsWith("/")) path else "$path/"
        val normalizedRoot = if (root.endsWith("/")) root else "$root/"
        return normalizedPath.startsWith(normalizedRoot)
    }

    private fun isAllowedOutputPath(path: String): Boolean {
        return try {
            val canonical = java.io.File(path).canonicalPath
            val roots = buildList {
                add(appContext.cacheDir.canonicalPath)
                add(appContext.filesDir.canonicalPath)
                appContext.externalCacheDir?.canonicalPath?.let { add(it) }
                appContext.getExternalFilesDir(null)?.canonicalPath?.let { add(it) }
            }
            roots.any { root -> isUnderRoot(canonical, root) }
        } catch (_: Exception) {
            false
        }
    }

    private fun splitError(err: String?): Pair<String, String> {
        if (err.isNullOrBlank()) return Pair("E_UNKNOWN", "Export failed")
        val idx = err.indexOf('|')
        if (idx <= 0) return Pair("E_UNKNOWN", err)
        val code = err.substring(0, idx).ifBlank { "E_UNKNOWN" }
        val message = err.substring(idx + 1).ifBlank { "Export failed" }
        return Pair(code, message)
    }

    private val methodChannel = MethodChannel(messenger, "com.neosenth.vihi/video_export").apply {
        setMethodCallHandler(this@VideoExportPlugin)
    }
    private val eventChannel = EventChannel(messenger, "com.neosenth.vihi/video_export_progress").apply {
        setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                progressSink = events
            }
            override fun onCancel(arguments: Any?) {
                progressSink = null
            }
        })
    }
    private val thumbnailEventChannel = EventChannel(messenger, "com.neosenth.vihi/video_thumbnail_events").apply {
        setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                thumbnailEventSink = events
            }
            override fun onCancel(arguments: Any?) {
                thumbnailEventSink = null
            }
        })
    }
    private val executor: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val thumbnailCancellation = ConcurrentHashMap<String, AtomicBoolean>()

    private val mediaProcessingWakeLockCount = AtomicInteger(0)
    private val stopMediaProcessingServiceRunnable = Runnable {
        if (mediaProcessingWakeLockCount.get() == 0 && activeExportCount.get() == 0) {
            stopExportForegroundService()
        }
    }
    private val mediaProcessingChannel = MethodChannel(messenger, "com.neosenth.vihi/media_processing").apply {
        setMethodCallHandler { call, res ->
            when (call.method) {
                "acquireWakeLock" -> {
                    val phase = call.argument<String>("phase") ?: "ai_processing"
                    val newCount = mediaProcessingWakeLockCount.incrementAndGet()
                    mainHandler.removeCallbacks(stopMediaProcessingServiceRunnable)
                    if (newCount == 1 && activeExportCount.get() == 0) {
                        if (Looper.myLooper() == Looper.getMainLooper()) {
                            startExportForegroundService(phase)
                        } else {
                            mainHandler.post { startExportForegroundService(phase) }
                        }
                    } else {
                        // Always update when media processing acquires; it takes precedence over export.
                        mainHandler.post { updateForegroundServicePhase(phase) }
                    }
                    res.success(true)
                }
                "releaseWakeLock" -> {
                    val current = mediaProcessingWakeLockCount.decrementAndGet()
                    if (current <= 0) {
                        mediaProcessingWakeLockCount.set(0)
                        if (activeExportCount.get() == 0) {
                            mainHandler.removeCallbacks(stopMediaProcessingServiceRunnable)
                            // Delay stop so notification stays visible for fast uploads/processing.
                            mainHandler.postDelayed(stopMediaProcessingServiceRunnable, 3000L)
                        }
                    }
                    res.success(true)
                }
                "updatePhase" -> {
                    val phase = call.argument<String>("phase") ?: "ai_processing"
                    if (mediaProcessingWakeLockCount.get() > 0 || activeExportCount.get() > 0) {
                        if (Looper.myLooper() == Looper.getMainLooper()) {
                            updateForegroundServicePhase(phase)
                        } else {
                            mainHandler.post { updateForegroundServicePhase(phase) }
                        }
                    }
                    res.success(true)
                }
                "updateProgress" -> {
                    val phase = call.argument<String>("phase") ?: "ai_processing"
                    val progress = call.argument<Int>("progress") ?: -1
                    if (mediaProcessingWakeLockCount.get() > 0 || activeExportCount.get() > 0) {
                        mainHandler.post { MediaProcessingForegroundService.updateNotificationPhaseAndProgress(appContext, phase, progress) }
                    }
                    res.success(true)
                }
                else -> res.notImplemented()
            }
        }
    }
    @Volatile
    var progressSink: EventChannel.EventSink? = null
        private set
    @Volatile
    var thumbnailEventSink: EventChannel.EventSink? = null
        private set
    @Volatile
    private var currentSessionId: String? = null
    private val cancelled = AtomicBoolean(false)

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "export" -> {
                val segments = call.argument<List<Map<String, Any?>>>("segments")
                var videoPath: String? = null
                var trimStartMs = 0L
                var trimEndMs = 0L
                val segmentSpecs = mutableListOf<ExportSegment>()
                if (!segments.isNullOrEmpty()) {
                    val first = segments.first()
                    videoPath = first["videoPath"] as? String
                    trimStartMs = ((first["trimStartMs"] as? Number)?.toLong() ?: 0L).coerceAtLeast(0L)
                    trimEndMs = ((first["trimEndMs"] as? Number)?.toLong() ?: 0L).coerceAtLeast(trimStartMs)
                    for (raw in segments) {
                        val path = raw["videoPath"] as? String ?: continue
                        val start = ((raw["trimStartMs"] as? Number)?.toLong() ?: 0L).coerceAtLeast(0L)
                        val end = ((raw["trimEndMs"] as? Number)?.toLong() ?: 0L).coerceAtLeast(start)
                        segmentSpecs.add(ExportSegment(path, start, end))
                    }
                } else {
                    videoPath = call.argument<String>("videoPath")
                    trimStartMs = (call.argument<Number>("trimStartMs")?.toLong() ?: 0L).coerceAtLeast(0L)
                    trimEndMs = (call.argument<Number>("trimEndMs")?.toLong() ?: 0L).coerceAtLeast(trimStartMs)
                    if (!videoPath.isNullOrEmpty()) {
                        segmentSpecs.add(ExportSegment(videoPath!!, trimStartMs, trimEndMs))
                    }
                }
                if (videoPath.isNullOrEmpty()) {
                    result.success(mapOf("error" to mapOf("code" to "E_ARGS", "message" to "videoPath required")))
                    return
                }
                val outputPath = call.argument<String>("outputPath") ?: run {
                    result.success(mapOf("error" to mapOf("code" to "E_ARGS", "message" to "outputPath required")))
                    return
                }
                if (!isAllowedOutputPath(outputPath)) {
                    result.success(
                        mapOf(
                            "error" to mapOf(
                                "code" to "E_PATH",
                                "message" to "outputPath must be inside app sandbox"
                            )
                        )
                    )
                    return
                }
                val exportProfileRaw = call.argument<String>("exportProfile")
                val clientExportId = call.argument<String>("clientExportId")
                val clientAttemptIndex = call.argument<Number>("clientAttemptIndex")?.toInt()
                val overlayPath = call.argument<String>("overlayPath")
                val brightness = (call.argument<Number>("brightness")?.toFloat() ?: 0f)
                val contrast = (call.argument<Number>("contrast")?.toFloat() ?: 1f).coerceIn(0.5f, 2f)
                val filterId = call.argument<String>("filterId")
                val filterMatrix = call.argument<List<Number>>("filterMatrix")
                    ?.map { it.toFloat() }
                val foregroundPhase = call.argument<String>("foregroundPhase") ?: "exporting"
                val expectAudioOutput = call.argument<Boolean>("expectAudioOutput") ?: false
                val musicPath = call.argument<String>("musicPath")
                val voicePath = call.argument<String>("voicePath")
                val muteOriginal = call.argument<Boolean>("muteOriginal") ?: false
                val muteMusic = call.argument<Boolean>("muteMusic") ?: false
                val muteVoiceover = call.argument<Boolean>("muteVoiceover") ?: false
                
                val audioTracksRaw = call.argument<List<Map<String, Any?>>>("audioTracks")
                val audioTracks = audioTracksRaw?.mapNotNull { map ->
                    val path = map["path"] as? String
                    if (path.isNullOrEmpty()) null
                    else AudioTrackSpec(
                        path = path,
                        startMs = ((map["startMs"] as? Number)?.toLong() ?: 0L).coerceAtLeast(0L),
                        endMs = ((map["endMs"] as? Number)?.toLong() ?: 0L).coerceAtLeast(0L),
                        muted = (map["muted"] as? Boolean) ?: false,
                        volume = (map["vol"] as? Number)?.toFloat() ?: 1.0f
                    )
                } ?: emptyList()

                val sessionId = java.util.UUID.randomUUID().toString()
                currentSessionId = sessionId
                cancelled.set(false)
                val originalSink = progressSink
                val sink = object : EventChannel.EventSink {
                    override fun success(event: Any?) {
                        mainHandler.post {
                            if (event is Map<*, *>) {
                                val p = (event["progress"] as? Number)?.toDouble()
                                if (p != null) {
                                    val intProgress = (p * 100).toInt()
                                    // Don't overwrite AI analysis notification when user is waiting for AI.
                                    if (mediaProcessingWakeLockCount.get() == 0) {
                                        MediaProcessingForegroundService.updateNotificationPhaseAndProgress(appContext, foregroundPhase, intProgress)
                                    }
                                }
                            }
                            originalSink?.success(event)
                        }
                    }
                    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                        mainHandler.post {
                            originalSink?.error(errorCode, errorMessage, errorDetails)
                        }
                    }
                    override fun endOfStream() {
                        mainHandler.post {
                            originalSink?.endOfStream()
                        }
                    }
                }
                acquireForegroundService(foregroundPhase)
                executor.execute {
                    val profile = ExportProfile.fromRaw(exportProfileRaw)
                    @Suppress("UNCHECKED_CAST")
                    val argsMap = (call.arguments as? Map<String, Any?>) ?: emptyMap()
                    val exportConfig = ExportConfig.fromArgs(argsMap, profile)
                    try {
                        android.util.Log.d("VideoExportPlugin", "Using modern export engine config=${exportConfig.profileLabel}")
                        val err = AndroidMedia3ExportEngine(
                            appContext = appContext,
                            segmentSpecs = segmentSpecs,
                            outputPath = outputPath,
                            overlayPath = overlayPath,
                            brightness = brightness,
                            contrast = contrast,
                            filterId = filterId,
                            filterMatrix = filterMatrix,
                            musicPath = musicPath,
                            voicePath = voicePath,
                            muteOriginal = muteOriginal || exportConfig.removeAudio,
                            muteMusic = muteMusic || exportConfig.removeAudio,
                            muteVoiceover = muteVoiceover || exportConfig.removeAudio,
                            audioTracks = if (exportConfig.removeAudio) emptyList() else audioTracks,
                            exportConfig = exportConfig,
                            expectAudioOutput = expectAudioOutput,
                            exportSessionId = sessionId,
                            clientExportId = clientExportId,
                            clientAttemptIndex = clientAttemptIndex,
                            progressSink = sink,
                            mainHandler = mainHandler,
                            cancelled = cancelled
                        ).run()
                        if (currentSessionId == sessionId) currentSessionId = null
                        if (err != null && err != "cancelled") {
                            val (code, message) = splitError(err)
                            android.util.Log.e(
                                "VideoExportPlugin",
                                "Export end ERROR code=$code config=${exportConfig.profileLabel} message=$message"
                            )
                            mainHandler.post {
                                sink?.success(
                                    mapOf(
                                        "error" to mapOf(
                                            "code" to code,
                                            "message" to message
                                        )
                                    )
                                )
                            }
                        } else if (cancelled.get()) {
                            android.util.Log.d(
                                "VideoExportPlugin",
                                "Export end CANCELLED config=${exportConfig.profileLabel}"
                            )
                            mainHandler.post { sink?.success(mapOf("cancelled" to true)) }
                        } else {
                            android.util.Log.d(
                                "VideoExportPlugin",
                                "Export end OK config=${exportConfig.profileLabel}"
                            )
                        }
                    } catch (t: Throwable) {
                        if (currentSessionId == sessionId) currentSessionId = null
                        val message = t.message ?: t.javaClass.simpleName
                        android.util.Log.e(
                            "VideoExportPlugin",
                            "Export fatal exception config=${exportConfig.profileLabel} message=$message",
                            t
                        )
                        mainHandler.post {
                            sink?.success(
                                mapOf(
                                    "error" to mapOf(
                                        "code" to "E_EXCEPTION",
                                        "message" to message
                                    )
                                )
                            )
                        }
                    } finally {
                        releaseForegroundService()
                    }
                }
                result.success(mapOf("started" to true, "sessionId" to sessionId))
            }
            "cancelExport" -> {
                cancelled.set(true)
                result.success(null)
            }
            "getVideoDuration" -> {
                val videoPath = call.argument<String>("videoPath") ?: run {
                    result.success(mapOf("error" to "videoPath required"))
                    return
                }
                executor.execute {
                    val durationMs = readVideoDurationMs(videoPath)
                    mainHandler.post {
                        if (durationMs != null && durationMs > 0L) {
                            result.success(mapOf("durationMs" to durationMs))
                        } else {
                            result.success(mapOf("error" to "Video duration unavailable"))
                        }
                    }
                }
            }
            "inspectMedia" -> {
                val path = call.argument<String>("path") ?: run {
                    result.success(mapOf("error" to "path required"))
                    return
                }
                executor.execute {
                    val inspection = inspectLocalMedia(path).toChannelMap()
                    mainHandler.post { result.success(inspection) }
                }
            }
            "extractFrameAtTime" -> {
                val videoPath = call.argument<String>("videoPath") ?: run {
                    result.success(mapOf("error" to "videoPath required"))
                    return
                }
                val timeMs = (call.argument<Number>("timeMs")?.toInt() ?: 0).coerceAtLeast(0)
                val outputPath = call.argument<String>("outputPath") ?: run {
                    result.success(mapOf("error" to "outputPath required"))
                    return
                }
                val overlayPath = call.argument<String>("overlayPath")
                val filterMatrix = call.argument<List<Number>>("filterMatrix")?.map { it.toFloat() }
                val brightness = (call.argument<Number>("brightness")?.toFloat() ?: 0f)
                val contrast = (call.argument<Number>("contrast")?.toFloat() ?: 1f).coerceIn(0.5f, 2f)
                executor.execute {
                    try {
                        val path = extractFrameAtTime(
                            videoPath = videoPath,
                            timeMs = timeMs,
                            outputPath = outputPath,
                            overlayPath = overlayPath,
                            filterMatrix = filterMatrix,
                            brightness = brightness,
                            contrast = contrast
                        )
                        mainHandler.post {
                            result.success(
                                if (path != null) mapOf("path" to path)
                                else mapOf("error" to "Failed to extract frame")
                            )
                        }
                    } catch (e: Exception) {
                        mainHandler.post {
                            result.success(mapOf("error" to (e.message ?: "Extract failed")))
                        }
                    }
                }
            }
            "extractThumbnail" -> {
                val videoPath = call.argument<String>("videoPath") ?: run {
                    result.success(mapOf("error" to "videoPath required"))
                    return
                }
                val outputPath = call.argument<String>("outputPath") ?: run {
                    result.success(mapOf("error" to "outputPath required"))
                    return
                }
                val timeMs = (call.argument<Number>("timeMs")?.toInt() ?: 0).coerceAtLeast(0)
                val quality = (call.argument<Int>("quality") ?: 75)
                val maxHeight = (call.argument<Int>("maxHeight") ?: 0)
                val maxWidth = (call.argument<Int>("maxWidth") ?: 0)
                val filterMatrix = call.argument<List<Number>>("filterMatrix")?.map { it.toFloat() }
                val brightness = (call.argument<Number>("brightness")?.toFloat() ?: 0f).coerceIn(-1f, 1f)
                val contrast = (call.argument<Number>("contrast")?.toFloat() ?: 1f).coerceIn(0.5f, 2f)

                executor.execute {
                    try {
                        val path = extractThumbnail(
                            videoPath = videoPath,
                            timeMs = timeMs,
                            outputPath = outputPath,
                            filterMatrix = filterMatrix,
                            brightness = brightness,
                            contrast = contrast,
                            quality = quality,
                            maxHeight = maxHeight,
                            maxWidth = maxWidth
                        )
                        mainHandler.post {
                            result.success(
                                if (path != null) mapOf("path" to path)
                                else mapOf("error" to "Failed to extract thumbnail")
                            )
                        }
                    } catch (e: Exception) {
                        mainHandler.post {
                            result.success(mapOf("error" to (e.message ?: "Thumbnail failed")))
                        }
                    }
                }
            }
            "batchExtractThumbnails" -> {
                val videoPath = call.argument<String>("videoPath") ?: run {
                    result.success(mapOf("error" to "videoPath required"))
                    return
                }
                val requests = call.argument<List<Map<String, Any?>>>("requests") ?: run {
                    result.success(mapOf("error" to "requests required"))
                    return
                }
                executor.execute {
                    try {
                        val paths = batchExtractThumbnails(
                            videoPath = videoPath,
                            requests = requests
                        )
                        mainHandler.post {
                            result.success(mapOf("paths" to paths))
                        }
                    } catch (e: Exception) {
                        mainHandler.post {
                            result.success(mapOf("error" to (e.message ?: "Batch thumbnail failed")))
                        }
                    }
                }
            }
            "streamExtractThumbnails" -> {
                val videoPath = call.argument<String>("videoPath") ?: run {
                    result.success(mapOf("error" to "videoPath required"))
                    return
                }
                val requestId = call.argument<String>("requestId") ?: java.util.UUID.randomUUID().toString()
                val requests = call.argument<List<Map<String, Any?>>>("requests") ?: run {
                    result.success(mapOf("error" to "requests required"))
                    return
                }
                val token = AtomicBoolean(false)
                thumbnailCancellation[requestId] = token
                result.success(mapOf("started" to true, "requestId" to requestId))
                executor.execute {
                    try {
                        streamExtractThumbnails(
                            videoPath = videoPath,
                            requestId = requestId,
                            requests = requests,
                            isCancelled = { token.get() },
                            onThumbnail = { event ->
                                mainHandler.post {
                                    thumbnailEventSink?.success(event)
                                }
                            }
                        )
                    } catch (e: Exception) {
                        mainHandler.post {
                            thumbnailEventSink?.success(
                                mapOf(
                                    "type" to "thumbnail",
                                    "requestId" to requestId,
                                    "error" to (e.message ?: "Streaming thumbnail extraction failed")
                                )
                            )
                        }
                    } finally {
                        thumbnailCancellation.remove(requestId)
                        mainHandler.post {
                            thumbnailEventSink?.success(
                                mapOf(
                                    "type" to "thumbnail",
                                    "requestId" to requestId,
                                    "done" to true
                                )
                            )
                        }
                    }
                }
            }
            "cancelThumbnailExtraction" -> {
                val requestId = call.argument<String>("requestId")
                if (!requestId.isNullOrEmpty()) {
                    thumbnailCancellation[requestId]?.set(true)
                }
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun readVideoDurationMs(videoPath: String): Long? {
        val file = java.io.File(videoPath)
        if (!file.exists() || !file.isFile) return null
        val retriever = MediaMetadataRetriever()
        return try {
            retriever.setDataSource(videoPath)
            retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull()
        } catch (_: Exception) {
            null
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }
}
