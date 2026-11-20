#!/usr/bin/env bash
# 定时记录配置源的改动。--push 显式同步本地提交。
set -euo pipefail

push=false
for arg in "$@"; do
    case "$arg" in
        --push) push=true ;;
        -h|--help) echo '用法: auto-commit.sh [--push]'; exit 0 ;;
        *) echo "未知参数: $arg" >&2; exit 1 ;;
    esac
done

repo="$HOME/dotfiles"
log() { printf '[dotfiles-auto] %s\n' "$*"; }
cd -- "$repo"
# 锁住仓库目录，无须在工作树或 /tmp 创建锁文件。
exec 9<"$repo"
if ! flock -n 9; then
    log '已有实例运行，本次跳过。'
    exit 0
fi
repo_root=$(git rev-parse --show-toplevel)
[[ "$repo_root" -ef "$repo" ]] || { log '部署路径不是仓库根目录。' >&2; exit 1; }

if git diff --cached --quiet --; then
    :
else
    status=$?
    (( status == 1 )) || exit "$status"
    log '暂存区有人工选择的改动，本次跳过。'
    if $push; then exit 1; fi
    exit 0
fi

sources=(
    home ':(top,glob)*.sh'
    ':(glob,exclude,icase)home/**/*.md'
    ':(exclude)home/.config/fish/fish_variables'
    ':(glob,exclude)home/.config/**/colors.*'
    ':(glob,exclude)home/.config/**/generated.*'
    ':(exclude)home/.config/fish/conf.d/35-pager-matugen.fish'
    ':(exclude)home/.config/Code/User/settings.json'
)
# NUL 分隔可保留空格、换行和路径中的通配符。
paths_file=$(mktemp)
trap 'rm -f -- "$paths_file"' EXIT
git ls-files -z --deduplicate --modified --deleted --others --exclude-standard -- "${sources[@]}" > "$paths_file"
if [[ -s "$paths_file" ]]; then
    git --literal-pathspecs add --pathspec-from-file="$paths_file" --pathspec-file-nul
    if ! git diff --cached --quiet --; then
        summary=$(git diff --cached --stat --stat-count=5 -- "${sources[@]}")
        git --literal-pathspecs commit -q -m "auto: $(date '+%Y-%m-%d %H:%M:%S')" \
            -m "$summary" --only --pathspec-from-file="$paths_file" --pathspec-file-nul
        git log --oneline -1
    fi
else
    log '配置源没有待提交的改动。'
fi

if $push; then
    git pull --rebase
    git push
fi
