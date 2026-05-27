package com.neosenth.vihi

import android.graphics.BitmapFactory
import android.content.Context
import android.media.MediaCodecInfo
import android.media.MediaCodecList
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import android.media.MediaMuxer
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.SystemClock
import android.util.Log
import android.webkit.MimeTypeMap
import androidx.media3.common.Effect
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.audio.AudioProcessor
import androidx.media3.common.audio.DefaultGainProvider
import androidx.media3.common.audio.GainProcessor
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.BitmapOverlay
import androidx.media3.effect.Brightness
import androidx.media3.effect.Contrast
import androidx.media3.effect.HslAdjustment
import androidx.media3.effect.OverlayEffect
import androidx.media3.effect.Presentation
import androidx.media3.effect.RgbAdjustment
import androidx.media3.effect.RgbMatrix
import androidx.media3.effect.SpeedChangeEffect
import androidx.media3.effect.StaticOverlaySettings
import androidx.media3.transformer.AudioEncoderSettings
import androidx.media3.transformer.Composition
import androidx.media3.transformer.DefaultEncoderFactory
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ProgressHolder
import androidx.media3.transformer.Transformer
import androidx.media3.transformer.VideoEncoderSettings
import java.io.File
import java.nio.ByteBuffer
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

private const val MEDIA3_TAG = "AndroidMedia3Export"

