@echo off
chcp 65001
title 系统修复并重启
color 0A

echo ==========================================
echo  修复输入框样式并重启服务
echo ==========================================
echo.

set PYTHON_DIR=d:\zdw_project\python311
set NODE_DIR=d:\zdw_project\nodejs\node-v18.19.0-win-x64

:: 关闭所有服务
echo [*] 关闭现有服务...
taskkill /F /FI "WindowTitle eq ML服务*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Flask后端*" > nul 2>&1
taskkill /F /FI "WindowTitle eq Vue前端*" > nul 2>&1
taskkill /F /IM python.exe > nul 2>&1
taskkill /F /IM node.exe > nul 2>&1
timeout /t 2 /nobreak > nul
echo [OK] 已关闭
echo.

:: 启动ML服务
echo [1/3] 启动ML服务...
start "ML服务" cmd /k "cd /d d:\zdw_project && set PATH=%PYTHON_DIR%;%PATH% && python311\python.exe ml-service\ml_api.py"
timeout /t 8 /nobreak > nul

:: 启动Flask后端
echo [2/3] 启动Flask后端...
start "Flask后端" cmd /k "cd /d d:\zdw_project\backend && set PATH=%PYTHON_DIR%;%PATH% && python.exe app.py"
timeout /t 5 /nobreak > nul

:: 启动Vue前端（带缓存清除）
echo [3/3] 启动Vue前端（已修复输入框样式）...
cd d:\zdw_project\frontend-vue
rd /s /q node_modules\.cache 2>nul
start "Vue前端" cmd /k "cd /d d:\zdw_project\frontend-vue && set PATH=%NODE_DIR%;%PATH% && npm run serve"
timeout /t 15 /nobreak > nul

:: 打开浏览器
echo [*] 打开浏览器...
start http://localhost:8081

echo.
echo ==========================================
echo  修复完成！
echo ==========================================
echo.
echo 修复内容：
echo   1. 输入框加减按钮移至右侧
echo   2. 文本框宽度调整，不再被遮挡
echo   3. 后端API已更新
echo.
echo 访问地址：http://localhost:8081
echo.
echo 提示：
echo   - 如果还有404错误，请按Ctrl+F5强制刷新
echo   - 输入框现在应该可以正常显示和编辑了
echo.
pause
