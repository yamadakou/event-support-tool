# event-support-tool リポジトリの作成手順と初期設定

GitHubの画面でリポジトリを作成し、開発を始められる状態にするまでの手順です。
この手順どおりに進めると、同じ設定のリポジトリを用意できます。

項目名は2026年12月時点のものです。Settingsのサイドバーのメニュー名と、「Require a pull request before merging」の追加の設定は、実際の画面で確認しています。それ以外の項目名はGitHubの公式ドキュメントに基づいているため、画面の表記が少し異なる場合は、近い名前の項目を探してください。

## 全体の流れ

| 順序 | 作業 | 方法 |
|---|---|---|
| 1 | リポジトリを作成する | GitHubの画面 |
| 2 | 作成後の状態を確認する | GitHubの画面 |
| 3 | `main` ブランチを保護する | GitHubの画面（Settings） |
| 4 | リポジトリの初期設定を追加する | プルリクエスト |
| 5 | `CLAUDE.md` を追加する | プルリクエスト |
| 6 | テストの成功をマージの条件に加える | GitHubの画面（ワークフロー作成後） |

この順序にしている理由は次のとおりです。

- **`main` の保護を先に行う**: 以降の変更をすべてプルリクエスト経由にそろえるため。
- **`CLAUDE.md` を最後に追加する**: `CLAUDE.md` はフォルダー構成やプルリクエストの書き方など、リポジトリの決まりを前提にAIエージェントへの作業ルールを書くファイルです。土台となる設定をそろえてから追加し、AIエージェントによる開発を始める直前の状態にします。

## 1. リポジトリを作成する

GitHubの右上の「+」から「New repository」を開き、次のとおり入力して「Create repository」を押します。

### デフォルトから変更する項目

| 項目 | デフォルト | 設定値 | 理由 |
|---|---|---|---|
| Add a README file | オフ | **オン** | 最初のコミットと `main` ブランチが作られる。空のリポジトリではブランチやプルリクエストを作れない |
| Add .gitignore | None | **VisualStudio** | `bin/`、`obj/`、`.vs/` など、.NETとVisual Studioの生成物を除外する |
| Choose a license | None | **MIT License** | 読者が利用・改変できるようにする。ライセンスなしでは、公開していても他の人は使えない |

### 確認する項目

| 項目 | 設定値 | 補足 |
|---|---|---|
| Owner | 個人アカウント | デフォルトのまま |
| Repository name | `event-support-tool` | |
| Description | イベント開催支援ツール（仕様駆動開発の学習用） | 任意 |
| Visibility | Public | 下の「Visibilityの選び方」を参照 |

### Visibilityの選び方

- **Public**: 記事で読者に公開するならこちら。標準のGitHub Actionsの実行時間が無料で、手順3のルールセットもGitHub Freeで利用できる。
- **Private**: 開発中は見せたくない場合。後から公開できるが、その間はGitHub Actionsの無料枠の実行時間を消費する。また、ルールセットの利用にGitHub Proなどの有償プランが必要になる。

## 2. 作成後の状態を確認する

`main` ブランチに、次の3ファイルがあることを確認します。

| ファイル | 内容 |
|---|---|
| `README.md` | リポジトリ名とDescription |
| `LICENSE` | MIT License |
| `.gitignore` | VisualStudio用のテンプレート |

VisualStudio用の `.gitignore` には `node_modules/`、`bin/`、`obj/`、`TestResults/` は含まれていますが、Webクライアントのビルド出力（`dist/`）やPlaywrightの出力は含まれていません。不足分は手順4で追加します。

## 3. mainブランチを保護する

ルールセット（Rulesets）で、`main` への変更をプルリクエスト経由に限定します。
設定すると、人もAIエージェントも `main` へ直接プッシュできなくなります。

### 3-1. 前提

- ルールセットは、GitHub FreeではPublicのリポジトリで利用できます。Privateのリポジトリで使うには、GitHub Proなどの有償プランが必要です。
- 設定には、リポジトリの管理者権限が必要です。

