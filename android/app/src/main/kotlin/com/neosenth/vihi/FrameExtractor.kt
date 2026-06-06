package com.neosenth.vihi

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.BitmapFactory
import android.graphics.Paint
import android.media.MediaMetadataRetriever
import android.os.Handler
import android.os.HandlerThread
import android.os.SystemClock
import android.util.Log
import androidx.media3.common.Effect
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.BitmapOverlay
import androidx.media3.effect.Brightness
import androidx.media3.effect.Contrast
import androidx.media3.effect.OverlayEffect
import androidx.media3.effect.Presentation
import androidx.media3.effect.RgbMatrix
import androidx.media3.effect.StaticOverlaySettings
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.Effects
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.Transformer
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

private const val TAG = "FrameExtractor"
private const val TARGET_WIDTH = 1080
private const val TARGET_HEIGHT = 1920
private const val JPEG_QUALITY = 90

private data class ThumbnailSize(val width: Int, val height: Int)

private fun isThumbnailColorAdjustmentNoOp(
    filterMatrix: List<Float>?,
    brightness: Float,
    contrast: Float
): Boolean {
    return filterMatrix == null &&
        kotlin.math.abs(brightness) <= 0.0001f &&
        kotlin.math.abs(contrast - 1f) <= 0.0001f
}

private fun fitThumbnailSize(
    sourceWidth: Int,
    sourceHeight: Int,
    maxWidth: Int,
    maxHeight: Int,
    fallbackMaxWidth: Int = TARGET_WIDTH,
    fallbackMaxHeight: Int = TARGET_HEIGHT
): ThumbnailSize {
    val srcW = sourceWidth.coerceAtLeast(1)
    val srcH = sourceHeight.coerceAtLeast(1)
    val boundW = if (maxWidth > 0) maxWidth else fallbackMaxWidth
    val boundH = if (maxHeight > 0) maxHeight else fallbackMaxHeight
    val scale = when {
        maxWidth > 0 && maxHeight > 0 -> minOf(
            maxWidth.toFloat() / srcW.toFloat(),
            maxHeight.toFloat() / srcH.toFloat()
        )
        maxWidth > 0 -> maxWidth.toFloat() / srcW.toFloat()
        maxHeight > 0 -> maxHeight.toFloat() / srcH.toFloat()
        else -> minOf(
            fallbackMaxWidth.toFloat() / srcW.toFloat(),
            fallbackMaxHeight.toFloat() / srcH.toFloat()
        ).coerceAtMost(1f)
    }
    return ThumbnailSize(
        width = (srcW * scale).toInt().coerceIn(1, boundW.coerceAtLeast(1)),
        height = (srcH * scale).toInt().coerceIn(1, boundH.coerceAtLeast(1))
    )
}

private fun retrieverVideoSize(retriever: MediaMetadataRetriever): ThumbnailSize? {
    val width = retriever
        .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)
        ?.toIntOrNull()
        ?: return null
    val height = retriever
        .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)
        ?.toIntOrNull()
        ?: return null
    val rotation = retriever
        .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)
        ?.toIntOrNull()
        ?: 0
    return if (rotation == 90 || rotation == 270) {
        ThumbnailSize(height.coerceAtLeast(1), width.coerceAtLeast(1))
    } else {
        ThumbnailSize(width.coerceAtLeast(1), height.coerceAtLeast(1))
    }
}

private fun scaledBitmapForThumbnail(
    frame: Bitmap,
    maxWidth: Int,
    maxHeight: Int
): Bitmap {
    val target = fitThumbnailSize(
        sourceWidth = frame.width,
        sourceHeight = frame.height,
        maxWidth = maxWidth,
        maxHeight = maxHeight,
        fallbackMaxWidth = frame.width,
        fallbackMaxHeight = frame.height
    )
    return if (target.width != frame.width || target.height != frame.height) {
        Bitmap.createScaledBitmap(frame, target.width, target.height, true)
    } else {
        frame
    }
}

private fun writeThumbnailBitmap(
    frame: Bitmap,
    outputPath: String,
    quality: Int,
    maxWidth: Int,
    maxHeight: Int
) {
    val scaledBitmap = scaledBitmapForThumbnail(frame, maxWidth, maxHeight)
    try {
        FileOutputStream(outputPath).use { fos ->
            scaledBitmap.compress(Bitmap.CompressFormat.JPEG, quality, fos)
        }
    } finally {
        if (scaledBitmap !== frame) {
            scaledBitmap.recycle()
        }
        frame.recycle()
    }
}

