import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/badge_enums.dart';
import 'package:work_quest/models/punch_card.dart';

class PunchCardManager {
  // Constants
  static const int resetDay = 1; // Monday
  static const int resetTimeUtc9 = 0; // 0:00
  static const int maxSlots = 15;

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
    if (card.filledCount >= maxSlots) {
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
    if (filledCount <= 0 || filledCount > maxSlots) {
      return 0;
    }

    // filledCount is 1-based, bonusXpArray is 0-indexed
    // So for the first filled slot (filledCount=1), return bonusXpArray[0]
    return bonusXpArray[filledCount - 1];
  }

  /// Get bonus XP for specific slot
  /// slotIndex is 0-based (0-14)
  int getBonusXpForSlot(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= maxSlots) {
      return 0;
    }
    return bonusXpArray[slotIndex];
  }

  /// 開発用：ダミーバッジをパンチカードに追加
  /// count: 追加するバッジの数（1-15）
  /// 既存のfilledCountから追加するため、最大15個まで
  PunchCard addDummyBadges(PunchCard card, int count) {
    if (count <= 0 || card.filledCount >= maxSlots) {
      return card;
    }

    // 追加可能な数を計算（最大15個まで）
    final availableSlots = maxSlots - card.filledCount;
    final badgesToAdd = count > availableSlots ? availableSlots : count;

    final updatedSlots = List<PunchCardSlot>.from(card.slots);

    // ダミーバッジを生成して追加
    for (int i = 0; i < badgesToAdd; i++) {
      final slotIndex = card.filledCount + i;
      final badgeTypeIndex = slotIndex % BadgeType.values.length;
      final rankIndex = slotIndex % BadgeRank.values.length;

      final dummySlot = PunchCardSlot(
        badgeId:
            'dummy-badge-$slotIndex-${DateTime.now().millisecondsSinceEpoch}',
        badgeType: BadgeType.values[badgeTypeIndex],
        rank: BadgeRank.values[rankIndex],
      );

      updatedSlots.add(dummySlot);
    }

    return card.copyWith(
      slots: updatedSlots,
      filledCount: card.filledCount + badgesToAdd,
    );
  }

  // Private helpers

  /// Create new punch card with current week's start date
  PunchCard _createNewCard() {
    final now = DateTime.now();
    final weekStart = _getWeekStartDate(now);

    return PunchCard(weekStartDate: weekStart, slots: const [], filledCount: 0);
  }

  /// Get Monday (00:00) of the week containing the given date
  /// All calculations are done in UTC+9 (Japan Standard Time).
  /// The returned DateTime is in local time (not UTC).
  DateTime _getWeekStartDate(DateTime dateTime) {
    // Normalize to UTC+9 (Japan Standard Time) to avoid timezone-dependent behavior.
    // Convert to UTC first, then shift by 9 hours to get JST equivalent.
    final utcTime = dateTime.toUtc();
    final jstEquivalent = utcTime.add(const Duration(hours: 9));

    // Monday = 1 in Dart DateTime.weekday
    final daysSinceMonday = jstEquivalent.weekday - resetDay;

    // Calculate week start in JST equivalent (UTC+9 offset applied)
    final weekStartJst = jstEquivalent
        .subtract(Duration(days: daysSinceMonday))
        .copyWith(
          hour: resetTimeUtc9,
          minute: 0,
          second: 0,
          millisecond: 0,
          microsecond: 0,
        );

    // Convert back to local time by creating a new DateTime (not marked as UTC)
    final weekStart = DateTime(
      weekStartJst.year,
      weekStartJst.month,
      weekStartJst.day,
      weekStartJst.hour,
      weekStartJst.minute,
      weekStartJst.second,
      weekStartJst.millisecond,
      weekStartJst.microsecond,
    );

    return weekStart;
  }
}
