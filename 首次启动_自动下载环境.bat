@echo off
chcp 65001
title 污水管网系统 - 自动环境安装
color 0A

echo ==========================================
echo  首次启动 - 自动下载环境
echo ==========================================
echo.
echo 本脚本将自动下载并配置运行环境
echo 需要网络连接，请确保电脑已联网
echo.

set PROJECT_DIR=%~dp0
set PYTHON_DIR=%PROJECT_DIR%python311
set NODE_DIR=%PROJECT_DIR%nodejs

echo [*] 项目目录：%PROJECT_DIR%
echo.

:: 检查Python
if not exist "%PYTHON_DIR%\python.exe" (
    echo [1/3] Python未安装，正在下载...
    echo   下载Python 3.11嵌入版（约10MB）...
    
    powershell -Command "Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.11.8/python-3.11.8-embed-amd64.zip' -OutFile '%PROJECT_DIR%python.zip' -UseBasicParsing"
    
    if exist "%PROJECT_DIR%python.zip" (
        echo   解压Python...
        powershell -Command "Expand-Archive -Path '%PROJECT_DIR%python.zip' -DestinationPath '%PYTHON_DIR%' -Force"
        del "%PROJECT_DIR%python.zip"
        
        :: 安装pip
        echo   安装pip...
        powershell -Command "Invoke-WebRequest -Uri 'https://bootstrap.pypa.io/get-pip.py' -OutFile '%PYTHON_DIR%\get-pip.py' -UseBasicParsing"
        "%PYTHON_DIR%\python.exe" "%PYTHON_DIR%\get-pip.py" --no-warn-script-location
        
        :: 安装依赖
        echo   安装Python依赖...
        "%PYTHON_DIR%\python.exe" -m pip install flask flask-cors numpy pandas scikit-learn xgboost tensorflow-cpu --no-warn-script-location
        
        echo [OK] Python安装完成
    ) else (
        echo [X] Python下载失败，请检查网络
        pause
        exit /b 1
    )
) else (
    echo [OK] Python已安装
)

echo.

:: 检查Node.js
if not exist "%NODE_DIR%\node.exe" (
    echo [2/3] Node.js未安装，正在下载...
    echo   下载Node.js 18（约30MB）...
    
    powershell -Command "Invoke-WebRequest -Uri 'https://nodejs.org/dist/v18.19.0/node-v18.19.0-win-x64.zip' -OutFile '%PROJECT_DIR%nodejs.zip' -UseBasicParsing"
    
    if exist "%PROJECT_DIR%nodejs.zip" (
        echo   解压Node.js...
        powershell -Command "Expand-Archive -Path '%PROJECT_DIR%nodejs.zip' -DestinationPath '%NODE_DIR%' -Force"
        del "%PROJECT_DIR%nodejs.zip"
        
        :: 重命名目录
        move "%NODE_DIR%\node-v18.19.0-win-x64" "%NODE_DIR%\temp" >nul 2>&1
        xcopy /s /e /i /q "%NODE_DIR%\temp" "%NODE_DIR%" >nul
        rd /s /q "%NODE_DIR%\temp" >nul 2>&1
        
        echo [OK] Node.js安装完成
    ) else (
        echo [X] Node.js下载失败，请检查网络
        pause
        exit /b 1
    )
) else (
    echo [OK] Node.js已安装
)

echo.

:: 检查npm依赖
if not exist "frontend-vue\node_modules" (
    echo [3/3] 安装Vue依赖...
    cd frontend-vue
    call "%NODE_DIR%\npm.cmd" install --legacy-peer-deps
    cd ..
    echo [OK] Vue依赖安装完成
) else (
    echo [OK] Vue依赖已安装
)

echo.
echo ==========================================
echo  环境安装完成！
echo ==========================================
echo.

:: 启动服务
echo [*] 启动所有服务...
echo.

set PATH=%PYTHON_DIR%;%NODE_DIR%;%PATH%

:: 启动ML服务
echo [1/3] 启动ML服务...
start "ML服务" cmd /k "cd /d %PROJECT_DIR% && python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
echo [2/3] 启动Flask后端...
start "Flask后端" cmd /k "cd /d %PROJECT_DIR%backend && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 启动Vue前端
echo [3/3] 启动Vue前端...
start "Vue前端" cmd /k "cd /d %PROJECT_DIR%frontend-vue && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
echo [*] 打开浏览器...
start http://localhost:8081

echo.
echo ==========================================
echo  启动完成！
echo ==========================================
echo.
echo 访问地址：http://localhost:8081
echo.
pause
