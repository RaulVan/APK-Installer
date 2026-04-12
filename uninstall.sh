#!/bin/bash
# APK 安装工具 - 卸载脚本

set -e

SERVICE_NAME="安装 APK 到 Android 设备.workflow"
SERVICES_DIR="$HOME/Library/Services"
APP_PATH="/Applications/APKInstaller.app"
LEGACY_SERVICE_NAMES=(
    "APK安装.workflow"
    "Install APK to Phone.workflow"
    "安装 APK 到手机.workflow"
)

echo "=========================================="
echo "  APK 一键安装工具 - 卸载程序"
echo "=========================================="
echo ""

remove_service() {
    local service_name="$1"
    local service_path="$SERVICES_DIR/$service_name"

    if [[ -d "$service_path" ]]; then
        rm -rf "$service_path"
        echo "✓ 已移除右键服务: $service_name"
    else
        echo "✓ 未发现右键服务: $service_name"
    fi
}

remove_app() {
    if [[ -d "$APP_PATH" ]]; then
        rm -rf "$APP_PATH"
        echo "✓ 已移除旧版 App: $APP_PATH"
    else
        echo "✓ 未发现旧版 App"
    fi
}

refresh_finder() {
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -kill -r -domain local -domain system -domain user >/dev/null 2>&1 || true
    killall Finder >/dev/null 2>&1 || true
    echo "✓ Finder 服务列表已刷新"
}

main() {
    echo "1. 移除当前右键服务..."
    remove_service "$SERVICE_NAME"
    echo ""

    echo "2. 移除旧版右键服务..."
    local service_name
    for service_name in "${LEGACY_SERVICE_NAMES[@]}"; do
        remove_service "$service_name"
    done
    echo ""

    echo "3. 移除旧版 App..."
    remove_app
    echo ""

    echo "4. 刷新 Finder..."
    refresh_finder
    echo ""

    echo "=========================================="
    echo "  卸载完成！"
    echo "=========================================="
    echo ""
}

main
