# 使用手册

默认仓库位置为 `~/dotfiles`。下列仓库命令从该目录执行。首次克隆和部署见 [快速开始](README.md#快速开始)。

## 部署和检查冲突

```bash
./setup.sh --dry-run
./setup.sh
```

本地已有仓库和 Stow 时，预演实际调用 `stow --simulate --verbose --no-folding`。遇到同名普通文件会列出路径并返回非零。尚未克隆或缺少 Stow 时，输出会标明无法检查的步骤。新建的目录是普通目录，受管理的文件是软链接。

以已有的 `~/.bashrc` 为例，先比对内容。若采用仓库版本，将原件移到独立备份目录，再部署。

```bash
diff -u -- ~/.bashrc home/.bashrc
backup=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
mv -- ~/.bashrc "$backup/bashrc"
./setup.sh --dry-run
./setup.sh
readlink -f ~/.bashrc
```

`diff` 返回 1 表示内容有差异。Stow 会统一规划一个包的链接，单个冲突会中止该次部署。[GNU Stow 手册](https://www.gnu.org/software/stow/manual/stow.html)

## 选择软件包

| 选择 | 内容 |
|---|---|
| `core` | Git、Stow、Zsh、Fish、fzf |
| `niri` | 合成器、状态栏、启动器、截图、输入法和相关 AUR 工具 |
| `desktop` | 终端、编辑器与命令行工具，包括 fnm、Starship 和 Atuin |
| `laptop` | 亮度、电源、固件与特定笔记本驱动 |
| `nvidia` | NVIDIA 驱动和图形组件 |
| `--snapshot` | `packages/*.generated.txt` 中本机显式安装的包名 |

无参数时使用 `core`。`--profile` 使用所列组合，`--snapshot` 可单独使用，也可与 profile 叠加。同一类包按名称去重。快照记录名称，实际版本由当前软件仓库决定。

快照恢复会跳过 [snapshot.exclude](packages/snapshot.exclude) 中的包。OpenCode 保留在原始机器清单中，恢复时自动跳过。

```bash
./bootstrap.sh --dry-run --profile core,niri,desktop
./bootstrap.sh --profile core,niri,desktop
./bootstrap.sh --dry-run --snapshot
```

只有选中外部包时才需要 AUR helper。默认优先使用已安装的 paru，其次是 yay，可用 `--aur-helper yay` 指定。缺少 helper 时，脚本安装构建依赖，并在临时目录构建 helper。外部包也可能来自自建仓库或手工构建，恢复快照前应核对来源与 PKGBUILD。[ArchWiki 的 AUR 指南](https://wiki.archlinux.org/title/Arch_User_Repository)

选中 `niri` 后，脚本检查会话脚本使用的 `~/.cargo/bin/nirinit`，缺失且 Cargo 可用时安装到该位置。剪贴板工具 niri-clip 需另行安装到 `~/.cargo/bin`。首次部署为 Fuzzel 和 Mako 创建空的本地配色文件，两者可直接使用内置颜色。需要壁纸配色时运行 `bash ~/.config/scripts/matugen-update.sh -f /path/to/wallpaper.jpg`。

### 刷新本机快照

```bash
./update-pkglist.sh
git diff -- packages/pkglist.generated.txt packages/foreign-pkglist.generated.txt
```

脚本读取本地 pacman 数据库，区分同步仓库中的显式安装包和外部包。两次查询成功后才替换快照，根目录的两个兼容链接指向生成文件。手工依赖声明位于 [packages/](packages/)。[pacman 查询选项](https://man.archlinux.org/man/pacman.8.en)

## 日常维护

`dot status` 和 `git -C ~/dotfiles status` 等价。编辑已经链接的文件会直接改变仓库工作树，可以用 `git diff -- 路径` 核对内容。

**纳入一个已有文件。** 以下示例适用于尚未入库的普通文件。先检查内容并确认目标路径可用。

```bash
backup=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
mkdir -p home/.config/foo
cp -- ~/.config/foo/config.toml home/.config/foo/config.toml
mv -- ~/.config/foo/config.toml "$backup/config.toml"
./setup.sh --dry-run
./setup.sh
readlink -f ~/.config/foo/config.toml
```

**源文件与本机数据。** 修改主题模板时编辑 [Matugen 模板目录](home/.config/matugen/templates/)。VS Code 的 `settings.base.json` 随仓库部署，首次部署从它创建本地 `settings.json`。后续个人设置保存在本地副本。Waypaper 的 `config.ini` 是参考种子，现用文件由 Waypaper 维护。`~/.config/mpv` 由独立仓库管理。

**默认打开方式。** 仓库中的 `home/.config/mimeapps.list` 提供新机初始值。已有的本地文件或外部链接由桌面继续维护，旧版直接指向仓库的链接会转换成同内容的本地文件。通过 `xdg-mime query default text/html` 可检查当前默认浏览器。[freedesktop.org MIME 关联规范](https://specifications.freedesktop.org/mime-apps/latest/file.html)

**预览并恢复单个文件。** 先保存工作副本，再从确定的提交恢复所选路径。示例中的 `HEAD~1` 可替换为所需提交。

```bash
git log --oneline -- home/.config/waybar/config.jsonc
git diff HEAD~1 -- home/.config/waybar/config.jsonc
backup=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
cp -- home/.config/waybar/config.jsonc "$backup/config.jsonc"
git restore --source=HEAD~1 --worktree -- home/.config/waybar/config.jsonc
```

Git 标签指向已提交版本。尚未提交的内容需要单独备份。[git restore](https://git-scm.com/docs/git-restore)

## 用户服务

部署脚本默认只安装单元文件。Niri 登录时先请求启动空闲锁屏，再逐项启动壁纸和主题服务。服务启动失败时可用 `systemctl --user --failed` 定位。独立 timer 按需要启用。可启用的单元有 `[Install]` 段，完整清单见 [systemd-user-units.txt](systemd-user-units.txt)。

```bash
./setup.sh --dry-run --enable-units=dotfiles-autocommit.timer
systemctl --user list-timers --all
```

确认需要自动提交时，去掉 `--dry-run` 执行。裸 `--enable-units` 会启用清单中所有可启用单元。`aur-local-check.timer` 仅在 `~/Projects/aur-local/check-all.sh` 可执行时运行检查。仅在需要退出登录后继续运行用户管理器时配置 linger。日志、周期与停用方法见 [定时提交](autocommit.md)。

Niri 登录时将上次的非空窗口布局存为 `${XDG_DATA_HOME:-$HOME/.local/share}/nirinit/session.prev.json`，按 `Mod+Shift+G` 恢复。本次会话的保存进程意外退出后，再次启动会将中断前的布局另存为 `session.interrupted.json`。无法解析的快照保存在同目录的 `session.invalid.*.json`。

按 `Mod+Shift+/` 搜索当前快捷键。在菜单内按 `Ctrl+R` 可重新读取刚保存的绑定。

首次登录使用仓库自带的 Waybar 配色。Matugen 生成 `~/.config/waybar/colors.css` 后，状态栏自动切换为壁纸配色。Ghostty 和 Kitty 首次启动使用各自的内置配色，重新加载配置后读取生成的主题。在 Ghostty 中按 `Ctrl+Shift+R` 重载。

**Niri 日夜外观。** GTK 和输入法默认 07:00 浅色、18:00 深色。按 `Mod+Alt+T` 可选「自动跟随时间」「固定浅色」或「固定深色」。固定模式会跨登录保留，旧 Matugen 手动明暗设置也会保留到首次重新选择。Waybar、Fuzzel、Mako、Niri 装饰及终端继续从当前壁纸生成深色配色。新版 VS Code 配置种子使用 Dark Modern，已有本地设置由 VS Code 管理。

已有部署更新后，重新登录一次 Niri，让合成器和 Portal 使用独立的 dconf 配置。Plasma 继续管理自己的主题。部署只清理仓库旧版创建的 GTK 样式链接，已有的本机自定义 GTK CSS 仍由 GTK 读取。

## 迁移旧部署

**Stow 目录软链。** 旧部署可能把整个 `~/.config` 或应用目录链接到 `home/`。普通部署会保留已有目录链接，并提示跳过自动主题生成。先备份折叠目录中的本地文件，特别是编辑器设置、Waypaper 配置和 Git 忽略的文件。

```bash
git status --short --ignored -- home
backup=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
cp -a -- home "$backup/home"
stow --simulate --verbose --no-folding --restow -d "$PWD" -t "$HOME" home
```

核对预演后执行同一条 Stow 命令并去掉 `--simulate`。将备份中的个人数据恢复到已展开的用户目录，确认保存位置后再运行 `./setup.sh`。例如原来使用了折叠目录中的 VS Code 设置，应先将备份的 `settings.json` 复制回 `~/.config/Code/User/`。

**旧 bare Git 仓库。** 保留 `~/.cfg`，用 `git --git-dir="$HOME/.cfg" --work-tree="$HOME" status --short` 核对工作区。克隆新仓库后运行部署预演，对每个冲突按“部署和检查冲突”处理。确认新 Shell 和桌面工作正常后再归档旧仓库。

## 验证

| 检查 | 命令 | 条件 |
|---|---|---|
| Shell 语法、ShellCheck、Python 编译 | `tests/config/check-scripts.sh` | Bash、sh、Zsh、Fish、ShellCheck、Python |
| TOML、Waybar JSONC、VS Code 基础设置 | `python3 tests/config/check_toml_jsonc.py` | Python 3.11+ |
| 部署、重复运行、冲突和卸载 | `tests/stow/integration.sh` | GNU Stow、Git、GNU tar |
| 软件包选择与快照 | `tests/packages/bootstrap.sh && tests/packages/snapshot.sh` | 使用本地包管理器替身 |
| 嵌套 Bash 和本地自动提交 | `tests/bash/startup.sh && tests/git/auto-commit.sh` | Bash、Git、flock |
| 首次离线启动 Zsh | `tests/zsh/offline.sh` | Zsh、util-linux 的 `script` |
| Fish 补全与 PATH | `tests/fish/startup.sh` | Fish、Bash |
| Fish 按需补全、来源优先级和回退 | `tests/fish/lazy-completions.sh` | Fish、Bash、sha256sum |
| 原生补全生成、并发和失败状态 | `tests/fish/generate-completions.sh` | Fish、Bash、GNU coreutils |
| Shell 工具初始化缓存的升级、故障和并发读取 | `tests/shell/init-cache.sh` | Zsh、Fish、Bash |
| Neovim 离线启动与重试 | `tests/nvim/startup.sh` | Neovim、util-linux 的 `script` |
| 登录服务故障、会话快照与手动恢复 | `tests/niri/session.sh` | Bash、jq、flock，服务和窗口查询使用替身 |
| Niri 快捷键菜单和 Stow 链接 | `tests/niri/hotkeys.sh` | Bash、awk、jq |
| Niri 日夜边界、手动模式和 KDE 防护 | `tests/config/niri-appearance.sh` | Bash、flock，使用模拟时钟和 GSettings |
| Waybar 更新缓存与重试 | `python3 tests/waybar/updates.py` | Python、Bash、jq、flock，包管理器使用替身 |
| Mako 复制通知 | `tests/mako/copy.sh` | jq，使用模拟通知和剪贴板 |
| 首次配色、Waybar 热重载和主题模板 | `python3 tests/config/theme.py` | Matugen、Fuzzel、Ghostty、Kitty、Python 3.11+ |
| 用户服务清单和命令 | `tests/config/check-units.sh` | systemd、swayosd-server，使用临时用户目录 |
| Niri 配置 | `niri validate -c home/.config/niri/config.kdl` | Niri，生成配色为可选 include |
| 桌面入口 | `desktop-file-validate home/.config/autostart/*.desktop home/.local/share/applications/*.desktop` | desktop-file-utils |

已部署机器可运行 `bash ~/.config/scripts/dot-doctor.sh`。Zsh 完整插件和交互快捷键的本机测试位于 [tests/zsh/](tests/zsh/)。

## 卸载

```bash
./uninstall.sh --dry-run
./uninstall.sh
```

默认流程会尝试停用仓库管理的用户单元，解除配置链接并保留仓库。应用生成的普通文件仍在用户目录。Stow 报错时保留仓库，可在处理错误后重试。

需要删除仓库时，先备份改动，检查 `git status --short --ignored`，再使用 `--remove-repo`。此选项也会删除未提交及忽略的文件。`--force` 会跳过交互确认。
