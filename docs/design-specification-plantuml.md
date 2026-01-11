# Work Quest - PlantUML形式設計仕様書

**作成日：** 2026年1月6日

本ドキュメントは、design-specification.mdの図をPlantUML形式で記載しています。
Astah Professionalにインポート可能な形式です。

---

## 1. クラス図 (PlantUML)

```plantuml
@startuml
class 作業記録 {
  -ID : String
  -カテゴリ : String
  -作業時間秒 : int
  -タイムスタンプ : DateTime
  -獲得XP : int
  -メモ : String?
  +JSON化() : String
  +JSON復元(String:int) : 作業記録
}

class 作業カテゴリ {
  -ID : String
  -名前 : String
  -作成日時 : DateTime
  +JSON化() : String
  +JSON復元(String:int) : 作業カテゴリ
}

class ユーザー進捗 {
  -XP : int
  -レベル : int
  -連続作業日数 : int
  -総作業時間秒 : int
  -最終作業日 : Date
  +XP加算(int:int) : void
  +レベルアップ() : void
  +ストリーク更新() : void
  +JSON化() : String
  +JSON復元(String:int) : ユーザー進捗
}

class バッジ {
  -ID : String
  -タイプ : バッジ種類
  -ランク : バッジランク
  -獲得日 : DateTime
  -獲得回数 : int
  +同タイプ判定(バッジ:int) : bool
  +ランク比較(バッジランク:int) : int
  +JSON化() : String
  +JSON復元(String:int) : バッジ
}

class パンチカード {
  -週開始日 : DateTime
  -スロット : 
  -埋まり数 : int
  +バッジ追加(バッジ:int) : bool
  +満員確認() : bool
  +スロットボーナスXP取得(int:int) : int
  +リセット() : void
}

class XP計算機 {
  {static} -秒当たりXP : int = 1
  {static} -レベル基本XP : int = 1000
  +基本XP計算(int:int) : int
  +次レベルXP計算(int:int) : int
  +現在レベル取得(int:int) : int
}

class バッジ管理機 {
  {static} -ボーナスXP配列 : 
  +全バッジ判定(作業記録:int) : 
}

class パンチカード管理機 {
  {static} -リセット曜日 : int = 1
  {static} -リセット時刻UTC9 : int = 0
  {static} -最大スロット数 : int = 15
  +今週カード取得() : パンチカード
  +カードにバッジ追加(バッジ:int) : bool
  +週リセット日時取得() : DateTime
  +リセット必要判定() : bool
  +ボーナスXP計算(int:int) : int
}

class ストレージサービス {
  -設定 : SharedPreferences
  +記録保存(作業記録:int) : void
  +記録読込() : 
  +進捗保存(ユーザー進捗:int) : void
  +進捗読込() : ユーザー進捗
  +一括保存(List<バッジ>:int, パンチカード:int) : void
  +一括読込() : 
}

作業記録 --> 作業カテゴリ : 使用 <
ユーザー進捗 --> パンチカード : 保有 <
パンチカード --> バッジ : 含む(0..*個) <
バッジ --> バッジ種類 : 使用 <
バッジ --> バッジランク : 使用 <
バッジ管理機 --> バッジ : 生成 <
パンチカード管理機 --> パンチカード : 管理 <
ストレージサービス --> 作業記録 : 永続化 <
ストレージサービス --> ユーザー進捗 : 永続化 <
ストレージサービス --> バッジ : 永続化 <
ストレージサービス --> パンチカード : 永続化 <
@enduml

```

---

## 2. アクティビティ図 - 作業記録から結果確認までのフロー

```plantuml
@startuml WorkRecordActivity
skinparam activityBackgroundColor #FEFECE
skinparam activityBorderColor #D0D0D0
skinparam arrowColor #595959

start
:ユーザーが作業内容を選択;
:計測を開始;
:ストップウォッチが経過時間を計測;
:ユーザーが計測を停止;
:XP計算\nbaseXP = duration(sec) × 1;
:バッジ判定エンジン実行\n8種類すべてをチェック;

if (バッジ獲得?) then (YES)
  :パンチカードがリセット対象か確認;
  if (リセット必要?) then (YES)
    :パンチカード初期化;
  else (NO)
    :パンチカード取得;
  endif
  :新規バッジをスロットに追加;
  :ボーナスXP計算\nfilledCount → bonusXP;
  :totalXP = baseXP + bonusXP;
else (NO)
  :totalXP = baseXP;
endif

:ユーザープログレス更新\n- XP加算\n- レベルアップ判定\n- 連続日数更新\n- 総作業時間加算;
:作業記録保存 + バッジ統計更新;
:S1.5（結果確認画面）表示\n- XP内訳表示\n- 獲得バッジ表示\n- ボーナスXP表示;

if (ユーザー選択?) then ([修正ボタン])
  :S4（編集画面）に遷移;
else ([保存ボタン])
  :データベース保存確定;
  stop
endif

@enduml
```

