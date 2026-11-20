#!/usr/bin/env bash
# 刷新显式安装的同步仓库包与外部包快照。
set -euo pipefail

repo="$HOME/dotfiles"
packages="$repo/packages"
command -v pacman >/dev/null || { echo '错误: 需要 pacman' >&2; exit 1; }
mkdir -p "$packages"
exec 9<"$packages"
flock 9

for name in pkglist foreign-pkglist; do
    link="$repo/$name.txt"
    output="$packages/$name.generated.txt"
    if [[ -d "$output" || ( -e "$link" && ! -L "$link" ) ]]; then
        echo "无法更新 $name，请检查快照及兼容链接的文件类型。" >&2
        exit 1
    fi
    if [[ -L "$link" && "$(realpath -m -- "$link")" != "$(realpath -m -- "$output")" ]]; then
        echo "已有链接指向其他位置: $link" >&2
        exit 1
    fi
done

work=$(mktemp -d -- "$packages/.pkglist.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
# 两次查询都只读本地数据库。按包名分组，可表示没有外部包的安装。
pacman -Qqe > "$work/explicit"
pacman -Slq > "$work/available"
if [[ ! -s "$work/available" ]]; then
    echo '同步数据库中没有包，无法区分仓库包与外部包。' >&2
    exit 1
fi
native="$work/pkglist.generated.txt"
foreign="$work/foreign-pkglist.generated.txt"
echo '# 当前机器显式安装包快照（pacman -Qqen）— 由 update-pkglist.sh 自动生成，勿手改' > "$native"
echo '# 当前机器 AUR/外部包快照（pacman -Qqem）— 由 update-pkglist.sh 自动生成，勿手改' > "$foreign"
awk -v native="$native" -v foreign="$foreign" '
    FILENAME == ARGV[1] { available[$0] = 1; next }
    NF { if ($0 in available) print >> native; else print >> foreign }
' "$work/available" "$work/explicit"

if [[ -e "$packages/pkglist.generated.txt" || -L "$packages/pkglist.generated.txt" ]]; then
    ln -P -- "$packages/pkglist.generated.txt" "$work/previous-native"
fi
mv -T -- "$native" "$packages/pkglist.generated.txt"
if ! mv -T -- "$foreign" "$packages/foreign-pkglist.generated.txt"; then
    if [[ -e "$work/previous-native" || -L "$work/previous-native" ]]; then
        mv -T -- "$work/previous-native" "$packages/pkglist.generated.txt"
    else
        rm -- "$packages/pkglist.generated.txt"
    fi
    exit 1
fi
for name in pkglist foreign-pkglist; do
    if [[ ! -L "$repo/$name.txt" ]]; then
        ln -s "packages/$name.generated.txt" "$repo/$name.txt"
    fi
done
awk 'FNR == 1 { next } { count[FILENAME]++ }
     END { for (i=1; i<ARGC; i++) printf "%s: %d 个包\n", ARGV[i], count[ARGV[i]] }' \
    "$packages/pkglist.generated.txt" "$packages/foreign-pkglist.generated.txt"
