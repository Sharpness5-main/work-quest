import 'package:flutter/material.dart';

/// アプリ共通のBottomNavigationBar
///
/// 循環import問題を解消するため、ナビゲーションロジックを
/// 各画面から分離した共通ウィジェット。
class AppBottomNavigation extends StatelessWidget {
  /// 現在選択されているタブのインデックス
  /// 0: ホーム, 1: カテゴリ, 2: 履歴, 3: 進捗
  final int currentIndex;

  /// タブが選択された時のコールバック
  final void Function(int index) onTap;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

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
      onTap: onTap,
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
