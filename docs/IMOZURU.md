# 芋づる (imozuru) スキルを Claude Code の `/imozuru` で使う

[MaryCache/imozuru](https://github.com/MaryCache/imozuru)(MIT License)は、知らない分野を用語・中心人物・媒体から引用や著者をたどり、原文にたどりつくまで芋づる式に掘る Claude Code のスキルです。
相棒スキル `imogui` は、集めた原文から検証済みの洞察と知識の地図を作ります。

## 入れ方は 3 通り

### 1. このリポジトリを開くだけ(設定不要)

このリポジトリの `.claude/skills/imozuru` と `.claude/skills/imogui` にスキルを同梱しています。
Claude Code(デスクトップアプリ、Web / クラウドセッション、スマホの Claude アプリ、CLI)でこのリポジトリを開けば、そのまま `/imozuru` が使えます。
同梱版は upstream の commit `e9088064ea1ad4bd714d65791c9619a1a856e14b`(v3.1.0)をそのままコピーしたものです。

### 2. パソコンのどのフォルダでも使う(おすすめ)

パソコンでこのリポジトリを clone したフォルダで、次を 1 回実行します。
スキルを `~/src/imozuru` に clone し、`~/.claude/skills/` にリンクを作ります。

```sh
# macOS / Linux
bash scripts/setup-imozuru.sh
```

```powershell
# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File .\scripts\setup-imozuru.ps1
```

実行したら Claude Code を開き直してください。
同じコマンドをもう一度実行すると、スキルを最新版に更新します。

### 3. プラグインとして入れる(公式の方法)

Claude Code の入力欄で次を実行します。
この方法ではスキル名が `/imozuru:imozuru` のように名前空間付きになります。

```text
/plugin marketplace add MaryCache/imozuru
/plugin install imozuru@imozuru
```

## スマホから使う

- **クラウドセッション**: スマホの Claude アプリでこのリポジトリを選んでセッションを始め、`/imozuru` を打ちます。パソコンは不要です。クラウドの環境は使い終わると消えるため、残したい調査結果はリポジトリにコミットしてもらってください。
- **パソコンを遠隔操作(Remote Control)**: パソコンで「2.」のセットアップをしたうえで、ターミナルで `claude remote-control` を実行するか Claude デスクトップアプリを開いておくと、スマホの Claude アプリからそのセッションを操作できます。調査結果はパソコンの `~/research/` に残ります。

## 使い方

```text
/imozuru 芋づる式に調べて: Reactの状態管理
/imozuru 先行研究を漁って: 睡眠時のホワイトノイズの効果
/imozuru watch react
/imogui
```

調べた原文やレポートは `~/research/<話題>/` に保存されます(`sources/`、`report.html`、`digest.html` など)。

## 必要なもの

- Python 3.10 以上(スクリプトは標準ライブラリだけで動きます)
- Web 検索と、原文を取得するためのネットワーク接続
- あると便利: `pdftotext` / `pdftoppm`(poppler)、`tesseract`(スキャン PDF の OCR)、`yt-dlp`(YouTube 字幕)。無ければ該当の資料だけ取得に失敗します。

## 同梱版の更新

`.claude/skills/` の同梱版を最新にするときは、次を実行してコミットします。

```sh
bash scripts/setup-imozuru.sh --project
```
