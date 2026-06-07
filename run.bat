@echo off
echo ========================================
echo 浮生杂笺 FloNote - 启动脚本
echo ========================================
echo.

echo [1/3] 检查 Flutter 环境...
flutter --version
if %errorlevel% neq 0 (
    echo 错误: 未找到 Flutter 环境，请先安装 Flutter SDK
    pause
    exit /b 1
)
echo.

echo [2/3] 获取依赖...
flutter pub get
if %errorlevel% neq 0 (
    echo 错误: 获取依赖失败
    pause
    exit /b 1
)
echo.

echo [3/3] 启动应用...
echo 正在启动浮生杂笺 FloNote...
flutter run
if %errorlevel% neq 0 (
    echo 错误: 启动应用失败
    pause
    exit /b 1
)

echo.
echo 应用已关闭
pause