package com.neosenth.vihi

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.BinaryMessenger
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Native video export. Replaces FFmpeg with MediaCodec/MediaMuxer.
 * Channel: com.neosenth.vihi/video_export
 * EventChannel: com.neosenth.vihi/video_export_progress (progress 0..1, path, error, cancelled)
 */
class VideoExportPlugin(messenger: BinaryMessenger) : MethodCallHandler {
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
    private val executor: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile
    var progressSink: EventChannel.EventSink? = null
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
                    result.success(mapOf("error" to "videoPath required"))
                    return
                }
                val outputPath = call.argument<String>("outputPath") ?: run {
                    result.success(mapOf("error" to "outputPath required"))
                    return
                }
                val overlayPath = call.argument<String>("overlayPath")
                val brightness = (call.argument<Number>("brightness")?.toFloat() ?: 0f)
                val contrast = (call.argument<Number>("contrast")?.toFloat() ?: 1f).coerceIn(0.1f, 4f)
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
                val sink = progressSink
                executor.execute {
                    val runner = VideoExportRunner(
                        videoPath = videoPath!!,
                        trimStartMs = trimStartMs,
                        trimEndMs = trimEndMs,
                        segments = segmentSpecs,
                        outputPath = outputPath,
                        overlayPath = overlayPath,
                        brightness = brightness,
                        contrast = contrast,
                        musicPath = musicPath,
                        voicePath = voicePath,
                        muteOriginal = muteOriginal,
                        muteMusic = muteMusic,
                        muteVoiceover = muteVoiceover,
                        audioTracks = audioTracks,
                        progressSink = sink,
                        mainHandler = mainHandler,
                        cancelled = cancelled
                    )
                    val err = runner.run()
                    if (currentSessionId == sessionId) currentSessionId = null
                    if (err != null && err != "cancelled") {
                        mainHandler.post { sink?.success(mapOf("error" to err)) }
                    } else if (cancelled.get()) {
                        mainHandler.post { sink?.success(mapOf("cancelled" to true)) }
                    }
                }
                result.success(mapOf("started" to true, "sessionId" to sessionId))
            }
            "cancelExport" -> {
                cancelled.set(true)
                result.success(null)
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
                val brightness = (call.argument<Number>("brightness")?.toFloat() ?: 0f)
                val contrast = (call.argument<Number>("contrast")?.toFloat() ?: 1f).coerceIn(0.1f, 4f)
                executor.execute {
                    try {
                        val path = extractFrameAtTime(
                            videoPath = videoPath,
                            timeMs = timeMs,
                            outputPath = outputPath,
                            overlayPath = overlayPath,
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

                executor.execute {
                    try {
                        val path = extractThumbnail(
                            videoPath = videoPath,
                            timeMs = timeMs,
                            outputPath = outputPath,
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
            else -> result.notImplemented()
        }
    }
}
