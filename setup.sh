#!/bin/bash
# APK 安装工具 - 安装脚本

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="APKInstaller.app"

echo "=========================================="
echo "  APK 一键安装工具 - 安装程序"
echo "=========================================="
echo ""

# 检查 ADB 是否存在
check_adb() {
    local adb_paths=(
        "$HOME/Library/Android/sdk/platform-tools/adb"
        "/opt/homebrew/bin/adb"
        "/usr/local/bin/adb"
    )
    
    for adb_path in "${adb_paths[@]}"; do
        if [[ -x "$adb_path" ]]; then
            echo "✓ 找到 ADB: $adb_path"
            return 0
        fi
    done
    
    echo "⚠ 未找到 ADB 工具"
    echo ""
    echo "请选择安装方式："
    echo "  1. 安装 Android Studio (推荐)"
    echo "  2. 使用 Homebrew: brew install android-platform-tools"
    echo ""
    return 1
}

# 安装应用
install_app() {
    echo "正在安装 APK Installer 应用..."
    
    # 设置权限
    chmod +x "$SCRIPT_DIR/$APP_NAME/Contents/MacOS/APKInstaller"
    chmod +x "$SCRIPT_DIR/install_apk.sh"
    
    # 复制到 Applications
    if [[ -d "/Applications/$APP_NAME" ]]; then
        echo "  移除旧版本..."
        rm -rf "/Applications/$APP_NAME"
    fi
    
    cp -R "$SCRIPT_DIR/$APP_NAME" /Applications/
    
    echo "✓ 应用已安装到: /Applications/$APP_NAME"
}

# 设置为 APK 默认打开方式
setup_default_app() {
    echo "正在注册文件类型..."
    
    # 刷新 Launch Services 数据库
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "/Applications/$APP_NAME" 2>/dev/null || true
    
    echo "✓ 文件类型已注册"
}

# 主流程
main() {
    echo "1. 检查 ADB..."
    check_adb || true
    echo ""
    
    echo "2. 安装应用..."
    install_app
    echo ""
    
    echo "3. 注册文件类型..."
    setup_default_app
    echo ""
    
    echo "=========================================="
    echo "  安装完成！"
    echo "=========================================="
    echo ""
    echo "使用方法："
    echo ""
    echo "  方法一：右键打开"
    echo "    1. 右键点击 .apk 文件"
    echo "    2. 选择「打开方式」→「APK Installer」"
    echo ""
    echo "  方法二：拖放安装"
    echo "    将 .apk 文件拖放到 /Applications/APKInstaller.app"
    echo ""
    echo "  方法三：设为默认（推荐）"
    echo "    1. 右键点击任意 .apk 文件"
    echo "    2. 选择「显示简介」"
    echo "    3. 在「打开方式」中选择「APK Installer」"
    echo "    4. 点击「全部更改」"
    echo "    之后双击 APK 即可安装"
    echo ""
}

main
