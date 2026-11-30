# 一键同步：提交代码 -> 推送 GitHub -> 构建前端 -> 部署到服务器 -> 重启后端
# 用法： .\sync.ps1 "本次改动说明"
# 可选： .\sync.ps1 "说明" -SkipDeploy   只提交并推 GitHub，不部署服务器

param(
  [string]$Message = '',
  [switch]$SkipDeploy
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$Root      = Split-Path -Parent $MyInvocation.MyCommand.Path
$SshKey    = Join-Path $env:USERPROFILE '.ssh\ziyuan_deploy'
$SshTarget = 'root@182.61.46.247'
$SshOpts   = @('-i', $SshKey, '-o', 'IdentitiesOnly=yes', '-o', 'BatchMode=yes',
               '-o', 'StrictHostKeyChecking=no', '-o', 'UserKnownHostsFile=/dev/null', '-o', 'LogLevel=ERROR')
$AppDir    = '/var/www/resource-depot'
$SiteUrl   = 'http://182.61.46.247/'

Set-Location $Root

function Write-Step([string]$Text) {
  Write-Host ''
  Write-Host "=== $Text ===" -ForegroundColor Cyan
}

function Assert-LastExit([string]$What) {
  if ($LASTEXITCODE -ne 0) { throw "$What 失败（退出码 $LASTEXITCODE）" }
}

function Invoke-Remote([string]$Command) {
  & ssh @SshOpts $SshTarget $Command 2>&1 | Where-Object { $_ -notmatch 'close - IO is still pending' }
  Assert-LastExit '远程命令'
}

# ---------- 1. 提交并推送 GitHub ----------
Write-Step '1/4 提交代码并推送 GitHub'
if (-not $Message) { $Message = 'chore: 同步更新 ' + (Get-Date -Format 'yyyy-MM-dd HH:mm') }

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
if (-not $pushed) { throw 'git push 失败，请检查网络或 GitHub 凭据' }
Write-Host "已推送到 origin/$branch" -ForegroundColor Green

if ($SkipDeploy) {
  Write-Host ''
  Write-Host '已跳过服务器部署（-SkipDeploy）' -ForegroundColor Yellow
  exit 0
}

# ---------- 2. 构建前端 ----------
Write-Step '2/4 构建前端'
Push-Location (Join-Path $Root 'frontend')
& npm run build 2>&1 | Select-Object -Last 8 | ForEach-Object { Write-Host $_ }
$buildCode = $LASTEXITCODE
Pop-Location
if ($buildCode -ne 0) { throw '前端构建失败，已终止部署' }
Write-Host '构建完成' -ForegroundColor Green

# ---------- 3. 上传产物与后端代码 ----------
Write-Step '3/4 上传到服务器'
$tgz = Join-Path $env:TEMP 'zy-deploy-dist.tar.gz'
if (Test-Path $tgz) { Remove-Item $tgz -Force }
& tar -czf $tgz -C (Join-Path $Root 'frontend\dist') .
Assert-LastExit '打包 dist'

& scp @SshOpts $tgz "${SshTarget}:/tmp/zy-deploy-dist.tar.gz" 2>&1 | Where-Object { $_ -notmatch 'close - IO is still pending' }
Assert-LastExit '上传前端产物'

& scp @SshOpts `
  (Join-Path $Root 'server\index.js'), (Join-Path $Root 'server\db.js'),
  (Join-Path $Root 'server\package.json'), (Join-Path $Root 'server\package-lock.json') `
  "${SshTarget}:$AppDir/server/" 2>&1 | Where-Object { $_ -notmatch 'close - IO is still pending' }
Assert-LastExit '上传后端代码'
Write-Host '上传完成' -ForegroundColor Green

# ---------- 4. 服务器生效并重启 ----------
Write-Step '4/4 服务器生效并重启后端'
$remote = "set -e; cd $AppDir; rm -rf frontend/dist.new; mkdir -p frontend/dist.new; " +
          "tar xzf /tmp/zy-deploy-dist.tar.gz -C frontend/dist.new; rm -rf frontend/dist; mv frontend/dist.new frontend/dist; " +
          "chmod -R a+rX frontend/dist; cd server; npm install --omit=dev --no-audit --no-fund >/tmp/zy-npm.log 2>&1; " +
          "pm2 restart resource-depot --update-env >/dev/null; sleep 2; " +
          "curl -s -o /dev/null -w 'backend=%{http_code}' http://127.0.0.1:3001/api/settings/public"
Invoke-Remote $remote | ForEach-Object { Write-Host $_ }

Start-Sleep -Seconds 2
$web = (Invoke-WebRequest -Uri $SiteUrl -UseBasicParsing -TimeoutSec 20).StatusCode
$api = (Invoke-WebRequest -Uri ($SiteUrl + 'api/settings/public') -UseBasicParsing -TimeoutSec 20).StatusCode

Write-Host ''
Write-Host "部署完成：$SiteUrl  页面=$web  接口=$api" -ForegroundColor Green
