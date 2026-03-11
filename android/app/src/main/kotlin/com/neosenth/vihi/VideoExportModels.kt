package com.neosenth.vihi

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

/**
 * Standardized export configuration that supersedes [ExportProfile].
 *
 * Native code reads explicit config fields first; if absent, falls back to
 * the legacy [ExportProfile]. This allows Flutter to send arbitrary
 * resolution / bitrate / fps / speed without changing the profile enum.
 */
data class ExportConfig(
    val outputWidth: Int,
    val outputHeight: Int,
    val bitrate: Int,
    val frameRate: Int,
    val speedMultiplier: Float,
    val segmentStallTimeoutMs: Long,
    val removeAudio: Boolean
) {
    companion object {
        /**
         * Build from platform channel args. Explicit `configXxx` keys take
         * precedence; missing keys fall back to the legacy [ExportProfile].
         */
        fun fromArgs(args: Map<String, Any?>, fallbackProfile: ExportProfile): ExportConfig {
            val width = (args["configOutputWidth"] as? Number)?.toInt()
                ?: fallbackProfile.width
            val height = (args["configOutputHeight"] as? Number)?.toInt()
                ?: fallbackProfile.height
            val bitrate = (args["configBitrate"] as? Number)?.toInt()
                ?: fallbackProfile.bitrate
            val fps = (args["configFrameRate"] as? Number)?.toInt()
                ?: fallbackProfile.frameRate
            val speed = (args["configSpeedMultiplier"] as? Number)?.toFloat()
                ?: 1.0f
            val stallTimeout = (args["configStallTimeoutMs"] as? Number)?.toLong()
                ?: fallbackProfile.segmentStallTimeoutMs
            val removeAudio = (args["configRemoveAudio"] as? Boolean) ?: false
            return ExportConfig(
                outputWidth = width.coerceAtLeast(2),
                outputHeight = height.coerceAtLeast(2),
                bitrate = bitrate.coerceAtLeast(500_000),
                frameRate = fps.coerceIn(1, 120),
                speedMultiplier = speed.coerceIn(0.25f, 8.0f),
                segmentStallTimeoutMs = stallTimeout.coerceAtLeast(2000L),
                removeAudio = removeAudio
            )
        }
    }

    val profileLabel: String
        get() = "${outputWidth}x${outputHeight}@${bitrate / 1_000}kbps_${frameRate}fps_${speedMultiplier}x"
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
