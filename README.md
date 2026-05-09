# Scream!!!

## Xcode プロジェクト設定手順

### 1. 新規プロジェクト作成
- Xcode → New Project → iOS → App
- Product Name: `Scream`
- Bundle ID: `com.yourname.scream`
- Interface: SwiftUI
- Language: Swift

### 2. ファイルをコピー
`Scream/` フォルダ内の .swift ファイルを全てXcodeプロジェクトに追加

### 3. Capabilities 設定（重要）
Xcode → Target → Signing & Capabilities:
- **+ iCloud** を追加
  - ✅ CloudKit にチェック
  - Containers: `iCloud.com.yourname.scream`（自動生成される）
- **+ Microphone** は Info.plist で設定済み

### 4. CloudKit Dashboard 設定
- [CloudKit Console](https://icloud.developer.apple.com/dashboard/) を開く
- アプリのコンテナを選択
- Schema → Record Types → `ScreamScore` を作成
  - `name` (String)
  - `score` (Double)
  - `countryCode` (String)
  - `date` (Date/Time)
- `score` フィールドに **Queryable** インデックスを追加（ソート用）

### 5. App Store Connect 設定
- 価格: ¥120
- カテゴリ: ゲーム / エンターテインメント
- 年齢制限: 4+

### マイク権限 Info.plist
`NSMicrophoneUsageDescription` 設定済み

---

## 説明文

**日本語:**
叫べ！叫べ！叫べ！

あなたの叫び声は世界に届くか？

マイクに向かって全力で叫び、デシベル値を計測。
世界中のプレイヤーとスコアを競え！

🎤 リアルタイムdB計測
🌍 世界ランキング（国旗付き）
🏆 あなたの国のトップを目指せ

叫べ！叫べ！叫べ！

**English:**
Scream! Scream! Scream!

How loud can you scream?

Measure your scream in decibels and compete
with players around the world!

🎤 Real-time dB measurement
🌍 Global leaderboard with country flags
🏆 Represent your country!

Scream! Scream! Scream!
