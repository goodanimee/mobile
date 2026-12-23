package dev.thedrone7.goodanime

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

object NativeDiagnosticsLog {
    private const val LOG_DIR_RELATIVE = "app_flutter/diagnostics_logs"
    private const val MAX_SEGMENT_BYTES = 512L * 1024L
    private const val MAX_STRING_LENGTH = 512
    private const val MAX_ERROR_LENGTH = 1024
    private const val MAX_CAPPED_SEGMENTS = 48
    private const val REDACTED_VALUE = "[REDACTED]"
    private const val TRUNCATION_SUFFIX = "...(truncated)"

    private val bearerPattern = Regex("Bearer\\s+[^\\s,;)'\"]+", RegexOption.IGNORE_CASE)
    private val acronymBoundary = Regex("([A-Z]+)([A-Z][a-z])")
    private val camelBoundary = Regex("([a-z0-9])([A-Z])")
    private val sensitiveExactKeys = setOf(
        "authorization",
        "token",
        "access_token",
        "refresh_token",
        "id_token",
        "auth_token",
        "password",
        "secret",
        "client_secret",
        "cookie",
        "set_cookie",
        "api_key",
        "apikey",
    )
    private val sensitiveSuffixes = listOf("_token", "_secret", "_password", "_key")
    private val lock = Any()
    private val cappedSegments = LinkedHashSet<String>()

    fun log(
        context: Context,
        level: String,
        category: String,
        event: String,
        data: Map<String, Any?>? = null,
        error: String? = null,
    ) {
        try {
            synchronized(lock) {
                val now = Date()
                val utcZone = TimeZone.getTimeZone("UTC")
                val segmentFormat = SimpleDateFormat("yyyyMMdd_HH", Locale.US).apply {
                    timeZone = utcZone
                }
                val isoFormat = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.US).apply {
                    timeZone = utcZone
                }

                val appContext = context.applicationContext
                val parentDir = appContext.filesDir.parentFile ?: appContext.filesDir
                val logDir = File(parentDir, LOG_DIR_RELATIVE)
                if (!logDir.exists() && !logDir.mkdirs()) {
                    return
                }

                val segmentName = "native_${segmentFormat.format(now)}.jsonl"
                val file = File(logDir, segmentName)
                val ts = isoFormat.format(now)

                val payload = JSONObject().apply {
                    put("ts", ts)
                    put("level", level)
                    put("category", category)
                    put("source", "native")
                    put("event", sanitizeString(event, MAX_STRING_LENGTH))
                    if (!data.isNullOrEmpty()) {
                        put("data", toJsonValue(data))
                    }
                    if (!error.isNullOrBlank()) {
                        put("error", sanitizeString(error, MAX_ERROR_LENGTH))
                    }
                }
                val bytes = (payload.toString() + "\n").toByteArray(Charsets.UTF_8)

                if (file.exists()) {
                    val length = file.length()
                    if (length >= MAX_SEGMENT_BYTES || (length > 0L && length + bytes.size > MAX_SEGMENT_BYTES)) {
                        if (markSegmentCapped(segmentName)) {
                            val sentinel = JSONObject().apply {
                                put("ts", ts)
                                put("level", "warn")
                                put("category", "lifecycle")
                                put("source", "native")
                                put("event", "segment_cap_reached")
                                put(
                                    "data",
                                    JSONObject().apply {
                                        put("segment", segmentName)
                                        put("maxBytes", MAX_SEGMENT_BYTES)
                                    },
                                )
                            }
                            appendBytes(file, (sentinel.toString() + "\n").toByteArray(Charsets.UTF_8))
                        }
                        return
                    }
                }

                appendBytes(file, bytes)
            }
        } catch (_: Throwable) {
        }
    }

    private fun markSegmentCapped(segmentName: String): Boolean {
        if (cappedSegments.contains(segmentName)) return false
        while (cappedSegments.size >= MAX_CAPPED_SEGMENTS) {
            val iterator = cappedSegments.iterator()
            if (iterator.hasNext()) {
                iterator.next()
                iterator.remove()
            } else {
                break
            }
        }
        cappedSegments.add(segmentName)
        return true
    }

    private fun normalizeKey(key: String): String {
        val withAcronyms = acronymBoundary.replace(key, "$1_$2")
        val withCamel = camelBoundary.replace(withAcronyms, "$1_$2")
        return withCamel.lowercase(Locale.US).replace('-', '_')
    }

    private fun isSensitiveKey(key: String): Boolean {
        val normalized = normalizeKey(key)
        if (sensitiveExactKeys.contains(normalized)) return true
        if (normalized == "request_token") return false
        return sensitiveSuffixes.any { normalized.endsWith(it) }
    }

    private fun appendBytes(file: File, bytes: ByteArray) {
        FileOutputStream(file, true).use { stream ->
            stream.write(bytes)
            stream.flush()
        }
    }

    private fun sanitizeString(value: String, maxLength: Int): String {
        val redacted = bearerPattern.replace(value, "Bearer [REDACTED]")
        return if (redacted.length <= maxLength) {
            redacted
        } else {
            redacted.substring(0, maxLength) + TRUNCATION_SUFFIX
        }
    }

    private fun toJsonValue(value: Any?): Any? {
        return when (value) {
            null, is Boolean, is Int, is Long, is Short, is Byte -> value
            is Double -> if (value.isFinite()) value else value.toString()
            is Float -> if (value.isFinite()) value else value.toString()
            is String -> sanitizeString(value, MAX_STRING_LENGTH)
            is Map<*, *> -> JSONObject().apply {
                for ((k, v) in value) {
                    if (k != null && v != null) {
                        val key = k.toString()
                        if (isSensitiveKey(key)) {
                            put(key, REDACTED_VALUE)
                        } else {
                            put(key, toJsonValue(v))
                        }
                    }
                }
            }
            is Iterable<*> -> JSONArray().apply {
                for (item in value) {
                    put(toJsonValue(item))
                }
            }
            else -> sanitizeString(value.toString(), MAX_STRING_LENGTH)
        }
    }
}
