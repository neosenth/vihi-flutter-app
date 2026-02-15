package com.neosenth.vihi

import android.graphics.SurfaceTexture
import android.media.MediaCodec
import android.os.Build
import android.os.Handler
import android.media.MediaCodecInfo
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import android.opengl.GLES20
import android.util.Log
import android.view.Surface
import io.flutter.plugin.common.EventChannel
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.atomic.AtomicBoolean

private const val TAG = "VideoExportRunner"
private const val TARGET_WIDTH = 1080
private const val TARGET_HEIGHT = 1920
private const val BITRATE = 8_000_000
private const val FRAME_RATE = 30
private const val I_FRAME_INTERVAL = 1
private const val SEGMENT_STALL_TIMEOUT_MS = 6000L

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
    private val progressSink: EventChannel.EventSink?,
    private val mainHandler: Handler,
    private val cancelled: AtomicBoolean
) {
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
            if (segmentSpecs.isEmpty()) return "No valid segments provided"
            for (seg in segmentSpecs) {
                val inputFile = File(seg.videoPath)
                if (!inputFile.exists()) return "Video file not found: ${seg.videoPath}"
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
                
                // 1. Original audio from video segments
                if (!muteOriginal) {
                    buildOriginalTimelinePcm(segmentSpecs, cancelled)?.let {
                        segments.add(it)
                        volumes.add(1f)
                    }
                }

                // 2. Legacy music track
                if (hasMusic && !cancelled.get()) {
                     decodeAudioToPcm(musicPath!!, 0L, trimDurationUs, cancelled)?.let { 
                         segments.add(it)
                         volumes.add(1f)
                     }
                }

                // 3. Legacy voice track
                if (hasVoice && !cancelled.get()) {
                     decodeAudioToPcm(voicePath!!, 0L, trimDurationUs, cancelled)?.let { 
                         segments.add(it)
                         volumes.add(1f)
                     }
                }

                // 4. New multi-track audio
                for (track in audioTracks) {
                    if (cancelled.get()) break
                    if (track.muted) continue
                    if (track.path.isEmpty()) continue
                    
                    // The track's start/end times are absolute timeline times in ms.
                    // We need to map them to the export timeline (which starts at 0 relative to trimStartMs?)
                    // Actually, looking at the dart code:
                    // 'startMs': t.startTime.inMilliseconds, 'endMs': t.endTime.inMilliseconds
                    // These are absolute timeline positions.
                    // The export video timeline starts at 0 (relative to the trimmed video).
                    // But wait, the video export produces a video of length (trimEnd - trimStart).
                    // If the user adds an audio track at time T, where is T relative to the video?
                    // The video segments are flattened. 
                    // Let's assume the timeline starts at 0.
                    // If the user's composition has a video from 0 to 10s, and audio from 2s to 5s.
                    // The export should contain that audio from 2s to 5s.
                    // The `trimStartMs` passed to Runner is the trim of the *first segment* if single segment,
                    // or it seems unused if multi-segment?
                    // In `VideoExportNative.dart`:
                    // final trimStartMs = first.trimStart.inMilliseconds;
                    // REVISIT: The `trimStartMs` in Runner seems to be used for the SINGLE video clip case.
                    // For multi-segment, we iterate `segmentSpecs`.
                    // The `audioTracks` times are absolute composition times.
                    // The exported video is the sequence of segments.
                    // If we export the WHOLE composition, the audio tracks should align with 0..totalDuration.
                    // If we export a TRIMMED version (e.g. user selected a range), then we need to offset/clip audio.
                    // Currently `VideoExportNative.dart` calculates `trimStartMs` from the first segment.
                    // But `serializedSegments` contains the list.
                    // Logic check: The export usually exports the *entire* composition logic as seen in the timeline?
                    // Or does it support trimming the whole composition?
                    // The `trimStartMs` arg in `export` seems to come from `composition.primarySegment`. 
                    // If there are multiple segments, `trimStartMs` might be irrelevant or confusing.
                    // However, `audioTracks` from Dart are definitely absolute timeline positions (0 = start of composition).
                    // So we should map them directly to the output timeline 0..duration.
                    
                    // We need to decode the audio file.
                    // `decodeAudioToPcm` takes `startUs` and `durationUs` relative to the AUDIO FILE.
                    // But `audioTracks` has `startMs` (timeline pos) and `endMs` (timeline pos).
                    // It doesn't strictly say which part of the audio file to use, assuming the WHOLE audio file 
                    // is placed at `startMs`? 
                    // Looking at `AudioTrack` domain model: it has `startTime` and `endTime`. 
                    // It does NOT seem to have an inner "trim" of the audio source itself yet.
                    // So we assume the audio file plays from 0 at `startMs`?
                    // OR, does `endTime - startTime` imply the duration?
                    // If the audio file is longer, we truncate? 
                    // Let's assume we play the audio file from its beginning, starting at `track.startMs` on timeline.
                    // And we clip it if `track.endMs` < `track.startMs + fileDuration`.
                    // But wait, `decodeAudioToPcm` extracts a specific range from the source file.
                    // We need to know which part of the source file to play.
                    // If the model lacks inner trim, we assume we play from 0 of source.
                    
                    // We need to padding silence if `track.startMs > 0`.
                    // `decodeAudioToPcm` returns a buffer of the extracted audio.
                    // We can't easily insert silence in `decodeAudioToPcm`.
                    // Instead, we can decode the audio, and then in `resampleAndMix`, we can mix it at an offset?
                    // `resampleAndMix` currently mixes everything starting at 0.
                    // It iterates frames 0..outFrames.
                    // We need to modify `resampleAndMix` or wrapper to handle offsets.
                    // OR, simpler for now:
                    // If we want to support offsets, `segments` in `resampleAndMix` should accept an offset.
                    // But `resampleAndMix` takes `List<ByteBuffer>`.
                    
                    // Let's refine `resampleAndMix` to accept `List<MixedAudioSource>`.
                    // But that changes the signature significantly.
                    // Alternative: Pad the byte buffer with 0s?
                    // 1 sec of silence = 44100 * 2 channels * 2 bytes = 176k bytes. 
                    // Doable.
                    
                    val trackStartUs = track.startMs * 1000L
                    val trackEndUs = track.endMs * 1000L
                    val trackDurationUs = (trackEndUs - trackStartUs).coerceAtLeast(0L)
                    if (trackDurationUs <= 0) continue

                    // Decode the file. transform from startMs..endMs (timeline) -> 0..duration (source)?
                    // Assuming source plays from 0.
                    val decoded = decodeAudioToPcm(track.path, 0L, trackDurationUs, cancelled) ?: continue
                    
                    // Apply offset (silence padding)
                    // If track.startMs > 0, prepend silence.
                    // Warning: massive allocations if track starts at 10min? 
                    // Better to handle offset in mixing loop. 
                    // But `resampleAndMix` is simple.
                    // Let's go with padding for now as MVP.
                    
                    var finalBuffer = decoded.first
                    if (trackStartUs > 0) {
                        val silenceFrames = (trackStartUs / 1000000.0 * 44100).toInt()
                        val silenceBytes = silenceFrames * 2 * 2 // stereo 16bit
                        val padded = ByteBuffer.allocateDirect(silenceBytes + finalBuffer.remaining())
                        padded.order(ByteOrder.nativeOrder())
                        // Zeroes are silence
                        val zeros = ByteArray(silenceBytes)
                        padded.put(zeros)
                        padded.put(finalBuffer)
                        padded.flip()
                        finalBuffer = padded
                    }
                    
                    segments.add(Triple(finalBuffer, decoded.second, decoded.third))
                    volumes.add(track.volume)
                }

                if (segments.isNotEmpty() && !cancelled.get()) {
                    resampleAndMix(segments, volumes, trimDurationUs, cancelled)?.let { mixedPcm ->
                        encodePcmToAac(mixedPcm, trimDurationUs, cancelled)?.let { (format, encSamples) ->
                            audioFormat = format
                            encSamples.forEach { aes -> audioSamples.add(Sample(1, aes.buffer, aes.info)) }
                        }
                    }
                }
                if (!cancelled.get() && hasAnyAudio && (audioFormat == null || audioSamples.isEmpty())) {
                    return "Failed to produce audio track"
                }
            }

            val encoderFormat = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, TARGET_WIDTH, TARGET_HEIGHT).apply {
                setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface)
                setInteger(MediaFormat.KEY_BIT_RATE, BITRATE)
                setInteger(MediaFormat.KEY_FRAME_RATE, FRAME_RATE)
                setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, I_FRAME_INTERVAL)
            }
            val encoderResult = createVideoEncoderWithFallback(encoderFormat)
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
                setDefaultBufferSize(TARGET_WIDTH, TARGET_HEIGHT)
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
                    if (videoTrackIndex < 0) return "No video track found: ${seg.videoPath}"
                    segmentExtractor.selectTrack(videoTrackIndex)
                    val videoFormat = segmentExtractor.getTrackFormat(videoTrackIndex)
                    val mime = videoFormat.getString(MediaFormat.KEY_MIME) ?: return "No MIME type"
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
                        if (inputDone && (nowMs - lastActivityAtMs) > SEGMENT_STALL_TIMEOUT_MS) {
                            return "Segment decode stalled for ${SEGMENT_STALL_TIMEOUT_MS}ms"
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
                        return "Segment produced no decodable frames"
                    }
                    Log.d(
                        TAG,
                        "segment done queued=$segmentSamplesQueued rendered=$segmentFramesRendered"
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
                return "Encoder did not produce video format"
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

            mainHandler.post { progressSink?.success(mapOf("path" to outputPath)) }
            return null
        } catch (e: Exception) {
            Log.e(TAG, "Export failed", e)
            File(outputPath).takeIf { it.exists() }?.delete()
            return e.message ?: "Export failed"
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
     * Tries AVC (H.264) encoder first; on failure tries HEVC (H.265) on API 24+.
     * Returns (codec, null) on success or (null, errorMessage) on failure.
     */
    private fun createVideoEncoderWithFallback(avcFormat: MediaFormat): Pair<MediaCodec?, String?> {
        return try {
            val codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
            codec.configure(avcFormat, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            Pair(codec, null)
        } catch (e: Exception) {
            Log.w(TAG, "AVC encoder failed, trying HEVC", e)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                try {
                    val hevcFormat = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_HEVC, TARGET_WIDTH, TARGET_HEIGHT).apply {
                        setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatSurface)
                        setInteger(MediaFormat.KEY_BIT_RATE, BITRATE)
                        setInteger(MediaFormat.KEY_FRAME_RATE, FRAME_RATE)
                        setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, I_FRAME_INTERVAL)
                    }
                    val codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_HEVC)
                    codec.configure(hevcFormat, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
                    Pair(codec, null)
                } catch (e2: Exception) {
                    Log.e(TAG, "HEVC fallback failed", e2)
                    Pair(null, "Unsupported codec: ${e.message ?: "encoder failed"}")
                }
            } else {
                Pair(null, "Unsupported codec: ${e.message ?: "encoder failed"}")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Encoder creation failed", e)
            Pair(null, "Unsupported codec: ${e.message ?: "encoder failed"}")
        }
    }

    private data class Sample(val trackIndex: Int, val buffer: ByteBuffer, val info: MediaCodec.BufferInfo)
}
