#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "==> 检查 Xcode"
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "未找到 Xcode，请先从 Mac App Store 安装 Xcode。"
  exit 1
fi

echo "==> 检查 xcodegen"
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "未找到 xcodegen。"
  if ! command -v brew >/dev/null 2>&1; then
    echo "未找到 Homebrew。请先安装 Homebrew，然后重新运行本脚本："
    echo '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
  fi
  echo "正在通过 Homebrew 安装 xcodegen..."
  brew install xcodegen
fi

echo "==> 生成 Xcode 工程"
xcodegen generate

echo ""
echo "==> 完成：ClipboardKeyboard.xcodeproj 已生成"
echo "下一步：双击打开该工程，在 Signing & Capabilities 里选择你的 Apple ID 作为 Team，"
echo "       选中你的 iPhone 作为运行目标，按 Cmd+R 安装。"
