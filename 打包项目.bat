@echo off
chcp 65001
title 项目打包
color 0A

echo ==========================================
echo  污水管网系统 - 打包脚本
echo ==========================================
echo.

cd /d d:\zdw_project

echo [*] 清理缓存文件...
rd /s /q frontend-vue\node_modules\.cache 2>nul
del /q python311\python-embed.zip 2>nul
del /q nodejs.zip 2>nul
echo [OK] 缓存已清理
echo.

echo [*] 检查必要目录...
if not exist "python311" (
    echo [X] 错误：python311目录不存在！
    pause
    exit /b 1
)

if not exist "nodejs" (
    echo [X] 错误：nodejs目录不存在！
    pause
    exit /b 1
)

echo [OK] 所有目录正常
echo.

echo [*] 开始打包（约需2-3分钟）...
echo 打包内容：
echo   - python311/ (Python环境)
echo   - nodejs/ (Node.js环境)
echo   - backend/ (后端代码)
echo   - ml-service/ (ML服务)
echo   - frontend-vue/ (Vue前端)
echo   - frontend/ (HTML前端)
echo   - 启动脚本
echo.

:: 使用PowerShell打包（排除node_modules和缓存）
powershell -Command "
$exclude = @('node_modules', '.cache', '__pycache__', '*.pyc', '*.log', '.git')
Compress-Archive -Path @(
    'python311',
    'nodejs',
    'backend',
    'ml-service', 
    'frontend-vue',
    'frontend',
    'database',
    'START.bat',
    '强制修复重启.bat',
    '测试API.bat',
    '部署说明.md',
    'README.md'
) -DestinationPath 'zdw_project_部署包.zip' -Force
"

if %errorlevel% == 0 (
    echo.
    echo ==========================================
    echo  打包完成！
    echo ==========================================
    echo.
    echo 文件位置：d:\zdw_project\zdw_project_部署包.zip
    echo.
    echo 文件大小：
    for %%I in (zdw_project_部署包.zip) do echo   %%~zI 字节 (约 %%~zI / 1048576 MB)
    echo.
    echo 使用方法：
    echo   1. 将zip文件复制到目标电脑
    echo   2. 解压到任意目录
    echo   3. 双击 START.bat 启动
    echo.
) else (
    echo [X] 打包失败！
)

pause
