// MethodChannel endpoints for the Android Focus app-blocking feature.

package com.lockin.lockin

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.provider.Settings
import android.view.accessibility.AccessibilityManager
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

internal class FocusBlockingMethodChannel(
    private val activity: Activity,
) : MethodChannel.MethodCallHandler {
    private var launchableApps: List<LaunchableApp>? = null

    companion object {
        const val CHANNEL_NAME = "lockin/focus_blocking"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getStatus" -> getStatus(result)
            "listLaunchableApps" -> listLaunchableApps(result)
            "loadAppIcon" -> loadAppIcon(call, result)
            "saveSelectedPackages" -> saveSelectedPackages(call, result)
            "setFocusSession" -> setFocusSession(call, result)
            "setDisclosureAccepted" -> setDisclosureAccepted(call, result)
            "openAccessibilitySettings" -> openAccessibilitySettings(result)
            "pendingEarlyEndSessionId" ->
                result.success(FocusBlockingStateStore.pendingEarlyEndSessionId(activity))
            "clearPendingEarlyEnd" -> clearPendingEarlyEnd(call, result)
            else -> result.notImplemented()
        }
    }

    private fun getStatus(result: MethodChannel.Result) {
        try {
            result.success(status())
        } catch (error: SecurityException) {
            result.error("status_denied", error.message, null)
        } catch (error: IllegalStateException) {
            result.error("status_failed", error.message, null)
        }
    }

    private fun listLaunchableApps(result: MethodChannel.Result) {
        try {
            result.success(
                eligibleApps(refresh = true).map { app ->
                    mapOf("packageName" to app.packageName, "label" to app.label)
                },
            )
        } catch (error: SecurityException) {
            result.error("app_query_denied", error.message, null)
        }
    }

    private fun status(): Map<String, Any> {
        val snapshot = FocusBlockingStateStore.currentFocusSession(activity)
        return mapOf(
            "supported" to true,
            "accessibilityEnabled" to isAccessibilityServiceEnabled(),
            "disclosureAccepted" to FocusBlockingStateStore.disclosureAccepted(activity),
            "selectedPackages" to FocusBlockingStateStore.selectedPackages(activity).toList(),
            "focusBlockingActive" to (snapshot != null),
        )
    }

    private fun eligibleApps(refresh: Boolean = false): List<LaunchableApp> {
        val cached = launchableApps
        if (!refresh && cached != null) return cached
        return LaunchableAppCatalog.list(
            activity.packageManager,
            activity.packageName,
        ).also { launchableApps = it }
    }

    private fun loadAppIcon(call: MethodCall, result: MethodChannel.Result) {
        val packageName = call.argument<String>("packageName")
        if (packageName.isNullOrBlank()) {
            result.error("invalid_package", "A package name is required.", null)
            return
        }
        try {
            if (eligibleApps().none { it.packageName == packageName }) {
                result.success(null)
                return
            }
            val drawable = activity.packageManager.getApplicationIcon(packageName)
            val bitmap = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888)
            val bytes = try {
                drawable.setBounds(0, 0, bitmap.width, bitmap.height)
                drawable.draw(Canvas(bitmap))
                ByteArrayOutputStream().use { stream ->
                    if (bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)) {
                        stream.toByteArray()
                    } else {
                        null
                    }
                }
            } finally {
                bitmap.recycle()
            }
            if (bytes == null) {
                result.error("icon_failed", "The app icon could not be encoded.", null)
            } else {
                result.success(bytes)
            }
        } catch (_: PackageManager.NameNotFoundException) {
            result.success(null)
        } catch (error: SecurityException) {
            result.error("icon_denied", error.message, null)
        }
    }

    private fun saveSelectedPackages(call: MethodCall, result: MethodChannel.Result) {
        val requested = call.argument<List<*>>("packageNames")
        if (requested == null || requested.any { it !is String }) {
            result.error("invalid_packages", "The app selection is invalid.", null)
            return
        }
        try {
            val eligible = eligibleApps().mapTo(mutableSetOf()) { it.packageName }
            val selected = requested.filterIsInstance<String>().filterTo(mutableSetOf()) {
                it in eligible
            }
            FocusBlockingStateStore.saveSelectedPackages(activity, selected)
            result.success(null)
        } catch (error: IllegalStateException) {
            result.error("save_failed", error.message, null)
        } catch (error: SecurityException) {
            result.error("app_query_denied", error.message, null)
        }
    }

    private fun setFocusSession(call: MethodCall, result: MethodChannel.Result) {
        val active = call.argument<Boolean>("active")
        val sessionId = call.argument<String>("sessionId")
        val endsAt = call.argument<Number>("endsAtEpochMillis")?.toLong()
        if (active == null || (active && (sessionId.isNullOrBlank() || endsAt == null))) {
            result.error("invalid_session", "The Focus session snapshot is invalid.", null)
            return
        }
        try {
            FocusBlockingStateStore.setFocusSession(activity, active, sessionId, endsAt)
            result.success(null)
        } catch (error: IllegalStateException) {
            result.error("sync_failed", error.message, null)
        }
    }

    private fun setDisclosureAccepted(call: MethodCall, result: MethodChannel.Result) {
        val accepted = call.argument<Boolean>("accepted")
        if (accepted == null) {
            result.error("invalid_consent", "The accessibility consent value is invalid.", null)
            return
        }
        try {
            FocusBlockingStateStore.setDisclosureAccepted(activity, accepted)
            result.success(null)
        } catch (error: IllegalStateException) {
            result.error("consent_failed", error.message, null)
        }
    }

    private fun openAccessibilitySettings(result: MethodChannel.Result) {
        try {
            activity.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error(
                "settings_unavailable",
                "Android Accessibility settings could not be opened.",
                null,
            )
        } catch (error: SecurityException) {
            result.error("settings_denied", error.message, null)
        }
    }

    private fun clearPendingEarlyEnd(call: MethodCall, result: MethodChannel.Result) {
        val sessionId = call.argument<String>("sessionId")
        if (sessionId.isNullOrBlank()) {
            result.error("invalid_session", "A session ID is required.", null)
            return
        }
        try {
            FocusBlockingStateStore.clearPendingEarlyEnd(activity, sessionId)
            result.success(null)
        } catch (error: IllegalStateException) {
            result.error("clear_failed", error.message, null)
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val manager = activity.getSystemService(Context.ACCESSIBILITY_SERVICE)
            as AccessibilityManager
        return manager.getEnabledAccessibilityServiceList(
            AccessibilityServiceInfo.FEEDBACK_ALL_MASK,
        ).any { service ->
            val info = service.resolveInfo?.serviceInfo
            info?.packageName == activity.packageName &&
                info.name == FocusBlockingAccessibilityService::class.java.name
        }
    }
}
