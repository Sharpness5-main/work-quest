import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_progress.freezed.dart';
part 'user_progress.g.dart';

@freezed
/// Represents a user's overall progression state, including experience,
/// level, daily streak, total accumulated work time, and the date of the
/// most recent work session.
abstract class UserProgress with _$UserProgress {
  const factory UserProgress({
    /// Total experience points accumulated by the user.
    required int xp,

    /// The user's current level, derived from their accumulated experience.
    required int level,

    /// Number of consecutive days the user has worked (streak counter).
    required int consecutiveDays,

    /// Cumulative amount of time the user has spent working, in seconds.
    required int totalWorkTime,

    /// Date and time of the user's most recent work session.
    required DateTime lastWorkDate,
  }) = _UserProgress;

  factory UserProgress.fromJson(Map<String, dynamic> json) =>
      _$UserProgressFromJson(json);
}
