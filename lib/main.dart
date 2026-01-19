import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: WorkQuestApp(),
    ),
  );
}

/// Work Quest - メインアプリケーション
///
/// ProviderScope でアプリケーション全体を包み込み、
/// Riverpod の状態管理機能を有効にします。
class WorkQuestApp extends StatelessWidget {
  const WorkQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    // システムロケールを日本語に設定
    Intl.defaultLocale = 'ja_JP';

    return MaterialApp(
      title: 'Work Quest',
      theme: ThemeData(
        // Primary color: Work Quest のテーマカラー（青系）
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        // デフォルトフォント: MaruMonica
        fontFamily: 'MaruMonica',
        // テキストテーマ
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            fontFamily: 'MaruMonica',
          ),
          displayMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'MaruMonica',
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'MaruMonica',
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontFamily: 'MaruMonica',
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontFamily: 'MaruMonica',
          ),
        ),
      ),
      darkTheme: ThemeData(
        // ダークモード設定（オプション）
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'MaruMonica',
        // テキストテーマ（ライトテーマと揃える）
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            fontFamily: 'MaruMonica',
          ),
          displayMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'MaruMonica',
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'MaruMonica',
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontFamily: 'MaruMonica',
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontFamily: 'MaruMonica',
          ),
        ),
      ),
      themeMode: ThemeMode.light, // ライトモードを使用
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false, // デバッグバナーを非表示
    );
  }
}
