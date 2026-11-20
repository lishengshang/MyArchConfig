#!/usr/bin/env bash
# 按解释器检查仓库脚本，包括 Shell 启动文件和没有扩展名的入口。
set -euo pipefail
cd -- "$(dirname -- "$0")/../.."

bash_files=()
sh_files=()
zsh_files=()
fish_files=()
python_files=()
while IFS= read -r -d '' path; do
    [[ -f "$path" ]] || continue
    case "$path" in
        *.fish) fish_files+=("$path") ;;
        *.zsh|*/.zshenv|*/.zshrc|*/zsh/completions/_*) zsh_files+=("$path") ;;
        */.bashrc|*/.bash_profile|*/.bash_logout|*/bash/bashrc|*/bash/bash_logout) bash_files+=("$path") ;;
        *.py) python_files+=("$path") ;;
        *.sh|*/scripts/*)
            IFS= read -r first_line < "$path" || true
            case "$first_line" in
                '#!'*fish) fish_files+=("$path") ;;
                '#!'*zsh) zsh_files+=("$path") ;;
                '#!'*bash) bash_files+=("$path") ;;
                '#!'*/sh|'#!'*' sh') sh_files+=("$path") ;;
                '#!'*python3) python_files+=("$path") ;;
                *) if [[ "$path" == *.sh ]]; then echo "缺少受支持的解释器: $path" >&2; exit 1; fi ;;
            esac
            ;;
    esac
done < <(git ls-files -z --cached --others --exclude-standard)

for path in "${bash_files[@]}"; do bash -n "$path"; done
for path in "${sh_files[@]}"; do sh -n "$path"; done
for path in "${zsh_files[@]}"; do zsh -fn "$path"; done
for path in "${fish_files[@]}"; do fish --no-config -n "$path"; done
if (( ${#bash_files[@]} )); then shellcheck -S error -s bash -- "${bash_files[@]}"; fi
if (( ${#sh_files[@]} )); then shellcheck -S error -s sh -- "${sh_files[@]}"; fi
if (( ${#python_files[@]} )); then
    cache=$(mktemp -d)
    trap 'rm -rf -- "$cache"' EXIT
    PYTHONPYCACHEPREFIX="$cache" python3 -m py_compile "${python_files[@]}"
fi
printf '语法通过: Bash %d, sh %d, Zsh %d, Fish %d, Python %d\n' \
    "${#bash_files[@]}" "${#sh_files[@]}" "${#zsh_files[@]}" "${#fish_files[@]}" "${#python_files[@]}"
