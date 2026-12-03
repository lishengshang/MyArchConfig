#!/bin/bash
#
# matugen-update.sh — matugen 主题生成入口：壁纸 → 全套 colors.* 主题产物。
#
# 调用方: wallpaper-theme-daemon.sh（壁纸切换请求的主消费者）与命令行手动运行。
# 参数: [WALLPAPER] 壁纸路径；-f/--force 强制重生成；-n/--no-index 交互选色；
#   --cache-only 只生成调色板缓存；--appearance 刷新会话明暗并保留当前主色。
set -euo pipefail

CACHE_DIR="$HOME/.cache/matugen-strategy"
UPDATE_CACHE_DIR="$HOME/.cache/matugen-update"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/matugen"
SESSION_CONFIG="$CONFIG_DIR/config.toml"
WALLPAPER_CONFIG="$CONFIG_DIR/wallpaper.toml"

show_help() {
    cat <<'EOF'
Usage: matugen-update.sh [OPTIONS] [WALLPAPER]
  -n, --no-index   在终端交互选择主色
  -f, --force      即使壁纸和调色板相同，也重建主题
      --cache-only  只准备自动选色缓存
      --appearance  刷新会话明暗，没有壁纸时延后
EOF
}

WALLPAPER=""
NO_INDEX=false
FORCE_UPDATE=false
CACHE_ONLY=false
APPEARANCE_ONLY=false
ARGS=("$@")
while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help) show_help; exit 0 ;;
        -n|--no-index) NO_INDEX=true ;;
        -f|--force) FORCE_UPDATE=true ;;
        --cache-only) CACHE_ONLY=true ;;
        --appearance) APPEARANCE_ONLY=true ;;
        *) WALLPAPER="$1" ;;
    esac
    shift
done

if [[ "$CACHE_ONLY" == true && "$NO_INDEX" == true ]]; then
    printf '%s\n' '--cache-only 与交互选色 -n 不能同时使用。' >&2
    exit 2
fi

desktop="${XDG_CURRENT_DESKTOP:-${XDG_SESSION_DESKTOP:-}}"
if [[ "$CACHE_ONLY" == false && ( ":${desktop,,}:" == *:kde:* || ":${desktop,,}:" == *:plasma:* ) ]]; then
    printf '%s\n' 'Matugen: KDE 会话跳过 Niri 主题更新。'
    exit 0
fi

# 由 flock 父进程持锁，子进程及其后台主题钩子都不会继承锁。
if [[ "${MATUGEN_UPDATE_LOCKED:-}" != 1 ]]; then
    mkdir -p -- "$UPDATE_CACHE_DIR"
    exec flock --close "$UPDATE_CACHE_DIR/theme.lock" env MATUGEN_UPDATE_LOCKED=1 /bin/bash "$0" "${ARGS[@]}"
fi
unset MATUGEN_UPDATE_LOCKED

fail() {
    printf 'Matugen: %s\n' "$1" >&2
    if [[ "$CACHE_ONLY" == false ]]; then
        notify-send "Matugen Error" "$1" || true
    fi
    exit 1
}

read_setting() {
    local path="$1" default="$2" value=""
    if [[ -f "$path" ]]; then
        value=$(sed 's/^[[:space:]]*//; s/[[:space:]]*$//' "$path")
    fi
    printf '%s\n' "${value:-$default}"
}

hash_values() {
    printf '%s\0' "$@" | sha256sum | cut -d ' ' -f1
}

