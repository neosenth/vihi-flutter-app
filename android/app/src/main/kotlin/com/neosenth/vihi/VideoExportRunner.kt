package com.neosenth.vihi

import android.graphics.SurfaceTexture
import android.media.MediaCodec
import android.os.Build
import android.os.Handler
import android.media.MediaCodecInfo
import android.media.MediaCodecList
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import android.opengl.GLES20
import android.os.SystemClock
import android.util.Log
import android.view.Surface
import io.flutter.plugin.common.EventChannel
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.atomic.AtomicBoolean

private const val TAG = "VideoExportRunner"
private const val I_FRAME_INTERVAL = 1

enum class ExportProfile(
    val width: Int,
    val height: Int,
    val bitrate: Int,
    val frameRate: Int,
    val segmentStallTimeoutMs: Long
) {
    ULTRA(1080, 1920, 8_000_000, 30, 6000L),
    BALANCED(720, 1280, 5_000_000, 30, 9000L),
    SAFE(540, 960, 2_500_000, 24, 12000L);

    companion object {
        fun fromRaw(raw: String?): ExportProfile {
            return when (raw?.lowercase()) {
                "safe" -> SAFE
                "balanced" -> BALANCED
                else -> ULTRA
            }
        }
    }
}

data class ExportSegment(
    val videoPath: String,
    val trimStartMs: Long,
    val trimEndMs: Long
)

data class AudioTrackSpec(
    val path: String,
    val startMs: Long,
    val endMs: Long,
    val muted: Boolean,
    val volume: Float
)

/**
 * Runs native video export on a background thread.
 * Video: MediaExtractor → MediaCodec decoder → SurfaceTexture → OpenGL (scale+pad, overlay, brightness/contrast) → MediaCodec encoder → MediaMuxer.
 * Audio: extract (video + optional music + voice) → decode to PCM → resample/mix → AAC encode → mux.
 */
