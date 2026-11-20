# 定时提交

`dotfiles-autocommit.timer` 调用 [auto-commit.sh](auto-commit.sh)，将符合范围的改动保存为本地 Git 提交。它适合记录配置历史。异机备份需要另外保存一份仓库。

## 启用与停用

在已部署 dotfiles 的用户会话中执行。

```bash
systemctl --user enable --now dotfiles-autocommit.timer
systemctl --user list-timers --all dotfiles-autocommit.timer
systemctl --user disable --now dotfiles-autocommit.timer
```

第一条启用，第二条检查下次触发时间，第三条停用。仅在需要用户登出后继续计时时启用 linger，可用 `loginctl show-user "$USER" -p Linger` 查看现值。

[定时器](home/.config/systemd/user/dotfiles-autocommit.timer) 使用 `OnCalendar=*-*-1/3 03:00:00`，每月从 1 日起每隔三天在本地时间 03:00 触发，跨月间隔可能变化。`Persistent=true` 使用户管理器再次启动后补跑一次错过的任务。[systemd.timer](https://man.archlinux.org/man/systemd.timer.5.en)

## 提交范围

| 内容 | 处理方式 |
|---|---|
| `home/` 中的配置源、根目录的 Shell 脚本 | 记录新增、改动和删除 |
| Markdown、包快照、测试、维护计划 | 人工审查并提交 |
| 已忽略的未跟踪文件、指定的动态配色和 VS Code 本地设置 | 排除 |
| 已有人工暂存的改动 | 跳过整轮，保留暂存内容和工作文件 |

脚本使用文件锁避免多个定时或手动实例同时运行。在 Git 中已跟踪的文件仍受版本控制，添加到 `.gitignore` 只影响未跟踪文件的发现。

## 日志与同步

```bash
journalctl --user -u dotfiles-autocommit.service -n 30
git -C ~/dotfiles log -1 --stat
git -C ~/dotfiles status --short
```

手动运行 `~/dotfiles/auto-commit.sh` 使用与定时器相同的本地提交流程。显式运行 `~/dotfiles/auto-commit.sh --push` 时，脚本先处理可提交的配置，再执行 `git pull --rebase` 和 `git push`。工作区干净时也会同步已有提交。

如果暂存区已有改动，先审查 `git diff --cached`。钩子拒绝提交时，可查看已暂存的文件和钩子输出。遇到远程同步冲突，用 `git status` 查看当前操作，再决定继续或中止变基。

## 调整周期

编辑定时器中的 `OnCalendar=` 后，验证表达式并重载。

```bash
systemd-analyze calendar '*-*-1/3 03:00:00'
systemctl --user daemon-reload
systemctl --user restart dotfiles-autocommit.timer
```

如果凭据曾经进入远端提交，应先撤销或轮换该凭据，再评估是否需要协调清理历史。[GitHub 的敏感数据处理说明](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)
