# Work Quest - 実装タスク リスト

**作成日：** 2026年1月15日

---

## Phase 1: プロジェクト初期化と依存関係設定

### 1.1 プロジェクト構造の準備
- [x] 1.1.1 `lib/models/` ディレクトリ作成
- [x] 1.1.2 `lib/screens/` ディレクトリ作成
- [x] 1.1.3 `lib/controllers/` ディレクトリ作成
- [x] 1.1.4 `lib/widgets/` ディレクトリ作成
- [x] 1.1.5 `lib/providers/` ディレクトリ作成（Riverpod用）

### 1.2 pubspec.yaml 依存関係設定
- [x] 1.2.1 `riverpod` パッケージ追加
- [x] 1.2.2 `riverpod_generator` パッケージ追加
- [x] 1.2.3 `shared_preferences` パッケージ追加
- [x] 1.2.4 `intl` パッケージ追加
- [x] 1.2.5 `build_runner` パッケージ追加（開発用）
- [x] 1.2.6 `flutter pub get` 実行

### 1.3 main.dart の基本設定
- [x] 1.3.1 ProviderContainer ラッパー設定
- [x] 1.3.2 MaterialApp 基本設定
- [x] 1.3.3 ホーム画面ルーティング設定

---

## Phase 2: データモデル実装

### 2.1 WorkCategory（作業内容）モデル
- [x] 2.1.1 WorkCategory クラス定義（フィールド：id, name, createdAt）
- [x] 2.1.2 toJson() メソッド実装
- [x] 2.1.3 fromJson() メソッド実装
- [x] 2.1.4 equatable/copyWith の実装

### 2.2 WorkRecord（作業記録）モデル
- [x] 2.2.1 WorkRecord クラス定義（フィールド：id, category, duration, timestamp, xpGained, memo）
- [x] 2.2.2 toJson() メソッド実装
- [x] 2.2.3 fromJson() メソッド実装
- [x] 2.2.4 equatable/copyWith の実装

### 2.3 Badge（バッジ）モデルと列挙型
- [x] 2.3.1 BadgeType 列挙型定義（8種類：DailyWorker, LongTime, Streak, MultiTask, Marathon, Nighter, Mornings, Milestone）
- [x] 2.3.2 BadgeRank 列挙型定義（4段階：Bronze, Silver, Gold, Platinum）
- [x] 2.3.3 Badge クラス定義（フィールド：id, type, rank, acquiredDate, acquiredCount）
- [x] 2.3.4 toJson() メソッド実装
- [x] 2.3.5 fromJson() メソッド実装
- [x] 2.3.6 equatable/copyWith の実装

### 2.4 PunchCard（パンチカード）モデル
- [x] 2.4.1 PunchCardSlot ネストクラス定義（badgeId, badgeType, rank）
- [x] 2.4.2 PunchCard クラス定義（フィールド：weekStartDate, slots, filledCount）
- [x] 2.4.3 toJson() メソッド実装
- [x] 2.4.4 fromJson() メソッド実装
- [x] 2.4.5 equatable/copyWith の実装

### 2.5 UserProgress（ユーザー進捗）モデル
- [x] 2.5.1 UserProgress クラス定義（フィールド：xp, level, consecutiveDays, totalWorkTime, lastWorkDate）
- [x] 2.5.2 toJson() メソッド実装
- [x] 2.5.3 fromJson() メソッド実装
- [x] 2.5.4 equatable/copyWith の実装

---

## Phase 3: ビジネスロジック実装（Controllers）

### 3.1 XPCalculator（XP計算機）
- [x] 3.1.1 XPCalculator クラス定義
- [x] 3.1.2 calculateBaseXp(duration: int) → int メソッド実装
- [x] 3.1.3 calculateNextLevelXp(level: int) → int メソッド実装（計算式：level^1.5 * 1000）
- [x] 3.1.4 getCurrentLevel(totalXp: int) → int メソッド実装
- [x] 3.1.5 ユニットテスト作成

