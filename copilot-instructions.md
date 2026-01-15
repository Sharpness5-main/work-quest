# Work Quest - Copilot 指示書

**作成日：** 2026年1月11日

---

## 1. はじめに

このドキュメントは、GitHub Copilotが Work Quest Flutter アプリケーションのコード生成を行う際に参照する指示書です。

新しい機能を実装する際はここで示す技術選定・設計方針・モジュール構成を前提にしてください。
また、既存コードの修正やリファクタリングを行う場合も、ここで示すコーディング規約・命名規則・コメント方針に従ってください。
この指示書のみでは判断できない場合は、project-summary.md や design-specification.md も参照してください。
不確かな点がある場合は、リポジトリのファイルを探索し、ユーザーに「こういうことですか?」と確認をするようにしてください。
なお、この指示書はユーザーによって随時更新される可能性があります。最新の内容を常に参照してください。

**Copilotからの返答は常に日本語で行ってください。**

---

## 2. プロジェクト概要

### 2.1 アプリ情報
- **アプリ名：** Work Quest
- **対象プラットフォーム：** Android
- **フレームワーク：** Flutter
- **最小SDK バージョン：** 21以上（推奨）
- **状態管理：** Riverpod
- **永続化：** SharedPreferences（JSON形式）

### 2.2 アプリの目的
勉強・作業時間を簡単に記録・可視化し、XP・レベルなどのゲーミフィケーションにより継続利用を促進する。

### 2.3 想定ユーザー
大学生、学習者、個人開発者

---

## 3. 技術スタック

### フレームワーク・ライブラリ
```yaml
flutter: 最新LTS版
riverpod: 最新安定版
shared_preferences: 最新安定版
intl: 最新安定版
```

### アーキテクチャレイヤー
1. **UI Layer**: 7つの画面（S1～S5.5）
2. **Business Logic Layer**: XPCalculator、BadgeManager、PunchCardManager、TimerController
3. **Data Access Layer**: StorageService
4. **Models Layer**: WorkRecord、WorkCategory、UserProgress、Badge、PunchCard

---

## 4. データモデル

### 主要クラス一覧

| クラス | 日本語名 | 主な責務 |
|--------|---------|--------|
| WorkRecord | 作業記録 | 単一の作業セッション情報を管理 |
| WorkCategory | 作業内容 | 作業カテゴリを管理 |
| UserProgress | ユーザー進捗 | XP、レベル、連続日数などを管理 |
| Badge | バッジ | バッジ情報と統計データを保持 |
| PunchCard | パンチカード | 週間バッジ記録と15スロット管理 |
| XPCalculator | XP計算機 | XP計算とレベルアップロジック |
| BadgeManager | バッジ管理機 | 8種類のバッジ獲得判定ロジック |
| PunchCardManager | パンチカード管理機 | スロット管理とリセット処理 |
| StorageService | ストレージサービス | 永続化とデータ読込 |

### バッジシステム

#### バッジ種類（8種類）
1. **DailyWorker（デイリーワーカー）** - その日初めて10分以上作業
2. **LongTime（ロングタイム）** - 30分/60分/120分/240分達成時
3. **Streak（ストリーク）** - 連続3日/5日/7日/10日/14日/21日…達成時
4. **MultiTask（マルチタスク）** - 異なる作業内容を2種類/3種類/4種類/5種類達成時
5. **Marathon（マラソン）** - 1日の合計作業が120分/240分/480分/600分達成時
6. **Nighter（ナイター）** - 最後の作業が20:00～0:00に開始した時
7. **Mornings（モーニング）** - 最初の作業が5:00～9:00に開始した時
8. **Milestone（マイルストーン）** - 累計作業時間が50時間ごと達成時

#### ランク種別
- Bronze（銅）
- Silver（銀）
- Gold（金）
- Platinum（プラチナ）

#### パンチカード仕様
- **最大スロット数：** 15個
- **リセットタイミング：** 毎週月曜日 00:00（UTC+9）
- **スロット埋め時のボーナスXP配列：**
  ```dart
  [200, 400, 600, 800, 1000, 1500, 2000, 2500, 3000, 4000, 5000, 6000, 7000, 8500, 10000]
  ```

### XP・レベルシステム

#### 基本XP計算
```
基本XP = 作業時間（秒）× 1 XP
```

