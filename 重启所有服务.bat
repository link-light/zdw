@echo off
chcp 65001
title 污水管网系统 - 重启修复
color 0A

echo ==========================================
echo  重启所有服务并修复
echo ==========================================
echo.

set PYTHON_DIR=d:\zdw_project\python311
set NODE_DIR=d:\zdw_project\nodejs\node-v18.19.0-win-x64
set PATH=%PYTHON_DIR%;%NODE_DIR%;%PATH%

:: 关闭现有服务
echo [*] 关闭现有服务...
taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1
taskkill /F /IM python.exe > nul 2>&1
taskkill /F /IM node.exe > nul 2>&1
timeout /t 3 /nobreak > nul
echo [OK] 服务已关闭
echo.

:: 启动ML服务
echo [1/4] 启动ML服务（端口5001）...
start "ML服务" cmd /k "cd /d d:\zdw_project && set PATH=%PYTHON_DIR%;%PATH% && python311\python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul
echo [OK] ML服务启动中...
echo.

:: 启动Flask后端
echo [2/4] 启动Flask后端（端口5000）...
start "Flask后端" cmd /k "cd /d d:\zdw_project\backend && set PATH=%PYTHON_DIR%;%PATH% && python.exe app.py"
timeout /t 5 /nobreak > nul
echo [OK] Flask后端启动中...
echo.

:: 启动Vue前端
echo [3/4] 启动Vue前端（端口8081）...
start "Vue前端" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=%NODE_DIR%;%PATH% && npm run serve"
timeout /t 15 /nobreak > nul
echo [OK] Vue前端启动中...
echo.

:: 打开浏览器
echo [4/4] 打开浏览器...
start http://localhost:8081

echo.
echo ==========================================
echo  所有服务已重启！
echo ==========================================
echo.
echo 如果仍然报错，请检查：
echo   1. 三个命令行窗口是否都显示运行中
echo   2. Flask后端是否显示在端口5000运行
echo   3. Vue前端是否显示 Compiled successfully
echo.
echo 按任意键关闭所有服务...
pause > nul

taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1

echo 服务已关闭