### 3.2 BadgeManager（バッジ管理機）
- [x] 3.2.1 BadgeManager クラス定義
- [x] 3.2.2 ボーナスXP配列定数定義：[200, 400, 600, 800, 1000, 1500, 2000, 2500, 3000, 4000, 5000, 6000, 7000, 8500, 10000]
- [x] 3.2.3 checkDailyWorker() メソッド実装
- [x] 3.2.4 checkLongTime(duration: int) メソッド実装（30分/60分/120分/240分判定）
- [x] 3.2.5 checkStreak(consecutiveDays: int) メソッド実装（3/5/7/10/14/21/28/35…判定）
- [x] 3.2.6 checkMultiTask(categoryCount: int) メソッド実装（2/3/4/5種類判定）
- [x] 3.2.7 checkMarathon(totalDailyTime: int) メソッド実装（120分/240分/480分/600分判定）
- [x] 3.2.8 checkNighter() メソッド実装（20:00～0:00判定）
- [x] 3.2.9 checkMornings() メソッド実装（5:00～9:00判定）
- [x] 3.2.10 checkMilestone(totalWorkTime: int) メソッド実装（50h単位判定）
- [x] 3.2.11 evaluateAllBadges(workRecord, userProgress, existingBadges) → List<Badge> メソッド実装
- [x] 3.2.12 ユニットテスト作成（全8種類のバッジ判定ロジック）

### 3.3 PunchCardManager（パンチカード管理機）
- [x] 3.3.1 PunchCardManager クラス定義（リセット日時：月曜日 00:00 UTC+9）
- [x] 3.3.2 getCurrentWeekCard(punchCard) → PunchCard メソッド実装
- [x] 3.3.3 needsReset(punchCard) → bool メソッド実装
- [x] 3.3.4 resetPunchCard() → PunchCard メソッド実装
- [x] 3.3.5 addBadgeToCard(punchCard, badge) → {success: bool, slotIndex: int?, bonusXp: int} メソッド実装
- [x] 3.3.6 getWeeklyReset() → DateTime メソッド実装
- [x] 3.3.7 calculateBonusXp(filledCount: int) → int メソッド実装
- [x] 3.3.8 ユニットテスト作成

### 3.4 StorageService（ストレージサービス）
- [x] 3.4.1 StorageService クラス定義
- [x] 3.4.2 init() 初期化メソッド実装
- [x] 3.4.3 saveRecords(records: List<WorkRecord>) → Future<bool> メソッド実装
- [x] 3.4.4 loadRecords() → Future<List<WorkRecord>> メソッド実装
- [x] 3.4.5 saveCategories(categories: List<WorkCategory>) → Future<bool> メソッド実装
- [x] 3.4.6 loadCategories() → Future<List<WorkCategory>> メソッド実装
- [x] 3.4.7 saveProgress(progress: UserProgress) → Future<bool> メソッド実装
- [x] 3.4.8 loadProgress() → Future<UserProgress?> メソッド実装
- [x] 3.4.9 saveBadges(badges: List<Badge>) → Future<bool> メソッド実装
- [x] 3.4.10 loadBadges() → Future<List<Badge>> メソッド実装
- [x] 3.4.11 savePunchCard(punchCard: PunchCard) → Future<bool> メソッド実装
- [x] 3.4.12 loadPunchCard() → Future<PunchCard?> メソッド実装
- [x] 3.4.13 clearAllData() → Future<bool> メソッド実装 + getStoredDataInfo() ユーティリティ + ユニットテスト作成（50+テスト、全て成功）

### 3.5 TimerController（タイマーコントローラ）
- [x] 3.5.1 TimerController クラス定義
- [x] 3.5.2 startTimer() メソッド実装
- [x] 3.5.3 stopTimer() メソッド実装
- [x] 3.5.4 resetTimer() メソッド実装
- [x] 3.5.5 getDuration() → Duration メソッド実装
- [x] 3.5.6 秒単位の更新ストリーム実装 + ユニットテスト作成（20テスト、全て成功）

