#!/bin/bash
# APK 一键安装脚本
# 支持多设备自动选择，使用 macOS 原生对话框

# 配置 ADB 路径（优先使用 Android Studio 自带的 adb）
ADB_PATHS=(
    "$HOME/Library/Android/sdk/platform-tools/adb"
    "/opt/homebrew/bin/adb"
    "/usr/local/bin/adb"
    "$(which adb 2>/dev/null)"
)

# 查找可用的 ADB
find_adb() {
    for adb_path in "${ADB_PATHS[@]}"; do
        if [[ -x "$adb_path" ]]; then
            echo "$adb_path"
            return 0
        fi
    done
    return 1
}

# 显示通知
notify() {
    local title="$1"
    local message="$2"
    osascript -e "display notification \"$message\" with title \"$title\""
}

# 显示错误对话框
show_error() {
    local message="$1"
    osascript -e "display dialog \"$message\" with title \"APK 安装失败\" buttons {\"确定\"} default button 1 with icon stop"
}

# 显示成功对话框
show_success() {
    local message="$1"
    osascript -e "display dialog \"$message\" with title \"APK 安装成功\" buttons {\"确定\"} default button 1 with icon note"
}

# 显示设备选择对话框
select_device() {
    local devices="$1"
    local device_list=""
    local device_array=()
    
    # 解析设备列表
    while IFS= read -r line; do
        if [[ -n "$line" ]]; then
            device_id=$(echo "$line" | awk '{print $1}')
            device_state=$(echo "$line" | awk '{print $2}')
            # 获取设备型号
            device_model=$("$ADB" -s "$device_id" shell getprop ro.product.model 2>/dev/null | tr -d '\r')
            if [[ -z "$device_model" ]]; then
                device_model="Unknown"
            fi
            device_array+=("$device_id")
            if [[ -z "$device_list" ]]; then
                device_list="\"$device_model ($device_id)\""
            else
                device_list="$device_list, \"$device_model ($device_id)\""
            fi
        fi
    done <<< "$devices"
    
    # 如果只有一个设备，直接返回
    if [[ ${#device_array[@]} -eq 1 ]]; then
        echo "${device_array[0]}"
        return 0
    fi
    
    # 显示选择对话框
    local result
    result=$(osascript -e "choose from list {$device_list} with title \"选择目标设备\" with prompt \"检测到多个 Android 设备，请选择安装目标：\" default items {$(echo $device_list | cut -d',' -f1)}")
    
    if [[ "$result" == "false" ]] || [[ -z "$result" ]]; then
        return 1
    fi
    
    # 从选择结果中提取设备 ID
    local selected_id
    selected_id=$(echo "$result" | grep -oE '\([^)]+\)' | tr -d '()')
    echo "$selected_id"
    return 0
}

# 主函数
main() {
    local apk_file="$1"
    
    # 检查参数
    if [[ -z "$apk_file" ]]; then
        show_error "未指定 APK 文件"
        exit 1
    fi
    
    # 检查文件是否存在
    if [[ ! -f "$apk_file" ]]; then
        show_error "APK 文件不存在：\n$apk_file"
        exit 1
    fi
    
    # 检查文件扩展名
    if [[ "${apk_file##*.}" != "apk" ]]; then
        show_error "不是有效的 APK 文件：\n$apk_file"
        exit 1
    fi
    
    # 查找 ADB
    ADB=$(find_adb)
    if [[ -z "$ADB" ]]; then
        show_error "未找到 ADB 工具。\n\n请安装 Android Studio 或通过 Homebrew 安装：\nbrew install android-platform-tools"
        exit 1
    fi
    
    # 启动 ADB 服务
    "$ADB" start-server 2>/dev/null
    
    # 获取已连接的设备
    local devices
    devices=$("$ADB" devices | grep -E "device$|unauthorized$" | grep -v "List")
    
    if [[ -z "$devices" ]]; then
        show_error "未检测到 Android 设备。\n\n请确保：\n1. 设备已通过 USB 连接\n2. 已启用 USB 调试\n3. 已授权此电脑调试"
        exit 1
    fi
    
    # 检查是否有未授权的设备
    if echo "$devices" | grep -q "unauthorized"; then
        show_error "设备未授权。\n\n请在手机上允许 USB 调试授权。"
        exit 1
    fi
    
    # 过滤出已授权的设备
    local authorized_devices
    authorized_devices=$(echo "$devices" | grep "device$")
    
    if [[ -z "$authorized_devices" ]]; then
        show_error "没有可用的设备"
        exit 1
    fi
    
    # 选择设备
    local target_device
    target_device=$(select_device "$authorized_devices")
    
    if [[ -z "$target_device" ]]; then
        # 用户取消选择
        exit 0
    fi
    
    # 获取 APK 文件名
    local apk_name
    apk_name=$(basename "$apk_file")
    
    # 获取设备型号
    local device_model
    device_model=$("$ADB" -s "$target_device" shell getprop ro.product.model 2>/dev/null | tr -d '\r')
    
    # 显示安装中通知
    notify "APK 安装" "正在安装 $apk_name 到 $device_model..."
    
    # 执行安装
    local install_result
    install_result=$("$ADB" -s "$target_device" install -r "$apk_file" 2>&1)
    local exit_code=$?
    
    # 检查安装结果
    if [[ $exit_code -eq 0 ]] && echo "$install_result" | grep -q "Success"; then
        show_success "APK 安装成功！\n\n文件：$apk_name\n设备：$device_model"
    else
        # 解析错误信息
        local error_msg
        error_msg=$(echo "$install_result" | grep -E "Failure|Error|error" | head -1)
        if [[ -z "$error_msg" ]]; then
            error_msg="$install_result"
        fi
        show_error "安装失败：\n$error_msg\n\n文件：$apk_name\n设备：$device_model"
        exit 1
    fi
}

# 执行主函数
main "$@"
