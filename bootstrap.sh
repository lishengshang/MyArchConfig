#!/usr/bin/env bash
# 安装 Arch 软件包。默认使用 packages/core.txt。
set -euo pipefail

usage() {
    cat <<'EOF'
用法: bootstrap.sh [--profile 名称[,名称...]] [--snapshot] [--aur-helper auto|paru|yay] [--dry-run]
  无参数             安装 core 基础工具
  --profile          只安装所选 profile，可重复指定
  --snapshot         安装本机的仓库包和外部包快照，可叠加 --profile
  --aur-helper       AUR 工具，默认优先 paru，其次 yay
  --dry-run          列出包名和操作
EOF
}

dry_run=false
snapshot=false
aur_mode=auto
profiles=()
while (( $# )); do
    case "$1" in
        --dry-run) dry_run=true ;;
        --snapshot) snapshot=true ;;
        --profile|--profile=*)
            if [[ "$1" == --profile ]]; then
                shift
                value=${1:-}
            else
                value=${1#*=}
            fi
            if [[ ! "$value" =~ ^[[:alnum:]_][[:alnum:]_-]*(,[[:alnum:]_][[:alnum:]_-]*)*$ ]]; then
                echo '错误: --profile 需要逗号分隔的 profile 名称' >&2
                exit 1
            fi
            IFS=, read -r -a names <<< "$value"
            profiles+=("${names[@]}")
            ;;
        --aur-helper)
            if (( $# < 2 )); then usage >&2; exit 1; fi
            shift
            aur_mode="$1"
            ;;
        --aur-helper=*) aur_mode=${1#*=} ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
    esac
    shift
done
case "$aur_mode" in
    auto|paru|yay) ;;
    *) echo '错误: --aur-helper 需要 auto、paru 或 yay' >&2; exit 1 ;;
esac

if ! $snapshot && (( ${#profiles[@]} == 0 )); then
    profiles=(core)
fi
dotfiles_dir="$HOME/dotfiles"
packages_dir="$dotfiles_dir/packages"
native_files=()
foreign_files=()
snapshot_fd=
snapshot_excludes=/dev/null
if $snapshot; then
    if [[ -d "$packages_dir" ]]; then
        exec {snapshot_fd}<"$packages_dir"
        flock --shared "$snapshot_fd"
    fi
    native_list="$packages_dir/pkglist.generated.txt"
    foreign_list="$packages_dir/foreign-pkglist.generated.txt"
    # 早期仓库将快照放在根目录。
    [[ -r "$native_list" ]] || native_list="$dotfiles_dir/pkglist.txt"
    [[ -r "$foreign_list" ]] || foreign_list="$dotfiles_dir/foreign-pkglist.txt"
    native_files+=("$native_list")
    foreign_files+=("$foreign_list")
    if [[ -f "$packages_dir/snapshot.exclude" ]]; then snapshot_excludes="$packages_dir/snapshot.exclude"; fi
fi
for profile in "${profiles[@]}"; do
    native_files+=("$packages_dir/$profile.txt")
    if [[ -f "$packages_dir/aur/$profile.txt" ]]; then
        foreign_files+=("$packages_dir/aur/$profile.txt")
    fi
done

# 先完整读取两类清单，避免因清单缺失而只安装一半。
collect_packages() {
    (( $# )) || return 0
    awk -v exclusions="$snapshot_excludes" -v native="${native_list:-}" -v foreign="${foreign_list:-}" '{
        sub(/#.*/, "")
        if (NF > 1 || $1 ~ /^-/) {
            printf "无效的包名: %s:%d\n", FILENAME, FNR > "/dev/stderr"
            exit 1
        }
        if (!NF) next
        if (FILENAME == exclusions) { skipped[$1] = 1; next }
        if ((FILENAME == native || FILENAME == foreign) && $1 in skipped) next
        if (!seen[$1]++) print $1
    }' "$snapshot_excludes" "$@"
}

native_text=$(collect_packages "${native_files[@]}")
foreign_text=$(collect_packages "${foreign_files[@]}")
if [[ -n "$snapshot_fd" ]]; then exec {snapshot_fd}<&-; fi
native=()
foreign=()
if [[ -n "$native_text" ]]; then mapfile -t native <<< "$native_text"; fi
if [[ -n "$foreign_text" ]]; then mapfile -t foreign <<< "$foreign_text"; fi

if (( ${#profiles[@]} )); then echo "Profile: ${profiles[*]}"; fi
if $snapshot; then echo '已选择整机快照'; fi
printf '仓库包 %d 个，外部包 %d 个\n' "${#native[@]}" "${#foreign[@]}"

if (( ${#native[@]} )); then
    if $dry_run; then
        echo "[dry-run] pacman -S --needed ${native[*]}"
    else
        sudo pacman -S --needed --noconfirm "${native[@]}"
    fi
fi

# 每次构建使用独立目录，包括 auto 模式的第二次尝试。
build_helper() (
    local helper="$1" build_dir
    build_dir=$(mktemp -d) || exit 1
    trap 'rm -rf -- "$build_dir"' EXIT
    git clone "https://aur.archlinux.org/${helper}-bin.git" "$build_dir" &&
        cd -- "$build_dir" && makepkg -si --noconfirm
)

if (( ${#foreign[@]} )); then
    candidates=("$aur_mode")
    if [[ "$aur_mode" == auto ]]; then candidates=(paru yay); fi
    helper=
    for candidate in "${candidates[@]}"; do
        if command -v "$candidate" >/dev/null; then helper="$candidate"; break; fi
    done
    if [[ -z "$helper" ]]; then
        if $dry_run; then
            echo "[dry-run] 安装 base-devel 和 git，按顺序尝试构建: ${candidates[*]}"
            helper=${candidates[0]}
        else
            sudo pacman -S --needed --noconfirm base-devel git
            for candidate in "${candidates[@]}"; do
                if build_helper "$candidate" && command -v "$candidate" >/dev/null; then
                    helper="$candidate"
                    break
                fi
            done
            if [[ -z "$helper" ]]; then
                echo '错误: AUR helper 构建失败，外部包尚未安装。' >&2
                exit 1
            fi
        fi
    fi
    if $dry_run; then
        echo "[dry-run] $helper -S --needed ${foreign[*]}"
    else
        "$helper" -S --needed --noconfirm "${foreign[@]}"
    fi
fi

for profile in "${profiles[@]}"; do
    [[ "$profile" == niri ]] || continue
    if [[ -x "$HOME/.cargo/bin/nirinit" ]]; then
        echo 'nirinit 已安装。'
    elif $dry_run; then
        echo "[dry-run] cargo install --locked --root $HOME/.cargo nirinit"
    elif command -v cargo >/dev/null; then
        cargo install --locked --root "$HOME/.cargo" nirinit
    else
        echo '会话恢复需要 nirinit。安装 Cargo 后运行 cargo install --locked --root "$HOME/.cargo" nirinit。' >&2
    fi
    break
done
