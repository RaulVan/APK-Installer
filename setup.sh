#!/bin/bash
# APK 安装工具 - 安装脚本

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPT_PATH="$SCRIPT_DIR/install_apk.sh"
SERVICE_NAME="安装 APK 到 Android 设备"
SERVICES_DIR="$HOME/Library/Services"
WORKFLOW_PATH="$SERVICES_DIR/$SERVICE_NAME.workflow"
APP_PATH="/Applications/APKInstaller.app"
LEGACY_SERVICE_NAMES=(
    "APK安装.workflow"
    "Install APK to Phone.workflow"
    "安装 APK 到手机.workflow"
)

echo "=========================================="
echo "  APK 一键安装工具 - 安装程序"
echo "=========================================="
echo ""

check_adb() {
    local adb_paths=(
        "$HOME/Library/Android/sdk/platform-tools/adb"
        "/opt/homebrew/bin/adb"
        "/usr/local/bin/adb"
    )
    local adb_path

    for adb_path in "${adb_paths[@]}"; do
        if [[ -x "$adb_path" ]]; then
            echo "✓ 找到 ADB: $adb_path"
            return 0
        fi
    done

    adb_path="$(command -v adb 2>/dev/null)"
    if [[ -n "$adb_path" ]]; then
        echo "✓ 找到 ADB: $adb_path"
        return 0
    fi

    echo "⚠ 未找到 ADB 工具"
    echo ""
    echo "请先安装以下任一方案："
    echo "  1. Android Studio"
    echo "  2. Homebrew: brew install android-platform-tools"
    echo ""
    return 1
}

create_quick_action() {
    echo "正在创建右键服务..."

    mkdir -p "$SERVICES_DIR"
    rm -rf "$WORKFLOW_PATH"
    mkdir -p "$WORKFLOW_PATH/Contents"

    chmod +x "$SCRIPT_PATH"

    cat >"$WORKFLOW_PATH/Contents/document.wflow" <<WFLOW
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>AMApplicationBuild</key>
	<string>523</string>
	<key>AMApplicationVersion</key>
	<string>2.10</string>
	<key>AMDocumentVersion</key>
	<string>2</string>
	<key>actions</key>
	<array>
		<dict>
			<key>action</key>
			<dict>
				<key>AMAccepts</key>
				<dict>
					<key>Container</key>
					<string>List</string>
					<key>Optional</key>
					<true/>
					<key>Types</key>
					<array>
						<string>com.apple.cocoa.path</string>
					</array>
				</dict>
				<key>AMActionVersion</key>
				<string>2.0.3</string>
				<key>AMApplication</key>
				<array>
					<string>Automator</string>
				</array>
				<key>AMCategory</key>
				<string>AMCategoryUtilities</string>
				<key>AMIconName</key>
				<string>Run Shell Script</string>
				<key>AMName</key>
				<string>Run Shell Script</string>
				<key>AMProvides</key>
				<dict>
					<key>Container</key>
					<string>List</string>
					<key>Types</key>
					<array>
						<string>com.apple.cocoa.string</string>
					</array>
				</dict>
				<key>ActionBundlePath</key>
				<string>/System/Library/Automator/Run Shell Script.action</string>
				<key>ActionName</key>
				<string>Run Shell Script</string>
				<key>ActionParameters</key>
				<dict>
					<key>COMMAND_STRING</key>
					<string><![CDATA[
for apk_file in "\$@"; do
    "$SCRIPT_PATH" "\$apk_file"
done
]]></string>
					<key>CheckedForUserDefaultShell</key>
					<true/>
					<key>inputMethod</key>
					<integer>1</integer>
					<key>shell</key>
					<string>/bin/bash</string>
					<key>source</key>
					<string></string>
				</dict>
				<key>BundleIdentifier</key>
				<string>com.apple.RunShellScript</string>
				<key>CFBundleVersion</key>
				<string>2.0.3</string>
				<key>CanShowSelectedItemsWhenRun</key>
				<false/>
				<key>CanShowWhenRun</key>
				<true/>
				<key>Category</key>
				<array>
					<string>AMCategoryUtilities</string>
				</array>
				<key>Class Name</key>
				<string>RunShellScriptAction</string>
				<key>InputUUID</key>
				<string>$(uuidgen)</string>
				<key>Keywords</key>
				<array>
					<string>Shell</string>
					<string>Script</string>
					<string>Command</string>
					<string>Run</string>
					<string>Unix</string>
				</array>
				<key>OutputUUID</key>
				<string>$(uuidgen)</string>
				<key>UUID</key>
				<string>$(uuidgen)</string>
				<key>UnlocalizedApplications</key>
				<array>
					<string>Automator</string>
				</array>
				<key>arguments</key>
				<dict>
					<key>0</key>
					<dict>
						<key>default value</key>
						<integer>0</integer>
						<key>name</key>
						<string>inputMethod</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>0</string>
					</dict>
					<key>1</key>
					<dict>
						<key>default value</key>
						<string></string>
						<key>name</key>
						<string>source</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>4</string>
						<key>uuid</key>
						<string>1</string>
					</dict>
					<key>2</key>
					<dict>
						<key>default value</key>
						<false/>
						<key>name</key>
						<string>CheckedForUserDefaultShell</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>2</string>
					</dict>
					<key>3</key>
					<dict>
						<key>default value</key>
						<string></string>
						<key>name</key>
						<string>COMMAND_STRING</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>3</string>
					</dict>
					<key>4</key>
					<dict>
						<key>default value</key>
						<string>/bin/sh</string>
						<key>name</key>
						<string>shell</string>
						<key>required</key>
						<string>0</string>
						<key>type</key>
						<string>0</string>
						<key>uuid</key>
						<string>4</string>
					</dict>
				</dict>
				<key>isViewVisible</key>
				<integer>1</integer>
				<key>location</key>
				<string>449.000000:253.000000</string>
				<key>nibPath</key>
				<string>/System/Library/Automator/Run Shell Script.action/Contents/Resources/Base.lproj/main.nib</string>
			</dict>
			<key>isViewVisible</key>
			<integer>1</integer>
		</dict>
	</array>
	<key>connectors</key>
	<dict/>
	<key>workflowMetaData</key>
	<dict>
		<key>serviceInputTypeIdentifier</key>
		<string>com.apple.Automator.fileSystemObject</string>
		<key>serviceOutputTypeIdentifier</key>
		<string>com.apple.Automator.nothing</string>
		<key>serviceProcessesInput</key>
		<integer>0</integer>
		<key>workflowTypeIdentifier</key>
		<string>com.apple.Automator.servicesMenu</string>
	</dict>
</dict>
</plist>
WFLOW

    cat >"$WORKFLOW_PATH/Contents/Info.plist" <<'INFOPLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSServices</key>
    <array>
        <dict>
            <key>NSMenuItem</key>
            <dict>
                <key>default</key>
                <string>安装 APK 到 Android 设备</string>
            </dict>
            <key>NSMessage</key>
            <string>runWorkflowAsService</string>
            <key>NSRequiredContext</key>
            <dict>
                <key>NSTextContent</key>
                <string>FilePath</string>
            </dict>
            <key>NSSendFileTypes</key>
            <array>
                <string>com.android.package-archive</string>
                <string>public.data</string>
            </array>
        </dict>
    </array>
</dict>
</plist>
INFOPLIST

    echo "✓ 右键服务已创建: $WORKFLOW_PATH"
}

