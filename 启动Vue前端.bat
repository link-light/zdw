@echo off
chcp 65001
title Vue前端启动
color 0A

echo ==========================================
echo  Vue前端启动脚本
echo ==========================================
echo.

:: 设置Node路径
set NODE_HOME=d:\zdw_project\nodejs\node-v18.19.0-win-x64
set PATH=%NODE_HOME%;%PATH%

echo [*] Node路径: %NODE_HOME%
%NODE_HOME%\node.exe --version
echo.

cd d:\zdw_project\frontend-vue

:: 检查是否已安装依赖
if not exist "node_modules" (
    echo [1/2] 首次启动，正在安装依赖...
    echo 这可能需要几分钟，请耐心等待...
    echo.
    
    :: 使用cmd /k来执行npm install，这样可以看到进度
    start "安装依赖" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=d:\zdw_project\nodejs\node-v18.19.0-win-x64;%PATH% && npm install --legacy-peer-deps"
    
    echo.
    echo [提示] 依赖安装窗口已打开，请等待安装完成后...
    pause
) else (
    echo [OK] 依赖已安装
)

echo.
echo [2/2] 启动Vue开发服务器...
start "Vue前端" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=d:\zdw_project\nodejs\node-v18.19.0-win-x64;%PATH% && npm run serve"

timeout /t 5 /nobreak > nul

echo.
echo ==========================================
echo  Vue前端启动中...
echo ==========================================
echo.
echo 访问地址：http://localhost:8081
echo.
echo 请等待看到 "Compiled successfully" 后再访问
echo.
pause