#### レベルアップ計算式
```
次レベルまでの必要XP = Level^1.5 × 1000（四捨五入）
```

---

## 5. 画面構成

### 7つの画面

| 画面ID | 名称 | 主な機能 |
|--------|------|--------|
| S1 | ホーム画面（作業計測） | 作業計測の開始・停止 |
| S1.5 | 作業結果確認画面 | XP・バッジ内訳確認 |
| S2 | 作業内容管理画面 | カテゴリの追加・削除 |
| S3 | 作業履歴画面 | カレンダー形式の履歴閲覧 |
| S4 | 作業記録編集画面 | 既存記録の修正 |
| S5 | 進捗確認画面 | XP・レベル・統計情報表示 |
| S5.5 | パンチカード画面 | 今週のパンチカード表示 |

---

## 6. コーディング規約

### 命名規則

#### クラス名・ファイル名
- クラス名は PascalCase
- ファイル名は snake_case
- 例：`class UserProgress` → `lib/models/user_progress.dart`

#### 変数・メソッド名
- クラス名やメソッド名は必ず英語を使用し、クラス名は PascalCase、メソッドは camelCase
- 例：`calculateXp()`

#### 定数名
- マジックナンバーはなるべく使わず、定数として定義(将来変更する可能性がほぼないものは除く)
- UPPER_SNAKE_CASE
- 例：`const int RESET_DAY_OF_WEEK = 1;`

### null 安全性
- すべての変数に型注釈を付ける
- null 許容型は `Type?` で表記
- フィールド初期化時に null チェックを実施

### コメント
- **自明である処理にはコメントを付けない**
- **理解するうえで必要最低限のコメントのみを記述**
- ビジネスロジック上の重要な判断や計算式には説明を付ける
- 例：
  ```dart
  // 良い例：複雑なロジックには説明をつける
  // 月曜日 0:00 にリセットする。UTC+9 対応
  if (weekday == DateTime.monday && hour == 0) { ... }

  // 悪い例：自明な処理にコメントを付けない
  xp += baseXp; // XP を加算する
  ```

### ファイル構成
```
lib/
├── main.dart
├── models/
│   ├── work_record.dart
│   ├── work_category.dart
│   ├── user_progress.dart
│   ├── badge.dart
│   └── punch_card.dart
├── screens/
│   ├── home_screen.dart
│   ├── result_screen.dart
│   ├── category_screen.dart
│   ├── history_screen.dart
│   ├── edit_record_screen.dart
│   ├── progress_screen.dart
│   └── punch_card_screen.dart
├── controllers/
│   ├── timer_controller.dart
│   ├── record_controller.dart
│   ├── xp_calculator.dart
│   ├── badge_manager.dart
│   ├── punch_card_manager.dart
│   └── storage_service.dart
└── widgets/
    └── (共有ウィジェット)
```

---

## 7. Riverpod 使用ルール

### プロバイダの定義
- 状態管理には Riverpod の provider を使用
- グローバルな状態は `final provider = ...` で定義
- 画面固有の状態は当該 Screen クラス内で定義可能

### パラメータ付きプロバイダ
- 複数の値を扱う場合は `.family` を活用
- キャッシング戦略は設計段階で明示

---

## 8. バッジ獲得ロジック実装時の注意

### 判定エンジン
- `BadgeManager.evaluateAllBadges()` で全8種類を一括判定
- 各バッジ判定メソッドは独立した関数とする

### 同日重複獲得時の処理
- **パンチカード登録：** 同日同一種類バッジは1スロットのみ（ランク昇格時は既存スロット更新）
- **ボーナスXP：** 条件達成ごとに付与（重複可能）
- **統計情報（acquiredCount）：** 全獲得回数を記録

### ランク昇格ロジック
- **昇格対象：** LongTime、MultiTask、Marathon
- **非昇格バッジ：** DailyWorker、Streak、Nighter、Mornings、Milestone
- 同日ランク昇格時はボーナスXP不付与

---

## 9. SharedPreferences データ永続化

### キー名規則
- キー名は snake_case
- 例：`work_records`、`user_progress`、`badges`

### JSON フォーマット
- モデルは `toJson()` / `fromJson()` メソッドを実装
- 複数レコード保存時はリスト形式で JSON 配列化

