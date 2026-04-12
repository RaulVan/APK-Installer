#!/bin/bash
# APK 一键安装脚本

ADB=""
TARGET_DEVICE=""
TARGET_DEVICE_MODEL=""
APK_FILES=()

ADB_PATHS=(
    "$HOME/Library/Android/sdk/platform-tools/adb"
    "/opt/homebrew/bin/adb"
    "/usr/local/bin/adb"
)

find_adb() {
    local adb_path
    for adb_path in "${ADB_PATHS[@]}"; do
        if [[ -x "$adb_path" ]]; then
            printf '%s\n' "$adb_path"
            return 0
        fi
    done

    adb_path="$(command -v adb 2>/dev/null)"
    if [[ -n "$adb_path" && -x "$adb_path" ]]; then
        printf '%s\n' "$adb_path"
        return 0
    fi

    return 1
}

escape_for_osascript() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

notify() {
    local title message
    title="$(escape_for_osascript "$1")"
    message="$(escape_for_osascript "$2")"
    osascript -e "display notification \"$message\" with title \"$title\""
}

show_error() {
    local message
    message="$(escape_for_osascript "$1")"
    osascript -e "display dialog \"$message\" with title \"APK 安装失败\" buttons {\"确定\"} default button 1 with icon stop"
}

show_success() {
    local message
    message="$(escape_for_osascript "$1")"
    osascript -e "display dialog \"$message\" with title \"APK 安装成功\" buttons {\"确定\"} default button 1 with icon note"
}

