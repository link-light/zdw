@echo off
chcp 65001
title 污水管网系统
color 0A

echo ==========================================
echo  污水管网入流入渗智能分析平台
echo ==========================================
echo.

set PROJECT_DIR=%~dp0
set PYTHON_DIR=%PROJECT_DIR%python311
set NODE_DIR=%PROJECT_DIR%nodejs

:: 检查环境
if not exist "%PYTHON_DIR%\python.exe" (
    echo [*] 首次运行，需要安装环境...
    echo.
    call install.bat
    exit /b
)

if not exist "%NODE_DIR%\node.exe" (
    echo [*] 首次运行，需要安装环境...
    echo.
    call install.bat
    exit /b
)

set PATH=%PYTHON_DIR%;%NODE_DIR%;%PATH%

echo [*] 启动服务...
echo.

:: 启动ML服务
echo [1/3] ML服务...
start "ML服务" cmd /k "cd /d %PROJECT_DIR% && python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
echo [2/3] Flask后端...
start "Flask后端" cmd /k "cd /d %PROJECT_DIR%backend && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 启动Vue前端
echo [3/3] Vue前端...
start "Vue前端" cmd /k "cd /d %PROJECT_DIR%frontend-vue && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
echo [*] 打开浏览器...
start http://localhost:8081

echo.
echo 系统已启动！访问: http://localhost:8081
echo.
pause

:: 关闭服务
taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1
