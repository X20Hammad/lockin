// Enforces user-selected Focus restrictions with a transparent native overlay.

package com.lockin.lockin

import android.accessibilityservice.AccessibilityService
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import java.lang.ref.WeakReference
import java.util.Locale
import kotlin.math.max

class FocusBlockingAccessibilityService : AccessibilityService() {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var windowManager: WindowManager? = null
    private var overlay: View? = null
    private var timerText: TextView? = null
    private var blockedPackage: String? = null
    private var visibleSessionId: String? = null
    private var protectedPackages: Set<String> = emptySet()

    private val countdown = object : Runnable {
        override fun run() {
            val snapshot = currentFocusSession()
            val packageName = blockedPackage
            if (snapshot == null ||
                packageName == null ||
                packageName !in FocusBlockingStateStore.selectedPackages(this@FocusBlockingAccessibilityService)
            ) {
                removeOverlay()
                return
            }
            visibleSessionId = snapshot.sessionId
            updateTimerText(snapshot.endsAtEpochMillis)
            mainHandler.postDelayed(this, 1000L)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        connectedService = WeakReference(this)
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        try {
            protectedPackages = LaunchableAppCatalog.protectedPackages(packageManager)
        } catch (error: SecurityException) {
            Log.e(TAG, "Could not read protected system packages; using package-name safeguards.", error)
            protectedPackages = emptySet()
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }
        if (!FocusBlockingStateStore.disclosureAccepted(this)) {
            removeOverlay()
            return
        }

        val packageName = event.packageName?.toString()
        if (packageName.isNullOrBlank()) {
            removeOverlay()
            return
        }
        if (packageName == this.packageName) {
            // The accessibility overlay also belongs to Lockin. MainActivity.onResume
            // removes it when Lockin itself comes forward.
            return
        }
        if (packageName in protectedPackages ||
            LaunchableAppCatalog.isCriticalPackageName(packageName)
        ) {
            removeOverlay()
            return
        }

        val session = currentFocusSession()
        val selected = FocusBlockingStateStore.selectedPackages(this)
        if (session == null || packageName !in selected) {
            removeOverlay()
            return
        }
        showOverlay(packageName, session.sessionId, session.endsAtEpochMillis)
    }

    override fun onInterrupt() {
        removeOverlay()
    }

    override fun onUnbind(intent: Intent?): Boolean {
        removeOverlay()
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        removeOverlay()
        if (connectedService?.get() === this) {
            connectedService = null
        }
        super.onDestroy()
    }

    private fun showOverlay(
        packageName: String,
        sessionId: String,
        endsAtEpochMillis: Long,
    ) {
        if (overlay != null && blockedPackage == packageName) {
            visibleSessionId = sessionId
            updateTimerText(endsAtEpochMillis)
            return
        }
        removeOverlay()
        val manager = windowManager ?: return
        val screen = createBlockingScreen()
        blockedPackage = packageName
        visibleSessionId = sessionId
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            setTitle("Lockin Focus block")
        }

        try {
            manager.addView(screen, params)
            overlay = screen
            updateTimerText(endsAtEpochMillis)
            mainHandler.postDelayed(countdown, 1000L)
        } catch (error: WindowManager.BadTokenException) {
            Log.e(TAG, "Could not display the Focus blocking overlay.", error)
            overlay = null
            blockedPackage = null
            visibleSessionId = null
        } catch (error: IllegalArgumentException) {
            Log.e(TAG, "The Focus blocking overlay could not be attached.", error)
            overlay = null
            blockedPackage = null
            visibleSessionId = null
        } catch (error: SecurityException) {
            Log.e(TAG, "The Focus blocking overlay was denied by Android.", error)
            overlay = null
            blockedPackage = null
            visibleSessionId = null
        }
    }

    private fun currentFocusSession(): FocusBlockingSnapshot? {
        return try {
            FocusBlockingStateStore.currentFocusSession(this)
        } catch (error: IllegalStateException) {
            Log.e(TAG, "Could not read the native Focus snapshot; allowing the app.", error)
            removeOverlay()
            null
        }
    }

