// ignore_for_file: constant_identifier_names

import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/punch_card.dart';

class PunchCardManager {
  // Constants
  static const int RESET_DAY = 1; // Monday
  static const int RESET_TIME_UTC9 = 0; // 0:00
  static const int MAX_SLOTS = 15;

  static const List<int> bonusXpArray = [
    200,
    400,
    600,
    800,
    1000,
    1500,
    2000,
    2500,
    3000,
    4000,
    5000,
    6000,
    7000,
    8500,
    10000,
  ];

  /// Get current week's punch card
  /// Returns new card if reset is needed, otherwise returns existing card
  PunchCard getCurrentWeekCard(PunchCard? existingCard) {
    if (existingCard == null) {
      return _createNewCard();
    }

    if (needsReset(existingCard.weekStartDate)) {
      return _createNewCard();
    }

    return existingCard;
  }

  /// Add badge to punch card slot
  /// Returns updated card with badge added to first available slot
  /// If card is full, returns card without modification
  PunchCard addBadgeToCard(PunchCard card, Badge badge) {
    if (card.filledCount >= MAX_SLOTS) {
      return card;
    }

    // Create new slot with badge info
    final newSlot = PunchCardSlot(
      badgeId: badge.id,
      badgeType: badge.type,
      rank: badge.rank,
    );

    // Add to slots and increment filledCount
    final updatedSlots = [...card.slots, newSlot];
    final updatedFilledCount = card.filledCount + 1;

    return card.copyWith(slots: updatedSlots, filledCount: updatedFilledCount);
  }

  /// Get next week's reset date (Monday 0:00 UTC+9)
  DateTime getWeeklyReset(DateTime from) {
    // Get the start of the current week (Monday)
    final currentWeekStart = _getWeekStartDate(from);

    // Add 7 days to get next week's Monday
    final nextWeekStart = currentWeekStart.add(const Duration(days: 7));

    return nextWeekStart;
  }

  /// Check if punch card needs reset
  /// Returns true if current time has passed the reset date
  bool needsReset(DateTime cardWeekStartDate) {
    final now = DateTime.now();

    // Calculate the start of the current week (today's Monday)
    final currentWeekStart = _getWeekStartDate(now);

    // Card needs reset if the card's week start is before current week start
    return cardWeekStartDate.isBefore(currentWeekStart);
  }

  /// Calculate bonus XP based on filled slots count.
  /// Takes the number of filled slots (1-15) and returns the corresponding XP bonus.
  /// Returns 0 if the filled slot count is out of range.
  int calculateBonusXp(int filledCount) {
    if (filledCount <= 0 || filledCount > MAX_SLOTS) {
      return 0;
    }

    // filledCount is 1-based, bonusXpArray is 0-indexed
    // So for the first filled slot (filledCount=1), return bonusXpArray[0]
    return bonusXpArray[filledCount - 1];
  }

  /// Get bonus XP for specific slot
  /// slotIndex is 0-based (0-14)
  int getBonusXpForSlot(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= MAX_SLOTS) {
      return 0;
    }
    return bonusXpArray[slotIndex];
  }

  // Private helpers

  /// Create new punch card with current week's start date
  PunchCard _createNewCard() {
    final now = DateTime.now();
    final weekStart = _getWeekStartDate(now);

    return PunchCard(weekStartDate: weekStart, slots: const [], filledCount: 0);
  }

  /// Get Monday (00:00) of the week containing the given date
  /// DateTime is assumed to be in UTC+9 (Japan Standard Time)
  DateTime _getWeekStartDate(DateTime dateTime) {
    // Normalize to UTC+9 (Japan Standard Time) to avoid timezone-dependent behavior.
    // If the given DateTime is not already in UTC+9, convert it.
    final DateTime dateTimeJst;
    if (dateTime.isUtc) {
      // Convert UTC to JST by adding 9 hours.
      dateTimeJst = dateTime.add(const Duration(hours: 9));
    } else if (dateTime.timeZoneOffset == const Duration(hours: 9)) {
      // Already in UTC+9 local time.
      dateTimeJst = dateTime;
    } else {
      // Convert local time to UTC, then to JST (+9).
      dateTimeJst = dateTime.toUtc().add(const Duration(hours: 9));
    }

    // Monday = 1 in Dart DateTime.weekday
    final daysSinceMonday = dateTimeJst.weekday - RESET_DAY;

    final weekStart = dateTimeJst
        .subtract(Duration(days: daysSinceMonday))
        .copyWith(
          hour: RESET_TIME_UTC9,
          minute: 0,
          second: 0,
          millisecond: 0,
          microsecond: 0,
        );

    return weekStart;
  }
}
