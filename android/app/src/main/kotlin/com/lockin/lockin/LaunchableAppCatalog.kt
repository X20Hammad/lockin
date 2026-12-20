// Queries launchable apps and excludes system-critical packages from blocking.

package com.lockin.lockin

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.content.pm.PackageManager
import android.provider.Settings
import java.util.Locale

internal data class LaunchableApp(
    val packageName: String,
    val label: String,
)

internal object LaunchableAppCatalog {
    fun list(packageManager: PackageManager, ownPackage: String): List<LaunchableApp> {
        val protectedPackages = protectedPackages(packageManager)
        val launcherIntent = Intent(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
        val apps = packageManager.queryIntentActivities(
            launcherIntent,
            PackageManager.MATCH_DEFAULT_ONLY,
        )
        val byPackage = LinkedHashMap<String, LaunchableApp>()

        for (activity in apps) {
            val application = activity.activityInfo?.applicationInfo ?: continue
            val packageName = application.packageName
            if (packageName == ownPackage ||
                packageName in protectedPackages ||
                isCriticalPackageName(packageName)
            ) {
                continue
            }

            val label = activity.loadLabel(packageManager)
                ?.toString()
                ?.trim()
                .orEmpty()
            if (label.isNotEmpty() && !byPackage.containsKey(packageName)) {
                byPackage[packageName] = LaunchableApp(packageName, label)
            }
        }

        return byPackage.values.sortedBy { it.label.lowercase(Locale.ROOT) }
    }

    fun protectedPackages(packageManager: PackageManager): Set<String> {
        val protected = mutableSetOf<String>()
        val intents = listOf(
            Intent(Settings.ACTION_SETTINGS),
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME),
            Intent(Intent.ACTION_DIAL),
            Intent("android.intent.action.EMERGENCY_ASSIST"),
        )
        for (intent in intents) {
            packageManager.queryIntentActivities(
                intent,
                PackageManager.MATCH_DEFAULT_ONLY,
            ).mapNotNullTo(protected) { it.activityInfo?.packageName }
        }

        packageManager.queryIntentServices(
            Intent(AccessibilityService.SERVICE_INTERFACE),
            PackageManager.GET_META_DATA,
        ).mapNotNullTo(protected) { it.serviceInfo?.packageName }
        packageManager.queryIntentServices(
            Intent("android.view.InputMethod"),
            PackageManager.GET_META_DATA,
        ).mapNotNullTo(protected) { it.serviceInfo?.packageName }
        return protected
    }

    fun isCriticalPackageName(packageName: String): Boolean {
        val normalized = packageName.lowercase(Locale.ROOT)
        return normalized == "android" ||
            normalized.contains("settings") ||
            normalized.contains("systemui") ||
            normalized.contains("emergency") ||
            normalized.contains("telephony") ||
            normalized.contains("telecom") ||
            normalized.contains("dialer") ||
            normalized.contains("talkback") ||
            normalized.contains("accessibility") ||
            normalized.contains("launcher") ||
            normalized.contains("intentresolver") ||
            normalized.contains("permissioncontroller") ||
            normalized.contains("packageinstaller") ||
            normalized.contains("inputmethod") ||
            normalized.startsWith("com.android.settings") ||
            normalized.startsWith("com.google.android.settings") ||
            normalized.startsWith("com.android.permissioncontroller")
    }
}