remove_legacy_app() {
    if [[ -d "$APP_PATH" ]]; then
        echo "正在卸载旧版 App..."
        rm -rf "$APP_PATH"
        echo "✓ 已移除: $APP_PATH"
    else
        echo "✓ 未发现旧版 App"
    fi
}

remove_legacy_services() {
    local service_name

    for service_name in "${LEGACY_SERVICE_NAMES[@]}"; do
        if [[ -d "$SERVICES_DIR/$service_name" ]]; then
            echo "正在移除旧版右键服务: $service_name"
            rm -rf "$SERVICES_DIR/$service_name"
        fi
    done

    echo "✓ 旧版右键服务已清理"
}

refresh_services() {
    /System/Library/CoreServices/pbs -flush >/dev/null 2>&1 || true
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$WORKFLOW_PATH" >/dev/null 2>&1 || true
    killall Finder >/dev/null 2>&1 || true
    echo "✓ Finder 服务列表已刷新"
}

main() {
    echo "1. 检查 ADB..."
    check_adb || true
    echo ""

    echo "2. 创建右键服务..."
    create_quick_action
    echo ""

    echo "3. 清理旧版右键服务..."
    remove_legacy_services
    echo ""

    echo "4. 清理旧版 App..."
    remove_legacy_app
    echo ""

    echo "5. 刷新 Finder..."
    refresh_services
    echo ""

    echo "=========================================="
    echo "  安装完成！"
    echo "=========================================="
    echo ""
    echo "使用方法："
    echo "  1. 在 Finder 中右键点击 .apk 文件"
    echo "  2. 选择「快速操作」"
    echo "  3. 点击「$SERVICE_NAME」"
    echo ""
    echo "如果右键菜单暂时没出现："
    echo "  1. 重新打开 Finder 窗口"
    echo "  2. 或注销后重新登录 macOS"
    echo ""
}

main
