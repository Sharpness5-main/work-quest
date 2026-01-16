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
        // テキストテーマ
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          displayMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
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
      ),
      themeMode: ThemeMode.light, // ライトモードを使用
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false, // デバッグバナーを非表示
    );
  }
}
