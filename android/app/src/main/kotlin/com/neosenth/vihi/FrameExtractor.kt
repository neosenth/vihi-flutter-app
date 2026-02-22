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

@OptIn(UnstableApi::class)
private fun buildFrameEffects(
    targetWidth: Int,
    targetHeight: Int,
    overlayPath: String?,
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
    if (kotlin.math.abs(contrast - 1f) > 0.0001f) {
        effects.add(Contrast(contrast))
    }
    if (kotlin.math.abs(brightness) > 0.0001f) {
        effects.add(Brightness((brightness / 100f).coerceIn(-1f, 1f)))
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
private fun renderSingleFrameVideo(
    videoPath: String,
    timeMs: Int,
    tempOutPath: String,
    targetWidth: Int,
    targetHeight: Int,
    overlayPath: String?,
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
        .setEffects(buildFrameEffects(targetWidth, targetHeight, overlayPath, brightness, contrast))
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
    quality: Int,
    maxHeight: Int,
    maxWidth: Int
): String? {
    try {
        val file = File(videoPath)
        if (!file.exists()) return null
        val appContext = AppContextHolder.appContext
        if (appContext == null) {
            Log.e(TAG, "Frame extractor context not initialized")
            return null
        }
        val thumbTargetW = if (maxWidth > 0) maxWidth else TARGET_WIDTH
        val thumbTargetH = if (maxHeight > 0) maxHeight else TARGET_HEIGHT
        val tempRendered = File(
            appContext.cacheDir,
            "thumb_extract_${SystemClock.elapsedRealtimeNanos()}.mp4"
        )
        val transformed = renderSingleFrameVideo(
            videoPath = videoPath,
            timeMs = timeMs,
            tempOutPath = tempRendered.absolutePath,
            targetWidth = thumbTargetW,
            targetHeight = thumbTargetH,
            overlayPath = null,
            brightness = 0f,
            contrast = 1f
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

        val originalWidth = frame.width
        val originalHeight = frame.height
        var newWidth = originalWidth
        var newHeight = originalHeight

        if (maxHeight > 0 && maxWidth > 0) {
            // Scale to fit within box
            val ratio = kotlin.math.min(maxWidth.toFloat() / originalWidth, maxHeight.toFloat() / originalHeight)
            newWidth = (originalWidth * ratio).toInt()
            newHeight = (originalHeight * ratio).toInt()
        } else if (maxHeight > 0) {
            val ratio = maxHeight.toFloat() / originalHeight
            newWidth = (originalWidth * ratio).toInt()
            newHeight = maxHeight
        } else if (maxWidth > 0) {
            val ratio = maxWidth.toFloat() / originalWidth
            newWidth = maxWidth
            newHeight = (originalHeight * ratio).toInt()
        }

        val scaledBitmap = if (newWidth != originalWidth || newHeight != originalHeight) {
            Bitmap.createScaledBitmap(frame, newWidth, newHeight, true)
        } else {
            frame
        }
        
        if (scaledBitmap != frame) {
            frame.recycle()
        }

        FileOutputStream(outputPath).use { fos ->
            scaledBitmap.compress(Bitmap.CompressFormat.JPEG, quality, fos)
        }
        
        if (scaledBitmap != frame) {
            scaledBitmap.recycle()
        } else {
            frame.recycle()
        }

        return outputPath
    } catch (e: Exception) {
        Log.e(TAG, "extractThumbnail failed", e)
        try { File(outputPath).delete() } catch (_: Exception) {}
        return null
    }
}
