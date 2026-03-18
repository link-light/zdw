@echo off
chcp 65001
title 污水管网系统 - 首次启动
color 0A

echo ==========================================
echo  污水管网系统 - 首次启动
echo ==========================================
echo.
echo 本脚本适用于新电脑首次运行
echo.

set PYTHON_DIR=%~dp0python311
set NODE_DIR=%~dp0nodejs\node-v18.19.0-win-x64
set PATH=%PYTHON_DIR%;%NODE_DIR%;%PATH%

echo [*] 检查环境...
echo   Python: %PYTHON_DIR%
echo   Node.js: %NODE_DIR%
echo.

:: 检查是否需要安装npm依赖
if not exist "frontend-vue\node_modules" (
    echo [*] 首次运行，正在安装Vue依赖...
    echo   这可能需要2-3分钟，请耐心等待...
    echo.
    cd frontend-vue
    call "%NODE_DIR%\npm.cmd" install --legacy-peer-deps
    cd ..
    echo.
    echo [OK] 依赖安装完成！
) else (
    echo [OK] Vue依赖已安装
)

echo.
echo [*] 启动所有服务...
echo.

:: 启动ML服务
echo [1/4] 启动ML服务...
start "ML服务" cmd /k "cd /d %~dp0 && set PATH=%PYTHON_DIR%;%PATH% && python311\python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
echo [2/4] 启动Flask后端...
start "Flask后端" cmd /k "cd /d %~dp0backend && set PATH=%PYTHON_DIR%;%PATH% && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 启动Vue前端
echo [3/4] 启动Vue前端...
start "Vue前端" cmd /k "cd /d %~dp0frontend-vue && set PATH=%NODE_DIR%;%PATH% && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
echo [4/4] 打开浏览器...
start http://localhost:8081

echo.
echo ==========================================
echo  启动完成！
echo ==========================================
echo.
echo 访问地址：http://localhost:8081
echo.
echo 按任意键关闭所有服务...
pause > nul

taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1

echo 服务已关闭
