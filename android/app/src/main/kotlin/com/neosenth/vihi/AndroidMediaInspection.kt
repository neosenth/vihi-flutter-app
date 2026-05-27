package com.neosenth.vihi

import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import androidx.media3.common.MimeTypes
import java.io.File

data class AndroidMediaInspection(
    val path: String,
    val fileExists: Boolean,
    val fileSizeBytes: Long,
    val durationMs: Long?,
    val videoTrackCount: Int,
    val audioTrackCount: Int,
    val audioDurationMs: Long?,
    val audioChannels: Int?,
    val audioSampleRate: Int?,
    val width: Int?,
    val height: Int?,
    val rotationDegrees: Int?,
    val videoMime: String?,
    val audioMime: String?,
    val error: String? = null
) {
    val hasAudioTrack: Boolean
        get() = audioTrackCount > 0

    fun hasAudioInRange(startMs: Long, endMs: Long): Boolean {
        if (!hasAudioTrack || endMs <= startMs) return false
        val audioDuration = audioDurationMs
        if (audioDuration == null || audioDuration <= 0L) return true
        return startMs < audioDuration && endMs > 0L
    }

    fun toChannelMap(): Map<String, Any?> = mapOf(
        "path" to path,
        "fileExists" to fileExists,
        "fileSizeBytes" to fileSizeBytes,
        "durationMs" to durationMs,
        "videoTrackCount" to videoTrackCount,
        "audioTrackCount" to audioTrackCount,
        "audioDurationMs" to audioDurationMs,
        "audioChannels" to audioChannels,
        "audioSampleRate" to audioSampleRate,
        "width" to width,
        "height" to height,
        "rotationDegrees" to rotationDegrees,
        "videoMime" to videoMime,
        "audioMime" to audioMime,
        "error" to error
    )
}

private fun MediaFormat.longOrNull(key: String): Long? =
    if (containsKey(key)) getLong(key) else null

private fun MediaFormat.intOrNull(key: String): Int? =
    if (containsKey(key)) getInteger(key) else null

fun inspectLocalMedia(path: String): AndroidMediaInspection {
    val file = File(path)
    if (!file.exists() || !file.isFile) {
        return AndroidMediaInspection(
            path = path,
            fileExists = false,
            fileSizeBytes = 0L,
            durationMs = null,
            videoTrackCount = 0,
            audioTrackCount = 0,
            audioDurationMs = null,
            audioChannels = null,
            audioSampleRate = null,
            width = null,
            height = null,
            rotationDegrees = null,
            videoMime = null,
            audioMime = null,
            error = "file_not_found"
        )
    }

    var durationMs: Long? = null
    var rotationDegrees: Int? = null
    val retriever = MediaMetadataRetriever()
    try {
        retriever.setDataSource(path)
        durationMs = retriever
            .extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
            ?.toLongOrNull()
        rotationDegrees = retriever
            .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)
            ?.toIntOrNull()
    } catch (_: Throwable) {
        // MediaExtractor below is the source of truth for track data.
    } finally {
        try {
            retriever.release()
        } catch (_: Throwable) {
        }
    }

    var extractor: MediaExtractor? = null
    return try {
        extractor = MediaExtractor().apply { setDataSource(path) }
        var videoTrackCount = 0
        var audioTrackCount = 0
        var audioDurationMs: Long? = null
        var audioChannels: Int? = null
        var audioSampleRate: Int? = null
        var width: Int? = null
        var height: Int? = null
        var videoMime: String? = null
        var audioMime: String? = null

        for (i in 0 until extractor.trackCount) {
            val format = extractor.getTrackFormat(i)
            val mime = format.getString(MediaFormat.KEY_MIME).orEmpty()
            when {
                MimeTypes.isVideo(mime) -> {
                    videoTrackCount += 1
                    if (videoMime == null) {
                        videoMime = mime
                        width = format.intOrNull(MediaFormat.KEY_WIDTH)
                        height = format.intOrNull(MediaFormat.KEY_HEIGHT)
                    }
                }
                MimeTypes.isAudio(mime) -> {
                    audioTrackCount += 1
                    if (audioMime == null) {
                        audioMime = mime
                        audioDurationMs = format.longOrNull(MediaFormat.KEY_DURATION)?.div(1000L)
                        audioChannels = format.intOrNull(MediaFormat.KEY_CHANNEL_COUNT)
                        audioSampleRate = format.intOrNull(MediaFormat.KEY_SAMPLE_RATE)
                    }
                }
            }
        }

        AndroidMediaInspection(
            path = path,
            fileExists = true,
            fileSizeBytes = file.length(),
            durationMs = durationMs,
            videoTrackCount = videoTrackCount,
            audioTrackCount = audioTrackCount,
            audioDurationMs = audioDurationMs,
            audioChannels = audioChannels,
            audioSampleRate = audioSampleRate,
            width = width,
            height = height,
            rotationDegrees = rotationDegrees,
            videoMime = videoMime,
            audioMime = audioMime
        )
    } catch (t: Throwable) {
        AndroidMediaInspection(
            path = path,
            fileExists = true,
            fileSizeBytes = file.length(),
            durationMs = durationMs,
            videoTrackCount = 0,
            audioTrackCount = 0,
            audioDurationMs = null,
            audioChannels = null,
            audioSampleRate = null,
            width = null,
            height = null,
            rotationDegrees = rotationDegrees,
            videoMime = null,
            audioMime = null,
            error = t.message ?: t.javaClass.simpleName
        )
    } finally {
        try {
            extractor?.release()
        } catch (_: Throwable) {
        }
    }
}

fun mediaHasAudioInRange(path: String, startMs: Long, endMs: Long): Boolean =
    inspectLocalMedia(path).hasAudioInRange(startMs, endMs)