### 3-2. ルールセットを作成する

1. リポジトリのページで **Settings** タブを開く。
2. 左のサイドバーの「Code, planning, and automation」の中にある **Rulesets** をクリックして展開し、その下に表示される **Rulesets** をクリックする。
3. **New ruleset** をクリックし、**New branch ruleset** を選ぶ。
4. **Ruleset name** に名前を入力する（例: `main-protection`）。
5. **Enforcement status** を **Disabled** から **Active** に変更する。
   - 新しいルールセットは、初期状態では Disabled（無効）です。Active にしないと適用されません。
6. **Bypass list** は空のままにする。
   - ここに自分や管理者ロールを追加すると、その対象はルールを無視して直接プッシュできてしまいます。例外は作りません。
7. **Target branches** で **Add target** をクリックし、**Include default branch** を選ぶ。
   - デフォルトブランチ（`main`）が対象になります。
8. **Branch rules** で、3-3の表のとおりルールを選ぶ。
9. 画面の下の **Create** をクリックする。

### 3-3. 選択するルール

| ルール | 設定 | 目的 |
|---|---|---|
| Restrict deletions | オン | `main` ブランチの削除を防ぐ |
| Block force pushes | オン | `main` の履歴の書き換えを防ぐ |
| Require a pull request before merging | オン | `main` への変更をプルリクエスト経由に限定する |
| Require status checks to pass | オフ（手順6で設定） | テストが成功したプルリクエストだけをマージできるようにする |

「Require a pull request before merging」をオンにすると、追加の設定（additional settings）が表示されます。
1人で開発する場合は、**すべて初期値のままで、変更する項目はありません**。次の表と同じ状態であることを確認します。

| 追加の設定 | 初期値 | 変更 | 補足 |
|---|---|---|---|
| Required approvals | 0 | なし | プルリクエストの作成者は自分のプルリクエストを承認できない。1以上にすると、自分で作成したプルリクエストをマージできなくなる |
| Dismiss stale pull request approvals when new commits are pushed | オフ | なし | 承認を必須にしないため不要 |
| Require review from specific teams | オフ | なし | チームを使わないため不要 |
| Require review from Code Owners | オフ | なし | CODEOWNERSを使わないため不要 |
| Require approval of the most recent reviewable push | オフ | なし | 承認を必須にしないため不要 |
| Require conversation resolution before merging | オフ | なし | オンにすると、レビューコメントをすべて解決するまでマージできない。レビュー指摘の見落としを防ぎたくなったら後からオンにする |
| Require an additional approval for unattributed Copilot pull requests | オン | なし | Required approvals が1以上のときだけ効果がある設定。0のままなら影響しない |
| Allowed merge methods | Merge, Squash, Rebase | なし | マージ方法を限定しない |

Required approvals が0でも、プルリクエストの作成は必須になります。承認は不要ですが、人が内容を最終確認してからマージします。

### 3-4. 動作を確認する

リポジトリをクローンし、`main` へ直接プッシュできないことを確認します。

```
git clone https://github.com/<ユーザー名>/event-support-tool.git
cd event-support-tool
git commit --allow-empty -m "ルールセットの動作確認"
git push origin main
```

プッシュが拒否され、リポジトリのルールに違反している旨のエラーが表示されれば、設定は有効です。
確認が終わったら、手元の空のコミットを取り消します。

```
git reset --hard origin/main
```

## 4. リポジトリの初期設定を追加する

開発を始める前に、リポジトリ共通の設定を追加します。プログラムやプロジェクトの雛形、GitHub Actionsのワークフローは含めません（`/speckit-plan` 以降で作成します）。

| ファイル | 目的 |
|---|---|
| `.gitignore` | 技術構成に合わせて除外対象を追記する |
| `.gitattributes` | 改行コードの扱いを統一する |
| `.editorconfig` | 文字コードとインデントを統一する |
| `.github/pull_request_template.md` | プルリクエストに書く項目をそろえる |

