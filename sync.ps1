# 一键同步：提交代码 -> 推送 GitHub -> 部署到服务器
# 用法： .\sync.ps1 "本次改动说明"
# 可选： .\sync.ps1 "说明" -SkipDeploy   只提交并推 GitHub，不部署服务器
# 日常也可以直接 git commit，post-commit 钩子会自动推送并部署

param(
  [string]$Message = '',
  [switch]$SkipDeploy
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

# ---------- 1. 提交并推送 GitHub ----------
Write-Step '1/2 提交代码并推送 GitHub'
if (-not $Message) { $Message = 'chore: 同步更新 ' + (Get-Date -Format 'yyyy-MM-dd HH:mm') }

# 本脚本自己会部署，告诉 post-commit 钩子不要重复部署
$env:ZY_SKIP_AUTO_DEPLOY = '1'

& git add -A 2>&1 | Out-Null
Assert-LastExit 'git add'

$pending = (& git status --porcelain)
if ($pending) {
  & git commit -m $Message 2>&1 | ForEach-Object { Write-Host $_ }
  Assert-LastExit 'git commit'
} else {
  Write-Host '没有新的改动，跳过提交'
}

$branch = (& git rev-parse --abbrev-ref HEAD).Trim()
$pushed = $false
for ($i = 1; $i -le 3; $i++) {
  & git push origin $branch 2>&1 | ForEach-Object { Write-Host $_ }
  if ($LASTEXITCODE -eq 0) { $pushed = $true; break }
  Write-Host "推送失败，第 $i 次重试..." -ForegroundColor Yellow
  Start-Sleep -Seconds 3
}
if (-not $pushed) {
  & git fetch origin $branch 2>&1 | Out-Null
  $localHead  = (& git rev-parse HEAD).Trim()
  $remoteHead = (& git rev-parse "origin/$branch").Trim()
  if ($localHead -eq $remoteHead) { $pushed = $true }
}
Remove-Item Env:\ZY_SKIP_AUTO_DEPLOY -ErrorAction SilentlyContinue
if (-not $pushed) { throw 'git push 失败，请检查网络或 GitHub 凭据' }
Write-Host "已推送到 origin/$branch" -ForegroundColor Green

if ($SkipDeploy) {
  Write-Host ''
  Write-Host '已跳过服务器部署（-SkipDeploy）' -ForegroundColor Yellow
  exit 0
}

# ---------- 2. 部署到服务器 ----------
Write-Step '2/2 部署到服务器'
& (Join-Path $Root 'deploy.ps1')
