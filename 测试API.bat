@echo off
chcp 65001
title API测试
color 0A

echo ==========================================
echo  测试后端API是否正常
echo ==========================================
echo.

echo [*] 测试Flask后端 (5000端口)...
curl -s http://127.0.0.1:5000/api/health >nul 2>&1
if %errorlevel% == 0 (
    echo [OK] Flask后端正常
) else (
    echo [X] Flask后端未启动！
)

echo.
echo [*] 测试ML服务 (5001端口)...
curl -s http://127.0.0.1:5001/api/ml/health >nul 2>&1
if %errorlevel% == 0 (
    echo [OK] ML服务正常
) else (
    echo [X] ML服务未启动！
)

echo.
echo [*] 测试传感器列表API...
curl -s http://127.0.0.1:5000/api/sensors | findstr "sensorId" >nul
if %errorlevel% == 0 (
    echo [OK] 传感器API正常
) else (
    echo [X] 传感器API异常
)

echo.
echo [*] 测试分析API...
curl -s http://127.0.0.1:5000/api/ml/analysis/S001/latest | findstr "infiltrationVolume" >nul
if %errorlevel% == 0 (
    echo [OK] 分析API正常
) else (
    echo [X] 分析API异常
)

echo.
echo ==========================================
echo  测试完成
echo ==========================================
echo.
echo 如果显示[X]，请运行 强制修复重启.bat
echo.
pause
