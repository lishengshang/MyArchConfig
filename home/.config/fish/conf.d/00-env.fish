# ============================================================================
# 00-env.fish - Fish 特有环境变量
# ============================================================================
# 大部分通用变量(XDG/EDITOR/LANG/FZF_DEFAULT_*/BUN_INSTALL/...)
# 已迁移到 ~/.config/environment.d/, systemd 在用户会话启动时加载
# 让 zsh / fish / bash / GUI 程序全部共享。
#
# 本文件只保留：fish 特有的或需要 fish 逻辑判断的变量
# ============================================================================

# 关闭默认欢迎语(无需 -x, 不需要导出给子进程)
set -g fish_greeting ''

# 兜底: environment.d 未生效时(首次登录、修复模式、SSH)
# 保证 XDG 系列至少有合理默认
test -z "$XDG_CONFIG_HOME"; and set -gx XDG_CONFIG_HOME $HOME/.config
test -z "$XDG_CACHE_HOME";  and set -gx XDG_CACHE_HOME $HOME/.cache
test -z "$XDG_DATA_HOME";   and set -gx XDG_DATA_HOME $HOME/.local/share
test -z "$XDG_STATE_HOME";  and set -gx XDG_STATE_HOME $HOME/.local/state
test -z "$EDITOR";  and set -gx EDITOR nvim
test -z "$VISUAL";  and set -gx VISUAL nvim
test -z "$LANG";    and set -gx LANG zh_CN.UTF-8

# 工具自带的 Fish 补全是运行时生成物，不写入 dotfiles 仓库。
# fish-update-completions.fish 会写入这个目录，fish_complete_path 负责懒加载。
set -l generated_completions "$XDG_DATA_HOME/fish/generated-completions"
if not contains -- "$generated_completions" $fish_complete_path
    # 将生成目录放在用户补全之后，保留其余目录的顺序。
    set -l user_index (contains -i -- "$__fish_config_dir/completions" $fish_complete_path)
    if test -n "$user_index"
        set -l tail $fish_complete_path
        set -e tail[1..$user_index]
        set -g fish_complete_path $fish_complete_path[1..$user_index] "$generated_completions" $tail
    else
        set -gp fish_complete_path "$generated_completions"
    end
end

# MANPAGER 含特殊字符, environment.d 不太好写, 放这里兜底
test -z "$MANPAGER"; and set -gx MANPAGER 'nvim +Man!'
