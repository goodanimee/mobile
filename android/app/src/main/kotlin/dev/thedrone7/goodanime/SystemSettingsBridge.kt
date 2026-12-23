package dev.thedrone7.goodanime

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.verify.domain.DomainVerificationManager
import android.content.pm.verify.domain.DomainVerificationUserState
import android.net.Uri
import android.os.Build
import android.provider.Settings

object SystemSettingsBridge {
    const val CHANNEL_NAME = "dev.thedrone7.goodanime/system_settings"

    fun areAnilistLinksEnabled(context: Context): Boolean? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return null
        return try {
            val manager = context.getSystemService(DomainVerificationManager::class.java)
                ?: return null
            val state = manager.getDomainVerificationUserState(context.packageName)
                ?: return null
            if (!state.isLinkHandlingAllowed) return false
            val hosts = state.hostToStateMap
            isHostEnabled(hosts["anilist.co"]) || isHostEnabled(hosts["www.anilist.co"])
        } catch (e: Exception) {
            NativeDiagnosticsLog.log(
                context,
                "error",
                "error",
                "domain_verification_failed",
                error = e.message ?: e.javaClass.simpleName,
            )
            null
        }
    }

    fun openDefaultLinksSettings(context: Context) {
        val action = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            Settings.ACTION_APP_OPEN_BY_DEFAULT_SETTINGS
        } else {
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS
        }
        val intent = Intent(action).apply {
            data = Uri.fromParts("package", context.packageName, null)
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
                    "open_default_links_failed",
                    error = e.message ?: e.javaClass.simpleName,
                )
            }
        }
    }

    fun getDeviceInfo(): Map<String, Any> {
        return mapOf(
            "sdkInt" to Build.VERSION.SDK_INT,
            "release" to (Build.VERSION.RELEASE ?: ""),
            "manufacturer" to (Build.MANUFACTURER ?: ""),
            "model" to (Build.MODEL ?: ""),
        )
    }

    private fun isHostEnabled(state: Int?): Boolean {
        return state == DomainVerificationUserState.DOMAIN_STATE_VERIFIED ||
            state == DomainVerificationUserState.DOMAIN_STATE_SELECTED
    }
}