### 4-1. 作業ブランチを作成する

```
git switch main
git pull
git switch -c chore/repository-setup
```

要件に関係しない変更のブランチ名は、`chore/短い説明`（設定）または `docs/短い説明`（文書）とします。コミットメッセージに要件IDは付けません。

### 4-2. .gitignore に追記する

VisualStudio用テンプレートの末尾に、次の内容を追記します。

```gitignore
# ==============================================================
# event-support-tool 追加分
# ==============================================================

# Webクライアント（React + TypeScript / Vite）のビルド出力
dist/
dist-ssr/
*.tsbuildinfo

# 環境変数ファイル（シークレットをコミットしない）
.env
.env.*
!.env.example

# カバレッジの出力（coverlet / ReportGenerator / Vitest）
coverage/
coveragereport/

# システムテスト（Playwright）の出力
test-results/
playwright-report/
blob-report/
playwright/.cache/
playwright/.auth/

# Claude Codeの個人用設定
.claude/settings.local.json

# OSが作成するファイル
.DS_Store
Thumbs.db
```

追記後、次のコマンドで判定を確認します。パスが表示されれば除外対象、何も表示されなければコミット対象です。

```
git check-ignore src/web/dist/index.js
git check-ignore .env.example
```

1行目はパスが表示され（除外対象）、2行目は何も表示されなければ（コミット対象）正しく設定できています。

どの行のパターンに一致したかを調べたいときは、`-v` を付けます。ただし `-v` を付けると、`!.env.example` のような否定のパターンに一致した場合も行が表示されます。`!` で始まるパターンが表示されたときは、除外対象ではなくコミット対象です。

次のとおり判定されれば正しく設定できています。

| 判定 | パス |
|---|---|
| 除外される | `src/web/dist/`、`.env`、`.env.local`、`coverage/`、`test-results/`、`playwright-report/`、`node_modules/`、`bin/`、`TestResults/`、`.claude/settings.local.json` |
| コミット対象のまま | `.env.example`、`.claude/skills/`（Spec Kitのスキル）、`.specify/`、`docs/`、`src/` |

### 4-3. .gitattributes を作成する

WindowsのVisual StudioとLinuxのGitHub Actionsの両方で使うため、改行コードの扱いを統一します。リポジトリの直下に作成します。

```gitattributes
# 改行コードの扱いを統一する（WindowsのVisual StudioとLinuxのGitHub Actionsの両方で使うため）
* text=auto

# シェルスクリプトは常にLF（LinuxやGit Bashで実行できるようにする）
*.sh text eol=lf

# 差分を言語に合わせて表示する
*.cs text diff=csharp
*.md text diff=markdown

# バイナリファイル
*.png binary
*.jpg binary
*.jpeg binary
*.gif binary
*.ico binary
*.pdf binary
*.woff binary
*.woff2 binary
```

### 4-4. .editorconfig を作成する

Visual StudioとVS Codeの両方で、文字コードとインデントをそろえます。リポジトリの直下に作成します。

```editorconfig
# エディターの基本設定（Visual Studio / VS Code 共通）
root = true

[*]
charset = utf-8
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 4

[*.{ts,tsx,js,jsx,mjs,cjs,json,jsonc,css,html,yml,yaml}]
indent_size = 2

[*.{csproj,props,targets,slnx,xml}]
indent_size = 2

[*.md]
# Markdownでは行末の空白2つが改行を表すため、削除しない
trim_trailing_whitespace = false

[*.sh]
end_of_line = lf
```

### 4-5. プルリクエストのテンプレートを作成する

`.github/pull_request_template.md` を作成します。プルリクエストの作成時に、この内容があらかじめ入力されます。

