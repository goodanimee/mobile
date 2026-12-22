package org.goodanime.app.goodanime

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.util.concurrent.atomic.AtomicBoolean

class NotificationPollWorker(
    appContext: Context,
    params: WorkerParameters,
) : CoroutineWorker(appContext, params) {
    override suspend fun doWork(): Result {
        if (NotificationBridge.isAppInForeground.get()) {
            return Result.success()
        }
        if (!NotificationBridge.hasNotificationPermission(applicationContext)) {
            return Result.success()
        }
        val prefs = applicationContext.getSharedPreferences(
            NotificationBridge.FLUTTER_PREFS_NAME,
            Context.MODE_PRIVATE,
        )
        if (!prefs.getBoolean("flutter.app_push_notifications_enabled", false)) {
            return Result.success()
        }
        if (prefs.getString("flutter.anilist_access_token", null).isNullOrBlank()) {
            return Result.success()
        }
        val expiry = prefs.getLong("flutter.anilist_token_expiry", 0L)
        if (expiry > 0L && System.currentTimeMillis() >= expiry) {
            return Result.success()
        }

        val done = CompletableDeferred<Unit>()
        val ioScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
        val engineDestroyed = AtomicBoolean(false)
        var engine: FlutterEngine? = null
        try {
            withContext(Dispatchers.Main) {
                val loader = FlutterInjector.instance().flutterLoader()
                loader.startInitialization(applicationContext)
                loader.ensureInitializationComplete(applicationContext, null)

                val flutterEngine = FlutterEngine(applicationContext)
                engine = flutterEngine
                MethodChannel(
                    flutterEngine.dartExecutor.binaryMessenger,
                    NotificationBridge.BG_CHANNEL_NAME,
                ).setMethodCallHandler { call, result ->
                    when (call.method) {
                        "showNotifications" -> {
                            val rawList = call.arguments as? List<*>
                            val items = rawList
                                ?.mapNotNull { entry ->
                                    if (entry is Map<*, *>) {
                                        mapOf(
                                            "id" to entry["id"],
                                            "title" to entry["title"],
                                            "body" to entry["body"],
                                            "imageUrl" to entry["imageUrl"],
                                            "isCircularImage" to entry["isCircularImage"],
                                            "createdAtMs" to entry["createdAtMs"],
                                        )
                                    } else {
                                        null
                                    }
                                }
                                .orEmpty()
                            ioScope.launch {
                                try {
                                    if (!NotificationBridge.isAppInForeground.get()) {
                                        NotificationBridge.showNotifications(applicationContext, items)
                                    }
                                } finally {
                                    withContext(Dispatchers.Main + NonCancellable) {
                                        if (!engineDestroyed.get()) {
                                            result.success(null)
                                        }
                                    }
                                }
                            }
                        }

                        "completeBackgroundCheck" -> {
                            if (!done.isCompleted) {
                                done.complete(Unit)
                            }
                            result.success(null)
                        }

                        else -> result.notImplemented()
                    }
                }

                val entrypoint = DartExecutor.DartEntrypoint(
                    loader.findAppBundlePath(),
                    "notificationBackgroundEntrypoint",
                )
                flutterEngine.dartExecutor.executeDartEntrypoint(entrypoint)
            }
            withTimeoutOrNull(45_000L) {
                done.await()
            }
        } finally {
            ioScope.cancel()
            val activeEngine = engine
            if (activeEngine != null) {
                withContext(Dispatchers.Main + NonCancellable) {
                    engineDestroyed.set(true)
                    activeEngine.destroy()
                }
            }
        }

        return Result.success()
    }
}
