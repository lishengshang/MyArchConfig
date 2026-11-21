#!/usr/bin/env bash
# 在同一缓存目录中切换补全来源，验证首次使用、回退和缓存复用。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/home"
config="$test_home/.config/fish/completions"
generated="$test_home/.local/share/fish/generated-completions"
vendor="$test_home/vendor"
bin="$fixture/bin"
mkdir -p "$config" "$generated" "$vendor" "$bin"
for tool in fish mkdir mktemp mv rm sha256sum; do ln -s "$(command -v "$tool")" "$bin/$tool"; done
for tool in gh uv; do ln -s /usr/bin/true "$bin/$tool"; done

cat > "$bin/carapace" <<'MOCK'
#!/bin/sh
echo "$CARAPACE_EXCLUDES" >> "$HOME/registrations"
echo '# Carapace test hook'
for tool in gh uv; do
    case ",$CARAPACE_EXCLUDES," in
        *,"$tool",*) continue ;;
    esac
    echo "complete -c $tool -f -a candidate-bridge"
done
MOCK
chmod +x "$bin/carapace"

native() {
    printf 'echo %s >> "$HOME/loaded"\ncomplete -c %s -f -a candidate-%s\n' "$3" "$2" "$3" > "$1/$2.fish"
}
check() {
    : > "$test_home/loaded"
    env -i HOME="$test_home" PATH="$bin" FISH_MODULES="$repo/home/.config/fish/conf.d" \
        EXPECT_GH="$1" EXPECT_UV="$2" CARAPACE_EXCLUDES="${3:-custom}" TERM=dumb \
        fish --no-config -ic '
            set -g fish_complete_path "$__fish_config_dir/completions" "$HOME/vendor"
            set -l inherited "$CARAPACE_EXCLUDES"
            source "$FISH_MODULES/00-env.fish"
            source "$FISH_MODULES/50-tools.fish"
            test "$CARAPACE_EXCLUDES" = "$inherited"; or exit 1
            test ! -s "$HOME/loaded"; or exit 1
            test (complete -C "gh candidate-") = "candidate-$EXPECT_GH"; or exit 1
            test (complete -C "uv candidate-") = "candidate-$EXPECT_UV"
        '
}

native "$vendor" gh package
native "$generated" gh generated
native "$config" gh user
check user bridge
grep -Fxq custom,gh "$test_home/registrations"
rm "$config/gh.fish"
check generated bridge
rm "$generated/gh.fish"
check package bridge
[[ $(wc -l < "$test_home/registrations") == 1 ]]
native "$generated" uv generated
check package generated
grep -Fxq custom,gh,uv "$test_home/registrations"
rm "$vendor/gh.fish"
check bridge generated
grep -Fxq custom,uv "$test_home/registrations"
check bridge generated different
grep -Fxq different,uv "$test_home/registrations"
native "$vendor" gh package
mv "$bin/carapace" "$fixture/inactive"
check package generated
echo 'FISH_LAZY_PASS: 用户、生成和包级补全、按需加载、Carapace 回退及排除项隔离'
