# 芋づる (imozuru) スキルを Claude Code に入れるセットアップ (Windows / PowerShell)
#   スキル本体: https://github.com/MaryCache/imozuru (MIT License)
#
#   powershell -ExecutionPolicy Bypass -File .\scripts\setup-imozuru.ps1
#       … %USERPROFILE%\.claude\skills に入れる (どのフォルダでも /imozuru が使える)
#   powershell -ExecutionPolicy Bypass -File .\scripts\setup-imozuru.ps1 project
#       … このリポジトリの .claude\skills を最新版で上書きする
#
#   2 回目以降に実行すると、clone 先を git pull して最新版に更新します。
#   clone 先は環境変数 IMOZURU_SRC で変えられます (既定: %USERPROFILE%\src\imozuru)。
#
param([string]$Mode = "user")
$ErrorActionPreference = "Stop"

$repoUrl = "https://github.com/MaryCache/imozuru.git"
$src = if ($env:IMOZURU_SRC) { $env:IMOZURU_SRC } else { Join-Path $env:USERPROFILE "src\imozuru" }
$root = Split-Path -Parent $PSScriptRoot

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Error "git が見つかりません。先に Git for Windows を入れてください。"
  exit 1
}

$py = $null
foreach ($cand in @("python", "py")) {
  if (Get-Command $cand -ErrorAction SilentlyContinue) { $py = $cand; break }
}
if (-not $py) {
  Write-Error "python が見つかりません。先に Python 3.10 以上を入れてください。"
  exit 1
}
& $py -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)"
if ($LASTEXITCODE -ne 0) {
  Write-Error "Python 3.10 以上が必要です (芋づるのスクリプトが使います)。"
  exit 1
}

if (Test-Path (Join-Path $src ".git")) {
  Write-Host "==> 最新版に更新 ($src)"
  git -C $src pull --ff-only
} else {
  Write-Host "==> clone ($repoUrl -> $src)"
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $src) | Out-Null
  git clone --depth 1 $repoUrl $src
}
if ($LASTEXITCODE -ne 0) { Write-Error "git に失敗しました。"; exit 1 }

if ($Mode -eq "project") {
  $dest = Join-Path $root ".claude\skills"
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  foreach ($s in @("imozuru", "imogui")) {
    $target = Join-Path $dest $s
    Write-Host "==> $target を更新 (コピー)"
    if (Test-Path $target) { Remove-Item -Recurse -Force $target }
    Copy-Item -Recurse (Join-Path $src "skills\$s") $target
    Get-ChildItem -Path $target -Recurse -Directory -Filter "__pycache__" | Remove-Item -Recurse -Force
  }
  Write-Host ("    upstream commit: " + (git -C $src rev-parse HEAD))
} elseif ($Mode -eq "user") {
  $dest = Join-Path $env:USERPROFILE ".claude\skills"
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  foreach ($s in @("imozuru", "imogui")) {
    $link = Join-Path $dest $s
    if (Test-Path $link) {
      $item = Get-Item $link -Force
      if ($item.LinkType) {
        $item.Delete()
      } else {
        Write-Host "==> 既存の $link を $link.bak に退避"
        if (Test-Path "$link.bak") { Remove-Item -Recurse -Force "$link.bak" }
        Move-Item $link "$link.bak"
      }
    }
    Write-Host "==> ジャンクション作成 $link -> $src\skills\$s"
    New-Item -ItemType Junction -Path $link -Target (Join-Path $src "skills\$s") | Out-Null
  }
} else {
  Write-Error "使い方: .\scripts\setup-imozuru.ps1 [project]"
  exit 2
}

Write-Host ""
Write-Host "==> あると便利なコマンド (無くても動きます)"
foreach ($c in @("pdftotext", "pdftoppm", "tesseract", "yt-dlp")) {
  if (Get-Command $c -ErrorAction SilentlyContinue) { Write-Host "    [ok] $c" } else { Write-Host "    [--] $c" }
}
Write-Host "    PDF 読み取り: & $py -m pip install --user pdfminer.six でも代用できます"

Write-Host ""
Write-Host "==> 完了しました。Claude Code を開き直して、次のように使います:"
Write-Host "    /imozuru 芋づる式に調べて: <調べたいこと>"
Write-Host "    /imozuru watch <話題>"
Write-Host "    /imogui  (集めた原文から洞察・知識の地図を作る)"