### データ構造
- 作業記録、ユーザー進捗、バッジ、パンチカードは独立して保存
- アプリ起動時に全データを読込

---

## 10. Copilot との効果的なやり取り方法

### コード生成の依頼
Copilot に対して明確に指示してください：

**良い例：**
```
「BadgeManager の checkLongTime() メソッドを実装してください。
  - 1回の作業時間が 30分/60分/120分/240分に達した場合、
    対応ランク（Bronze/Silver/Gold/Platinum）のバッジを返す。
  - 既に獲得バッジがある場合、ランク比較して高い方を返す。」
```

**避けるべき例：**
```
「BadgeManager を実装して」（詳細不明）
```

### 大きな変更の流れ
1. **計画提案段階：** Copilot が「〇〇を行います」と計画を提示
2. **ユーザー確認：** あなたが計画をレビュー
3. **修正要求時：** 修正内容を指示し、Copilot が修正計画を再提案
4. **実装段階：** 計画承認後、コード生成開始

---

## 11. 特記事項

### 重要な指示

#### 1. 言語設定
**回答は常に日本語で行うこと。** copilotからのメッセージは全て日本語を使用します。ただし、コードや文字列リテラルは英語を使用します。

** いい例：**
```
以下のようなコードを生成します。

```dart
// 作業時間に基づいてXPを計算する
int calculateXp(int durationInSeconds) {
  return durationInSeconds * 1;
}
```

** 悪い例：**
```
以下のようなコードを生成します。

```dart
// 作業時間に基づいてXPを計算する
int 計算XP(int 秒数) {
  return 秒数 * 1;
}
```

#### 2. 計画の提案
大きな変更を加える場合、以下のプロセスを必ず実行してください：
- 変更内容の計画を立てる
- 計画をユーザーに提案する
- ユーザーから修正を求められた場合は、計画を修正して再提案する
- ユーザーが承認した後、実装を開始する

#### 3. Undo 不可能な処理
ファイルの削除、大規模なリファクタリング、ブランチの削除など、取り消しが困難な処理を行う場合は、**必ずユーザーに事前に尋ねてください。**

例：
```
「以下のファイルを削除する予定ですが、よろしいでしょうか？
  - lib/old_feature.dart
  - lib/legacy_controller.dart」
```

#### 4. コメント記述方針
- **自明である処理にはコメントを付けない**
- **ビジネスロジック上の複雑さや判断理由を説明するコメントのみ記述**
- コメント量を最小化し、コード可読性を重視

例：
```dart
// 良い：複雑なロジックを説明
// Streak は昇格なし。21 日達成時と 28 日達成時は
// 別バッジとして記録
if (consecutiveDays == 21 || consecutiveDays == 28) {
  badges.add(...);
}

// 悪い：自明な処理を説明
totalXp += baseXp; // 基本 XP を加算
```

#### 5. ブランチ管理
- すべての新機能・修正は新しいブランチで行う
- ブランチ名は `feature/<Step number>/xxxx` または `bugfix/<Step number>/xxxx` 形式とし、`<Step number>` は `1-1` や `2-1-2` のようにハイフン区切りで記述してください（PRタイトルおよび todo.md のステップ番号と同じ形式）。
例：`feature/2-1-2/badge-system-implementation`
- Copilotはgit checkoutによるブランチ追加、切り替えのみを行い、マージやプルリクエストは行わないでください。
- ブランチ操作を行う際はユーザーに必ず確認をとってください。
- すべての作業ブランチはdevelopブランチから派生させてください。
- Copilotはdevelopブランチに直接コミットしないでください。
- todo.mdの終了したタスクにチェックを入れてからコミット&プッシュしてください。
- 作業完了後は`git commit -m "<msg>"`でコミットして、`git push origin <ブランチ名>`で作業が終わったブランチをプッシュして下さい。
- Copilotは絶対にmainブランチを操作しないでください。(私が明示的に指示した場合を除きます。ほとんどありませんが。)

---

## 12. リファレンス

詳細な仕様については、以下を参照してください：
- [project-summary.md](./docs/project-summary.md) - プロジェクト仕様書
- [design-specification.md](./docs/design-specification.md) - 詳細設計書
- [design-specification-plantuml.md](./docs/design-specification-plantuml.md) - UML図（PlantUML形式）

---

**最終更新：** 2026年1月11日
