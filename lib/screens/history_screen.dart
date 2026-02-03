import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/work_record.dart';
import '../models/work_category.dart';
import '../providers/work_record_provider.dart';
import '../providers/category_provider.dart';
import '../providers/timer_provider.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/timer_app_bar_widget.dart';
import 'edit_record_screen.dart';

/// S3: 作業履歴画面
///
/// table_calendarを使用してカレンダー形式で作業履歴を表示します。
/// - 週の開始: 月曜日（PunchCardと統一）
/// - 記録マーカー: 日付下に1-3個のドット表示
/// - 初期表示: 今日の日付を自動選択
/// - 月間統計: 選択月の総作業時間を表示
/// - 選択日統計: 選択日の合計作業時間・合計XPを表示
/// - 記録詳細: 開始時刻、終了時刻、作業時間、獲得XPを表示
///
/// 注意: WorkRecord.timestamp は終了時刻を表します。
/// 開始時刻は timestamp - duration で計算されます。
class HistoryScreen extends ConsumerStatefulWidget {
  /// テスト用の初期日付（nullの場合はDateTime.now()を使用）
  final DateTime? initialDate;

  const HistoryScreen({super.key, this.initialDate});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  final CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    final initialDate = widget.initialDate ?? DateTime.now();
    _focusedDay = initialDate;
    _selectedDay = initialDate; // 初期表示で今日を自動選択
  }

  /// 指定日の作業記録を取得（最大3件まで、ドットマーカー用）
  List<WorkRecord> _getRecordsForDayLimited(
    DateTime day,
    List<WorkRecord> records,
  ) {
    final dayRecords = records
        .where((record) => _isSameDay(record.timestamp, day))
        .toList();
    // 最大3件まで返す
    if (dayRecords.length > 3) {
      return dayRecords.sublist(0, 3);
    }
    return dayRecords;
  }

  /// 2つの日付が同じ日かどうかを判定
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// 指定日の作業記録を全て取得
  List<WorkRecord> _getRecordsForDay(DateTime day, List<WorkRecord> records) {
    return records.where((record) => _isSameDay(record.timestamp, day)).toList()
      ..sort((a, b) {
        // 開始時刻（timestamp - duration）でソート
        final aStart = a.timestamp.subtract(Duration(seconds: a.duration));
        final bStart = b.timestamp.subtract(Duration(seconds: b.duration));
        return aStart.compareTo(bStart);
      });
  }

  /// 選択月の総作業時間を計算（秒単位）
  int _getMonthlyTotalTime(DateTime month, List<WorkRecord> records) {
    return records
        .where(
          (record) =>
              record.timestamp.year == month.year &&
              record.timestamp.month == month.month,
        )
        .fold(0, (sum, record) => sum + record.duration);
  }

  /// 選択日の総作業時間を計算（秒単位）
  int _getDailyTotalTime(DateTime day, List<WorkRecord> records) {
    return records
        .where((record) => _isSameDay(record.timestamp, day))
        .fold(0, (sum, record) => sum + record.duration);
  }

  /// 選択日の総獲得XPを計算
  int _getDailyTotalXp(DateTime day, List<WorkRecord> records) {
    return records
        .where((record) => _isSameDay(record.timestamp, day))
        .fold(0, (sum, record) => sum + record.xpGained);
  }

  /// 秒数を時間文字列に変換（例: "2時間30分"）
  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0 && minutes > 0) {
      return '$hours時間$minutes分';
    } else if (hours > 0) {
      return '$hours時間';
    } else if (minutes > 0) {
      return '$minutes分';
    } else {
      return '$seconds秒';
    }
  }

  /// カテゴリIDからカテゴリ名を取得
  String _getCategoryName(String categoryId, List<WorkCategory> categories) {
    final category = categories.firstWhere(
      (cat) => cat.id == categoryId,
      orElse: () =>
          WorkCategory(id: categoryId, name: '不明', createdAt: DateTime.now()),
    );
    return category.name;
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(workRecordsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final timerState = ref.watch(timerProvider);
    final isTimerRunning = timerState.isRunning;

    return Scaffold(
      appBar: AppBar(
        title: const Text('作業履歴'),
        actions: [
          if (isTimerRunning)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Center(
                child: TimerAppBarWidget(duration: timerState.elapsed),
              ),
            ),
        ],
        elevation: 2,
        backgroundColor: const Color(0xFF287DFF), // 青色
        automaticallyImplyLeading: false, // 左上の戻るボタンを非表示
      ),
      body: recordsAsync.when(
        data: (records) => categoriesAsync.when(
          data: (categories) => _buildContent(records, categories),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('カテゴリの読み込みエラー: $error')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('作業記録の読み込みエラー: $error')),
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentIndex: NavIndex.history,
      ),
    );
  }

  Widget _buildContent(
    List<WorkRecord> records,
    List<WorkCategory> categories,
  ) {
    final selectedDayRecords = _getRecordsForDay(_selectedDay, records);
    final monthlyTotalSeconds = _getMonthlyTotalTime(_focusedDay, records);
    final dailyTotalSeconds = _getDailyTotalTime(_selectedDay, records);
    final dailyTotalXp = _getDailyTotalXp(_selectedDay, records);

    return Column(
      children: [
        // 月間統計表示（コンパクト）
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('yyyy年M月').format(_focusedDay),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '月間: ${_formatDuration(monthlyTotalSeconds)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
        // カレンダー表示（コンパクト）
        TableCalendar<WorkRecord>(
          firstDay: DateTime(2020, 1, 1),
          lastDay: DateTime(2030, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => _isSameDay(_selectedDay, day),
          calendarFormat: _calendarFormat,
          startingDayOfWeek: StartingDayOfWeek.monday, // 月曜日開始
          rowHeight: 40.0, // 行の高さを縮小（デフォルト52）
          daysOfWeekHeight: 20.0, // 曜日行の高さを縮小（デフォルト16）
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            headerPadding: EdgeInsets.symmetric(vertical: 4.0), // ヘッダーのパディング縮小
            titleTextStyle: TextStyle(fontSize: 14), // タイトルフォント縮小
          ),
          calendarStyle: CalendarStyle(
            markersMaxCount: 3, // 最大3個のマーカー
            markerDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              shape: BoxShape.circle,
            ),
            markerSize: 5.0, // マーカーサイズ縮小
            cellMargin: const EdgeInsets.all(2.0), // セルマージン縮小
            todayDecoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.secondary.withValues(alpha: 0.4),
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          eventLoader: (day) {
            // 対象日の実際のWorkRecordを返す（最大3件）
            return _getRecordsForDayLimited(day, records);
          },
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          onPageChanged: (focusedDay) {
            setState(() {
              _focusedDay = focusedDay;
              // 選択日が新しい月に含まれていない場合、その月の1日を選択
              if (_selectedDay.year != focusedDay.year ||
                  _selectedDay.month != focusedDay.month) {
                _selectedDay = DateTime(focusedDay.year, focusedDay.month, 1);
              }
            });
          },
        ),
        const Divider(height: 1),
        // 選択日の合計時間・XP表示
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('M月d日').format(_selectedDay),
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  Icon(
                    Icons.timer,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDuration(dailyTotalSeconds),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.star,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$dailyTotalXp XP',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // 選択日の記録リスト表示
        Expanded(
          child: selectedDayRecords.isEmpty
              ? Center(
                  child: Text(
                    '${DateFormat('M月d日').format(_selectedDay)}の記録はありません',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: selectedDayRecords.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final record = selectedDayRecords[index];
                    return _buildRecordTile(record, categories);
                  },
                ),
        ),
      ],
    );
  }

  /// 作業記録タイルを構築
  ///
  /// WorkRecord.timestamp は終了時刻を表すため：
  /// - 開始時刻 = timestamp - duration
  /// - 終了時刻 = timestamp
  Widget _buildRecordTile(WorkRecord record, List<WorkCategory> categories) {
    // timestamp は終了時刻、開始時刻は timestamp - duration
    final endTime = record.timestamp;
    final startTime = endTime.subtract(Duration(seconds: record.duration));
    final startTimeStr = DateFormat('HH:mm').format(startTime);
    final endTimeStr = DateFormat('HH:mm').format(endTime);
    final categoryName = _getCategoryName(record.categoryId, categories);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          Icons.work,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
      title: Text(
        categoryName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            '$startTimeStr - $endTimeStr (${_formatDuration(record.duration)})',
          ),
          Text('獲得XP: ${record.xpGained}'),
          if (record.memo != null && record.memo!.isNotEmpty)
            Text(
              'メモ: ${record.memo}',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        // タイマー動作中は編集禁止
        final isTimerRunning = ref.read(timerProvider).isRunning;
        if (isTimerRunning) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('作業中は記録を編集できません。タイマーを停止してください。'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        // S4（編集画面）への遷移
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditRecordScreen(record: record),
          ),
        );
      },
    );
  }
}
