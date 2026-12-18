#!/usr/bin/env bash
#
# 芋づる (imozuru) スキルを Claude Code に入れるセットアップ (macOS / Linux)
#   スキル本体: https://github.com/MaryCache/imozuru (MIT License)
#
#   bash scripts/setup-imozuru.sh            … ~/.claude/skills に入れる (どのフォルダでも /imozuru が使える)
#   bash scripts/setup-imozuru.sh --project  … このリポジトリの .claude/skills を最新版で上書きする
#
#   2 回目以降に実行すると、clone 先を git pull して最新版に更新します。
#   clone 先は環境変数 IMOZURU_SRC で変えられます (既定: ~/src/imozuru)。
#
set -euo pipefail

REPO_URL="https://github.com/MaryCache/imozuru.git"
SRC="${IMOZURU_SRC:-$HOME/src/imozuru}"
MODE="${1:-user}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if ! command -v git >/dev/null 2>&1; then
  echo "エラー: git が見つかりません。先に git を入れてください。" >&2
  exit 1
fi

PY="${PYTHON:-python3}"
if ! command -v "$PY" >/dev/null 2>&1 || \
   ! "$PY" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)'; then
  echo "エラー: Python 3.10 以上が必要です (芋づるのスクリプトが使います)。" >&2
  exit 1
fi

if [ -d "$SRC/.git" ]; then
  echo "==> 最新版に更新 ($SRC)"
  git -C "$SRC" pull --ff-only
else
  echo "==> clone ($REPO_URL -> $SRC)"
  mkdir -p "$(dirname "$SRC")"
  git clone --depth 1 "$REPO_URL" "$SRC"
fi

case "$MODE" in
  --project|project)
    DEST="$ROOT/.claude/skills"
    mkdir -p "$DEST"
    for s in imozuru imogui; do
      echo "==> $DEST/$s を更新 (コピー)"
      rm -rf "${DEST:?}/$s"
      cp -R "$SRC/skills/$s" "$DEST/$s"
      find "$DEST/$s" -name __pycache__ -type d -prune -exec rm -rf {} +
    done
    echo "    upstream commit: $(git -C "$SRC" rev-parse HEAD)"
    ;;
  user|--user)
    DEST="$HOME/.claude/skills"
    mkdir -p "$DEST"
    for s in imozuru imogui; do
      if [ -L "$DEST/$s" ]; then
        rm "$DEST/$s"
      elif [ -e "$DEST/$s" ]; then
        echo "==> 既存の $DEST/$s を $DEST/$s.bak に退避"
        rm -rf "$DEST/$s.bak"
        mv "$DEST/$s" "$DEST/$s.bak"
      fi
      echo "==> リンク作成 $DEST/$s -> $SRC/skills/$s"
      ln -s "$SRC/skills/$s" "$DEST/$s"
    done
    ;;
  *)
    echo "使い方: bash scripts/setup-imozuru.sh [--project]" >&2
    exit 2
    ;;
esac

echo
echo "==> あると便利なコマンド (無くても動きます)"
for c in pdftotext pdftoppm tesseract yt-dlp; do
  if command -v "$c" >/dev/null 2>&1; then echo "    [ok] $c"; else echo "    [--] $c"; fi
done
echo "    PDF 読み取り: brew install poppler / sudo apt install poppler-utils"

echo
echo "==> 完了しました。Claude Code を開き直して、次のように使います:"
echo "    /imozuru 芋づる式に調べて: <調べたいこと>"
echo "    /imozuru watch <話題>"
echo "    /imogui  (集めた原文から洞察・知識の地図を作る)"
