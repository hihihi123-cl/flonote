#!/bin/bash

echo "========================================"
echo "浮生杂笺 FloNote - 启动脚本"
echo "========================================"
echo

echo "[1/3] 检查 Flutter 环境..."
if ! command -v flutter &> /dev/null; then
    echo "错误: 未找到 Flutter 环境，请先安装 Flutter SDK"
    exit 1
fi
flutter --version
echo

echo "[2/3] 获取依赖..."
if ! flutter pub get; then
    echo "错误: 获取依赖失败"
    exit 1
fi
echo

echo "[3/3] 启动应用..."
echo "正在启动浮生杂笺 FloNote..."
if ! flutter run; then
    echo "错误: 启动应用失败"
    exit 1
fi

echo
echo "应用已关闭"