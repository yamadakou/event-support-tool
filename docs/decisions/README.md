# ADR（アーキテクチャ・デシジョン・レコード）

このフォルダには、機能をまたぐ設計判断を、決定ごとに1ファイルで記録します。
ADR を用意した理由と、ほかの記録との使い分けは [ADR-0001](0001-record-decisions-with-adr.md) にあります。

## 一覧

| 番号 | タイトル | 状態 | 日付 |
|---|---|---|---|
| [0001](0001-record-decisions-with-adr.md) | 機能をまたぐ設計判断を ADR で記録する | accepted | 2026-12-10 |
| [0002](0002-technology-stack.md) | React + TypeScript と ASP.NET Core Web API、EF Core、SQL Server で構成する | accepted | 2026-12-09 |
| [0003](0003-software-test-criteria.md) | ソフトウェアテストの基準を C1・C2 のカバレッジと境界値で定める | accepted | 2026-12-09 |
| [0004](0004-automate-integration-and-system-tests.md) | システム結合とシステムテストを自動化し、システム結合では SQL Server を使う | accepted | 2026-12-09 |
| [0005](0005-requirement-id-format.md) | 要件 ID をリポジトリ全体の通し番号 REQ-001 形式にする | accepted | 2026-12-09 |
| [0006](0006-spec-kit-commands-run-by-human.md) | Spec Kit のコマンドは人が実行し、スキルを人だけが呼び出せる設定にする | accepted | 2026-12-09 |
| [0007](0007-spec-kit-shell-scripts.md) | Spec Kit のスクリプトをシェルスクリプトにそろえる | accepted | 2026-12-09 |
| [0008](0008-specs-as-single-source-of-truth.md) | 機能の内容は仕様書だけに書き、CLAUDE.md には書かない | accepted | 2026-12-09 |
| [0009](0009-measure-token-usage-with-telemetry.md) | Claude Code のトークン数をテレメトリーで計測し、工程ごとに記録する | accepted | 2026-12-20 |
| [0010](0010-review-fixes-with-subagent.md) | レビューの指摘への対応を、文脈を引き継がないサブエージェントにレビューさせる | accepted | 2026-12-20 |

## 書き方

[MADR 4.0.0](https://adr.github.io/madr/) の minimal テンプレートを基本に、次を加えた書式です（[テンプレート](adr-template.md)）。

| 部分 | 元になった MADR の要素 | 必須 | 内容 |
|---|---|---|---|
| front matter | full テンプレートの `status`、`date`、`decision-makers` | 必須 | 状態、日付、決定者 |
| 背景と課題 | Context and Problem Statement | 必須 | 何を決める必要があったか |
| 判断の観点 | Decision Drivers（full テンプレート） | 任意 | 判断を左右した要因 |
| 検討した選択肢 | Considered Options | 必須 | 比べた案 |
| 決定 | Decision Outcome | 必須 | 選んだ案と理由 |
| 影響 | Consequences | 任意 | 良い点と悪い点 |
| 補足情報 | More Information（full テンプレート） | 任意 | 経緯（誰が提案し、誰が決めたか）、関連するファイル、再検討の時期 |

minimal テンプレートに加えたのは、次の理由からです。

- **front matter**: 状態がないと、提案中のものと採用済みのものを区別できないため。
- **判断の観点**: 選んだ理由を、選択肢と切り離して示せるようにするため。
- **補足情報の「経緯」**: このリポジトリは AI 駆動開発の学習用のため、人が決めたことと AI が提案したことを区別して残すため。

### ファイル名

`NNNN-タイトルを表す英小文字-ハイフン区切り.md`（例: `0002-technology-stack.md`）。番号は通し番号で、再利用しません。

### 状態（status）

| 値 | 意味 |
|---|---|
| `proposed` | 提案中。AI エージェントが下書きした ADR は、この状態で作る |
| `accepted` | 採用。人がプルリクエストをマージした時点で採用とする |
| `rejected` | 不採用 |
| `deprecated` | 廃止 |
| `superseded by ADR-NNNN` | 別の ADR に置き換えられた |

### 守ること

- 採用済みの ADR は書き換えない。判断を変えるときは新しい ADR を作り、古い ADR の状態を `superseded by ADR-NNNN` にする（状態の変更と誤字の修正は例外）。
- ADR を追加・置き換え・状態変更したときは、同じコミットでこのファイルの一覧も更新する。置き換えの場合は、新しい ADR の行を追加し、古い ADR の行の状態を `superseded by ADR-NNNN` に変える。一覧は、関係する ADR を探す入口として使うため（`CLAUDE.md` の「守ること」）。
- 機能ごとの技術判断は、Spec Kit の `/speckit-plan` が作る `research.md` に記録し、ADR にはしない。
- 仕様書に書かれていない、今後の機能や変更の予定を書かない。

### 日付について

ADR-0002〜0008 は、2026-12-09 にリポジトリを準備する中で決めた内容を、2026-12-10 に ADR として記録したものです。日付は決定した日にしています。
