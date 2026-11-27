function __fish_kd_complete_words
    set -l prefix (string lower -- (commandline -ct))
    string match -rq '^[a-z]{2,}$' -- "$prefix"; or return

    set -l helper "$__fish_config_dir/../scripts/kd-complete-words.sh"
    test -x "$helper"; and command "$helper" "$prefix"
end

complete -c kd -f -a '(__fish_kd_complete_words)'
complete -c kd -s t -l text -x -d '翻译长句'
complete -c kd -l json -d '以 JSON 输出'
complete -c kd -s n -l nocache -d '跳过本地缓存'
complete -c kd -s T -l theme -x -a 'temp canvas wudao' -d '选择配色主题'
complete -c kd -s f -l force -d '配合 --update 强制更新'
complete -c kd -s s -l speak -d '朗读单词'
complete -c kd -l daemon -d '启动守护进程'
complete -c kd -l update -d '检查更新'
complete -c kd -l generate-config -d '生成配置模板'
complete -c kd -l edit-config -d '编辑配置'
complete -c kd -s h -l help -d '查看帮助'
complete -c kd -s v -l version -d '查看版本'