---

## 3. アクティビティ図 - バッジ獲得ロジック

```plantuml
@startuml BadgeEvaluationActivity
skinparam activityBackgroundColor #FEFECE
skinparam activityBorderColor #D0D0D0
skinparam arrowColor #595959

start
:作業完了;

:DailyWorkerチェック\nその日10分以上作業済み?;
if (条件達成?) then (YES)
  :Badge:DailyWorker(Bronze)を追加;
else (NO)
endif

:LongTimeチェック\n30分/60分/120分/240分達成?;
if (条件達成?) then (YES)
  :対応ランクを追加/昇格;
else (NO)
endif

:Streakチェック\n連続日数が3/5/7/10/14/21...日達成?;
if (条件達成?) then (YES)
  :対応ランクを追加（昇格なし）;
else (NO)
endif

:MultiTaskチェック\n異なる作業内容が2/3/4/5種類達成?;
if (条件達成?) then (YES)
  :対応ランクを追加/昇格;
else (NO)
endif

:Marathonチェック\n1日合計作業が120分/240分/480分/600分達成?;
if (条件達成?) then (YES)
  :対応ランクを追加/昇格;
else (NO)
endif

:Nighterチェック\n最後の作業が20:00～0:00に開始?;
if (条件達成?) then (YES)
  :Badge:Nighter(Bronze)を追加;
else (NO)
endif

:Morningsチェック\n最初の作業が5:00～9:00に開始 かつ 10分以上?;
if (条件達成?) then (YES)
  :Badge:Mornings(Bronze)を追加;
else (NO)
endif

:Milestoneチェック\n累計作業時間が50h/100h/150h...達成?;
if (条件達成?) then (YES)
  :対応ランクを追加（昇格なし）;
else (NO)
endif

stop
:獲得バッジリスト確定;

@enduml
```

---

## 4. シーケンス図 - 作業記録保存フロー

```plantuml
@startuml WorkRecordSaveSequence
skinparam sequenceMessageAlign center
skinparam actorBackgroundColor #FEFECE
skinparam actorBorderColor #D0D0D0
skinparam sequenceLifeLineBorderColor #D0D0D0
skinparam arrowColor #595959

actor User
participant HomeScreen
participant TimerController
participant XPCalculator
participant BadgeManager
participant StorageService

User -> HomeScreen: 計測開始
HomeScreen -> TimerController: 計測中\n(TickStream)
User -> HomeScreen: 計測停止
HomeScreen -> TimerController: 停止\n(duration)
TimerController -> XPCalculator: XP計算\n(duration)
XPCalculator -> XPCalculator: baseXP計算
XPCalculator --> TimerController: baseXP

TimerController -> BadgeManager: バッジ判定\n(全8種類)
BadgeManager -> BadgeManager: 判定ロジック実行
BadgeManager --> TimerController: 獲得バッジList

TimerController --> HomeScreen: S1.5表示
HomeScreen --> User: 結果確認画面

User -> HomeScreen: 保存
HomeScreen -> StorageService: saveRecord\n(record)
StorageService -> StorageService: 保存\n(JSON)
StorageService --> HomeScreen: 保存成功

HomeScreen --> User: S1に戻る

@enduml
```

---

## 5. シーケンス図 - パンチカード更新フロー

```plantuml
@startuml PunchCardUpdateSequence
skinparam sequenceMessageAlign center
participant TimerController
participant BadgeManager
participant PunchCardManager
participant StorageService
participant UserProgress

TimerController -> BadgeManager: バッジ獲得\n(badge)
BadgeManager -> PunchCardManager: パンチカード操作\nリセット必要?

PunchCardManager -> StorageService: 現在日時確認
StorageService --> PunchCardManager: 日時情報

PunchCardManager -> PunchCardManager: リセット実行\n(新規パンチカード)

PunchCardManager -> PunchCardManager: バッジをスロット\nに追加
PunchCardManager -> StorageService: スロット番号確認
StorageService --> PunchCardManager: スロット情報

PunchCardManager -> UserProgress: ボーナスXP計算\n(filledCount)
UserProgress -> UserProgress: addXp()
UserProgress -> UserProgress: レベル更新
UserProgress --> PunchCardManager: XP反映完了

PunchCardManager --> BadgeManager: bonusXP
BadgeManager --> TimerController: totalXP

TimerController -> StorageService: パンチカード保存\nsavePunchCard()

@enduml
```

