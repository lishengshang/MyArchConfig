# lss 的 Arch Linux dotfiles

[![lint](https://github.com/lishengshang/MyArchConfig/actions/workflows/lint.yml/badge.svg)](https://github.com/lishengshang/MyArchConfig/actions/workflows/lint.yml)

这套配置用于 Arch Linux 上的 Niri / Wayland 桌面。Waybar 提供状态栏，Fuzzel 启动应用，Matugen 根据壁纸生成配色。Zsh 和 Fish 都可作为交互式 Shell，Bash 提供登录入口。

GNU Stow 将 [home/](home/) 中的配置文件链接到用户目录。软件包按用途分组，安装范围和配置部署可以分别选择。显示输出、显卡与键盘背光按当前机器配置，换机时先核对 [Niri 输出配置](home/.config/niri/output.kdl)。

## 快速开始

在已完成系统更新的 Arch Linux 上，以普通用户执行。已有仓库可直接进入 `~/dotfiles`。

```bash
sudo pacman -S --needed git stow
git clone https://github.com/lishengshang/MyArchConfig.git ~/dotfiles
cd ~/dotfiles
./setup.sh --dry-run
```

预演会列出待建链接和冲突。核对输出后部署，再安装基础工具。

```bash
./setup.sh
./bootstrap.sh --dry-run
./bootstrap.sh
```

**默认安装 `core`**，包含 Git、Stow、Zsh、Fish 和 fzf。恢复桌面或整机时显式选择范围。

| 用途 | 预演命令 |
|---|---|
| 安装基础工具和 Niri 桌面 | `./bootstrap.sh --dry-run --profile core,niri,desktop` |
| 检查当前机器的显式安装包快照 | `./bootstrap.sh --dry-run --snapshot` |
| 恢复快照并补齐指定组件 | `./bootstrap.sh --dry-run --snapshot --profile niri` |

核对清单后去掉 `--dry-run` 执行。部署结束后可运行 `bash ~/.config/scripts/dot-doctor.sh` 检查本机链接、依赖和会话状态。

## 维护入口

| 工作 | 入口 |
|---|---|
| 增加配置、处理冲突、迁移旧安装、回滚或卸载 | [使用手册](HOW.md) |
| 选择依赖、核对机器快照 | [软件包清单](packages/) |
| 查看 Shell 模块与快捷键 | [Zsh](home/.config/zsh/README.md) · [Fish](home/.config/fish/README.md) |
| 启用或排查本地自动提交 | [定时提交](autocommit.md) |
| 运行本地检查、核对 CI | [验证命令](HOW.md#验证) · [工作流](.github/workflows/lint.yml) |
| 查看已修问题、待办与协作规范 | [维护计划](MAINTENANCE_PLAN.md) · [协作规范](AGENTS.md) |