---

## Phase 4: 状態管理（Riverpod）設定

### 4.1 Provider 定義
- [x] 4.1.1 `lib/providers/storage_provider.dart` 作成
  - [x] storageService プロバイダ定義
- [x] 4.1.2 `lib/providers/work_record_provider.dart` 作成
  - [x] workRecords（List<WorkRecord>） プロバイダ定義
  - [x] addWorkRecord() 関数実装
  - [x] updateWorkRecord() 関数実装
  - [x] deleteWorkRecord() 関数実装
- [x] 4.1.3 `lib/providers/category_provider.dart` 作成
  - [x] categories（List<WorkCategory>） プロバイダ定義
  - [x] addCategory() 関数実装
  - [x] deleteCategory() 関数実装
- [x] 4.1.4 `lib/providers/user_progress_provider.dart` 作成
  - [x] userProgress プロバイダ定義
  - [x] updateProgress() 関数実装
- [x] 4.1.5 `lib/providers/badge_provider.dart` 作成
  - [x] badges（List<Badge>） プロバイダ定義
  - [x] allBadges プロバイダ定義
  - [x] addBadge() 関数実装
- [x] 4.1.6 `lib/providers/punch_card_provider.dart` 作成
  - [x] punchCard プロバイダ定義
  - [x] currentWeekPunchCard プロバイダ定義
  - [x] resetPunchCardIfNeeded() 関数実装
- [x] 4.1.7 `lib/providers/timer_provider.dart` 作成
  - [x] timer プロバイダ定義
  - [x] timerDuration プロバイダ定義
  - [x] startTimer() 関数実装
  - [x] stopTimer() 関数実装

### 4.2 Provider テスト作成
- [x] 4.2.1 storageProvider テストの作成と実行
- [x] 4.2.2 workRecordProvider テストの作成と実行
- [x] 4.2.3 categoryProvider テストの作成と実行
- [x] 4.2.4 userProgressProvider テストの作成と実行
- [x] 4.2.5 badgeProvider テストの作成と実行
- [x] 4.2.6 punchCardProvider テストの作成と実行
- [x] 4.2.7 timerProvider テストの作成と実行

### 4.3 build_runner の実行
- [x] 4.3.1 `flutter pub run build_runner build` コマンド実行（手動定義プロバイダのため不要と判断）
- [x] 4.3.2 生成ファイルの確認（*.g.dartファイルは生成不要）
- [x] 4.3.3 Providersの最終チェック(テスト実行など)

---

## Phase 5: UI実装（Screens）

### 5.1 S1: ホーム画面（作業計測）
- [x] 5.1.1 HomeScreen ウィジェット定義
- [x] 5.1.2 XP・レベル表示部分実装
- [x] 5.1.3 作業内容ドロップダウン実装
- [x] 5.1.4 経過時間表示実装（MM:SS形式）
- [x] 5.1.5 開始/停止ボタン実装
- [x] 5.1.6 ナビゲーションタブ実装（S2, S3, S5へのルーティング）※構造のみ、ナビゲーションロジックは各画面実装後に追加
- [x] 5.1.7 テスト実施（TC-03: 計測開始、TC-04: 計測停止）- 24テスト成功

### 5.2 S1.5: 作業結果確認画面
- [x] 5.2.1 ResultScreen ウィジェット定義
- [x] 5.2.2 完了アイコン・メッセージ表示実装
- [x] 5.2.3 作業内容・作業時間表示実装
- [x] 5.2.4 XP内訳表示実装（基本XP、ボーナスXP、合計XP）
- [x] 5.2.5 バッジ獲得表示実装（取得時のみ）
- [x] 5.2.6 パンチカードスロット埋め情報表示
- [x] 5.2.7 修正ボタン実装（S4へ遷移）
- [x] 5.2.8 保存ボタン実装（S1に戻る + データ保存）
- [x] 5.2.9 テスト実施（TC-05: XP獲得確認）

