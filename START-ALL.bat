@echo off
chcp 65001
title 污水管网系统 - 完整启动
color 0A

echo ==========================================
echo  污水管网入流入渗智能分析平台
echo  完整系统启动脚本
echo ==========================================
echo.

set PYTHON_DIR=d:\zdw_project\python311
set NODE_DIR=d:\zdw_project\nodejs\node-v18.19.0-win-x64
set PATH=%PYTHON_DIR%;%NODE_DIR%;%PATH%

echo [*] Python: %PYTHON_DIR%
echo [*] Node.js: %NODE_DIR%
echo.

:: 启动ML服务
echo [1/4] 启动ML服务（端口5001）...
start "ML服务" cmd /k "cd /d d:\zdw_project && set PATH=%PYTHON_DIR%;%PATH% && python311\python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
echo [2/4] 启动Flask后端（端口5000）...
start "Flask后端" cmd /k "cd /d d:\zdw_project\backend && set PATH=%PYTHON_DIR%;%PATH% && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 启动Vue前端
echo [3/4] 启动Vue前端（端口8081）...
start "Vue前端" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=%NODE_DIR%;%PATH% && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
echo [4/4] 打开浏览器...
start http://localhost:8081

echo.
echo ==========================================
echo  所有服务启动完成！
echo ==========================================
echo.
echo 访问地址：
echo   Vue前端：http://localhost:8081  ⭐推荐
echo   Flask后端：http://127.0.0.1:5000/api/health
echo   ML服务：http://127.0.0.1:5001/api/ml/health
echo.
echo 按任意键关闭所有服务...
pause > nul

taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1

echo 服务已关闭
