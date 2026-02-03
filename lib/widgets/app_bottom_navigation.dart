import 'package:flutter/material.dart';
import '../screens/home_screen.dart';

/// アプリ共通のBottomNavigationBar
///
/// 統一されたナビゲーションロジックを提供し、各画面から独立したウィジェット。
/// ナビゲーション方法: pushReplacementNamedを使用してスタックを管理
class AppBottomNavigation extends StatelessWidget {
  /// 現在選択されているタブのインデックス
  /// 0: ホーム, 1: カテゴリ, 2: 履歴, 3: 進捗
  final int currentIndex;

  const AppBottomNavigation({super.key, required this.currentIndex});

  /// タブタップ時の統一されたナビゲーション処理
  void _onTap(BuildContext context, int index) {
    // 既に表示中の画面の場合は何もしない
    if (index == currentIndex) {
      return;
    }

    if (index == NavIndex.home) {
      // ホーム画面に戻る場合は、全てのルートを削除してホーム画面をプッシュ
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false, // 全てのルートを削除
      );
    } else {
      // 他の画面への遷移: pushReplacementNamedで現在の画面を置き換え
      final routeName = _getRouteName(index);
      Navigator.of(context).pushReplacementNamed(routeName);
    }
  }

  /// インデックスからルート名を取得
  String _getRouteName(int index) {
    switch (index) {
      case NavIndex.home:
        return '/'; // HomeScreenはmain.dartのhomeプロパティで定義
      case NavIndex.category:
        return '/category';
      case NavIndex.history:
        return '/history';
      case NavIndex.progress:
        return '/progress';
      default:
        return '/';
    }
  }

  @override
  Widget build(BuildContext context) {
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
      currentIndex: currentIndex,
      onTap: (index) => _onTap(context, index),
    );
  }
}

/// ナビゲーションのインデックス定数
class NavIndex {
  static const int home = 0;
  static const int category = 1;
  static const int history = 2;
  static const int progress = 3;
}
