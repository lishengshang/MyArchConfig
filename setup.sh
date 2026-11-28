#!/usr/bin/env bash
# 将 ~/dotfiles/home 的配置链接到用户目录。
set -euo pipefail

usage() {
    cat <<'EOF'
用法: setup.sh [--dry-run] [--enable-units[=UNIT,...]]
  --dry-run           预演部署。已有仓库和 Stow 时检查实际冲突。
  --enable-units      启用清单中带 [Install] 段的用户单元。
  --enable-units=...  只启用指定的单元，例如 dotfiles-autocommit.timer。
EOF
}

DRY_RUN=false
ENABLE_UNITS=false
REQUESTED_UNITS=()
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --enable-units) ENABLE_UNITS=true ;;
        --enable-units=*)
            units=${arg#*=}
            if [[ ! "$units" =~ ^[[:alnum:]_.@-]+(,[[:alnum:]_.@-]+)*$ ]]; then
                echo '错误: --enable-units= 需要逗号分隔的单元名称' >&2
                exit 1
            fi
            ENABLE_UNITS=true
            IFS=, read -r -a names <<< "$units"
            REQUESTED_UNITS+=("${names[@]}")
            ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
    esac
done

DOTFILES_DIR="$HOME/dotfiles"
REMOTE="https://github.com/lishengshang/MyArchConfig.git"
if [[ ! -d "$DOTFILES_DIR" ]]; then
    if $DRY_RUN; then
        echo "[dry-run] git clone $REMOTE $DOTFILES_DIR"
        echo '仓库尚未克隆。克隆后重新预演，可检查链接冲突和单元清单。'
        exit 0
    fi
    git clone "$REMOTE" "$DOTFILES_DIR"
fi

package="$DOTFILES_DIR/home"
if [[ ! -d "$package" ]]; then
    echo "错误: 找不到 Stow 包 $package" >&2
    exit 1
fi

units_to_enable=()
if $ENABLE_UNITS; then
    manifest="$DOTFILES_DIR/systemd-user-units.txt"
    if [[ ! -r "$manifest" ]]; then
        echo "错误: 无法读取 $manifest" >&2
        exit 1
    fi
    if (( ${#REQUESTED_UNITS[@]} )); then
        candidates=("${REQUESTED_UNITS[@]}")
    else
        mapfile -t candidates < <(grep -Ev '^(#|$)' "$manifest")
    fi
    for unit in "${candidates[@]}"; do
        unit_file="$package/.config/systemd/user/$unit"
        if ! grep -Fxq -- "$unit" "$manifest" || [[ ! -r "$unit_file" ]]; then
            echo "错误: 清单或仓库中找不到单元 $unit" >&2
            exit 1
        fi
        if grep -Fxq '[Install]' "$unit_file"; then
            units_to_enable+=("$unit")
        elif (( ${#REQUESTED_UNITS[@]} )); then
            echo "错误: $unit 是静态单元，无法通过 --enable-units 启用。" >&2
            exit 1
        fi
    done
fi

if ! command -v stow >/dev/null; then
    if $DRY_RUN; then
        echo '[dry-run] sudo pacman -S --needed stow'
        echo '缺少 Stow，安装后重新预演可检查链接冲突。'
    else
        sudo pacman -S --needed --noconfirm stow
    fi
fi

prune_retired_links() {
    local path link destination
    for path in .config/fish/completions/opencode.fish .config/zsh/completions/_opencode \
                .config/niri/scripts/auto-update-cache.sh .config/gtk-3.0/gtk.css .config/gtk-4.0/gtk.css; do
        link="$HOME/$path"
        [[ -L "$link" && ! -e "$link" ]] || continue
        destination=$(readlink -- "$link")
        [[ $destination == /* ]] || destination="${link%/*}/$destination"
        [[ $(realpath -ms -- "$destination") == "$(realpath -ms -- "$package/$path")" ]] || continue
        if $DRY_RUN; then
            echo "[dry-run] 清理仓库旧链接 $link"
        else
            rm -- "$link"
        fi
    done
}

prune_legacy_niri_enable_links() {
    local wants unit link
    wants="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/graphical-session.target.wants"
    [[ -d "$wants" && ! -L "$wants" ]] || return 0
    # 旧版 Stow 可能曾折叠父目录。只移除用户目录的启用链接。
    [[ "$(realpath -e -- "$wants")" != "$(realpath -e -- "$DOTFILES_DIR")/"* ]] || return 0
    for unit in gtk-theme-by-time.timer wallpaper-theme.service; do
        link="$wants/$unit"
        [[ -L "$link" && "$link" -ef "$package/.config/systemd/user/$unit" ]] || continue
        if $DRY_RUN; then
            echo "[dry-run] 清理 Niri 单元的旧启用链接 $link"
        else
            rm -- "$link"
        fi
    done
}

stow_args=(--no-folding -d "$DOTFILES_DIR" -t "$HOME")
if $DRY_RUN; then
    if command -v stow >/dev/null; then
        stow --simulate --verbose "${stow_args[@]}" home
    fi
    prune_retired_links
    prune_legacy_niri_enable_links
    for unit in "${units_to_enable[@]}"; do
        echo "[dry-run] systemctl --user enable --now $unit"
    done
    echo '[dry-run] 部署后会检查 MIME 默认应用、VS Code 本地设置和可用的 Matugen 主题。'
    exit 0
fi
if ! stow "${stow_args[@]}" home; then
    echo '请比对并备份 Stow 列出的冲突文件，再运行 setup.sh --dry-run。' >&2
    exit 1
fi
prune_retired_links
prune_legacy_niri_enable_links

# 旧版 Stow 可能把整个目录链接进仓库。原地保留旧链接和其中的本地数据。
folded_dir=
while IFS= read -r -d '' source_dir; do
    target_dir="$HOME/${source_dir#"$package"/}"
    if [[ -L "$target_dir" && "$target_dir" -ef "$source_dir" ]]; then
        folded_dir="$target_dir"
        break
    fi
done < <(find "$package" -mindepth 1 -type d -print0)

# Fuzzel 和 Mako 的 include 必须可读。首次生成主题前，空文件让两者使用内置颜色。
for palette in fuzzel/colors.ini mako/colors.conf; do
    palette_dir="$HOME/.config/${palette%/*}"
    target="$HOME/.config/$palette"
    if [[ ! "$palette_dir" -ef "$package/.config/${palette%/*}" && ! -e "$target" && ! -L "$target" ]]; then
        : >> "$target"
    fi
done

mime_seed="$package/.config/mimeapps.list"
mime_file="$HOME/.config/mimeapps.list"
if [[ -f "$mime_seed" && ! "$HOME/.config" -ef "$package/.config" ]]; then
    if [[ ! -e "$mime_file" && ! -L "$mime_file" ]]; then
        cp -n -- "$mime_seed" "$mime_file"
    elif [[ -L "$mime_file" && "$mime_file" -ef "$mime_seed" ]]; then
        # 将旧版的仓库链接原地换成同内容的普通文件，供桌面写入。
        mime_copy=$(mktemp -- "$HOME/.config/.mimeapps.XXXXXXXX")
        trap 'rm -f -- "$mime_copy"' EXIT
        cp -- "$mime_file" "$mime_copy"
        mv -T -- "$mime_copy" "$mime_file"
        trap - EXIT
    fi
fi

code_dir="$HOME/.config/Code/User"
settings="$code_dir/settings.json"
if [[ -r "$code_dir/settings.base.json" && ! -e "$settings" && ! "$code_dir" -ef "$package/.config/Code/User" ]]; then
    # 只替换旧仓库里已移除的 settings.json 留下的断链。
    if [[ -L "$settings" && "$(realpath -m -- "$settings")" == "$(realpath -m -- "$package/.config/Code/User/settings.json")" ]]; then
        rm -- "$settings"
    fi
    if [[ ! -L "$settings" ]]; then
        cp -- "$code_dir/settings.base.json" "$settings"
    fi
fi

theme_script="$HOME/.config/scripts/matugen-update.sh"
if [[ -n "$folded_dir" ]]; then
    echo "旧部署含目录软链 $folded_dir，已跳过主题生成。迁移步骤见 HOW.md。" >&2
elif [[ -f "$theme_script" ]] && command -v matugen >/dev/null; then
    if ! bash "$theme_script" -f </dev/null; then
        echo '主题尚未生成。准备好壁纸后运行 matugen-update.sh -f <图片路径>。' >&2
    fi
fi

if (( ${#units_to_enable[@]} )); then
    systemctl --user daemon-reload
    systemctl --user enable --now "${units_to_enable[@]}"
elif systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user daemon-reload
fi
echo '配置部署完成。软件包按需使用 ~/dotfiles/bootstrap.sh 安装。'
