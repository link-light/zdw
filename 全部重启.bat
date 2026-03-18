@echo off
chcp 65001
title 污水管网系统 - 全部重启
color 0A

echo ==========================================
echo  全部服务重启（修复版）
echo ==========================================
echo.

set PYTHON_DIR=d:\zdw_project\python311
set NODE_DIR=d:\zdw_project\nodejs\node-v18.19.0-win-x64

:: 关闭所有服务
echo [*] 关闭所有服务...
taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1
taskkill /F /IM python.exe > nul 2>&1
taskkill /F /IM node.exe > nul 2>&1
timeout /t 3 /nobreak > nul
echo [OK] 服务已关闭
echo.

:: 启动ML服务
echo [1/4] 启动ML服务...
start "ML服务" cmd /k "cd /d d:\zdw_project && set PATH=%PYTHON_DIR%;%PATH% && python311\python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
echo [2/4] 启动Flask后端...
start "Flask后端" cmd /k "cd /d d:\zdw_project\backend && set PATH=%PYTHON_DIR%;%PATH% && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 清除Vue缓存并重启
echo [3/4] 清除Vue缓存...
cd d:\zdw_project\frontend-vue
rd /s /q node_modules\.cache 2>nul
echo [OK] 缓存已清除
echo.

echo [4/4] 启动Vue前端...
start "Vue前端" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=%NODE_DIR%;%PATH% && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
start http://localhost:8081

echo.
echo ==========================================
echo  全部服务已重启！
echo ==========================================
echo.
echo 浏览器已自动打开
echo.
echo 如果还有问题，请按Ctrl+F5强制刷新页面
echo.
pause