### 5.3 S2: 作業内容管理画面
- [x] 5.3.1 CategoryScreen ウィジェット定義
- [x] 5.3.2 登録済みカテゴリリスト表示実装
- [x] 5.3.3 各カテゴリの削除ボタン実装
- [x] 5.3.4 テキスト入力欄実装
- [x] 5.3.5 追加ボタン実装
- [x] 5.3.6 テスト実施（TC-02: 作業内容の追加）

### 5.4 S3: 作業履歴画面
- [x] 5.4.1 HistoryScreen ウィジェット定義
- [x] 5.4.2 月選択ボタン実装（前月・次月）
- [x] 5.4.3 カレンダー表示実装（table_calendar パッケージ利用）
- [x] 5.4.4 選択日の作業記録リスト表示
- [x] 5.4.5 選択日の合計時間・XP表示
- [x] 5.4.6 記録選択時 S4 へのルーティング実装
- [x] 5.4.7 テスト実施（TC-10: 作業履歴の表示）

### 5.5 S4: 作業記録編集画面
- [x] 5.5.1 EditRecordScreen ウィジェット定義
- [x] 5.5.2 作業内容ドロップダウン実装
- [x] 5.5.3 開始時刻・終了時刻入力実装（TimePickerによる時刻選択）
- [x] 5.5.4 備考入力欄実装
- [x] 5.5.5 キャンセルボタン実装（前の画面に戻る）
- [x] 5.5.6 保存ボタン実装（データ更新 + 前の画面に戻る）
- [x] 5.5.7 削除ボタン実装（確認ダイアログ + 削除実行）
- [x] 5.5.8 テスト実施（TC-07: 作業記録の修正）- 13テスト成功

### 5.6 S5: 進捗確認画面
- [x] 5.6.1 ProgressScreen ウィジェット定義
- [x] 5.6.2 現在のレベル表示実装
- [x] 5.6.3 XP バー実装（次レベルまでの進捗可視化）
- [x] 5.6.4 次レベルまでのXP距離表示
- [x] 5.6.5 統計情報セクション実装
  - [x] 5.6.5a 総作業時間表示
  - [x] 5.6.5b 連続作業日数表示
  - [x] 5.6.5c 今月の作業時間表示
  - [x] 5.6.5d カテゴリ別作業時間表示
- [x] 5.6.6 バッジ統計セクション実装（種類別・ランク別の枚数）
- [x] 5.6.7 パンチカード表示ボタン実装（S5.5へのルーティング）
- [x] 5.6.8 テスト実施（TC-09: 進捗情報の表示）- 14テスト成功

### 5.7 S5.5: パンチカード画面
- [x] 5.7.1 PunchCardScreen ウィジェット定義
- [x] 5.7.2 「今週のパンチカード」ヘッダー実装
- [x] 5.7.3 15個のスロット表示実装（グリッド形式）
- [x] 5.7.4 埋まっているスロット：バッジ画像・ランク表示（Material Icons使用）
- [x] 5.7.5 空いているスロット：獲得XP表示
- [x] 5.7.6 バッジラベル追加（アイコン下にバッジ名表示）
- [x] 5.7.7 バッジタップ機能実装（詳細ダイアログ表示）
- [x] 5.7.8 開発用ダミーバッジ生成機能（デバッグモード専用）
- [x] 5.7.9 ResultScreenへのパンチカード統合（ミニグリッド表示）
- [x] 5.7.10 テスト実施（TC-10: パンチカード画面表示）- 12テスト成功
- [-] 5.7.11 前週・過去バッジ表示タブ実装（オプション）

### 5.8 ナビゲーション統合
- [x] 5.8.1 画面遷移ロジック統一
- [x] 5.8.2 BottomNavigationBar 実装
- [x] 5.8.3 Stack/Navigator パターンの統一

---

## Phase 6: テスト実施

