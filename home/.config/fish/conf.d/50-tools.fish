# ============================================================================
# 50-tools.fish - 工具初始化（交互式 shell 专属）
# ============================================================================
# 缓存位于 XDG_CACHE_HOME/fish/init。工具或本模块更新后校验并替换旧脚本。
#
# 用 fish-comp-doctor 查看命令的原生补全和 Carapace 回退。
# ============================================================================

if status is-interactive
    set -g _tool_init_cache_dir "$XDG_CACHE_HOME/fish/init"
    test -d "$_tool_init_cache_dir"; or command mkdir -p -- "$_tool_init_cache_dir"

    # 缓存工具 init 输出。命中时直接 source 缓存文件，未命中时重建。
    # 参数：$argv[1]=缓存名  $argv[2..]=生成 init 的命令
    function _cached_init -d "Cache tool init output to speed up startup"
        set -l name $argv[1]
        set -l cmd $argv[2..]
        set -l bin (command -s -- $cmd[1]); or return 1
        set -l cache "$_tool_init_cache_dir/$name.fish"
        if not test -s "$cache"; or test "$bin" -nt "$cache"; or test (status filename) -nt "$cache"
            set -l pending (command mktemp -- "$cache.XXXXXXXX")
            if test -n "$pending"
                if $cmd >"$pending" 2>/dev/null; and test -s "$pending"; and command fish --no-config -n "$pending"
                    command mv -fT -- "$pending" "$cache"
                end
                command rm -f -- "$pending"
            end
        end
        test -s "$cache"; and source "$cache"
    end

    # --- Starship 提示符 ---
    _cached_init starship starship init fish

    # --- Zoxide 智能 cd（替代 cd） ---
    _cached_init zoxide zoxide init fish --cmd cd

    # --- fnm：统一管理 Node/npm/pi，并按目录自动切换 ---
    # 2026-09-05 拍板：Node 版本管理统一 fnm，mise 已移出 shell 初始化。
    if command -q fnm
        fnm env --use-on-cd --shell fish | source
        fnm use default --silent-if-unchanged >/dev/null 2>&1
    end

    # --- direnv 项目环境 ---
    _cached_init direnv direnv hook fish

    # --- carapace 通用补全引擎（兜底） ---
    # 安装: paru -S carapace-bin
    # 作用: 为 2000+ 命令提供 on-demand 补全，覆盖未生成自带补全的工具
    # 健康检查: fish-comp-doctor
    if command -q carapace
        set -gx CARAPACE_BRIDGES 'zsh,fish,bash,inshellisense'
        # gh、uv 的原生补全按首次 Tab 加载。仅在存在可读文件时让出命令。
        set -l native
        for tool in gh uv
            if path filter -q -rf -- $fish_complete_path/$tool.fish
                set -a native $tool
            end
        end
        set -lx CARAPACE_EXCLUDES (string join , -- $CARAPACE_EXCLUDES $native)
        # 生成物包含注册名单。不同排除项的并行会话各自使用对应缓存。
        set -l digest (printf %s "$CARAPACE_EXCLUDES" | command sha256sum | string split -f1 ' ')
        _cached_init carapace-$digest carapace _carapace fish
    end

    # --- 预加载自带补全（解决 carapace 占位问题） ---
    # fish 4.x 懒加载 fish_complete_path 依赖 `complete -c CMD` 钩子触发。
    # carapace 的 `complete --no-files CMD -a '...'` 注册后会"占位"，
    # 阻止 fish 加载对应的 CMD.fish（即使文件存在也不会 source）。
    # 这里显式 source 自带补全文件，让它们赢过 carapace（后注册覆盖先注册）。
    #
    # 只预加载"工具自带补全比 carapace 更准"的关键命令，避免全量 source
    # 拖慢启动。其他命令让 carapace 兜底即可。
    for cmd in niri starship bat procs delta fd lazygit \
               git apt dot dota y zoxide eza rg
        # 手写补全优先，其次运行时生成的补全，最后包自带的 vendor 补全。
        for completions_dir in \
            ~/.config/fish/completions \
            "$XDG_DATA_HOME/fish/generated-completions" \
            /usr/share/fish/vendor_completions.d
            set -l f "$completions_dir/$cmd.fish"
            if test -f "$f"
                source "$f" 2>/dev/null
                break
            end
        end
    end

    # --- Atuin 神级历史搜索（接管 Ctrl+R） ---
    # --disable-up-arrow：↑ 保留 fish 原生前缀搜索，atuin 只接管 Ctrl+R
    # 与 zsh/integrations.zsh 策略一致
    _cached_init atuin atuin init fish --disable-up-arrow
end
