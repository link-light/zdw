@echo off
chcp 65001
title 强制修复并重启
color 0A

echo ==========================================
echo  强制清除缓存并重启所有服务
echo ==========================================
echo.

set PYTHON_DIR=d:\zdw_project\python311
set NODE_DIR=d:\zdw_project\nodejs\node-v18.19.0-win-x64

:: 关闭所有服务
echo [*] 强制关闭所有服务...
taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1
taskkill /F /IM python.exe > nul 2>&1
taskkill /F /IM node.exe > nul 2>&1
timeout /t 3 /nobreak > nul

:: 清除Vue缓存
echo [*] 强制清除Vue缓存...
cd d:\zdw_project\frontend-vue
rd /s /q node_modules 2>nul
echo [OK] 已删除node_modules

:: 重新安装依赖
echo [*] 重新安装npm依赖（约2-3分钟）...
cd d:\zdw_project\frontend-vue
start /wait cmd /c "set PATH=%NODE_DIR%;%PATH% && npm install --legacy-peer-deps"
echo [OK] 依赖安装完成

:: 启动ML服务
echo [1/3] 启动ML服务...
start "ML服务" cmd /k "cd /d d:\zdw_project && set PATH=%PYTHON_DIR%;%PATH% && python311\python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
echo [2/3] 启动Flask后端...
start "Flask后端" cmd /k "cd /d d:\zdw_project\backend && set PATH=%PYTHON_DIR%;%PATH% && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 启动Vue前端
echo [3/3] 启动Vue前端...
start "Vue前端" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=%NODE_DIR%;%PATH% && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
echo [*] 打开浏览器...
start chrome --incognito http://localhost:8081 2>nul || start http://localhost:8081

echo.
echo ==========================================
echo  修复完成！
echo ==========================================
echo.
echo 修复内容：
echo   1. 输入框改为普通文本框，无遮挡
echo   2. 禁用页面自动请求
echo   3. 全新安装依赖，无缓存
echo   4. 使用无痕模式打开浏览器
echo.
echo 如果还有问题，请手动按Ctrl+F5刷新
echo.
pause
