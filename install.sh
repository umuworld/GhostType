#!/bin/bash

# GhostType 安装脚本

set -e

echo "👻 GhostType 安装程序"
echo "===================="
echo ""

# 检查系统
if [[ "$(uname)" != "Darwin" ]]; then
    echo "❌ GhostType 仅支持 macOS"
    exit 1
fi

# 检查 Swift
if ! command -v swiftc &> /dev/null; then
    echo "❌ 未找到 Swift 编译器，请安装 Xcode Command Line Tools："
    echo "   xcode-select --install"
    exit 1
fi

echo "📦 正在编译..."
swiftc -O ghost_type.swift -o ghost_type

echo "📂 正在安装到 /usr/local/bin/..."
sudo mkdir -p /usr/local/bin
sudo cp ghost_type /usr/local/bin/ghost_type
sudo chmod +x /usr/local/bin/ghost_type

echo ""
echo "✅ 安装完成！"
echo ""
echo "使用方法："
echo '  ghost_type "你好世界"'
echo '  ghost_type -f file.txt'
echo '  ghost_type -c'
echo ""
echo "⚠️  首次使用请在 系统设置 → 隐私与安全性 → 辅助功能 中授权终端应用"
