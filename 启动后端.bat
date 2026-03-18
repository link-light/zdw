@echo off
chcp 65001
title 污水管网系统 - 后端启动器
color 0A

echo ==========================================
echo  污水管网入流入渗智能分析平台
echo  后端服务启动脚本
echo ==========================================
echo.

set PYTHON_DIR=d:\zdw_project\python311
set PATH=%PYTHON_DIR%;%PATH%

echo [*] 检查Python环境...
%PYTHON_DIR%\python.exe --version
echo.

:: 启动ML服务
echo [1/2] 启动ML服务（端口5001）...
start "ML服务" cmd /k "cd /d d:\zdw_project\ml-service && %PYTHON_DIR%\python.exe ml_api.py"
timeout /t 5 /nobreak > nul

echo.
echo [2/2] 启动Flask后端（端口5000）...
start "Flask后端" cmd /k "cd /d d:\zdw_project\backend && %PYTHON_DIR%\python.exe app.py"
timeout /t 3 /nobreak > nul

echo.
echo ==========================================
echo  服务启动完成！
echo ==========================================
echo.
echo 访问地址：
echo   Flask后端：http://127.0.0.1:5000/api/health
echo   ML服务：http://127.0.0.1:5001/api/ml/health
echo.
echo 按任意键关闭所有服务...
pause > nul

taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1

echo 服务已关闭
timeout /t 2 > nul
