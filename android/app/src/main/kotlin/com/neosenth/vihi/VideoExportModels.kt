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
