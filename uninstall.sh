#!/usr/bin/env bash
# 解除 Stow 部署。默认保留仓库和本地生成的配置。
set -euo pipefail

usage() {
    echo '用法: uninstall.sh [--dry-run] [--force] [--remove-repo]'
    echo '  --force 跳过交互确认。--remove-repo 在撤链成功后删除 ~/dotfiles。'
}

DRY_RUN=false
FORCE=false
REMOVE_REPO=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --force|-f) FORCE=true ;;
        --remove-repo) REMOVE_REPO=true ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
    esac
done

DOTFILES_DIR="$HOME/dotfiles"
if [[ ! -e "$DOTFILES_DIR" && ! -L "$DOTFILES_DIR" ]]; then
    echo "仓库不存在，无需卸载。"
    exit 0
fi
if [[ ! -d "$DOTFILES_DIR/home" ]]; then
    echo "错误: 缺少 Stow 包 $DOTFILES_DIR/home，已停止卸载。" >&2
    exit 1
fi
if $REMOVE_REPO; then
    repo_root=$(git -C "$DOTFILES_DIR" rev-parse --show-toplevel) || exit 1
    if [[ ! "$repo_root" -ef "$DOTFILES_DIR" || -L "$DOTFILES_DIR" ]]; then
        echo "错误: 删除目标必须是 dotfiles 仓库根目录。" >&2
        exit 1
    fi
fi

# 兼容没有单元清单的早期部署。
units=(dotfiles-autocommit.timer dotfiles-autocommit.service
       random-api-wallpaper.timer random-api-wallpaper.service
       awww-overview-daemon.service wallpaper-theme.service swayidle.service)
if [[ -r "$DOTFILES_DIR/systemd-user-units.txt" ]]; then
    mapfile -t units < <(grep -Ev '^(#|$)' "$DOTFILES_DIR/systemd-user-units.txt")
fi

stow_args=(--no-folding -d "$DOTFILES_DIR" -t "$HOME" -D home)
# 先检查 Stow，再停止正在使用这些链接的服务。
stow --simulate --verbose "${stow_args[@]}"
if $DRY_RUN; then
    printf '[dry-run] systemctl --user disable --now %s\n' "${units[@]}"
    if $REMOVE_REPO; then
        printf '[dry-run] 撤链成功后删除 %s\n' "$DOTFILES_DIR"
    fi
    exit 0
fi
if ! $FORCE; then
    echo '将停止仓库管理的用户单元并解除配置链接。'
    if $REMOVE_REPO; then
        echo "这也将永久删除 $DOTFILES_DIR，包括未提交的内容。"
    fi
    read -r -p '继续？[y/N] ' answer
    [[ "$answer" =~ ^[Yy]$ ]] || exit 0
fi

manager=false
if command -v systemctl >/dev/null && systemctl --user show-environment >/dev/null 2>&1; then
    manager=true
    for unit in "${units[@]}"; do
        systemctl --user disable --now "$unit" || echo "未能停用 $unit" >&2
    done
else
    echo '用户 systemd 管理器不可用，跳过单元停用。' >&2
fi

# 实际撤链仍可能在预演后失败。保留错误输出和源文件，允许重试。
stow "${stow_args[@]}"
if $manager; then
    systemctl --user daemon-reload
fi

if $REMOVE_REPO; then
    # Stow 的忽略规则可能已变更。保护旧版部署留下的链接。
    while IFS= read -r -d '' source; do
        target="$HOME/${source#"$DOTFILES_DIR/home/"}"
        if [[ -L "$target" && "$target" -ef "$source" ]]; then
            echo "仍有链接 $target 指向仓库，已保留 $DOTFILES_DIR。" >&2
            exit 1
        fi
    done < <(find "$DOTFILES_DIR/home" -mindepth 1 -print0)
    rm -rf -- "$DOTFILES_DIR"
    echo '配置链接和仓库已移除。'
else
    echo "配置链接已解除，仓库保存在 $DOTFILES_DIR。"
fi
