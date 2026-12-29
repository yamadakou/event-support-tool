# event-support-tool リポジトリの作成手順と初期設定

GitHubの画面でリポジトリを作成し、開発を始められる状態にするまでの手順です。
この手順どおりに進めると、同じ設定のリポジトリを用意できます。

項目名は2026年12月時点のものです。Settingsのサイドバーのメニュー名と、「Require a pull request before merging」の追加の設定は、実際の画面で確認しています。それ以外の項目名は、各節の「参考」に挙げた公式ドキュメントに基づいているため、画面の表記が少し異なる場合は、近い名前の項目を探してください。

参考にした資料は、各節の末尾の「参考」と、文書の最後の「[参考資料](#参考資料)」にまとめています。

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

- **Public**: 記事で読者に公開するならこちら。標準のGitHubホステッドランナーを使うGitHub Actionsの実行が無料で、手順3のルールセットもGitHub Freeで利用できる。
- **Private**: 開発中は見せたくない場合。後から公開できるが、その間はGitHub Actionsの無料枠の実行時間を消費する。また、ルールセットの利用にGitHub Proなどの有償プランが必要になる。

参考:

- [新しいリポジトリの作成 - GitHub Docs](https://docs.github.com/ja/repositories/creating-and-managing-repositories/creating-a-new-repository)
- [リポジトリのライセンス - GitHub Docs](https://docs.github.com/ja/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository)
- [GitHub Actions の課金について - GitHub Docs](https://docs.github.com/ja/billing/managing-billing-for-your-products/about-billing-for-github-actions)（Publicリポジトリでの無料の条件）
- [ルールセットについて - GitHub Docs](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)（ルールセットを利用できるプラン）

## 2. 作成後の状態を確認する

`main` ブランチに、次の3ファイルがあることを確認します。

| ファイル | 内容 |
|---|---|
| `README.md` | リポジトリ名とDescription |
| `LICENSE` | MIT License |
| `.gitignore` | VisualStudio用のテンプレート |

VisualStudio用の `.gitignore` には `node_modules/`、`bin/`、`obj/`、`TestResults/` は含まれていますが、Webクライアントのビルド出力（`dist/`）やPlaywrightの出力は含まれていません。不足分は手順4で追加します。

参考:

- [VisualStudio.gitignore - github/gitignore](https://github.com/github/gitignore/blob/main/VisualStudio.gitignore)（作成時に選んだテンプレートの元ファイル）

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

初期値から変更するのは「Require a pull request before merging」だけです。

| ルール | 初期値 | 設定 | 目的 |
|---|---|---|---|
| Restrict deletions | オン | オン（変更なし） | `main` ブランチの削除を防ぐ |
| Block force pushes | オン | オン（変更なし） | `main` の履歴の書き換えを防ぐ |
| Require a pull request before merging | オフ | **オン** | `main` への変更をプルリクエスト経由に限定する |
| Require status checks to pass | オフ | オフ（手順6で設定） | テストが成功したプルリクエストだけをマージできるようにする |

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

参考:

- [ルールセットについて - GitHub Docs](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)（利用できるプラン、適用状態）
- [リポジトリのルールセットの作成 - GitHub Docs](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository)（作成の手順、Bypass list、対象ブランチの指定）
- [ルールセットで使用できるルール - GitHub Docs](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)（各ルールの意味と初期値）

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

参考:

- [ファイルを無視する - GitHub Docs](https://docs.github.com/ja/get-started/git-basics/ignoring-files)
- [gitignore - Git Documentation](https://git-scm.com/docs/gitignore)（パターンの書き方、`!` による否定）
- [git-check-ignore - Git Documentation](https://git-scm.com/docs/git-check-ignore)（`-v` の出力と終了ステータス）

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

参考:

- [gitattributes - Git Documentation](https://git-scm.com/docs/gitattributes)（`text`、`eol`、`diff`、`binary` の意味）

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

Visual Studioは `.editorconfig` に標準で対応しています。VS Codeでは、EditorConfigの拡張機能をインストールすると有効になります。

参考:

- [EditorConfig](https://editorconfig.org/)（書式、対応しているエディター）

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

テスト結果の工程名（ソフトウェアテスト、システム結合、システムテスト）は、「参考資料」に挙げたQiitaの記事の表記に合わせています。

参考:

- [リポジトリ用のプルリクエストテンプレートの作成 - GitHub Docs](https://docs.github.com/ja/communities/using-templates-to-encourage-useful-issues-and-pull-requests/creating-a-pull-request-template-for-your-repository)（テンプレートを置ける場所）

### 4-6. コミットしてプルリクエストを作成する

```
git add .gitignore .gitattributes .editorconfig .github/pull_request_template.md
git commit -m "リポジトリの初期設定を追加"
git push -u origin chore/repository-setup
```

続けて、プルリクエストを作成します。次のどちらかで行います。

- **GitHubの画面で作成する場合**: リポジトリのページを開き、プッシュしたブランチについて表示される **Compare & pull request** をクリックする。base が `main` になっていることを確認し、タイトルと説明を書いて **Create pull request** をクリックする。
- **コマンドで作成する場合**（[GitHub CLI](https://cli.github.com/)（`gh`）をインストールし、`gh auth login` でサインイン済みのとき）:

  ```
  gh pr create --base main --web
  ```

  `--web` を付けると、プルリクエストを作成する画面がブラウザーで開きます。タイトルと説明を書いて **Create pull request** をクリックします。

プルリクエストの内容を確認してマージします。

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

手順4-6と同じように、プルリクエストを作成します。テンプレートの「対象の要件ID」には「なし」と書きます。内容を確認してマージします。

マージ後、`CLAUDE.md` の内容がリポジトリの実際の状態と合っていることを確認します。

- [ ] フォルダー構成の記載が、これから作成する構成と一致している
- [ ] 「`main` に直接コミットしない」のルールが、手順3のルールセットで守られている
- [ ] プルリクエストに書く項目が、手順4のテンプレートと一致している

## 6. テストの成功をマージの条件に加える（ワークフロー作成後）

GitHub Actionsのワークフローを作成し、プルリクエストで実行された後に設定します。
必須にするチェックは検索して追加するため、先にワークフローを実行して、チェックがGitHubに記録されている必要があります。

1. **Settings** の左のサイドバーで **Rulesets** → **Rulesets** を開き、手順3で作成したルールセットを開く。
2. **Branch rules** の **Require status checks to pass** をオンにする。
3. **Add checks** で、必須にするチェック（ワークフローのジョブ名）を検索して追加する。
   - ビルド、ソフトウェアテスト、システム結合、システムテストのジョブを追加する。
4. **Require branches to be up to date before merging** は任意。オンにすると、`main` の最新の内容を取り込んでからでないとマージできない。
5. **Save changes** をクリックする。

設定後は、必須のチェックがすべて成功するまでマージボタンが有効になりません。

参考:

- [ルールセットで使用できるルール - GitHub Docs](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)（「Require status checks to pass」の説明）

## 注意点

- ルールセットを一時的に止めたい場合は、削除せずに **Enforcement status** を Disabled に戻します。
- ワークフローのジョブ名を変更すると、必須のチェックの名前と一致しなくなり、マージできなくなります。ジョブ名を変更したときは、手順6の設定も更新してください。
- ルールセットの内容は、リポジトリを閲覧できる人なら誰でも確認できます。

## 次の作業

手順1〜5が終わると、AIエージェントによる開発を始められます。最初に、仕様駆動開発のツールであるSpec Kitを導入します。

### Spec Kitを導入する

この手順は、Spec KitのCLI 1.4.9で、LinuxとWindows（GitHub ActionsのWindowsランナー）の両方で動作を確認しています。バージョンによって、追加されるファイルや表示が異なる場合があります。

1. [開発環境の構築手順](dev-environment.md)に従い、開発環境を用意する。Spec KitのCLI（`specify`）とClaude Codeも、この手順でインストールします。
2. 作業ブランチを作成する。初期化で追加されるファイルを、プルリクエストで確認できるようにするためです。

   ```
   git switch main
   git pull
   git switch -c chore/add-spec-kit
   ```

3. リポジトリの直下で、Spec Kitを初期化する。

   ```
   specify init --here --force --integration claude --integration-options="--no-model-invocation" --script sh
   ```

   - `--here` は、現在のフォルダーを対象にします。
   - `--force` は、空でないフォルダーでの初期化を許可します。Spec Kitが管理するパスに同じ名前のファイルがあると置き換えられる可能性があるため、必ず作業ブランチで実行します。
   - `--integration claude` は、Claude Code用のスキルを `.claude/skills/` に追加します。
   - `--integration-options="--no-model-invocation"` は、コアコマンド（`/speckit-specify` など）のスキルを、人だけが呼び出せる設定にします。各スキルに `disable-model-invocation: true` が書き込まれ、AIエージェントが自分の判断で次の工程に進むことを防げます。`CLAUDE.md` の「Spec Kitのコマンドは人が実行する」というルールを、仕組みでも守るための指定です。
   - 拡張機能のスキルは、この指定をしてもAIエージェントから呼び出せるままです。
   - `--script sh` は、Spec Kitが使うスクリプトをシェルスクリプト（`.specify/scripts/bash/`）にします。指定しない場合、WindowsではPowerShell用のスクリプトが自動で選ばれ、対話式のターミナルではどちらにするか質問されます。GitHub ActionsはLinuxで動き、WindowsのClaude CodeもGit Bashを使うため、`sh` にそろえます。
   - `specify integration install claude` は、初期化済みのプロジェクトに統合を追加するコマンドなので、ここでは使いません。

   Windowsでは、初期化の途中でWindows PowerShell 5.1の対応終了の予定を知らせる表示（PowerShell Support Notice）が出ます。このリポジトリではシェルスクリプト（`--script sh`）を使うため、影響はありません。

   初期化の最後に、`.claude/` を `.gitignore` に追加するよう勧める表示（Agent Folder Security）が出ます。このリポジトリでは、Spec Kitのスキル（`.claude/skills/`）をリポジトリに残す必要があるため、`.claude/` 全体は除外しません。個人用の設定ファイル（`.claude/settings.local.json`）は、手順4で除外済みです。

4. 追加・変更されたファイルを確認する。

   ```
   git status --short
   ```

   既存のファイル（`README.md`、`CLAUDE.md`、`.gitignore` など）は変更されず、次の2つのフォルダーが追加されれば正しく初期化できています。

   | フォルダー | 内容 |
   |---|---|
   | `.claude/skills/` | Claude Code用のスキル9つ（`speckit-constitution`、`speckit-specify`、`speckit-clarify`、`speckit-plan`、`speckit-tasks`、`speckit-analyze`、`speckit-checklist`、`speckit-implement`、`speckit-converge`） |
   | `.specify/` | プロジェクトの原則（`memory/constitution.md`）、テンプレート、スクリプト、Spec Kitの設定。端末ごとの状態ファイルは、Spec Kitが作る `.specify/.gitignore` で除外される |

   スキルに人だけが呼び出せる設定が書き込まれたことは、次のコマンド（PowerShell）で確認します。9つすべてに `disable-model-invocation: true` と表示されれば正しく設定できています（指定しなかった場合は `false` になります）。

   ```
   Select-String -Path .claude/skills/*/SKILL.md -Pattern "disable-model-invocation"
   ```

   Git Bash で確認する場合は、`grep -H "disable-model-invocation" .claude/skills/*/SKILL.md` を実行します。PowerShell には `grep` がないため、PowerShell で実行するとエラーになります。

5. コミットしてプルリクエストを作成する。

   まず、追加したファイルをステージし、コミットされる内容を確認します。

   ```
   git add .claude/skills .specify
   git status --short
   ```

   Windowsで `git add` を実行すると、Markdownなどのファイルについて「LF will be replaced by CRLF」という警告が出ます。手順4で追加した `.gitattributes` によって、リポジトリには LF で保存され、Git for Windows の初期設定では手元のファイルが Windows の改行コード（CRLF）で扱われるという意味なので、問題ありません。シェルスクリプト（`*.sh`）は、手元でも LF のまま保たれます。

   `git status --short` の出力の1文字目は、ステージの状態を表します。1文字目が `A`（追加）、`M`（内容の変更）、`D`（削除）、`R`（名前の変更）などの行のファイルは、コミットに含まれます。1文字目が空白の行と、`??` で始まる行（未追跡のファイル）のファイルは、コミットに含まれません。

   コミットに含まれるファイルが、`.claude/skills/` と `.specify/` の中のものだけであることを確認します。`.claude/settings.local.json` は `.gitignore` で除外されているため、一覧に表示されません。`.claude/skills/` と `.specify/` 以外のファイルが含まれていた場合は、`git restore --staged <ファイル名>` でステージから外し、もう一度 `git status --short` で確認します。

   確認できたら、コミットしてプッシュします。

   ```
   git commit -m "Spec Kit を導入"
   git push -u origin chore/add-spec-kit
   ```

   プッシュした後、[手順4-6](#4-6-コミットしてプルリクエストを作成する)と同じようにプルリクエストを作成します。テンプレートの「対象の要件ID」には「なし」と書きます。内容を確認してマージします。

### Spec Kitの導入後

- [ ] Claude Codeで `/speckit-constitution` を実行し、プロジェクトの原則を作成する
- [ ] `/speckit-specify` で初期版の仕様書を作成する
- [ ] ワークフローの作成後、手順6を実施する

参考:

- [Spec Kit - github/spec-kit](https://github.com/github/spec-kit)（概要、前提条件）
- [開発環境の構築手順](dev-environment.md)（Spec KitのCLIとClaude Codeのインストール）
- [Installation - Spec Kit Documentation](https://github.github.io/spec-kit/installation.html)（初期化コマンドのオプション）
- [How to adopt Spec Kit in an existing project - Spec Kit Documentation](https://github.github.io/spec-kit/how-to/existing-projects.html)（既存のリポジトリへの導入手順。公式ガイド「Existing projects」）
- [Claude Code - Spec Kit Documentation](https://github.github.io/spec-kit/integrations/claude.html)（スキルの配置先、コマンドの呼び出し方、`--no-model-invocation` の指定）
- [Integrations CLI - Spec Kit Documentation](https://github.github.io/spec-kit/integrations/cli.html)（`specify integration` コマンドの前提）

## 参考資料

この手順書で参照した資料の一覧です。

### GitHub

| 資料 | この手順書で参照した内容 |
|---|---|
| [新しいリポジトリの作成](https://docs.github.com/ja/repositories/creating-and-managing-repositories/creating-a-new-repository) | リポジトリ作成時のオプション |
| [リポジトリのライセンス](https://docs.github.com/ja/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository) | ライセンスの選択 |
| [ファイルを無視する](https://docs.github.com/ja/get-started/git-basics/ignoring-files) | `.gitignore` の使い方 |
| [VisualStudio.gitignore](https://github.com/github/gitignore/blob/main/VisualStudio.gitignore) | 作成時に選ぶテンプレートの内容 |
| [ルールセットについて](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets) | 利用できるプラン、適用状態 |
| [リポジトリのルールセットの作成](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository) | ルールセットの作成手順 |
| [ルールセットで使用できるルール](https://docs.github.com/ja/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets) | 各ルールの意味と初期値 |
| [リポジトリ用のプルリクエストテンプレートの作成](https://docs.github.com/ja/communities/using-templates-to-encourage-useful-issues-and-pull-requests/creating-a-pull-request-template-for-your-repository) | テンプレートの配置場所 |
| [GitHub Actions の課金について](https://docs.github.com/ja/billing/managing-billing-for-your-products/about-billing-for-github-actions) | Publicリポジトリでの無料の条件 |

### Git、エディター

| 資料 | この手順書で参照した内容 |
|---|---|
| [gitignore](https://git-scm.com/docs/gitignore) | パターンの書き方、`!` による否定 |
| [git-check-ignore](https://git-scm.com/docs/git-check-ignore) | 除外の判定方法、`-v` の出力 |
| [gitattributes](https://git-scm.com/docs/gitattributes) | 改行コードと差分表示の属性 |
| [EditorConfig](https://editorconfig.org/) | `.editorconfig` の書式、対応エディター |

### Spec Kit

| 資料 | この手順書で参照した内容 |
|---|---|
| [github/spec-kit](https://github.com/github/spec-kit) | 概要、前提条件、コマンドの順序 |
| [Installation](https://github.github.io/spec-kit/installation.html) | CLIのインストール、初期化コマンド |
| [How to adopt Spec Kit in an existing project](https://github.github.io/spec-kit/how-to/existing-projects.html) | 既存のリポジトリへの導入手順 |
| [Claude Code（Integrations）](https://github.github.io/spec-kit/integrations/claude.html) | Claude Codeでのスキルの配置先、モデルからの呼び出しの無効化 |
| [Integrations CLI](https://github.github.io/spec-kit/integrations/cli.html) | `specify integration` コマンドの前提 |

### Qiitaの記事（@hamu502）

| 記事 | この手順書で参照した内容 |
|---|---|
| [V字型モデルの各工程をAI駆動開発で進めるための学習サイトまとめ ～要件定義から運用テストまで～](https://qiita.com/hamu502/items/a6b6f26edebe3ea880e4) | 工程名の表記（ソフトウェアテスト、システム結合、システムテスト） |
| [仕様書の変更からテスト・レビューまでをAIに任せるための学習サイトまとめ ～仕様駆動開発とトレーサビリティ～](https://qiita.com/hamu502/items/13bc9d7fa232b5539b0d) | 要件ID、プルリクエストとIssueの連携（`Closes #123`） |
