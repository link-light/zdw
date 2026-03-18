@echo off
chcp 65001
title 创建部署包
color 0A

echo ==========================================
echo  创建项目部署包
echo ==========================================
echo.

cd /d d:\zdw_project

echo [*] 准备部署文件...
echo.

:: 创建部署目录
if exist "部署包" rd /s /q 部署包
mkdir 部署包

echo [1/5] 复制Python环境...
xcopy /s /e /i /q python311 部署包\python311 >nul
echo [OK] Python已复制

echo [2/5] 复制Node.js环境...
xcopy /s /e /i /q nodejs 部署包\nodejs >nul
echo [OK] Node.js已复制

echo [3/5] 复制后端代码...
xcopy /s /e /i /q backend 部署包\backend >nul
xcopy /s /e /i /q ml-service 部署包\ml-service >nul
echo [OK] 后端已复制

echo [4/5] 复制前端代码...
xcopy /s /e /i /q frontend-vue 部署包\frontend-vue >nul
xcopy /s /e /i /q frontend 部署包\frontend >nul
xcopy /s /e /i /q database 部署包\database >nul
echo [OK] 前端已复制

echo [5/5] 复制启动脚本...
copy START.bat 部署包\ >nul
copy 强制修复重启.bat 部署包\ >nul
copy 测试API.bat 部署包\ >nul
copy 部署说明.md 部署包\ >nul
copy README.md 部署包\ >nul
echo [OK] 脚本已复制

echo.
echo [*] 计算总大小...
for /f "tokens=3" %%a in ('dir /s 部署包 ^| findstr "个文件"') do (
    echo 总大小：%%a 字节
    set size=%%a
)
echo.

echo ==========================================
echo  部署包创建完成！
echo ==========================================
echo.
echo 位置：d:\zdw_project\部署包\
echo.
echo 部署包内容：
dir /b 部署包

echo.
echo 下一步操作：
echo   1. 将"部署包"文件夹复制到目标电脑
echo   2. 在目标电脑上双击 START.bat 启动
echo   3. 首次启动会自动安装npm依赖（约2分钟）
echo.
echo 或者将整个项目压缩为zip文件传输
echo.
pause
