package com.neosenth.vihi

import android.app.AlarmManager
import android.app.PendingIntent
import android.app.Activity
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageManager
import android.os.Build
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Bundle
import android.util.Base64
import androidx.core.view.WindowCompat
import com.google.android.gms.auth.api.identity.GetPhoneNumberHintIntentRequest
import com.google.android.gms.auth.api.identity.Identity
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.security.MessageDigest
import java.util.Locale

class MainActivity : FlutterActivity() {
  private val configChannelName = "com.neosenth.vihi/app_config"
  private val shareTargetsChannelName = "com.neosenth.vihi/share_targets"
  private val appUpdateNativeChannelName = "com.neosenth.vihi/app_update_native"
  private val phoneNumberHintChannelName = "com.neosenth.vihi/phone_number_hint"
  private val imageCompressionChannelName = "com.neosenth.vihi/image_compression"
  private var videoExportPlugin: VideoExportPlugin? = null
  private var imageCompressionPlugin: ImageCompressionPlugin? = null
  private var selfieCapturePlugin: SelfieCapturePlugin? = null
  private var pendingPhoneNumberHintResult: MethodChannel.Result? = null
  private val phoneNumberHintRequestCode = 7301

  override fun onCreate(savedInstanceState: Bundle?) {
    WindowCompat.setDecorFitsSystemWindows(window, false)
    super.onCreate(savedInstanceState)
  }

  override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
    if (requestCode != phoneNumberHintRequestCode) {
      super.onActivityResult(requestCode, resultCode, data)
      return
    }

    val pendingResult = pendingPhoneNumberHintResult ?: return
    pendingPhoneNumberHintResult = null
    if (resultCode != Activity.RESULT_OK || data == null) {
      pendingResult.success(mapOf("status" to "cancelled"))
      return
    }