### 6.1 ユニットテスト
- [ ] 6.1.1 XPCalculator テスト完成確認
- [ ] 6.1.2 BadgeManager テスト完成確認
- [ ] 6.1.3 PunchCardManager テスト完成確認
- [ ] 6.1.4 `flutter test` 全テスト実行

### 6.2 ウィジェットテスト
- [ ] 6.2.1 HomeScreen ウィジェットテスト
- [ ] 6.2.2 ResultScreen ウィジェットテスト
- [ ] 6.2.3 CategoryScreen ウィジェットテスト
- [ ] 6.2.4 HistoryScreen ウィジェットテスト

### 6.3 統合テスト（手動）
- [ ] 6.3.1 TC-01: アプリの起動
- [ ] 6.3.2 TC-02: 作業内容の追加
- [ ] 6.3.3 TC-03: 作業時間の計測開始
- [ ] 6.3.4 TC-04: 作業時間の計測停止
- [ ] 6.3.5 TC-05: XPの獲得確認
- [ ] 6.3.6 TC-06: 作業記録の保存
- [ ] 6.3.7 TC-07: 作業記録の修正
- [ ] 6.3.8 TC-08: 作業履歴の表示
- [ ] 6.3.9 TC-09: 進捗情報の表示
- [ ] 6.3.10 TC-10: データ保持確認（アプリ再起動後もデータが残っている）

### 6.4 バッジシステムテスト
- [ ] 6.4.1 デイリーワーカーバッジ獲得テスト
- [ ] 6.4.2 ロングタイムバッジ（複数ランク）獲得テスト
- [ ] 6.4.3 ストリークバッジ獲得テスト
- [ ] 6.4.4 マルチタスクバッジ獲得テスト
- [ ] 6.4.5 マラソンバッジ獲得テスト
- [ ] 6.4.6 ナイターバッジ獲得テスト
- [ ] 6.4.7 モーニングバッジ獲得テスト
- [ ] 6.4.8 マイルストーンバッジ獲得テスト
- [ ] 6.4.9 同日重複獲得時の処理テスト

### 6.5 パンチカード機能テスト
- [ ] 6.5.1 パンチカードスロット追加テスト
- [ ] 6.5.2 パンチカードボーナスXP計算テスト
- [ ] 6.5.3 パンチカード満員時の処理テスト
- [ ] 6.5.4 月曜日 00:00 リセット処理テスト

### 6.6 パフォーマンステスト
- [ ] 6.6.1 大量の作業記録データの読み込み速度確認
- [ ] 6.6.2 バッジ判定エンジンの実行時間確認
- [ ] 6.6.3 UI フレームレート確認

---

## Phase 7: 最終調整と品質確認

### 7.1 コード品質
- [ ] 7.1.1 `flutter analyze` 実行（警告・エラー確認）
- [ ] 7.1.2 `flutter format` 実行（コードフォーマット統一）
- [ ] 7.1.3 未使用の import 削除
- [ ] 7.1.4 コメント・ドキュメント確認

### 7.2 ビルド確認
- [ ] 7.2.1 `flutter build apk` でビルド成功確認
- [ ] 7.2.2 実機でのインストール・動作確認
- [ ] 7.2.3 エラーログ確認

### 7.3 ドキュメント更新
- [ ] 7.3.1 README.md を実装状況に合わせて更新
- [ ] 7.3.2 今後の拡張機能について記載
- [ ] 7.3.3 已知の問題や制限事項を記載

### 7.4 Git 管理
- [ ] 7.4.1 最終コミット（実装完了）

---

## 統計情報

- **総タスク数：** 約140+タスク
- **Phase 別タスク数：**
  - Phase 1: 15タスク
  - Phase 2: 27タスク
  - Phase 3: 48タスク
  - Phase 4: 28タスク
  - Phase 5: 60+タスク
  - Phase 6: 30+タスク
  - Phase 7: 9タスク

---

**最終更新：** 2026年1月27日
