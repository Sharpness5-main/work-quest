import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/work_record.dart';
import '../models/work_category.dart';
import '../providers/work_record_provider.dart';
import '../providers/category_provider.dart';
import '../providers/timer_provider.dart';

/// S4: 作業記録編集画面
///
/// 既存の作業記録を編集する画面。
/// - 作業内容の変更
/// - 開始・終了時刻の変更（時刻のみ、日付は固定）
/// - メモの編集
/// - 記録の削除
///
/// 重要: XP・バッジ・UserProgressは変更しない（データ修正のみ）
class EditRecordScreen extends ConsumerStatefulWidget {
  /// 編集対象の作業記録
  final WorkRecord record;

  const EditRecordScreen({super.key, required this.record});

  @override
  ConsumerState<EditRecordScreen> createState() => _EditRecordScreenState();
}

class _EditRecordScreenState extends ConsumerState<EditRecordScreen> {
  /// 選択中のカテゴリID
  String? _selectedCategoryId;

  /// 開始時刻
  TimeOfDay? _startTime;

  /// 終了時刻
  TimeOfDay? _endTime;

  /// メモ入力用コントローラ
  final _memoController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // 初期値設定
    _selectedCategoryId = widget.record.categoryId;

    // timestamp は終了時刻
    final endDateTime = widget.record.timestamp;
    _endTime = TimeOfDay(hour: endDateTime.hour, minute: endDateTime.minute);

    // 開始時刻 = 終了時刻 - duration
    final startDateTime = endDateTime.subtract(
      Duration(seconds: widget.record.duration),
    );
    _startTime = TimeOfDay(
      hour: startDateTime.hour,
      minute: startDateTime.minute,
    );

    // メモ
    _memoController.text = widget.record.memo ?? '';