@OptIn(UnstableApi::class)
class AndroidMedia3ExportEngine(
    private val appContext: Context,
    private val segmentSpecs: List<ExportSegment>,
    private val outputPath: String,
    private val overlayPath: String?,
    private val brightness: Float,
    private val contrast: Float,
    private val filterId: String?,
    private val filterMatrix: List<Float>?,
    private val musicPath: String?,
    private val voicePath: String?,
    private val muteOriginal: Boolean,
    private val muteMusic: Boolean,
    private val muteVoiceover: Boolean,
    private val audioTracks: List<AudioTrackSpec>,
    private val exportConfig: ExportConfig,
    private val expectAudioOutput: Boolean,
    private val exportSessionId: String,
    private val clientExportId: String?,
    private val clientAttemptIndex: Int?,
    private val progressSink: io.flutter.plugin.common.EventChannel.EventSink?,
    private val mainHandler: Handler,
    private val cancelled: AtomicBoolean
) {
    private data class InputVideoInfo(
        val mimeType: String,
        val codecString: String?,
        val width: Int,
        val height: Int,
        val frameRate: Int
    )

    private data class CapabilitySnapshot(
        val inputInfo: InputVideoInfo?,
        val avcSupported: Boolean,
        val hevcSupported: Boolean
    )

    private data class ExportStrategy(
        val id: String,
        val videoMime: String,
        val width: Int,
        val height: Int,
        val frameRate: Int,
        val bitrate: Int,
        val timeoutMs: Long,
        val disableOverlay: Boolean,
        val disableColorEffects: Boolean
    )

    private val tempSanitizedFiles = mutableListOf<File>()
    private val sanitizedPathCache = mutableMapOf<String, String>()
    private var sanitizeCreatedCount = 0
    private var sanitizeReuseCount = 0
    private var lastSanitizeRotationHint = 0
    companion object {
        fun canHandle(
            segmentSpecs: List<ExportSegment>,
            _overlayPath: String?,
            _brightness: Float,
            _contrast: Float,
            _hasMusic: Boolean,
            _hasVoice: Boolean,
            _hasActiveExtraTracks: Boolean
        ): Boolean {
            return segmentSpecs.isNotEmpty()
        }
    }

    private fun fail(code: String, message: String): String = "$code|$message"
    private fun normalizeTrackVolume(value: Float): Float = value.coerceIn(0f, 2f)
    private fun totalDurationMs(): Long = segmentSpecs.sumOf { (it.trimEndMs - it.trimStartMs).coerceAtLeast(0L) }
    private fun hasActiveExtraTracks(totalMs: Long): Boolean {
        return audioTracks.any { !it.muted && it.path.isNotEmpty() && it.endMs > it.startMs && it.startMs < totalMs }
    }
    private fun buildAudioEffects(volume: Float): Effects {
        val audioProcessors = mutableListOf<AudioProcessor>()
        if (exportConfig.speedMultiplier != 1.0f) {
            val sonic = androidx.media3.common.audio.SonicAudioProcessor()
            sonic.setSpeed(exportConfig.speedMultiplier)
            audioProcessors.add(sonic)
        }
        if (kotlin.math.abs(volume - 1f) >= 0.001f) {
            val gainProvider = DefaultGainProvider.Builder(volume).build()
            audioProcessors.add(GainProcessor(gainProvider))
        }
        return Effects(audioProcessors, emptyList())
    }
    private fun buildMainVideoEffects(strategy: ExportStrategy): Effects {
        val effects = mutableListOf<Effect>()
        effects.add(
            Presentation.createForWidthAndHeight(
                strategy.width,
                strategy.height,
                Presentation.LAYOUT_SCALE_TO_FIT
            )
        )
        if (exportConfig.speedMultiplier != 1.0f) {
            effects.add(SpeedChangeEffect(exportConfig.speedMultiplier))
        }
        if (!strategy.disableColorEffects) {
            val matrixEffect = buildRgbMatrixEffectFromPreview(filterMatrix)
            if (matrixEffect != null) {
                // Canonical path: final matrix already includes filter + adjustments.
                effects.add(matrixEffect)
            } else {
                val normalizedFilter = filterId?.trim()?.lowercase()
                when (normalizedFilter) {
                    "bw" -> {
                        effects.add(
                            HslAdjustment.Builder()
                                .adjustSaturation(-100f)
                                .build()
                        )
                    }
                    "vivid" -> {
                        effects.add(
                            HslAdjustment.Builder()
                                .adjustSaturation(25f)
                                .build()
                        )
                    }
                    "warm" -> {
                        effects.add(
                            RgbAdjustment.Builder()
                                .setRedScale(1.08f)
                                .setGreenScale(1.0f)
                                .setBlueScale(0.92f)
                                .build()
                        )
                    }
                    "cool" -> {
                        effects.add(
                            RgbAdjustment.Builder()
                                .setRedScale(0.92f)
                                .setGreenScale(1.0f)
                                .setBlueScale(1.08f)
                                .build()
                        )
                    }
                    "vintage" -> {
                        effects.add(
                            HslAdjustment.Builder()
                                .adjustSaturation(-20f)
                                .adjustLightness(4f)
                                .build()
                        )
                        effects.add(
                            RgbAdjustment.Builder()
                                .setRedScale(1.06f)
                                .setGreenScale(1.0f)
                                .setBlueScale(0.9f)
                                .build()
                        )
                    }
                }
                // Legacy fallback when canonical matrix is unavailable.
                val normalizedContrast = (contrast.coerceIn(0.5f, 2f) - 1f).coerceIn(-1f, 1f)
                if (kotlin.math.abs(normalizedContrast) > 0.0001f) {
                    effects.add(Contrast(normalizedContrast))
                }
                if (kotlin.math.abs(brightness) > 0.0001f) {
                    effects.add(Brightness(brightness.coerceIn(-1f, 1f)))
                }
            }
        }
        if (!strategy.disableOverlay && !overlayPath.isNullOrEmpty()) {
            val bitmap = BitmapFactory.decodeFile(overlayPath)
            if (bitmap != null) {
                val overlaySettings = StaticOverlaySettings.Builder()
                    .setBackgroundFrameAnchor(0f, 0f)
                    .setOverlayFrameAnchor(0f, 0f)
                    .setScale(1f, 1f)
                    .build()
                val overlay = BitmapOverlay.createStaticBitmapOverlay(bitmap, overlaySettings)
                effects.add(OverlayEffect(listOf(overlay)))
            }
        }
        return Effects(emptyList(), effects)
    }

    private fun buildRgbMatrixEffectFromPreview(raw: List<Float>?): Effect? {
        if (raw == null || raw.size != 20) return null
        val m = raw.map { if (it.isFinite()) it else 0f }
        val offsetScale = 1f / 255f
        val a00 = m[0]
        val a01 = m[1]
        val a02 = m[2]
        val a10 = m[5]
        val a11 = m[6]
        val a12 = m[7]
        val a20 = m[10]
        val a21 = m[11]
        val a22 = m[12]
        val a30 = m[15]
        val a31 = m[16]
        val a32 = m[17]
        val t0 = m[4] * offsetScale
        val t1 = m[9] * offsetScale
        val t2 = m[14] * offsetScale
        val t3 = m[19] * offsetScale
        val glMatrix = floatArrayOf(
            a00, a10, a20, a30,
            a01, a11, a21, a31,
            a02, a12, a22, a32,
            t0, t1, t2, 1f + t3
        )
        return object : RgbMatrix {
            override fun getMatrix(presentationTimeUs: Long, useHdr: Boolean): FloatArray = glMatrix
            override fun isNoOp(inputWidth: Int, inputHeight: Int): Boolean = false
        }
    }
    private fun buildExternalAudioItem(
        path: String,
        keepDurationMs: Long,
        volume: Float
    ): EditedMediaItem? {
        if (path.isEmpty() || keepDurationMs <= 0L) return null
        val src = File(path)
        if (!src.exists()) return null
        val resolvedMimeType = resolveMimeType(path = path, preferAudio = true)
        val mediaItem = MediaItem.Builder()
            .setUri(path)
            .setMimeType(resolvedMimeType)
            .setClippingConfiguration(
                MediaItem.ClippingConfiguration.Builder()
                    .setStartPositionMs(0L)
                    .setEndPositionMs(keepDurationMs)
                    .build()
            )
            .build()
        return EditedMediaItem.Builder(mediaItem)
            .setRemoveVideo(true)
            .setEffects(buildAudioEffects(volume))
            .build()
    }
    private fun resolveMimeType(path: String, preferAudio: Boolean): String {
        var resolved: String? = null
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(path)
            resolved = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_MIMETYPE)
        } catch (_: Throwable) {
            // Fall through to extension-based inference.
        } finally {
            try {
                retriever.release()
            } catch (_: Throwable) {
                // no-op
            }
        }
        if (resolved.isNullOrBlank()) {
            val extension = MimeTypeMap.getFileExtensionFromUrl(path).orEmpty().lowercase()
            if (extension.isNotEmpty()) {
                resolved = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
            }
        }
        val fallback = if (preferAudio) MimeTypes.AUDIO_AAC else MimeTypes.VIDEO_H264
        val candidate = resolved?.trim().orEmpty()
        val trackType = if (candidate.isNotEmpty()) MimeTypes.getTrackType(candidate) else -1
        val normalized = when (trackType) {
            androidx.media3.common.C.TRACK_TYPE_AUDIO -> if (preferAudio) candidate else fallback
            androidx.media3.common.C.TRACK_TYPE_VIDEO -> if (!preferAudio) candidate else fallback
            else -> fallback
        }
        Log.v(
            MEDIA3_TAG,
            "Resolved MIME path=$path preferAudio=$preferAudio raw=$candidate trackType=$trackType final=$normalized"
        )
        return normalized
    }

    private fun telemetry(
        stage: String,
        status: String,
        code: String? = null,
        details: Map<String, Any?> = emptyMap(),
        startElapsedMs: Long
    ) {
        val payload = mutableMapOf<String, Any?>(
            "type" to "telemetry",
            "platform" to "android",
            "stage" to stage,
            "status" to status,
            "profile" to exportConfig.profileLabel,
            "engine" to "media3",
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
            "sdkInt" to Build.VERSION.SDK_INT,
            "elapsedMs" to (SystemClock.elapsedRealtime() - startElapsedMs)
        )
        if (!code.isNullOrEmpty()) payload["code"] = code
        payload["exportSessionId"] = exportSessionId
        if (!clientExportId.isNullOrEmpty()) payload["clientExportId"] = clientExportId
        if (clientAttemptIndex != null) payload["clientAttemptIndex"] = clientAttemptIndex
        payload.putAll(details)
        mainHandler.post { progressSink?.success(payload) }
    }

    private fun normalizeEven(value: Int): Int = if (value % 2 == 0) value else value - 1

    private fun detectInputVideoInfo(path: String): InputVideoInfo? {
        var extractor: MediaExtractor? = null
        return try {
            extractor = MediaExtractor().apply { setDataSource(path) }
            for (i in 0 until extractor.trackCount) {
                val format = extractor.getTrackFormat(i)
                val mime = format.getString(MediaFormat.KEY_MIME).orEmpty()
                if (MimeTypes.isVideo(mime)) {
                    val width = if (format.containsKey(MediaFormat.KEY_WIDTH)) {
                        format.getInteger(MediaFormat.KEY_WIDTH)
                    } else 0
                    val height = if (format.containsKey(MediaFormat.KEY_HEIGHT)) {
                        format.getInteger(MediaFormat.KEY_HEIGHT)
                    } else 0
                    val frameRate = if (format.containsKey(MediaFormat.KEY_FRAME_RATE)) {
                        format.getInteger(MediaFormat.KEY_FRAME_RATE)
                    } else 30
                    val codecString = if (format.containsKey(MediaFormat.KEY_CODECS_STRING)) {
                        format.getString(MediaFormat.KEY_CODECS_STRING)
                    } else null
                    return InputVideoInfo(
                        mimeType = mime,
                        codecString = codecString,
                        width = width,
                        height = height,
                        frameRate = frameRate
                    )
                }
            }
            null
        } catch (_: Throwable) {
            null
        } finally {
            try {
                extractor?.release()
            } catch (_: Throwable) {
                // no-op
            }
        }
    }

    private fun isEncoderConfigSupported(
        mime: String,
        width: Int,
        height: Int,
        frameRate: Int,
        bitrate: Int
    ): Boolean {
        return try {
            val codecList = MediaCodecList(MediaCodecList.ALL_CODECS)
            codecList.codecInfos.any { info ->
                if (!info.isEncoder) return@any false
                if (!info.supportedTypes.any { it.equals(mime, ignoreCase = true) }) return@any false
                try {
                    val caps = info.getCapabilitiesForType(mime)
                    val videoCaps = caps.videoCapabilities ?: return@any false
                    if (!videoCaps.isSizeSupported(width, height)) return@any false
                    val supportedRate = videoCaps.areSizeAndRateSupported(
                        width,
                        height,
                        frameRate.toDouble().coerceAtLeast(1.0)
                    )
                    val supportedBitrate = videoCaps.bitrateRange.contains(bitrate)
                    supportedRate && supportedBitrate
                } catch (_: Throwable) {
                    false
                }
            }
        } catch (_: Throwable) {
            false
        }
    }

    private fun buildCapabilitySnapshot(): CapabilitySnapshot {
        val firstPath = segmentSpecs.firstOrNull()?.videoPath
        val info = if (firstPath.isNullOrEmpty()) null else detectInputVideoInfo(firstPath)
        val avcSupported = isEncoderConfigSupported(
            mime = MimeTypes.VIDEO_H264,
            width = normalizeEven(exportConfig.outputWidth.coerceAtLeast(2)),
            height = normalizeEven(exportConfig.outputHeight.coerceAtLeast(2)),
            frameRate = exportConfig.frameRate.coerceAtLeast(15),
            bitrate = exportConfig.bitrate.coerceAtLeast(500_000)
        )
        val hevcSupported = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            isEncoderConfigSupported(
                mime = MimeTypes.VIDEO_H265,
                width = normalizeEven(exportConfig.outputWidth.coerceAtLeast(2)),
                height = normalizeEven(exportConfig.outputHeight.coerceAtLeast(2)),
                frameRate = exportConfig.frameRate.coerceAtLeast(15),
                bitrate = exportConfig.bitrate.coerceAtLeast(500_000)
            )
        } else {
            false
        }
        return CapabilitySnapshot(
            inputInfo = info,
            avcSupported = avcSupported,
            hevcSupported = hevcSupported
        )
    }

    private fun buildStrategyLadder(snapshot: CapabilitySnapshot): List<ExportStrategy> {
        val width = normalizeEven(exportConfig.outputWidth.coerceAtLeast(2))
        val height = normalizeEven(exportConfig.outputHeight.coerceAtLeast(2))
        val baseFrameRate = exportConfig.frameRate.coerceIn(15, 30)
        val inputFps = snapshot.inputInfo?.frameRate ?: baseFrameRate
        val firstFps = minOf(baseFrameRate, inputFps.coerceAtLeast(15))
        val supportsAvc = snapshot.avcSupported
        val supportsHevc = snapshot.hevcSupported
        val mimePrimary = if (supportsAvc) MimeTypes.VIDEO_H264 else MimeTypes.VIDEO_H265
        val label = exportConfig.profileLabel
        val strategies = mutableListOf(
            ExportStrategy(
                id = "$label-primary",
                videoMime = mimePrimary,
                width = width,
                height = height,
                frameRate = firstFps,
                bitrate = exportConfig.bitrate,
                timeoutMs = exportConfig.segmentStallTimeoutMs,
                disableOverlay = false,
                disableColorEffects = false
            ),
            ExportStrategy(
                id = "$label-patient",
                videoMime = mimePrimary,
                width = width,
                height = height,
                frameRate = firstFps,
                bitrate = exportConfig.bitrate,
                timeoutMs = exportConfig.segmentStallTimeoutMs * 6,
                disableOverlay = false,
                disableColorEffects = false
            ),
            ExportStrategy(
                id = "$label-compat",
                videoMime = mimePrimary,
                width = width,
                height = height,
                frameRate = minOf(firstFps, 24),
                bitrate = (exportConfig.bitrate * 0.7f).toInt().coerceAtLeast(1_200_000),
                timeoutMs = (exportConfig.segmentStallTimeoutMs * 1.5f).toLong(),
                disableOverlay = false,
                disableColorEffects = true
            ),
            ExportStrategy(
                id = "$label-safe",
                videoMime = MimeTypes.VIDEO_H264,
                width = width,
                height = height,
                frameRate = minOf(firstFps, 24),
                bitrate = (exportConfig.bitrate * 0.55f).toInt().coerceAtLeast(1_000_000),
                timeoutMs = exportConfig.segmentStallTimeoutMs * 2,
                disableOverlay = false,
                disableColorEffects = false
            )
        )
        if (supportsHevc) {
            strategies.add(
                ExportStrategy(
                    id = "$label-hevc-safe",
                    videoMime = MimeTypes.VIDEO_H265,
                    width = width,
                    height = height,
                    frameRate = minOf(firstFps, 24),
                    bitrate = (exportConfig.bitrate * 0.65f).toInt().coerceAtLeast(1_000_000),
                    timeoutMs = exportConfig.segmentStallTimeoutMs * 2,
                    disableOverlay = false,
                    disableColorEffects = false
                )
            )
        }
        return strategies
    }

    private fun classifyCodecSubcode(message: String?): String {
        val lower = message?.lowercase().orEmpty()
        return when {
            lower.contains("decoder") -> "decoder_init_failed"
            lower.contains("encoder") -> "encoder_init_failed"
            lower.contains("muxer") -> "muxer_write_failed"
            lower.contains("timeout") || lower.contains("timed out") -> "transformer_timeout"
            lower.contains("c2.qti") -> "vendor_qti_codec_failure"
            lower.contains("unsupported") -> "codec_unsupported"
            lower.contains("asset") || lower.contains("loader") -> "asset_loader_error"
            else -> "codec_generic_failure"
        }
    }

    private fun reportNonFatalExportError(
        code: String,
        subcode: String,
        reason: String,
        strategy: ExportStrategy?,
        attemptIndex: Int?
    ) {
        Log.w(
            MEDIA3_TAG,
            "Non-fatal export error code=$code subcode=$subcode config=${exportConfig.profileLabel} strategy=${strategy?.id} attempt=$attemptIndex reason=${reason.take(300)}"
        )
    }
    private fun sanitizeToAvOnly(inputPath: String): String {
        sanitizedPathCache[inputPath]?.let { cached ->
            if (cached == inputPath || File(cached).exists()) {
                sanitizeReuseCount += 1
                return cached
            }
        }
        val input = File(inputPath)
        if (!input.exists()) {
            sanitizedPathCache[inputPath] = inputPath
            return inputPath
        }
        val outFile = File(
            appContext.cacheDir,
            "media3_sanitized_${SystemClock.elapsedRealtimeNanos()}_${input.nameWithoutExtension}.mp4"
        )
        var extractor: MediaExtractor? = null
        var muxer: MediaMuxer? = null
        var rotationHint = 0
        val rotationRetriever = MediaMetadataRetriever()
        try {
            try {
                rotationRetriever.setDataSource(inputPath)
                rotationHint = rotationRetriever
                    .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)
                    ?.toIntOrNull()
                    ?.let { ((it % 360) + 360) % 360 } ?: 0
            } catch (_: Throwable) {
                rotationHint = 0
            }
            extractor = MediaExtractor()
            extractor.setDataSource(inputPath)
            muxer = MediaMuxer(outFile.absolutePath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
            if (rotationHint in listOf(90, 180, 270)) {
                muxer.setOrientationHint(rotationHint)
            }
            val trackMap = mutableMapOf<Int, Int>()
            var maxInputSize = 1 * 1024 * 1024
            for (i in 0 until extractor.trackCount) {
                val format = extractor.getTrackFormat(i)
                val mime = format.getString(android.media.MediaFormat.KEY_MIME).orEmpty()
                val type = MimeTypes.getTrackType(mime)
                if (type == androidx.media3.common.C.TRACK_TYPE_AUDIO ||
                    type == androidx.media3.common.C.TRACK_TYPE_VIDEO
                ) {
                    trackMap[i] = muxer.addTrack(format)
                    if (format.containsKey(android.media.MediaFormat.KEY_MAX_INPUT_SIZE)) {
                        maxInputSize = maxOf(
                            maxInputSize,
                            format.getInteger(android.media.MediaFormat.KEY_MAX_INPUT_SIZE)
                        )
                    }
                }
            }
            if (trackMap.isEmpty()) {
                return inputPath
            }
            muxer.start()
            val buffer = ByteBuffer.allocateDirect(maxInputSize.coerceAtLeast(64 * 1024))
            val info = android.media.MediaCodec.BufferInfo()
            for ((srcTrack, dstTrack) in trackMap) {
                extractor.selectTrack(srcTrack)
                while (true) {
                    info.offset = 0
                    info.size = extractor.readSampleData(buffer, 0)
                    if (info.size < 0) break
                    info.presentationTimeUs = extractor.sampleTime
                    info.flags = extractor.sampleFlags
                    muxer.writeSampleData(dstTrack, buffer, info)
                    extractor.advance()
                }
                extractor.unselectTrack(srcTrack)
            }
            tempSanitizedFiles.add(outFile)
            sanitizedPathCache[inputPath] = outFile.absolutePath
            sanitizeCreatedCount += 1
            lastSanitizeRotationHint = rotationHint
            return outFile.absolutePath
        } catch (t: Throwable) {
            Log.w(MEDIA3_TAG, "AV-only sanitization failed; using original path", t)
            if (outFile.exists()) outFile.delete()
            sanitizedPathCache[inputPath] = inputPath
            return inputPath
        } finally {
            try {
                extractor?.release()
            } catch (_: Throwable) {
                // no-op
            }
            try {
                muxer?.stop()
            } catch (_: Throwable) {
                // no-op
            }
            try {
                muxer?.release()
            } catch (_: Throwable) {
                // no-op
            }
            try {
                rotationRetriever.release()
            } catch (_: Throwable) {
                // no-op
            }
        }
    }
    private fun cleanupTempSanitizedFiles() {
        for (f in tempSanitizedFiles) {
            try {
                if (f.exists()) f.delete()
            } catch (_: Throwable) {
                // no-op
            }
        }
        tempSanitizedFiles.clear()
        sanitizedPathCache.clear()
        sanitizeCreatedCount = 0
        sanitizeReuseCount = 0
        lastSanitizeRotationHint = 0
    }
    private fun cleanupRuntime(transformerThread: HandlerThread?) {
        cleanupTempSanitizedFiles()
        if (transformerThread != null) {
            try {
                transformerThread.quitSafely()
            } catch (_: Throwable) {
                // no-op
            }
        }
    }

    private fun outputHasVideoTrack(path: String): Boolean {
        var extractor: MediaExtractor? = null
        return try {
            extractor = MediaExtractor().apply { setDataSource(path) }
            for (i in 0 until extractor.trackCount) {
                val format = extractor.getTrackFormat(i)
                val mime = format.getString(MediaFormat.KEY_MIME).orEmpty()
                if (MimeTypes.isVideo(mime)) return true
            }
            false
        } catch (_: Throwable) {
            false
        } finally {
            try {
                extractor?.release()
            } catch (_: Throwable) {
                // no-op
            }
        }
    }

    private fun outputHasAudioTrack(path: String): Boolean =
        inspectLocalMedia(path).hasAudioTrack

    private fun compositionHasExpectedAudioSource(totalDurationMs: Long): Boolean {
        if (exportConfig.removeAudio) return false
        if (!muteOriginal) {
            for (seg in segmentSpecs) {
                if (mediaHasAudioInRange(seg.videoPath, seg.trimStartMs, seg.trimEndMs)) {
                    return true
                }
            }
        }
        if (!musicPath.isNullOrEmpty() && !muteMusic &&
            mediaHasAudioInRange(musicPath, 0L, totalDurationMs)
        ) {
            return true
        }
        if (!voicePath.isNullOrEmpty() && !muteVoiceover &&
            mediaHasAudioInRange(voicePath, 0L, totalDurationMs)
        ) {
            return true
        }
        for (track in audioTracks) {
            if (track.muted || track.path.isEmpty()) continue
            if (track.endMs <= track.startMs || track.startMs >= totalDurationMs) continue
            val effectiveEndMs = track.endMs.coerceAtMost(totalDurationMs).coerceAtLeast(track.startMs)
            if (mediaHasAudioInRange(track.path, 0L, effectiveEndMs - track.startMs)) {
                return true
            }
        }
        return false
    }

    private fun runStrategyAttempt(
        strategy: ExportStrategy,
        startElapsedMs: Long,
        attemptIndex: Int,
        attemptCount: Int,
        totalDurationMs: Long,
        hasMusic: Boolean,
        hasVoice: Boolean,
        hasExtraTracks: Boolean,
        preserveAudioExpected: Boolean
    ): String? {
        try {
            val outFile = File(outputPath)
            if (outFile.exists()) outFile.delete()
        } catch (_: Throwable) {
            // no-op
        }

        telemetry(
            stage = "attempt",
            status = "start",
            details = mapOf(
                "attemptIndex" to attemptIndex,
                "attemptCount" to attemptCount,
                "strategyId" to strategy.id,
                "videoMime" to strategy.videoMime,
                "width" to strategy.width,
                "height" to strategy.height,
                "fps" to strategy.frameRate,
                "bitrate" to strategy.bitrate,
                "disableOverlay" to strategy.disableOverlay,
                "disableColorEffects" to strategy.disableColorEffects
            ),
            startElapsedMs = startElapsedMs
        )

        val mainVideoEffects = buildMainVideoEffects(strategy)
        val mainAudioProcessors = mutableListOf<AudioProcessor>()
        if (exportConfig.speedMultiplier != 1.0f) {
            val sonic = androidx.media3.common.audio.SonicAudioProcessor()
            sonic.setSpeed(exportConfig.speedMultiplier)
            mainAudioProcessors.add(sonic)
        }
        val mainEditedItems = segmentSpecs.map { seg ->
            val sanitizedPath = sanitizeToAvOnly(seg.videoPath)
            val resolvedMimeType = resolveMimeType(path = sanitizedPath, preferAudio = false)
            val clipped = MediaItem.Builder()
                .setUri(sanitizedPath)
                .setMimeType(resolvedMimeType)
                .setClippingConfiguration(
                    MediaItem.ClippingConfiguration.Builder()
                        .setStartPositionMs(seg.trimStartMs.coerceAtLeast(0L))
                        .setEndPositionMs(seg.trimEndMs.coerceAtLeast(seg.trimStartMs + 1L))
                        .build()
                )
                .build()
            val combinedEffects = Effects(mainAudioProcessors, mainVideoEffects.videoEffects)
            EditedMediaItem.Builder(clipped)
                .setRemoveAudio(muteOriginal)
                .setFrameRate(strategy.frameRate)
                .setEffects(combinedEffects)
                .build()
        }

        val sequences = mutableListOf<EditedMediaItemSequence>()
        val firstSegmentHasAudio = !muteOriginal && segmentSpecs.firstOrNull()?.let {
            mediaHasAudioInRange(it.videoPath, it.trimStartMs, it.trimEndMs)
        } == true
        val laterSegmentHasAudio = !muteOriginal && segmentSpecs.drop(1).any {
            mediaHasAudioInRange(it.videoPath, it.trimStartMs, it.trimEndMs)
        }
        val mainSequenceBuilder = EditedMediaItemSequence.Builder(mainEditedItems)
            .setIsLooping(false)
        if (!firstSegmentHasAudio && laterSegmentHasAudio) {
            mainSequenceBuilder.experimentalSetForceAudioTrack(true)
        }
        sequences.add(mainSequenceBuilder.build())

        if (hasMusic) {
            val keepMs = totalDurationMs.coerceAtLeast(1L)
            val item = buildExternalAudioItem(musicPath!!, keepMs, 1f)
            if (item != null) {
                sequences.add(
                    EditedMediaItemSequence.Builder(listOf(item))
                        .setIsLooping(false)
                        .build()
                )
            }
        }
        if (hasVoice) {
            val keepMs = totalDurationMs.coerceAtLeast(1L)
            val item = buildExternalAudioItem(voicePath!!, keepMs, 1f)
            if (item != null) {
                sequences.add(
                    EditedMediaItemSequence.Builder(listOf(item))
                        .setIsLooping(false)
                        .build()
                )
            }
        }
        for (track in audioTracks) {
            if (track.muted || track.path.isEmpty()) continue
            if (track.endMs <= track.startMs || track.startMs >= totalDurationMs) continue
            val effectiveStartMs = track.startMs.coerceAtLeast(0L)
            val effectiveEndMs = track.endMs.coerceAtMost(totalDurationMs).coerceAtLeast(effectiveStartMs)
            val effectiveDurMs = (effectiveEndMs - effectiveStartMs).coerceAtLeast(0L)
            if (effectiveDurMs <= 0L) continue
            val item = buildExternalAudioItem(track.path, effectiveDurMs, normalizeTrackVolume(track.volume))
            if (item != null) {
                val seqBuilder = EditedMediaItemSequence.Builder(listOf(item))
                if (effectiveStartMs > 0L) seqBuilder.addGap(effectiveStartMs * 1000L)
                sequences.add(seqBuilder.setIsLooping(false).build())
            }
        }

        val composition = try {
            Composition.Builder(sequences).build()
        } catch (t: Throwable) {
            return fail("E_CODEC_UNSUPPORTED", t.message ?: "Failed to build composition")
        }

        val videoSettings = VideoEncoderSettings.Builder()
            .setBitrate(strategy.bitrate)
            .setiFrameIntervalSeconds(1f)
            .build()
        val audioSettings = AudioEncoderSettings.Builder()
            .setBitrate(128_000)
            .build()
        val encoderFactory = DefaultEncoderFactory.Builder(appContext)
            .setEnableFallback(true)
            .setRequestedVideoEncoderSettings(videoSettings)
            .setRequestedAudioEncoderSettings(audioSettings)
            .build()
        val transformerThread = HandlerThread("media3-transformer-thread-$attemptIndex").apply { start() }
        val transformerHandler = Handler(transformerThread.looper)
        val transformerReadyLatch = CountDownLatch(1)
        var transformerCreateError: Throwable? = null
        var transformer: Transformer? = null
        val latch = CountDownLatch(1)
        var completed = false
        var error: String? = null
        var errorSubcode = "none"

        transformerHandler.post {
            try {
                transformer = Transformer.Builder(appContext)
                    .setLooper(transformerThread.looper)
                    .setAudioMimeType(MimeTypes.AUDIO_AAC)
                    .setVideoMimeType(strategy.videoMime)
                    .setMaxDelayBetweenMuxerSamplesMs(strategy.timeoutMs)
                    .setEnsureFileStartsOnVideoFrameEnabled(true)
                    .setEncoderFactory(encoderFactory)
                    .addListener(object : Transformer.Listener {
                        override fun onCompleted(composition: Composition, result: ExportResult) {
                            completed = true
                            latch.countDown()
                        }

                        override fun onError(
                            composition: Composition,
                            result: ExportResult,
                            exception: ExportException
                        ) {
                            errorSubcode = classifyCodecSubcode(exception.message)
                            error = fail("E_CODEC", exception.message ?: "Media3 export failed")
                            latch.countDown()
                        }
                    })
                    .build()
            } catch (t: Throwable) {
                transformerCreateError = t
            } finally {
                transformerReadyLatch.countDown()
            }
        }
        if (!transformerReadyLatch.await(10, TimeUnit.SECONDS) || transformer == null) {
            val t = transformerCreateError
            cleanupRuntime(transformerThread)
            return fail("E_EXCEPTION", t?.message ?: "Failed to initialize transformer")
        }

        try {
            val startLatch = CountDownLatch(1)
            var startError: Throwable? = null
            transformerHandler.post {
                try {
                    transformer?.start(composition, outputPath)
                } catch (t: Throwable) {
                    startError = t
                    latch.countDown()
                } finally {
                    startLatch.countDown()
                }
            }
            startLatch.await(10, TimeUnit.SECONDS)
            if (startError != null) throw startError as Throwable
            val progressHolder = ProgressHolder()
            var lastProgress = -1f
            while (!latch.await(250, TimeUnit.MILLISECONDS)) {
                if (cancelled.get()) {
                    val cancelLatch = CountDownLatch(1)
                    transformerHandler.post {
                        try {
                            transformer?.cancel()
                        } finally {
                            cancelLatch.countDown()
                        }
                    }
                    cancelLatch.await(2, TimeUnit.SECONDS)
                    cleanupRuntime(transformerThread)
                    return "cancelled"
                }
                val progressLatch = CountDownLatch(1)
                var state = Transformer.PROGRESS_STATE_NOT_STARTED
                var progressError: Throwable? = null
                transformerHandler.post {
                    try {
                        state = transformer?.getProgress(progressHolder) ?: Transformer.PROGRESS_STATE_NOT_STARTED
                    } catch (t: Throwable) {
                        progressError = t
                    } finally {
                        progressLatch.countDown()
                    }
                }
                progressLatch.await(2, TimeUnit.SECONDS)
                if (progressError != null) throw progressError as Throwable
                if (state != Transformer.PROGRESS_STATE_NOT_STARTED) {
                    val p = (progressHolder.progress / 100f).coerceIn(0f, 1f)
                    if (p - lastProgress >= 0.01f || p >= 1f) {
                        lastProgress = p
                        mainHandler.post { progressSink?.success(mapOf("progress" to p.toDouble())) }
                    }
                }
            }
        } catch (t: Throwable) {
            Log.e(MEDIA3_TAG, "Media3 export crash", t)
            cleanupRuntime(transformerThread)
            return fail("E_EXCEPTION", t.message ?: "Media3 export crash")
        }

        if (error != null) {
            telemetry(
                stage = "export",
                status = "error",
                code = "E_CODEC",
                details = mapOf(
                    "reason" to error,
                    "errorSubcode" to errorSubcode,
                    "strategyId" to strategy.id,
                    "videoMime" to strategy.videoMime,
                    "attemptIndex" to attemptIndex,
                    "attemptCount" to attemptCount,
                    "segmentCount" to segmentSpecs.size,
                    "sequenceCount" to sequences.size,
                    "sanitizedFilesCreated" to sanitizeCreatedCount,
                    "sanitizedFilesReused" to sanitizeReuseCount
                ),
                startElapsedMs = startElapsedMs
            )
            cleanupRuntime(transformerThread)
            return error
        }
        if (!completed) {
            cleanupRuntime(transformerThread)
            return fail("E_TIMEOUT", "Media3 export did not complete")
        }

        val out = File(outputPath)
        if (!out.exists() || out.length() <= 0L || !outputHasVideoTrack(outputPath)) {
            cleanupRuntime(transformerThread)
            return fail("E_OUTPUT_INVALID", "Output file is missing, empty, or has no video track")
        }
        if (preserveAudioExpected && !outputHasAudioTrack(outputPath)) {
            cleanupRuntime(transformerThread)
            return fail("E_AUDIO_DROPPED", "Audio could not be preserved in the exported video")
        }

        telemetry(
            stage = "audio",
            status = "ok",
            details = mapOf(
                "strategy" to if (muteOriginal) "muted" else "media3_native_mixed",
                "fallbackAttempted" to if (attemptIndex > 0) "yes" else "no",
                "fallbackResult" to "ok",
                "strategyId" to strategy.id,
                "attemptIndex" to attemptIndex,
                "segmentCount" to segmentSpecs.size,
                "hasMusic" to hasMusic,
                "hasVoice" to hasVoice,
                "hasActiveExtraTracks" to hasExtraTracks
            ),
            startElapsedMs = startElapsedMs
        )
        telemetry(
            stage = "attempt",
            status = "ok",
            details = mapOf(
                "strategyId" to strategy.id,
                "videoMime" to strategy.videoMime,
                "attemptIndex" to attemptIndex,
                "attemptCount" to attemptCount,
                "outputBytes" to out.length()
            ),
            startElapsedMs = startElapsedMs
        )
        cleanupRuntime(transformerThread)
        return null
    }

    fun run(): String? {
        val startElapsedMs = SystemClock.elapsedRealtime()
        if (segmentSpecs.isEmpty()) return fail("E_INVALID_TRIM", "No valid segments provided")
        for (seg in segmentSpecs) {
            val inputFile = File(seg.videoPath)
            if (!inputFile.exists()) return fail("E_NOT_FOUND", "Video file not found: ${seg.videoPath}")
            if (seg.trimEndMs <= seg.trimStartMs) {
                return fail("E_INVALID_TRIM", "Invalid segment trim range")
            }
        }

        telemetry(stage = "export", status = "start", startElapsedMs = startElapsedMs)
        val totalDurationMs = totalDurationMs()
        val nativeAudioExpected = compositionHasExpectedAudioSource(totalDurationMs)
        val preserveAudioExpected = expectAudioOutput || nativeAudioExpected
        if (expectAudioOutput && !nativeAudioExpected) {
            telemetry(
                stage = "preflight",
                status = "error",
                code = "E_AUDIO_DROPPED",
                details = mapOf(
                    "expectAudioOutput" to true,
                    "removeAudio" to exportConfig.removeAudio,
                    "muteOriginal" to muteOriginal,
                    "segmentCount" to segmentSpecs.size,
                    "audioTrackCount" to audioTracks.size
                ),
                startElapsedMs = startElapsedMs
            )
            return fail(
                "E_AUDIO_DROPPED",
                "Audio could not be preserved in the exported video"
            )
        }
        val hasMusic = !musicPath.isNullOrEmpty() && !muteMusic
        val hasVoice = !voicePath.isNullOrEmpty() && !muteVoiceover
        val hasExtraTracks = hasActiveExtraTracks(totalDurationMs)
        val capabilities = buildCapabilitySnapshot()
        val strategies = buildStrategyLadder(capabilities)
        telemetry(
            stage = "preflight",
            status = "ok",
            details = mapOf(
                "inputMime" to capabilities.inputInfo?.mimeType,
                "inputCodecString" to capabilities.inputInfo?.codecString,
                "inputWidth" to capabilities.inputInfo?.width,
                "inputHeight" to capabilities.inputInfo?.height,
                "inputFps" to capabilities.inputInfo?.frameRate,
                "expectAudioOutput" to expectAudioOutput,
                "nativeAudioExpected" to nativeAudioExpected,
                "preserveAudioExpected" to preserveAudioExpected,
                "avcSupported" to capabilities.avcSupported,
                "hevcSupported" to capabilities.hevcSupported,
                "strategyCount" to strategies.size
            ),
            startElapsedMs = startElapsedMs
        )

        var lastError: String? = null
        var finalSubcode = "unknown"
        for ((index, strategy) in strategies.withIndex()) {
            val err = runStrategyAttempt(
                strategy = strategy,
                startElapsedMs = startElapsedMs,
                attemptIndex = index,
                attemptCount = strategies.size,
                totalDurationMs = totalDurationMs,
                hasMusic = hasMusic,
                hasVoice = hasVoice,
                hasExtraTracks = hasExtraTracks,
                preserveAudioExpected = preserveAudioExpected
            )
            if (err == null) {
                val out = File(outputPath)
                telemetry(
                    stage = "export",
                    status = "ok",
                    details = mapOf(
                        "outputBytes" to out.length(),
                        "segmentCount" to segmentSpecs.size,
                        "strategyId" to strategy.id,
                        "strategyCount" to strategies.size,
                        "attemptIndex" to index,
                        "sanitizedFilesCreated" to sanitizeCreatedCount,
                        "sanitizedFilesReused" to sanitizeReuseCount,
                        "lastSanitizeRotationHint" to lastSanitizeRotationHint
                    ),
                    startElapsedMs = startElapsedMs
                )
                mainHandler.post { progressSink?.success(mapOf("path" to outputPath)) }
                cleanupRuntime(null)
                return null
            }
            if (err == "cancelled") {
                cleanupRuntime(null)
                return "cancelled"
            }
            lastError = err
            finalSubcode = classifyCodecSubcode(err)
            if (!err.startsWith("E_CODEC|") && !err.startsWith("E_EXCEPTION|") && !err.startsWith("E_TIMEOUT|")) {
                break
            }
        }

        val final = lastError ?: fail("E_EXCEPTION", "Unknown export failure")
        reportNonFatalExportError(
            code = final.substringBefore("|", "E_EXCEPTION"),
            subcode = finalSubcode,
            reason = final.substringAfter("|", final),
            strategy = null,
            attemptIndex = clientAttemptIndex
        )
        cleanupRuntime(null)
        return final
    }
}