```markdown
## 概要

<!-- 何を、なぜ変更したかを書く -->

## 対象の要件ID

<!-- 例: REQ-012。要件に関係しない変更は「なし」と書く -->

## 変更内容

- 

## テスト結果

| 工程 | 絞り込み実行 | 全体実行 |
|---|---|---|
| ソフトウェアテスト | | |
| システム結合 | | |
| システムテスト | | |

- カバレッジ（C1）: 

## 人が確認する項目

<!-- 自動化できなかった確認項目。なければ「なし」と書く -->

## 関連するIssue

<!-- 例: Closes #123 -->
```

### 4-6. コミットしてプルリクエストを作成する

```
git add .gitignore .gitattributes .editorconfig .github/pull_request_template.md
git commit -m "リポジトリの初期設定を追加"
git push -u origin chore/repository-setup
```

GitHubの画面でプルリクエストを作成し、内容を確認してマージします。

## 5. CLAUDE.md を追加する

Claude Code向けの作業ルールを、リポジトリの直下に追加します。
手順4のマージ後に行うので、このプルリクエストからテンプレートが使えます。

`CLAUDE.md` の内容は、あらかじめ用意しておきます。同じ設定のリポジトリを用意する場合は、このリポジトリの [CLAUDE.md](../../CLAUDE.md) をコピーし、リポジトリ名、プロジェクト名、技術構成を自分のプロジェクトに合わせて書き換えてください。

```
git switch main
git pull
git switch -c docs/add-claude-md
# CLAUDE.md をリポジトリの直下にコピーする
git add CLAUDE.md
git commit -m "CLAUDE.md を追加"
git push -u origin docs/add-claude-md
```

GitHubの画面でプルリクエストを作成し、内容を確認してマージします。

マージ後、`CLAUDE.md` の内容がリポジトリの実際の状態と合っていることを確認します。

- [ ] フォルダー構成の記載が、これから作成する構成と一致している
- [ ] 「`main` に直接コミットしない」のルールが、手順3のルールセットで守られている
- [ ] プルリクエストに書く項目が、手順4のテンプレートと一致している

## 6. テストの成功をマージの条件に加える（ワークフロー作成後）

GitHub Actionsのワークフローを作成し、プルリクエストで1回以上実行された後に設定します。
実行されたことのないチェックは、候補に表示されません。

1. **Settings** の左のサイドバーで **Rulesets** → **Rulesets** を開き、手順3で作成したルールセットを開く。
2. **Branch rules** の **Require status checks to pass** をオンにする。
3. **Add checks** で、必須にするチェック（ワークフローのジョブ名）を検索して追加する。
   - ビルド、ソフトウェアテスト、システム結合、システムテストのジョブを追加する。
4. **Require branches to be up to date before merging** は任意。オンにすると、`main` の最新の内容を取り込んでからでないとマージできない。
5. **Save changes** をクリックする。

設定後は、必須のチェックがすべて成功するまでマージボタンが有効になりません。

## 注意点

- ルールセットを一時的に止めたい場合は、削除せずに **Enforcement status** を Disabled に戻します。
- ワークフローのジョブ名を変更すると、必須のチェックの名前と一致しなくなり、マージできなくなります。ジョブ名を変更したときは、手順6の設定も更新してください。
- ルールセットの内容は、リポジトリを閲覧できる人なら誰でも確認できます。

## 次の作業

手順1〜5が終わると、AIエージェントによる開発を始められます。

- [ ] 開発環境の前提を確認する（Python 3.11以上、uv、.NET SDK、Node.js、Claude Code）
- [ ] Spec KitのCLIをインストールする（`uv tool install specify-cli`）
- [ ] クローンしたフォルダーの中で `specify init --here --integration claude` を実行し、Spec Kitを初期化する
  - `specify integration install claude` は、初期化済みのプロジェクトに統合を追加するコマンドなので、ここでは使わない
  - 既存のフォルダーを初期化する際のオプションは、公式ガイド「Existing projects」で確認する
- [ ] Claude Codeで `/speckit-constitution` を実行し、プロジェクトの原則を作成する
- [ ] `/speckit-specify` で初期版の仕様書を作成する
- [ ] ワークフローの作成後、手順6を実施する
