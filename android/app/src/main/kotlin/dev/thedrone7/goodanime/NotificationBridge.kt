package dev.thedrone7.goodanime

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.graphics.RectF
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

object NotificationBridge {
    const val CHANNEL_NAME = "dev.thedrone7.goodanime/notifications"
    const val BG_CHANNEL_NAME = "dev.thedrone7.goodanime/notifications_bg"
    const val EXTRA_OPEN_NOTIFICATIONS = "dev.thedrone7.goodanime.OPEN_NOTIFICATIONS"
    const val NOTIFICATION_CHANNEL_ID = "anilist_notifications"
    const val NOTIFICATION_GROUP_KEY = "dev.thedrone7.goodanime.NOTIFICATIONS_GROUP"
    const val SUMMARY_NOTIFICATION_ID = -900000
    const val UNIQUE_WORK_NAME = "goodanime_notification_poll"
    const val FLUTTER_PREFS_NAME = "FlutterSharedPreferences"

    private const val KEY_PERMISSION_REQUESTED_ONCE = "native_notification_permission_requested"
    private const val ACCENT_COLOR = 0xFF32668C.toInt()
    private const val MAX_NOTIFICATIONS = 5
    private const val MIN_INTERVAL_MINUTES = 15L
    private const val MAX_IMAGE_BYTES = 2 * 1024 * 1024
    private const val MAX_IMAGE_DIMENSION = 320
    private const val IMAGE_TIMEOUT_MS = 4000

    val isAppInForeground = AtomicBoolean(false)

    fun hasRequestedPermissionOnce(context: Context): Boolean {
        val prefs = context.getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean(KEY_PERMISSION_REQUESTED_ONCE, false)
    }

    fun markPermissionRequestedOnce(context: Context) {
        val prefs = context.getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(KEY_PERMISSION_REQUESTED_ONCE, true).apply()
    }

