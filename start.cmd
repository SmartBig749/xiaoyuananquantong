@echo off
chcp 65001 >nul
echo ================================================
echo    校园安全通自动答题工具 - 启动 (xiaoyuananquantong)
echo ================================================
echo.

echo [1] 检查 Python 环境...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未检测到 Python，请先安装 Python 3.8 或更高版本
    echo 下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)
echo [✓] Python 环境正常
echo.

echo [2] 创建必要目录...
if not exist "logs" mkdir logs
echo [✓] 完成
echo.

echo [3] 启动服务...
echo.
echo   主界面:  http://localhost:8090
echo   提示: 平台已启用微信验证，CollegeId/SESSION 请按 README 抓包获取
echo   按 Ctrl+C 停止服务
echo ================================================
echo.

python server.py

pause