---

## 6. シーケンス図 - 履歴表示フロー

```plantuml
@startuml HistoryDisplaySequence
skinparam sequenceMessageAlign center
actor User
participant HistoryScreen
participant StorageService
participant WorkRecord
participant UserProgress

User -> HistoryScreen: 履歴表示
HistoryScreen -> StorageService: 記録読込
StorageService --> HistoryScreen: records

HistoryScreen -> HistoryScreen: 日付フィルタ\n(2026/1/6)
StorageService --> HistoryScreen: filtered records

HistoryScreen -> UserProgress: プログレス取得
UserProgress --> HistoryScreen: progress

HistoryScreen --> User: カレンダー表示\n+ 日別記録表示

User -> HistoryScreen: 日付選択\n(2026/1/6)
HistoryScreen -> HistoryScreen: その日の記録詳細表示

HistoryScreen --> User: 記録リスト表示

@enduml
```

---

## 7. ステートマシン図 - アプリ全体の状態遷移

```plantuml
@startuml
state "LOADING"
state "READY"
state "S1_HOME"
state "S4_EDIT"
state "S3_HISTORY"
state "S2_CATEGORY"
state "S5_PROGRESS"
state "S5_5_PUNCHCARD"
state "S1_5_RESULT"
[*] --> LOADING
LOADING --> READY: [読込完了, (SharedPreferences, UserProgress, 過去記録)]
READY --> S1_HOME: [[計測]]
READY --> S4_EDIT: [[編集]]
READY --> S3_HISTORY: [[履歴]]
READY --> S2_CATEGORY: [[管理]]
READY --> S5_PROGRESS: [[進捗]]
S1_HOME --> READY: [(戻る)]
S4_EDIT --> READY: [(戻る)]
S3_HISTORY --> READY: [(戻る)]
S2_CATEGORY --> READY: [(戻る)]
S5_PROGRESS --> READY: [(戻る)]
S5_PROGRESS --> S5_5_PUNCHCARD: [[パンチカード]]
S5_5_PUNCHCARD --> S5_PROGRESS: [(戻る)]
S1_HOME --> S1_5_RESULT: [[作業終了]]
S1_5_RESULT --> S1_HOME: [(戻る)]
@enduml

```

---

## 8. ステートマシン図 - タイマー詳細状態

```plantuml
@startuml TimerStateMachine
skinparam stateBackgroundColor #FEFECE
skinparam stateBorderColor #D0D0D0
skinparam arrowColor #595959

[*] --> IDLE

IDLE --> RUNNING: [開始]

RUNNING --> STOPPED: [停止]
RUNNING --> IDLE: [リセット]

STOPPED --> IDLE: [リセット]
STOPPED --> S1_5: [結果確認]

S1_5 --> STOPPED: (結果修正)
S1_5 --> IDLE: [保存]

@enduml
```

---

## 9. ステートマシン図 - バッジ獲得状態遷移

```plantuml
@startuml BadgeAcquisitionStateMachine
skinparam stateBackgroundColor #FEFECE
skinparam stateBorderColor #D0D0D0
skinparam arrowColor #595959

[*] --> BADGE_EVALUATION: 新規作業完了

BADGE_EVALUATION --> NO_BADGE: バッジ取得なし
BADGE_EVALUATION --> BADGE_ACQUIRED: バッジ取得あり

NO_BADGE --> S1_5: baseXPのみ付与

BADGE_ACQUIRED --> NEW_BADGE: 新規バッジ
BADGE_ACQUIRED --> BADGE_RANK_UP: ランク更新

NEW_BADGE --> PUNCH_SLOT_CHECK: パンチカード追加判定

PUNCH_SLOT_CHECK --> PUNCH_SLOT_ADDED: 空きスロット有
PUNCH_SLOT_CHECK --> PUNCH_FULL: 空きスロット無

PUNCH_SLOT_ADDED --> BONUS_CALC: ボーナスXP計算
BONUS_CALC --> S1_5: baseXP + bonusXP付与

PUNCH_FULL --> S1_5: baseXP + badgeXP付与

BADGE_RANK_UP --> PUNCH_UPGRADE: パンチカード内のバッジを昇格
PUNCH_UPGRADE --> S1_5: ランク昇格情報表示

S1_5 --> [*]: S1に戻る

@enduml
```

