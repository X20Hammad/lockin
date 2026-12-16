// Stable text values shared by commitments and completion history.

/// The kind of commitment represented by a shared task or habit.
enum CommitmentType { task, habit }

/// Whether a commitment remains available to the user.
enum CommitmentStatus { active, archived }

/// Relative importance of a commitment.
enum Priority { none, low, medium, high }

/// Scheduling rule for a recurring commitment.
enum RecurrenceType { none, daily, weekdays, timesPerWeek, everyNDays }

/// Outcome recorded for one commitment on one calendar date.
enum CompletionStatus { done, skipped }

// Enum values are persisted as text; never rename or remove values without a migration.
