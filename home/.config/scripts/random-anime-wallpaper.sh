#!/bin/bash
# 随机下载动漫壁纸并应用 (Mod+Shift+F10)。
# 依赖 wallpaper-lib.sh (同目录公共库): 锁 / 通知 / 日志 / waypaper 同步 / 主题后处理。
# wallpaper-dedup.py 用 Python 3 与 ImageMagick 比对文件哈希和视觉指纹。
# 日志: ~/.local/state/wallpaper/wallpaper.log 记录每个源的尝试与失败原因、
#   下载摘要 (源/URL/尺寸/大小/哈希)、超分决策与结果、应用与清理 —— 查看用
#   `tail -f ~/.local/state/wallpaper/wallpaper.log`。

# ================= 默认配置 =================
# 源池: name|url|extractor
#   extractor 为空 = 直出图源 (url 即图片地址)
#   extractor 非空 = JSON API 源: jq 输出原图地址，从未下载过的候选中随机选取
SOURCES=(
    "dmoe|https://www.dmoe.cc/random.php|"
    "paugram|https://api.paugram.com/wallpaper/?source=sina|"
    "paiii|https://t.paiii.cn/api/random|"
    "yppp|https://api.yppp.net/pc.php|"
    "uapis|https://uapis.cn/api/v1/random/image?category=acg&type=pc|"
    "touhou|https://img.paulzzh.com/touhou/random?size=pc|"
    "anosu|https://api.anosu.top/img|"
    "zhuqiy|https://rimg.zhuqiy.top/api/random?type=pc|"
    "horosama|https://api.horosama.com/random.php?type=pc|"
    "98qy|https://www.98qy.com/sjbz/api.php?method=pc&lx=dongman|"
    "mwm-pc|https://t.mwm.moe/pc|"
    "mwm-fj|https://t.mwm.moe/fj|"
    "xl0408|https://imgapi.xl0408.top/index.php|"
    "r10086|https://api.r10086.com/%E6%A8%B1%E9%81%93%E9%9A%8F%E6%9C%BA%E5%9B%BE%E7%89%87api%E6%8E%A5%E5%8F%A3.php?%E5%9B%BE%E7%89%87%E7%B3%BB%E5%88%97=%E5%8A%A8%E6%BC%AB%E7%BB%BC%E5%90%881|"
    "loliapi|https://www.loliapi.com/acg/?type=pc|"
    "suyanw|https://api.suyanw.cn/api/comic/api.php|"
    "jitsu|https://moe.jitsu.top/api/?size=pc|"
    "elaina|https://api.elaina.cat/random/pc|"
    "yaohu|https://acg.yaohud.cn/dm/acg.php|"
    "mtyqx|https://api.mtyqx.cn/tapi/random.php|"
    "konachan|https://konachan.net/post.json?tags=rating%3Asafe+width%3A%3E%3D1920+height%3A%3E%3D1080+score%3A%3E%3D20+-loli+-bikini+-swimsuit+order%3Arandom&limit=16|.[] | select(.rating == \"s\" and .width >= 1920 and .height >= 1080 and .width >= .height * 1.5 and .width <= .height * 2 and .score >= 20) | .file_url"
    "yande|https://yande.re/post.json?tags=rating:safe+width:%3E=1920+score:%3E=15+order:random&limit=1|.[0].file_url"
    "wallhaven|https://wallhaven.cc/api/v1/search?categories=010&purity=100&sorting=random&atleast=1920x1080&ratios=16x9,16x10&q=-ai%20art|.data[] | select(.favorites >= 15) | .path"
    "wallhaven-hot|https://wallhaven.cc/api/v1/search?categories=010&purity=100&sorting=toplist&topRange=1M&atleast=1920x1080&ratios=16x9,16x10&q=-ai%20art|.data[].path"
)

# 保底源: 其他源全部失败后再尝试
FALLBACK_SOURCE="alcy|https://t.alcy.cc/pc/|"

# 低频源: 尽量少用的源 (负责人 2026-10-06 指定; 原话 "paili"/"mvm-pc" 按脚本源名映射为 paiii/mwm-pc)。
# 选源时常规源排在前面, 只有常规源 (扣除最近使用后) 填不满尝试预算
# MAX_SOURCE_ATTEMPTS 时低频源才轮得到; 需要临时使用可 -S <name> 强制指定。
LOW_PRIORITY_SOURCES=(paiii yande xl0408 horosama mwm-pc)