@OptIn(UnstableApi::class)
private fun buildFrameEffects(
    targetWidth: Int,
    targetHeight: Int,
    overlayPath: String?,
    filterMatrix: List<Float>?,
    brightness: Float,
    contrast: Float
): Effects {
    val effects = mutableListOf<Effect>()
    effects.add(
        Presentation.createForWidthAndHeight(
            targetWidth,
            targetHeight,
            Presentation.LAYOUT_SCALE_TO_FIT
        )
    )
    val matrixEffect = buildRgbMatrixEffectFromPreview(filterMatrix)
    if (matrixEffect != null) {
        // Canonical path: final matrix already encodes filter + adjustments.
        effects.add(matrixEffect)
    } else {
        // Legacy fallback when canonical matrix is unavailable.
        val normalizedContrast = (contrast.coerceIn(0.5f, 2f) - 1f).coerceIn(-1f, 1f)
        if (kotlin.math.abs(normalizedContrast) > 0.0001f) {
            effects.add(Contrast(normalizedContrast))
        }
        if (kotlin.math.abs(brightness) > 0.0001f) {
            effects.add(Brightness(brightness.coerceIn(-1f, 1f)))
        }
    }
    if (!overlayPath.isNullOrEmpty()) {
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

@OptIn(UnstableApi::class)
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

@OptIn(UnstableApi::class)
private fun renderSingleFrameVideo(
    videoPath: String,
    timeMs: Int,
    tempOutPath: String,
    targetWidth: Int,
    targetHeight: Int,
    overlayPath: String?,
    filterMatrix: List<Float>?,
    brightness: Float,
    contrast: Float
): Boolean {
    val appContext = AppContextHolder.appContext ?: return false
    val retriever = MediaMetadataRetriever()
    var durationMs = 0L
    try {
        retriever.setDataSource(videoPath)
        durationMs = retriever
            .extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
            ?.toLongOrNull()
            ?: 0L
    } catch (_: Throwable) {
        durationMs = 0L
    } finally {
        try { retriever.release() } catch (_: Throwable) {}
    }
    if (durationMs <= 0L) return false
    val startMs = timeMs.coerceAtLeast(0).toLong().coerceAtMost((durationMs - 1L).coerceAtLeast(0L))
    val endMs = (startMs + 120L).coerceAtMost(durationMs).coerceAtLeast(startMs + 1L)
    val mediaItem = MediaItem.Builder()
        .setUri(videoPath)
        .setClippingConfiguration(
            MediaItem.ClippingConfiguration.Builder()
                .setStartPositionMs(startMs)
                .setEndPositionMs(endMs)
                .build()
        )
        .build()
    val edited = EditedMediaItem.Builder(mediaItem)
        .setRemoveAudio(true)
        .setEffects(
            buildFrameEffects(
                targetWidth,
                targetHeight,
                overlayPath,
                filterMatrix,
                brightness,
                contrast
            )
        )
        .build()
    val composition = Composition.Builder(
        listOf(
            EditedMediaItemSequence.Builder(listOf(edited)).setIsLooping(false).build()
        )
    ).build()

    val thread = HandlerThread("media3-frame-extractor").apply { start() }
    val handler = Handler(thread.looper)
    val ready = CountDownLatch(1)
    val done = CountDownLatch(1)
    var ok = false
    var createErr: Throwable? = null
    var transformer: Transformer? = null
    handler.post {
        try {
            transformer = Transformer.Builder(appContext)
                .setLooper(thread.looper)
                .setAudioMimeType(MimeTypes.AUDIO_AAC)
                .setVideoMimeType(MimeTypes.VIDEO_H264)
                .setEnsureFileStartsOnVideoFrameEnabled(true)
                .addListener(object : Transformer.Listener {
                    override fun onCompleted(composition: Composition, result: ExportResult) {
                        ok = true
                        done.countDown()
                    }
                    override fun onError(
                        composition: Composition,
                        result: ExportResult,
                        exception: ExportException
                    ) {
                        Log.e(TAG, "Media3 single-frame transform failed", exception)
                        done.countDown()
                    }
                })
                .build()
        } catch (t: Throwable) {
            createErr = t
        } finally {
            ready.countDown()
        }
    }
    if (!ready.await(5, TimeUnit.SECONDS) || transformer == null) {
        thread.quitSafely()
        if (createErr != null) Log.e(TAG, "Transformer init failed", createErr)
        return false
    }
    val started = CountDownLatch(1)
    handler.post {
        try {
            transformer?.start(composition, tempOutPath)
        } catch (t: Throwable) {
            Log.e(TAG, "Media3 single-frame start failed", t)
            done.countDown()
        } finally {
            started.countDown()
        }
    }
    started.await(5, TimeUnit.SECONDS)
    done.await(20, TimeUnit.SECONDS)
    thread.quitSafely()
    return ok
}

private object AppContextHolder {
    var appContext: android.content.Context? = null
}

internal fun setFrameExtractorAppContext(context: android.content.Context) {
    AppContextHolder.appContext = context.applicationContext
}

/**
 * Extracts a single frame at [timeMs] (milliseconds), scales to fit 1080×1920 with black padding,
 * optionally draws [overlayPath] on top, applies brightness/contrast, and writes JPEG to [outputPath].
 * Returns output path on success, null on failure.
 */
internal fun extractFrameAtTime(
    videoPath: String,
    timeMs: Int,
    outputPath: String,
    overlayPath: String?,
    filterMatrix: List<Float>?,
    brightness: Float,
    contrast: Float
): String? {
    try {
        val file = File(videoPath)
        if (!file.exists()) {
            Log.e(TAG, "Video file not found: $videoPath")
            return null
        }
        val appContext = AppContextHolder.appContext
        if (appContext == null) {
            Log.e(TAG, "Frame extractor context not initialized")
            return null
        }
        val tempRendered = File(
            appContext.cacheDir,
            "frame_extract_${SystemClock.elapsedRealtimeNanos()}.mp4"
        )
        val transformed = renderSingleFrameVideo(
            videoPath = videoPath,
            timeMs = timeMs,
            tempOutPath = tempRendered.absolutePath,
            targetWidth = TARGET_WIDTH,
            targetHeight = TARGET_HEIGHT,
            overlayPath = overlayPath,
            filterMatrix = filterMatrix,
            brightness = brightness,
            contrast = contrast
        )
        if (!transformed || !tempRendered.exists()) {
            tempRendered.delete()
            return null
        }
        val retriever = MediaMetadataRetriever()
        retriever.setDataSource(tempRendered.absolutePath)
        val frame = retriever.getFrameAtTime(0L, MediaMetadataRetriever.OPTION_CLOSEST)
        retriever.release()
        tempRendered.delete()

        if (frame == null || frame.width <= 0 || frame.height <= 0) {
            Log.e(TAG, "No frame at $timeMs ms")
            return null
        }

        val outBitmap = Bitmap.createBitmap(TARGET_WIDTH, TARGET_HEIGHT, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(outBitmap)
        canvas.drawColor(android.graphics.Color.BLACK)

        val srcW = frame.width.toFloat()
        val srcH = frame.height.toFloat()
        val dstW = TARGET_WIDTH.toFloat()
        val dstH = TARGET_HEIGHT.toFloat()
        val scale = minOf(dstW / srcW, dstH / srcH)
        val drawW = (srcW * scale).toInt()
        val drawH = (srcH * scale).toInt()
        val left = ((dstW - drawW) / 2f).toInt()
        val top = ((dstH - drawH) / 2f).toInt()

        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        canvas.drawBitmap(frame, null, android.graphics.Rect(left, top, left + drawW, top + drawH), paint)
        frame.recycle()

        FileOutputStream(outputPath).use { fos ->
            outBitmap.compress(Bitmap.CompressFormat.JPEG, JPEG_QUALITY, fos)
        }
        outBitmap.recycle()

        return outputPath
    } catch (e: Exception) {
        Log.e(TAG, "extractFrameAtTime failed", e)
        File(outputPath).takeIf { it.exists() }?.delete()
        return null
    }
}

/**
 * Lightweight frame extraction for timeline thumbnails.
 * Resizes to fit within [maxWidth] x [maxHeight] while maintaining aspect ratio.
 * No overlays or color filters.
 */
internal fun extractThumbnail(
    videoPath: String,
    timeMs: Int,
    outputPath: String,
    filterMatrix: List<Float>?,
    brightness: Float,
    contrast: Float,
    quality: Int,
    maxHeight: Int,
    maxWidth: Int
): String? {
    try {
        val file = File(videoPath)
        if (!file.exists()) return null
        if (isThumbnailColorAdjustmentNoOp(filterMatrix, brightness, contrast)) {
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(videoPath)
                val frame = retriever.getFrameAtTime(
                    timeMs.toLong().coerceAtLeast(0L) * 1000L,
                    MediaMetadataRetriever.OPTION_CLOSEST_SYNC
                ) ?: return null
                writeThumbnailBitmap(
                    frame = frame,
                    outputPath = outputPath,
                    quality = quality,
                    maxWidth = maxWidth,
                    maxHeight = maxHeight
                )
                return outputPath
            } finally {
                try { retriever.release() } catch (_: Throwable) {}
            }
        }
        val appContext = AppContextHolder.appContext
        if (appContext == null) {
            Log.e(TAG, "Frame extractor context not initialized")
            return null
        }
        val sourceSize = runCatching {
            val retriever = MediaMetadataRetriever()
            try {
                retriever.setDataSource(videoPath)
                retrieverVideoSize(retriever)
            } finally {
                try { retriever.release() } catch (_: Throwable) {}
            }
        }.getOrNull()
        val renderTarget = fitThumbnailSize(
            sourceWidth = sourceSize?.width ?: TARGET_WIDTH,
            sourceHeight = sourceSize?.height ?: TARGET_HEIGHT,
            maxWidth = maxWidth,
            maxHeight = maxHeight
        )
        val tempRendered = File(
            appContext.cacheDir,
            "thumb_extract_${SystemClock.elapsedRealtimeNanos()}.mp4"
        )
        val transformed = renderSingleFrameVideo(
            videoPath = videoPath,
            timeMs = timeMs,
            tempOutPath = tempRendered.absolutePath,
            targetWidth = renderTarget.width,
            targetHeight = renderTarget.height,
            overlayPath = null,
            filterMatrix = filterMatrix,
            brightness = brightness,
            contrast = contrast
        )
        if (!transformed || !tempRendered.exists()) {
            tempRendered.delete()
            return null
        }
        val retriever = MediaMetadataRetriever()
        retriever.setDataSource(tempRendered.absolutePath)
        val frame = retriever.getFrameAtTime(0L, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
        retriever.release()
        tempRendered.delete()

        if (frame == null) return null

        writeThumbnailBitmap(
            frame = frame,
            outputPath = outputPath,
            quality = quality,
            maxWidth = maxWidth,
            maxHeight = maxHeight
        )

        return outputPath
    } catch (e: Exception) {
        Log.e(TAG, "extractThumbnail failed", e)
        try { File(outputPath).delete() } catch (_: Exception) {}
        return null
    }
}

/**
 * Batch-extract lightweight thumbnails using [MediaMetadataRetriever] directly.
 * Opens the retriever once, extracts frames at all requested times, writes JPEGs.
 * Returns the list of successfully written output paths.
 *
 * This is orders of magnitude faster than [extractThumbnail] which uses
 * Media3 Transformer per frame.
 */
internal fun batchExtractThumbnails(
    videoPath: String,
    requests: List<Map<String, Any?>>,
): List<String> {
    return streamExtractThumbnails(
        videoPath = videoPath,
        requestId = "",
        requests = requests,
        isCancelled = { false },
        onThumbnail = null
    )
}

/**
 * Extract thumbnails and optionally emit each generated path immediately.
 */
internal fun streamExtractThumbnails(
    videoPath: String,
    requestId: String,
    requests: List<Map<String, Any?>>,
    isCancelled: () -> Boolean,
    onThumbnail: ((Map<String, Any?>) -> Unit)?,
): List<String> {
    val results = mutableListOf<String>()
    val file = File(videoPath)
    if (!file.exists()) return results

    val retriever = MediaMetadataRetriever()
    try {
        retriever.setDataSource(videoPath)
    } catch (t: Throwable) {
        Log.e(TAG, "batchExtractThumbnails: cannot open $videoPath", t)
        try { retriever.release() } catch (_: Throwable) {}
        return results
    }

    try {
        for (req in requests) {
            if (isCancelled()) break
            val outputPath = req["outputPath"] as? String ?: continue
            val index = (req["index"] as? Number)?.toInt()
            val timeMs = ((req["timeMs"] as? Number)?.toLong() ?: 0L).coerceAtLeast(0L)
            val quality = ((req["quality"] as? Number)?.toInt() ?: 75).coerceIn(1, 100)
            val maxWidth = (req["maxWidth"] as? Number)?.toInt() ?: 0
            val maxHeight = (req["maxHeight"] as? Number)?.toInt() ?: 0

            try {
                val frame = retriever.getFrameAtTime(
                    timeMs * 1000L,
                    MediaMetadataRetriever.OPTION_CLOSEST_SYNC
                ) ?: continue

                writeThumbnailBitmap(
                    frame = frame,
                    outputPath = outputPath,
                    quality = quality,
                    maxWidth = maxWidth,
                    maxHeight = maxHeight
                )
                results.add(outputPath)
                if (onThumbnail != null) {
                    val event = mutableMapOf<String, Any?>(
                        "type" to "thumbnail",
                        "requestId" to requestId,
                        "path" to outputPath,
                        "outputPath" to outputPath
                    )
                    if (index != null) event["index"] = index
                    onThumbnail(event)
                }
            } catch (e: Exception) {
                Log.w(TAG, "batchExtractThumbnails: failed frame at ${timeMs}ms", e)
                try { File(outputPath).delete() } catch (_: Exception) {}
            }
        }
    } finally {
        try { retriever.release() } catch (_: Throwable) {}
    }
    return results
}