    private fun createBlockingScreen(): View {
        val scroll = ScrollView(this).apply {
            isFillViewport = true
            isClickable = true
            isFocusable = true
            background = GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(5, 14, 30), Color.rgb(9, 29, 52), Color.rgb(5, 14, 30)),
            )
        }
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(28), dp(36), dp(28), dp(36))
        }
        scroll.addView(
            content,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
            ),
        )

        val logo = ImageView(this).apply {
            try {
                setImageDrawable(packageManager.getApplicationIcon(packageName))
            } catch (_: PackageManager.NameNotFoundException) {
                setImageResource(android.R.drawable.ic_lock_idle_lock)
            }
            contentDescription = "Lockin"
            scaleType = ImageView.ScaleType.FIT_CENTER
        }
        content.addView(
            logo,
            LinearLayout.LayoutParams(dp(60), dp(60)).apply {
                bottomMargin = dp(12)
            },
        )
        content.addView(
            textView("LOCKIN", 16f, Color.rgb(71, 213, 232), bold = true).apply {
                letterSpacing = 0.18f
            },
            centeredParams(bottom = 26),
        )
        content.addView(
            textView("FOCUS SESSION ACTIVE", 12f, Color.rgb(113, 178, 255), bold = true)
                .apply {
                    letterSpacing = 0.15f
                    background = roundedBackground(
                        Color.rgb(20, 59, 104),
                        dp(18).toFloat(),
                    )
                    setPadding(dp(16), dp(8), dp(16), dp(8))
                },
            centeredParams(bottom = 18),
        )
        content.addView(
            textView("Stay with your focus.", 30f, Color.WHITE, bold = true),
            centeredParams(bottom = 10),
        )
        content.addView(
            textView(
                "This app is paused until your Lockin Focus session ends.",
                16f,
                Color.rgb(183, 199, 218),
            ),
            centeredParams(bottom = 24),
        )
        content.addView(
            textView("TIME REMAINING", 11f, Color.rgb(71, 213, 232), bold = true).apply {
                letterSpacing = 0.18f
            },
            centeredParams(bottom = 4),
        )
        val timer = textView("--:--", 48f, Color.WHITE, bold = true).apply {
            typeface = Typeface.create("sans-serif-monospace", Typeface.BOLD)
        }
        timerText = timer
        content.addView(timer, centeredParams(bottom = 30))

        val back = actionButton(
            label = "Return to previous screen",
            foreground = Color.WHITE,
            background = intArrayOf(Color.rgb(40, 123, 255), Color.rgb(41, 190, 226)),
        ) {
            if (!performGlobalAction(GLOBAL_ACTION_BACK)) {
                performGlobalAction(GLOBAL_ACTION_HOME)
            }
        }
        content.addView(back, fullWidthParams(bottom = 12))

        val home = actionButton(
            label = "Go to Home",
            foreground = Color.rgb(228, 238, 250),
            background = intArrayOf(Color.rgb(22, 43, 66), Color.rgb(16, 36, 57)),
        ) {
            if (!performGlobalAction(GLOBAL_ACTION_HOME)) {
                performGlobalAction(GLOBAL_ACTION_BACK)
            }
        }
        content.addView(home, fullWidthParams(bottom = 12))

        val end = actionButton(
            label = "End session early",
            foreground = Color.rgb(228, 238, 250),
            background = intArrayOf(Color.rgb(22, 43, 66), Color.rgb(16, 36, 57)),
        ) {
            endSessionEarly()
        }
        content.addView(end, fullWidthParams())
        return scroll
    }

    private fun actionButton(
        label: String,
        foreground: Int,
        background: IntArray,
        onClick: () -> Unit,
    ): TextView = TextView(this).apply {
        text = label
        textSize = 15f
        typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
        gravity = Gravity.CENTER
        setTextColor(foreground)
        setPadding(dp(20), dp(15), dp(20), dp(15))
        this.background = roundedBackground(background, dp(16).toFloat())
        isClickable = true
        isFocusable = true
        setOnClickListener { onClick() }
    }

    private fun textView(
        value: String,
        size: Float,
        color: Int,
        bold: Boolean = false,
    ): TextView = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(color)
        gravity = Gravity.CENTER
        if (bold) typeface = Typeface.create("sans-serif", Typeface.BOLD)
    }

    private fun centeredParams(bottom: Int = 0) =
        LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        ).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            bottomMargin = dp(bottom)
        }

    private fun fullWidthParams(bottom: Int = 0) =
        LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        ).apply {
            bottomMargin = dp(bottom)
        }

    private fun roundedBackground(color: Int, radius: Float) =
        GradientDrawable().apply {
            setColor(color)
            cornerRadius = radius
        }

    private fun roundedBackground(colors: IntArray, radius: Float) =
        GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT, colors).apply {
            cornerRadius = radius
        }

    private fun endSessionEarly() {
        val sessionId = visibleSessionId
        if (sessionId.isNullOrBlank()) {
            showReturnToLockinToast()
            removeOverlay()
            return
        }
        try {
            if (!FocusBlockingStateStore.requestEarlyEnd(this, sessionId)) {
                Toast.makeText(
                    this,
                    "The Focus session changed. Reopen Lockin to refresh.",
                    Toast.LENGTH_LONG,
                ).show()
                removeOverlay()
                return
            }
        } catch (error: IllegalStateException) {
            Log.e(TAG, "Could not persist the early-end request.", error)
            Toast.makeText(
                this,
                "Could not end the session. Reopen Lockin to try again.",
                Toast.LENGTH_LONG,
            ).show()
            return
        }

        removeOverlay()
        try {
            val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
            if (launchIntent == null) {
                showReturnToLockinToast()
                return
            }
            launchIntent.addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
            startActivity(launchIntent)
        } catch (_: ActivityNotFoundException) {
            showReturnToLockinToast()
        } catch (_: SecurityException) {
            showReturnToLockinToast()
        }
    }

    private fun showReturnToLockinToast() {
        Toast.makeText(
            this,
            "Blocking ended. Open Lockin to save the session as finished.",
            Toast.LENGTH_LONG,
        ).show()
    }

    private fun removeOverlay() {
        mainHandler.removeCallbacks(countdown)
        val view = overlay
        overlay = null
        blockedPackage = null
        visibleSessionId = null
        timerText = null
        if (view != null) {
            try {
                windowManager?.removeView(view)
            } catch (_: IllegalArgumentException) {
                Log.w(TAG, "The Focus overlay was already removed.")
            }
        }
    }

    private fun remainingTime(endsAtEpochMillis: Long): String {
        val seconds = max(
            0L,
            (endsAtEpochMillis - System.currentTimeMillis() + 999L) / 1000L,
        )
        val hours = seconds / 3600L
        val minutes = (seconds % 3600L) / 60L
        val remainingSeconds = seconds % 60L
        return if (hours > 0) {
            String.format(Locale.ROOT, "%02d:%02d:%02d", hours, minutes, remainingSeconds)
        } else {
            String.format(Locale.ROOT, "%02d:%02d", minutes, remainingSeconds)
        }
    }

    private fun updateTimerText(endsAtEpochMillis: Long) {
        val text = remainingTime(endsAtEpochMillis)
        if (timerText?.text != text) {
            timerText?.text = text
        }
    }

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()

    private fun removeOverlayWhenLockinResumes() {
        removeOverlay()
    }

    companion object {
        private const val TAG = "lockin/focus_blocking"
        private var connectedService: WeakReference<FocusBlockingAccessibilityService>? = null

        fun onLockinResumed() {
            connectedService?.get()?.removeOverlayWhenLockinResumes()
        }
    }
}