SAVE_DIR="$HOME/Pictures/Wallpapers/api-random-download"

# 最近使用过的源记录, 选源时跳过最近 RECENT_EXCLUDE_COUNT 次, 避免短时间重复
RECENT_SOURCES_FILE="$SAVE_DIR/.recent_sources"
RECENT_EXCLUDE_COUNT=3

# 自动清理时保留最近多少张图片
KEEP_COUNT=1000

# 最小宽度: 低于此宽度的图片直接丢弃 (防低清图)
MIN_WIDTH=1280

# 超分判断基准宽度: 取不到显示器分辨率时的 fallback 值
FALLBACK_TARGET_WIDTH=2200

# 图片宽度达到目标宽度的多少百分比才免于超分 (留余量避免小幅放大浪费 GPU)
UPSCALE_RATIO=90

# 失败降级: 最多尝试多少个源
MAX_SOURCE_ATTEMPTS=3

# 默认开关状态 (可被参数覆盖)
ENABLE_CLEANUP=true   # 默认清理旧图片
ENABLE_UPSCALE=true   # 默认开启智能超分
SILENT_MODE=false     # 默认开启通知
FORCED_SOURCE=""      # 默认随机; 用 -S <name> 指定

# ================= 公共库 =================
# 经 stow symlink 调用时解析到 dotfiles 仓库内的真实目录
SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd)"
# shellcheck source=wallpaper-lib.sh
source "$SCRIPT_DIR/wallpaper-lib.sh"
WALLPAPER_SILENT=$SILENT_MODE
DEDUP_CMD=(python3 "$SCRIPT_DIR/wallpaper-dedup.py" "$SAVE_DIR")

# ImageMagick 7 优先, 回退 ImageMagick 6
if command -v magick &> /dev/null; then
    MAGICK_CMD="magick"
elif command -v convert &> /dev/null; then
    MAGICK_CMD="convert"
else
    MAGICK_CMD=""
fi

# 超分工具: 优先 Real-ESRGAN (realesr-animevideov3 为二次元图优化, 且速度更快),
# waifu2x 仅作后备
if command -v realesrgan-ncnn-vulkan &> /dev/null; then
    UPSCALE_TOOL="realesrgan"
elif command -v waifu2x-ncnn-vulkan &> /dev/null; then
    UPSCALE_TOOL="waifu2x"
else
    UPSCALE_TOOL=""
fi

# ================= 参数解析 =================
usage() {
    echo "用法: $(basename $0) [-k] [-n] [-s] [-S <name>] [-h]"
    echo "  -k           (Keep)    保留模式: 不清理旧壁纸"
    echo "  -n           (No Up)  禁用超分: 无论分辨率多少,都直接使用原图"
    echo "  -s           (Silent) 静默模式: 不发送任何 notify-send 通知"
    echo "  -S <name>    (Source) 指定使用某个源 (${SOURCES[*]//|*/ } ${FALLBACK_SOURCE%%|*})"
    echo "  -h           帮助信息"
    exit 0
}

while getopts "knS:sh" opt; do
  case $opt in
    k) ENABLE_CLEANUP=false ;;
    n) ENABLE_UPSCALE=false ;;
    s) SILENT_MODE=true; WALLPAPER_SILENT=true ;;
    S) FORCED_SOURCE="$OPTARG" ;;
    h) usage ;;
    *) usage ;;
  esac
done

# ================= 辅助函数 =================