collect_apk_files() {
    APK_FILES=()

    local input_path extension
    for input_path in "$@"; do
        [[ -f "$input_path" ]] || continue

        extension="${input_path##*.}"
        extension="$(printf '%s' "$extension" | tr '[:upper:]' '[:lower:]')"
        [[ "$extension" == "apk" ]] || continue

        APK_FILES+=("$input_path")
    done

    if (( ${#APK_FILES[@]} == 0 )); then
        show_error "未找到可安装的 APK 文件。"
        exit 1
    fi
}

fetch_devices() {
    "$ADB" devices | awk 'NR > 1 && NF > 0 { print $1 "\t" $2 }'
}

filter_devices_by_state() {
    local devices="$1"
    local expected_state="$2"

    awk -F '\t' -v expected_state="$expected_state" '$2 == expected_state { print $0 }' <<<"$devices"
}

has_device_state() {
    local devices="$1"
    local expected_state="$2"

    while IFS=$'\t' read -r _ device_state; do
        [[ -n "$device_state" ]] || continue
        if [[ "$device_state" == "$expected_state" ]]; then
            return 0
        fi
    done <<<"$devices"

    return 1
}

get_device_model() {
    local device_id="$1"
    local device_model

    device_model=$("$ADB" -s "$device_id" shell getprop ro.product.model </dev/null 2>/dev/null | tr -d '\r')
    if [[ -z "$device_model" ]]; then
        device_model="Unknown"
    fi

    printf '%s\n' "$device_model"
}

select_device() {
    local devices="$1"
    local device_ids=()
    local device_labels=()
    local device_id device_state device_model result
    local tmp_script

    while IFS=$'\t' read -r device_id device_state; do
        [[ -n "$device_id" ]] || continue
        [[ "$device_state" == "device" ]] || continue

        device_model="$(get_device_model "$device_id")"
        device_ids+=("$device_id")
        device_labels+=("$device_model ($device_id)")
    done <<<"$devices"

    if (( ${#device_ids[@]} == 0 )); then
        return 1
    fi

    if (( ${#device_ids[@]} == 1 )); then
        printf '%s\n' "${device_ids[0]}"
        return 0
    fi

    tmp_script="$(mktemp)"
    {
        printf 'set deviceList to {'
        local index
        for index in "${!device_labels[@]}"; do
            if (( index > 0 )); then
                printf ', '
            fi
            printf '"%s"' "$(escape_for_osascript "${device_labels[$index]}")"
        done
        printf '}\n'
        cat <<'APPLESCRIPT'
set selectedDevices to choose from list deviceList with title "选择目标设备" with prompt "检测到多台 Android 设备，请选择安装目标：" default items {item 1 of deviceList}
if selectedDevices is false then
    return ""
else
    return item 1 of selectedDevices
end if
APPLESCRIPT
    } >"$tmp_script"

    result="$(osascript "$tmp_script")"
    rm -f "$tmp_script"

    [[ -n "$result" ]] || return 1

    for index in "${!device_labels[@]}"; do
        if [[ "${device_labels[$index]}" == "$result" ]]; then
            printf '%s\n' "${device_ids[$index]}"
            return 0
        fi
    done

    return 1
}

prepare_target_device() {
    local devices authorized_devices

    devices="$(fetch_devices)"
    if [[ -z "$devices" ]]; then
        show_error "未检测到 Android 设备。\n\n请确保：\n1. 设备已通过 USB 连接\n2. 已启用 USB 调试\n3. 已授权此电脑调试"
        exit 1
    fi

    authorized_devices="$(filter_devices_by_state "$devices" "device")"
    if [[ -z "$authorized_devices" ]]; then
        if has_device_state "$devices" "unauthorized"; then
            show_error "设备未授权。\n\n请先在手机上允许 USB 调试授权。"
        elif has_device_state "$devices" "offline"; then
            show_error "设备当前离线。\n\n请重新插拔 USB，或重新打开 USB 调试后再试。"
        else
            show_error "没有可用的 Android 设备。"
        fi
        exit 1
    fi

    TARGET_DEVICE="$(select_device "$authorized_devices")" || exit 0
    [[ -n "$TARGET_DEVICE" ]] || exit 0

    TARGET_DEVICE_MODEL="$(get_device_model "$TARGET_DEVICE")"
}

install_apk_file() {
    local apk_file="$1"
    local show_success_dialog="$2"
    local apk_name install_result exit_code error_msg

    apk_name="$(basename "$apk_file")"
    notify "APK 安装" "正在安装 $apk_name 到 $TARGET_DEVICE_MODEL..."

    install_result=$("$ADB" -s "$TARGET_DEVICE" install -r "$apk_file" 2>&1)
    exit_code=$?

    if [[ $exit_code -eq 0 ]] && grep -q "Success" <<<"$install_result"; then
        if [[ "$show_success_dialog" == "1" ]]; then
            show_success "APK 安装成功！\n\n文件：$apk_name\n设备：$TARGET_DEVICE_MODEL"
        fi
        return 0
    fi

    error_msg="$(grep -E "Failure|Error|error" <<<"$install_result" | head -1)"
    if [[ -z "$error_msg" ]]; then
        error_msg="$install_result"
    fi

    show_error "安装失败：\n$error_msg\n\n文件：$apk_name\n设备：$TARGET_DEVICE_MODEL"
    return 1
}

main() {
    if [[ $# -eq 0 ]]; then
        show_error "未指定 APK 文件。"
        exit 1
    fi

    collect_apk_files "$@"

    ADB="$(find_adb)"
    if [[ -z "$ADB" ]]; then
        show_error "未找到 ADB 工具。\n\n请安装 Android Studio 或通过 Homebrew 安装：\nbrew install android-platform-tools"
        exit 1
    fi

    "$ADB" start-server >/dev/null 2>&1
    prepare_target_device

    local apk_file show_success_dialog
    show_success_dialog=1
    if (( ${#APK_FILES[@]} > 1 )); then
        show_success_dialog=0
    fi

    for apk_file in "${APK_FILES[@]}"; do
        install_apk_file "$apk_file" "$show_success_dialog" || exit 1
    done

    if (( ${#APK_FILES[@]} > 1 )); then
        show_success "APK 安装成功！\n\n共安装 ${#APK_FILES[@]} 个文件\n设备：$TARGET_DEVICE_MODEL"
    fi
}

main "$@"
