package com.neosenth.vihi

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val configChannelName = "com.neosenth.vihi/app_config"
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
  }
}
