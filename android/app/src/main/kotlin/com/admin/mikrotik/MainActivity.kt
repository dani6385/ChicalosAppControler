package com.chicalos.controler

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(){
  private val channelName = "chicalos_app/device_settings"

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
      .setMethodCallHandler { call, result ->
        val pkg = call.argument<String>("packageName") ?: packageName
        val channelId = call.argument<String>("channelId") ?: "chicalos_app_notifications"

        when (call.method) {
          "openNotificationSettings" -> {
            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
              Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, pkg)
                putExtra(Settings.EXTRA_CHANNEL_ID, channelId)
              }
            } else {
              Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$pkg")
              }
            }
            startActivity(intent)
            result.success(true)
          }
          "openAppInfoSettings" -> {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
              data = Uri.parse("package:$pkg")
            }
            startActivity(intent)
            result.success(true)
          }
          else -> result.notImplemented()
        }
      }
  }
}
