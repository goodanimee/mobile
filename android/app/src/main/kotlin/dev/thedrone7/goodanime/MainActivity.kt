package dev.thedrone7.goodanime

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val REQ_CODE_NOTIFICATIONS = 4102
    }

    private var methodChannel: MethodChannel? = null
    private var pendingOpenNotifications = false
    private val pendingPermissionResults: MutableList<MethodChannel.Result> = mutableListOf()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        consumeIntentExtra(intent)
    }

    override fun onResume() {
        super.onResume()
        NotificationBridge.isAppInForeground.set(true)
    }

    override fun onPause() {
        NotificationBridge.isAppInForeground.set(false)
        super.onPause()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (consumeIntentExtra(intent)) {
            val channel = methodChannel
            if (channel != null) {
                channel.invokeMethod(
                    "openNotifications",
                    null,
                    object : MethodChannel.Result {
                        override fun success(result: Any?) {
                            if (result == true) {
                                pendingOpenNotifications = false
                            }
                        }

                        override fun error(
                            errorCode: String,
                            errorMessage: String?,
                            errorDetails: Any?,
                        ) {
                            NativeDiagnosticsLog.log(
                                this@MainActivity,
                                "error",
                                "error",
                                "open_notifications_intent_failed",
                                mapOf("errorCode" to errorCode),
                                error = errorMessage,
                            )
                        }

                        override fun notImplemented() {
                            NativeDiagnosticsLog.log(
                                this@MainActivity,
                                "warn",
                                "error",
                                "open_notifications_intent_unimplemented",
                            )
                        }
                    },
                )
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        consumeIntentExtra(intent)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            NotificationBridge.CHANNEL_NAME,
        )
        methodChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "checkPermission" -> {
                    val granted = NotificationBridge.hasNotificationPermission(this)
                    val permanentlyDenied = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        !granted &&
                            NotificationBridge.hasRequestedPermissionOnce(this) &&
                            !shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)
                    } else {
                        !granted
                    }
                    result.success(
                        mapOf(
                            "granted" to granted,
                            "permanentlyDenied" to permanentlyDenied,
                        ),
                    )
                }

                "requestPermission" -> {
                    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                        val granted = NotificationBridge.hasNotificationPermission(this)
                        result.success(
                            mapOf(
                                "granted" to granted,
                                "permanentlyDenied" to !granted,
                            ),
                        )
                    } else if (NotificationBridge.hasNotificationPermission(this)) {
                        result.success(
                            mapOf(
                                "granted" to true,
                                "permanentlyDenied" to false,
                            ),
                        )
                    } else {
                        if (pendingPermissionResults.isNotEmpty()) {
                            pendingPermissionResults.add(result)
                        } else {
                            pendingPermissionResults.add(result)
                            NotificationBridge.markPermissionRequestedOnce(this)
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                REQ_CODE_NOTIFICATIONS,
                            )
                        }
                    }
                }

                "openNotificationSettings" -> {
                    NotificationBridge.openAppNotificationSettings(this)
                    result.success(null)
                }

                "schedulePeriodicCheck" -> {
                    val intervalMinutes = when (val raw = call.argument<Any>("intervalMinutes")) {
                        is Number -> raw.toLong()
                        else -> 30L
                    }
                    NotificationBridge.schedulePeriodicWork(this, intervalMinutes)
                    result.success(null)
                }

                "cancelPeriodicCheck" -> {
                    NotificationBridge.cancelPeriodicWork(this)
                    result.success(null)
                }

                "consumePendingOpenNotifications" -> {
                    val pending = pendingOpenNotifications
                    pendingOpenNotifications = false
                    result.success(pending)
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SystemSettingsBridge.CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "areAnilistLinksEnabled" -> {
                    result.success(SystemSettingsBridge.areAnilistLinksEnabled(this))
                }

                "openDefaultLinksSettings" -> {
                    SystemSettingsBridge.openDefaultLinksSettings(this)
                    result.success(null)
                }

                "getDeviceInfo" -> {
                    result.success(SystemSettingsBridge.getDeviceInfo())
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DiagnosticsExportBridge.CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveToDownloads" -> {
                    val sourcePath = call.argument<String>("sourcePath")
                    val fileName = call.argument<String>("fileName")
                    if (sourcePath.isNullOrBlank() || fileName.isNullOrBlank()) {
                        result.error("EXPORT_FAILED", "Missing sourcePath or fileName", null)
                        return@setMethodCallHandler
                    }
                    DiagnosticsExportBridge.saveToDownloads(this, sourcePath, fileName) { outcome ->
                        outcome
                            .onSuccess { payload -> result.success(payload) }
                            .onFailure { err ->
                                result.error("EXPORT_FAILED", err.message, null)
                            }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (requestCode == REQ_CODE_NOTIFICATIONS) {
            val permissionIndex = permissions.indexOf(Manifest.permission.POST_NOTIFICATIONS)
            val payload = if (permissionIndex < 0 || permissionIndex >= grantResults.size) {
                mapOf(
                    "granted" to false,
                    "permanentlyDenied" to false,
                )
            } else {
                val granted = grantResults[permissionIndex] == PackageManager.PERMISSION_GRANTED
                val permanentlyDenied = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    !granted && !shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)
                } else {
                    !granted
                }
                mapOf(
                    "granted" to granted,
                    "permanentlyDenied" to permanentlyDenied,
                )
            }
            val pending = pendingPermissionResults.toList()
            pendingPermissionResults.clear()
            for (result in pending) {
                result.success(payload)
            }
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun consumeIntentExtra(targetIntent: Intent?): Boolean {
        if (targetIntent == null) return false
        val shouldOpen = targetIntent.getBooleanExtra(
            NotificationBridge.EXTRA_OPEN_NOTIFICATIONS,
            false,
        )
        if (!shouldOpen) return false
        targetIntent.removeExtra(NotificationBridge.EXTRA_OPEN_NOTIFICATIONS)
        pendingOpenNotifications = true
        return true
    }
}