    try {
      val phoneNumber = Identity.getSignInClient(this)
        .getPhoneNumberFromIntent(data)
        .trim()
      if (phoneNumber.isEmpty()) {
        pendingResult.success(
          mapOf(
            "status" to "unavailable",
            "diagnosticCode" to "empty_selection"
          )
        )
      } else {
        pendingResult.success(
          mapOf(
            "status" to "selected",
            "phoneNumber" to phoneNumber
          )
        )
      }
    } catch (_: Exception) {
      pendingResult.success(
        mapOf(
          "status" to "error",
          "diagnosticCode" to "selection_failed"
        )
      )
    }
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    videoExportPlugin = VideoExportPlugin(
      messenger = flutterEngine.dartExecutor.binaryMessenger,
      appContext = applicationContext
    )
    imageCompressionPlugin = ImageCompressionPlugin()
    selfieCapturePlugin = SelfieCapturePlugin(
      activity = this,
      messenger = flutterEngine.dartExecutor.binaryMessenger,
      registry = flutterEngine.platformViewsController.registry
    )
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, configChannelName)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "isMapsApiKeyConfigured" -> {
            try {
              val ai = packageManager.getApplicationInfo(packageName, android.content.pm.PackageManager.GET_META_DATA)
              val apiKey = ai.metaData?.getString("com.google.android.geo.API_KEY")?.trim().orEmpty()
              result.success(apiKey.isNotEmpty())
            } catch (e: Exception) {
              result.success(false)
            }
          }
          "getMapsApiKey" -> {
            try {
              val ai = packageManager.getApplicationInfo(packageName, android.content.pm.PackageManager.GET_META_DATA)
              val apiKey = ai.metaData?.getString("com.google.android.geo.API_KEY")?.trim().orEmpty()
              result.success(apiKey)
            } catch (e: Exception) {
              result.success("")
            }
          }
          "getMapsPlatformHeaders" -> {
            result.success(mapsPlatformHeaders())
          }
          else -> result.notImplemented()
        }
      }
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareTargetsChannelName)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "getShareTargets" -> {
            result.success(getShareTargets())
          }
          "shareTextToTarget" -> {
            val packageName = call.argument<String>("packageName")?.trim().orEmpty()
            val text = call.argument<String>("text")?.trim().orEmpty()
            val subject = call.argument<String>("subject")?.trim()
            result.success(shareTextToTarget(packageName = packageName, text = text, subject = subject))
          }
          else -> result.notImplemented()
        }
      }
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, appUpdateNativeChannelName)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "scheduleAppRelaunch" -> result.success(scheduleAppRelaunch())
          else -> result.notImplemented()
        }
      }
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, phoneNumberHintChannelName)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "requestPhoneNumberHint" -> requestPhoneNumberHint(result)
          else -> result.notImplemented()
        }
      }
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, imageCompressionChannelName)
      .setMethodCallHandler(imageCompressionPlugin)
  }

  override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
    imageCompressionPlugin?.shutdown()
    imageCompressionPlugin = null
    selfieCapturePlugin?.shutdown()
    selfieCapturePlugin = null
    videoExportPlugin = null
    super.cleanUpFlutterEngine(flutterEngine)
  }

  private fun requestPhoneNumberHint(result: MethodChannel.Result) {
    if (pendingPhoneNumberHintResult != null) {
      result.success(
        mapOf(
          "status" to "unavailable",
          "diagnosticCode" to "request_in_progress"
        )
      )
      return
    }

    val request = GetPhoneNumberHintIntentRequest.builder().build()
    Identity.getSignInClient(this)
      .getPhoneNumberHintIntent(request)
      .addOnSuccessListener { pendingIntent ->
        try {
          pendingPhoneNumberHintResult = result
          startIntentSenderForResult(
            pendingIntent.intentSender,
            phoneNumberHintRequestCode,
            null,
            0,
            0,
            0
          )
        } catch (_: IntentSender.SendIntentException) {
          pendingPhoneNumberHintResult = null
          result.success(
            mapOf(
              "status" to "unavailable",
              "diagnosticCode" to "launch_failed"
            )
          )
        } catch (_: Exception) {
          pendingPhoneNumberHintResult = null
          result.success(
            mapOf(
              "status" to "error",
              "diagnosticCode" to "launch_error"
            )
          )
        }
      }
      .addOnFailureListener {
        result.success(
          mapOf(
            "status" to "unavailable",
            "diagnosticCode" to "hint_unavailable"
          )
        )
      }
  }

  private fun mapsPlatformHeaders(): Map<String, String> {
    val headers = mutableMapOf<String, String>()
    val appPackageName = packageName.trim()
    if (appPackageName.isNotEmpty()) {
      headers["X-Android-Package"] = appPackageName
    }
    val certSha1 = signingCertificateSha1()
    if (certSha1.isNotEmpty()) {
      headers["X-Android-Cert"] = certSha1
    }
    return headers
  }

  private fun signingCertificateSha1(): String {
    return try {
      val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
        val packageInfo = packageManager.getPackageInfo(
          packageName,
          PackageManager.GET_SIGNING_CERTIFICATES
        )
        val signingInfo = packageInfo.signingInfo ?: return ""
        if (signingInfo.hasMultipleSigners()) {
          signingInfo.apkContentsSigners ?: emptyArray()
        } else {
          signingInfo.signingCertificateHistory ?: emptyArray()
        }
      } else {
        @Suppress("DEPRECATION")
        val packageInfo = packageManager.getPackageInfo(
          packageName,
          PackageManager.GET_SIGNATURES
        )
        @Suppress("DEPRECATION")
        packageInfo.signatures ?: emptyArray()
      }
      val signature = signatures.firstOrNull() ?: return ""
      val digest = MessageDigest.getInstance("SHA1").digest(signature.toByteArray())
      digest.joinToString("") { byte ->
        String.format(Locale.US, "%02x", byte.toInt() and 0xff)
      }
    } catch (_: Exception) {
      ""
    }
  }

  // Share targets we want to surface first, in priority order. Anything not
  // in this list is treated as a generic target and ordered after these,
  // keeping the resolver's own order among the leftovers. This mirrors the
  // Instagram-style sheet where messaging/social apps lead and utilities
  // (Bluetooth, Chrome, etc.) fall to the back.
  private val preferredBrandOrder = listOf(
    "whatsapp",
    "instagram",
    "messenger",
    "telegram",
    "snapchat",
    "messages",
    "signal",
    "x",
    "threads",
    "facebook",
    "gmail",
    "discord"
  )

  private fun getShareTargets(): List<Map<String, String>> {
    val intent = Intent(Intent.ACTION_SEND).apply {
      type = "text/plain"
    }
    val matches = packageManager.queryIntentActivities(intent, PackageManager.MATCH_DEFAULT_ONLY)
    val seenPackages = linkedSetOf<String>()
    val targets = mutableListOf<Map<String, String>>()
    for (match in matches) {
      val targetPackageName = match.activityInfo?.packageName?.trim().orEmpty()
      if (
        targetPackageName.isEmpty() ||
        targetPackageName == applicationContext.packageName ||
        !seenPackages.add(targetPackageName)
      ) {
        continue
      }
      val label = match.loadLabel(packageManager)?.toString()?.trim().orEmpty()
      if (isClipboardTarget(targetPackageName, label)) {
        continue
      }
      val iconBase64 = try {
        drawableToPngBase64(match.loadIcon(packageManager))
      } catch (_: Exception) {
        ""
      }
      targets += mapOf(
        "packageName" to targetPackageName,
        "label" to if (label.isEmpty()) targetPackageName else label,
        "brandKey" to knownBrandKey(targetPackageName),
        "iconBase64" to iconBase64
      )
    }
    // Stable sort: preferred brands first (by their order above), everyone
    // else keeps the system resolver ordering behind them.
    val ranked = targets.sortedBy { target ->
      val index = preferredBrandOrder.indexOf(target["brandKey"].orEmpty())
      if (index >= 0) index else Int.MAX_VALUE
    }
    return ranked.take(8)
  }

  private fun shareTextToTarget(packageName: String, text: String, subject: String?): Boolean {
    if (packageName.isBlank() || text.isBlank()) {
      return false
    }
    val intent = Intent(Intent.ACTION_SEND).apply {
      type = "text/plain"
      setPackage(packageName)
      putExtra(Intent.EXTRA_TEXT, text)
      if (!subject.isNullOrBlank()) {
        putExtra(Intent.EXTRA_SUBJECT, subject)
      }
      addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }
    return try {
      startActivity(intent)
      true
    } catch (_: Exception) {
      false
    }
  }

  private fun scheduleAppRelaunch(): Boolean {
    return try {
      val launchIntent = packageManager.getLaunchIntentForPackage(packageName) ?: return false
      val componentName = launchIntent.component ?: return false
      val restartIntent = Intent.makeRestartActivityTask(componentName).apply {
        launchIntent.extras?.let { putExtras(it) }
        addFlags(
          Intent.FLAG_ACTIVITY_NEW_TASK or
            Intent.FLAG_ACTIVITY_CLEAR_TOP or
            Intent.FLAG_ACTIVITY_CLEAR_TASK
        )
      }
      val pendingIntent = PendingIntent.getActivity(
        this,
        2049,
        restartIntent,
        PendingIntent.FLAG_CANCEL_CURRENT or PendingIntent.FLAG_IMMUTABLE
      )
      val alarmManager = getSystemService(ALARM_SERVICE) as? AlarmManager ?: return false
      alarmManager.set(
        AlarmManager.RTC,
        System.currentTimeMillis() + 250,
        pendingIntent
      )
      true
    } catch (_: Exception) {
      false
    }
  }

  private fun knownBrandKey(packageName: String): String {
    val pkg = packageName.lowercase()
    return when {
      pkg.contains("whatsapp") -> "whatsapp"
      pkg.contains("instagram") -> "instagram"
      // Facebook Messenger (com.facebook.orca) must be checked before the
      // generic facebook match below.
      pkg.contains("orca") || pkg.contains("messenger") -> "messenger"
      pkg.contains("facebook") -> "facebook"
      pkg.contains("snapchat") -> "snapchat"
      pkg.contains("telegram") -> "telegram"
      pkg.contains("org.thoughtcrime.securesms") || pkg.contains("signal") -> "signal"
      pkg.contains("com.discord") || pkg.contains("discord") -> "discord"
      pkg.contains("gmail") || pkg.contains("com.google.android.gm") -> "gmail"
      pkg.contains("message") || pkg.contains("mms") || pkg.contains("sms") -> "messages"
      pkg.contains("twitter") || pkg == "com.twitter.android" || pkg.endsWith(".x") -> "x"
      pkg.contains("threads") -> "threads"
      else -> ""
    }
  }

  private fun isClipboardTarget(packageName: String, label: String): Boolean {
    val pkg = packageName.lowercase()
    val normalizedLabel = label.lowercase()
    return pkg.contains("clipboard") ||
      normalizedLabel.contains("copy to clipboard") ||
      normalizedLabel == "clipboard"
  }

  private fun drawableToPngBase64(drawable: Drawable): String {
    val bitmap = when (drawable) {
      is BitmapDrawable -> drawable.bitmap
      else -> {
        val width = drawable.intrinsicWidth.takeIf { it > 0 } ?: 96
        val height = drawable.intrinsicHeight.takeIf { it > 0 } ?: 96
        Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888).also { bitmap ->
          val canvas = Canvas(bitmap)
          drawable.setBounds(0, 0, canvas.width, canvas.height)
          drawable.draw(canvas)
        }
      }
    }
    val output = ByteArrayOutputStream()
    bitmap.compress(Bitmap.CompressFormat.PNG, 100, output)
    return Base64.encodeToString(output.toByteArray(), Base64.NO_WRAP)
  }
}
