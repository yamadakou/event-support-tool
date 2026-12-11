---
status: accepted
date: 2026-12-09
decision-makers: yamadakou
---

# React + TypeScript と ASP.NET Core Web API、EF Core、SQL Server で構成する

## 背景と課題

学習用のイベント開催支援ツールを、どの技術で作るか。学習用でも、実際の業務で使う構成に近いほうが、仕様変更が設計・プログラム・テストのどこに及ぶかを確かめる題材として役に立つ。

## 判断の観点

* 実業務に近い構成であること
* 1つの仕様変更が、クライアント、サーバー、データベースにまたがって影響すること（影響範囲を要件 ID で追えるかを確かめるため）
* 筆者の得意分野（C#、.NET、SQL Server）を生かせること
* 読者が手元で動かせること

## 検討した選択肢

* ASP.NET Core の Web アプリ1つと SQLite で作る
* Web クライアントを React + TypeScript、サーバーを ASP.NET Core Web API、データアクセスを EF Core、データベースを SQL Server とする
* 上と同じ構成で、データベースを PostgreSQL とする

## 決定

選んだ選択肢: 「Web クライアントを React + TypeScript、サーバーを ASP.NET Core Web API、データアクセスを EF Core、データベースを SQL Server とする」。理由: 実業務に近く、クライアントとサーバーが分かれることで、1つの仕様変更が複数の層にまたがるため。データベースは、筆者の得意分野とこれまでの記事とのつながりから SQL Server とした。

あわせて次のように決めた。

* クライアントとサーバーは別プロジェクトとし、やり取りは Web API だけで行う。業務ルールの判定はサーバー側で行う。
* API の契約は、サーバーが生成する OpenAPI の定義を正とする。
* .NET は 10、Web クライアントは Vite と TypeScript の strict モードを使う。
* テストは、サーバーが xUnit、クライアントが Vitest + React Testing Library、システム結合が `WebApplicationFactory`、システムテストが Playwright とする。

### 影響

* 良い点: 仕様変更の影響が、サーバー、クライアント、データベース、API の契約に分かれて現れ、影響調査の題材になる。
* 悪い点: SQLite に比べて、開発とテストで SQL Server を用意する手間がかかる（[ADR-0004](0004-automate-integration-and-system-tests.md)）。
* 悪い点: 構成が大きくなり、AI エージェントが読むファイルとトークンの消費が増える。

## 補足情報

* 経緯: 最初の下書きでは、Claude が ASP.NET Core の Web アプリ1つと SQLite を仮に置いていた。筆者が「実業務に近いよう」に React + TypeScript、ASP.NET Core Web API、EF Core を指定し、データベースは組み込み型なら SQLite、RDB なら SQL Server か PostgreSQL とした。Claude が SQL Server を仮に選び、筆者が SQL Server で確定した。.NET 10、Vite、テストのフレームワーク、OpenAPI を正とすることは Claude が仮に置いたもので、筆者が「提案の内容で OK」として確定した。
* 関連: [CLAUDE.md の「技術構成」](../../CLAUDE.md)
