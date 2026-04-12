package com.neosenth.vihi

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val configChannelName = "com.neosenth.vihi/app_config"
  private val shareTargetsChannelName = "com.neosenth.vihi/share_targets"
  private val appUpdateNativeChannelName = "com.neosenth.vihi/app_update_native"
  private var videoExportPlugin: VideoExportPlugin? = null

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    videoExportPlugin = VideoExportPlugin(
      messenger = flutterEngine.dartExecutor.binaryMessenger,
      appContext = applicationContext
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
  }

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
      targets += mapOf(
        "packageName" to targetPackageName,
        "label" to if (label.isEmpty()) targetPackageName else label,
        "brandKey" to knownBrandKey(targetPackageName)
      )
    }
    return targets.take(8)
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
      pkg.contains("facebook") -> "facebook"
      pkg.contains("snapchat") -> "snapchat"
      pkg.contains("telegram") -> "telegram"
      pkg.contains("gmail") || pkg.contains("com.google.android.gm") -> "gmail"
      pkg.contains("message") || pkg.contains("mms") || pkg.contains("sms") -> "messages"
      pkg.contains("twitter") || pkg.endsWith(".x") -> "x"
      pkg.contains("threads") -> "threads"
      else -> ""
    }
  }
}
