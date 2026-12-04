package com.expensmanage.expens_manage

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  private val channelName = "com.expensmanage.expens_manage/permissions"
  private val notificationRequestCode = 4001
  private var pendingPermissionResult: MethodChannel.Result? = null

  override fun onCreate(savedInstanceState: Bundle?) {
    WindowCompat.setDecorFitsSystemWindows(window, false)
    super.onCreate(savedInstanceState)
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "checkNotificationStatus" -> {
            result.success(getNotificationStatusMap())
          }
          "requestNotificationPermission" -> {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
              val enabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
              result.success(if (enabled) "granted" else "permanentlyDenied")
            } else if (
              ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS,
              ) == PackageManager.PERMISSION_GRANTED
            ) {
              result.success("granted")
            } else {
              pendingPermissionResult?.error(
                "CANCELLED",
                "Superseded by a new permission request",
                null,
              )
              pendingPermissionResult = result
              ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                notificationRequestCode,
              )
            }
          }
          "openAppSettings" -> {
            openNotificationOrAppSettings()
            result.success(true)
          }
          else -> result.notImplemented()
        }
      }
  }

  private fun getNotificationStatusMap(): Map<String, Any> {
    val enabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
      return mapOf(
        "granted" to enabled,
        "shouldShowRationale" to false,
        "sdkInt" to Build.VERSION.SDK_INT,
      )
    }
    val granted =
      ContextCompat.checkSelfPermission(
        this,
        Manifest.permission.POST_NOTIFICATIONS,
      ) == PackageManager.PERMISSION_GRANTED
    val shouldShowRationale = ActivityCompat.shouldShowRequestPermissionRationale(
      this,
      Manifest.permission.POST_NOTIFICATIONS,
    )
    return mapOf(
      "granted" to (granted && enabled),
      "shouldShowRationale" to shouldShowRationale,
      "sdkInt" to Build.VERSION.SDK_INT,
    )
  }

  override fun onRequestPermissionsResult(
    requestCode: Int,
    permissions: Array<out String>,
    grantResults: IntArray,
  ) {
    super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    if (requestCode == notificationRequestCode) {
      val result = pendingPermissionResult ?: return
      pendingPermissionResult = null
      val granted =
        grantResults.isNotEmpty() &&
          grantResults[0] == PackageManager.PERMISSION_GRANTED
      if (granted) {
        result.success("granted")
      } else {
        val rationale = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
          ActivityCompat.shouldShowRequestPermissionRationale(
            this,
            Manifest.permission.POST_NOTIFICATIONS,
          )
        } else {
          false
        }
        result.success(if (rationale) "denied" else "permanentlyDenied")
      }
    }
  }

  private fun openNotificationOrAppSettings() {
    val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
        putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
      }
    } else {
      Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
        data = Uri.fromParts("package", packageName, null)
      }
    }
    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    startActivity(intent)
  }
}
