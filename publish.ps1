# publish.ps1 — 星命物语 一键发布脚本（默认只构建并上传 arm64 APK）
# 用法:
#   .\publish.ps1 -Message "更新说明"                  # 源码提交+推送，并构建+上传 arm64 APK 到 Release
#   .\publish.ps1 -Message "更新说明" -SkipBuild        # 只提交推送源码，不构建 APK
#   .\publish.ps1 -Message "更新说明" -Version "1.13.0" # 指定版本号（会同步写入 pubspec.yaml 并打 tag）
#
# 环境变量（必需）: GH_TOKEN — GitHub 个人访问令牌
# 环境变量（可选）: GH_REPO  默认 zhuliu127/ASTRAL-TALE
param(
  [Parameter(Mandatory=$true)][string]$Message,
  [string]$Version = "",
  [switch]$SkipBuild
)
$ErrorActionPreference = 'Stop'

$Root      = 'D:\WorkBuddy\WorkBuddy\2026-11-08-09-22-32'
$AppDir    = Join-Path $Root 'app'
$Repo      = if ($env:GH_REPO) { $env:GH_REPO } else { 'zhuliu127/ASTRAL-TALE' }
$Token     = $env:GH_TOKEN
$DevEnv    = 'D:\dev\env.sh'

if (-not $Token) { throw "缺少环境变量 GH_TOKEN" }
$headers = @{ Authorization = "token $Token"; 'User-Agent' = 'xmy-publish'; Accept = 'application/vnd.github+json' }
$api = "https://api.github.com/repos/$Repo"

function Log($m) { Write-Host "[publish] $m" -ForegroundColor Cyan }

Set-Location $Root

# ---------- 1. 确定版本号 ----------
$pubspec = Join-Path $AppDir 'pubspec.yaml'
$m = Select-String -Path $pubspec -Pattern '^version:\s*([0-9.]+)\+(\d+)' | Select-Object -First 1
if (-not $m) { throw "无法解析 pubspec.yaml 版本行" }
$curVersion = $m.Matches[0].Groups[1].Value
$curBuild   = [int]$m.Matches[0].Groups[2].Value
if ($Version) {
  $Version = $Version.TrimStart('v')
  $newBuild = $curBuild + 1
  $newVersionLine = "version: $Version+$newBuild"
  $pat = 'version:\s*[0-9.]+\+\d+'
  $content = [System.IO.File]::ReadAllText($pubspec)
  $content = [regex]::Replace($content, $pat, $newVersionLine)
  [System.IO.File]::WriteAllText($pubspec, $content)
  $curVersion = $Version; $curBuild = $newBuild
  Log "版本号设为 $curVersion+$curBuild"
} else {
  Log "沿用版本号 $curVersion+$curBuild"
}
$tag = "v$curVersion"

# ---------- 2. 提交并推送源码 ----------
Log "提交源码..."
# git 会向 stderr 打进度信息；$ErrorActionPreference='Stop' 会误判为终止错误。
# 用临时调低偏好 + 忽略退出码的方式调用，仅用退出码判断成败。
function Invoke-Git {
  param([string[]]$GitArgs)
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $out = & git @GitArgs 2>&1 | Out-String
  $code = $LASTEXITCODE
  $ErrorActionPreference = $prev
  return @{ Output = $out; Code = $code }
}
Invoke-Git @('add','-A') | Out-Null
$st = Invoke-Git @('status','--porcelain')
if ([string]::IsNullOrWhiteSpace($st.Output)) {
  Log "没有源码变更，跳过提交"
} else {
  $c = Invoke-Git @('-c','core.autocrlf=false','commit','-m',$Message)
  if ($c.Code -ne 0) { throw "git commit 失败: $($c.Output)" }
  Log "已提交: $Message"
}
$push = Invoke-Git @('push','origin','main')
if ($push.Code -ne 0) { throw "git push 失败: $($push.Output)" }
Log "源码已推送到 origin/main"

# ---------- 3. 构建 APK ----------
$universal = Join-Path $AppDir 'build\app\outputs\flutter-apk\app-release.apk'
$arm64     = Join-Path $AppDir 'build\app\outputs\flutter-apk\app-arm64-v8a-release.apk'
if (-not $SkipBuild) {
  Log "构建 APK（Flutter release）..."
  $buildCmd = @"
set -e
source /d/dev/env.sh
cd '$($AppDir -replace '\\','/')'
flutter build apk --release --target-platform android-arm64 --split-per-abi
"@
  $gitBash = 'C:\Program Files\Git\bin\bash.exe'
  & $gitBash -lc $buildCmd
  if (-not (Test-Path $arm64)) { throw "未找到 arm64 APK: $arm64" }
  Log "构建完成"
} else {
  Log "跳过构建"
}

# ---------- 4. 确保 Release 存在 ----------
Log "检查 Release $tag ..."
$release = $null
try {
  $release = Invoke-RestMethod -Uri "$api/releases/tags/$tag" -Headers $headers -Method Get
  Log "Release 已存在 (id=$($release.id))"
} catch {
  $relObj = @{ tag_name = $tag; target_commitish = 'main'; name = "星命物语 $tag"; body = "星命物语 $tag`n`n$Message"; draft = $false; prerelease = $false }
  $json = $relObj | ConvertTo-Json
  # PowerShell 5.1 的 Invoke-RestMethod -Body <string> 会用 ASCII/Latin-1 编码导致中文变问号，
  # 必须显式转成 UTF-8 字节数组发送。
  $jsonBytes = [System.Text.Encoding]::UTF8.GetBytes($json)
  $release = Invoke-RestMethod -Uri "$api/releases" -Headers $headers -Method Post -Body $jsonBytes -ContentType 'application/json; charset=utf-8'
  Log "已创建 Release (id=$($release.id))"
}
$uploadBase = "https://uploads.github.com/repos/$Repo/releases/$($release.id)/assets"

# ---------- 5. 上传 APK ----------
$assetsToUpload = @()
if (Test-Path $arm64) { $assetsToUpload += @{ path = $arm64; name = "ASTRAL-TALE-$tag-arm64.apk" } }

foreach ($a in $assetsToUpload) {
  # 删除同名旧资源（同一版本重传时避免冲突）
  $existing = (Invoke-RestMethod -Uri "$api/releases/$($release.id)/assets" -Headers $headers).Where({ $_.name -eq $a.name })
  foreach ($e in $existing) {
    Invoke-RestMethod -Uri "$api/releases/assets/$($e.id)" -Headers $headers -Method Delete | Out-Null
    Log "删除旧资源 $($e.name)"
  }
  $uri = $uploadBase + '?name=' + $a.name
  Log "上传 $($a.name) ($([math]::Round((Get-Item $a.path).Length/1MB,1)) MB)..."
  $resp = & curl.exe -s -X POST -H "Authorization: token $Token" -H "User-Agent: xmy-publish" -H "Content-Type: application/vnd.android.package-archive" --data-binary "@$($a.path)" "$uri"
  $j = $resp | ConvertFrom-Json
  if ($j.browser_download_url) { Log "OK: $($j.browser_download_url)" } else { Write-Host "上传返回: $resp" -ForegroundColor Yellow }
}

Log "完成。Release: https://github.com/$Repo/releases/tag/$tag"
