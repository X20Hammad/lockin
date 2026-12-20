// Shared native state read by Flutter and the Focus accessibility service.

package com.lockin.lockin

import android.content.Context

internal data class FocusBlockingSnapshot(
    val sessionId: String,
    val endsAtEpochMillis: Long,
)

internal object FocusBlockingStateStore {
    private const val PREFERENCES = "lockin_focus_blocking"
    private const val SELECTED_PACKAGES = "selected_packages"
    private const val DISCLOSURE_ACCEPTED = "disclosure_accepted"
    private const val FOCUS_ACTIVE = "focus_active"
    private const val FOCUS_SESSION_ID = "focus_session_id"
    private const val FOCUS_ENDS_AT = "focus_ends_at_epoch_millis"
    private const val PENDING_EARLY_END = "pending_early_end_session_id"

    private fun preferences(context: Context) =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)

    fun selectedPackages(context: Context): Set<String> =
        preferences(context).getStringSet(SELECTED_PACKAGES, emptySet()).orEmpty().toSet()

    fun saveSelectedPackages(context: Context, packageNames: Set<String>) {
        requireCommit(
            preferences(context).edit()
                .putStringSet(SELECTED_PACKAGES, packageNames.toSet())
                .commit(),
            "Could not persist the selected apps.",
        )
    }

    fun disclosureAccepted(context: Context): Boolean =
        preferences(context).getBoolean(DISCLOSURE_ACCEPTED, false)

    fun setDisclosureAccepted(context: Context, accepted: Boolean) {
        val editor = preferences(context).edit()
            .putBoolean(DISCLOSURE_ACCEPTED, accepted)
        if (!accepted) {
            editor.putBoolean(FOCUS_ACTIVE, false)
                .remove(FOCUS_SESSION_ID)
                .remove(FOCUS_ENDS_AT)
        }
        requireCommit(editor.commit(), "Could not save the accessibility consent.")
    }

    fun setFocusSession(
        context: Context,
        active: Boolean,
        sessionId: String?,
        endsAtEpochMillis: Long?,
    ) {
        val enabled = active &&
            disclosureAccepted(context) &&
            !sessionId.isNullOrBlank() &&
            endsAtEpochMillis != null &&
            endsAtEpochMillis > System.currentTimeMillis()
        val editor = preferences(context).edit().putBoolean(FOCUS_ACTIVE, enabled)
        if (enabled) {
            editor.putString(FOCUS_SESSION_ID, sessionId)
                .putLong(FOCUS_ENDS_AT, endsAtEpochMillis!!)
        } else {
            editor.remove(FOCUS_SESSION_ID).remove(FOCUS_ENDS_AT)
        }
        requireCommit(editor.commit(), "Could not synchronize the Focus session.")
    }

    fun currentFocusSession(context: Context): FocusBlockingSnapshot? {
        val prefs = preferences(context)
        if (!prefs.getBoolean(DISCLOSURE_ACCEPTED, false) ||
            !prefs.getBoolean(FOCUS_ACTIVE, false)
        ) {
            return null
        }

        val sessionId = prefs.getString(FOCUS_SESSION_ID, null)
        val endsAt = prefs.getLong(FOCUS_ENDS_AT, 0L)
        if (sessionId.isNullOrBlank() || endsAt <= System.currentTimeMillis()) {
            requireCommit(
                prefs.edit().putBoolean(FOCUS_ACTIVE, false)
                    .remove(FOCUS_SESSION_ID)
                    .remove(FOCUS_ENDS_AT)
                    .commit(),
                "Could not expire the native Focus snapshot.",
            )
            return null
        }
        return FocusBlockingSnapshot(sessionId, endsAt)
    }

    fun requestEarlyEnd(context: Context, sessionId: String): Boolean {
        val prefs = preferences(context)
        val current = currentFocusSession(context)
        if (current?.sessionId != sessionId) return false
        val committed = prefs.edit()
            .putBoolean(FOCUS_ACTIVE, false)
            .remove(FOCUS_SESSION_ID)
            .remove(FOCUS_ENDS_AT)
            .putString(PENDING_EARLY_END, sessionId)
            .commit()
        check(committed) { "Could not persist the early-end request." }
        return true
    }

    fun pendingEarlyEndSessionId(context: Context): String? =
        preferences(context).getString(PENDING_EARLY_END, null)

    fun clearPendingEarlyEnd(context: Context, sessionId: String) {
        val prefs = preferences(context)
        if (prefs.getString(PENDING_EARLY_END, null) == sessionId) {
            requireCommit(
                prefs.edit().remove(PENDING_EARLY_END).commit(),
                "Could not clear the completed early-end request.",
            )
        }
    }

    private fun requireCommit(committed: Boolean, message: String) {
        check(committed) { message }
    }
}