---

## 10. ステートマシン図 - パンチカードリセット

```plantuml
@startuml PunchCardResetStateMachine
skinparam stateBackgroundColor #FEFECE
skinparam stateBorderColor #D0D0D0
skinparam arrowColor #595959

[*] --> RESET_CHECK: 毎日 00:00 (UTC+9)チェック

RESET_CHECK --> IS_MONDAY: 月曜日 (weekday == Monday)?

IS_MONDAY --> RESET: YES

IS_MONDAY --> NO_RESET: NO

RESET --> RESET_EXECUTING: パンチカード初期化\n- weekStartDate 更新\n- slots 全初期化\n- filledCount = 0\n- prevWeekCard 保存

RESET_EXECUTING --> RESET_COMPLETE: リセット完了\n（新週のパンチカード準備完了）

NO_RESET --> NO_RESET: 継続中（次の月曜日まで）

@enduml
```

---

## 11. ステートマシン図 - 連続作業日数（Streak）状態遷移

```plantuml
@startuml StreakStateMachine
skinparam stateBackgroundColor #FEFECE
skinparam stateBorderColor #D0D0D0
skinparam arrowColor #595959

[*] --> NEW_WORK: 新規作業記録

NEW_WORK --> CHECK_DIFF: 前回作業日との差分確認

CHECK_DIFF --> STREAK_CONTINUE: 差分 = 1日
CHECK_DIFF --> STREAK_BROKEN: 差分 > 1日 or = 0日
CHECK_DIFF --> FIRST_WORK: 初回

STREAK_CONTINUE --> STREAK_CONTINUE_STATE: consecutive++\nlastWorkDate更新

STREAK_CONTINUE_STATE --> STREAK_CHECK: Streak条件判定\n(3,5,7,10,14,21日)

STREAK_CHECK --> BADGE_ACQUIRED: YES: バッジ取得
STREAK_CHECK --> STREAK_CONTINUE: NO: 継続

STREAK_BROKEN --> STREAK_BROKEN_STATE: consecutive=1\nlastWorkDate更新

STREAK_BROKEN_STATE --> STREAK_BROKEN_RESET: 連続日数リセット

FIRST_WORK --> FIRST_WORK_STATE: consecutive=1\nlastWorkDate設定

@enduml
```

---

## 12. コンポーネント関係図

```plantuml
@startuml ComponentDependencies
skinparam componentBackgroundColor #FEFECE
skinparam componentBorderColor #D0D0D0
skinparam arrowColor #595959

package "UI Layer" {
  [S1: ホーム画面（作業計測）]
  [S1.5: 作業結果確認画面]
  [S2: 作業内容管理画面]
  [S3: 作業履歴画面]
  [S4: 作業記録編集画面]
  [S5: 進捗確認画面]
  [S5.5: パンチカード画面]
}

package "Business Logic Layer" {
  [XPCalculator]
  [BadgeManager]
  [PunchCardManager]
  [TimerController]
}

package "Data Access Layer" {
  [StorageService]
}

package "Models Layer" {
  [WorkRecord]
  [WorkCategory]
  [UserProgress]
  [Badge]
  [PunchCard]
}

[S1] --> [TimerController]
[S1.5] --> [XPCalculator]
[S1.5] --> [BadgeManager]
[S1.5] --> [PunchCardManager]
[S3] --> [StorageService]
[S4] --> [StorageService]
[S5] --> [StorageService]
[S5.5] --> [PunchCardManager]

[TimerController] --> [StorageService]
[BadgeManager] --> [Badge]
[PunchCardManager] --> [PunchCard]
[StorageService] --> [WorkRecord]
[StorageService] --> [UserProgress]
[StorageService] --> [Badge]
[StorageService] --> [PunchCard]

@enduml
```

---

## 使用方法（Astah Professional）

1. Astah Professionalを起動
2. 各PlantUMLコードをコピー
3. メニュー: `ファイル` → `プラグイン` → `PlantUML Import`（またはプラグイン検索）
4. コードをペーストして `Import`
5. 自動的にダイアグラムが生成されます

**注意：** PlantUMLプラグインがインストールされていない場合は、Astahマーケットプレイスからインストールしてください。

---

**記最後の更新：** 2026年1月6日