# 校验下载结果: 文件存在 + 大小 >= 20KB + MIME 是 image/*
# 用法: validate_image <path>  -> 返回 0 成功 / 1 失败
validate_image() {
    local f="$1"
    [ -f "$f" ] || return 1
    [ "$(wc -c < "$f")" -ge 20480 ] || return 1
    local mime
    mime=$(file --mime-type -b "$f")
    [[ "$mime" == image/* ]] || return 1
    return 0
}

# 校验几何: 拒绝竖图与过小图片 (identify 不可用时跳过, 交给下游)
# 用法: validate_geometry <path>  -> 返回 0 通过 / 1 拒绝; 同时回填全局 IMG_WIDTH/IMG_HEIGHT
# (供超分判断复用, 避免对同一文件重复调 identify)
validate_geometry() {
    local f="$1" dims w h
    IMG_WIDTH=0
    IMG_HEIGHT=0
    command -v identify &> /dev/null || return 0
    dims=$(identify -format "%w %h" "${f}[0]" 2>/dev/null) || return 1
    w="${dims%% *}"
    h="${dims##* }"
    [[ "$w" =~ ^[0-9]+$ && "$h" =~ ^[0-9]+$ ]] || return 1
    IMG_WIDTH="$w"
    IMG_HEIGHT="$h"
    [ "$h" -le "$w" ] || return 1
    [ "$w" -ge "$MIN_WIDTH" ] || return 1
    return 0
}

# 统一转 JPG: 非 JPEG 内容用 ImageMagick 重编码 (quality 93, auto-orient 纠正 EXIF 旋转),
# 保证下游 (超分/waypaper/清理/随机切换) 只处理一种格式。转换失败返回 1, 由调用方丢弃。
# 用法: normalize_to_jpg <path>  -> 返回 0 成功 / 1 失败
normalize_to_jpg() {
    local f="$1" mime tmp
    mime=$(file --mime-type -b "$f" 2>/dev/null)
    [[ "$mime" == image/* ]] || return 1
    [ "$mime" = image/jpeg ] && return 0
    [ -n "$MAGICK_CMD" ] || return 1
    tmp="${f%.jpg}.norm.jpg"
    "$MAGICK_CMD" "${f}[0]" -auto-orient -quality 93 "$tmp" 2>/dev/null || return 1
    mv -f "$tmp" "$f"
}

# 目标宽度: 优先取当前会话所有显示器的最大物理分辨率 (niri),
# 取不到时退回 FALLBACK_TARGET_WIDTH
get_target_width() {
    local w
    w=$(niri msg -j outputs 2>/dev/null \
        | jq -r '[.[] | .modes[.current_mode].width] | max // empty' 2>/dev/null)
    if [ -n "$w" ] && [ "$w" -gt 0 ] 2>/dev/null; then
        printf '%s' "$w"
    else
        printf '%s' "$FALLBACK_TARGET_WIDTH"
    fi
}

# 判断源名是否属于低频池 (LOW_PRIORITY_SOURCES, 尽量少用)
is_low_priority() {
    local name="$1" n
    for n in "${LOW_PRIORITY_SOURCES[@]}"; do
        [ "$n" = "$name" ] && return 0
    done
    return 1
}

# 从源池构造本次尝试顺序 (随机打乱，或把指定源放最前)。
# 尝试顺序分层: 常规源 → 低频源 (LOW_PRIORITY_SOURCES)；
# 低频源仅当常规源填不满 MAX_SOURCE_ATTEMPTS 个尝试预算时才轮得到。
# 随机模式跳过最近 RECENT_EXCLUDE_COUNT 次用过的源, 避免短时间重复;
# 若常规池被过滤清空 (源太少或刚好用完一圈), 退化为全随机保证可用性。
# 输出 stdout: 每行一个 "name|url|extractor"；返回 1 表示 FORCED_SOURCE 不存在
build_source_order() {
    local s found="" normal=() low=()
    if [ -n "$FORCED_SOURCE" ]; then
        # -S 可指定池内源, 也可指定保底源 (usage 列出了它)
        for s in "${SOURCES[@]}" "$FALLBACK_SOURCE"; do
            if [ "${s%%|*}" = "$FORCED_SOURCE" ]; then
                found="$s"
                break
            fi
        done
        [ -z "$found" ] && return 1
        echo "$found"
        for s in "${SOURCES[@]}"; do
            [ "$s" = "$found" ] && continue
            if is_low_priority "${s%%|*}"; then
                low+=("$s")
            else
                normal+=("$s")
            fi
        done
        printf '%s\n' "${normal[@]}" | shuf
        [ ${#low[@]} -gt 0 ] && printf '%s\n' "${low[@]}" | shuf
        return 0
    fi
    # 随机模式: 过滤掉最近用过的源, 常规/低频分层
    local recent
    recent=$(cat "$RECENT_SOURCES_FILE" 2>/dev/null)
    for s in "${SOURCES[@]}"; do
        if printf '%s\n' "$recent" | grep -qxF -- "${s%%|*}"; then
            continue
        fi
        if is_low_priority "${s%%|*}"; then
            low+=("$s")
        else
            normal+=("$s")
        fi
    done
    if [ ${#normal[@]} -eq 0 ]; then
        printf '%s\n' "${SOURCES[@]}" | shuf
    else
        printf '%s\n' "${normal[@]}" | shuf
        [ ${#low[@]} -gt 0 ] && printf '%s\n' "${low[@]}" | shuf
    fi
    return 0
}

# 记录本次使用的源, 保留最近 RECENT_EXCLUDE_COUNT 个 (保底源不记录, "保底除外")
# 用法: record_source <name>
record_source() {
    local name="$1"
    [ -z "$name" ] && return 0
    local tmp
    tmp=$(mktemp)
    { [ -f "$RECENT_SOURCES_FILE" ] && cat "$RECENT_SOURCES_FILE"; echo "$name"; } \
        | tail -n "$RECENT_EXCLUDE_COUNT" > "$tmp"
    mv "$tmp" "$RECENT_SOURCES_FILE"
}

check_download_result() {
    local curl_exit="$1" f="$2" image_url="$3"
    if [ "$curl_exit" -ne 0 ]; then
        DL_ERR="curl 退出码 $curl_exit"
    elif ! RAW_SHA256=$(sha256sum < "$f"); then
        DL_ERR="无法计算原图 SHA-256"
    elif ! normalize_to_jpg "$f"; then
        DL_ERR="JPG 归一化失败"
    elif ! validate_image "$f"; then
        DL_ERR="无效图片 (过小或非图片内容)"
    elif ! validate_geometry "$f"; then
        DL_ERR="几何不符 ${IMG_WIDTH}x${IMG_HEIGHT} (无法读取、竖图或宽度 < $MIN_WIDTH)"
    elif WALLPAPER_RECORD=$("${DEDUP_CMD[@]}" check "$f" "${RAW_SHA256%% *}" "$image_url"); then
        return 0
    else
        DL_ERR="${WALLPAPER_RECORD:-去重检查失败}"
    fi
    return 1
}

download_from_source() {
    local entry="$1" attempt="$2"
    local name="${entry%%|*}" rest="${entry#*|}"
    local api_url="${rest%%|*}" extractor="${rest#*|}"
    local url="$api_url" stable_url="" response candidates

    wallpaper_notify "壁纸" "正在尝试 [$name] $attempt..." "--expire-time=3000"
    wallpaper_log "source" "尝试 [$name] $attempt"

    if [ -n "$extractor" ]; then
        if ! command -v jq &> /dev/null; then
            wallpaper_log "source" "[$name] 跳过: 缺少 jq"
            return 1
        fi
        if ! response=$(curl -Lfgs -A "$USER_AGENT" --connect-timeout 10 -m 30 -- "$api_url"); then
            wallpaper_log "source" "[$name] 失败: API 请求失败 (api=$api_url)"
            return 1
        fi
        candidates=$(jq -r "($extractor) | strings | select(test(\"^https?://[^[:space:]]+$\"))" \
            <<< "$response" 2>/dev/null)
        if [ -z "$candidates" ]; then
            wallpaper_log "source" "[$name] 失败: API 未返回有效图片地址 (api=$api_url)"
            return 1
        fi
        url=$("${DEDUP_CMD[@]}" pick <<< "$candidates")
        case $? in
            0) stable_url="$url" ;;
            1) wallpaper_log "source" "[$name] 跳过: API 原图地址已下载过"; return 1 ;;
            *) wallpaper_log "source" "[$name] 失败: 无法查询下载历史"; return 1 ;;
        esac
    fi

    curl -Lfgs -A "$USER_AGENT" --connect-timeout 10 -m 120 -o "$RAW_PATH" -- "$url"
    if ! check_download_result "$?" "$RAW_PATH" "$stable_url"; then
        wallpaper_log "source" "[$name] 失败: $DL_ERR; url=$url"
        rm -f "$RAW_PATH"
        return 1
    fi

    USED_SOURCE_NAME="$name"
    SUCCESS_URL="$url"
}

stop_download_heartbeat() {
    if [ -n "$NOTIFY_PID" ]; then
        kill "$NOTIFY_PID" 2>/dev/null
        wait "$NOTIFY_PID" 2>/dev/null
        NOTIFY_PID=""
    fi
}

cleanup_download() {
    stop_download_heartbeat
    rm -rf -- "$WORK_DIR"
}

# ================= 主逻辑 =================

mkdir -p "$SAVE_DIR" || exit 1

# 同一把锁覆盖定时切换、去重检查、应用和历史写入。
if ! wallpaper_lock_acquire "wallpaper-switch"; then
    exit 0
fi

wallpaper_log_init
wallpaper_log "run" "开始: 指定源=${FORCED_SOURCE:-随机} 超分=$ENABLE_UPSCALE 清理=$ENABLE_CLEANUP 静默=$SILENT_MODE 超分工具=${UPSCALE_TOOL:-无}"

if ! SOURCE_ORDER=$(build_source_order); then
    echo "错误: 未知源 '$FORCED_SOURCE'" >&2
    wallpaper_log "run" "失败: 未知源 '$FORCED_SOURCE'"
    echo "可用源: ${SOURCES[*]//|*/ }" >&2
    wallpaper_notify "壁纸错误" "未知图源: $FORCED_SOURCE" "--urgency=critical"
    exit 1
fi

if ! command -v python3 >/dev/null; then
    wallpaper_log "run" "失败: 去重检查需要 Python 3"
    wallpaper_notify "壁纸错误" "去重检查需要 Python 3" "--urgency=critical"
    exit 1
fi

# 在隐藏目录里下载、转换和超分，完成后再移进图库。
WORK_DIR=$(mktemp -d "$SAVE_DIR/.wallpaper-download.XXXXXX") || exit 1
NOTIFY_PID=""
trap cleanup_download EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
RAW_PATH="$WORK_DIR/source.jpg"
USER_AGENT="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

# --- 1. 下载模块 ---

if [ "$SILENT_MODE" = false ]; then
    (
        exec 9>&-
        sleep 8
        while true; do
            notify-send "壁纸" "壁纸下载仍在进行中..." --expire-time=5000 --icon=drive-harddisk --replace-id=999
            sleep 8
        done
    ) &
    NOTIFY_PID=$!
fi
wallpaper_notify "壁纸" "正在下载壁纸..." "--expire-time=5000"

ATTEMPT_COUNT=0
USED_SOURCE_NAME=""

while IFS= read -r entry; do
    [ -z "$entry" ] && continue
    [ "$ATTEMPT_COUNT" -ge "$MAX_SOURCE_ATTEMPTS" ] && break
    ATTEMPT_COUNT=$((ATTEMPT_COUNT + 1))
    if download_from_source "$entry" "($ATTEMPT_COUNT/$MAX_SOURCE_ATTEMPTS)"; then
        break
    fi
done <<< "$SOURCE_ORDER"

FALLBACK_NAME="${FALLBACK_SOURCE%%|*}"
if [ -z "$USED_SOURCE_NAME" ] && [ "$FORCED_SOURCE" != "$FALLBACK_NAME" ]; then
    download_from_source "$FALLBACK_SOURCE" "(保底)"
fi
stop_download_heartbeat

if [ -z "$USED_SOURCE_NAME" ]; then
    wallpaper_log "run" "失败: 本轮未找到合格的新壁纸"
    wallpaper_notify "壁纸错误" "本轮未找到合格的新壁纸" "--urgency=critical"
    exit 1
fi

NAMED_PATH="$WORK_DIR/wall_${USED_SOURCE_NAME}_$(date +%s%N)_$$.jpg"
if ! mv -- "$RAW_PATH" "$NAMED_PATH"; then
    wallpaper_log "source" "失败: 无法重命名下载文件"
    exit 1
fi
RAW_PATH="$NAMED_PATH"
wallpaper_log "source" "成功: 源=$USED_SOURCE_NAME 文件=$(basename "$RAW_PATH")" \
    "尺寸=${IMG_WIDTH}x${IMG_HEIGHT} 大小=$(numfmt --to=iec --suffix=B "$(wc -c < "$RAW_PATH")")" \
    "sha256=${RAW_SHA256:0:8} url=$SUCCESS_URL"

# --- 2. 智能超分模块 (目标宽度 = 显示器实际分辨率) ---

FINAL_PATH="$RAW_PATH"
MSG_EXTRA="来自 $USED_SOURCE_NAME"

if [ "$ENABLE_UPSCALE" = true ] && [ -n "$UPSCALE_TOOL" ]; then
    # IMG_WIDTH/IMG_HEIGHT 已由 validate_geometry 回填, 无需再次 identify

    TARGET_WIDTH=$(get_target_width)
    # 仅对横屏且宽度不足目标宽度 UPSCALE_RATIO% 的图超分 (竖图已被 validate_geometry 拦截)
    if [ "$IMG_WIDTH" -gt 0 ] && [ "$IMG_HEIGHT" -gt 0 ] \
        && [ "$IMG_HEIGHT" -le "$IMG_WIDTH" ] \
        && [ $((IMG_WIDTH * 100)) -lt $((TARGET_WIDTH * UPSCALE_RATIO)) ]; then
        wallpaper_log "upscale" "执行: $UPSCALE_TOOL 2x, 原图 ${IMG_WIDTH}x${IMG_HEIGHT} 宽度不足目标宽 $TARGET_WIDTH 的 $UPSCALE_RATIO%"
        wallpaper_notify "壁纸" "正在超分放大图片 (目标宽度 $TARGET_WIDTH)..." "--expire-time=2000"

        if [ "$UPSCALE_TOOL" = realesrgan ]; then
            # realesr-animevideov3: 二次元模型, -s 2 输出 2x; 直出 jpg 省掉大体积 PNG 中转的读写与重编码;
            # 失败则退回 PNG + 转码路径, 保证可用性不降级。
            UPSCALED_PATH="${RAW_PATH%.jpg}.upscaled.jpg"
            UPSCALE_OK=false
            if realesrgan-ncnn-vulkan -i "$RAW_PATH" -o "$UPSCALED_PATH" \
                -n realesr-animevideov3 -s 2 -f jpg; then
                UPSCALE_OK=true
                FINAL_PATH="$UPSCALED_PATH"
            fi
            if [ "$UPSCALE_OK" = false ]; then
                rm -f "$UPSCALED_PATH"
                UPSCALED_PATH="${RAW_PATH%.jpg}.upscaled.png"
                realesrgan-ncnn-vulkan -i "$RAW_PATH" -o "$UPSCALED_PATH" \
                    -n realesr-animevideov3 -s 2 -f png && UPSCALE_OK=true
            fi
        else
            UPSCALED_PATH="${RAW_PATH%.jpg}.upscaled.png"
            UPSCALE_OK=false
            waifu2x-ncnn-vulkan -i "$RAW_PATH" -o "$UPSCALED_PATH" -n 1 -s 2 && UPSCALE_OK=true
        fi

        if [ "$UPSCALE_OK" = true ] && [ "$UPSCALED_PATH" != "$FINAL_PATH" ]; then
            # PNG 路径: 体积大, 统一转回 JPG; 转换失败则退回 PNG。
            # (realesrgan 直出 jpg 成功时 FINAL_PATH 已是最终文件, 跳过此步)
            if [ -n "$MAGICK_CMD" ] && "$MAGICK_CMD" "$UPSCALED_PATH" -quality 93 "$RAW_PATH" 2>/dev/null; then
                rm -f "$UPSCALED_PATH"
                FINAL_PATH="$RAW_PATH"
            else
                FINAL_PATH="$UPSCALED_PATH"
            fi
        fi

        if [ "$UPSCALE_OK" = true ]; then
            wallpaper_log "upscale" "成功: ${IMG_WIDTH}x${IMG_HEIGHT} → $((IMG_WIDTH * 2))x$((IMG_HEIGHT * 2)), 产物 $(basename "$FINAL_PATH")"
            MSG_EXTRA="$MSG_EXTRA (已超分 2x)"
        else
            wallpaper_log "upscale" "失败: 保留原图 ${IMG_WIDTH}x${IMG_HEIGHT}"
            MSG_EXTRA="$MSG_EXTRA (超分失败)"
        fi
    elif [ "$IMG_WIDTH" -gt 0 ]; then
        wallpaper_log "upscale" "跳过: 原图 ${IMG_WIDTH}x${IMG_HEIGHT} 宽度达标 (目标宽 $TARGET_WIDTH)"
        if [ "$IMG_WIDTH" -ge "$TARGET_WIDTH" ]; then
            MSG_EXTRA="$MSG_EXTRA (原图高分辨率)"
        else
            MSG_EXTRA="$MSG_EXTRA (原图)"
        fi
    else
        wallpaper_log "upscale" "跳过: 无法读取图片尺寸"
    fi
elif [ "$ENABLE_UPSCALE" = true ]; then
    wallpaper_log "upscale" "禁用: 未安装 realesrgan/waifu2x"
    MSG_EXTRA="$MSG_EXTRA (超分已禁用: 缺少 realesrgan/waifu2x)"
else
    wallpaper_log "upscale" "禁用: 参数 -n"
    MSG_EXTRA="$MSG_EXTRA (超分已禁用)"
fi

# --- 3. 应用模块 ---

PUBLISH_PATH="$SAVE_DIR/${FINAL_PATH##*/}"
if ! mv -- "$FINAL_PATH" "$PUBLISH_PATH"; then
    wallpaper_log "apply" "失败: 无法写入壁纸目录"
    wallpaper_notify "壁纸错误" "无法写入壁纸目录" "--urgency=critical"
    exit 1
fi
FINAL_PATH="$PUBLISH_PATH"

if ! awww img "$FINAL_PATH" --transition-duration 2 --transition-type center --transition-fps 60; then
    wallpaper_log "apply" "失败: awww 错误, 已删除本次下载 ($(basename "$FINAL_PATH"))"
    wallpaper_notify "壁纸错误" "awww 应用壁纸失败" "--urgency=critical"
    # 清理本次下载的文件, 避免残留
    rm -f "$FINAL_PATH"
    exit 1
fi

# 应用成功才记历史。原图被超分替换或旧文件被清理后，仍能识别下载过的图片。
if ! "${DEDUP_CMD[@]}" remember "$WALLPAPER_RECORD"; then
    wallpaper_log "dedup" "已应用壁纸，历史写入失败"
fi
if [ "$USED_SOURCE_NAME" != "$FALLBACK_NAME" ]; then
    record_source "$USED_SOURCE_NAME"
fi

# 同步 waypaper 状态 (公共库): 本脚本绕过 waypaper 直接调用 awww,
# 需手动更新 waypaper 的当前壁纸记录, 否则 waypaper GUI 显示的"当前壁纸"会过期,
# matugen-update.sh / niri-set-overview-blur-dark-bg.sh 的 fallback 分支也会读到错误的壁纸路径.
wallpaper_sync_waypaper "$FINAL_PATH"
wallpaper_log "apply" "成功: $(basename "$FINAL_PATH")"

# --- 4. 钩子与清理 ---

# 颜色提取和模糊背景生成统一交给异步 worker (公共库)，避免切换快捷键等待
# ImageMagick，也避免与 waypaper 的 post_command 重复执行。
wallpaper_run_post_command

(
    # 动态清理逻辑: 保留最近 KEEP_COUNT 张,按修改时间倒序
    # 用 find -printf + NUL 分隔处理文件名特殊字符;${line#* } 跳过 mtime 字段;
    # 先落临时文件统计删除数量供日志, 再 xargs 批量 rm 避免逐文件 fork
    if [ "$ENABLE_CLEANUP" = true ]; then
        DELETE_START=$((KEEP_COUNT + 1))
        # 只清理脚本下载的 wall_* 文件, 豁免手动放入的精选图 (如 01-alcy-pc_*.webp)
        VICTIMS=$(mktemp)
        find "$SAVE_DIR" -maxdepth 1 -type f -name 'wall_*' -printf '%T@ %p\0' \
            | sort -z -k1,1 -rn \
            | tail -z -n +"$DELETE_START" \
            | sed -z 's/^[^ ]* //' > "$VICTIMS"
        DELETED=$(tr -dc '\0' < "$VICTIMS" | wc -c)
        xargs -0 -r rm -f -- < "$VICTIMS"
        rm -f "$VICTIMS"
        if [ "$DELETED" -gt 0 ]; then
            wallpaper_log "cleanup" "清理 $DELETED 张旧壁纸 (保留 $KEEP_COUNT)"
        fi
    fi
) &

wallpaper_notify "壁纸已更新" "Enjoy! $MSG_EXTRA"
