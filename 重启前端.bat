@echo off
chcp 65001
title 重启Vue前端
color 0A

echo ==========================================
echo  重启Vue前端服务
echo ==========================================
echo.

set NODE_DIR=d:\zdw_project\nodejs\node-v18.19.0-win-x64
set PATH=%NODE_DIR%;%PATH%

:: 关闭现有Vue服务
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1
taskkill /F /IM node.exe > nul 2>&1
timeout /t 2 /nobreak > nul

cd d:\zdw_project\frontend-vue

echo [*] 清除缓存...
rd /s /q node_modules\.cache 2>nul
echo [OK] 缓存已清除
echo.

echo [*] 启动Vue开发服务器...
start "Vue前端" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=%NODE_DIR%;%PATH% && npm run serve"

timeout /t 10 /nobreak > nul

echo.
echo ==========================================
echo  Vue前端已重启！
echo ==========================================
echo.
echo 访问地址：http://localhost:8081
echo.
echo 如果仍然报错，请检查：
echo   1. 三个服务窗口是否都在运行
echo   2. 浏览器是否已刷新页面
echo.
pause
