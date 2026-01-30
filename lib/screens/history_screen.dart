import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/work_record.dart';
import '../models/work_category.dart';
import '../providers/work_record_provider.dart';
import '../providers/category_provider.dart';
import 'category_screen.dart';

/// S3: 作業履歴画面
///
/// table_calendarを使用してカレンダー形式で作業履歴を表示します。
/// - 週の開始: 月曜日（PunchCardと統一）
/// - 記録マーカー: 日付下に1-3個のドット表示
/// - 初期表示: 今日の日付を自動選択
/// - 月間統計: 選択月の総作業時間を表示
/// - 記録詳細: 開始時刻、終了時刻、作業時間、獲得XPを表示
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDay = now;
    _selectedDay = now; // 初期表示で今日を自動選択
  }

  /// 指定日の作業記録数を取得（最大3）
  int _getRecordCountForDay(DateTime day, List<WorkRecord> records) {
    final count = records.where((record) {
      return _isSameDay(record.timestamp, day);
    }).length;
    return count > 3 ? 3 : count;
  }

  /// 2つの日付が同じ日かどうかを判定
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// 指定日の作業記録を取得
  List<WorkRecord> _getRecordsForDay(DateTime day, List<WorkRecord> records) {
    return records.where((record) => _isSameDay(record.timestamp, day)).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp)); // 時刻順にソート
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('作業履歴'),
        elevation: 2,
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
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  Widget _buildContent(
    List<WorkRecord> records,
    List<WorkCategory> categories,
  ) {
    final selectedDayRecords = _getRecordsForDay(_selectedDay, records);
    final monthlyTotalSeconds = _getMonthlyTotalTime(_focusedDay, records);

    return Column(
      children: [
        // 月間統計表示
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Column(
            children: [
              Text(
                DateFormat('yyyy年M月').format(_focusedDay),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '月間総作業時間: ${_formatDuration(monthlyTotalSeconds)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
        // カレンダー表示
        TableCalendar<WorkRecord>(
          firstDay: DateTime(2020, 1, 1),
          lastDay: DateTime(2030, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => _isSameDay(_selectedDay, day),
          calendarFormat: _calendarFormat,
          startingDayOfWeek: StartingDayOfWeek.monday, // 月曜日開始
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
          ),
          calendarStyle: CalendarStyle(
            markersMaxCount: 3, // 最大3個のマーカー
            markerDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              shape: BoxShape.circle,
            ),
            markerSize: 6.0,
            todayDecoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.secondary.withValues(alpha: 40),
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          eventLoader: (day) {
            // ドットマーカー表示用（1-3個）
            final count = _getRecordCountForDay(day, records);
            return List.generate(count, (index) => records[0]); // ダミーイベント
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
  Widget _buildRecordTile(WorkRecord record, List<WorkCategory> categories) {
    final startTime = DateFormat('HH:mm').format(record.timestamp);
    final endTime = DateFormat(
      'HH:mm',
    ).format(record.timestamp.add(Duration(seconds: record.duration)));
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
          Text('$startTime - $endTime (${_formatDuration(record.duration)})'),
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
        // TODO: Phase 5.5 - EditRecordScreen (S4)への遷移
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('編集機能は Phase 5.5 で実装予定です'),
            duration: Duration(seconds: 2),
          ),
        );
      },
    );
  }

  /// ボトムナビゲーション
  Widget _buildBottomNavigation(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF287DFF),
      unselectedItemColor: Colors.grey,
      selectedLabelStyle: const TextStyle(fontFamily: 'MaruMonica'),
      unselectedLabelStyle: const TextStyle(fontFamily: 'MaruMonica'),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'ホーム'),
        BottomNavigationBarItem(icon: Icon(Icons.category), label: 'カテゴリ'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: '履歴'),
        BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: '進捗'),
      ],
      currentIndex: 2, // 履歴画面を選択状態に
      onTap: (index) {
        // ナビゲーション処理
        if (index == 0) {
          // S1（ホーム画面）
          Navigator.pop(context); // ホームに戻る
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(builder: (context) => const HomeScreen()),
          // );
        } else if (index == 1) {
          // S2（作業内容管理画面）
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const CategoryScreen()),
          );
        } else if (index == 2) {
          // S3（作業履歴画面） - 現在の画面なので何もしない
        } else if (index == 3) {
          // TODO: S5（進捗確認画面）
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('進捗確認画面は準備中です')));
        }
      },
    );
  }
}
