package com.neosenth.vihi

import android.graphics.BitmapFactory
import android.graphics.SurfaceTexture
import android.opengl.GLES20
import android.opengl.GLES11Ext
import android.opengl.Matrix
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer

private const val VERTEX_SHADER = """
attribute vec4 aPosition;
attribute vec2 aTexCoord;
varying vec2 vTexCoord;
uniform mat4 uTexMatrix;
void main() {
  gl_Position = aPosition;
  vec4 tex = uTexMatrix * vec4(aTexCoord, 0.0, 1.0);
  vTexCoord = tex.xy;
}
"""

private const val FRAGMENT_SHADER = """
#extension GL_OES_EGL_image_external : require
precision mediump float;
varying vec2 vTexCoord;
uniform samplerExternalOES uTexture;
uniform float uBrightness;
uniform float uContrast;
void main() {
  vec4 c = texture2D(uTexture, vTexCoord);
  c.rgb = (c.rgb - 0.5) * uContrast + 0.5 + uBrightness;
  gl_FragColor = c;
}
"""

private const val OVERLAY_VERTEX_SHADER = """
attribute vec4 aPosition;
attribute vec2 aTexCoord;
varying vec2 vTexCoord;
void main() {
  gl_Position = aPosition;
  vTexCoord = aTexCoord;
}
"""

private const val OVERLAY_FRAGMENT_SHADER = """
precision mediump float;
varying vec2 vTexCoord;
uniform sampler2D uTexture;
void main() {
  gl_FragColor = texture2D(uTexture, vTexCoord);
}
"""

private const val TARGET_ASPECT = 1080f / 1920f

/** Full-screen quad in NDC (-1..1). */
private val FULLSCREEN_POS = floatArrayOf(
    -1f, -1f, 1f, -1f, -1f, 1f, 1f, 1f
)

/**
 * OES video texture coordinates in canonical orientation.
 * SurfaceTexture transform matrix handles crop/rotation/mirroring for decoder output.
 */
private val VIDEO_TEX = floatArrayOf(
    0f, 0f, 1f, 0f, 0f, 1f, 1f, 1f
)

/** 2D overlay bitmap coordinates (flip V so PNG draws upright). */
private val OVERLAY_TEX = floatArrayOf(
    0f, 1f, 1f, 1f, 0f, 0f, 1f, 0f
)

/**
 * Draws video from SurfaceTexture to the current surface with scale-to-fit (letterbox/pillarbox),
 * optional overlay, and brightness/contrast.
 */
