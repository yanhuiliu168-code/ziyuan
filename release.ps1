# 发布脚本：由你决定版本号、更新内容、是否推 GitHub、是否部署线上
# 用法：
#   .\release.ps1 -Version 1.1.0 -Message "新增搜索页筛选"
#   .\release.ps1 -Version 1.1.0 -Message "..." -NoDeploy    只提交并推 GitHub
#   .\release.ps1 -Version 1.1.0 -Message "..." -NoPush      只提交并部署服务器
#   加 -Yes 跳过二次确认

param(
  [Parameter(Mandatory = $true)][string]$Version,
  [string]$Message = '',
  [switch]$NoDeploy,
  [switch]$NoPush,
  [switch]$Yes
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

function Write-Step([string]$Text) {
  Write-Host ''
  Write-Host "=== $Text ===" -ForegroundColor Cyan
}

function Assert-LastExit([string]$What) {
  if ($LASTEXITCODE -ne 0) { throw "$What 失败（退出码 $LASTEXITCODE）" }
}

# ---------- 版本号校验 ----------
$ver = $Version.Trim()
if ($ver -notmatch '^v?\d+\.\d+\.\d+$') {
  throw "版本号格式不正确：$ver，请用 1.1.0 或 v1.1.0"
}
if ($ver -match '^v') { $tag = $ver } else { $tag = "v$ver" }

$exists = & git tag -l $tag
if ($exists) { throw "标签 $tag 已存在，请换一个版本号" }

# ---------- 确认发布内容 ----------
$branch  = (& git rev-parse --abbrev-ref HEAD).Trim()
$changed = (& git status --porcelain)
$commitCount = if ($changed) { ($changed | Measure-Object).Count } else { 0 }

Write-Host ''
Write-Host '即将发布的版本信息：' -ForegroundColor Yellow
Write-Host "  版本号    : $tag"
Write-Host "  更新内容  : $(if ($Message) { $Message } else { '（未填写）' })"
Write-Host "  待提交文件: $commitCount 个"
Write-Host "  推送 GitHub: $(if ($NoPush) { '否' } else { '是' })"
Write-Host "  部署线上  : $(if ($NoDeploy) { '否' } else { '是（http://182.61.46.247/）' })"
Write-Host ''

if (-not $Yes) {
  $answer = Read-Host '确认按以上信息发布？输入 y 继续，其他任意键取消'
  if ($answer -ne 'y' -and $answer -ne 'Y') {
    Write-Host '已取消，未做任何改动' -ForegroundColor Yellow
    exit 0
  }
}

# ---------- 1. 提交 ----------
Write-Step "1/3 提交并打标签 $tag"
$commitMsg = "release $tag"
if ($Message) { $commitMsg = "$commitMsg`: $Message" }

if ($changed) {
  & git add -A 2>&1 | Out-Null
  Assert-LastExit 'git add'
  & git commit -m $commitMsg 2>&1 | ForEach-Object { Write-Host $_ }
  Assert-LastExit 'git commit'
} else {
  Write-Host '没有代码改动，将只打标签'
}

& git tag -a $tag -m "$tag$(if ($Message) { ' ' + $Message } else { '' })"
Assert-LastExit "创建标签 $tag"
Write-Host "已创建标签 $tag" -ForegroundColor Green

# ---------- 2. 推送 GitHub ----------
if ($NoPush) {
  Write-Step '2/3 跳过推送 GitHub'
  Write-Host '（-NoPush）标签和提交只保留在本地' -ForegroundColor Yellow
} else {
  Write-Step "2/3 推送 GitHub（$branch + $tag）"
  $pushed = $false
  for ($i = 1; $i -le 3; $i++) {
    & git push origin $branch --follow-tags 2>&1 | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -eq 0) { $pushed = $true; break }
    Write-Host "推送失败，第 $i 次重试..." -ForegroundColor Yellow
    Start-Sleep -Seconds 3
  }
  if (-not $pushed) { throw 'git push 失败，请检查网络或 GitHub 凭据（提交和标签已在本地）' }
  Write-Host "已推送 origin/$branch 和 $tag" -ForegroundColor Green
}

# ---------- 3. 部署线上 ----------
if ($NoDeploy) {
  Write-Step '3/3 跳过部署线上'
  Write-Host '（-NoDeploy）线上仍是旧版本' -ForegroundColor Yellow
} else {
  Write-Step '3/3 部署线上'
  & (Join-Path $Root 'deploy.ps1')
}

Write-Host ''
Write-Host "发布结束：$tag" -ForegroundColor Green
