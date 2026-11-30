@echo off
chcp 65001 >nul
title 资源仓库项目启动器

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"

echo ==========================================
echo        资源仓库 (Resource Depot) 启动器
echo ==========================================
echo.

:: 检查 Node.js 环境
where node >nul 2>nul
if errorlevel 1 (
    echo [错误] 未检测到 Node.js，请先安装 Node.js 后重试。
    pause
    exit /b 1
)

:: 检查并安装后端依赖
if not exist "%ROOT_DIR%\server\node_modules" (
    echo [1/4] 未检测到后端依赖，正在安装 server 依赖...
    pushd "%ROOT_DIR%\server"
    call npm install
    if errorlevel 1 (
        echo [错误] 后端依赖安装失败！
        popd
        pause
        exit /b 1
    )
    popd
    echo.
) else (
    echo [1/4] 后端依赖已就绪。
)

:: 检查并安装前端依赖
if not exist "%ROOT_DIR%\frontend\node_modules" (
    echo [2/4] 未检测到前端依赖，正在安装 frontend 依赖...
    pushd "%ROOT_DIR%\frontend"
    call npm install
    if errorlevel 1 (
        echo [错误] 前端依赖安装失败！
        popd
        pause
        exit /b 1
    )
    popd
    echo.
) else (
    echo [2/4] 前端依赖已就绪。
)

:: 启动后端服务
echo [3/4] 正在启动后端服务 (端口 3001)...
start "Resource Depot - Server" cmd /k "chcp 65001 >nul && cd /d "%ROOT_DIR%\server" && npm start"

:: 启动前端服务
echo [4/4] 正在启动前端服务 (端口 5173)...
start "Resource Depot - Frontend" cmd /k "chcp 65001 >nul && cd /d "%ROOT_DIR%\frontend" && npm run dev"

echo.
echo ==========================================
echo 启动命令已发送！
echo   前端地址: http://localhost:5173
echo   后端地址: http://localhost:3001
echo ==========================================
echo.

:: 等待 3 秒后自动打开浏览器
timeout /t 3 /nobreak >nul
start "" "http://localhost:5173"

echo 如需停止服务，请直接关闭对应的前后端命令行窗口。
pause