class VideoGlDrawer(
    private val videoTextureId: Int,
    private val surfaceTexture: SurfaceTexture,
    private val overlayPath: String?,
    private val brightness: Float,
    private val contrast: Float
) {
    private val textureMatrix = FloatArray(16)
    private var program = 0
    private var textureUniform = 0
    private var brightnessUniform = 0
    private var contrastUniform = 0
    private var texMatrixUniform = 0
    private var positionAttrib = 0
    private var texCoordAttrib = 0
    private var overlayTexture = 0
    private var videoWidth = 0
    private var videoHeight = 0
    private var rotationDegrees = 0

    private var overlayProgram = 0
    private var overlayTextureUniform = 0
    private var overlayPositionAttrib = 0
    private var overlayTexCoordAttrib = 0
    private var fullscreenPosBuf: java.nio.FloatBuffer? = null
    private var fullscreenTexBuf: java.nio.FloatBuffer? = null

    fun getTextureMatrix(): FloatArray = textureMatrix

    fun setVideoSize(width: Int, height: Int, rotation: Int = 0) {
        videoWidth = width
        videoHeight = height
        rotationDegrees = ((rotation % 360) + 360) % 360
    }

    fun surfaceCreated() {
        Matrix.setIdentityM(textureMatrix, 0)
        program = createProgram(VERTEX_SHADER, FRAGMENT_SHADER)
        textureUniform = GLES20.glGetUniformLocation(program, "uTexture")
        brightnessUniform = GLES20.glGetUniformLocation(program, "uBrightness")
        contrastUniform = GLES20.glGetUniformLocation(program, "uContrast")
        texMatrixUniform = GLES20.glGetUniformLocation(program, "uTexMatrix")
        positionAttrib = GLES20.glGetAttribLocation(program, "aPosition")
        texCoordAttrib = GLES20.glGetAttribLocation(program, "aTexCoord")
        if (overlayPath != null) {
            overlayTexture = loadTexture(overlayPath)
            overlayProgram = createProgram(OVERLAY_VERTEX_SHADER, OVERLAY_FRAGMENT_SHADER)
            overlayTextureUniform = GLES20.glGetUniformLocation(overlayProgram, "uTexture")
            overlayPositionAttrib = GLES20.glGetAttribLocation(overlayProgram, "aPosition")
            overlayTexCoordAttrib = GLES20.glGetAttribLocation(overlayProgram, "aTexCoord")
            fullscreenPosBuf = ByteBuffer.allocateDirect(FULLSCREEN_POS.size * 4).order(ByteOrder.nativeOrder()).asFloatBuffer().put(FULLSCREEN_POS)
            fullscreenTexBuf = ByteBuffer.allocateDirect(OVERLAY_TEX.size * 4).order(ByteOrder.nativeOrder()).asFloatBuffer().put(OVERLAY_TEX)
            fullscreenPosBuf!!.position(0)
            fullscreenTexBuf!!.position(0)
        }
    }

    fun drawFrame() {
        GLES20.glClearColor(0f, 0f, 0f, 1f)
        GLES20.glClear(GLES20.GL_COLOR_BUFFER_BIT)
        GLES20.glViewport(0, 0, 1080, 1920)

        val (posBuf, texBuf) = computeQuad()
        GLES20.glUseProgram(program)
        GLES20.glUniform1i(textureUniform, 0)
        GLES20.glUniform1f(brightnessUniform, brightness / 100f)
        GLES20.glUniform1f(contrastUniform, contrast)
        GLES20.glUniformMatrix4fv(texMatrixUniform, 1, false, textureMatrix, 0)

        GLES20.glActiveTexture(GLES20.GL_TEXTURE0)
        GLES20.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, videoTextureId)

        GLES20.glEnableVertexAttribArray(positionAttrib)
        GLES20.glVertexAttribPointer(positionAttrib, 2, GLES20.GL_FLOAT, false, 0, posBuf)
        GLES20.glEnableVertexAttribArray(texCoordAttrib)
        GLES20.glVertexAttribPointer(texCoordAttrib, 2, GLES20.GL_FLOAT, false, 0, texBuf)
        GLES20.glDrawArrays(GLES20.GL_TRIANGLE_STRIP, 0, 4)
        GLES20.glDisableVertexAttribArray(positionAttrib)
        GLES20.glDisableVertexAttribArray(texCoordAttrib)
        GLES20.glBindTexture(GLES11Ext.GL_TEXTURE_EXTERNAL_OES, 0)

        if (overlayTexture != 0 && overlayProgram != 0 && fullscreenPosBuf != null && fullscreenTexBuf != null) {
            GLES20.glEnable(GLES20.GL_BLEND)
            GLES20.glBlendFunc(GLES20.GL_SRC_ALPHA, GLES20.GL_ONE_MINUS_SRC_ALPHA)
            GLES20.glUseProgram(overlayProgram)
            GLES20.glUniform1i(overlayTextureUniform, 0)
            GLES20.glActiveTexture(GLES20.GL_TEXTURE0)
            GLES20.glBindTexture(GLES20.GL_TEXTURE_2D, overlayTexture)
            GLES20.glEnableVertexAttribArray(overlayPositionAttrib)
            GLES20.glVertexAttribPointer(overlayPositionAttrib, 2, GLES20.GL_FLOAT, false, 0, fullscreenPosBuf)
            GLES20.glEnableVertexAttribArray(overlayTexCoordAttrib)
            GLES20.glVertexAttribPointer(overlayTexCoordAttrib, 2, GLES20.GL_FLOAT, false, 0, fullscreenTexBuf)
            GLES20.glDrawArrays(GLES20.GL_TRIANGLE_STRIP, 0, 4)
            GLES20.glDisableVertexAttribArray(overlayPositionAttrib)
            GLES20.glDisableVertexAttribArray(overlayTexCoordAttrib)
            GLES20.glBindTexture(GLES20.GL_TEXTURE_2D, 0)
            GLES20.glDisable(GLES20.GL_BLEND)
        }
    }

    private fun computeQuad(): Pair<FloatBuffer, FloatBuffer> {
        val srcW = if (videoWidth > 0) videoWidth else 1080
        val srcH = if (videoHeight > 0) videoHeight else 1920
        val swapForRotation = rotationDegrees == 90 || rotationDegrees == 270
        val vw = if (swapForRotation) srcH else srcW
        val vh = if (swapForRotation) srcW else srcH
        val videoAspect = vw.toFloat() / vh
        val (w, h) = if (videoAspect > TARGET_ASPECT) {
            val h2 = 2f
            val w2 = 2f * TARGET_ASPECT / videoAspect
            w2 to h2
        } else {
            val w2 = 2f
            val h2 = 2f * videoAspect / TARGET_ASPECT
            w2 to h2
        }
        val pos = floatArrayOf(
            -w / 2, -h / 2, w / 2, -h / 2, -w / 2, h / 2, w / 2, h / 2
        )
        val tex = floatArrayOf(
            VIDEO_TEX[0], VIDEO_TEX[1],
            VIDEO_TEX[2], VIDEO_TEX[3],
            VIDEO_TEX[4], VIDEO_TEX[5],
            VIDEO_TEX[6], VIDEO_TEX[7]
        )
        val posBuf = ByteBuffer.allocateDirect(4 * 8).order(ByteOrder.nativeOrder()).asFloatBuffer().put(pos)
        val texBuf = ByteBuffer.allocateDirect(4 * 8).order(ByteOrder.nativeOrder()).asFloatBuffer().put(tex)
        posBuf.position(0)
        texBuf.position(0)
        return posBuf to texBuf
    }

    private fun createProgram(vertexSource: String, fragmentSource: String): Int {
        val vs = loadShader(GLES20.GL_VERTEX_SHADER, vertexSource)
        val fs = loadShader(GLES20.GL_FRAGMENT_SHADER, fragmentSource)
        val p = GLES20.glCreateProgram()
        GLES20.glAttachShader(p, vs)
        GLES20.glAttachShader(p, fs)
        GLES20.glLinkProgram(p)
        return p
    }

    private fun loadShader(type: Int, source: String): Int {
        val shader = GLES20.glCreateShader(type)
        GLES20.glShaderSource(shader, source)
        GLES20.glCompileShader(shader)
        return shader
    }

    private fun loadTexture(path: String): Int {
        val tex = IntArray(1)
        GLES20.glGenTextures(1, tex, 0)
        GLES20.glBindTexture(GLES20.GL_TEXTURE_2D, tex[0])
        val opts = BitmapFactory.Options().apply { inScaled = false }
        val bmp = BitmapFactory.decodeFile(path, opts) ?: return tex[0]
        android.opengl.GLUtils.texImage2D(GLES20.GL_TEXTURE_2D, 0, bmp, 0)
        bmp.recycle()
        GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D, GLES20.GL_TEXTURE_MIN_FILTER, GLES20.GL_LINEAR)
        GLES20.glTexParameteri(GLES20.GL_TEXTURE_2D, GLES20.GL_TEXTURE_MAG_FILTER, GLES20.GL_LINEAR)
        GLES20.glBindTexture(GLES20.GL_TEXTURE_2D, 0)
        return tex[0]
    }
}