    // カテゴリ一覧が読み込まれた後に削除されたカテゴリをチェック
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _validateSelectedCategory();
    });
  }

  /// 選択中のカテゴリが削除されていないかチェック
  void _validateSelectedCategory() {
    final categoriesAsync = ref.read(categoriesProvider);
    categoriesAsync.whenData((categories) {
      final categoryExists = categories.any(
        (cat) => cat.id == _selectedCategoryId,
      );
      if (!categoryExists && mounted) {
        setState(() {
          _selectedCategoryId = null;
        });
        _showSnackBar(
          '選択されていたカテゴリが削除されています。\n新しいカテゴリを選択してください。',
          isError: true,
        );
      }
    });
  }

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  /// 開始時刻選択ダイアログ表示
  Future<void> _selectStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime!,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  /// 終了時刻選択ダイアログ表示
  Future<void> _selectEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime!,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  /// 作業時間を計算（秒単位）
  int _calculateDuration() {
    if (_startTime == null || _endTime == null) return 0;

    // 元の日付を保持
    final originalEnd = widget.record.timestamp;
    final originalStart = originalEnd.subtract(
      Duration(seconds: widget.record.duration),
    );

    // 新しい開始・終了時刻のDateTimeを作成
    final newStart = DateTime(
      originalStart.year,
      originalStart.month,
      originalStart.day,
      _startTime!.hour,
      _startTime!.minute,
    );

    final newEnd = DateTime(
      originalEnd.year,
      originalEnd.month,
      originalEnd.day,
      _endTime!.hour,
      _endTime!.minute,
    );

    return newEnd.difference(newStart).inSeconds;
  }

  /// 作業時間を文字列に変換
  String _formatDuration(int seconds) {
    if (seconds <= 0) return '0秒';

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

  /// TimeOfDayを文字列に変換
  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// 2つの日付が同じ日かどうかを判定
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// バリデーション
  bool _validate() {
    // カテゴリ選択チェック
    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      _showSnackBar('作業内容を選択してください', isError: true);
      return false;
    }

    // 作業時間チェック
    final duration = _calculateDuration();
    if (duration <= 0) {
      // 元の記録が日付をまたいでいたかチェック
      final originalEnd = widget.record.timestamp;
      final originalStart = originalEnd.subtract(
        Duration(seconds: widget.record.duration),
      );
      final originalCrossesMidnight = !_isSameDay(originalStart, originalEnd);

      if (originalCrossesMidnight) {
        // 元が日付をまたぐ → 日付をまたがない時刻にしようとしている
        _showSnackBar(
          '元の記録は日付をまたいでいました。\n日付をまたぐ範囲内での時刻編集のみ可能です。',
          isError: true,
        );
      } else {
        // 元が同日内 → 開始時刻 > 終了時刻になっている
        _showSnackBar('開始時刻は終了時刻より前にしてください。', isError: true);
      }
      return false;
    }

    // 最大時間チェック（24時間）
    if (duration > 86400) {
      _showSnackBar('作業時間は24時間以内にしてください', isError: true);
      return false;
    }

    return true;
  }

  /// 保存処理
  Future<void> _save() async {
    // タイマー動作中は保存禁止
    final isTimerRunning = ref.read(timerProvider).isRunning;
    if (isTimerRunning) {
      _showSnackBar('作業中は記録を保存できません。タイマーを停止してください。', isError: true);
      return;
    }

    if (!_validate()) return;

    // 元の日付を保持して新しいWorkRecordを作成
    final originalEnd = widget.record.timestamp;

    // 新しい終了時刻
    final newEndTime = DateTime(
      originalEnd.year,
      originalEnd.month,
      originalEnd.day,
      _endTime!.hour,
      _endTime!.minute,
    );

    // 新しい作業時間
    final newDuration = _calculateDuration();

    // 更新されたWorkRecordを作成
    final updatedRecord = widget.record.copyWith(
      categoryId: _selectedCategoryId!,
      timestamp: newEndTime,
      duration: newDuration,
      memo: _memoController.text.trim().isEmpty
          ? null
          : _memoController.text.trim(),
    );

    // 更新実行
    try {
      await ref
          .read(workRecordsProvider.notifier)
          .updateWorkRecord(updatedRecord);

      if (mounted) {
        _showSnackBar('記録を更新しました');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('記録の更新に失敗しました', isError: true);
      }
    }
  }

  /// 削除処理
  Future<void> _delete() async {
    // タイマー動作中は削除禁止
    final isTimerRunning = ref.read(timerProvider).isRunning;
    if (isTimerRunning) {
      _showSnackBar('作業中は記録を削除できません。タイマーを停止してください。', isError: true);
      return;
    }

    // 確認ダイアログ表示
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('記録を削除', style: TextStyle(fontFamily: 'MaruMonica')),
        content: const Text(
          'この作業記録を削除しますか？この操作は取り消せません。',
          style: TextStyle(fontFamily: 'MaruMonica'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'キャンセル',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              '削除',
              style: TextStyle(fontFamily: 'MaruMonica', color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // 削除実行
    try {
      await ref
          .read(workRecordsProvider.notifier)
          .deleteWorkRecord(widget.record.id);

      if (mounted) {
        _showSnackBar('記録を削除しました');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('記録の削除に失敗しました', isError: true);
      }
    }
  }

  /// SnackBar表示
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'MaruMonica'),
        ),
        backgroundColor: isError ? Colors.red : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('作業記録の編集'),
        elevation: 2,
        backgroundColor: const Color(0xFF287DFF),
      ),
      body: categoriesAsync.when(
        data: (categories) => _buildContent(categories),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('カテゴリの読み込みエラー: $error')),
      ),
    );
  }

  Widget _buildContent(List<WorkCategory> categories) {
    final duration = _calculateDuration();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 作業内容ドロップダウン
          const Text(
            '作業内容',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'MaruMonica',
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey, width: 2),
              borderRadius: BorderRadius.zero,
            ),
            child: DropdownButton<String>(
              value: _selectedCategoryId,
              hint: const Text(
                'カテゴリを選択...',
                style: TextStyle(fontFamily: 'MaruMonica'),
              ),
              isExpanded: true,
              underline: const SizedBox(),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Text(
                    category.name,
                    style: const TextStyle(fontFamily: 'MaruMonica'),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategoryId = value;
                });
              },
            ),
          ),
          const SizedBox(height: 24),

          // 開始時刻
          const Text(
            '開始時刻',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'MaruMonica',
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _selectStartTime,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 2),
                borderRadius: BorderRadius.zero,
              ),
              child: Row(
                children: [
                  Text(
                    _formatTimeOfDay(_startTime!),
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'HeadUpDaisy',
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.access_time, color: Color(0xFF287DFF)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 終了時刻
          const Text(
            '終了時刻',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'MaruMonica',
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _selectEndTime,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 2),
                borderRadius: BorderRadius.zero,
              ),
              child: Row(
                children: [
                  Text(
                    _formatTimeOfDay(_endTime!),
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'HeadUpDaisy',
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.access_time, color: Color(0xFF287DFF)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 作業時間（自動計算）
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.zero,
            ),
            child: Text(
              '作業時間: ${_formatDuration(duration)}',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'MaruMonica',
                color: duration > 0 ? Colors.black87 : Colors.red,
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Divider(),
          const SizedBox(height: 16),

          // メモ入力欄
          const Text(
            'メモ（任意）',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'MaruMonica',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _memoController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'メモを入力...',
              hintStyle: TextStyle(fontFamily: 'MaruMonica'),
              border: OutlineInputBorder(borderSide: BorderSide(width: 2)),
            ),
            style: const TextStyle(fontFamily: 'MaruMonica'),
          ),
          const SizedBox(height: 24),

          // 削除ボタン
          TextButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete),
            label: const Text(
              'この記録を削除',
              style: TextStyle(fontFamily: 'MaruMonica'),
            ),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
          const SizedBox(height: 32),

          // キャンセル・保存ボタン
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: const RoundedRectangleBorder(),
                    side: const BorderSide(color: Color(0xFF287DFF), width: 2),
                  ),
                  child: const Text(
                    'キャンセル',
                    style: TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: const RoundedRectangleBorder(),
                    backgroundColor: const Color(0xFF287DFF),
                  ),
                  child: const Text(
                    '保存',
                    style: TextStyle(fontFamily: 'MaruMonica', fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