    fun ensureNotificationChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        val channel = NotificationChannel(
            NOTIFICATION_CHANNEL_ID,
            "Notifications",
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = "AniList notifications"
        }
        manager.createNotificationChannel(channel)
    }

    fun hasNotificationPermission(context: Context): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            NotificationManagerCompat.from(context).areNotificationsEnabled()
        }
    }

    fun openAppNotificationSettings(context: Context) {
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
            }
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.fromParts("package", context.packageName, null)
            }
        }.apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        try {
            context.startActivity(intent)
        } catch (_: Exception) {
            val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.fromParts("package", context.packageName, null)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            try {
                context.startActivity(fallback)
            } catch (e: ActivityNotFoundException) {
                NativeDiagnosticsLog.log(
                    context,
                    "error",
                    "error",
                    "open_notification_settings_failed",
                    error = e.message ?: e.javaClass.simpleName,
                )
            }
        }
    }

    fun schedulePeriodicWork(context: Context, intervalMinutes: Long) {
        val coercedMinutes = intervalMinutes.coerceAtLeast(MIN_INTERVAL_MINUTES)
        val constraints = Constraints.Builder()
            .setRequiredNetworkType(NetworkType.CONNECTED)
            .build()
        val request = PeriodicWorkRequestBuilder<NotificationPollWorker>(
            coercedMinutes,
            TimeUnit.MINUTES,
        )
            .setConstraints(constraints)
            .build()
        WorkManager.getInstance(context).enqueueUniquePeriodicWork(
            UNIQUE_WORK_NAME,
            ExistingPeriodicWorkPolicy.KEEP,
            request,
        )
    }

    fun cancelPeriodicWork(context: Context) {
        WorkManager.getInstance(context).cancelUniqueWork(UNIQUE_WORK_NAME)
    }

    suspend fun showNotifications(
        context: Context,
        items: List<Map<String, Any?>>,
    ) {
        if (isAppInForeground.get()) return
        if (items.isEmpty()) return
        if (!hasNotificationPermission(context)) return
        ensureNotificationChannel(context)

        val manager = NotificationManagerCompat.from(context)
        val capped = items.take(MAX_NOTIFICATIONS)
        val launchIntent = Intent(context, MainActivity::class.java).apply {
            putExtra(EXTRA_OPEN_NOTIFICATIONS, true)
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val bitmaps = coroutineScope {
            capped.map { item ->
                async {
                    fetchBitmap(
                        context,
                        item["imageUrl"] as? String,
                        (item["isCircularImage"] as? Boolean) == true,
                    )
                }
            }.awaitAll()
        }

        val summaryLines = mutableListOf<String>()
        for ((index, item) in capped.withIndex()) {
            val title = (item["title"] as? String).orEmpty().ifBlank { "Notification" }
            val body = (item["body"] as? String).orEmpty()
            val rawId = item["id"]
            val notificationId = when (rawId) {
                is Int -> rawId
                is Long -> rawId.toInt()
                is Number -> rawId.toInt()
                else -> (title + body).hashCode()
            }
            val isCircular = (item["isCircularImage"] as? Boolean) == true
            val bitmap = bitmaps[index]
            val createdAtMs = (item["createdAtMs"] as? Number)?.toLong() ?: 0L
            val builder = NotificationCompat.Builder(context, NOTIFICATION_CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_notification)
                .setColor(ACCENT_COLOR)
                .setContentTitle(title)
                .setContentText(body)
                .setAutoCancel(true)
                .setGroup(NOTIFICATION_GROUP_KEY)
                .setContentIntent(pendingIntent)
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            if (bitmap != null) {
                val collapsedLayout = if (isCircular) {
                    R.layout.notification_collapsed_avatar
                } else {
                    R.layout.notification_collapsed
                }
                val expandedLayout = if (isCircular) {
                    R.layout.notification_expanded_avatar
                } else {
                    R.layout.notification_expanded
                }
                val collapsedView = RemoteViews(
                    context.packageName,
                    collapsedLayout,
                ).apply {
                    setTextViewText(R.id.notification_title, title)
                    setTextViewText(R.id.notification_body, body)
                    setImageViewBitmap(R.id.notification_cover, bitmap)
                }
                val expandedView = RemoteViews(
                    context.packageName,
                    expandedLayout,
                ).apply {
                    setTextViewText(R.id.notification_title, title)
                    setTextViewText(R.id.notification_body, body)
                    setImageViewBitmap(R.id.notification_cover, bitmap)
                }
                builder
                    .setCustomContentView(collapsedView)
                    .setCustomBigContentView(expandedView)
                    .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            } else {
                builder.setStyle(NotificationCompat.BigTextStyle().bigText(body))
            }
            if (createdAtMs > 0L) {
                builder.setWhen(createdAtMs).setShowWhen(true)
            }
            val notification = builder.build()
            if (isAppInForeground.get()) return
            try {
                manager.notify(notificationId, notification)
            } catch (e: SecurityException) {
                NativeDiagnosticsLog.log(
                    context,
                    "error",
                    "error",
                    "notification_post_failed",
                    mapOf("summary" to false),
                    error = e.message ?: e.javaClass.simpleName,
                )
            }
            summaryLines.add(if (body.isNotBlank()) "$title: $body" else title)
        }

        if (capped.size > 1) {
            if (isAppInForeground.get()) return
            val inboxStyle = NotificationCompat.InboxStyle()
            for (line in summaryLines) {
                inboxStyle.addLine(line)
            }
            val summaryText = "${capped.size} new notifications"
            inboxStyle.setSummaryText(summaryText)
            val summaryNotification = NotificationCompat.Builder(context, NOTIFICATION_CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_notification)
                .setColor(ACCENT_COLOR)
                .setContentTitle("GoodAnime")
                .setContentText(summaryText)
                .setStyle(inboxStyle)
                .setGroup(NOTIFICATION_GROUP_KEY)
                .setGroupSummary(true)
                .setAutoCancel(true)
                .setContentIntent(pendingIntent)
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                .build()
            try {
                manager.notify(SUMMARY_NOTIFICATION_ID, summaryNotification)
            } catch (e: SecurityException) {
                NativeDiagnosticsLog.log(
                    context,
                    "error",
                    "error",
                    "notification_post_failed",
                    mapOf("summary" to true),
                    error = e.message ?: e.javaClass.simpleName,
                )
            }
        }
    }

    private suspend fun fetchBitmap(
        context: Context,
        urlString: String?,
        circular: Boolean,
    ): Bitmap? = withContext(Dispatchers.IO) {
        if (urlString.isNullOrBlank()) return@withContext null
        var connection: HttpURLConnection? = null
        try {
            val url = URL(urlString)
            if (!url.protocol.equals("https", ignoreCase = true)) {
                NativeDiagnosticsLog.log(
                    context,
                    "warn",
                    "api",
                    "bitmap_fetch_failed",
                    mapOf("reason" to "non_https"),
                )
                return@withContext null
            }
            connection = (url.openConnection() as HttpURLConnection).apply {
                connectTimeout = IMAGE_TIMEOUT_MS
                readTimeout = IMAGE_TIMEOUT_MS
                instanceFollowRedirects = true
            }
            val code = connection.responseCode
            if (code !in 200..299) {
                NativeDiagnosticsLog.log(
                    context,
                    "warn",
                    "api",
                    "bitmap_fetch_failed",
                    mapOf("reason" to "http_status", "httpStatus" to code),
                )
                return@withContext null
            }

            val buffer = ByteArray(8192)
            val output = ByteArrayOutputStream()
            var total = 0
            connection.inputStream.use { input ->
                while (true) {
                    val read = input.read(buffer)
                    if (read == -1) break
                    total += read
                    if (total > MAX_IMAGE_BYTES) {
                        NativeDiagnosticsLog.log(
                            context,
                            "warn",
                            "api",
                            "bitmap_fetch_failed",
                            mapOf("reason" to "max_bytes_exceeded"),
                        )
                        return@withContext null
                    }
                    output.write(buffer, 0, read)
                }
            }
            val bytes = output.toByteArray()
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) {
                NativeDiagnosticsLog.log(
                    context,
                    "warn",
                    "api",
                    "bitmap_fetch_failed",
                    mapOf("reason" to "invalid_bounds"),
                )
                return@withContext null
            }
            var sampleSize = 1
            while (maxOf(bounds.outWidth / sampleSize, bounds.outHeight / sampleSize) >
                MAX_IMAGE_DIMENSION * 2
            ) {
                sampleSize *= 2
            }
            val decodeOptions = BitmapFactory.Options().apply { inSampleSize = sampleSize }
            val decoded = BitmapFactory.decodeByteArray(bytes, 0, bytes.size, decodeOptions)
                ?: run {
                    NativeDiagnosticsLog.log(
                        context,
                        "warn",
                        "api",
                        "bitmap_fetch_failed",
                        mapOf("reason" to "decode_failed"),
                    )
                    return@withContext null
                }

            val maxDim = maxOf(decoded.width, decoded.height)
            val scaled = if (maxDim > MAX_IMAGE_DIMENSION) {
                val scale = MAX_IMAGE_DIMENSION.toFloat() / maxDim.toFloat()
                val targetW = (decoded.width * scale).toInt().coerceAtLeast(1)
                val targetH = (decoded.height * scale).toInt().coerceAtLeast(1)
                Bitmap.createScaledBitmap(decoded, targetW, targetH, true).also {
                    if (it != decoded) decoded.recycle()
                }
            } else {
                decoded
            }

            if (circular) {
                val size = minOf(scaled.width, scaled.height)
                val srcLeft = (scaled.width - size) / 2
                val srcTop = (scaled.height - size) / 2
                val circle = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(circle)
                val paint = Paint(Paint.ANTI_ALIAS_FLAG)
                val rect = Rect(0, 0, size, size)
                canvas.drawARGB(0, 0, 0, 0)
                canvas.drawCircle(size / 2f, size / 2f, size / 2f, paint)
                paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
                canvas.drawBitmap(
                    scaled,
                    Rect(srcLeft, srcTop, srcLeft + size, srcTop + size),
                    rect,
                    paint,
                )
                scaled.recycle()
                return@withContext circle
            }

            val rounded = Bitmap.createBitmap(
                scaled.width,
                scaled.height,
                Bitmap.Config.ARGB_8888,
            )
            val canvas = Canvas(rounded)
            val paint = Paint(Paint.ANTI_ALIAS_FLAG)
            val rect = RectF(0f, 0f, scaled.width.toFloat(), scaled.height.toFloat())
            val radius = minOf(scaled.width, scaled.height) * 0.12f
            canvas.drawARGB(0, 0, 0, 0)
            canvas.drawRoundRect(rect, radius, radius, paint)
            paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
            canvas.drawBitmap(scaled, null, rect, paint)
            scaled.recycle()
            rounded
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            NativeDiagnosticsLog.log(
                context,
                "warn",
                "api",
                "bitmap_fetch_failed",
                mapOf("reason" to "exception"),
                error = e.message ?: e.javaClass.simpleName,
            )
            null
        } finally {
            connection?.disconnect()
        }
    }
}