class VideoExportRunner(
    private val videoPath: String,
    private val trimStartMs: Long,
    private val trimEndMs: Long,
    private val segments: List<ExportSegment>? = null,
    private val outputPath: String,
    private val overlayPath: String?,
    private val brightness: Float,
    private val contrast: Float,
    private val musicPath: String?,
    private val voicePath: String?,
    private val muteOriginal: Boolean,
    private val muteMusic: Boolean,
    private val muteVoiceover: Boolean,
    private val audioTracks: List<AudioTrackSpec> = emptyList(),
    private val exportProfile: ExportProfile = ExportProfile.ULTRA,
    private val progressSink: EventChannel.EventSink?,
    private val mainHandler: Handler,
    private val cancelled: AtomicBoolean
) {
    private val targetWidth = exportProfile.width
    private val targetHeight = exportProfile.height
    private val bitrate = exportProfile.bitrate
    private val frameRate = exportProfile.frameRate
    private val segmentStallTimeoutMs = exportProfile.segmentStallTimeoutMs
    private val exportStartElapsedMs = SystemClock.elapsedRealtime()

    private fun fail(code: String, message: String): String = "$code|$message"
    private fun telemetry(
        stage: String,
        status: String,
        code: String? = null,
        details: Map<String, Any?> = emptyMap()
    ) {
        val payload = mutableMapOf<String, Any?>(
            "type" to "telemetry",
            "platform" to "android",
            "stage" to stage,
            "status" to status,
            "profile" to exportProfile.name.lowercase(),
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
            "sdkInt" to Build.VERSION.SDK_INT,
            "elapsedMs" to (SystemClock.elapsedRealtime() - exportStartElapsedMs)
        )
        if (!code.isNullOrEmpty()) payload["code"] = code
        payload.putAll(details)
        mainHandler.post { progressSink?.success(payload) }
    }

    private val segmentSpecs: List<ExportSegment> = if (!segments.isNullOrEmpty()) {
        segments.filter { it.videoPath.isNotEmpty() }
            .mapNotNull {
                val start = it.trimStartMs.coerceAtLeast(0L)
                val end = it.trimEndMs.coerceAtLeast(start)
                if (end <= start) null else ExportSegment(it.videoPath, start, end)
            }
    } else {
        buildList {
            val start = trimStartMs.coerceAtLeast(0L)
            val end = trimEndMs.coerceAtLeast(start)
            if (end > start && videoPath.isNotEmpty()) {
                add(
                    ExportSegment(
                        videoPath = videoPath,
                        trimStartMs = start,
                        trimEndMs = end
                    )
                )
            }
        }
    }
    private val trimDurationMs = segmentSpecs.sumOf {
        (it.trimEndMs - it.trimStartMs)
    }.coerceAtLeast(1L)
    private val trimDurationUs = trimDurationMs * 1000L

    private fun normalizeStrictlyMonotonicPts(
        candidatePtsUs: Long,
        lastPtsUs: Long
    ): Long {
        if (lastPtsUs < 0L) return candidatePtsUs.coerceAtLeast(0L)
        return candidatePtsUs.coerceAtLeast(lastPtsUs + 1L)
    }

    /**
     * Drains available encoder output (non-blocking). When muxer and track index are set,
     * writes directly to muxer to avoid buffering all video in memory (long-export safety).
     */
    private fun drainEncoder(
        encoder: MediaCodec,
        bufferInfo: MediaCodec.BufferInfo,
        formatRef: Array<MediaFormat?>,
        durationUs: Long,
        progressSink: EventChannel.EventSink?,
        mainHandler: Handler,
        lastProgressReport: Double,
        muxer: MediaMuxer?,
        muxerStartedRef: Array<Boolean>,
        videoTrackIndexRef: Array<Int>,
        audioFormat: MediaFormat?,
        audioTrackIndexRef: Array<Int>
    ): Double {
        var lastReport = lastProgressReport
        while (true) {
            val outIndex = encoder.dequeueOutputBuffer(bufferInfo, 0)
            when {
                outIndex == MediaCodec.INFO_TRY_AGAIN_LATER -> return lastReport
                outIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> formatRef[0] = encoder.outputFormat
                outIndex == MediaCodec.INFO_OUTPUT_BUFFERS_CHANGED -> { }
                outIndex >= 0 -> {
                    if (formatRef[0] != null && !muxerStartedRef[0] && muxer != null) {
                        videoTrackIndexRef[0] = muxer.addTrack(formatRef[0]!!)
                        audioTrackIndexRef[0] = if (audioFormat != null) muxer.addTrack(audioFormat) else -1
                        muxer.start()
                        muxerStartedRef[0] = true
                    }
                    if (bufferInfo.size > 0 && muxerStartedRef[0] && muxer != null) {
                        val buf = encoder.getOutputBuffer(outIndex)!!
                        buf.position(bufferInfo.offset)
                        buf.limit(bufferInfo.offset + bufferInfo.size)
                        muxer.writeSampleData(videoTrackIndexRef[0], buf, bufferInfo)
                    }
                    encoder.releaseOutputBuffer(outIndex, false)
                    if ((bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) return lastReport
                    val progress = (bufferInfo.presentationTimeUs.toDouble() / durationUs).coerceIn(0.0, 1.0)
                    if (progress - lastReport >= 0.01) {
                        lastReport = progress
                        mainHandler.post { progressSink?.success(mapOf("progress" to progress)) }
                    }
                }
            }
        }
    }

    /**
     * Builds one normalized "original audio timeline" by decoding each segment's own source
     * audio, resampling each segment to 44.1k stereo for its trimmed duration, then concatenating.
     */
    private fun buildOriginalTimelinePcm(
        segmentSpecs: List<ExportSegment>,
        cancelled: AtomicBoolean
    ): Triple<ByteBuffer, Int, Int>? {
        val normalizedSegments = mutableListOf<ByteBuffer>()
        var totalBytes = 0
        for (seg in segmentSpecs) {
            if (cancelled.get()) return null
            val segStartUs = seg.trimStartMs * 1000L
            val segDurationUs = (seg.trimEndMs - seg.trimStartMs).coerceAtLeast(1L) * 1000L
            val decoded = decodeAudioToPcm(seg.videoPath, segStartUs, segDurationUs, cancelled) ?: continue
            val normalized = resampleAndMix(
                segments = listOf(decoded),
                volumes = listOf(1f),
                durationUs = segDurationUs,
                cancelled = cancelled
            ) ?: continue
            normalized.rewind()
            totalBytes += normalized.remaining()
            normalizedSegments.add(normalized)
        }
        if (totalBytes <= 0) return null
        val timeline = ByteBuffer.allocate(totalBytes).order(ByteOrder.nativeOrder())
        normalizedSegments.forEach { segment ->
            val copy = segment.duplicate()
            copy.rewind()
            timeline.put(copy)
        }
        timeline.flip()
        // AudioPipeline output format (OUT_SAMPLE_RATE/OUT_CHANNELS) is fixed at 44.1k stereo.
        return Triple(timeline, 44_100, 2)
    }

    fun run(): String? {
        if (cancelled.get()) return null
        var encoder: MediaCodec? = null
        var muxer: MediaMuxer? = null
        var muxerStarted = false
        var encoderSurface: Surface? = null
        var decoderSurface: Surface? = null
        var surfaceTexture: SurfaceTexture? = null
        var videoTextureId = 0

        try {
            telemetry("export", "start")
            if (segmentSpecs.isEmpty()) return fail("E_INVALID_TRIM", "No valid segments provided")
            for (seg in segmentSpecs) {
                val inputFile = File(seg.videoPath)
                if (!inputFile.exists()) return fail("E_NOT_FOUND", "Video file not found: ${seg.videoPath}")
            }

            var audioFormat: MediaFormat? = null
            val audioSamples = mutableListOf<Sample>()
            val hasMusic = (musicPath != null && musicPath.isNotEmpty() && !muteMusic)
            val hasVoice = (voicePath != null && voicePath.isNotEmpty() && !muteVoiceover)
            val hasExtraTracks = audioTracks.isNotEmpty()
            val hasAnyAudio = (!muteOriginal) || hasMusic || hasVoice || hasExtraTracks

            if (hasAnyAudio && !cancelled.get()) {
                val segments = mutableListOf<Triple<ByteBuffer, Int, Int>>()
                val volumes = mutableListOf<Float>()
                val offsetsUs = mutableListOf<Long>()
                
                // 1. Original audio from video segments
                if (!muteOriginal) {
                    buildOriginalTimelinePcm(segmentSpecs, cancelled)?.let {
                        segments.add(it)
                        volumes.add(1f)
                        offsetsUs.add(0L)
                    }
                }

                // 2. Legacy music track
                if (hasMusic && !cancelled.get()) {
                     decodeAudioToPcm(musicPath!!, 0L, trimDurationUs, cancelled)?.let { 
                         segments.add(it)
                         volumes.add(1f)
                         offsetsUs.add(0L)
                     }
                }

                // 3. Legacy voice track
                if (hasVoice && !cancelled.get()) {
                     decodeAudioToPcm(voicePath!!, 0L, trimDurationUs, cancelled)?.let { 
                         segments.add(it)
                         volumes.add(1f)
                         offsetsUs.add(0L)
                     }
                }

                // 4. New multi-track audio
                for (track in audioTracks) {
                    if (cancelled.get()) break
                    if (track.muted) continue
                    if (track.path.isEmpty()) continue
                    val trackStartUs = track.startMs * 1000L
                    val trackEndUs = track.endMs * 1000L
                    val trackDurationUs = (trackEndUs - trackStartUs).coerceAtLeast(0L)
                    if (trackDurationUs <= 0) continue
                    if (trackStartUs >= trimDurationUs) continue

                    val decoded = decodeAudioToPcm(track.path, 0L, trackDurationUs, cancelled) ?: continue
                    segments.add(Triple(decoded.first, decoded.second, decoded.third))
                    volumes.add(track.volume)
                    offsetsUs.add(trackStartUs)
                }

                if (segments.isNotEmpty() && !cancelled.get()) {
                    resampleAndMix(
                        segments = segments,
                        volumes = volumes,
                        durationUs = trimDurationUs,
                        cancelled = cancelled,
                        offsetsUs = offsetsUs
                    )?.let { mixedPcm ->
                        encodePcmToAac(mixedPcm, trimDurationUs, cancelled)?.let { (format, encSamples) ->
                            audioFormat = format
                            encSamples.forEach { aes -> audioSamples.add(Sample(1, aes.buffer, aes.info)) }
                        }
                    }
                }
                if (!cancelled.get() && hasAnyAudio && (audioFormat == null || audioSamples.isEmpty())) {
                    return fail("E_AUDIO", "Failed to produce audio track")
                }
            }

            val encoderResult = createVideoEncoderWithFallback()
            encoder = encoderResult.first ?: return encoderResult.second!!
            encoderSurface = encoder.createInputSurface()
            encoder.start()

            val egl = EglCore(encoderSurface!!)
            egl.makeCurrent()
            val texIds = IntArray(1)
            GLES20.glGenTextures(1, texIds, 0)
            videoTextureId = texIds[0]
            GLES20.glBindTexture(android.opengl.GLES11Ext.GL_TEXTURE_EXTERNAL_OES, videoTextureId)
            GLES20.glTexParameteri(android.opengl.GLES11Ext.GL_TEXTURE_EXTERNAL_OES, GLES20.GL_TEXTURE_MIN_FILTER, GLES20.GL_LINEAR)
            GLES20.glTexParameteri(android.opengl.GLES11Ext.GL_TEXTURE_EXTERNAL_OES, GLES20.GL_TEXTURE_MAG_FILTER, GLES20.GL_LINEAR)
            GLES20.glBindTexture(android.opengl.GLES11Ext.GL_TEXTURE_EXTERNAL_OES, 0)

            surfaceTexture = SurfaceTexture(videoTextureId).apply {
                setDefaultBufferSize(targetWidth, targetHeight)
            }
            decoderSurface = Surface(surfaceTexture)
            val glDrawer = VideoGlDrawer(videoTextureId, surfaceTexture!!, overlayPath, brightness, contrast)
            glDrawer.surfaceCreated()

            muxer = MediaMuxer(outputPath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
            val videoOutputFormatRef = arrayOf<MediaFormat?>(null)
            val muxerStartedRef = arrayOf(false)
            val videoTrackIndexRef = arrayOf(-1)
            val audioTrackIndexRef = arrayOf(-1)
            var lastProgressReport = 0.0
            val encoderBufferInfo = MediaCodec.BufferInfo()
            var segmentOffsetUs = 0L
            var lastQueuedVideoPtsUs = -1L
            var lastRenderedVideoPtsUs = -1L
            for (seg in segmentSpecs) {
                if (cancelled.get()) break
                telemetry(
                    stage = "segment",
                    status = "start",
                    details = mapOf(
                        "pathHash" to seg.videoPath.hashCode(),
                        "startMs" to seg.trimStartMs,
                        "endMs" to seg.trimEndMs
                    )
                )
                var segmentExtractor: MediaExtractor? = null
                var segmentDecoder: MediaCodec? = null
                val segStartUs = seg.trimStartMs * 1000L
                val segEndUs = seg.trimEndMs * 1000L
                val segDurationUs = (segEndUs - segStartUs).coerceAtLeast(1L)
                var segmentFramesRendered = 0
                var segmentSamplesQueued = 0
                var lastActivityAtMs = System.currentTimeMillis()
                Log.d(
                    TAG,
                    "segment start path=${seg.videoPath} startMs=${seg.trimStartMs} endMs=${seg.trimEndMs}"
                )

                try {
                    segmentExtractor = MediaExtractor()
                    segmentExtractor.setDataSource(seg.videoPath)
                    var videoTrackIndex = -1
                    for (i in 0 until segmentExtractor.trackCount) {
                        val format = segmentExtractor.getTrackFormat(i)
                        val mime = format.getString(MediaFormat.KEY_MIME) ?: continue
                        if (mime.startsWith("video/")) {
                            videoTrackIndex = i
                            break
                        }
                    }
                    if (videoTrackIndex < 0) return fail("E_NO_VIDEO_TRACK", "No video track found: ${seg.videoPath}")
                    segmentExtractor.selectTrack(videoTrackIndex)
                    val videoFormat = segmentExtractor.getTrackFormat(videoTrackIndex)
                    val mime = videoFormat.getString(MediaFormat.KEY_MIME) ?: return fail("E_NO_MIME", "No MIME type")
                    val videoWidth = videoFormat.getInteger(MediaFormat.KEY_WIDTH)
                    val videoHeight = videoFormat.getInteger(MediaFormat.KEY_HEIGHT)
                    val rotation = if (videoFormat.containsKey(MediaFormat.KEY_ROTATION)) {
                        videoFormat.getInteger(MediaFormat.KEY_ROTATION)
                    } else {
                        0
                    }
                    surfaceTexture!!.setDefaultBufferSize(videoWidth, videoHeight)
                    glDrawer.setVideoSize(videoWidth, videoHeight, rotation)
                    segmentDecoder = MediaCodec.createDecoderByType(mime)
                    segmentDecoder.configure(videoFormat, decoderSurface, null, 0)
                    segmentDecoder.start()
                    segmentExtractor.seekTo(segStartUs, MediaExtractor.SEEK_TO_CLOSEST_SYNC)

                    var inputDone = false
                    var outputDone = false
                    while (!outputDone && !cancelled.get()) {
                        val nowMs = System.currentTimeMillis()
                        if (inputDone && (nowMs - lastActivityAtMs) > segmentStallTimeoutMs) {
                            return fail("E_STALL", "Segment decode stalled for ${segmentStallTimeoutMs}ms")
                        }
                        lastProgressReport = drainEncoder(
                            encoder, encoderBufferInfo, videoOutputFormatRef, trimDurationUs,
                            progressSink, mainHandler, lastProgressReport,
                            muxer, muxerStartedRef, videoTrackIndexRef, audioFormat, audioTrackIndexRef
                        )

                        if (!inputDone) {
                            val inputIndex = segmentDecoder.dequeueInputBuffer(10_000)
                            if (inputIndex >= 0) {
                                val buffer = segmentDecoder.getInputBuffer(inputIndex) ?: break
                                val sampleSize = segmentExtractor.readSampleData(buffer, 0)
                                val sampleTime = segmentExtractor.sampleTime
                                if (sampleSize < 0 || sampleTime < 0 || sampleTime >= segEndUs) {
                                    segmentDecoder.queueInputBuffer(inputIndex, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                                    inputDone = true
                                    lastActivityAtMs = nowMs
                                } else {
                                    if (sampleTime < segStartUs) {
                                        segmentExtractor.advance()
                                        lastActivityAtMs = nowMs
                                        continue
                                    }
                                    val rawPtsUs = (sampleTime - segStartUs + segmentOffsetUs).coerceAtLeast(0L)
                                    val normalizedPtsUs = normalizeStrictlyMonotonicPts(rawPtsUs, lastQueuedVideoPtsUs)
                                    segmentDecoder.queueInputBuffer(inputIndex, 0, sampleSize, normalizedPtsUs, 0)
                                    lastQueuedVideoPtsUs = normalizedPtsUs
                                    segmentSamplesQueued++
                                    segmentExtractor.advance()
                                    lastActivityAtMs = nowMs
                                }
                            }
                        }

                        val bufferInfo = MediaCodec.BufferInfo()
                        val outputIndex = segmentDecoder.dequeueOutputBuffer(bufferInfo, 10_000)
                        when {
                            outputIndex == MediaCodec.INFO_TRY_AGAIN_LATER -> { }
                            outputIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> { }
                            outputIndex == MediaCodec.INFO_OUTPUT_BUFFERS_CHANGED -> { }
                            outputIndex >= 0 -> {
                                val doRender = bufferInfo.size != 0
                                if (doRender) {
                                    segmentDecoder.releaseOutputBuffer(outputIndex, true)
                                    surfaceTexture!!.updateTexImage()
                                    surfaceTexture!!.getTransformMatrix(glDrawer.getTextureMatrix())
                                    egl.makeCurrent()
                                    glDrawer.drawFrame()
                                    val renderPtsUs = normalizeStrictlyMonotonicPts(
                                        bufferInfo.presentationTimeUs,
                                        lastRenderedVideoPtsUs
                                    )
                                    lastRenderedVideoPtsUs = renderPtsUs
                                    egl.setPresentationTimeUs(renderPtsUs)
                                    egl.swapBuffers()
                                    segmentFramesRendered++
                                    lastActivityAtMs = nowMs
                                } else {
                                    segmentDecoder.releaseOutputBuffer(outputIndex, false)
                                    lastActivityAtMs = nowMs
                                }
                                if ((bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                                    outputDone = true
                                    lastActivityAtMs = nowMs
                                }
                            }
                        }
                    }
                    if (segmentFramesRendered <= 0) {
                        return fail("E_NO_FRAMES", "Segment produced no decodable frames")
                    }
                    Log.d(
                        TAG,
                        "segment done queued=$segmentSamplesQueued rendered=$segmentFramesRendered"
                    )
                    telemetry(
                        stage = "segment",
                        status = "ok",
                        details = mapOf(
                            "queuedSamples" to segmentSamplesQueued,
                            "renderedFrames" to segmentFramesRendered
                        )
                    )
                } finally {
                    try {
                        segmentDecoder?.stop()
                    } catch (_: Exception) { }
                    segmentDecoder?.release()
                    segmentExtractor?.release()
                }
                segmentOffsetUs += segDurationUs
            }
            decoderSurface?.release()
            decoderSurface = null
            surfaceTexture?.release()
            surfaceTexture = null

            if (muxerStartedRef[0]) muxerStarted = true
            encoder.signalEndOfInputStream()
            while (true) {
                val outIndex = encoder.dequeueOutputBuffer(encoderBufferInfo, 10_000)
                when {
                    outIndex == MediaCodec.INFO_TRY_AGAIN_LATER -> { }
                    outIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        videoOutputFormatRef[0] = encoder.outputFormat
                    }
                    outIndex >= 0 -> {
                        if (videoOutputFormatRef[0] != null && !muxerStartedRef[0] && muxer != null) {
                            videoTrackIndexRef[0] = muxer.addTrack(videoOutputFormatRef[0]!!)
                            audioTrackIndexRef[0] = if (audioFormat != null) muxer.addTrack(audioFormat) else -1
                            muxer.start()
                            muxerStartedRef[0] = true
                        }
                        if (encoderBufferInfo.size > 0 && muxerStartedRef[0] && muxer != null) {
                            val buf = encoder.getOutputBuffer(outIndex)!!
                            buf.position(encoderBufferInfo.offset)
                            buf.limit(encoderBufferInfo.offset + encoderBufferInfo.size)
                            muxer.writeSampleData(videoTrackIndexRef[0], buf, encoderBufferInfo)
                        }
                        encoder.releaseOutputBuffer(outIndex, false)
                        if ((encoderBufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) break
                        val progress = (encoderBufferInfo.presentationTimeUs.toDouble() / trimDurationUs).coerceIn(0.0, 1.0)
                        if (progress - lastProgressReport >= 0.01) {
                            lastProgressReport = progress
                            mainHandler.post { progressSink?.success(mapOf("progress" to progress)) }
                        }
                    }
                }
            }

            muxerStarted = muxerStartedRef[0]
            if (!muxerStartedRef[0]) {
                File(outputPath).takeIf { it.exists() }?.delete()
                return fail("E_CODEC", "Encoder did not produce video format")
            }
            if (audioTrackIndexRef[0] >= 0 && audioSamples.isNotEmpty()) {
                audioSamples.forEach { s ->
                    s.buffer.position(0)
                    s.buffer.limit(s.info.size)
                    muxer.writeSampleData(audioTrackIndexRef[0], s.buffer, s.info)
                }
            }

            muxer.stop()
            muxer.release()
            muxer = null
            encoder.release()
            encoder = null
            encoderSurface?.release()
            encoderSurface = null
            egl.release()
            val outFile = File(outputPath)
            if (!outFile.exists() || outFile.length() <= 0L) {
                telemetry("export", "error", "E_OUTPUT_INVALID")
                return fail("E_OUTPUT_INVALID", "Export completed but output file is missing or empty")
            }

            telemetry(
                stage = "export",
                status = "ok",
                details = mapOf(
                    "outputBytes" to outFile.length(),
                    "width" to targetWidth,
                    "height" to targetHeight,
                    "fps" to frameRate,
                    "bitrate" to bitrate
                )
            )
            mainHandler.post { progressSink?.success(mapOf("path" to outputPath)) }
            return null
        } catch (e: Exception) {
            Log.e(TAG, "Export failed", e)
            File(outputPath).takeIf { it.exists() }?.delete()
            telemetry("export", "error", "E_EXCEPTION", mapOf("message" to (e.message ?: "Export failed")))
            return fail("E_EXCEPTION", e.message ?: "Export failed")
        } finally {
            decoderSurface?.release()
            surfaceTexture?.release()
            encoder?.stop()
            encoder?.release()
            encoderSurface?.release()
            if (muxerStarted) {
                try {
                    muxer?.stop()
                } catch (e: Exception) {
                    Log.w(TAG, "Muxer stop failed in finally", e)
                }
            }
            muxer?.release()
        }
    }

    /**
     * Tries hardware AVC first, then generic AVC, then HEVC fallbacks on API 24+.
     * Returns (codec, null) on success or (null, errorMessage) on failure.
     */
    private fun createVideoEncoderWithFallback(): Pair<MediaCodec?, String?> {
        val avcHw = tryCreateEncoder(
            mime = MediaFormat.MIMETYPE_VIDEO_AVC,
            codecName = selectEncoderName(MediaFormat.MIMETYPE_VIDEO_AVC, hardwareOnly = true),
        )
        if (avcHw.first != null) return avcHw

        val avcAny = tryCreateEncoder(
            mime = MediaFormat.MIMETYPE_VIDEO_AVC,
            codecName = null,
        )
        if (avcAny.first != null) return avcAny

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val hevcHw = tryCreateEncoder(
                mime = MediaFormat.MIMETYPE_VIDEO_HEVC,
                codecName = selectEncoderName(MediaFormat.MIMETYPE_VIDEO_HEVC, hardwareOnly = true),
            )
            if (hevcHw.first != null) return hevcHw

            val hevcAny = tryCreateEncoder(
                mime = MediaFormat.MIMETYPE_VIDEO_HEVC,
                codecName = null,
            )
            if (hevcAny.first != null) return hevcAny
        }
        return Pair(
            null,
            fail(
                "E_CODEC_UNSUPPORTED",
                "Unsupported codec: ${avcHw.second ?: avcAny.second ?: "encoder failed"}"
            )
        )
    }

    private fun isSoftwareCodec(name: String): Boolean {
        val n = name.lowercase()
        return n.contains("omx.google") || n.contains("c2.android") || n.contains(".sw.") || n.contains("software")
    }

    private fun selectEncoderName(mime: String, hardwareOnly: Boolean): String? {
        return try {
            val list = MediaCodecList(MediaCodecList.ALL_CODECS)
            list.codecInfos
                .asSequence()
                .filter { it.isEncoder }
                .filter { info ->
                    info.supportedTypes.any { it.equals(mime, ignoreCase = true) }
                }
                .map { it.name }
                .filter { name -> !hardwareOnly || !isSoftwareCodec(name) }
                .firstOrNull()
        } catch (_: Exception) {
            null
        }
    }

    private fun buildEncoderFormat(
        mime: String,
        desiredBitrate: Int,
        desiredFrameRate: Int,
        codecName: String?
    ): MediaFormat {
        var finalBitrate = desiredBitrate
        var finalFrameRate = desiredFrameRate
        if (codecName != null) {
            try {
                val info = MediaCodecList(MediaCodecList.ALL_CODECS).codecInfos.firstOrNull { it.name == codecName }
                if (info != null) {
                    val caps = info.getCapabilitiesForType(mime)
                    val videoCaps = caps.videoCapabilities
                    finalBitrate = desiredBitrate.coerceIn(
                        videoCaps.bitrateRange.lower,
                        videoCaps.bitrateRange.upper
                    )
                    if (!videoCaps.areSizeAndRateSupported(targetWidth, targetHeight, desiredFrameRate.toDouble())) {
                        val frRange = videoCaps.getSupportedFrameRatesFor(targetWidth, targetHeight)
                        finalFrameRate = frRange.upper.toInt().coerceAtLeast(15).coerceAtMost(desiredFrameRate)
                    }
                }
            } catch (e: Exception) {
                Log.w(TAG, "Could not query codec capabilities for $codecName", e)
            }
        }

        return MediaFormat.createVideoFormat(mime, targetWidth, targetHeight).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface)
            setInteger(MediaFormat.KEY_BIT_RATE, finalBitrate)
            setInteger(MediaFormat.KEY_FRAME_RATE, finalFrameRate)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, I_FRAME_INTERVAL)
        }
    }

    private fun tryCreateEncoder(mime: String, codecName: String?): Pair<MediaCodec?, String?> {
        val codecLabel = codecName ?: "default"
        return try {
            val format = buildEncoderFormat(
                mime = mime,
                desiredBitrate = bitrate,
                desiredFrameRate = frameRate,
                codecName = codecName
            )
            val codec = if (codecName != null) {
                MediaCodec.createByCodecName(codecName)
            } else {
                MediaCodec.createEncoderByType(mime)
            }
            codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            Pair(codec, null)
        } catch (e: Exception) {
            Log.w(TAG, "Encoder init failed mime=$mime codec=$codecLabel", e)
            Pair(null, e.message ?: "encoder failed")
        }
    }

    private data class Sample(val trackIndex: Int, val buffer: ByteBuffer, val info: MediaCodec.BufferInfo)
}
