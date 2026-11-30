# 部署脚本：构建前端 -> 上传服务器 -> 重启后端（不含 git 操作）
# 通常由 git post-commit 钩子自动调用，也可手动执行： .\deploy.ps1

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$Root      = Split-Path -Parent $MyInvocation.MyCommand.Path
$SshKey    = Join-Path $env:USERPROFILE '.ssh\ziyuan_deploy'
$SshTarget = 'root@182.61.46.247'
$SshOpts   = @('-i', $SshKey, '-o', 'IdentitiesOnly=yes', '-o', 'BatchMode=yes',
               '-o', 'StrictHostKeyChecking=no', '-o', 'UserKnownHostsFile=/dev/null', '-o', 'LogLevel=ERROR')
$AppDir    = '/var/www/resource-depot'
$SiteUrl   = 'http://182.61.46.247/'

# 钩子运行时 PATH 会指向 Git 自带的工具，这里固定使用 Windows 自带程序
$WinDir  = $env:SystemRoot
$SshExe  = Join-Path $WinDir 'System32\OpenSSH\ssh.exe'
$ScpExe  = Join-Path $WinDir 'System32\OpenSSH\scp.exe'
$TarExe  = Join-Path $WinDir 'System32\tar.exe'

Set-Location $Root

function Write-Step([string]$Text) {
  Write-Host ''
  Write-Host "=== $Text ===" -ForegroundColor Cyan
}

function Assert-LastExit([string]$What) {
  if ($LASTEXITCODE -ne 0) { throw "$What 失败（退出码 $LASTEXITCODE）" }
}

function Invoke-Remote([string]$Command) {
  & $SshExe @SshOpts $SshTarget $Command 2>&1 | Where-Object { $_ -notmatch 'close - IO is still pending' }
  Assert-LastExit '远程命令'
}

# ---------- 1. 构建前端 ----------
Write-Step '1/3 构建前端'
Push-Location (Join-Path $Root 'frontend')
& npm run build 2>&1 | Select-Object -Last 6 | ForEach-Object { Write-Host $_ }
$buildCode = $LASTEXITCODE
Pop-Location
if ($buildCode -ne 0) { throw '前端构建失败，已终止部署' }
Write-Host '构建完成' -ForegroundColor Green

# ---------- 2. 上传产物与后端代码 ----------
Write-Step '2/3 上传到服务器'
$tgz = Join-Path $env:TEMP 'zy-deploy-dist.tar.gz'
if (Test-Path $tgz) { Remove-Item $tgz -Force }
& $TarExe -czf $tgz -C (Join-Path $Root 'frontend\dist') .
Assert-LastExit '打包 dist'

& $ScpExe @SshOpts $tgz "${SshTarget}:/tmp/zy-deploy-dist.tar.gz" 2>&1 | Where-Object { $_ -notmatch 'close - IO is still pending' }
Assert-LastExit '上传前端产物'

& $ScpExe @SshOpts `
  (Join-Path $Root 'server\index.js'), (Join-Path $Root 'server\db.js'),
  (Join-Path $Root 'server\package.json'), (Join-Path $Root 'server\package-lock.json') `
  "${SshTarget}:$AppDir/server/" 2>&1 | Where-Object { $_ -notmatch 'close - IO is still pending' }
Assert-LastExit '上传后端代码'
Write-Host '上传完成' -ForegroundColor Green

# ---------- 3. 服务器生效并重启 ----------
Write-Step '3/3 服务器生效并重启后端'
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
