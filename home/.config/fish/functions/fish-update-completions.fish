# ============================================================================
# fish-update-completions - 批量生成工具自带的 fish 补全
# ============================================================================
# 三层补全架构（优先级从高到低）：
#   1. 工具自带补全（最准，支持动态子命令）  ← 本函数生成到 XDG_DATA_HOME
#   2. carapace 兜底（2000+ 命令，on-demand 调用）
#   3. fish 默认（文件/路径补全）
#
# gh 和 uv 的原生文件由 Fish 按需加载。其余预加载命令见 conf.d/50-tools.fish。
#
# 用法:
#   fish-update-completions          # 生成所有支持的
#   fish-update-completions gh       # 只生成指定工具
#   fish-update-completions --force  # 强制重建
#   fish-update-completions --clean  # 删除工具不再装时的孤儿补全
# ============================================================================

function fish-update-completions -d "Generate tool-native fish completions"
    set -l force 0
    set -l clean 0
    set -l targets

    for arg in $argv
        switch $arg
            case -f --force
                set force 1
            case -c --clean
                set clean 1
            case -h --help
                echo "用法: fish-update-completions [工具...] [选项]"
                echo ""
                echo "选项:"
                echo "  -f, --force   强制重建（即使已存在）"
                echo "  -c, --clean   删除工具不再安装的孤儿补全"
                echo "  -h, --help    显示此帮助"
                echo ""
                echo "不带参数：生成所有支持的工具补全"
                return 0
            case '*'
                set -a targets $arg
        end
    end

    # --- 清理孤儿补全（仅清理本函数管理的工具） ---
    if test $clean -eq 1
        echo "清理孤儿补全（仅本函数生成的）..."
        set -l managed_cmds niri starship uv gh bat delta fd lazygit procs
        set -l removed 0
        set -l generated_dir "$XDG_DATA_HOME/fish/generated-completions"
        for cmd in $managed_cmds
            set -l f "$generated_dir/$cmd.fish"
            if test -f $f
                and not command -q $cmd
                rm -f -- $f
                echo "  删除: $cmd（工具未装）"
                set removed (math $removed + 1)
            end
        end
        echo "汇总: 删除 $removed 个孤儿补全"
        return 0
    end

    # --- 工具补全生成器映射表 ---
    # 格式: "工具名|生成命令|处理方式"
    # 处理方式: stdout=直接输出 fish 补全  file=写到 cwd 的 <name>.fish
    set -l generators \
        "niri|niri completions fish|stdout" \
        "starship|starship completions fish|stdout" \
        "uv|uv generate-shell-completion fish|stdout" \
        "gh|gh completion -s fish|stdout" \
        "bat|bat --completion fish|stdout" \
        "delta|delta --generate-completion fish|stdout" \
        "fd|fd --gen-completions fish|stdout" \
        "lazygit|lazygit completion fish|stdout" \
        "procs|procs --gen-completion fish|file"

    # 注：mise 已于 2026-09-05 移出 shell 工具链（统一 fnm），不再生成其补全。

    # --- 遍历生成 ---
    set -l updated 0
    set -l skipped 0
    set -l failed 0

    for entry in $generators
        set -l parts (string split '|' -- $entry)
        set -l cmd $parts[1]
        set -l gen_cmd (string split ' ' -- $parts[2])
        set -l mode $parts[3]

        # 如果指定了 targets，只处理列表中的
        if test (count $targets) -gt 0
            and not contains -- $cmd $targets
            continue
        end

        # 工具未装：跳过
        if not command -q $cmd
            continue
        end

        set -l generated_dir "$XDG_DATA_HOME/fish/generated-completions"
        command mkdir -p -- "$generated_dir"; or return 1
        set -l out_file "$generated_dir/$cmd.fish"

        # 已存在且非强制：跳过
        if test -f $out_file
            and test $force -eq 0
            set skipped (math $skipped + 1)
            continue
        end

        echo -n "  $cmd: "

        set -l work (command mktemp -d -- "$generated_dir/.build.XXXXXXXX"); or return 1
        set -l pending "$work/$cmd.fish"
        if test "$mode" = file
            # procs 写入工作目录内的 procs.fish。
            command env -C "$work" -- $gen_cmd 2>/dev/null
        else
            command $gen_cmd > "$pending" 2>/dev/null
        end
        set -l result $status
        if test $result -eq 0; and test -s "$pending"; and command fish --no-config -n "$pending"; and command mv -fT -- "$pending" "$out_file"
            echo "✓ 生成"
            set updated (math $updated + 1)
        else
            echo "✗ 失败"
            set failed (math $failed + 1)
        end
        command rm -f -- "$pending"
        command rmdir -- "$work"
    end

    echo ""
    echo "汇总: 更新 $updated / 跳过 $skipped / 失败 $failed"
    test $failed -eq 0
end
