# Pipeline Viz

**データ処理工程を、生きた設計図に。**

Pipeline Viz は、**Goose によるデータ処理工程の「見える化」**を主題に、実行時メトリクスと **oh-my-mermaid** の Perspective 構造を接合し、データ処理パイプラインの「流れ」と「健康状態」を一枚のダッシュボードで可視化する試作プロジェクトです。静的なアーキテクチャ図を、実行状態を反映するライブ・ビューに変えることを目指しています。

> **既定のパイプライン `goose-etl` は REAL MODE です。** 同梱の `src/`（Goose 実装）を Goose v2026.6 で実行して生成した `viewer/data/goose-metrics.json` を表示し、スナップショットの `source: "goose"` を確認して REAL MODE バッジを出します。`etl-main` / `etl-reporting` はサンプル JSON のデモモードです。生成コードと再生成手順はこのブランチに同梱しています（`scripts/build.sh`）。ただし公開サイトは Goose をライブ実行しません。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](../LICENSE)
[![Version](https://img.shields.io/badge/version-v0.1.0-blue.svg)](https://github.com/watanabe3tipapa/goose-sandbox)
[![Goose](https://img.shields.io/badge/Goose-language-00e5a8.svg)](https://aardappel.github.io/goose/)
[![oh-my-mermaid](https://img.shields.io/badge/oh--my--mermaid-Perspective-00e5a8.svg)](https://github.com/oh-my-mermaid/oh-my-mermaid)
[![GitHub Pages](https://img.shields.io/badge/GitHub%20Pages-site-00e5a8.svg)](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/)
[![GitHub issues](https://img.shields.io/github/issues/watanabe3tipapa/goose-sandbox.svg)](https://github.com/watanabe3tipapa/goose-sandbox/issues)

---

## 概要

パイプラインは、ステップが増えるほど「いま何が起きているか」を把握するコストが急増します。ログを追い、メトリクスを別画面で確認し、構成図と突き合わせる——この分断を減らすために、Pipeline Viz は **構造（ダイアグラム）と状態（メトリクス）を同じ枠組みで扱います**。

`goose-sandbox` リポジトリ内の `PipelineViz/` に配置した、Goose と oh-my-mermaid を組み合わせたダッシュボードの **静的プロトタイプ** です。バックエンドを持たず、ブラウザだけで動作します。ビューアは `meta.yaml` と JSON スナップショットを差し替えることで任意のパイプライン状態を表示します。

- ランディングページ: [https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/)
- ダッシュボード: [https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/viewer/](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/viewer/)

## コンセプト（なぜ「見える化」か）

データ処理の健全性は、単一の数値ではなく **構造と状態の関係** で決まります。Pipeline Viz は、oh-my-mermaid の Perspective ごとに次の視点を整理します。

| Perspective | 確認する内容 | ダッシュボードでの表示 |
|---|---|---|
| `data-pipeline` | ETL 本流の入出力、処理時間、隔離レコード | ステップノード、接続ラベル、ライブ指標 |
| `overall-architecture` | 収集・蓄積・可視化・ナビゲーションの層構成 | アーキテクチャ表とコンポーネント相関 |
| `error-handler` | スキーマ検証エラー、隔離、エラーログ | エラー一覧、発生元ステップ、件数 |
| `performance-metrics` | スループット、レイテンシ、隔離レコード数の推移 | 時系列チャート、ステップ別バー、履歴表 |

## 主な特徴

- **静的サイトだけで動作** — サーバーサイド処理なし。GitHub Pages にそのまま公開可能
- **meta.yaml 駆動** — `.omm/data-pipeline/meta.yaml` からメトリクス URL、ポーリング間隔、ステータス色、パイプライン一覧を実行時に読み込み
- **複数パイプライン切替** — サイドバーのセレクタと `?pipeline=` で Goose ETL / ETL 本流 / 日次レポートを切替
- **REAL / DEMO モード表示** — スナップショットの `source` が `goose` なら REAL MODE、それ以外は DEMO MODE をツールバーに表示
- **ファイルポーリング** — 表示中の `pipelines[].metrics_url`（未指定時は `live_metrics_url`）を一定間隔で再取得し、更新を検知したら表示へ反映。更新がなければクライアント側シミュレーションで動きを継続
- **スキーマ検証** — 必須フィールド、数値、ステータス、前段との件数整合、隔離件数を検証し、結果を Meta カードに表示
- **4 つの Perspective ナビゲーション** — `.omm/config.yaml` の Perspective 名を画面切替に割り当て（各ビューはダッシュボード内の固定実装）
- **Diff モード** — 前回スナップショットとの差分をノードと指標にハイライト
- **アラート連携** — Warning / Error のステップを上部のアラートとサイドバーに自動表示
- **ドリルダウン** — ノード選択で処理時間、入出力、メッセージをインスペクタに表示
- **障害注入** — ボタン一つで 2 番目のステップを Error 状態にし、UI の挙動を確認
- **Mermaid ソース生成** — `status_map` の `classDef` を使い、現在の状態を Mermaid 定義として表示
- **meta.yaml 再読込** — ファイルを編集後、ページを再読み込みせずに設定を反映
- **URL パラメータ** — `?persp=...&pipeline=...&diff=1&live=0` で表示状態を再現
- **レスポンシブ / 印刷対応** — モバイル幅と印刷用スタイルを用意
- **ブルータリズム調の UI** — 白背景、黒枠、アクセントカラー `#00e5a8`

## デモ

### ダッシュボード

`viewer/` を開くと、ビューアは既定の `goose-etl` を読み込み、Goose が生成したスナップショットを REAL MODE で表示します。デモに切り替えるには、サイドバーのセレクタで `ETL 本流` または `日次レポート` を選びます。

```text
https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/viewer/
```

表示状態を URL で固定します。

```text
?persp=performance-metrics     # 時系列指標を開く
?pipeline=goose-etl            # Goose 生成スナップショット（REAL MODE）
?pipeline=etl-main             # サンプルの ETL 本流（DEMO MODE）
?pipeline=etl-reporting        # 日次レポートのパイプラインを表示
?diff=1                        # Diff モードを有効化
?live=0                        # ライブ更新を停止
```

### ドキュメント

- [Goose プログラミング言語 詳細解説](goose_language_guide.html)
- [データ処理工程「見える化」ダッシュボード提案](pipeline_viz_proposal.html)

## 使い方

### ローカルで開く

`fetch()` で JSON を読み込むため、`file://` ではなく静的サーバー経由で開いてください。

```sh
git clone https://github.com/watanabe3tipapa/goose-sandbox.git
cd goose-sandbox
python3 -m http.server 8000
```

- Sandbox ホーム: `http://localhost:8000/`
- PipelineViz LP: `http://localhost:8000/PipelineViz/`
- ダッシュボード: `http://localhost:8000/PipelineViz/viewer/`

サーバーなしで `PipelineViz/viewer/index.html` を直接開いた場合も、ビューアは埋め込みサンプルで動作します（ビューアは `meta.yaml` と JSON を取得できず、既定値と埋め込みの ETL サンプルを使います）。

### テスト

データ層（YAML パーサー・設定解決・スキーマ検証）は Node.js の組み込みテストランナーで確認します。

```sh
node --test PipelineViz/viewer/lib/data-source.test.js
```

### Goose で再生成する（使い方の流れ）

Goose が担うのはメトリクスの生成までです。ブラウザは Goose を実行しません。

```text
CSV（src/sample.csv または自分の CSV）
  │  goose run PipelineViz/src/main.goose -- --in <入力> --out <出力>
  ▼
Goose ETL（pipeline.goose: Extract → Transform〈検証・隔離〉→ Load、measure() で計測）
  │  metrics.goose: StepMetrics / PipelineSnapshot を JSON 化（source: "goose"）
  ▼
metrics.json ── scripts/verify.sh で検証 ──▶ viewer/data/goose-metrics.json
  │  meta.yaml の goose-etl がこのファイルを指す
  ▼
ダッシュボード（source を検証して REAL MODE 表示）
```

1. 入力は `id,name,amount` 形式の CSV です。Transform は「3 フィールド／`amount` が数値／負でないか」を検査し、失敗行を隔離ノードと `errors[]` に回します。
2. 実行は `scripts/build.sh` 経由です（実体は `goose run ... -- --in ... --out ...`）。Goose コンパイラが `PATH` にない場合は `GOOSE=/path/to/goose` を指定します。
3. 再生成すると件数・隔離・エラーは再現しますが、`timestamp` と `elapsed_ms` だけ変わります。

```sh
# 既定の出力先（PipelineViz/out/metrics.json）へ生成・検証
GOOSE=/path/to/goose scripts/build.sh

# ダッシュボードが読むスナップショットを更新
GOOSE=/path/to/goose scripts/build.sh PipelineViz/viewer/data/goose-metrics.json

# 自分の CSV を入力にする場合（第2引数）
GOOSE=/path/to/goose scripts/build.sh PipelineViz/viewer/data/goose-metrics.json /path/to/input.csv
```

#### Google Colab で実行する

Colab 向けノートブック [`PipelineViz/colab/goose-etl.ipynb`](colab/goose-etl.ipynb)（[Open in Colab](https://colab.research.google.com/github/watanabe3tipapa/goose-sandbox/blob/main/PipelineViz/colab/goose-etl.ipynb)）を用意しています。環境チェック→ヘッダー確認（必要時のみ `libc6-dev` と `gcc` 追加）→Goose v2026.6 Linux x64 の入手→リポジトリの clone→`scripts/build.sh` 実行（node が無い環境では nodejs 追加）→生成物の表示、という順に進みます。

- Goose は v2026.6 に固定しています。macOS arm64 と Linux x64 の両方で本リポジトリのコードの動作を確認済みです。
- このノートブック自体は実際の Colab ランタイムでは未実行です。代わりに、同一セル群をクリーンな Linux x64 環境（Ubuntu 24.04 コンテナ）で全て実行し、最後まで通ることを確認済みです（2026-12-16）。Colab 固有の差異は環境チェックと自動修復（gcc / nodejs 追加）のセルで吸収する設計にしています。
- Colab の出力はセッション内の一時ファイルです。ダッシュボードへ反映するには生成 JSON を `viewer/data/goose-metrics.json` としてリポジトリに取り込みます。
- ノートブック末尾の付録セルで、Colab VM の中身（OS・CPU・メモリ・ディスク・GPU・ツールチェーン・主要パッケージ・ファイルシステム・プロセス・環境変数）を点検します。エージェントは秘密情報を含みそうなキーをマスクしますが、ホスト名や公開 IP などはセッションを特定しうるため、結果を共有する場合は確認してください。
- **「できる」けれども「やってはいけないこと」**: 技術的には、1つの VM を点検し、Goose を実行し、共有可能な報告 JSON を出す「ノードエージェント」を試作します（`PipelineViz/colab/node_agent.py`、ノートブック第7節）。しかし Colab の無料ランタイムを分散コンピューティング・ワーカー、Web サービス、SSH 常駐サーバーとして運用することを公式 FAQ は禁じます（https://research.google.com/colaboratory/faq.html）。本ノートは対話セッション内の試作・点検として紹介するもので、実働の Edge Platform では同じエージェントを自前で管理する VM で動かす設計にします。

試し方は2つに分けて考えます。

| | Colab の場合 | 自分の Docker / OrbStack VM の場合 |
|---|---|---|
| 位置づけ | 対話セッション内の試作・点検。上から実行するだけで体験できる | 自前で管理する環境での試行。常駐・再実行・ファイル保持ができる |
| 実行物 | ノートブックのセル群 | 同じ `PipelineViz/colab/node_agent.py` |
| 注意 | 無料 VM は揮発性。分散ワーカー／Webサービス運用は規約で禁止 | Colab の規約は関係しない。レポート内容の確認は引き続き必要 |

自分の環境では、Docker で次のように実行します（リポジトリのルートで実行）。

```sh
docker run --rm -it -v "$PWD":/work -w /work --platform linux/amd64 ubuntu:24.04 bash -lc '
  apt-get update -qq && apt-get install -y -qq python3 git libc6-dev gcc nodejs ca-certificates curl
  curl -fsSL -O https://github.com/aardappel/goose/releases/download/v2026.6/goose-v2026.6-linux-x64.tar.gz
  tar xzf goose-v2026.6-linux-x64.tar.gz
  python3 PipelineViz/colab/node_agent.py --goose "$PWD/goose-v2026.6-linux-x64/goose" --name my-node-1
'
```

OrbStack の Linux VM を使う場合は `orb create ubuntu:24.04 my-node` で VM を作り、その中でクローンして同じ手順を実行します。

**アーキテクチャの注意**: Goose の Linux 配布物は x64 です。Apple Silicon 上の OrbStack の Linux は既定で arm64 のため、そのままでは実行できません（`uname -m` で確認）。Docker では `--platform linux/amd64` のエミュレーション経由にするか、ホスト macOS で `macos-arm64` 版 Goose を使って `node_agent.py` を直接実行してください。ホスト macOS + macos-arm64 版でのエージェント実行は検証済みです。Docker の amd64 エミュレーション経由でも、ノートブック全セルとエージェントの実行を確認済みです（2026-12-16、OrbStack 上の linux/amd64 Ubuntu 24.04 コンテナで検証。検証で `gcc` と `nodejs` の自動追加が必要なことも分かり、ノートブック側を修正済みです）。

### 自分のデータに差し替える

表示設定は `PipelineViz/.omm/data-pipeline/meta.yaml`、スナップショットは `PipelineViz/viewer/data/*.json` にあります。ビューアは起動時に `meta.yaml` を読み、`pipelines[]` の `metrics_url` を解決して JSON を取得します。取得に失敗した場合はビューアが `viewer/index.html` 内の `FALLBACK_SNAPSHOT`（ETL 本流の埋め込みサンプル）を使います。

```yaml
updated: 2026-12-16T02:16:44Z
git_commit: goose@bc39953
live_metrics_url: ../../viewer/data/metrics.json
poll_interval_ms: 2500
default_pipeline: goose-etl
pipelines:
  - id: goose-etl
    label: Goose ETL（REAL）
    metrics_url: ../../viewer/data/goose-metrics.json
    prev_url: ../../viewer/data/goose-metrics-prev.json
  - id: etl-main
    label: ETL 本流
    metrics_url: ../../viewer/data/metrics.json
    prev_url: ../../viewer/data/metrics-prev.json
  - id: etl-reporting
    label: 日次レポート
    metrics_url: ../../viewer/data/etl-reporting.json
    prev_url: ../../viewer/data/etl-reporting-prev.json
status_map:
  Healthy: "classDef healthy fill:#8ef0cf,stroke:#0b0b0b,color:#0b0b0b"
  Warning: "classDef warning fill:#ffc857,stroke:#0b0b0b,color:#0b0b0b"
  Error: "classDef error fill:#ff6b6b,stroke:#0b0b0b,color:#0b0b0b"
  External: "classDef external fill:#b8dcff,stroke:#0b0b0b,color:#0b0b0b"
```

| フィールド | 型 | 説明 |
|---|---|---|
| `updated` | string | `meta.yaml` の更新時刻 |
| `git_commit` | string | 表示用のコミット識別子 |
| `live_metrics_url` | string | 既定のメトリクス URL（`pipelines` 省略時、および `pipelines[].metrics_url` 省略時のフォールバック） |
| `poll_interval_ms` | number | 再取得・シミュレーションの間隔（500–60,000 ms、既定 2,500） |
| `default_pipeline` | string | 初期表示する `pipelines[].id` |
| `pipelines[]` | array | 切替可能なパイプライン一覧 |
| `pipelines[].id` | string | 一意な ID（`?pipeline=` の値） |
| `pipelines[].label` | string | セレクタに表示する名前 |
| `pipelines[].metrics_url` | string | 現在のスナップショット（`meta.yaml` からの相対パス。省略時は `live_metrics_url`） |
| `pipelines[].prev_url` | string | Diff 用の前回スナップショット（省略時は `metrics_url` から `-prev.json` を導出） |
| `status_map` | map | Mermaid の `classDef` 定義。未指定のステータスは既定色を使用 |
| `prev_diagram` | string | oh-my-mermaid 互換の Mermaid 定義（省略可。ビューアの Diff は `prev_url` の JSON を使用） |

`prev_diagram` は oh-my-mermaid 側との互換用に保持しており、現在のダッシュボード表示には使用していません。

#### ポーリングとシミュレーション

`poll_interval_ms` ごとに `metrics_url` を再取得します。内容のハッシュが変わっていれば新しいスナップショットとして反映し、変わっていなければクライアント側で数値を揺らしてライブ感を保ちます。再取得または JSON の解析に 3 回連続で失敗した場合はシミュレーションへ切り替え、ビューアは Meta カードに警告を表示します。`?live=0` を指定すると再取得もシミュレーションも停止します。

> GitHub Pages や CDN 経由で公開した場合、エッジキャッシュの都合で JSON の更新反映に時間がかかることがあります。すぐに反映したい場合はキャッシュバスター（`?v=...`）を付けた URL を `meta.yaml` に設定するか、ローカルサーバーで確認してください。

#### スキーマ検証

ビューアは取得した JSON を表示前に検証し、結果を Meta カードの「データ検証」に表示します。主なチェック内容は次のとおりです。

- `steps` が配列で 1 件以上あるか、`step_id` が重複していないか
- 件数・処理時間が数値で、負の値になっていないか
- `status` が `Healthy` / `Warning` / `Error` / `External` のいずれかか（本流ステップの `External` は警告）
- `records_out` が `records_in` を上回っていないか、処理時間が 1,000 ms を超えていないか
- 前段の `records_out` と次段の `records_in` が一致するか
- 本流の減少件数と `quarantine.records_in` が一致するか
- `errors[]` の参照先 `step_id` が実在するか、`count` が数値か
- `timestamp` / `pipeline` / `label` / `quarantine` などの必須項目が揃っているか
- `source` が `goose` または `sample` か（未指定・未知の値は `sample` として扱う）

修復可能な問題（未知のステータス、欠損値など）は安全な値に置き換えたうえで警告として表示します。負の値・数値でない値・重複 ID・`steps` の欠落などはエラーとして表示します（数値は 0、欠けた `step_id` は連番で補完します）。

スナップショットの形式は次のとおりです（ステップと `errors[]` は 1 件のみの抜粋）。

```json
{
  "timestamp": "2026-10-27T09:15:02Z",
  "pipeline": "etl-main",
  "source": "sample",
  "steps": [
    {
      "step_id": "Extract",
      "label": "Extract",
      "records_in": 1240,
      "records_out": 1240,
      "elapsed_ms": 46,
      "status": "Healthy",
      "message": ""
    }
  ],
  "quarantine": {
    "step_id": "error-handler",
    "label": "@error-handler",
    "records_in": 0,
    "records_out": 0,
    "elapsed_ms": 0,
    "status": "External",
    "message": ""
  },
  "errors": [
    {
      "at": "09:14:58",
      "step_id": "Extract",
      "kind": "schema",
      "message": "フィールド amount が数値ではありません",
      "count": 12
    }
  ]
}
```

### ステータス

| ステータス | 意味 | 表示色 |
|---|---|---|
| `Healthy` | 正常 | ミントグリーン |
| `Warning` | 遅延・欠損・隔離あり | アンバー |
| `Error` | 処理失敗 | レッド |
| `External` | 外部依存・別系統 | ブルー |

## フィールド定義

| フィールド | 型 | 説明 |
|---|---|---|
| `timestamp` | string | スナップショット生成時刻（ISO 8601） |
| `pipeline` | string | パイプライン識別子 |
| `source` | string | `goose`（Goose 生成）または `sample`（サンプル・シミュレーション） |
| `steps[]` | array | 本流の処理ステップ（表示順） |
| `steps[].step_id` | string | 一意なステップ ID |
| `steps[].label` | string | 表示名 |
| `steps[].records_in` | number | 入力レコード数 |
| `steps[].records_out` | number | 出力レコード数 |
| `steps[].elapsed_ms` | number | 処理時間（ミリ秒） |
| `steps[].status` | string | `Healthy` / `Warning` / `Error`（`External` は隔離ノード用） |
| `steps[].message` | string | 補足メッセージ |
| `quarantine` | object | 隔離・エラーハンドラ系統のノード（`status` は常に `External`） |
| `errors[]` | array | エラーイベント（時刻、ステップ、種別、メッセージ、件数） |
| `errors[].at` | string | 発生時刻（`HH:MM:SS` 形式の表示用文字列） |
| `errors[].step_id` | string | 発生元ステップの `step_id` |
| `errors[].kind` | string | 種別（`schema` / `timeout` / `lookup` など任意の文字列） |
| `errors[].message` | string | エラー内容 |
| `errors[].count` | number | 該当件数 |

## リポジトリ構成

```text
goose-sandbox/
├── PipelineViz/                  # このプロジェクト
│   ├── index.html                # ランディングページ
│   ├── goose_language_guide.html # Goose 言語ガイド
│   ├── pipeline_viz_proposal.html # 実装提案資料
│   ├── assets/
│   │   └── brutalist-doc.css     # ドキュメント共通スタイル
│   ├── viewer/
│   │   ├── index.html            # ダッシュボード本体（HTML/CSS/JS）
│   │   ├── lib/
│   │   │   ├── data-source.js    # meta.yaml パーサー・検証・URL 解決
│   │   │   └── data-source.test.js # Node.js テスト
│   │   └── data/
│   │       ├── metrics.json      # ETL 本流の現在スナップショット
│   │       ├── metrics-prev.json # 同・Diff 用
│   │       ├── goose-metrics.json      # Goose 生成の現在スナップショット（REAL MODE）
│   │       ├── goose-metrics-prev.json # 同・Diff 用
│   │       ├── etl-reporting.json      # 日次レポートの現在スナップショット
│   │       └── etl-reporting-prev.json # 同・Diff 用
│   ├── src/                      # Goose ETL 実装（このブランチで再生成可能）
│   │   ├── main.goose            # エントリーポイント
│   │   ├── pipeline.goose        # Extract → Transform → Load と隔離
│   │   ├── metrics.goose         # StepMetrics / PipelineSnapshot / JSON 出力
│   │   └── sample.csv            # 検証用入力（正常5件・隔離3件）
│   ├── colab/
│   │   ├── goose-etl.ipynb       # Google Colab 用ノートブック
│   │   ├── node_agent.py         # VM非依存のノードエージェント試作
│   │   └── test_node_agent.py    # ノードエージェントのスモークテスト
│   ├── .omm/
│   │   ├── config.yaml           # Perspective 一覧
│   │   └── data-pipeline/
│   │       ├── meta.yaml         # live_metrics_url / pipelines / status_map / prev_diagram
│   │       └── diagram.mmd       # Mermaid 定義サンプル
│   └── README.md                 # このファイル
├── scripts/                      # Goose ビルド・スナップショット検証
├── .github/workflows/pages.yml   # GitHub Pages デプロイ
├── .nojekyll                     # ブランチ公開時の Jekyll 処理を無効化
├── LICENSE                       # MIT
└── README.md                     # Sandbox 全体の README
```

## Goose について

[Goose](https://github.com/aardappel/goose) は、Wouter van Oortmerssen によるシステムプログラミング言語です。**ヒープなし・GC なし・ライフタイム注釈なし**でメモリ安全性を実現し、データスタックによる一括解放と、ネストデータの完全インライン化を特徴とします。

Goose の公式サンプル（全 31 本）は、言語の設計思想を理解するための優れた教材です。Pipeline Viz の着想にも、次のサンプルが関係しています。

| サンプル | 内容 | 本プロジェクトとの関連 |
|---|---|---|
| [`18_json.goose`](https://github.com/aardappel/goose/blob/master/samples/18_json.goose) | JSON のパースとシリアライズ | 可変モード Enum、成長専用プール、4 バイト相対リンク、`return ... from` によるエラー伝播 |
| [`16_records.goose`](https://github.com/aardappel/goose/blob/master/samples/16_records.goose) | レコード型の集計処理 | 構造体配列のインライン配置と集計 |
| [`15_word_freq.goose`](https://github.com/aardappel/goose/blob/master/samples/15_word_freq.goose) | 単語頻度の集計 | ハッシュ構造とカウンタの扱い |
| [`23_mandelbrot_threads.goose`](https://github.com/aardappel/goose/blob/master/samples/23_mandelbrot_threads.goose) | ワーカースレッドによる並列計算 | 共有メモリなしのキュー通信 |
| [`25_serialize.goose`](https://github.com/aardappel/goose/blob/master/samples/25_serialize.goose) | 構造体のシリアライズ | 相対参照とファイル書き出し |
| [`26_file_tree.goose`](https://github.com/aardappel/goose/blob/master/samples/26_file_tree.goose) | ファイルツリーの構築 | 相対参照によるツリー表現 |

- 公式サイト: [https://aardappel.github.io/goose/](https://aardappel.github.io/goose/)
- サンプル一覧: [https://aardappel.github.io/goose/samples/index.html](https://aardappel.github.io/goose/samples/index.html)
- 言語ガイド: [goose_language_guide.html](goose_language_guide.html)

## oh-my-mermaid について

[oh-my-mermaid](https://github.com/oh-my-mermaid/oh-my-mermaid) は、コードベースから Mermaid ダイアグラムとメタ情報を生成・管理するフレームワークです。`.omm/` ディレクトリ配下に Perspective ごとの構成を置き、`@class-name` リンクで図と説明を相互参照します。

```sh
npm install -g oh-my-mermaid && omm setup
omm view
```

AI コーディングツール内で `/omm-scan` を実行すると、ツールはコードベースを解析し、`.omm/` を生成します。

**CLI の実地検証（2026-12-16）**: npm の `oh-my-mermaid`（0.2.0、bin `omm`）を一時ディレクトリに導入し、リポジトリのコピーで確認しました。

- `omm list` / `omm status`: `PipelineViz/` で実行すると `data-pipeline` の1 Perspective を読み込みます（`config.yaml` が定義する4 Perspective のうち、ディレクトリがあるのはこの1つです）。リポジトリルートでは `.omm/` が無いため何も見つかりません。
- `omm validate`: エラー1件（`diagram.mmd` が参照する `@error-handler` に対応する要素が無い）と警告6件（`healthy` / `warning` / `error` の classDef 名と色が oh-my-mermaid の標準規約と異なる）が出ます。本プロジェクトのダッシュボードはビューア独自のステータス色（`meta.yaml` の `status_map`）を使うため、標準規約へ寄せると表示が変わります。そのため現状は、検証指摘を承知の上で手書きの `.omm/` を維持します。
- `omm view`: ビューアが起動し HTTP 200 を返すことを確認しました。
- `omm setup --list`: 検出されるプラットフォームは Claude Code と Cursor（いずれも未設定）で、Codex / OpenClaw / Antigravity は未導入でした。OpenCode は対応プラットフォームに含まれていないため、`/omm-scan` スキル（Claude Code 向け）をこの環境へ登録して再生成することはできません。再生成に相当するスキャンは手書きの `.omm/` が担っています。

結論として、CLI は閲覧と検証の道具として使えますが、生成の自動化はこの環境では完結しないため、`.omm/` は引き続き手書きで管理します。

本プロジェクトでは、oh-my-mermaid の Perspective 構造をダッシュボードのナビゲーションに写像し、`meta.yaml` に `live_metrics_url`、`poll_interval_ms`、`default_pipeline`、`pipelines`、`status_map` を追加する拡張を採用しています。oh-my-mermaid 本体へのパッチは含みません。

## GitHub Pages

`.github/workflows/pages.yml` が `main` ブランチへの push でリポジトリ全体を GitHub Pages にデプロイします。GitHub Pages は本プロジェクトを `PipelineViz/` 配下で公開します。

初回のみ、リポジトリの **Settings → Pages → Build and deployment → Source** を **GitHub Actions** に設定してください。以降は GitHub Actions が自動で公開します（Actions タブから `workflow_dispatch` で手動実行します）。

- Sandbox ホーム: [https://watanabe3tipapa.github.io/goose-sandbox/](https://watanabe3tipapa.github.io/goose-sandbox/)
- PipelineViz: [https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/)
- ダッシュボード: [https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/viewer/](https://watanabe3tipapa.github.io/goose-sandbox/PipelineViz/viewer/)
- デプロイ対象: リポジトリルート（Actions デプロイ。`.nojekyll` も同梱）

## 実装状態

| 項目 | `main` | `goose` |
|---|---|---|
| ダッシュボード UI / 4 Perspective | 実装済み（REAL + デモ） | 対象外 |
| サンプル JSON / クライアント側シミュレーション | 実装済み | 対象外 |
| Goose ETL / `StepMetrics` / `PipelineSnapshot` | 実装済み（同梱） | 実装済み |
| `metrics.json` の生成 | 検証済み（`scripts/build.sh` で再生成可） | Goose v2026.6 で検証済み |
| ダッシュボードの REAL MODE 表示 | 実装済み（静的スナップショット） | 対象外 |
| oh-my-mermaid CLI 連携 | 手書き `.omm/`（CLI 検証済み） | 検証済み | `omm list/status/validate/view` を実地確認 |

Goose ソース（`src/main.goose` / `pipeline.goose` / `metrics.goose`）と検証スクリプト（`scripts/build.sh` / `verify.sh`）はこのブランチに同梱しています。`main` の REAL MODE はそのソースで生成した JSON の静的スナップショットで、ライブ接続ではありません。スナップショットを更新するには Goose コンパイラを用意し、`GOOSE=/path/to/goose scripts/build.sh PipelineViz/viewer/data/goose-metrics.json` で再生成・検証してから差し替えます（`goose-metrics-prev.json` は Diff 用の前回スナップショットとして別途用意します）。

## 現在の制限

- メトリクスはサンプルデータ、クライアント側シミュレーション、および同梱 Goose ソースで生成した静的スナップショットであり、公開サイトから Goose ランタイムへのライブ接続は未実装（再生成はローカル実行）
- バックエンド、SSE、WebSocket は未実装（静的 JSON のポーリングとクライアント側シミュレーションのみ）
- スキーマ検証は構造と整合性の最小チェックであり、業務固有のルールは未実装
- ファイルポーリングはブラウザからの `fetch` に依存するため、`file://` では動作しない
- 障害注入は UI 確認用のクライアント側状態変更であり、実パイプラインには影響しない
- 複数パイプラインは切替表示のみで、同時監視は未対応
- oh-my-mermaid 本体への組み込みは未実施（データ構造と UI の試作段階）
- 認証・アクセス制御は未実装
- Perspective は 4 種類の固定ビュー。`.omm/config.yaml` の一覧と画面を対応付けており、各 Perspective の `.omm/` ディレクトリを読み込むわけではない
- パンくずのファイル名は `.omm/` 上の想定パスを示す表示であり、実際に読み込むファイルとは限らない

## コントリビューション

不具合報告や改善案は、GitHub の Issue または Pull Request で共有してください。UI、データ形式、ドキュメントのいずれも対象です。

1. リポジトリをフォーク
2. 機能ブランチを作成 (`git checkout -b feature/your-change`)
3. 変更をコミット (`git commit -m 'Add your change'`)
4. ブランチをプッシュし、Pull Request を作成

## 関連リンク

- [Goose 公式](https://aardappel.github.io/goose/)
- [Goose GitHub](https://github.com/aardappel/goose)
- [oh-my-mermaid GitHub](https://github.com/oh-my-mermaid/oh-my-mermaid)

## ライセンス

MIT ライセンス — 詳細は [LICENSE](../LICENSE) を参照してください。
