import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:work_quest/models/badge.dart';
import 'package:work_quest/models/punch_card.dart';
import 'package:work_quest/models/user_progress.dart';
import 'package:work_quest/models/work_category.dart';
import 'package:work_quest/models/work_record.dart';

class StorageService {
  static const String _recordsKey = 'work_records';
  static const String _categoriesKey = 'work_categories';
  static const String _progressKey = 'user_progress';
  static const String _badgesKey = 'badges';
  static const String _punchCardKey = 'punch_card';

  late SharedPreferences _prefs;
  bool _isInitialized = false;

  /// Initialize SharedPreferences instance
  /// Must be called before using any other methods
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _isInitialized = true;
  }

  /// Check if the service is initialized
  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError(
        'StorageService must be initialized with init() before use',
      );
    }
  }

  // ============== WorkRecord Methods ==============

  /// Save work records to SharedPreferences
  Future<bool> saveRecords(List<WorkRecord> records) async {
    _ensureInitialized();
    try {
      final jsonList = records.map((r) => r.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await _prefs.setString(_recordsKey, jsonString);
    } catch (e) {
      debugPrint('StorageService: Error saving records: $e');
      return false;
    }
  }

  /// Load work records from SharedPreferences
  Future<List<WorkRecord>> loadRecords() async {
    _ensureInitialized();
    try {
      final jsonString = _prefs.getString(_recordsKey);
      if (jsonString == null) {
        return [];
      }

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => WorkRecord.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('StorageService: Error loading records: $e');
      return [];
    }
  }

  // ============== WorkCategory Methods ==============

  /// Save work categories to SharedPreferences
  Future<bool> saveCategories(List<WorkCategory> categories) async {
    _ensureInitialized();
    try {
      final jsonList = categories.map((c) => c.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await _prefs.setString(_categoriesKey, jsonString);
    } catch (e) {
      debugPrint('StorageService: Error saving categories: $e');
      return false;
    }
  }

  /// Load work categories from SharedPreferences
  ///
  /// 初回起動時（カテゴリが保存されていない場合）はデフォルトカテゴリを返します。
  Future<List<WorkCategory>> loadCategories() async {
    _ensureInitialized();
    try {
      final jsonString = _prefs.getString(_categoriesKey);
      if (jsonString == null) {
        // 初回起動時：デフォルトカテゴリを作成して保存
        final defaultCategories = _createDefaultCategories();
        await saveCategories(defaultCategories);
        return defaultCategories;
      }

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => WorkCategory.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('StorageService: Error loading categories: $e');
      return [];
    }
  }

  /// デフォルトカテゴリを作成
  List<WorkCategory> _createDefaultCategories() {
    final now = DateTime.now();
    return [
      WorkCategory(id: 'default_work', name: '仕事', createdAt: now),
      WorkCategory(id: 'default_study', name: '勉強', createdAt: now),
      WorkCategory(id: 'default_exercise', name: '運動', createdAt: now),
      WorkCategory(id: 'default_hobby', name: '趣味', createdAt: now),
      WorkCategory(id: 'default_other', name: 'その他', createdAt: now),
    ];
  }

  // ============== UserProgress Methods ==============

  /// Save user progress to SharedPreferences
  Future<bool> saveProgress(UserProgress progress) async {
    _ensureInitialized();
    try {
      final jsonString = jsonEncode(progress.toJson());
      return await _prefs.setString(_progressKey, jsonString);
    } catch (e) {
      debugPrint('StorageService: Error saving progress: $e');
      return false;
    }
  }

  /// Load user progress from SharedPreferences
  Future<UserProgress?> loadProgress() async {
    _ensureInitialized();
    try {
      final jsonString = _prefs.getString(_progressKey);
      if (jsonString == null) {
        return null;
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserProgress.fromJson(json);
    } catch (e) {
      debugPrint('StorageService: Error loading progress: $e');
      return null;
    }
  }

  // ============== Badge Methods ==============

  /// Save badges to SharedPreferences
  Future<bool> saveBadges(List<Badge> badges) async {
    _ensureInitialized();
    try {
      final jsonList = badges.map((b) => b.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await _prefs.setString(_badgesKey, jsonString);
    } catch (e) {
      debugPrint('StorageService: Error saving badges: $e');
      return false;
    }
  }

  /// Load badges from SharedPreferences
  Future<List<Badge>> loadBadges() async {
    _ensureInitialized();
    try {
      final jsonString = _prefs.getString(_badgesKey);
      if (jsonString == null) {
        return [];
      }

      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => Badge.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('StorageService: Error loading badges: $e');
      return [];
    }
  }

  // ============== PunchCard Methods ==============

  /// Save punch card to SharedPreferences
  Future<bool> savePunchCard(PunchCard punchCard) async {
    _ensureInitialized();
    try {
      final jsonString = jsonEncode(punchCard.toJson());
      return await _prefs.setString(_punchCardKey, jsonString);
    } catch (e) {
      debugPrint('StorageService: Error saving punch card: $e');
      return false;
    }
  }

  /// Load punch card from SharedPreferences
  Future<PunchCard?> loadPunchCard() async {
    _ensureInitialized();
    try {
      final jsonString = _prefs.getString(_punchCardKey);
      if (jsonString == null) {
        return null;
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return PunchCard.fromJson(json);
    } catch (e) {
      debugPrint('StorageService: Error loading punch card: $e');
      return null;
    }
  }

  // ============== Utility Methods ==============

  /// Clear all stored data
  Future<bool> clearAllData() async {
    _ensureInitialized();
    try {
      await _prefs.remove(_recordsKey);
      await _prefs.remove(_categoriesKey);
      await _prefs.remove(_progressKey);
      await _prefs.remove(_badgesKey);
      await _prefs.remove(_punchCardKey);
      return true;
    } catch (e) {
      debugPrint('StorageService: Error clearing all data: $e');
      return false;
    }
  }

  /// Get information about whether each data type is stored (for debugging)
  Map<String, bool> getStoredDataInfo() {
    _ensureInitialized();
    try {
      return {
        'hasRecords': _prefs.containsKey(_recordsKey),
        'hasCategories': _prefs.containsKey(_categoriesKey),
        'hasProgress': _prefs.containsKey(_progressKey),
        'hasBadges': _prefs.containsKey(_badgesKey),
        'hasPunchCard': _prefs.containsKey(_punchCardKey),
      };
    } catch (e) {
      debugPrint('StorageService: Error getting stored data info: $e');
      return {
        'hasRecords': false,
        'hasCategories': false,
        'hasProgress': false,
        'hasBadges': false,
        'hasPunchCard': false,
      };
    }
  }
}
