---
status: accepted
date: 2026-12-09
decision-makers: yamadakou
---

# Spec Kit のスクリプトをシェルスクリプトにそろえる

## 背景と課題

Spec Kit は、初期化時にシェルスクリプトか PowerShell のスクリプトのどちらかを導入する。指定しない場合、Windows では PowerShell のスクリプトが自動で選ばれ、対話式のターミナルではどちらにするかを質問される。開発する PC（Windows）と GitHub Actions（Linux）で、どちらにそろえるか。

## 判断の観点

* 開発する PC と GitHub Actions で、同じスクリプトを使えること
* 初期化の結果が、実行する環境によって変わらないこと

## 検討した選択肢

* 指定せず、Spec Kit の既定に任せる
* PowerShell のスクリプト（`--script ps`）にそろえる
* シェルスクリプト（`--script sh`）にそろえる

## 決定

選んだ選択肢: 「シェルスクリプト（`--script sh`）にそろえる」。理由: GitHub Actions は Linux で動き、Windows の Claude Code も Git for Windows の Git Bash を使うため。

### 影響

* 良い点: 開発する PC と GitHub Actions で同じスクリプトを使える。
* 良い点: 初期化の結果が環境によって変わらない。
* 悪い点: Windows では Git for Windows が必須になる。
* 悪い点: シェルスクリプトの改行コードが CRLF になると動かないため、`.gitattributes` で LF に固定する必要がある（`*.sh text eol=lf`）。

## 補足情報

* 経緯: Claude が Spec Kit の初期化を試した結果から提案し、筆者が採用した。GitHub Actions の Windows ランナーで、シェルスクリプトが LF のまま保たれ、Git Bash で読み込めることを確かめた。
* 関連: [リポジトリの作成手順と初期設定](../setup/repository-setup.md#spec-kitを導入する)、[開発環境の構築手順](../setup/dev-environment.md)
