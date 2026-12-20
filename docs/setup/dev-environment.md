# event-support-tool 開発環境の構築手順

このリポジトリで開発を始めるために、Windows上で開発環境を用意する手順です。
開発に参加する人や記事の読者が、それぞれのPCで行います。リポジトリそのものの作成手順は、[リポジトリの作成手順と初期設定](repository-setup.md)にあります。

各ツールの手順は、2026年12月時点の公式ドキュメントに基づいています。参考にした資料は、各節の末尾の「参考」と、文書の最後の「[参考資料](#参考資料)」にまとめています。

コマンドで実行する手順は、GitHub ActionsのWindowsランナーで実際に実行して確かめました（「[確認した環境](#確認した環境)」を参照）。画面からのインストール、Claude Codeへのサインイン、Windows 10やWindows 11のPCでの動作は、まだ確かめていません。手順と違う点が見つかった場合は、この手順書に追記します。

## 前提

- Windows 10 version 1809以降、またはWindows 11
- Claude Codeを使うための、Claudeの有償プラン（または Claude Console のAPI従量課金）
- GitHubのアカウント

## 全体の一覧

| 順序 | ツール | 用途 | 必要になる時期 |
|---|---|---|---|
| 1 | Git for Windows | Gitの操作、Claude CodeとSpec Kitが使うGit Bash | 最初 |
| 2 | Visual Studio 2026 と .NET 10 SDK | サーバー（ASP.NET Core Web API）の開発 | 最初 |
| 3 | Node.js（LTS版） | Webクライアント（React + TypeScript）の開発、システムテスト（Playwright） | 最初 |
| 4 | uv | Spec KitのCLIのインストールと実行 | 最初 |
| 5 | Spec KitのCLI | 仕様駆動開発 | 最初 |
| 6 | Claude Code（トークン数の計測の設定を含む） | AIエージェント | 最初 |
| 7 | EF Coreのツール（dotnet-ef） | データベースのマイグレーション | サーバーのプロジェクト作成後 |
| 8 | VS Code と EditorConfig の拡張機能 | Webクライアントの編集（任意） | 必要に応じて |
| 9 | SQL Server と、必要に応じてコンテナの実行環境 | データベース、システム結合 | `/speckit-plan` で方式を決めた後 |

コマンドは、特に記載がない限りPowerShellで実行します。インストールのたびに、新しいターミナルを開いてから確認のコマンドを実行してください（環境変数 `PATH` の変更を反映するため）。

## 1. Git for Windows

[Git for Windows](https://git-scm.com/downloads/win) のインストーラーをダウンロードして実行します。設定は初期値のままで構いません。

Claude Codeは、Git for WindowsがあればGit BashをBashツールとして使い、ない場合はPowerShellでコマンドを実行します。このリポジトリでは、Spec Kitのスクリプトをシェルスクリプト（`--script sh`）で導入するため、Git for Windowsを**必ずインストール**します。

確認:

```
git --version
```

参考:

- [Git for Windows のダウンロード](https://git-scm.com/downloads/win)
- [Claude Code のセットアップ](https://code.claude.com/docs/ja/setup)（Git for Windows がある場合とない場合の違い）

## 2. Visual Studio 2026 と .NET 10 SDK

[Visual Studio のインストール手順](https://learn.microsoft.com/ja-jp/visualstudio/install/install-visual-studio)に従い、Visual Studio 2026 をインストールします。ワークロードの選択では、**ASP.NET と Web 開発**を選びます。

.NET 10 は Visual Studio 2026（version 18.0 以降）が対応しています。Visual Studio のワークロードには .NET が含まれるため、通常は .NET SDK を別にインストールする必要はありません。Visual Studio を使わない場合は、[.NET 10.0 のダウンロード](https://dotnet.microsoft.com/download/dotnet/10.0)から SDK をインストールします。

確認（一覧に `10.` で始まる SDK があること）:

```
dotnet --list-sdks
```

.NET 11 など、より新しい SDK も入っている場合、`dotnet` コマンドは既定で最も新しい SDK を使います。このリポジトリで .NET 10 の SDK に固定するかどうか（`global.json` の追加）は、`/speckit-plan` で決めます。

参考:

- [Visual Studio のインストール](https://learn.microsoft.com/ja-jp/visualstudio/install/install-visual-studio)
- [Windows に .NET をインストールする](https://learn.microsoft.com/ja-jp/dotnet/core/install/windows)（Visual Studio のバージョンと .NET の対応）
- [.NET 10.0 のダウンロード](https://dotnet.microsoft.com/download/dotnet/10.0)

## 3. Node.js（LTS版）

[Node.js のダウンロードページ](https://nodejs.org/ja/download)から、LTS版をインストールします。2026年12月時点では、Node.js 26 が LTS です。

確認:

```
node -v
npm -v
```

参考:

- [Node.js のリリース](https://nodejs.org/about/releases/)（LTS の状態）

## 4. uv

Spec KitのCLIは、Pythonのパッケージ管理ツールである uv でインストールします。PowerShellで次のどちらかを実行します。

```
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

または、WinGet を使う場合:

```
winget install --id=astral-sh.uv -e
```

Spec Kitには Python 3.11 以上が必要です。uv は、必要な Python がPC上で見つからない場合、自動でダウンロードします。そのため、Python を別にインストールする必要はありません。すでに Python 3.11 以上がインストールされていれば、それが使われます。

Windowsランナーで、PCにある Python を使わない設定にして Spec KitのCLI を実行したところ、uv が Python を自動でダウンロードして実行できました。

確認:

```
uv --version
```

参考:

- [Installing uv - Spec Kit Documentation](https://github.github.io/spec-kit/install/uv.html)
- [Installing uv - uv](https://docs.astral.sh/uv/getting-started/installation/)
- [Python versions - uv](https://docs.astral.sh/uv/concepts/python-versions/)（Python の自動ダウンロード）

## 5. Spec KitのCLI

```
uv tool install specify-cli
```

確認（`CLI Version` にバージョンが表示されること）:

```
specify version
```

このリポジトリの手順は、Spec KitのCLI 1.4.9で確認しています。リポジトリへのSpec Kitの導入（`specify init`）は、[リポジトリの作成手順と初期設定](repository-setup.md#spec-kitを導入する)で行います。

参考:

- [Installation - Spec Kit Documentation](https://github.github.io/spec-kit/installation.html)

## 6. Claude Code

PowerShellで次のコマンドを実行します。管理者として実行する必要はありません。

```
irm https://claude.ai/install.ps1 | iex
```

インストール先は `%USERPROFILE%\.local\bin\claude.exe` です（uv と同じフォルダー）。インストール後、新しいターミナルを開いて `claude` を実行し、画面の案内に従ってサインインします。

確認:

```
claude --version
claude doctor
```

### トークン数を計測できるようにする

記事用の作業記録（`docs/article-log.md`）に、工程ごとのトークン数を残すための設定です。Claude Code のテレメトリー（OpenTelemetry）を有効にし、トークン数を手元の PC だけで読める形式（Prometheus 形式）で出します。外部のサーバーには送りません。

`%USERPROFILE%\.claude\settings.json` に次の内容を追加します。ファイルがすでにある場合は、`env` の中に3行を足します。

```json
{
  "env": {
    "CLAUDE_CODE_ENABLE_TELEMETRY": "1",
    "OTEL_METRICS_EXPORTER": "prometheus",
    "OTEL_EXPORTER_PROMETHEUS_HOST": "127.0.0.1"
  }
}
```

リポジトリの `.claude/settings.json` に書いても、出力先の設定は無視されます。必ず個人の `settings.json` に書きます。

`OTEL_EXPORTER_PROMETHEUS_HOST` は、値を読めるのをこの PC だけに限る設定です（理由は [ADR-0009](../decisions/0009-measure-token-usage-with-telemetry.md)）。

確認（Claude Code を起動して1回やり取りした後、起動したまま別の PowerShell で実行）:

```
curl.exe -s http://127.0.0.1:9464/metrics | Select-String "claude_code_token"
```

`type="input"` や `type="output"` が付いた行が表示されれば、設定できています。

工程ごとの集計は、リポジトリの `scripts/token-usage.sh` で行います（Git Bash で実行）。モデル別・用途別（メインの会話、補助的な処理、サブエージェント）に、入力、出力、キャッシュ読み込み、キャッシュ書き込みのトークン数を表にします。

```
bash scripts/token-usage.sh
```

注意:

- **値は Claude Code を終了すると消えます。** 工程ごとに Claude Code を起動し直し、工程の終わりに、終了する前に集計します。
- **Claude Code を同時に複数起動しないでください。** 出力に使うポート（9464）がぶつかります。
- **生の出力には個人情報が含まれます。** メールアドレス、アカウント ID、組織 ID が含まれ、メールアドレスは設定で外せません。生の出力をリポジトリや記事に貼らず、個人情報を含まない `scripts/token-usage.sh` の出力を使います。
- **ほかの PC から読めないことを確かめてください。** 次のコマンド（PowerShell）で、待ち受けているアドレスを確認できます。`LISTENING` の行のアドレスが `127.0.0.1:9464` であれば、この PC からしか読めません。`0.0.0.0:9464` や `[::]:9464` が表示された場合は、`OTEL_EXPORTER_PROMETHEUS_HOST` の設定が反映されていません。設定を見直し、Claude Code を起動し直してください。Windows ファイアウォールが接続の許可を求めた場合も、許可しないでください。

  ```
  netstat -ano | findstr :9464
  ```

- **金額は記録しません。** Claude Code が出す金額は定価で計算した見積もりで、契約しているプランの請求とは結びつかないためです（[ADR-0009](../decisions/0009-measure-token-usage-with-telemetry.md)）。

この設定は、2026年12月19日に、契約しているプランと Claude Code 2.1.353 で値が出ることを確かめました（このときは `OTEL_EXPORTER_PROMETHEUS_HOST` を設定していません）。

待ち受けるアドレスは、同じ日に Web版のクラウド環境（Linux、Claude Code 2.1.353）で確かめました。ポートがぶつからないように、`OTEL_EXPORTER_PROMETHEUS_PORT` でポートを変えて Claude Code をもう1つ起動しています。待ち受けるアドレスは `/proc/net/tcp` で、読めるかどうかはコンテナの外向きのアドレスに接続して確かめました。

- `OTEL_EXPORTER_PROMETHEUS_HOST` を指定しない場合（ポート 9473）: `0.0.0.0` で待ち受け、コンテナの外向きのアドレスからも読めました。
- `127.0.0.1` を指定した場合（ポート 9474、9475）: `127.0.0.1` だけで待ち受け、外向きのアドレスからは読めませんでした。`bash scripts/token-usage.sh --url http://127.0.0.1:9475/metrics` で表が出ることも確かめました。

Windows で同じように待ち受けるか、`netstat` にどう表示されるかは、まだ確かめていません。

#### Web版の Claude Code で計測する場合

Web版（claude.ai/code）の Claude Code は、クラウドのコンテナで動きます。`settings.json` の代わりに、クラウド環境の環境変数に同じ3つを設定します。

1. セッションのタイトルバーにあるクラウド環境のメニューを開き、使っている環境の **Edit** を選ぶ。
2. 環境変数に次の3行を追加して保存する。

   ```
   CLAUDE_CODE_ENABLE_TELEMETRY=1
   OTEL_METRICS_EXPORTER=prometheus
   OTEL_EXPORTER_PROMETHEUS_HOST=127.0.0.1
   ```

3. 新しいセッションを始める（環境変数は、セッションの開始時に反映されます）。

Web版には自分で操作できるターミナルがないため、集計は Claude Code に依頼して実行してもらいます。

```
bash scripts/token-usage.sh を実行して、結果を表示してください。
```

注意（上の注意に加えて）:

- 上の注意のうち、`netstat` での確認は Windows の手順です。Web版のコンテナには `netstat` も `ss` もないため、代わりに次の2つを確かめます。Web版で設定しなかったときに `0.0.0.0` で待ち受けたことは、上の「待ち受けるアドレス」で確かめています。
  - 環境の設定画面で、`OTEL_EXPORTER_PROMETHEUS_HOST=127.0.0.1` が設定されていること。
  - 待ち受けているアドレス。Claude Code に次のコマンドを実行してもらいます。9464 番ポート（16進数で `24F8`）の行が `0100007F:24F8`（`127.0.0.1`）であれば、設定が反映されています。`00000000:24F8`（`0.0.0.0`）であれば、反映されていません。`24F8` の行がなければ、テレメトリーの設定そのものが反映されていません（このときは `bash scripts/token-usage.sh` も表を出しません）。このコマンドはテレメトリーの値を読まないため、個人情報は表示されません。

    ```
    awk 'NR>1 && $4=="0A" {print $2}' /proc/net/tcp
    ```

- **生の出力を Claude Code に表示させないでください。** `curl` で生の出力を表示させると、メールアドレスなどの個人情報が会話に残ります。確認が必要なときは、`claude_code_token` を含む行の件数だけを数えるように依頼します。
- **環境変数は、その環境を使うすべてのセッションに適用されます。** 計測が不要な環境には設定しないでください。
- **コマンドから見える環境変数と、実際の設定が一致しないことがあります。** 確かめたときは、Claude Code に `env` で確認させると `OTEL_METRICS_EXPORTER` が表示されませんでしたが、環境には設定されており、値も読めました。設定できているかは、`bash scripts/token-usage.sh` で表が出るかで判断します。
- 値が消える時期（コンテナが回収された後や、セッションを再開したとき）は、まだ確かめていません。工程の終わりに、続けて集計してください。

この設定は、2026年12月19日に、契約しているプランと Web版の Claude Code 2.1.353 で、`bash scripts/token-usage.sh` の表が出る（終了コード 0）ことを確かめました。このときは `OTEL_EXPORTER_PROMETHEUS_HOST` を設定していませんでした。設定した状態で、既定のポート（9464）のまま表が出るかは、まだ確かめていません（別のポートで確かめた結果は、上の「待ち受けるアドレス」を参照）。

参考:

- [Claude Code のセットアップ](https://code.claude.com/docs/ja/setup)
- [Claude Code on the web - Claude Code Docs](https://code.claude.com/docs/en/claude-code-on-the-web)（クラウド環境の環境変数）
- [Monitoring - Claude Code Docs](https://code.claude.com/docs/en/monitoring-usage)（テレメトリーの設定、トークン数の値と属性）
- [Manage costs effectively - Claude Code Docs](https://code.claude.com/docs/en/costs)（`/usage` と見積もり額の扱い）

## 7. EF Coreのツール（dotnet-ef）

`CLAUDE.md` の「よく使うコマンド」にある `dotnet ef` を使うためのツールです。サーバーのプロジェクトを作成した後に必要になります。

```
dotnet tool install --global dotnet-ef --version "10.*"
```

技術構成の .NET 10 と EF Core 10 に合わせるため、10 系を指定します。バージョンを指定しないと最新版が入ります。Windowsランナーでは、.NET 11 の SDK が入っていたため、EF Core 11 用のツール（11.0.1）が入りました。

すでにインストール済みの場合は、更新します。

```
dotnet tool update --global dotnet-ef --version "10.*"
```

確認:

```
dotnet ef
```

参考:

- [Entity Framework Core ツールのリファレンス - .NET Core CLI](https://learn.microsoft.com/ja-jp/ef/core/cli/dotnet)

## 8. VS Code と EditorConfig の拡張機能（任意）

Webクライアントの編集に VS Code を使う場合にインストールします。リポジトリの `.editorconfig` を反映させるため、EditorConfig の拡張機能も入れます。Visual Studio は `.editorconfig` に標準で対応しているため、拡張機能は不要です。

参考:

- [Visual Studio Code](https://code.visualstudio.com/)
- [EditorConfig](https://editorconfig.org/)（対応しているエディターと、拡張機能が必要なエディター）

## 9. SQL Server とコンテナの実行環境（方式を決めた後に追記）

データベースは SQL Server を使います。開発用とシステム結合用のデータベースをどう用意するかは、`/speckit-plan` で決めます。決めた後に、この節へ手順を追記します。

候補は次のとおりです。

| 方式 | 内容 | 必要なもの |
|---|---|---|
| SQL Server 2025 Developer | 本番以外の開発とテストに使える無償のエディション | Windows へのインストール |
| SQL Server 2025 Express（LocalDB） | 開発者向けの軽量な実行環境。SQL Server 2025 では Express に含まれる | Windows へのインストール |
| コンテナ（Testcontainers など） | テストのたびに SQL Server のコンテナを起動し、終了後に破棄する | Docker API 互換のコンテナ実行環境（Docker Desktop など） |

`CLAUDE.md` では、システム結合で SQL Server を使い、SQLite やインメモリのプロバイダーで代用しないと決めています。GitHub Actions でもシステム結合を実行するため、コンテナ方式が候補になります。

参考:

- [Microsoft SQL Server のダウンロード](https://www.microsoft.com/ja-jp/sql-server/sql-server-downloads)
- [SQL Server Express LocalDB](https://learn.microsoft.com/ja-jp/sql/database-engine/configure-windows/sql-server-express-localdb)
- [Testing an ASP.NET Core web app with Testcontainers - Docker Docs](https://docs.docker.com/guides/testcontainers-dotnet-aspnet-core/)

## 確認のまとめ

新しいターミナルを開き、次のコマンドがすべてエラーなく実行できれば、開発を始められます。

```
git --version
dotnet --list-sdks
node -v
npm -v
uv --version
specify version
claude --version
```

`dotnet ef` はサーバーのプロジェクト作成後、SQL Server とコンテナの実行環境は `/speckit-plan` の後に確認します。

## 確認した環境

コマンドで実行する手順（1〜7 と「確認のまとめ」）と、[Spec Kitの導入](repository-setup.md#spec-kitを導入する)を、2026年12月9日に GitHub Actions の Windows ランナーで実行し、すべて成功しました。

| 項目 | 内容 |
|---|---|
| ランナー | `windows-latest`（イメージ: windows-2025-vs2026、Windows Server 2025、OS バージョン 10.0.26100） |
| Git / Git Bash | 2.56.1.windows.1 / 5.3.15 |
| .NET SDK | 10.0.405 |
| Node.js / npm | v26.14.0 / 11.21.3 |
| uv | 0.13.13 |
| Python | 3.15.2（uv が自動でダウンロード） |
| Spec KitのCLI | 1.4.9 |
| Claude Code | 2.1.340 |
| dotnet-ef | 10.0.16 |

Git for Windows、.NET SDK、Node.js はランナーに最初から入っているため、確認のコマンドだけを実行しています。uv、Spec KitのCLI、Claude Code、dotnet-ef は、この手順書のコマンドでインストールしました。

この確認には、ワークフロー `.github/workflows/verify-windows-setup.yml`（手順書の確認（Windows））を使いました。ツールが更新されたときや、この手順書を変更したときは、リポジトリの **Actions** タブでこのワークフローを選び、**Run workflow** を押すと同じ確認ができます。結果に応じて、この表を更新してください。

## 次の作業

- リポジトリをクローンする。
- [リポジトリの作成手順と初期設定](repository-setup.md#spec-kitを導入する)に従い、リポジトリにSpec Kitを導入する（初回のみ）。

## 参考資料

| 資料 | この手順書で参照した内容 |
|---|---|
| [Git for Windows のダウンロード](https://git-scm.com/downloads/win) | Git for Windows のインストーラー |
| [Visual Studio のインストール](https://learn.microsoft.com/ja-jp/visualstudio/install/install-visual-studio) | Visual Studio のインストールとワークロードの選択 |
| [Windows に .NET をインストールする](https://learn.microsoft.com/ja-jp/dotnet/core/install/windows) | Visual Studio のバージョンと .NET の対応 |
| [.NET 10.0 のダウンロード](https://dotnet.microsoft.com/download/dotnet/10.0) | .NET 10 SDK |
| [Node.js のリリース](https://nodejs.org/about/releases/) | LTS 版の状態 |
| [Installing uv - Spec Kit Documentation](https://github.github.io/spec-kit/install/uv.html) | Windows での uv のインストール |
| [Installing uv - uv](https://docs.astral.sh/uv/getting-started/installation/) | uv のインストール方法 |
| [Python versions - uv](https://docs.astral.sh/uv/concepts/python-versions/) | Python の自動ダウンロード |
| [Installation - Spec Kit Documentation](https://github.github.io/spec-kit/installation.html) | Spec Kit の CLI のインストール |
| [Claude Code のセットアップ](https://code.claude.com/docs/ja/setup) | Windows でのインストール、Git for Windows との関係 |
| [Monitoring - Claude Code Docs](https://code.claude.com/docs/en/monitoring-usage) | テレメトリーの設定、トークン数の値と属性 |
| [Manage costs effectively - Claude Code Docs](https://code.claude.com/docs/en/costs) | `/usage` と見積もり額の扱い |
| [Claude Code on the web - Claude Code Docs](https://code.claude.com/docs/en/claude-code-on-the-web) | Web版のクラウド環境の環境変数 |
| [Entity Framework Core ツールのリファレンス](https://learn.microsoft.com/ja-jp/ef/core/cli/dotnet) | dotnet-ef のインストール |
| [EditorConfig](https://editorconfig.org/) | エディターの対応状況 |
| [Microsoft SQL Server のダウンロード](https://www.microsoft.com/ja-jp/sql-server/sql-server-downloads) | SQL Server 2025 の Developer と Express |
| [SQL Server Express LocalDB](https://learn.microsoft.com/ja-jp/sql/database-engine/configure-windows/sql-server-express-localdb) | LocalDB と Express の関係 |
| [Testing an ASP.NET Core web app with Testcontainers](https://docs.docker.com/guides/testcontainers-dotnet-aspnet-core/) | SQL Server のコンテナを使ったシステム結合 |
| [AI駆動開発を学ぶための公式サイト・学習サイトまとめ（Qiita）](https://qiita.com/hamu502/items/5bce79b00060abf67b5d) | Claude Code に必要なプラン、Windows での Git for Windows の推奨 |
