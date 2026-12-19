#!/usr/bin/env bash
# Claude Code のトークン使用量を、テレメトリー（Prometheus 形式）から読み取って Markdown の表で出力する。
#
# 前提: 開発環境の構築手順（docs/setup/dev-environment.md）の「6. Claude Code」にある「トークン数を計測できるようにする」の設定。
# Claude Code を起動している間だけ値を読める。終了すると値は消える。
#
# 使い方:
#   bash scripts/token-usage.sh                 # http://127.0.0.1:9464/metrics から読む
#   bash scripts/token-usage.sh --url <URL>     # 読み取り先を変える
#   bash scripts/token-usage.sh --file <ファイル> # 保存しておいた出力から読む（確認用。- は標準入力）
#
# 出力には、メールアドレスやアカウントID などの個人を特定できる情報を含めない。
# セッションIDは先頭8文字だけを表示する。サブエージェントの名前（agent_name）は、利用者が付けた名前が
# 含まれることがあるため表示しない（用途は query_source だけで分ける）。
set -euo pipefail

url="http://127.0.0.1:9464/metrics"
file=""

while [ $# -gt 0 ]; do
  case "$1" in
    --url|--file)
      if [ $# -lt 2 ] || [ -z "$2" ]; then echo "$1 には値を指定してください。" >&2; exit 64; fi
      if [ "$1" = "--url" ]; then url="$2"; else file="$2"; fi
      shift 2 ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "不明なオプション: $1" >&2; exit 64 ;;
  esac
done

if [ -n "$file" ]; then
  if [ "$file" != "-" ] && { [ ! -f "$file" ] || [ ! -r "$file" ]; }; then
    echo "ファイルを読み取れませんでした（$file）。" >&2
    exit 2
  fi
  metrics=$(cat "$file")
else
  if ! metrics=$(curl -fs --max-time 5 "$url"); then
    echo "トークン数を読み取れませんでした（$url）。" >&2
    echo "Claude Code が起動しているか、テレメトリーの設定があるかを確認してください。" >&2
    exit 2
  fi
fi

printf '%s\n' "$metrics" | awk '
  # ラベル名の前が { か , の場合だけ一致させる（type が terminal_type に一致しないように）
  function label(line, key,    m) {
    if (match(line, "[{,]" key "=\"[^\"]*\"")) {
      m = substr(line, RSTART + length(key) + 3, RLENGTH - length(key) - 4)
      return m
    }
    return ""
  }
  # ラベルの { } の閉じ括弧より後ろ（値と、あればタイムスタンプや exemplar）を返す。
  # ラベルの値の中の } や \" で取り違えないように、引用符の内側を読み飛ばす
  function after_labels(line,    i, n, c, inq) {
    n = length(line); inq = 0
    for (i = index(line, "{") + 1; i <= n; i++) {
      c = substr(line, i, 1)
      if (inq) { if (c == "\\") i++; else if (c == "\"") inq = 0 }
      else if (c == "\"") inq = 1
      else if (c == "}") return substr(line, i + 1)
    }
    return ""
  }
  # Markdown の表の区切りと同じ | を、表の中で文字として表示されるようにする
  function md(s) {
    gsub(/\|/, "\\|", s)
    return s
  }
  function fmt(n,    s, r) {
    # %d は awk の実装によって 2147483647 を超える値を丸めるため、%.0f で整数として出す
    s = sprintf("%.0f", n); r = ""
    while (length(s) > 3) { r = "," substr(s, length(s) - 2) r; s = substr(s, 1, length(s) - 3) }
    return s r
  }
  # 改行が CRLF のファイルでも読めるように、行末の CR を取り除く
  { sub(/\r$/, "") }
  /^claude_code_token_usage(_tokens)?_total\{/ {
    sid = label($0, "session_id"); if (sid == "") sid = "(なし)"
    model = label($0, "model")
    src = label($0, "query_source")
    type = label($0, "type")
    # 値はラベルの } の直後の項目。行末にタイムスタンプが付いていても値として扱わない
    split(after_labels($0), f, " ")
    # NaN や +Inf など、数値として読めない値は集計せずに知らせる
    if (f[1] !~ /^[-+]?([0-9]+[.]?[0-9]*|[.][0-9]+)([eE][-+]?[0-9]+)?$/) {
      print "数値として読めない値を集計から除きました: " f[1] > "/dev/stderr"
      skipped++
      next
    }
    value = f[1] + 0
    key = sid SUBSEP model SUBSEP src
    if (!(key in seen)) { seen[key] = 1; order[++n] = key }
    if (!(sid in sseen)) { sseen[sid] = 1; sorder[++ns] = sid }
    v[key, type] += value
    found = 1
  }
  END {
    if (!found && skipped) {
      print "数値として読めるトークン数の値がありませんでした。" > "/dev/stderr"
      exit 3
    }
    if (!found) {
      print "トークン数の値が見つかりませんでした。Claude Code で1回以上やり取りしてから実行してください。" > "/dev/stderr"
      exit 3
    }
    for (i = 1; i <= ns; i++) {
      sid = sorder[i]
      printf "### セッション %s\n\n", md(substr(sid, 1, 8))
      print "| モデル | 用途 | 入力 | 出力 | キャッシュ読み込み | キャッシュ書き込み | 合計 |"
      print "|---|---|---:|---:|---:|---:|---:|"
      ti = to = tr = tc = 0
      for (j = 1; j <= n; j++) {
        split(order[j], k, SUBSEP)
        if (k[1] != sid) continue
        a = v[order[j], "input"]; b = v[order[j], "output"]
        c = v[order[j], "cacheRead"]; d = v[order[j], "cacheCreation"]
        printf "| %s | %s | %s | %s | %s | %s | %s |\n", md(k[2]), md(k[3]), fmt(a), fmt(b), fmt(c), fmt(d), fmt(a + b + c + d)
        ti += a; to += b; tr += c; tc += d
      }
      printf "| **合計** | | **%s** | **%s** | **%s** | **%s** | **%s** |\n\n", fmt(ti), fmt(to), fmt(tr), fmt(tc), fmt(ti + to + tr + tc)
    }
  }
'
