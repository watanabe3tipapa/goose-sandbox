# goose-sandbox

**試して、確かめるための実験場。**

Goose をはじめとする実験プロジェクトを、プロジェクトごとの独立したディレクトリで管理する sandbox リポジトリです。完成度よりも、動く形にして検証することを優先しています。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![GitHub Pages](https://img.shields.io/badge/GitHub%20Pages-site-00e5a8.svg)](https://watanabe3tipapa.github.io/goose-sandbox/)

## ブランチ構成

| ブランチ | 役割 | GitHub Pages |
|---|---|---|
| `main` | 静的サイト・ダッシュボードの公開用。Goose 実装（`PipelineViz/src/`）と生成スナップショットを同梱 | 公開する |
| `goose` | Goose 実装・メトリクス生成・データフロー検証の開発用。ダッシュボードは含みません | 公開しない |

Goose ソースは `main` にも同梱し、`scripts/build.sh` でローカルに再生成し、検証します。ダッシュボードの REAL MODE は、そのソースで生成した `PipelineViz/viewer/data/goose-metrics.json` の静的スナップショットを表示します。GitHub Pages は Goose ランタイムをライブ実行しません。

---

## プロジェクト一覧

| # | プロジェクト | 状態 | 入口 |
|---|---|---|---|
| 01 | [Pipeline Viz](PipelineViz/) | Active | [LP](PipelineViz/) / [Dashboard](PipelineViz/viewer/) / [README](PipelineViz/README.md) |
| 02 | [Goose サンプル探訪](GooseSamples/) | Active | [LP](GooseSamples/) / [探訪ビュー](GooseSamples/explorer/) / [README](GooseSamples/README.md) |
| 03 | [Process Sentinel](ProcessSentinel/) | Active | [LP](ProcessSentinel/) / [Viewer](ProcessSentinel/viewer/) / [README](ProcessSentinel/README.md) |
| 04 | [Mobile Safety Kit](MobileSafetyKit/) | Active | [LP](MobileSafetyKit/) / [Dashboard](MobileSafetyKit/viewer/) / [README](MobileSafetyKit/README.md) |
| 05 | [Bootprint](Bootprint/) | Active | [LP](Bootprint/) / [Viewer](Bootprint/viewer/) / [README](Bootprint/README.md) |
| 06 | [Goose Editor](GooseEditor/) | Active | [LP](GooseEditor/) / [Editor](GooseEditor/editor/) / [README](GooseEditor/README.md) |
| 07 | [Gander](Gander/) | Active | [LP](Gander/) / [Atlas](Gander/atlas/) / [KeyLint Lab](Gander/atlas/lab.html) / [Goose](Gander/goose/) / [README](Gander/README.md) |

### Pipeline Viz

同梱した Goose 実装で生成したメトリクスと oh-my-mermaid の Perspective 構造を接合し、データ処理パイプラインの「流れ」と「健康状態」を可視化する静的プロトタイプです。

> **既定の `goose-etl` は REAL MODE、`etl-main` / `etl-reporting` はデモモードです。** REAL MODE が表示するのは、同梱の `PipelineViz/src/` を Goose v2026.6 で実行して生成した `viewer/data/goose-metrics.json` です。ソースはこのブランチから再生成しますが、公開サイトは Goose ランタイムへライブ接続しません。

- LP: [https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/)
- Dashboard: [https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/viewer/](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/viewer/)
- Goose 言語ガイド: [PipelineViz/goose_language_guide.html](PipelineViz/goose_language_guide.html)
- Google Colab: [PipelineViz/colab/goose-etl.ipynb](PipelineViz/colab/goose-etl.ipynb)
- 実装提案資料: [PipelineViz/pipeline_viz_proposal.html](PipelineViz/pipeline_viz_proposal.html)
- 実装状況: 下記「実装状態」を参照

### Goose サンプル探訪

Goose 公式サンプル 31 本を、カテゴリ・難易度・必要な環境で辿り、解説とソースコードを 1 画面で読む静的サイトです。

- LP: [https://watanabe3tipapa.github.io/goose-sandbox/GooseSamples/](https://watanabe3tipapa.github.io/goose-sandbox/GooseSamples/)
- 探訪ビュー: [https://watanabe3tipapa.github.io/goose-sandbox/GooseSamples/explorer/](https://watanabe3tipapa.github.io/goose-sandbox/GooseSamples/explorer/)
- 収録: `aardappel/goose` @ `64d62fc`（Apache-2.0、無改変）

### Process Sentinel

Mac のプロセスを親子ツリーとして表示し、署名・CPU・メモリ・ネットワーク接続・前回スナップショットとの差分から不審な動きを読む静的ビューアです。

- LP: [https://watanabe3tipapa.github.io/goose-sandbox/ProcessSentinel/](https://watanabe3tipapa.github.io/goose-sandbox/ProcessSentinel/)
- Viewer: [https://watanabe3tipapa.github.io/goose-sandbox/ProcessSentinel/viewer/](https://watanabe3tipapa.github.io/goose-sandbox/ProcessSentinel/viewer/)
- 収集: `tools/collect_processes.py`（`ps` / `codesign` / `lsof`、macOS のみ）

### Mobile Safety Kit

スマホの OS・通信・権限・追跡防止をブラウザ標準 API だけで診断し、Device → Network → Privacy → Risk Judge のパイプラインとして表示する静的ダッシュボードです。

- LP: [https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/](https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/)
- Dashboard: [https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/viewer/](https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/viewer/)
- デモ表示: [https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/viewer/?demo=1](https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/viewer/?demo=1)
- 判定: `viewer/lib/scanner.js`（8 チェック / 重み付きスコア / Unknown は除外）

### Bootprint

macOS の launchd ジョブを 4 つの配置レーンとベンダーで読み、トリガー・署名・前回差分・24 時間スケジュールを可視化する静的ビューアです。起動時に何が動くのかを「読む順番」として組み立てます。

- LP: [https://watanabe3tipapa.github.io/goose-sandbox/Bootprint/](https://watanabe3tipapa.github.io/goose-sandbox/Bootprint/)
- Viewer: [https://watanabe3tipapa.github.io/goose-sandbox/Bootprint/viewer/](https://watanabe3tipapa.github.io/goose-sandbox/Bootprint/viewer/)
- 提案資料: [Bootprint/bootprint_proposal.html](Bootprint/bootprint_proposal.html)
- 収集: `tools/collect_launch_jobs.py`（`plutil` / `launchctl` / `codesign`、macOS のみ）

### Goose Editor

リッチテキストと Markdown を往復しながら、文章を端末内に保存するローカルファーストの軽量エディタです。Rich ⇄ Source を双方向同期し、検索置換・5 種類の書き出し・PWA オフライン起動に対応します。

- LP: [https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/](https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/)
- Editor: [https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/editor/](https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/editor/)
- モデル: `editor/lib/model.js`（パース / シリアライズ / エクスポート、20 テスト）
- 版: v0.1.0（タグ `goose-editor-v0.1.0`）
- Goose mdcheck: 書き出し（Markdown / Quarto / MDV）を検査するオフライン Goose ツール（`tools/mdcheck.goose`）
- 保存: `localStorage` のみ。Service Worker はアプリシェルのみをキャッシュ

### Gander

7 つの実験展示を、問い・パイプライン・7 つの仕組みで横断して読むアトラスです。07 自身は秘密検出の 7 段階を試す KeyLint Lab を内包し、Goose 言語の特色をコードとデータスタックモデルで読むコーナーも併設します。

- LP: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/](https://watanabe3tipapa.github.io/goose-sandbox/Gander/)
- Atlas: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/](https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/)
- KeyLint Lab: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/lab.html](https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/lab.html)
- Goose 言語コーナー: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/goose/](https://watanabe3tipapa.github.io/goose-sandbox/Gander/goose/)
- データ: `data/exhibits.json` / `data/mechanisms.json` / `data/lab-samples.json` / `data/goose-features.json`
- ロジック: `lib/atlas.js` / `lib/lab.js` / `lib/goose.js`（Node テスト付き）

## 実装状態

### Pipeline Viz

| 機能 | `main` | `goose` | 備考 |
|---|---|---|---|
| ダッシュボード UI | 実装済み | 対象外 | `main` で管理 |
| サンプル JSON / クライアント側シミュレーション | 実装済み | 対象外 | `viewer/data/*.json` |
| Goose ETL（Extract → Transform → Load） | 実装済み（同梱） | 実装済み | `PipelineViz/src/` |
| `StepMetrics` / `PipelineSnapshot` | 実装済み（同梱） | 実装済み | `PipelineViz/src/metrics.goose` |
| `metrics.json` の生成 | 検証済み（`scripts/build.sh` で再生成可） | 検証済み | Goose v2026.6 で実行 |
| スキーマ検証 | 実装済み（閲覧時） | 実装済み（生成後） | `data-source.js` / `verify.sh` |
| ダッシュボードの REAL MODE 表示 | 実装済み（静的スナップショット） | 対象外 | `source: "goose"` で判定 |
| oh-my-mermaid CLI 連携 | 手書き `.omm/`（CLI 検証済み） | 検証済み | `omm list/status/validate/view` を実地確認 |

「実装済み」はコードが存在することを、「検証済み」は実際に実行して確認したことを指します。`main` の REAL MODE は同梱ソースで生成した JSON の静的スナップショットで、ライブ接続ではありません。スナップショットを更新するには、Goose コンパイラを用意して `scripts/build.sh PipelineViz/viewer/data/goose-metrics.json` を実行し、結果を検証したうえで差し替えます。

## リポジトリ構成

```text
goose-sandbox/
├── index.html                    # Sandbox ホーム（プロジェクト一覧）
├── README.md                     # このファイル
├── PipelineViz/                  # プロジェクト 01
│   ├── index.html                # プロジェクト LP
│   ├── viewer/                   # ダッシュボード
│   │   └── data/                 # サンプル JSON と Goose 生成スナップショット
│   ├── src/                      # Goose ETL 実装（main/pipeline/metrics.goose）
│   ├── assets/                   # ドキュメント共通スタイル
│   ├── .omm/                     # oh-my-mermaid の Perspective 定義
│   ├── goose_language_guide.html
│   ├── pipeline_viz_proposal.html
│   └── README.md
├── GooseSamples/                 # プロジェクト 02
│   ├── index.html                # プロジェクト LP
│   ├── explorer/                 # 探訪ビュー
│   │   └── data/                 # samples.json とソース 31 本（Apache-2.0）
│   └── README.md
├── ProcessSentinel/              # プロジェクト 03
│   ├── index.html                # プロジェクト LP
│   ├── viewer/                   # プロセスツリービューア
│   │   ├── data/                 # デモスナップショットとベースライン
│   │   └── lib/                  # 分類・差分・レイアウト
│   ├── tools/                    # macOS コレクタ
│   └── README.md
├── MobileSafetyKit/              # プロジェクト 04
│   ├── index.html                # プロジェクト LP
│   ├── viewer/                   # セキュリティ診断ダッシュボード
│   │   ├── lib/                  # 判定・スコア・差分
│   │   └── data/                 # 合成デモレポート
│   ├── tools/                    # デモレポート生成
│   ├── .omm/                     # oh-my-mermaid の Perspective 定義
│   └── README.md
├── Bootprint/                    # プロジェクト 05
│   ├── index.html                # プロジェクト LP
│   ├── bootprint_proposal.html   # 提案資料
│   ├── viewer/                   # 永続化マップ / インスペクタ / 24h リボン
│   │   ├── data/                 # デモスナップショットとベースライン
│   │   └── lib/                  # 検証・分類・差分・スケジュール
│   ├── tools/                    # launchd コレクタ
│   └── README.md
├── GooseEditor/                  # プロジェクト 06
│   ├── index.html                # プロジェクト LP
│   ├── assets/                   # LP 用スクリーンショット
│   ├── editor/                   # エディタ本体（PWA）
│   │   ├── lib/                  # Markdown モデルとテスト
│   │   ├── manifest.json
│   │   └── sw.js
│   ├── tools/                    # Goose 製オフライン検査 mdcheck
│   └── README.md
├── Gander/                       # プロジェクト 07
│   ├── index.html                # プロジェクト LP
│   ├── atlas/                    # 展示・仕組みの一覧と詳細、KeyLint Lab
│   ├── goose/                    # Goose 言語コーナー
│   ├── data/                     # 展示・仕組み・Lab サンプル・言語特色
│   ├── lib/                      # 検索・判定・データスタックモデルとテスト
│   └── README.md
├── scripts/                      # Goose ビルド・スナップショット検証
├── .github/
│   └── workflows/
│       └── pages.yml             # GitHub Pages デプロイ
├── .gitignore
├── .nojekyll
└── LICENSE
```

## GitHub Pages

`.github/workflows/pages.yml` が `main` ブランチへの push でリポジトリ全体を GitHub Pages にデプロイします。Sandbox ホームをルートに置き、各プロジェクトはサブディレクトリで公開します。

- Sandbox ホーム: [https://watanabe3tipapa.github.io/goose-sandbox/](https://watanabe3tipapa.github.io/goose-sandbox/)
- Pipeline Viz: [https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/)
- Goose サンプル探訪: [https://watanabe3tipapa.github.io/goose-sandbox/GooseSamples/](https://watanabe3tipapa.github.io/goose-sandbox/GooseSamples/)
- Process Sentinel: [https://watanabe3tipapa.github.io/goose-sandbox/ProcessSentinel/](https://watanabe3tipapa.github.io/goose-sandbox/ProcessSentinel/)
- Mobile Safety Kit: [https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/](https://watanabe3tipapa.github.io/goose-sandbox/MobileSafetyKit/)
- Bootprint: [https://watanabe3tipapa.github.io/goose-sandbox/Bootprint/](https://watanabe3tipapa.github.io/goose-sandbox/Bootprint/)
- Goose Editor: [https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/](https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/)
- Goose Editor 本体: [https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/editor/](https://watanabe3tipapa.github.io/goose-sandbox/GooseEditor/editor/)
- Gander: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/](https://watanabe3tipapa.github.io/goose-sandbox/Gander/)
- Gander Atlas: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/](https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/)
- KeyLint Lab: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/lab.html](https://watanabe3tipapa.github.io/goose-sandbox/Gander/atlas/lab.html)
- Goose 言語コーナー: [https://watanabe3tipapa.github.io/goose-sandbox/Gander/goose/](https://watanabe3tipapa.github.io/goose-sandbox/Gander/goose/)

初回のみ、リポジトリの **Settings → Pages → Build and deployment → Source** を **GitHub Actions** に設定してください。

## ローカル確認

```sh
git clone https://github.com/watanabe3tipapa/goose-sandbox.git
cd goose-sandbox
python3 -m http.server 8000
```

- Sandbox ホーム: `http://localhost:8000/`
- Pipeline Viz: `http://localhost:8000/PipelineViz/`
- Dashboard: `http://localhost:8000/PipelineViz/viewer/`
- Goose サンプル探訪: `http://localhost:8000/GooseSamples/`
- 探訪ビュー: `http://localhost:8000/GooseSamples/explorer/`
- Process Sentinel: `http://localhost:8000/ProcessSentinel/`
- Process Viewer: `http://localhost:8000/ProcessSentinel/viewer/`
- Mobile Safety Kit: `http://localhost:8000/MobileSafetyKit/`
- Safety Dashboard: `http://localhost:8000/MobileSafetyKit/viewer/`
- Bootprint: `http://localhost:8000/Bootprint/`
- Bootprint Viewer: `http://localhost:8000/Bootprint/viewer/`
- Goose Editor: `http://localhost:8000/GooseEditor/`
- Goose Editor 本体: `http://localhost:8000/GooseEditor/editor/`
- Gander: `http://localhost:8000/Gander/`
- Gander Atlas: `http://localhost:8000/Gander/atlas/`
- KeyLint Lab: `http://localhost:8000/Gander/atlas/lab.html`
- Goose 言語コーナー: `http://localhost:8000/Gander/goose/`

## 新しいプロジェクトを追加する

1. リポジトリ直下に `NewProject/` を作成する
2. `NewProject/index.html` を入口にする（相対パスで完結させる）
3. ルート `index.html` の Projects にカードを追加する
4. この README のプロジェクト一覧と構成を更新する

静的な HTML / CSS / JavaScript で完結するプロジェクトは、追加のビルド設定なしでそのまま GitHub Pages へ公開します。

## ライセンス

MIT ライセンス — 詳細は [LICENSE](LICENSE) を参照してください。
