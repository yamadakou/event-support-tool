---
status: accepted
date: 2026-12-09
decision-makers: yamadakou
---

# Spec Kit のコマンドは人が実行し、スキルを人だけが呼び出せる設定にする

## 背景と課題

Spec Kit は、仕様書、計画、タスク、実装の順に工程を進める。AI エージェントが自分の判断で次の工程に進むと、人が各工程の成果物を確かめる機会がなくなる。Spec Kit のスキルは、既定では AI エージェントからも呼び出せる。工程を誰が進めるか。

## 判断の観点

* 工程ごとに、人が成果物を確かめられること
* ルールを書くだけでなく、仕組みでも守れること

## 検討した選択肢

* AI エージェントにも Spec Kit のコマンドを実行させる
* 人が実行するルールを `CLAUDE.md` に書くだけにする
* ルールに加え、Spec Kit の初期化時にスキルを人だけが呼び出せる設定にする

## 決定

選んだ選択肢: 「ルールに加え、Spec Kit の初期化時にスキルを人だけが呼び出せる設定にする」。

* `CLAUDE.md` に「Spec Kit のコマンドは人が実行する。各工程が終わったら報告して止まる」と書く。
* Spec Kit の初期化で `--integration-options="--no-model-invocation"` を指定し、コアコマンドのスキルに `disable-model-invocation: true` を設定する。

### 影響

* 良い点: AI エージェントが自分の判断で次の工程に進むことを、ルールと仕組みの両方で防げる。
* 良い点: 工程の区切りで、人が成果物を確かめる。
* 悪い点: 工程を進めるたびに、人がコマンドを実行する手間がかかる。
* 悪い点: 拡張機能のスキルは、この設定の対象外で、AI エージェントから呼び出せるままである。

## 補足情報

* 経緯: 人がコマンドを実行するルールは、Claude が `CLAUDE.md` の案として示し、筆者が確定した。スキルを人だけが呼び出せる設定にすることは、Claude が `CLAUDE.md` を見直したときの改善点として提案し、筆者が採用した。Spec Kit CLI 1.4.9 で、Linux と Windows（GitHub Actions のランナー）の両方で、9つのスキルすべてに設定されることを確かめた（指定しない場合は `false`）。
* 関連: [CLAUDE.md の「Spec Kitの使い方」](../../CLAUDE.md)、[リポジトリの作成手順と初期設定](../setup/repository-setup.md#spec-kitを導入する)、[Spec Kit の Claude Code 統合](https://github.github.io/spec-kit/integrations/claude.html)
