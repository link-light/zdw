@echo off
chcp 65001
title 环境安装与启动
color 0A

echo ==========================================
echo  污水管网系统 - 环境安装
echo ==========================================
echo.
echo 本脚本将自动下载并配置运行环境
echo.

set PROJECT_DIR=%~dp0
set PYTHON_DIR=%PROJECT_DIR%python311
set NODE_DIR=%PROJECT_DIR%nodejs

echo [*] 项目目录: %PROJECT_DIR%
echo.

:: 创建临时目录
if not exist "temp" mkdir temp

:: ========== 安装 Python ==========
if not exist "%PYTHON_DIR%\python.exe" (
    echo [1/4] 下载 Python 3.11...
    
    powershell -Command "Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.11.8/python-3.11.8-embed-amd64.zip' -OutFile 'temp\python.zip' -UseBasicParsing" 2>nul
    
    if exist "temp\python.zip" (
        echo     解压中...
        powershell -Command "Expand-Archive -Path 'temp\python.zip' -DestinationPath '%PYTHON_DIR%' -Force"
        
        :: 启用site-packages
        powershell -Command "(Get-Content '%PYTHON_DIR%\python311._pth') -replace '#import site', 'import site' | Set-Content '%PYTHON_DIR%\python311._pth'"
        
        :: 安装pip
        echo     安装pip...
        powershell -Command "Invoke-WebRequest -Uri 'https://bootstrap.pypa.io/get-pip.py' -OutFile 'temp\get-pip.py' -UseBasicParsing" 2>nul
        "%PYTHON_DIR%\python.exe" "temp\get-pip.py" --no-warn-script-location >nul 2>&1
        
        echo [OK] Python安装完成
    ) else (
        echo [X] 下载失败，请检查网络
        pause
        exit /b 1
    )
) else (
    echo [OK] Python已安装
)

:: ========== 安装Python依赖 ==========
echo.
echo [2/4] 安装Python依赖...
echo     这可能需要几分钟...
"%PYTHON_DIR%\python.exe" -m pip install flask flask-cors numpy pandas scikit-learn xgboost tensorflow-cpu --no-warn-script-location --quiet 2>nul
echo [OK] Python依赖安装完成

:: ========== 安装 Node.js ==========
if not exist "%NODE_DIR%\node.exe" (
    echo.
    echo [3/4] 下载 Node.js 18...
    
    powershell -Command "Invoke-WebRequest -Uri 'https://nodejs.org/dist/v18.19.0/node-v18.19.0-win-x64.zip' -OutFile 'temp\nodejs.zip' -UseBasicParsing" 2>nul
    
    if exist "temp\nodejs.zip" (
        echo     解压中...
        powershell -Command "Expand-Archive -Path 'temp\nodejs.zip' -DestinationPath 'temp\nodejs' -Force"
        move "temp\nodejs\node-v18.19.0-win-x64" "%NODE_DIR%" >nul 2>&1
        echo [OK] Node.js安装完成
    ) else (
        echo [X] 下载失败，请检查网络
        pause
        exit /b 1
    )
) else (
    echo [OK] Node.js已安装
)

:: ========== 安装npm依赖 ==========
if not exist "frontend-vue\node_modules" (
    echo.
    echo [4/4] 安装Vue依赖...
    cd frontend-vue
    call "..\%NODE_DIR%\npm.cmd" install --legacy-peer-deps --silent 2>nul
    cd ..
    echo [OK] Vue依赖安装完成
) else (
    echo [OK] Vue依赖已安装
)

:: 清理临时文件
rd /s /q temp 2>nul

echo.
echo ==========================================
echo  环境安装完成！
echo ==========================================
echo.
echo 正在启动服务...
timeout /t 2 /nobreak > nul

:: 设置PATH并启动
set PATH=%PYTHON_DIR%;%NODE_DIR%;%PATH%

:: 启动ML服务
start "ML服务" cmd /k "cd /d %PROJECT_DIR% && python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
start "Flask后端" cmd /k "cd /d %PROJECT_DIR%backend && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 启动Vue前端
start "Vue前端" cmd /k "cd /d %PROJECT_DIR%frontend-vue && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
start http://localhost:8081

echo.
echo 系统已启动！访问: http://localhost:8081
echo.
pause
