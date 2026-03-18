@echo off
chcp 65001
title 上传到GitHub
color 0A

echo ==========================================
echo  上传到GitHub仓库
echo ==========================================
echo.
echo 目标仓库：https://github.com/link-light/zdw
echo.

cd /d d:\zdw_project

:: 检查git
where git >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] 未检测到Git，请先安装Git
    echo    下载地址：https://git-scm.com/download/win
    pause
    exit /b 1
)

:: 检查是否已初始化git
if not exist ".git" (
    echo [*] 初始化Git仓库...
    git init
    git remote add origin https://github.com/link-light/zdw.git
) else (
    echo [OK] Git仓库已存在
)

echo.
echo [*] 检查Git配置...
git config --global user.name "link-light" 2>nul
git config --global user.email "user@example.com" 2>nul

echo.
echo [*] 添加文件到Git...
git add .

echo.
echo [*] 当前Git状态：
git status

echo.
echo [*] 提交更改...
git commit -m "Initial commit: 污水管网入流入渗智能分析平台"

echo.
echo ==========================================
echo  准备推送到GitHub
echo ==========================================
echo.
echo 请确保：
echo   1. 已在GitHub创建仓库：https://github.com/link-light/zdw
echo   2. 有权限推送到该仓库
echo.
echo 按任意键推送到GitHub...
pause > nul

echo.
echo [*] 推送到GitHub...
git push -u origin master 2>nul || git push -u origin main

if %errorlevel% == 0 (
    echo.
    echo ==========================================
    echo  上传成功！
    echo ==========================================
    echo.
    echo 仓库地址：https://github.com/link-light/zdw
echo.
    echo 在新环境使用时：
    echo   git clone https://github.com/link-light/zdw.git
    echo   cd zdw
    echo   首次启动_自动下载环境.bat
    echo.
) else (
    echo.
    echo [X] 推送失败！
    echo.
    echo 可能原因：
    echo   1. 网络连接问题
echo   2. 仓库不存在，请先创建仓库
echo   3. 没有推送权限
echo.
    echo 手动推送命令：
    echo   git push -u origin master
echo.
)

pause