# 优先使用聚焦显示器的壁纸，Waypaper 为后备来源。
WAYPAPER_CONFIG="$HOME/.config/waypaper/config.ini"
if [ -z "$WALLPAPER" ]; then
    if command -v niri &>/dev/null && command -v awww &>/dev/null; then
        FOCUSED_OUTPUT=$(niri msg --json focused-output | jq -r '.name // empty' || true)

        if [ -n "$FOCUSED_OUTPUT" ]; then
            DETECTED_WALL=$(awww query | awk -v output="$FOCUSED_OUTPUT" '
                index($0, ": " output ":") == 1 && (start = index($0, "image: ")) {
                    print substr($0, start + length("image: "))
                    exit
                }
            ' || true)
            if [ -n "$DETECTED_WALL" ] && [ -f "$DETECTED_WALL" ]; then
                WALLPAPER="$DETECTED_WALL"
            fi
        fi
    fi

    # Fallback 降级方案：读取 waypaper 配置文件
    if [ -z "$WALLPAPER" ] && [ -f "$WAYPAPER_CONFIG" ]; then
        WP_PATH=$(sed -n 's/^wallpaper[[:space:]]*=[[:space:]]*//p' "$WAYPAPER_CONFIG")
        WP_PATH="${WP_PATH/#\~/$HOME}"
        if [ -n "$WP_PATH" ] && [ -f "$WP_PATH" ]; then
            WALLPAPER="$WP_PATH"
        elif [ -n "$WP_PATH" ]; then
            # wallpaper 字段指向的文件已不存在 (可能被清理), 取 folder 里最新的一张图兜底
            WP_FOLDER=$(sed -n 's/^folder[[:space:]]*=[[:space:]]*//p' "$WAYPAPER_CONFIG")
            WP_FOLDER="${WP_FOLDER/#\~/$HOME}"
            if [ -d "$WP_FOLDER" ]; then
                FALLBACK_IMG=$(find "$WP_FOLDER" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.jpeg' -o -iname '*.webp' \) -printf '%T@\t%p\n' 2>/dev/null | sort -rn | sed -n '1p' | cut -f2- || true)
                if [ -n "$FALLBACK_IMG" ] && [ -f "$FALLBACK_IMG" ]; then
                    WALLPAPER="$FALLBACK_IMG"
                fi
            fi
        fi
    fi
fi


if [[ ! -f "$WALLPAPER" ]]; then
    if [[ "$APPEARANCE_ONLY" == true ]]; then
        printf '%s\n' 'Matugen: 等待可用壁纸后应用当前外观。'
        exit 0
    fi
    fail "无法找到壁纸路径。"
fi
WALLPAPER=$(realpath -e -- "$WALLPAPER")
STRATEGY=$(read_setting "$CACHE_DIR/type" scheme-tonal-spot)
MODE=dark
if [[ ":${desktop,,}:" == *:niri:* || ( -z "$desktop" && -n "${NIRI_SOCKET:-}" ) ]]; then
    source "$(dirname -- "${BASH_SOURCE[0]}")/niri-appearance-mode.sh"
    MODE=$(niri_appearance_mode)
fi
INDEX_MODE=$(read_setting "$CACHE_DIR/index_mode" 0)
if [[ "$CACHE_ONLY" == false ]]; then
    SESSION_CONFIG_HASH=$(sha256sum < "$SESSION_CONFIG")
    WALLPAPER_CONFIG_HASH=$(sha256sum < "$WALLPAPER_CONFIG")
    SETTINGS_KEY=$(hash_values "$STRATEGY" "$MODE" "$INDEX_MODE" "$SESSION_CONFIG_HASH" "$WALLPAPER_CONFIG_HASH")
fi

# 纳秒级 mtime/ctime 和 inode 可区分同路径替换及同尺寸覆写。
WALL_SIGNATURE=$(stat -Lc '%d:%i:%s:%y:%z' -- "$WALLPAPER")
WALL_HASH=$(hash_values "$WALLPAPER" "$WALL_SIGNATURE")
STATE_FILE="$UPDATE_CACHE_DIR/applied-theme"
INCOMPLETE_FILE="$UPDATE_CACHE_DIR/apply-incomplete"
CURRENT_WALL="$HOME/.cache/.current_wallpaper"
LAST_WALL_HASH="" LAST_SETTINGS="" LAST_INDEX="" LAST_FINGERPRINT="" LAST_WALLPAPER_FINGERPRINT=""
LAST_SOURCE_COLOR=""
if [[ -f "$STATE_FILE" ]]; then
    read -r LAST_WALL_HASH LAST_SETTINGS LAST_INDEX LAST_FINGERPRINT LAST_WALLPAPER_FINGERPRINT LAST_SOURCE_COLOR \
        < "$STATE_FILE" || true
fi
if [[ "$FORCE_UPDATE" == false && "$NO_INDEX" == false && "$CACHE_ONLY" == false &&
      ! -e "$INCOMPLETE_FILE" &&
      ( "$INDEX_MODE" != random || "$APPEARANCE_ONLY" == true ) &&
      -n "$LAST_WALLPAPER_FINGERPRINT" && "$WALL_HASH" == "$LAST_WALL_HASH" &&
      "$SETTINGS_KEY" == "$LAST_SETTINGS" && "$(readlink -- "$CURRENT_WALL")" == "$WALLPAPER" ]]; then
    printf '%s\n' 'Wallpaper and color settings unchanged; skipping theme reload.'
    exit 0
fi

SHRUNK_CACHE_DIR="$CACHE_DIR/shrunk_images"
PALETTE_CACHE_DIR="$CACHE_DIR/palettes"
INDEX_CACHE_DIR="$CACHE_DIR/indices"
mkdir -p -- "$SHRUNK_CACHE_DIR" "$PALETTE_CACHE_DIR" "$INDEX_CACHE_DIR"
WORK_DIR=$(mktemp -d "$CACHE_DIR/.update.XXXXXXXX")
trap 'rm -rf -- "$WORK_DIR"' EXIT

prepare_image() {
    local mime dimensions width height
    local cached_image="$SHRUNK_CACHE_DIR/$WALL_HASH.png"
    TARGET_IMAGE="$WALLPAPER"
    if [[ -s "$cached_image" ]]; then
        TARGET_IMAGE="$cached_image"
        return
    fi
    mime=$(file -b --mime-type -- "$WALLPAPER")
    if [[ "$mime" != image/webp ]]; then
        dimensions=$(identify -ping -format '%w %h' "${WALLPAPER}[0]" 2>/dev/null || true)
        read -r width height <<< "$dimensions"
        if [[ ! "$width" =~ ^[0-9]+$ || ! "$height" =~ ^[0-9]+$ ]] ||
            (( width <= 1600 && height <= 1600 )); then
            return
        fi
    fi
    local temporary_image="$WORK_DIR/image.png"
    if command -v magick >/dev/null; then
        magick "${WALLPAPER}[0]" -auto-orient -resize '1600x1600>' -strip "$temporary_image"
    elif command -v convert >/dev/null; then
        convert "${WALLPAPER}[0]" -auto-orient -resize '1600x1600>' -strip "$temporary_image"
    else
        ffmpeg -loglevel error -y -i "$WALLPAPER" -frames:v 1 \
            -vf "scale='min(1600,iw)':'min(1600,ih)':force_original_aspect_ratio=decrease" "$temporary_image"
    fi || fail "图片缩放失败，无法生成缓存: $(basename -- "$WALLPAPER")"
    mv -- "$temporary_image" "$cached_image"
    TARGET_IMAGE="$cached_image"
}

select_index() {
    local path="$INDEX_CACHE_DIR/$WALL_HASH" cached_indices="" index start position
    local -a indices=()
    local pattern='^[0-4]( [0-4])*$'
    if [[ -r "$path" ]]; then
        IFS= read -r cached_indices < "$path" || true
    fi
    if [[ ! "$cached_indices" =~ $pattern ]]; then
        prepare_image
        for index in {0..4}; do
            if matugen image "$TARGET_IMAGE" --source-color-index "$index" --dry-run --quiet &>/dev/null; then
                indices+=("$index")
            fi
        done
        if (( ${#indices[@]} == 0 )); then
            indices=(0)
        fi
        # 把随机起点保存在图片缓存中，使下一次正式应用能复用预取结果。
        start=$((RANDOM % ${#indices[@]}))
        local -a rotated=("${indices[@]:start}" "${indices[@]:0:start}")
        cached_indices="${rotated[*]}"
        printf '%s\n' "$cached_indices" > "$WORK_DIR/indices"
        mv -- "$WORK_DIR/indices" "$path"
    fi
    read -r -a indices <<< "$cached_indices"
    SELECTED_INDEX=${indices[0]}
    if [[ "$WALL_HASH" == "$LAST_WALL_HASH" ]]; then
        for position in "${!indices[@]}"; do
            if [[ "${indices[position]}" == "$LAST_INDEX" ]]; then
                SELECTED_INDEX=${indices[(position + 1) % ${#indices[@]}]}
                break
            fi
        done
    fi
}

valid_palette() {
    jq -e '(.base16 | type == "object" and length > 0) and
        (.colors.primary.default.color | type == "string") and
        (.colors.source_color.default.color | type == "string")' "$1" &>/dev/null
}

extract_palette() {
    matugen image "$TARGET_IMAGE" -t "$STRATEGY" -m "$MODE" \
        --dry-run --json hex --quiet "$@" > "$WORK_DIR/palette.json" &&
        valid_palette "$WORK_DIR/palette.json"
}

SELECTED_INDEX=0
if [[ "$NO_INDEX" == true ]]; then
    prepare_image
    # 选色菜单走终端 stderr，JSON 单独捕获并供全部模板共用。
    extract_palette || fail "Matugen 交互选色失败，主题未更新。"
    PALETTE_FILE="$WORK_DIR/palette.json"
    SELECTED_INDEX=manual
elif [[ "$APPEARANCE_ONLY" == true && "$WALL_HASH" == "$LAST_WALL_HASH" &&
        "$LAST_INDEX" == manual && "$LAST_SOURCE_COLOR" =~ ^#[[:xdigit:]]{6}$ ]]; then
    # Reuse a source selected with -n, for which there is no automatic index.
    SELECTED_INDEX=manual
    PALETTE_FILE="$WORK_DIR/palette.json"
    if ! matugen color hex "$LAST_SOURCE_COLOR" -t "$STRATEGY" -m "$MODE" \
        --dry-run --json hex --quiet > "$PALETTE_FILE" || ! valid_palette "$PALETTE_FILE"; then
        fail "无法恢复手选主色。"
    fi
else
    if [[ "$INDEX_MODE" == random ]]; then
        if [[ "$APPEARANCE_ONLY" == true && "$WALL_HASH" == "$LAST_WALL_HASH" && "$LAST_INDEX" =~ ^[0-4]$ ]]; then
            SELECTED_INDEX="$LAST_INDEX"
        else
            select_index
        fi
    fi
    PALETTE_KEY=$(hash_values "$WALL_HASH" "$STRATEGY" "$MODE" "$SELECTED_INDEX")
    PALETTE_FILE="$PALETTE_CACHE_DIR/$PALETTE_KEY.json"
    if ! valid_palette "$PALETTE_FILE"; then
        prepare_image
        extract_palette --source-color-index "$SELECTED_INDEX" ||
            fail "调色板生成失败: $(basename -- "$WALLPAPER")"
        mv -- "$WORK_DIR/palette.json" "$PALETTE_FILE"
    fi
fi
if [[ "$CACHE_ONLY" == true ]]; then
    printf 'Palette cached: %s\n' "$PALETTE_FILE"
    exit 0
fi
if [[ "$(stat -Lc '%d:%i:%s:%y:%z' -- "$WALLPAPER")" != "$WALL_SIGNATURE" ]]; then
    fail "取色期间壁纸已变化: $(basename -- "$WALLPAPER")"
fi

# 去掉壁纸路径等元数据，同时计入桌面和 Fcitx5 两套主题渲染所需的颜色。
PALETTE_HASH=$(jq -cS '{colors, base16}' "$PALETTE_FILE" | sha256sum | cut -d ' ' -f1)
FINGERPRINT=$(hash_values "$MODE" "$PALETTE_HASH" "$SESSION_CONFIG_HASH")
DARK_PALETTE_HASH=$(jq -cS '.colors | map_values(.dark)' "$PALETTE_FILE" | sha256sum | cut -d ' ' -f1)
WALLPAPER_FINGERPRINT=$(hash_values "$DARK_PALETTE_HASH" "$WALLPAPER_CONFIG_HASH")
SOURCE_COLOR=$(jq -r '.colors.source_color.default.color' "$PALETTE_FILE")
if [[ -e "$INCOMPLETE_FILE" ]]; then
    LAST_FINGERPRINT=""
    LAST_WALLPAPER_FINGERPRINT=""
fi
if [[ "$FORCE_UPDATE" == true || "$FINGERPRINT" != "$LAST_FINGERPRINT" ||
      "$WALLPAPER_FINGERPRINT" != "$LAST_WALLPAPER_FINGERPRINT" ]]; then
    # Keep the old selection available even if a render publishes only partly.
    touch -- "$INCOMPLETE_FILE"
fi
if [[ "$FORCE_UPDATE" == true || "$FINGERPRINT" != "$LAST_FINGERPRINT" ]]; then
    matugen json "$PALETTE_FILE" --config "$SESSION_CONFIG" -t "$STRATEGY" -m "$MODE" ||
        fail "主题生成失败，状态未更新。"
    FCITX_UPDATE="$HOME/.config/matugen/scripts/matugen-fcitx5.sh"
    if [[ -x "$FCITX_UPDATE" ]]; then
        "$FCITX_UPDATE" "$WALLPAPER" "$SELECTED_INDEX" "$STRATEGY" "$PALETTE_FILE" "$MODE" ||
            fail "Fcitx5 主题应用失败。"
    fi
else
    printf '%s\n' 'Desktop palette unchanged; skipping desktop theme reload.'
fi
if [[ "$FORCE_UPDATE" == true || "$WALLPAPER_FINGERPRINT" != "$LAST_WALLPAPER_FINGERPRINT" ]]; then
    # Matugen's JSON importer keeps the stored default even when passed -m dark.
    dark_palette="$WORK_DIR/dark-palette.json"
    jq '(.colors, .base16) |= map_values(.default = .dark) |
        .mode = "dark" | .is_dark_mode = true' "$PALETTE_FILE" > "$dark_palette"
    matugen json "$dark_palette" --config "$WALLPAPER_CONFIG" -t "$STRATEGY" -m dark ||
        fail "壁纸配色生成失败，状态未更新。"
fi

ln -sfnT -- "$WALLPAPER" "$CURRENT_WALL"
printf '%s\n' "$WALLPAPER" > "$CACHE_DIR/last_wallpaper"
printf '%s\n' "$WALLPAPER" > "$UPDATE_CACHE_DIR/last_wallpaper_path"
if [[ "$SELECTED_INDEX" == manual ]]; then
    rm -f -- "$CACHE_DIR/current_index"
else
    printf '%s\n' "$SELECTED_INDEX" > "$CACHE_DIR/current_index"
fi
printf '%s %s %s %s %s %s\n' "$WALL_HASH" "$SETTINGS_KEY" "$SELECTED_INDEX" "$FINGERPRINT" \
    "$WALLPAPER_FINGERPRINT" "$SOURCE_COLOR" > "$WORK_DIR/applied-theme"
mv -- "$WORK_DIR/applied-theme" "$STATE_FILE"
rm -f -- "$INCOMPLETE_FILE"
