@echo off
chcp 65001
title 污水管网系统 - 一键启动
color 0A

echo ==========================================
echo  污水管网入流入渗智能分析平台
echo  一键启动脚本
echo ==========================================
echo.

set PYTHON_DIR=d:\zdw_project\python311
set PATH=%PYTHON_DIR%;%PATH%

echo [*] Python环境: %PYTHON_DIR%
echo.

:: 检查Python
echo [检查] Python版本:
%PYTHON_DIR%\python.exe --version
echo.

:: 启动ML服务
echo [1/3] 启动ML服务（端口5001）...
start "ML服务" cmd /k "cd /d d:\zdw_project && %PYTHON_DIR%\python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul
echo [OK] ML服务启动中...
echo.

:: 启动Flask后端
echo [2/3] 启动Flask后端（端口5000）...
start "Flask后端" cmd /k "cd /d d:\zdw_project\backend && %PYTHON_DIR%\python.exe app.py"
timeout /t 5 /nobreak > nul
echo [OK] Flask后端启动中...
echo.

:: 打开前端
echo [3/3] 打开前端页面...
start "" "d:\zdw_project\frontend\index.html"
echo [OK] 前端页面已打开
echo.

echo ==========================================
echo  所有服务启动完成！
echo ==========================================
echo.
echo 访问地址：
echo   Flask后端：http://127.0.0.1:5000/api/health
echo   ML服务：http://127.0.0.1:5001/api/ml/health
echo   前端页面：已自动打开（文件模式）
echo.
echo 提示：
echo   - 如需Vue前端，请安装Node.js并运行 npm run serve
echo   - 如需Java后端，请安装Java 17和Maven
echo.
echo 按任意键关闭所有服务...
pause > nul

taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1

echo.
echo 服务已关闭，感谢使用！
timeout /t 2 > nul
