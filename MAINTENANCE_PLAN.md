# Dotfiles 维护计划

> 用于多个不同 Agent 平台协同维护。这里不假设 Agent 来自同一个平台、同一个会话或同一个工作目录。每个 Agent 只处理自己认领的任务，不要顺手修改无关配置。
>
> Git 和本文件是跨平台协作的事实来源。当前仓库在创建本计划时存在未提交修改，详见文末的“协作前置检查”。

## P15 分批提交与 Waybar 逐项优化（2026-11-21）

~~[x] P15-1 按 P12、P13、P14 的范围分批提交已验收的改动。~~ — Codex Desktop / waybar-batches-1121，2026-11-21。以 `da9c06b` 为起点，29 个提交覆盖原工作区的 56 个路径，逐一核对了文件内容、权限和删除状态。25 个中间版本共运行 37 项检查。另通过 actionlint、Gitleaks、Zsh 交互测试及 Waybar 频谱、菜单、主题和会话回归。当前内屏只有一个 Waybar 顶层。

| 批次 | 范围 | 实际提交 |
|---|---|---|
| 1–17 | P12 的 Shell、Niri、部署和初始配色，逐路径见下方 P12 分批清单 | `b2b9fd3` 至 `b9423c0` |
| 18 | `home/.config/niri/scripts/niri-pick`、`home/.config/waybar/modules.jsonc` 的左键松开事件 | `312882f` 松开鼠标后使用 Niri 原生取色 |
| 19 | 本文件的 P13 验收记录 | `71deb5f` 记录 Niri 原生取色验收 |
| 20–29 | P14 的八项修复、菜单回归和验收记录，逐路径见下方 P14 分批清单 | `ed2827d` 至 `d63166f` |
| 30 | 本文件的 P15 记录与候选项 | `docs(maintenance): 记录分批结果和状态栏迭代顺序（P15-1）` |

### Waybar 逐项优化顺序

每轮选一项。涉及显示时先备份本轮配置与状态栏截图，改完对照该项的验收条件，再决定下一项。

~~[x] P15-2 整理 Waybar 三栏布局入口的缩进、分区和注释。~~ — Codex Desktop / waybar-layout-1121，2026-11-21。已备份原配置与内屏截图。去除注释后，完整配置的词元和顺序逐项相同，三栏共 14 个分隔符均与定义对应。通过 `python3 tests/config/check_toml_jsonc.py`。向当前服务主进程发送 `SIGUSR2` 后，eDP-1 上仍为 2048 × 31 的单一顶层栏。185 个布局节点中，所有可见节点的位置和尺寸一致。紧邻重载的两张截图仅在频谱区域有 256 个像素不同。 随后壁纸定时器切换配色，复查栏高和可见布局均一致。

| 顺序 | 一个可以单独完成的改动 | 验收 |
|---|---|---|
| 1 | 整理 `config.jsonc` 的三栏列表、缩进和分区注释。当前左、中、右分别有 4、19、13 项，其中分隔符分别有 2、8、4 个 | 解析前后完整配置相同，三栏与 14 个分隔符的顺序逐项一致 |
| 2 | ~~[x] P15-3 按负责人选择保留中栏常驻壁纸按钮和三个直接点击操作~~ — Codex Desktop / waybar-layout-1121，2026-11-21 | 实机可见，位于截图与剪贴板之间。左键打开 Waypaper，右键随机切换，中键运行随机壁纸下载脚本。三个绑定经替身验证，JSONC 校验通过 |
| 3 | ~~[x] P15-4 测量 Waybar 更新模块的空闲检查和到期查询开销~~ — Codex Desktop / waybar-updates-1121，2026-11-21 | 负责人选择沿用 60 秒间隔。实机与隔离对照见下表，中键刷新、两种包数据库变更、离线缓存和下一轮重试通过 |
| 4 | ~~[x] P15-5 修复本机 pacman 包事务后的 Waybar 即时刷新~~ — Codex Desktop / waybar-updates-1121，2026-11-21 | 三类包事务均通过隔离验证。系统钩子已安装并与仓库逐字节一致，当前桌面实测约 68 毫秒唤醒，4.36 秒写入新缓存 |
| 5 | ~~[x] P15-7 实测 Waybar 对普通麦克风录音和 Cava 频谱采集的识别~~ — Codex Desktop / waybar-privacy-1121，2026-11-21 | 测试前只提示屏幕共享。临时开启 `audio-in` 后 Cava 会点亮图标，按节点名过滤 `cava` 后，实际麦克风录音仍能点亮图标 |
| 6 | ~~[x] P15-8 启用原生音频采集提示，过滤 Cava，悬停显示采集应用~~ — Codex Desktop / waybar-privacy-1121，2026-11-21 | 正式栏在麦克风采集时显示，停止后收起。用正式模块配置在独立显示上悬停，提示只列出采集程序 Parec |
| 7 | ~~[x] P15-10 按屏幕顺序归拢右栏模块及其抽屉成员~~ — Codex Desktop / waybar-right-1121，2026-11-21 | 实机右栏 48 个可见控件的位置和尺寸逐一相同。新旧配置各实测 15 个点击和 16 个滚轮绑定 |

Omarchy 把展开按钮和托盘放在同一个抽屉里，可参考它的交互。Waybar 0.16 的隐私模块文档列出了音频采集及按流名称过滤的配置。[Omarchy 抽屉配置](https://github.com/basecamp/omarchy/blob/master/config/waybar/config.jsonc#L129-L136) · [Waybar 隐私模块](https://github.com/Alexays/Waybar/blob/0.16.0/man/waybar-privacy.5.scd)

### P15-4 更新模块实测

| 场景 | 结果 |
|---|---|
| 实机缓存有效 | 连续 5 次只读缓存，平均间隔 60.014 秒。每轮从旧 `sleep` 结束到新 `sleep` 出现的耗时中位数为 13.27 毫秒。脚本及已回收子进程累计约 70 毫秒 CPU，计时粒度为 10 毫秒 |
| 实机缓存自然到期 | 17:10 的一次查询运行了 `checkupdates` 和 `paru`，用时 6.17 秒，约消耗 1.09 秒 CPU，成功写入新缓存 |
| 隔离缓存计时 | 复制当前 61 字节缓存，把等待缩为 0，用真实 Bash、stat、date、jq 和 sleep 交错测量 15 组，每组 50 轮。每轮 CPU 的组均值中位数为 8.41 毫秒，单测等待循环为 1.50 毫秒。按缓存始终命中折算，每小时约 0.50 秒 CPU，改为 300 秒约省 0.40 秒 CPU |
| 同时长对照 | 临时运行两个实例 310 秒，扣除启动输出，60 秒间隔触发 5 次，300 秒间隔触发 1 次。两者都没有调用包管理器 |

测量时发现，已安装的 pacman 事务钩子匹配不到模块进程，见 P15-5。拉长轮询会增加数据库变更的兜底等待和离线后的重试间隔。已用临时数据库核对两个时间戳，并用实际中键绑定触发临时实例。故障和并发回归通过 `python3 tests/waybar/updates.py`。

### P15-5 包事务后的即时刷新

本机旧钩子按 `check-updates.sh` 匹配进程名，内核实际提供的名字为 `check-updates.s`。包事务结束后没有进程收到信号。新钩子先找到 Waybar，再向其直接启动的更新脚本发送 `SIGUSR1`，通过完整 Bash 命令行识别脚本。

隔离 pacman 数据库中实际安装、升级和卸载了一个临时包。旧系统钩子三次均未通知，新钩子三次均触发了刷新。回归还覆盖含空格的主目录、读取同一文件的其他进程，以及没有 Waybar 的会话。

已将钩子安装到 `pacman-conf HookDir` 返回的系统目录，`cmp` 确认与仓库源文件一致，属主为 `root:root`，权限为 `0644`。在当前桌面执行已安装钩子的通知命令，缓存仍有效时，更新进程约 68 毫秒醒来，运行 `checkupdates` 和 `paru`，4.36 秒后写入新结果。60 秒轮询继续运行，Waybar 主进程和内屏顶层栏均正常。

仓库根目录下可运行 `sudo install -o root -g root -m 0644 -- home/.config/waybar/scripts/waybar-updates-refresh.hook /etc/pacman.d/hooks/` 同步系统钩子。pacman 下次包事务会读取该文件。

### P15-7 麦克风提示实测

测试时，Waybar 0.16.0 的正式栏只启用了 `screenshare`。在私有虚拟输出运行同版本 Waybar，对照三种配置的 GTK 图标及容器可见性，并用 `pw-dump` 核对活动采集流的上游。实机测试用 `pw-record` 采集内置麦克风两秒，音频只计数字节后丢弃。单独录音和空闲场景另用独立 PipeWire 会话、虚拟音源和 `parec` 验证。

| 场景 | 启用前配置 | 增加 `audio-in` | 增加 `audio-in` 并过滤 `cava` |
|---|---|---|---|
| 空闲，或单独录音结束 | 隐藏 | 隐藏 | 隐藏 |
| 只有 Cava 读取播放输出（实机） | 隐藏 | 显示 | 隐藏 |
| 只有录音程序采集（独立会话） | 隐藏 | 显示 | 显示 |
| 内置麦克风录音，Cava 同时运行（实机） | 隐藏 | 显示 | 显示 |
| 麦克风录音结束，Cava 继续运行（实机） | 隐藏 | 仍显示 | 隐藏，过渡结束后容器收起 |
| 其他程序 `parec` 录制播放输出（独立会话） | 隐藏 | 显示 | 显示 |

本机 Cava 的 `node.name` 为 `cava`。它从输出设备的监听端口取样，设置了 `stream.capture.sink=true`，没有设置 `stream.monitor`。Waybar 默认的 `ignore-monitor` 检查后一个属性。要保留原生音频采集提示并排除频谱，可在 `privacy.ignore` 精确匹配 `{"type":"audio-in","name":"cava"}`。其他程序录制电脑播放声音时仍可触发提示。[Waybar 0.16.0 文档](https://github.com/Alexays/Waybar/blob/0.16.0/man/waybar-privacy.5.scd) · [过滤逻辑](https://github.com/Alexays/Waybar/blob/0.16.0/src/modules/privacy/privacy.cpp#L119-L145)

### P15-8 启用原生音频采集提示

在 `home/.config/waybar/modules.jsonc` 现有的 `privacy` 模块中加入 `audio-in`，保留屏幕共享提示。悬停列出采集应用，按类型和节点名精确排除 Cava。本机 Waybar 收到 `SIGUSR2` 后重新加载配置，主进程持续运行，内屏为一个 2048 × 31 的顶层栏。

正式栏上只运行 Cava 采集流时，隐私模块收起。用 `pw-record` 采集内置麦克风时显示 16 像素宽的图标，音频直接丢弃。此次停止后约 0.4 秒整个控件收起，右栏恢复到录音前的宽度。另用独立显示加载正式隐私配置和桌面样式，运行 Cava 和录音程序 `parec`。将指针移到麦克风图标后，GTK 提示列出 `Parec`，已用截图核对。

~~[x] P15-9 按实测记录、正式配置和启用验收分批提交麦克风提示。~~ — Codex Desktop / waybar-batches-1121，2026-11-21。从 `c3f7dad` 起共三批，涉及两个文件。

| 批次与提交 | 文件 | 提交信息 | 验证 |
|---|---|---|---|
| 1 · `ef2bc9d` | `MAINTENANCE_PLAN.md`（P15-7 实测） | `docs(maintenance): 记录麦克风与频谱采集提示实测（P15-7）` | 实机三阶段、隔离会话四种状态 |
| 2 · `8183173` | `home/.config/waybar/modules.jsonc` | `feat(waybar): 显示音频采集应用（P15-8）` | `python3 tests/config/check_toml_jsonc.py`、正式栏录音与停止 |
| 3 · 本记录所在提交 | `MAINTENANCE_PLAN.md`（P15-8 验收记录和分批结果） | `docs(maintenance): 记录音频采集提示验收（P15-8）` | 悬停截图、`git diff --check` |

### P15-10 右栏定义顺序与鼠标操作

`modules.jsonc` 的右栏部分按 `modules-right` 从左到右排列。9 个主模块依次为更新、托盘、外接屏亮度、隐私、音量、蓝牙、网络、电池、电源。三个抽屉的 10 个成员紧跟各自的组，按组内 `modules` 列表排列，首项是抽屉收起时的按钮。四个栏间分隔符仍由 `modules-dividers.jsonc` 定义。整理前已备份配置和内屏截图。逐块比对了全部 33 个模块，块内参数、命令和注释逐字节一致。

| 验收场景 | 结果 |
|---|---|
| 内屏重载 | `SIGUSR2` 重载前后都是一个 2048 × 31 的顶层栏，右栏宽 463 像素，48 个可见控件的位置和尺寸相同。紧邻重载的截图只有托盘内部有差异，五枚图标都在，其中三枚换了位置。随后壁纸定时器切换配色，右栏坐标复查一致 |
| 点击与滚轮 | 在独立 Niri 输出上分别加载新旧右栏，实际展开亮度、音量和电源抽屉。每版各触发 15 个点击和 16 个滚轮绑定。用替身记录外部命令及参数，14 个配置为 `true` 的滚轮事件用 Waybar 子进程日志核对，两版结果逐项相同 |
| 原生控件 | 测试托盘应用收到左键激活、中键辅助激活、右键菜单请求。两版音量滑块都将虚拟输出从 100% 调至 22%。开始采集虚拟音源时隐私图标出现，停止后收起。电池和四个栏间分隔符收到左键时均未触发命令 |

| 批次与提交 | 文件 | 提交信息 | 验证 |
|---|---|---|---|
| 1 · `9a04ef5` | `home/.config/waybar/modules.jsonc` | `refactor(waybar): 按显示顺序归拢右栏模块定义（P15-10）` | `python3 tests/config/check_toml_jsonc.py`、内屏截图和独立会话鼠标测试 |
| 2 · 本记录所在提交 | `MAINTENANCE_PLAN.md` 的 P15-10 记录 | `docs(maintenance): 记录右栏布局与鼠标操作验收（P15-10）` | `git diff --check` |

### P15-2 至 P15-5 分批提交清单

~~[x] P15-6 按清单分批提交已验收的 Waybar 改动。~~ — Codex Desktop / waybar-batches-1121，2026-11-21。六批从 `726f568` 开始，涵盖四个文件。各批按路径暂存，逐一核对提交内容和验收时的文件。

| 批次与提交 | 文件 | 提交信息 | 验证 |
|---|---|---|---|
| 1 · `af05794` | `home/.config/waybar/config.jsonc` | `style(waybar): 整理三栏布局的缩进和分区注释（P15-2）` | JSONC、配置逐项比对和内屏截图 |
| 2 · `6bb4bfb` | `MAINTENANCE_PLAN.md`（三栏布局验收） | `docs(maintenance): 记录状态栏布局整理验收（P15-2）` | `git diff --check` |
| 3 · `d669b91` | `MAINTENANCE_PLAN.md`（壁纸按钮选择） | `docs(maintenance): 记录壁纸按钮常驻选择（P15-3）` | 实机位置、三个点击绑定、JSONC |
| 4 · `bf8fc91` | `MAINTENANCE_PLAN.md`（更新模块测量与钩子待办） | `docs(maintenance): 记录状态栏更新轮询实测（P15-4）` | 实机周期、隔离计时、更新模块回归 |
| 5 · `0dfc011` | `home/.config/waybar/scripts/waybar-updates-refresh.hook`、`tests/waybar/pacman-hook.sh` | `fix(waybar): 恢复包事务后的即时刷新（P15-5）` | `tests/waybar/pacman-hook.sh`、`python3 tests/waybar/updates.py` |
| 6 · 本记录所在提交 | `MAINTENANCE_PLAN.md`（包事务刷新验收） | `docs(maintenance): 记录包事务刷新验收（P15-5）` | `git diff --check` |

## P16 mpv 浮窗尺寸（2026-11-21）

~~[x] P16-1 让 mpv 浮窗按视频比例自动调整尺寸。~~ — Codex Desktop / mpv-window-1121，2026-11-21。`home/.config/niri/rule.kdl` 允许 mpv 浮窗自行调整尺寸。mpv 的 Linux 配置启用 `high-quality`，将自动尺寸上限设为宽 1080、高 1920 像素，并适应 Wayland 工作区。`niri validate`、`python3 tools/check-linux.py` 及本机 Niri 下两种横屏和一种竖屏片源的浮窗尺寸与 GPU 渲染测试通过。实机验证使用内屏。

## P17 Kitty 查词配色（2026-11-21）

~~[x] P17-1 调亮 Kitty 中的 kd 例句和词汇标签并保留配色。~~ — Codex Desktop / kitty-kd-1121，2026-11-21。`home/.config/kitty/kitty.conf` 在主题加载后指定亮白和减亮文字的不透明度。`kitty +runpy` 读取实机配置并核对 `color15 #dfe3e7` 和 `dim_opacity 0.85`。

## P18 kd 补全（2026-11-21）

~~[x] P18-1 为 Zsh 和 Fish 添加 kd 的参数与离线单词补全。~~ — Codex Desktop / kd-completion-1121，2026-11-21。补全文件为 `home/.config/zsh/completions/_kd` 和 `home/.config/fish/completions/kd.fish`，共用 `home/.config/scripts/kd-complete-words.sh` 只读查询本地词库。已通过两种 shell 的参数、主题值和单词候选测试，以及 `zsh -n`、`fish -n` 和 `sh -n`。

## P19 Matugen 与 Fcitx5 取色验收（2026-11-27）

~~[x] P19-1 实测 Matugen 壁纸取色与 Fcitx5 ClassicUI 生效链路。~~ — Codex Desktop / matugen-audit-1127，2026-11-27。实机 Niri 26.04、Matugen 4.2.0、Fcitx5 5.1.23。当前壁纸与取色记录一致，当轮 18 份主模板与 Fcitx5 明暗主题均已写出。Niri 日志确认重读配置，Waybar 运行样式包含当轮配色。实际输入方案为 Rime，当前界面为 ClassicUI，Portal 偏好深色。实机检查为只读，切换与故障复现在隔离环境执行。

| 验收场景 | 实测结果 |
|---|---|
| 取色与产物 | 5 张本机壁纸、7 张测试图覆盖暗色、灰度、冷暖色、混色、4K JPEG 和 WebP。12 张均生成 18 份主产物和两份 Fcitx5 主题。逐张验证 Fuzzel、Niri，以及 Waybar 样式和 Starship 拼接。与原图直接提取相比，5 张种子色不同，2 张最终主色不同。另用四色图跑通菜单的 9 种策略及各自亮暗两种渲染。 |
| 耗时 | 隔离环境 6 次冷处理的中位数为 336 毫秒，另 6 张已预缓存样本的应用中位数为 226 毫秒。12 次同图跳过的中位数为 11 毫秒。冷处理与预缓存使用不同图片，计时为脚本退出耗时，异步图标生成和界面重绘未计入。 |
| 连续切换和重生成 | 实际菜单脚本依次选择亮色、暗色。第二次更新了模式文件，但守护把相同正文的强制请求当成重复，主题停在亮色。删掉生成文件再执行 `-f` 会退出 0，文件仍缺失。同路径覆盖图片后普通调用也会跳过。 |
| 预缓存、失败和并发 | 冷 `--cache-only` 写出全部主模板并调用钩子，后续应用再次执行钩子。加 `--dry-run` 实测能仅导出 JSON。损坏图片返回失败并保留上次成功记录，但会先改写锁屏使用的壁纸链接。另以受控时序复现守护读文件与启动监听之间漏掉事件，以及 PID 锁写入所有者之前被另一实例抢占。 |
| Fcitx5 热更新 | 两套文件正确使用对应调色板。隔离 Fcitx5 进程中，仓库配置脚本写入新主题后，`fcitx5-remote -r` 仍保留旧配置且未读主题文件。调用 `ReloadAddonConfig classicui` 后，同一 PID 立即读入新配置和主题文件。另在独立 KWin 虚拟输出的 XWayland 候选窗中输入 `nihao`，实测 `-r` 后背景仍为 `#1d2024`，专用重载后背景变为 `#ededf4`，两种颜色均和生成文件一致。`UseDarkTheme` 根据 Portal 选择暗色主题，Matugen 手动切暗应明确指定主题才能独立于 Portal。交互选色 `-n` 也复现了桌面使用手选颜色、Fcitx5 仍用索引 0。 |
| 文字可读性 | 12 张图的明暗两套中，候选文字对比度为 12.60–14.80∶1，选中候选为 6.43–7.76∶1，托盘菜单选中项仅 1.31–2.67∶1。另用 6 组颜色核对 Kitty，亮红、亮绿、亮黄、亮蓝作为普通终端文字时，与终端背景的对比度约 1.05–1.42∶1。 |

现有回归 `python3 tests/config/theme.py`、`python3 tests/config/check_toml_jsonc.py`、`niri validate`、`fuzzel --check-config`、`ghostty +validate-config`、`tests/config/check-units.sh`、`tests/niri/session.sh`、`tests/niri/hotkeys.sh` 及相关 Bash 语法和 ShellCheck 错误级检查通过。Fcitx5 专用重载使用同版本的真实进程与独立 D-Bus 验证。[Fcitx5 维护者给出的命令](https://github.com/fcitx/fcitx5/discussions/746) · [ClassicUI 5.1.23 主题重载与明暗选择](https://github.com/fcitx/fcitx5/blob/5.1.23/src/ui/classic/classicui.cpp#L145-L203)

~~[x] P19-2 修复 Fcitx5 ClassicUI 热重载与明暗选择。~~ — Codex Desktop / matugen-fix，2026-11-28。两套主题生成后发布，Niri 以 Matugen 模式明确选择活动主题，再重载 ClassicUI 插件。GTK 定时主题独立运行，KDE 仍使用 Plasma。交互选色与桌面使用同一份调色板。隔离的真实 Fcitx5 进程验证了首次配置、保留字体、KDE 切换与生成失败保护。当前 Niri 实测同图亮暗切换及实际更换壁纸，D-Bus 返回预期主题，每次都观察到活动 `theme.conf` 被重新打开，Fcitx5 的 PID 1280809 与 Rime 输入方案始终相同。原壁纸和原模式已恢复。

~~[x] P19-3 修复壁纸取色请求丢失、强制重建失效与预缓存副作用。~~ — Codex Desktop / matugen-fix，2026-11-28。同图请求有独立标识，守护合并积压请求，监听空窗由定时补查覆盖，失败有界重试。`-f` 重建主题，`--cache-only` 使用纯调色板导出，图片以纳秒级文件状态识别修改。取色写入串行执行，后台钩子不继承锁。实机同图由亮色 `#8e4954` 切回暗色 `#ffb2bb`，临时换壁纸后主色为 `#83d5c6`，已预取的 JSON 原样复用，18 份主模板及当前状态在预取阶段未变。删除 Waybar 生成色表后，`-f` 恢复了文件与合并样式。`python3 tests/config/wallpaper-theme.py`、`python3 tests/config/theme.py`、Niri 会话与快捷键测试、配置校验、systemd 用户单元和脚本检查通过。新回归已接入 Arch CI。

- `[ ]` P19-4 修正 Fcitx5 托盘菜单和 Kitty ANSI 亮色的文字对比度。

## P20 VS Code 终端提示符（2026-11-28）

~~[x] P20-1 将 VS Code 的 Zsh 提示符填充换成空格，保留内存和时间右对齐。~~ — Codex Desktop / starship-vscode-fill，2026-11-28。已验证调色板重新生成，以及三种宽度、两种退出状态下的提示符对齐。Kitty 和 Ghostty 的 Zsh 提示符仍使用共享配置。

## P21 Niri 日夜外观（2026-11-28）

~~[x] P21-1 统一 Niri 的登录、定时和手动外观切换，桌面跟随明暗，编辑器和终端保持深色，Plasma 独立管理外观。~~ — Codex Desktop / niri-appearance，2026-11-28。通过 Niri 日夜边界与菜单、Matugen 明暗渲染与壁纸队列、Stow 迁移、Niri 配置及 systemd 单元检查。独立 D-Bus 验证了 Niri 写入与默认 dconf 隔离。实机已迁移链接，执行了深色同步并确认下一次触发为 07:00；新 Portal 环境将随下次登录 Niri 生效。

~~[x] P21-2 Waybar、Fuzzel、Mako 和 Niri 配色恢复使用 Matugen 深色。~~ — Codex Desktop / niri-appearance，2026-11-28。四项继续随壁纸取色，日夜切换不改写配色。Matugen 模板、壁纸队列、同图缓存迁移和明暗回归通过。实机白天已重新生成深色配色，Waybar 重启，Mako 和 Niri 重读配置，Fuzzel 校验通过。

~~[x] P21-3 精简 Matugen 菜单的自动模式文案。~~ — Codex Desktop / niri-appearance，2026-11-28。验证中英文菜单文案、Bash 语法和日夜外观回归。

## P22 YesPlayMusic 窗口布局（2026-11-28）

~~[x] P22-1 取消 YesPlayMusic 的默认浮动，恢复平铺布局。~~ — Codex Desktop / yesplaymusic-tiling，2026-11-28。移除浮窗规则及其中的 1280×800 固定尺寸。`niri validate` 通过，实机日志确认已重读配置。

~~[x] P22-2 卸载 YesPlayMusic，清理程序残留并同步外部包快照。~~ — Codex Desktop / yesplaymusic-uninstall，2026-11-28。已移除程序、两代应用数据与缓存、paru 构建目录、系统崩溃转储及 Niri 会话记录。`pacman -Q`、Niri IPC、`niri validate` 和残留路径检查通过，外部包快照仅移除该应用。

## P23 imv 图片查看（2026-11-28）

~~[x] P23-1 为 imv 补充图标，双击单张图片后可浏览同目录。~~ — Codex Desktop / imv-desktop，2026-11-28。同名用户启动项采用 `image-x-generic` 和 `imv-dir %F`。桌面文件校验、Stow 部署和 GTK 图标查找通过。实机按默认关联打开三张临时图片中的第二张，验证向前、向后翻页。

## P24 发布前维护（2026-12-04）

~~[x] P24-1 收录 Niri 日夜外观回归与部署说明，核对外部包快照和发布前检查。~~ — Codex Desktop / dotfiles-release，2026-12-04。将日夜外观测试接入 CI，验证 Matugen 配色、会话启动和旧部署迁移，并核对 YesPlayMusic 已从系统和外部包快照移除。脚本与配置静态检查、Stow 和软件包回归、桌面和 Shell 回归、Niri 与 18 个 systemd 用户单元校验均通过。桌面回归使用隔离环境。

## 使用约定

### 任务状态

- `[ ]` 未开始
- `[>]` 已认领，正在处理
- `[?]` 被阻塞，需要人工决定
- `~~[x] ...~~` 已完成（必须保留删除线，并补充 Agent、日期、验证结果）

认领任务时，在状态后注明平台和 Agent 标识，例如：

```markdown
- `[>]` P0-1 修复 CI 扫描范围 — Owner: Claude / ci-agent-01
```

完成任务时，不要删除任务记录；将整行改为：

```markdown
~~[x] 修复 ...~~ — Agent: 平台 / name, 日期: YYYY-MM-DD；验证: `command`
```

### Agent 协作规则

1. 开始前先执行 `git status --short`，确认工作区状态。
2. 不要覆盖、还原或提交其他 Agent/用户已有的修改。
3. 只修改当前任务所需的文件；发现跨任务问题时，记录到“发现但未处理”区域。
4. 完成后必须运行任务对应的验证命令。
5. 更新本文对应任务的状态，并写明平台、Agent 标识、修改文件、验证命令和剩余风险。
6. 不要执行 `git reset --hard`、`git clean -fd` 或批量删除未知文件。
7. 在自动提交机制未审查前，不要主动启用或触发 dotfiles 自动 push。
8. 不要把密钥、token、`.env`、机器私有数据加入仓库。
9. 不同平台的 Agent 不要同时修改同一组文件；发现范围重叠时，将任务标记为 `[?]` 并等待负责人分配。
10. 如果共享同一个工作目录，修改前后都检查 `git status --short` 和 `git diff --name-only`；不要假设未提交修改属于自己。
11. 如果使用独立 clone/分支，使用唯一任务 ID；合并和最终删除线状态由仓库负责人统一确认。

## P14 Waybar 故障修复（2026-11-21）

~~[x] P14-1 修复频谱锁继承和多屏接管。仅呈现频谱的工作进程持锁，空闲时等待 Pulse 事件，断流后重建录音流，TERM 超时只回收自己的引擎。验证 `python3 tests/waybar/cava.py`，真实 Cava 输出十格字符。~~ — Codex Desktop / waybar-1121，2026-11-21。
~~[x] P14-2 由 Niri 会话启动 Waybar 用户服务，统一开关、显隐、重启和日志，补齐本机 fallback 链接。交互程序与录屏由 Niri 启动。验证三组快捷键的实际命令、`tests/config/check-units.sh`、`tests/niri/session.sh`、Stow 预演和隔离 Niri 启动应用。~~ — Codex Desktop / waybar-1121，2026-11-21。
~~[x] P14-3 状态栏与维护菜单共用网络面板。读取 NetworkManager 合并后的全局配置，按后端和工具可用性选择 impala 或 nmtui。验证 `python3 tests/waybar/menus.py`。~~ — Codex Desktop / waybar-1121，2026-11-21。
~~[x] P14-4 截图菜单只提供已安装的编辑器。旧配置失效时自动选用可用工具，两者均缺时直接截图。编辑前先读剪贴板基线，普通截图直接交由 Niri 保存。验证单编辑器、无编辑器和快速截图。~~ — Codex Desktop / waybar-1121，2026-11-21。
~~[x] P14-5 剪贴板清空前默认选中取消。使用替身验证确认、取消和 Esc 三条路径。~~ — Codex Desktop / waybar-1121，2026-11-21。
~~[x] P14-6 电源图标与快捷键共用七项菜单，抽屉保留锁屏、注销和重启入口。显式确认后执行相应动作。验证电源菜单与取消、确认分支，危险操作使用替身。~~ — Codex Desktop / waybar-1121，2026-11-21。
~~[x] P14-7 在 Niri 安装清单中声明当前 Waybar 使用的桌面工具、音频组件和图标字体。验证 `./bootstrap.sh --dry-run --profile niri` 与 `tests/packages/bootstrap.sh`。~~ — Codex Desktop / waybar-1121，2026-11-21。
~~[x] P14-8 调整普通工作区与省电档图标的前景色。GTK 3 加载当前色板和首次配色均通过。两份色板上这两组颜色的对比度均超过 5∶1。~~ — Codex Desktop / waybar-1121，2026-11-21。

已在仓库外备份修复前工作区相关文件、Stow 链接指向、实时配色、运行时 CSS 和内屏栏截图。实机已切换至 `niri-waybar.service`。锁屏前对照两次 GTK 无障碍树，内屏栏均为 2048 × 31 逻辑像素，185 个节点的层级、位置和尺寸逐项一致。已验证工作进程异常退出后的自动拉起。原有时钟窗口跨栏重启继续运行。双实例接管、丢失音频流和截图编辑器选择使用隔离测试。物理外屏热插拔、整机休眠唤醒和鼠标逐项操作留待日常使用验收。

### P14 分批提交清单

P12-2 已有的主题生成脚本和首次配色是本轮启动链的前置。表内路径相对于仓库根目录，共享文件按括号中的变更区块选取。

| # | 文件 | 建议提交信息 | 验证 |
|---|---|---|---|
| 1 | `home/.config/waybar/scripts/cava.sh`、`home/.config/waybar/modules.jsonc`（频谱重启间隔）、`tests/waybar/cava.py` | `fix(waybar): 修复频谱进程持锁和断流接管（P14-1）` | Cava 回归、ShellCheck |
| 2 | `home/.config/systemd/user/niri-waybar.service`、`systemd-user-units.txt`、`home/.config/niri/config.kdl`、`home/.config/niri/binds.kdl`、`home/.config/niri/scripts/niri-session-services.sh`、`tests/niri/session.sh`、`home/.config/waybar/modules.jsonc`（桌面程序交给 Niri 启动和麦克风提示）、`.github/workflows/lint.yml`（Arch 校验依赖 waybar） | `fix(niri): 统一状态栏的会话启停（P14-2）` | Niri、18 个用户单元、会话与快捷键、Stow |
| 3 | `home/.config/waybar/scripts/select-network-tui.sh`、`home/.config/waybar/scripts/command-center.sh` | `fix(waybar): 统一网络面板后端选择（P14-3）` | 网络菜单用例 |
| 4 | `home/.config/waybar/scripts/power-screenshot.sh` | `fix(waybar): 截图菜单使用可用编辑器（P14-4）` | 截图菜单用例 |
| 5 | `home/.config/waybar/scripts/confirm-clipboard-wipe.sh`、`home/.config/waybar/modules.jsonc`（剪贴板右键与提示） | `fix(waybar): 清空剪贴板历史前确认（P14-5）` | 剪贴板用例 |
| 6 | `home/.config/niri/scripts/powermenu`、`home/.config/waybar/modules.jsonc`（电源按钮与抽屉） | `fix(waybar): 电源按钮复用会话菜单（P14-6）` | 电源菜单用例 |
| 7 | `packages/niri.txt`（Waybar 依赖） | `fix(packages): 补齐状态栏桌面工具和字体（P14-7）` | 安装预演、包清单测试 |
| 8 | `home/.config/waybar/style.css`（两处前景色） | `fix(waybar): 提高工作区和省电图标对比度（P14-8）` | GTK 3、色板对比度、实机布局比对 |
| 9 | `tests/waybar/menus.py`、`.github/workflows/lint.yml`（Waybar 回归命令） | `test(waybar): 接入频谱和菜单回归` | `python3 tests/waybar/cava.py`、`python3 tests/waybar/menus.py` |
| 10 | `MAINTENANCE_PLAN.md`（本节） | `docs(maintenance): 记录状态栏修复与显示验收` | 本轮范围与备份对照 |

## P13 Waybar 原生取色（2026-11-21）

~~[x] P13-1 将 Waybar 左键吸色接到 Niri 原生取色~~ — Codex Desktop / native-picker-1121，2026-11-21。更新 `home/.config/waybar/modules.jsonc` 和 `home/.config/niri/scripts/niri-pick`。左键选中色值并成功复制后播放提示音，取消保留剪贴板。`bash -n`、ShellCheck、JSONC 检查和 `niri validate` 通过。用实际 Niri CLI 连接隔离 IPC 验证 12 个场景，观察到本机会话中的 Waybar 重新读取配置并恢复图层。鼠标点选待实机验收。

~~[x] P13-2 在松开鼠标后启动 Niri 原生取色~~ — Codex Desktop / native-picker-1121，2026-11-21。Waybar 的按下事件启动取色后，Niri 接管鼠标，Waybar 可能收不到松开事件。`home/.config/waybar/modules.jsonc` 改用 `on-click-release`。JSONC 检查和 12 个隔离场景通过，已重启本机 Waybar 并确认新进程映射图层。实际鼠标操作待验收。[Waybar 上游说明](https://github.com/Alexays/Waybar/issues/2166)

## P12 核心配置质量审查（2026-11-21）

~~[x] P12-1 修复 Zsh 工具升级丢失初始化缓存、Fish 加载半份脚本。~~ — Codex Desktop / core-review-1121，2026-11-21。两种 Shell 都先校验语法再替换。验证 `tests/shell/init-cache.sh`，另在不同用户目录的 PTY 中运行 `tests/zsh/smoke.sh`，26 项断言和缩写展开通过。

~~[x] P12-2 隔离 Niri 登录服务故障，补齐 Waybar 首次配色。~~ — Codex Desktop / core-review-1121，2026-11-21。壁纸服务失败时仍会请求空闲锁屏和其余单元。Waybar 在没有生成配色时可启动，生成配色后沿用原 inode 热重载。验证 `tests/niri/session.sh`、`python3 tests/config/theme.py`。

~~[x] P12-3 修复剪贴板快捷键中的用户绝对路径，补齐独立 Niri 安装的终端和文件管理器。~~ — Codex Desktop / core-review-1121，2026-11-21。`Mod+V` 使用当前用户的 Cargo 安装目录。`Mod+Return` 和 `Mod+E` 对应的 Kitty、Nautilus 均在 Niri 包清单中。验证 `niri validate -c home/.config/niri/config.kdl` 和 `./bootstrap.sh --dry-run --profile niri`，叠加 desktop 后包名去重，默认 core 仍为 5 个包。

~~[x] P12-4 修复 Niri 快捷键菜单在 Stow 文件链接下显示旧绑定的问题。~~ — Codex Desktop / core-review-1121，2026-11-21。旧菜单在仓库原子保存后仍显示原文。现在按需读取，无需登录时常驻监听。验证 `tests/niri/hotkeys.sh`，真实配置列出 153 条带标题的绑定。

~~[x] P12-5 修复 Ghostty 和 Kitty 的首次配色。~~ — Codex Desktop / core-review-1121，2026-11-21。旧配置在空目录下使 Ghostty 校验退出 1，Kitty 报两处缺失文件。两者现在均可使用内置颜色，Matugen 生成后原生解析器能读到对应的背景色。验证 `python3 tests/config/theme.py`。

~~[x] P12-6 移除 OpenCode 的 Shell 集成，并从整机恢复中排除其软件包。~~ — Codex Desktop / core-review-1121，2026-11-21。用临时环境文件验证 Bash、Zsh、Fish 启动时均不会加载其中的变量。快照仍记录本机安装事实，恢复预演为 187 个仓库包和 30 个外部包。部署会识别三个已撤下的仓库断链，保留普通文件和外部链接。验证见下表。

~~[x] P12-7 按负责人选择为 gh、uv 启用 Fish 原生按需补全。~~ — Codex Desktop / core-review-1121，2026-11-21。验证 `tests/fish/lazy-completions.sh`，覆盖手写、生成和包自带补全、缺少原生文件时的回退以及上级进程的排除项。四组真实命令的候选与说明逐字一致。

~~[x] P12-10 修复 Fish 原生补全生成失败却返回成功的问题。~~ — Codex Desktop / core-review-1121，2026-11-21。两种输出方式均使用独立临时目录，校验通过后替换。验证 `tests/fish/generate-completions.sh`，并在隔离目录用已安装的 gh、uv、procs 实际生成成功。

### 设计取舍与实测

| 组件 | 保留的做法与改进依据 |
|---|---|
| Zsh | `.zshenv` 负责环境，交互插件在 `.zshrc` 加载。补全路径变化时刷新缓存，平时复用近期的 compdump。这与 Prezto 对完整初始化和日常启动分开处理的设计一致。[Zsh 启动文件](https://zsh.sourceforge.io/Doc/Release/Files.html) · [Prezto 补全模块](https://github.com/sorin-ionescu/prezto/blob/master/modules/completion/init.zsh) |
| Fish | 保留交互工具分层和命令原生补全。原先每次启动加载 gh 和 uv 补全分别约 44、43 ms。现在有原生文件时让 Fish 首次补全时加载，其他情况由 Carapace 回退。[Fish 补全搜索路径](https://fishshell.com/docs/current/completions.html#where-to-put-completions) · [Carapace 排除项](https://carapace-sh.github.io/carapace-bin/setup/environment.html#carapace_excludes) |
| Niri | 保留按快捷键、窗口规则、输出和布局分文件的结构，以及可选生成配色。项目中的搜索菜单只在打开或刷新时读取配置。门户启动归属和跨桌面服务另行验收。[Niri 26.04 默认配置](https://github.com/niri-wm/niri/blob/v26.04/resources/default-config.kdl) · [官方会话示例](https://niri-wm.github.io/niri/Example-systemd-Setup.html) |
| 终端与主题 | Kitty 指定 Fish，Ghostty 使用系统默认 Shell。生成的配色作为可选配置加载。Waybar 的运行时样式表保留热重载所需的文件标识。[Kitty 配置](https://sw.kovidgoyal.net/kitty/conf/) · [Ghostty 配置](https://ghostty.org/docs/config/reference#config-file) · [Waybar 样式](https://github.com/Alexays/Waybar/blob/master/man/waybar-styles.5.scd.in) |

在无网络的临时用户目录中复用已安装的插件和生成补全，以 PTY 从启动计时到第一条 `-ic` 命令开始执行。预热 3 次、交替测量 15 次。Fish 从 195.4 ms 降至 124.6 ms，减少 70.8 ms（36%）。只切换预加载策略的原型为 114.4 ms。最终配置中 Zsh 为 106.7 ms。各用 9 个新进程测量首次 `complete -C`，`gh repo cl` 改动前后为 39.9 / 41.1 ms，`uv ru` 为 55.3 / 52.4 ms。首个可见提示符和实际键入延迟属于独立指标。[zsh-bench 的计时定义](https://github.com/romkatv/zsh-bench)

本地还通过了 Stow 部署与卸载、17 个用户单元、18 个 Matugen 模板、Neovim 离线启动、Mako 剪贴板和 Waybar 更新缓存回归。变更通过 actionlint 与 Gitleaks 扫描。实际锁屏解锁、挂起恢复、浏览器共享屏幕及跨桌面登录仍需图形会话验收。

### 分批提交清单

共享文件按括注中的改动分批暂存。以下为工作树改动的建议顺序。

| 批次 | 文件 | 提交标题 | 验证 |
|---|---|---|---|
| 1 | `home/.config/zsh/integrations.zsh`、`home/.config/fish/conf.d/50-tools.fish`（缓存），`tests/shell/init-cache.sh` | `fix(shell): 校验并原子替换初始化缓存（P12-1）` | `tests/shell/init-cache.sh` |
| 2 | `tests/zsh/smoke.sh` | `test(zsh): 在任意用户目录验证缩写展开（P12-1）` | `tests/zsh/smoke.sh` |
| 3 | `home/.config/niri/scripts/niri-session-services.sh`、`tests/niri/session.sh` | `fix(niri): 登录服务失败后继续启动其余单元（P12-2）` | `tests/niri/session.sh` |
| 4 | `home/.config/niri/scripts/swayidle.sh` | `docs(niri): 校正空闲锁屏时序说明（P12-2）` | `bash -n` |
| 5 | `home/.config/scripts/waybar-reload-colors.sh`、`home/.config/waybar/fallback.css`、`tests/config/theme.py`（Waybar） | `fix(waybar): 首次登录使用内置配色（P12-2）` | `python3 tests/config/theme.py` |
| 6 | `home/.config/niri/binds.kdl`（菜单）、`home/.config/niri/config.kdl`、`home/.config/niri/scripts/niri-binds`、`home/.config/niri/scripts/auto-update-cache.sh`（删除）、`tests/niri/hotkeys.sh` | `fix(niri): 从当前配置读取快捷键菜单（P12-4）` | `tests/niri/hotkeys.sh` |
| 7 | `home/.config/niri/binds.kdl`（剪贴板） | `fix(niri): 通过用户目录定位剪贴板程序（P12-3）` | `niri validate` |
| 8 | `packages/niri.txt` | `fix(packages): 补齐 Niri 终端和文件管理器依赖（P12-3）` | `./bootstrap.sh --dry-run --profile niri` |
| 9 | `home/.config/ghostty/config`、`home/.config/kitty/kitty.conf`、`tests/config/theme.py`（终端）、`.github/workflows/lint.yml`（Arch 依赖） | `fix(terminal): 兼容尚未生成的终端配色（P12-5）` | `python3 tests/config/theme.py` |
| 10 | `.gitignore`、`home/.config/bash/bashrc`、`home/.config/fish/conf.d/00-env.fish`、`home/.config/fish/conf.d/50-tools.fish`（预加载名单）、`home/.config/fish/completions/opencode.fish`（删除）、`home/.config/fish/functions/fish-update-completions.fish`、`home/.config/zsh/.zshenv`、`home/.config/zsh/completions.zsh`、`home/.config/zsh/integrations.zsh`（工具说明）、`home/.config/zsh/completions/_opencode`（删除）、`tests/bash/startup.sh`、`tests/fish/startup.sh`、`tests/zsh/offline.sh`、`tests/zsh/smoke.zsh` | `chore(shell): 移除 OpenCode 环境加载和专用补全（P12-6）` | 三种 Shell 的启动测试 |
| 11 | `bootstrap.sh`、`packages/snapshot.exclude`、`tests/packages/bootstrap.sh` | `fix(packages): 整机恢复跳过停用的软件包（P12-6）` | `tests/packages/bootstrap.sh` |
| 12 | `setup.sh`、`tests/stow/integration.sh` | `fix(stow): 部署时清理已撤下的仓库断链（P12-6）` | `tests/stow/integration.sh` |
| 13 | `home/.config/fish/conf.d/00-env.fish`（搜索路径）、`home/.config/fish/conf.d/50-tools.fish`（Carapace 与加载名单）、`home/.config/fish/functions/fish-comp-doctor.fish`、`home/.config/fish/functions/fish-update-completions.fish`（加载说明）、`tests/fish/lazy-completions.sh` | `perf(fish): 按需加载 gh 和 uv 的原生补全（P12-7）` | `tests/fish/lazy-completions.sh` |
| 14 | `home/.config/fish/functions/fish-update-completions.fish`（生成流程）、`tests/fish/generate-completions.sh` | `fix(fish): 补全生成失败时保留旧文件并返回错误（P12-10）` | `tests/fish/generate-completions.sh` |
| 15 | `.github/workflows/lint.yml`（回归入口） | `ci(repo): 验证工具补全和桌面快捷键（P12-3）` | `actionlint` |
| 16 | `home/.config/fish/README.md`、`home/.config/zsh/README.md` | `docs(shell): 对齐工具缓存和补全说明（P12-1）` | 对照两个交互启动入口 |
| 17 | `HOW.md`、`MAINTENANCE_PLAN.md` | `docs(maintenance): 登记核心配置审查和验收结果（P12-3）` | `git diff --check` |

## P11 分组件维护（2026-11-21）

本轮从 `6018fdd` 开始。先提交已有的 P8、P10 和仓库规范改动，再逐项验证以下组件。

~~[x] P11-1 按 Niri 会话冻结窗口布局~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。同一运行目录内第二次登录可恢复最近布局。重复启动只保留一个保存进程，中断和无效快照可找回。验证 `tests/niri/session.sh`。

~~[x] P11-2 将恢复与退出的进程范围限定为当前用户~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。在模拟其他用户也有同名进程时验证退出和手动恢复。验证 `tests/niri/session.sh`。

~~[x] P11-3 为 VS Code 窗口补全恢复命令~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。将桌面入口的 StartupWMClass 和 Exec 与 nirinit 配置逐项核对，保留原有 Chrome 映射。验证 `python3 tests/config/check_toml_jsonc.py`。

~~[x] P11-4 补齐独立 Niri 安装的直接依赖~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。Waybar 的 checkupdates 由 pacman-contrib 提供，会话脚本使用 jq。分别检查 core、niri 和叠加 profile 的去重结果。验证 `./bootstrap.sh --dry-run --profile niri`。

~~[x] P11-5 Waybar 查询失败时保留上次结果~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。旧版遇到 AUR 查询失败会把待更新数从 2 改为 1。当前覆盖无更新、首次离线、旧缓存损坏、长列表、并发刷新和故障恢复。验证 `python3 tests/waybar/updates.py`。

~~[x] P11-6 修复 Fish 首次补全目录和 PATH 顺序~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。空用户目录下检查 Fish 的登录、交互和非交互入口，以及 Bash、Zsh 的登录和离线启动。Kitty 指定 Fish，Ghostty 使用登录 Shell。验证 `tests/fish/startup.sh`。

~~[x] P11-7 修复 Neovim 首次离线等待~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。Git 克隆失败时交互模式仍可编辑，headless 返回 1。验证重试、复用已有管理器和 VS Code 个人设置保全。本机 34 个插件与锁文件逐项相符，复制插件树后在无网络命名空间启动成功。验证 `tests/nvim/startup.sh`。

~~[x] P11-8 首次部署补齐 Fuzzel 和 Mako 的配色文件~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。原配置在空目录执行 fuzzel --check-config 返回 1。文件级部署创建本地空配色，重复部署保留已有内容。18 个 Matugen 模板在临时目录实际渲染，GTK 和 Fuzzel 的引用可解析。验证 `python3 tests/config/theme.py`。

~~[x] P11-9 修复通知复制并补齐输入法和门户依赖~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。通知为空、ID 过期或服务不可用时保留剪贴板，多行正文保留末尾换行。核对 Rime 输入方案与 Access、Notification、Secret、FileChooser 四个接口的提供者。验证 `tests/mako/copy.sh`。

~~[x] P11-10 复核部署全流程并接入组件回归~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。全新用户目录与旧式折叠目录均通过预演、部署、重复部署和撤链。个人设置保留。使用手册与 CI 同步列出验证入口。`tests/stow/integration.sh`、actionlint 和 Gitleaks 扫描通过。

### 版本与实机验收

验证环境为 Niri 26.04、Waybar 0.16.0、Neovim 0.12.6、Fish 4.9.3、Mako 1.11.0、Matugen 4.2.0、Fuzzel 1.15.0、systemd 262.2 和 Stow 2.4.1。按本机已有的 pacman 同步库查询，这九个包均无待更新项。

P9-16 的旧背光授权需要管理员核实。P9-18 的录屏、休眠唤醒和实际图形会话恢复需在可中断的桌面上验收。壁纸测试使用模拟下载和显示服务，模板渲染关闭应用重载钩子。

服务启动条件、合成器会话标识和包查询退出码按上游定义验证。[systemd 单元条件](https://www.freedesktop.org/software/systemd/man/latest/systemd.unit.html#ConditionFileIsExecutable=) · [Niri IPC](https://github.com/niri-wm/niri/blob/main/docs/wiki/IPC.md) · [Arch checkupdates](https://man.archlinux.org/man/checkupdates.8) · [paru 查询实现](https://github.com/Morganamilo/paru/blob/master/src/query.rs)

Shell 路径、插件启动和桌面门户使用各自的原生配置。[Fish 路径顺序](https://fishshell.com/docs/current/cmds/fish_add_path.html) · [lazy.nvim 安装](https://lazy.folke.io/installation) · [门户选择规则](https://flatpak.github.io/xdg-desktop-portal/docs/portals.conf.html) · [Fuzzel 配置](https://man.archlinux.org/man/fuzzel.ini.5.en)

### 分批提交清单

| 提交 | 提交标题 | 文件 | 验证 |
|---|---|---|---|
| `d0f2e18` | docs(repo): 明确分批提交和暂存规范 | `AGENTS.md` | git diff --check |
| `824dd40` | feat(mime): 登记 Codex 协议的默认处理程序 | `home/.config/mimeapps.list` | INI 解析、xdg-mime query default |
| `3eab21f` | docs(maintenance): 归档 Chrome 原生会话配置核验（P8-2） | `MAINTENANCE_PLAN.md` | desktop-file-validate、TOML 解析 |
| `d20841d` | feat(wallpaper): 记录图库指纹与原图历史（P10-1） | `home/.config/scripts/wallpaper-dedup.py` | Python 编译、图库与原图历史夹具 |
| `4b49f71` | fix(wallpaper): 在应用前过滤重复下载（P10-1） | `home/.config/scripts/random-anime-wallpaper.sh` | bash -n、ShellCheck、隔离下载与应用失败重试 |
| `139881d` | feat(wallpaper): 扩充高清横屏图源（P10-2） | `home/.config/scripts/random-anime-wallpaper.sh` | 图源 JSON 筛选与端到端替身 |
| `ece5c92` | docs(maintenance): 归档壁纸去重与图源验证（P10-2） | `MAINTENANCE_PLAN.md` | P10 测试记录 |
| `83b583e` | fix(systemd): 缺少本地仓库脚本时跳过定时检查（P9-17） | `HOW.md`、`home/.config/systemd/user/aur-local-check.service`、`tests/config/check-units.sh` | tests/config/check-units.sh |
| `d89ad69` | fix(niri): 限定会话恢复和退出的进程用户（P11-2） | `home/.config/niri/scripts/nirinit-flush.sh`、`home/.config/niri/scripts/nirinit-restore.sh`、`tests/niri/session.sh` | tests/niri/session.sh |
| `96689d4` | fix(nirinit): 补全 VS Code 窗口的启动命令（P11-3） | `home/.config/nirinit/config.toml` | 本机 Desktop Entry、TOML 解析 |
| `8d072e3` | fix(packages): 补齐独立 Niri 配置的会话和更新依赖（P11-4） | `packages/niri.txt` | bootstrap.sh 三种 profile 预演 |
| `1200116` | fix(niri): 按会话冻结布局并防止重复启动（P11-1） | `HOW.md`、`home/.config/niri/scripts/nirinit-restore.sh`、`home/.config/niri/scripts/nirinit-start.sh`、`tests/niri/session.sh` | tests/niri/session.sh |
| `08c1725` | fix(waybar): 更新查询失败时保留缓存并重试（P11-5） | `home/.config/waybar/scripts/check-updates.sh`、`tests/waybar/updates.py` | python3 tests/waybar/updates.py |
| `0499391` | ci(desktop): 加入会话恢复和更新缓存回归检查（P11-10） | `.github/workflows/lint.yml`、`HOW.md` | 工作流解析、两项桌面回归 |
| `1ba4245` | fix(fish): 按 XDG 数据目录加载生成的补全（P11-6） | `home/.config/fish/conf.d/00-env.fish`、`tests/fish/startup.sh` | tests/fish/startup.sh |
| `80d4d97` | fix(nvim): 首次离线启动时结束插件等待（P11-7） | `home/.config/nvim/README.md`、`home/.config/nvim/lua/config/lazy.lua`、`tests/nvim/startup.sh` | tests/nvim/startup.sh |
| `91917a9` | fix(fish): 对齐登录环境的命令搜索顺序（P11-6） | `home/.config/fish/conf.d/10-paths.fish`、`tests/fish/startup.sh` | tests/fish/startup.sh |
| `e54959d` | fix(stow): 首次部署时补齐必需的桌面配色文件（P11-8） | `HOW.md`、`setup.sh`、`tests/stow/integration.sh` | tests/stow/integration.sh、fuzzel --check-config |
| `47d234b` | fix(packages): 安装 Niri 使用的门户后端（P11-9） | `packages/niri.txt` | 门户接口及软件包归属 |
| `a2184f2` | fix(packages): 为默认输入方案安装 Rime（P11-9） | `packages/niri.txt` | fcitx5 配置及软件包归属 |
| `4eabdc8` | fix(mako): 通知正文缺失时保留剪贴板（P11-9） | `home/.config/mako/copy-notification.sh`、`tests/mako/copy.sh` | tests/mako/copy.sh |
| `1ef8d6d` | test(matugen): 校验默认配色和模板渲染（P11-8） | `tests/config/theme.py` | python3 tests/config/theme.py |
| `56650fb` | ci(desktop): 核验 Shell、编辑器和主题入口（P11-10） | `.github/workflows/lint.yml`、`HOW.md` | 工作流解析、Fish、Neovim、Mako 和模板回归 |
| 本表所在提交 | docs(maintenance): 登记组件检查结果与提交清单（P11-10） | `MAINTENANCE_PLAN.md` | 提交路径与 Git 逐批核对 |

## P9 维护审查（2026-11-21）

审查基线为 `907d9e7`，共 368 个跟踪文件。范围覆盖 5 个根管理脚本、5 个软件包 profile、Shell 入口、Niri 桌面、用户服务、主题生成和文档。

**BREAKING CHANGE** — `bootstrap.sh` 默认安装 `core`。原整机恢复命令改为 `./bootstrap.sh --snapshot`。需要叠加 profile 时同时传入 `--snapshot --profile 名称`。

~~[x] P9-1 部署改用文件级链接，预演实际检查 Stow 冲突，VS Code 仅修复指向旧源的断链~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 setup.sh、home/.stow-local-ignore、tests/stow/integration.sh。验证 tests/stow/integration.sh。

~~[x] P9-2 撤链失败立即停止，删除仓库前检查仓库根目录及旧链接~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 uninstall.sh、tests/stow/integration.sh。验证 模拟撤链失败、保留仓库、修复后重试。

~~[x] P9-3 默认安装 core，显式选择快照，独立 profile 可在缺少快照时使用，desktop 声明 fnm~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 bootstrap.sh、packages/desktop.txt、tests/packages/bootstrap.sh。验证 默认 5 包、组合去重、缺失清单及 helper 失败。

~~[x] P9-4 按 shebang 和 Shell 入口分派校验，补查 Waybar 分隔符及用户单元的实际入口~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 lint.yml、tests/config/ 下列三份检查脚本。验证 脚本语法、ShellCheck、TOML/JSONC、17 个单元、Niri 与 desktop 条目。

~~[x] P9-5 README 保留首次部署和选包入口，迁移、回滚、定时提交各归入对应手册~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 README.md、HOW.md、autocommit.md。验证 文档内相对链接、标题锚点、预演命令。

~~[x] P9-6 在部署前拒绝空名称、未知或静态单元，启用失败返回非零~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 setup.sh、tests/stow/integration.sh。验证 模拟 systemctl、非法参数、显式 timer。

~~[x] P9-7 按下表审查部署、Shell、桌面、主题、依赖和版本控制，登记需现场验证的项目~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 MAINTENANCE_PLAN.md。验证 组件检查表及独立副本回归。

~~[x] P9-8 移除再次出现的 Git 全局属主信任通配符~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 home/.gitconfig。验证 git config --file 与隔离 Git 回归检查。

~~[x] P9-9 以 Bash 进程标识防止重复初始化，子终端能加载自己的别名~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 home/.config/bash/bashrc、tests/bash/startup.sh。验证 tests/bash/startup.sh。

~~[x] P9-10 读取和发布失败保留旧快照，正确表示零外部包，保护已有兼容文件~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 update-pkglist.sh、tests/packages/snapshot.sh。验证 两次查询及第二次替换失败、空清单、真实数据库只读比对。

~~[x] P9-11 已有人工暂存时跳过整轮，按路径记录配置变动，干净工作区可显式同步已有提交~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 auto-commit.sh、tests/git/auto-commit.sh。验证 临时 Git 索引、特殊文件名、删除、远程命令替身。

~~[x] P9-12 首次克隆 Zinit 失败后继续基础 Shell 初始化~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 home/.config/zsh/plugins.zsh、tests/zsh/offline.sh。验证 隔离 HOME 和伪终端，无网络时 dot 函数可用。

~~[x] P9-13 按 Niri 实际调用的 Cargo 二进制检查依赖和安装 nirinit~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 bootstrap.sh、home/.config/scripts/dot-doctor.sh。验证 本机 doctor、niri profile 预演。

~~[x] P9-14 移除背光脚本的免密 sudo 安装示例，设备权限不足时提示检查设备~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 home/.config/niri/scripts/kbd-backlight-color.sh。验证 fish --no-config -n，系统规则复查见 P9-16。

~~[x] P9-15 保留本机 MIME 关联，仅为新机提供种子，旧仓库文件链接转为本地副本~~ — Agent: Codex Desktop / audit-1121，日期: 2026-11-21。修改 setup.sh、home/.stow-local-ignore、tests/stow/integration.sh、HOW.md。验证 新机、普通文件、外部链接和旧链接通过，本机部署预演通过。

### 组件检查

| 范围 | 结果与验证边界 | 设计参考 |
|---|---|---|
| 部署与卸载 | 空 HOME、已有普通文件、外部链接、旧式折叠、重复部署、失败后重试均在隔离目录验证。本机仅预演。 | [GNU Stow](https://www.gnu.org/software/stow/manual/stow.html) · [chezmoi 的预览与应用流程](https://www.chezmoi.io/quick-start/) |
| 软件包 | core 5 个。快照预演得 188 个仓库包和 30 个外部包。另用本地 pacman 数据验证快照分类与 `-Qqen/-Qqem` 一致。 | [pacman(8)](https://man.archlinux.org/man/pacman.8.en) · [Arch 系统维护](https://wiki.archlinux.org/title/System_maintenance) |
| Shell | Bash 子进程与重复加载、Zsh 离线首次启动通过，隔离 Fish 会话可加载 dot 和 mkcd。完整插件性能基准依赖机器环境。 | [Bash 执行环境](https://www.gnu.org/software/bash/manual/html_node/Command-Execution-Environment.html) |
| 桌面与编辑器 | Niri 配置通过，缺席的配色为可选 include。3 个 Desktop Entry、10 个 Neovim Lua 文件、3 个 Neovim JSON 文件通过静态检查。 | [Niri 配置说明](https://niri-wm.github.io/niri/Configuration:-Introduction.html) · [MIME 关联规范](https://specifications.freedesktop.org/mime-apps/latest/file.html) |
| 主题与服务 | 18 个启用的 Matugen 模板均能定位输入。17 个用户单元与清单一致。校验复用真实仓库脚本，两个仓库外程序使用占位路径。 | [systemd.unit](https://www.freedesktop.org/software/systemd/man/latest/systemd.unit.html) · [systemd-analyze](https://www.freedesktop.org/software/systemd/man/latest/systemd-analyze.html) |
| 版本控制与文档 | 隔离仓库验证人工暂存区和显式同步。对审查基线运行 Gitleaks 历史扫描，发现 0 项。README 和操作手册的相对链接、锚点均可解析。 | [Git 配置](https://git-scm.com/docs/git-config) · [GitHub README 指南](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes) |

### 本轮分批提交清单

同一路径跨批时按对应功能暂存。共享维护计划仅包含本轮记录。

| # | 文件 | 提交信息 | 验证 |
|---|---|---|---|
| 1 | `home/.gitconfig` | `fix(git): 恢复仓库属主检查（P9-8）` | git config 定向检查 |
| 2 | `home/.config/bash/bashrc`、`tests/bash/startup.sh` | `fix(bash): 恢复子终端的交互配置（P9-9）` | tests/bash/startup.sh |
| 3 | `home/.config/zsh/plugins.zsh`、`tests/zsh/offline.sh` | `fix(zsh): 离线启动时跳过未安装的插件（P9-12）` | tests/zsh/offline.sh |
| 4 | `bootstrap.sh`、`tests/packages/bootstrap.sh` | `feat(bootstrap): 默认使用 core 软件包配置（P9-3）` | tests/packages/bootstrap.sh |
| 5 | `packages/desktop.txt` | `fix(packages): 为桌面 profile 声明 fnm 依赖（P9-3）` | bootstrap.sh --dry-run --profile desktop |
| 6 | `update-pkglist.sh`、`tests/packages/snapshot.sh` | `fix(packages): 保留查询失败前的软件包快照（P9-10）` | tests/packages/snapshot.sh |
| 7 | `auto-commit.sh`、`tests/git/auto-commit.sh` | `fix(autocommit): 按暂存状态选择提交与同步操作（P9-11）` | tests/git/auto-commit.sh |
| 8 | `setup.sh` | `fix(setup): 在部署前校验待启用的用户单元（P9-6）` | 静态单元及空选项预演 |
| 9 | `uninstall.sh` | `fix(uninstall): 撤链失败时保留配置仓库（P9-2）` | 卸载失败及重试测试 |
| 10 | `setup.sh`、`home/.stow-local-ignore`、`tests/stow/integration.sh` | `fix(stow): 按文件预演和部署用户配置（P9-1）` | tests/stow/integration.sh |
| 11 | `setup.sh`、`home/.stow-local-ignore`、`tests/stow/integration.sh` | `fix(stow): 将默认打开方式保存为本地副本（P9-15）` | tests/stow/integration.sh |
| 12 | `bootstrap.sh`、`home/.config/scripts/dot-doctor.sh` | `fix(doctor): 按会话入口定位 Cargo 工具（P9-13）` | dot-doctor.sh、niri profile 预演 |
| 13 | `home/.config/niri/scripts/kbd-backlight-color.sh` | `fix(niri): 移除背光脚本的免密 sudo 配置示例（P9-14）` | fish --no-config -n |
| 14 | `.github/workflows/lint.yml`、`tests/config/check-scripts.sh`、`tests/config/check-units.sh`、`tests/config/check_toml_jsonc.py` | `ci(repo): 校验实际加载的脚本和桌面配置（P9-4）` | 脚本、JSONC/TOML、systemd、Niri、desktop-file-validate |
| 15 | `README.md`、`HOW.md`、`autocommit.md` | `docs(repo): 按部署和维护任务整理使用手册（P9-5）` | 相对链接、锚点与命令核对 |
| 16 | `MAINTENANCE_PLAN.md` | `docs(maintenance): 登记维护审查结果和后续任务（P9-7）` | git diff --cached --check |

## 当前 P0 任务

### P0-1：修复 CI 扫描范围

~~[x] 修复 `.github/workflows/lint.yml` 中 `find . -maxdepth 1 ...` 导致只扫描仓库根目录的问题。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: 本地执行等价的多语言扫描通过
~~[x] Bash 脚本执行 `bash -n` 和 `shellcheck`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `shellcheck -S error`
~~[x] Fish 脚本执行 `fish -n`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `find home -name '*.fish' ... fish -n`
~~[x] Zsh 脚本执行 `zsh -n`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `find home tests -name '*.zsh' ... zsh -n`
~~[x] Python 脚本执行 `python3 -m py_compile`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `python3 -m py_compile home/.config/niri/scripts/niri-quick-switch-fuzzel.py`
~~[x] CI 应明确处理“扩展名为 `.sh` 但 shebang 是 Fish”的文件。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: shebang 分派检查

验收：CI 能检查 `home/.config/niri/scripts/`、`home/.config/scripts/`、`home/.config/waybar/scripts/`，而不是只有仓库根目录脚本。

### P0-2：修复截图菜单脚本语法

~~[x] 修复 `home/.config/waybar/scripts/power-screenshot.sh` 末尾缺失的 `done`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash -n home/.config/waybar/scripts/power-screenshot.sh`
~~[x] 删除错误的 `doney`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash -n home/.config/waybar/scripts/power-screenshot.sh`
~~[x] 验证：`bash -n home/.config/waybar/scripts/power-screenshot.sh`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；结果: 通过

### P0-3：修复安全卸载逻辑

~~[x] 修改 `uninstall.sh`：默认 `stow -D` 后保留 `~/dotfiles`，不要删除配置真实内容。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash uninstall.sh --dry-run`
~~[x] 增加显式 `--remove-repo` 选项，用户确认后才删除仓库。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash uninstall.sh --help`
~~[x] 删除仓库前提供明确的二次确认。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash -n uninstall.sh`、交互逻辑审查
~~[x] 统一停止/禁用仓库管理的所有 user units，而不仅是 `dotfiles-autocommit`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash uninstall.sh --dry-run`
~~[x] 同步修正 `README.md`、`HOW.md` 中的卸载说明。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `git diff --check`

验收：默认卸载后，配置内容仍可从仓库恢复；`--dry-run` 的输出与真实行为一致。

### P0-4：修复录屏 Waybar 入口

~~[x] 处理 `home/.config/waybar/modules.jsonc` 中不存在的 `shorin-screenrec-menu` 命令。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: 配置入口已指向仓库脚本
~~[x] 统一使用 `~/.config/waybar/scripts/screenrec toggle/stop`，或提供并纳入仓库的 wrapper。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `git diff -- home/.config/waybar/modules.jsonc`
- `[>]` 验证 `status-json`、`toggle`、`stop` 三个入口；当前环境未进行真实 Wayland 录屏测试。

### P0-5：移除 Wayland socket 硬编码

~~[x] 修改 `home/.config/systemd/user/awww-overview-daemon.service`，不要硬编码 `wayland-1`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `systemd-analyze verify`
~~[x] 使用 session 导入的 `WAYLAND_DISPLAY`，并等待图形会话就绪。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash -n`、`shellcheck -S error`、wrapper 选择当前 socket
- `[>]` 在不同 `wayland-0`/`wayland-1` 环境下验证服务启动；当前机器已有 awww overview daemon，实际启动测试命中“instance already running”。

### P0-6：整理 fnm 初始化

~~[x] 删除重复的 fnm 初始化，统一由 mise 负责 Node 版本。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: Fish/Zsh 语法检查、Zsh smoke tests
~~[x] 决定 Zsh 使用 `mise`，不再同时使用 fnm/mise/手写 PATH。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `home/.config/zsh/integrations.zsh`、`home/.config/fish/conf.d/50-tools.fish`
~~[x] 移除 `/home/mio` 和具体 Node 版本号等机器私有硬编码。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `rg -n -i 'fnm|node-versions' home`
~~[x] 审查并删除当前未跟踪文件 `home/.config/fish/conf.d/fnm.fish`。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；结果: 采用 mise 方案，不保留 fnm 文件
> 2026-09-05 补记（ZCode CLI / zcode-20260905）：P0-6 当时只完成了 zsh 侧收敛，fish 侧 50-tools.fish 仍 mise+fnm 并存（任务记录与实况不一致的来源）。负责人已改拍板为「统一 fnm、mise 移出初始化」，由 P3-13 完成闭环。

### P0-7：剪贴板 TUI 快捷键显示和交互修复

~~[x] 修复四项问题 + 两个行为调整：(1) 星标与内容间距过大 — `--tabstop=1`；(2) 快捷键显示不全 — 双行 header + `^` 符号；(3) Enter 后窗口卡住空白 — `wl-copy 2>/dev/null` 防止 daemon 持有 PTY；(4) Ctrl-F 粘贴功能（已在 header 中宣传但未实现）；(5) 星标条目置顶 — `build_menu` 两遍扫描，先输出星标再输出普通；(6) 星标删除需确认，普通直接删 — `Ctrl+X` 检查 `is_pinned`。注意：`--no-clear` 尝试修复 Enter 后空白但导致箭头键/Esc 无法使用，已回退。 — Agent: ZCode / zcode-agent, 日期: 2026-08-20；验证: `bash -n`、`shellcheck -S error`、kitty 窗口关闭测试~~

> 注：P0-7 条目原误置于 P2-6 与 P2-7 之间，2026-09-17 由 P5-4 归位至 P0 区（内容未改动）。

## P1 任务：可靠性和可迁移性

### P1-1：自动提交安全性

~~[x] 为 `auto-commit.sh` 增加 `flock`，防止 timer 与手动执行并发。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: 临时仓库执行
~~[x] 使用 exit code 判断 `pull`/`push` 成功，不要依赖 Git 输出文本 grep。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `shellcheck -S error auto-commit.sh`
~~[x] 改进包含空格、rename 的路径处理。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: 临时仓库测试包含空格路径
~~[x] 明确自动提交范围，自动处理 `home/` 配置源和根目录 `*.sh`，排除生成文件与文档。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: 临时仓库范围测试
~~[x] 默认关闭自动 push，改为显式 `auto-commit.sh --push`。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: 临时仓库确认默认无远程操作
~~[x] 为自动提交增加 GitHub Actions Gitleaks secret scanning。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: workflow 结构检查，CI 运行待 GitHub 验证

### P1-2：生成文件和 Git 忽略策略

~~[x] Fish 工具补全改为运行时生成；手写补全源文件继续入库。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `fish -n`、runtime completion generation、Fish completion path
~~[x] 处理 `fish_variables`、Matugen 生成的 `colors.*`、generated 配置等文件。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `.gitignore` 检查
~~[x] 验证 `git check-ignore` 与文档声明一致。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `git check-ignore -v`
~~[x] 避免动态主题每次变化都污染 Git 历史。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: Matugen/VS Code injector 静态和临时 HOME 测试

### P1-3：Bash XDG 入口

~~[x] 确保普通 Bash 会读取 `~/.config/bash/bashrc` 和 `bash_logout`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: Bash wrapper 和配置语法检查
~~[x] 增加 `home/.bashrc`、`home/.bash_logout`、`home/.bash_profile` wrapper。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash -n`
~~[x] 增加 Bash 配置重复 source 防护。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `DOTFILES_BASHRC_LOADED` guard
- `[ ]` 在未配置系统级 trampoline 的 Arch 环境验证。

### P1-4：硬件和主机差异

- `[?]` 用户选择 P1-4-D：暂时只维护当前机器，暂不进行 host overlay 抽象。
- `[ ]` 将 Niri 显示器、GPU、键盘背光、Wayland 环境等机器专属内容拆成 host overlay。
- `[ ]` 检查 `output.kdl`、sudoers 注释、测试脚本中的用户名和绝对路径。
- `[ ]` 为 laptop/desktop/NVIDIA 等场景建立独立配置或包 profile。

### P1-5：锁屏和休眠竞态

~~[x] 审查并区分 `lock-screen.sh` 的异步启动与等待启动行为。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `--help`、静态检查
~~[x] 让 `swayidle before-sleep` 和熄屏流程等待 hyprlock 建立。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `swayidle.sh` 命令审查
~~[x] 增加防止多个 hyprlock 实例竞态的 `flock`。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `shellcheck -S error`
~~[x] 加强锁屏就绪检查、动态颜色回退、等待模式竞态处理，并让所有锁屏入口等待 Hyprlock 建立。~~ — Agent: pi / secure-niri, 日期: 2026-08-20；验证: `bash -n`、`shellcheck -S error`、`niri validate`

### P1-6：Git 安全配置

~~[x] 审查 `home/.gitconfig` 中的 `safe.directory = *`。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；结果: 确认不需要全局信任
~~[x] 删除 `safe.directory = *`，恢复 Git 默认 ownership 安全检查。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `git status`、`git diff --check`
~~[x] 增加 gitleaks secret scanning CI。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `.github/workflows/lint.yml` 结构检查，实际扫描待 GitHub 运行

## P2 任务：依赖和长期维护

### P2-1：剪贴板 / 主题 / 组件集成修复（2026-08-20 批次）

~~[x] 将剪贴板历史改为显式 opt-in，移除固定的 clipsync-git 依赖，并增加安全的启动/重启 wrapper。~~ — Agent: pi / secure-niri, 日期: 2026-08-20；验证: `bash -n`、默认关闭运行测试、Waybar 配置检查
~~[x] 修复 GTK tooltip 拼写、VS Code 包 provide 误判、随机壁纸并发竞态和 dot-doctor 的 Niri service 误报。~~ — Agent: pi / secure-niri, 日期: 2026-08-20；验证: `shellcheck -S error`、`dot-doctor.sh`、Matugen injector smoke test
~~[x] 将 nirius 纳入 Niri profile，并让 bootstrap 在缺少时安装 `nirinit` cargo 工具。~~ — Agent: pi / secure-niri, 日期: 2026-08-20；验证: `bash -n bootstrap.sh`、`bootstrap.sh --dry-run --profile niri`
~~[x] 增加不影响 KDE/Qt 的 GTK 定时主题服务，并用 Breeze/Breeze-Dark 做已安装主题的稳定方案。~~ — Agent: pi / theme-clipboard, 日期: 2026-08-20；验证: service/timer verify、07/18 时段模拟、GSettings 检查
~~[x] 增加支持置顶、删除确认和清空确认的 cliphist 自定义 TUI，固定状态只保存 cliphist ID。~~ — Agent: pi / theme-clipboard, 日期: 2026-08-20；验证: `bash -n`、`shellcheck -S error`、临时 cliphist 数据库删除测试
~~[x] 启用 Matugen Fcitx5 主题，并让 Fcitx5 ClassicUI 使用独立的 Matugen-Light/Matugen-Dark 主题。~~ — Agent: pi / theme-clipboard, 日期: 2026-08-20；验证: `matugen-update.sh -f`、`fcitx5-remote -r`、主题文件检查
~~[x] 采用 GTK 文件夹图标方案 B：继续生成 Matugen 图标，但不自动修改全局 icon-theme 或 Flatpak override。~~ — Agent: pi / theme-clipboard, 日期: 2026-08-20；验证: Matugen smoke test、GSettings icon-theme 保持 Breeze

~~[x] 增加 `home/.config/scripts/dot-doctor.sh` 健康检查。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `dot-doctor.sh`，0 errors
~~[x] 检查 `cliphist`、`wl-paste`、`ddcutil`、`pactl`、`waypaper`、`wl-screenrec` 等命令。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: doctor optional dependency section
~~[x] 检查 `clipsync-git`、`niri-sidebar`、`nirinit`、`niriusd` 等组件。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: command/service checks
~~[x] 对可选功能使用清晰的依赖提示，而不是启动后静默失败。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: doctor warnings，当前提示 clipsync-git 缺失

### P2-2：包清单拆分

~~[x] 保留 `packages/pkglist.generated.txt` 和 `packages/foreign-pkglist.generated.txt` 作为当前机器快照。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: bootstrap dry-run
~~[x] 增加 core、Niri、desktop、laptop、NVIDIA、AUR 手工 profile。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `bootstrap.sh --dry-run --profile core,niri`
~~[x] 让 bootstrap 默认安装 generated lists，并用 `--profile` 显式增加手工 profile。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `bash -n`、ShellCheck、dry-run
~~[x] 生成包列表时排序、去重，并保留手工声明与自动生成结果的边界。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: `collect_packages` 去重逻辑
~~[x] 增加 `--aur-helper auto|paru|yay`，支持显式选择 helper；默认 paru 优先、yay fallback。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `bootstrap.sh --dry-run --aur-helper paru`

### P2-3：Systemd 生命周期

~~[x] 为仓库管理的 user units 建立统一清单 `systemd-user-units.txt`。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: setup/uninstall 读取同一清单
~~[x] setup、uninstall 共用这份清单；doctor 检查清单中的关键 unit。~~ — Agent: pi / audit-fix, 日期: 2026-08-19；验证: dry-run、doctor
~~[x] 按服务类型绑定图形会话：random wallpaper、awww overview、swayidle 跟随 `graphical-session.target`；dotfiles autocommit 保持独立。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: systemd unit 检查
~~[x] setup 默认不启用 units，使用 `--enable-units` 或 `--enable-units=...` 显式启用。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `setup.sh --dry-run`

### P2-4：验证矩阵

~~[x] 增加 shell、JSON/JSONC、KDL、systemd unit、Python 的静态检查。~~ — Codex Desktop / audit-1121，2026-11-21。P9-4，共用本地与 CI 入口。
~~[x] 增加 Stow 部署的临时 HOME 集成测试。~~ — Agent: user + pi / audit-fix, 日期: 2026-08-19；验证: `tests/stow/integration.sh`
~~[x] 增加 setup/uninstall 的 dry-run 测试。~~ — Codex Desktop / audit-1121，2026-11-21。P9-1、P9-2，临时 HOME 通过。
- `[ ]` 增加没有 Wayland、没有可选依赖时的降级测试。

### P2-5：壁纸脚本模块化重构

~~[x] 拆分 `random-anime-wallpaper.sh` 公共逻辑为 `wallpaper-lib.sh`（锁/通知/waypaper 同步/post-command），`random-api-wallpaper.sh` 同步复用；超分判断改为对比显示器实际分辨率（`niri msg -j outputs`，fallback 2200，90% 余量）；下载壁纸经 ImageMagick 统一转 JPG（quality 93 + auto-orient）。 — Owner: TraeCode / trae-glm, 日期: 2026-08-28；验证: `bash -n`、`shellcheck -S error`、lib 冒烟测试（flock 互斥、waypaper 读写含 `&` 转义、PNG→JPEG 转换）、niri jq 表达式实测 2560；修复初版 jq 表达式顶层结构错误~~

~~[x] 壁纸源池巡检：实测 11 个既有源全部存活；新增 zhuqiy / horosama / 98qy 三个实测可用的二次元壁纸源（moelm、btstu、seovx、vvhan、yimian、oick 等候选实测不可用已排除）。 — Owner: TraeCode / trae-glm, 日期: 2026-08-28；验证: curl 实测各源返回有效图片（≥20KB image/*）、`bash -n`、`shellcheck -S error`~~

~~[x] 修复 overview 模糊背景与当前壁纸不一致：timer 路径（random-api-wallpaper.service, Type=oneshot）中 nohup 异步拉起的 post-command 子进程被 KillMode=control-group 连坐杀死，请求文件不更新导致 matugen/模糊背景停留在旧壁纸（timer 历史选图全部无模糊缓存佐证）；wallpaper-lib.sh 的 wallpaper_run_post_command 改为同步前台调用（post 脚本仅写请求文件，重活在常驻 wallpaper-theme.service，同步代价毫秒级）。 — Owner: TraeCode / trae-glm, 日期: 2026-08-28；验证: 请求文件更新为当前壁纸、colors.kdl 与当前壁纸模糊缓存生成、`bash -n`、`shellcheck -S error`~~

~~[x] 壁纸脚本性能优化：(1) 下载脚本去重改增量哈希缓存 `.wall_hashes`（size:mtime 签名，变更自愈，消除随图库增长的每次全库 sha256 扫描）；(2) 下载/本地随机两脚本统一 `wallpaper-switch` 锁，消除并发互踩 waypaper 记录与壁纸文件的竞态；(3) realesrgan 超分改 `-f jpg` 直出（失败自动回退 PNG+转码）；(4) 合并重复 identify 调用（validate_geometry 一次取宽高回填全局，matugen-update 同样合并）；(5) 自动切换优先直调 awww img + waypaper 记录同步，失败回退 waypaper --no-post-command，单次切换 0.71s→0.25s；(6) 清理循环改 sed -z + xargs -0，blur 脚本 awww query 单次调用 + 纯 bash 解析。 — Owner: Lingma / qoder-agent, 日期: 2026-09-02；验证: `bash -n`、`shellcheck -S error`、端到端真实下载（直出 JPG 超分生效、缓存登记 130 条）、哈希缓存增量冒烟（首轮建档/变更重算/重复识别）、清理管道特殊文件名测试、awww query 新旧解析等价测试、CodeReview 无阻塞问题（建议项已修复）~~

### P2-6：niri/scripts 与 scripts 目录脚本健康度修复（性能/健壮性/头部注释）

~~[x] 脚本健康度修复：(1) hyprlock-music 每 2 秒 N+1 个 playerctl 子进程合并为单次 --ignore-player 调用（保持只认 Playing 语义）；(2) screenshot 等待超时 10s→60s 并改为防挂死兜底、保存路径加文件存在性校验、旧版分支补超时、补头部注释；(3) auto-update-cache 补 close_write/moved_to 事件（编辑器原子保存与 sed -i 均为 rename）+ flock 多实例锁 + 通知失败不再杀链；(4) toggle-touchpad 加状态检测函数与 sed 前后校验（失败如实报错）、正则容忍 // 后任意空格、消除行尾注释重复累积；(5) swayidle 头部 15/25 分钟过期数值修正为实际 10/20；(6) 删除 niri_auto_blur_bg.sh 死链接（现役脚本符号链接，零调用方）；(7) matugen-select-type 补中文头部+状态文件原子写+共享写锁+fuzzel 失败与取消区分；(8) random-api-wallpaper 补头部；(9) waybar-reload-colors 加 flock 防 4 处调用方并发写；(10) gtk-theme-by-time writable 检查实效化+幂等写入+仅变更时重启 fcitx5；(11) nirinit-restore 补二进制检查/探活防假成功、pkill 后等真正退出；(12) toggle-overview-blur 删冗余 sleep 1+结果校验；(13) fcitx5-session-theme 仅变更时重启+tmp 清理 trap+XDG 路径一致。 — Owner: Lingma / qoder-agent, 日期: 2026-09-02；验证: `bash -n`、`shellcheck -S error`、hyprlock-music 实测、toggle-touchpad 往返冒烟（完全还原）、锁互斥冒烟、waybar/fcitx5/gtk 幂等冒烟、CodeReview~~

~~[x] 修复超分直出 JPG 引入的重复壁纸回归：realesrgan 直出 jpg 成功（及 PNG 转码失败退回 PNG）时未删除原始下载文件，库内同时留下原图与 2x 超分版两张内容相同照片（实测 3 对，均为 2026-09-02 优化后产生）；修复为超分产物替代原图时删除原图，并清理现存重复对（保留高分辨率超分版）。 — Owner: Lingma / qoder-agent, 日期: 2026-09-02；验证: `bash -n`、`shellcheck -S error`、库内成对检查归零、awww/哈希缓存一致性不受影响~~

~~[x] 壁纸脚本统一日志：wallpaper-lib.sh 新增 `wallpaper_log` / `wallpaper_log_init`（日志 `~/.local/state/wallpaper/wallpaper.log`，超 4000 行轮转保留最近 2000 行，写失败静默不影响主流程）；random-anime-wallpaper.sh 记录运行参数、逐源尝试与具体失败原因（curl 退出码 / JPG 归一化失败 / 无效图片 / 几何不符 / 重复哈希，校验链重构为 `check_download_result` 供主循环与保底源复用）、下载成功摘要（源 / 文件 / 尺寸 / 大小 / sha256 / 最终 URL）、超分决策与结果（原图尺寸 → 2x 产物文件名）、应用成功/失败、清理数量；random-api-wallpaper.sh 记录选择与应用结果（awww / waypaper 回退）与错误分支。 — Owner: TraeCode / trae-glm, 日期: 2026-09-10；验证: `bash -n`、`shellcheck -S error`、假 HOME 沙箱端到端（horosama 1920x1080 → realesrgan 超分 3840x2160 → awww shim 应用，全链日志正确落盘）、未知源错误路径、本地随机切换冒烟（waypaper 记录同步不受影响）、4100 行轮转实测保留最近 2000 行~~

### P2-7：waybar 脚本健康度修复

~~[x] (1) power-screenshot 截图完成检测无限轮询改 90s 超时防孤儿；补头部注释；(2) cava.sh 锁失败改 30s 低频重试接管，binds.kdl Mod+F2/F4 连杀 cava.sh 包装（pkill 模式锚定运行时绝对路径+行尾防误杀编辑仓库同名文件的进程），消除孤儿锁致模块永久失效；(3) check-updates JSON 缓存 tmp+mv 原子写（waybar 锁外直读）、tooltip 转义补反斜杠（实测修正双重转义回归）、>50 条分支恢复 head 截断；(4) pacman hook pkill 收紧为 /home/mio 绝对路径+行尾（hook 以 root 运行不能用 $HOME）；(5) screenrec tick 引擎崩溃时二次确认后清理 PIDFILE 并归位 waybar 图标（含 start_rec 重写毫秒窗口防误删）、8 个配置读取改 load_user_config 按需加载（status-json 每秒刷新省 ~60% forks）；(6) screenshot.sh grim 失败时先落盘校验再写剪贴板，不再覆盖为空；(7) 删除零调用方死代码 old-longshot.sh（中键实际用 wl-longshot）。 — Owner: Lingma / qoder-agent, 日期: 2026-09-02；验证: `bash -n`、`shellcheck -S error`、`niri validate`、generate_json 函数级冒烟（80 条截断/特殊字符转义/JSON 合法）、screenrec status-json/is-active/help 实测、hook Exec sh 语法实测、CodeReview 5 项发现全部修复并复测~~

### P2-8：waybar 配置全面修复与重构

~~[x] 【注：divider 重命名已于同日应用户要求整体回滚——数字 class 规则此前虽被 GTK 丢弃，但用户已习惯该默认观感，规则生效反而改变显示效果；选择器同步回滚，仅保留死样式清理，见 revert 提交 769cf62】(1) divider 实例名数字后缀全部改 p 前缀（waybar 把实例名注册为 CSS class，GTK4 拒绝数字开头选择器——GTK4 实测旧版 19 个 parser error、修复后 0），config.jsonc 14 处引用与 style.css 17 处选择器三方同步，powerline 配色首次真正生效；(2) modules-right 接入 group/audio 音量滑块抽屉；(3) dead config 清理 8 个未引用模块定义 + 6 个未引用 divider + style.css 死样式（swaync/mako/settings/clock.date/datelogo 等）；(4) updates 中键 pkill 锚定运行时绝对路径+行尾（与 pacman hook 一致）；(5) battery format-icons 补齐官方 11 元素（修复 90-99% 显示满电图标）；(6) mpris tooltip 类型修正、applauncher || 链精简、旧用户名注释清理、niri-taskbar 样式保留备用并注明；(7) modules.jsonc 滚轮音量 wpctl 加 -l 1.0 限幅。 — Owner: Lingma / qoder-agent, 日期: 2026-09-02；验证: 三文件 JSONC 解析+引用一致性（36 引用无缺失、唯一未引用为有意保留的 mpris）、GTK4 CssProvider 加载（0 parser error）、waybar 实启动日志无相关错误、CodeReview 无阻塞问题~~

## P3 任务：历史遗留清理与缺失配置补全（2026-09-05 全库审查）

来源：2026-09-05 全方位审查（迁移考古 + 引用完整性 + 系统/仓库差距对比）。处理原则经仓库负责人确认：matugen 未安装软件的休眠模板全部保留（保持注释态，装软件后取消注释即可取色），只清理真正死代码。

~~[x] P3-1 修复 niri-sidebar 自启动路径~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: `home/.config/niri/config.kdl`（`~/.local/bin/` 硬编码 → PATH 解析）；验证: `niri validate` config is valid。注意：spawn-at-startup 需下次会话生效，本会话可按 `binds.kdl` 中的侧边栏快捷键手动拉起

~~[x] P3-2 修复 mimeapps.list 中 clash:// 协议指向不存在的 `clash-verge.desktop`~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: `home/.config/mimeapps.list`（[Added Associations] 与 [Default Applications] 两处均改为 `clash-verge-handler.desktop`，该 handler 显式声明两个 clash scheme 且为合法 desktop ID；`Clash Verge.desktop` 文件名带空格不是合法 ID）；验证: `xdg-mime query default x-scheme-handler/clash{,-verge}` 均返回 clash-verge-handler.desktop

~~[x] P3-3 清理 `.gitconfig` 的 `safe.directory = *` 与注释 gh-proxy 残留~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；验证: `git config --global --list` 无 safe.directory、解析正常

~~[x] P3-4 matugen 清理：删除 waybar post_hook 的 Win11Like 死代码、注释停用 swaylock-effects 模板块（模板文件保留）、为休眠模板块补充启用说明~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: `home/.config/matugen/config.toml`（post_hook 仅保留 waybar-reload-colors.sh；swaylock-effects 注释并注明「被 hyprlock 取代」；wlogout/qt5ct/qt6ct/color-scheme/niriswitcher 补「未安装：装 XXX 后取消注释启用」说明）；live 清理 `~/.config/waybar-niri-Win11Like/` 与 `~/.config/swaylock/config`；验证: tomllib 解析 OK、18 个活跃模板、swaylock-effects 不再生成

~~[x] P3-5 删除 vim 配置包~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: `git rm -r home/.config/vim`（11 文件，git 历史可找回）；live 清理 `~/.config/vim/`（含空目录残留）；验证: EDITOR 全链为 nvim（environment.d/10-shell.conf、zsh/env.zsh）、全仓库 grep 无 `.config/vim` 引用

~~[x] P3-6 卸载遗留包 cliphist-tui-git、swaylock-effects 并刷新包快照~~ — 2026-09-14 由 ZCode CLI / zcode-20260914 经 P4-4 复核闭环：两包实测均已卸载（`pacman -Q` 报"未找到"，卸载应已在早前完成），两份 generated 快照已刷新（原生 185 / AUR 30），不再需要任何 sudo 操作；验证: `pacman -Q cliphist-tui-git swaylock-effects`、`bootstrap.sh --dry-run`

~~[x] P3-7 清理仓库改名遗留的 live 悬空软链与全注释占位文件 im.conf~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: rm `~/.config/scripts/niri_auto_blur_bg.sh`、`~/.config/waybar/scripts/old-longshot.sh`（均确认悬空）；`git rm home/.config/environment.d/im.conf`；核实 `~/.local/bin/env` 为 uv 产物且被 `home/.config/bash/bashrc:35` source（保留）、`env.fish` 为 fish PATH 兜底（保留）；验证: `tests/stow/integration.sh` STOW_PASS

~~[x] P3-8 ghostty 配置 `config.ghostty` 改名为 `config` 使其生效~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: `git mv` + 文件头注释更正 + live 软链重建（`~/.config/ghostty/config` → 仓库）；验证: 软链可解析、全仓库无 `config.ghostty` 残留引用

~~[x] P3-9 入库游离配置：niri-clip.service + niri-clip/config.toml、aur-local-check.service/timer、xdg-desktop-portal/niri-portals.conf、xdg-terminals.list~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: 8 个文件从 live 复制入库并转 stow 软链（内容经 cmp 校验一致），`systemd-user-units.txt` 补登 3 个 unit，README 剪贴板章节由已废弃的 cliphist TUI 改写为 niri-clip；验证: `systemd-analyze verify` 通过、`systemctl --user daemon-reload` 后 niri-clip active/enabled、aur-local-check.timer enabled、TOML 解析 OK

~~[x] P3-10 入库 atuin 配置（config.toml + 主题）~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；验证: tomllib 解析 OK、无同步密钥类敏感字段、live 已转 stow 软链

~~[x] P3-11 增补 .gitignore 生成物规则~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；结果: 实证核验后零增补——候选生成物（starship.toml、kitty/current-theme.conf、zsh-abbr、wl-longshot 等）经 `readlink -f` 验证均为 live 独立文件而非 stow 软链路径，不会落入仓库工作树，现有黑名单已覆盖全部实际入库路径；工作区中的 `.zcode/` 忽略行系 ZCode 客户端会话开始时自行写入（非本 Agent 添加），予以保留

~~[x] P3-12 系统侧残留清理与游离配置收编（同日追加，仓库负责人逐项指定）~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: ① `home/.config/waypaper/config.ini` 入库并转 stow 软链，按负责人要求删除 5 个 `swww_transition_*` 字段（注意：waypaper 2.8 `config.py save()` 无条件写回全部 schema 字段，下次保存会原样写回，且换壁纸会持续改动此文件——已入库意味着这些变化会出现在 git diff/自动提交中）；② `home/.local/share/applications/clash-verge-handler.desktop` 入库并转软链（手写的 clash:// 协议处理器，此前换机即失，P3-2 的 mimeapps 修复依赖它）；③ 删除 `~/.config/Code - OSS/`（inject_vscode.sh 旧版 `pacman -Q code` 正则误匹配 visual-studio-code-bin 的化石，脚本现已用 grep -Fx 精确匹配）、`~/.config/bottom/`（bottom 已卸载）、仓库内 `.omo/` 会话垃圾（gitignored，删除后该工具运行仍会再生）；④ 更正 P3 审查中的两处误报：`~/.config/fcitx/dbus/*` 为运行中 fcitx5 的活跃运行时文件（勿删），`.omo` 实际仅 1 处 4 文件；验证: waypaper INI configparser 解析 0 个 swww 字段、两个软链 `readlink -f` 可解析、`xdg-mime query default x-scheme-handler/clash` 经新软链仍返回 handler、fcitx5 运行未受影响

~~[x] P3-13 双 shell 初始化统一 fnm、移出 mise~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；拍板: zsh/fish 并列主力（有意设计），Node 统一 fnm，mise 目前用不上；修改: `zsh/integrations.zsh`（删 mise 段）、`zsh/.zshrc` 头注释、`zsh/README.md` 4 处、`fish/conf.d/50-tools.fish`（init+预加载列表）、`fish/functions/fish-update-completions.fish`（映射表/managed_cmds/特殊处理块）、`fish/functions/fish-comp-doctor.fish`（2 列表，mise→zoxide）、`fish/README.md` 3 处；live 清理 `~/.cache/fish/init/mise.fish` 死缓存；mise 包本体保留不卸载。影响评估: mise installs 仅含 usage 组件、无语言工具链，fnm 有 Node v24.19.0；验证: `fish -n`/`zsh -n` 全部通过、`fish -c` 实测 conf.d 加载后 fnm 1.39.0/node v24.19.0 可用、全仓库 grep 无活跃 mise 引用（仅存历史记录注释）
~~[x] P3-14 P2-4 静态检查进 CI：systemd-analyze verify、TOML、JSONC、KDL（niri validate）~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: 新增 `tests/config/check_toml_jsonc.py`（本地/CI 共用，tomllib 动态发现 TOML 但排除 matugen 模板、JSONC 显式清单，字符串感知注释剥离）；`lint.yml` static-checks job 加 config 检查步骤（systemd verify + `is not executable` 预期噪音过滤，该过滤模式已在 systemd 257 上实证）+ 新增 `niri-kdl-validate` job（`container: archlinux/archlinux:base-devel` + pacman 装 niri，因官方 release 无预编译二进制）；验证: 本机 python 脚本 9 文件全过、CI 同代码 systemd 段 12 unit 全过、坏 unit 负例（未知键）被正确拦截、`niri validate` 本机通过（colors.kdl 缺失仅 WARN）、lint.yml YAML 解析 OK；CI 首跑待 push 后 GitHub 确认
~~[x] P3-15 README.md / HOW.md 对齐现状并结构规范化~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；修改: README 重写为入口页——文档导航表、CI badge、布局树按 `git ls-files` 实际清单重生成（补 atuin/niri-clip/waypaper/xdg-desktop-portal/xdg-terminals.list/pacman/autostart/.local 等 9+ 项、删 swaylock/vim/yazi/fastfetch/swayosd 等 5 项虚列、12 unit 数目落实）、fish 定位改「并列主力（有意设计）」、特性清单同步新 CI 能力、新增「休眠配置保留注释态」设计原则；HOW 更新——新增「从 live 收编已有文件」标准流程（P3-12 手法沉淀）与悬空软链排查注记、commit 示例全部改为 AGENTS.md 中英结合规范、修正缓存表中「fish 手写补全不跟踪」的事实错误（实为 41 个跟踪文件）、多机器差异补 P1-4-D 拍板注记、卸载清理引用 systemd-user-units.txt；验证: 文档引用的全部脚本 flag 与实际 `--help`/grep 输出核对一致（setup/bootstrap/uninstall）、9 个引用路径存在性检查通过、布局树 9 个目录抽查全中

~~[x] P3-16 niri 会话恢复（nirinit）健壮性修复：补配置映射 + 加固恢复脚本~~ — Agent: WorkBuddy / wb-agent-0911, 日期: 2026-09-11；修改: 新增 `home/.config/nirinit/config.toml`（含 5 条 `[launch]` 映射）、重写 `home/.config/niri/scripts/nirinit-restore.sh`；验证: `bash -n`、`shellcheck -S error`、真实二进制隔离实测、假进程分支实测（详见下）

背景（读 nirinit 源码 + 核对本机环境得出，两个独立问题）：

1. **恢复窗口时半数会静默失败。** nirinit 恢复的做法是把 `app_id` 直接当命令 exec，而 niri 的 spawn 只做 PATH 查找（`src/utils/spawning.rs` 里就是 `Command::new(command).args(args)`），完全不解析 `.desktop`。本机 `session.json` 的 10 个窗口中有 5 个 app_id 在 PATH 里根本不存在，即这 5 类窗口此前一直被静默丢弃，只在日志留一行 `window for ... did not appear within 5s`（且用户当前日志里连这行都没有，因为恢复记录出自更早的会话）。已补映射：`org.telegram.desktop→Telegram`、`QQ→linuxqq`、`com.mitchellh.ghostty→ghostty`、`Google-chrome→google-chrome-stable`、`pdf→wpspdf`（后者的 app_id 经本机唯一 PDF 阅读器 `wpspdf` 反查确认）。

2. **恢复脚本的四个缺陷。** (a) `pkill` 后只等 2s 便继续执行，旧实例仍存活时会再起一个 → 双实例同时周期写 `session.json`，本机日志第 83-91 行已实际出现交错的恢复记录。改为 SIGTERM 等 5s → 仍存活则 SIGKILL 等 3s → 仍在则中止退出，不再启动第二个实例；(b) 无防重入，连按 Mod+Shift+G 会并发跑两份恢复，补 flock（沿用 `swayidle.sh` / `auto-update-cache.sh` 的锁文件惯例，放 `$XDG_RUNTIME_DIR`）；(c) 头部注释写的快捷键是 `Mod+Alt+R`，实际绑定为 `Mod+Shift+G`，已改正；(d) `--save-interval 300` 与 `config.kdl` 的值重复硬编码，提为 `SAVE_INTERVAL` 变量；另外把单次 `sleep 0.5` 探活改为两段探活。

   关键实现细节：新增的 flock **必须**给 nirinit 加 `9>&-` —— 锁挂在 fd 9 的打开文件描述上，nirinit 是长期驻留子进程，一旦继承 fd 9 就永不释放锁，之后每次调用都会抢不到锁而静默退出（该隐患已用假进程实测复现）。

验证方法与结果：配置文件用真实二进制在 `XDG_DATA_HOME` 隔离环境下实测被接受（无 `failed to load config` WARN），并以"故意写错键名"作反向对照，证明该检测手段确实能发现问题；映射后 10/10 窗口的启动命令均可解析；flock 三种行为（防重入生效、继承 fd 会永久占锁、加 `9>&-` 后正常释放）与停止逻辑两条分支（正常退出 `escalated=0`、忽略 TERM 时升级 SIGKILL `escalated=1`）均用假进程隔离实测通过。过程中另查明：已安装的 nirinit 0.2.2 二进制含 `--no-restore`，但 crates.io 发布包 / git tag v0.2.2 / master 三份源码均无该参数，即该二进制是用比公开源码更新的本地源码构建的，故本次结论以二进制实测为准。

剩余风险：会话恢复的语义缺陷见 P3-17（本次未修）；未做真机端到端恢复（会杀掉正在运行的 nirinit 并重开全部应用），实际恢复效果待用户下次使用时确认。

~~[x] P3-17 nirinit 会话恢复的语义缺陷：恢复目标不是"上次会话"而是"当前会话"，会开出重复窗口~~ — 提出: WorkBuddy / wb-agent-0911, 日期: 2026-09-11；决定: 同日由仓库负责人采纳"方案 A 的加强版"（冻结快照 + 智能跳过），已由 P3-18 实施完毕

  问题：nirinit 每 300 秒用【当前】窗口状态覆盖 `session.json`（源码 `save_session` 的 `skip_empty: false` 分支），所以开机满 5 分钟后文件里存的已经是当前会话；而 `restore_session` 对每个条目无条件 spawn（不判断"窗口是否已存在"），且随后的 `windows.iter().find(|w| w.app_id == app_id)` 会优先匹配到**已存在**的旧窗口，把那个旧窗口搬去目标工作区并改成快照里的尺寸。净效果：过了 5 分钟再按 Mod+Shift+G，会对已经在跑的应用再开一份，同时把原有窗口挪到别处 —— 行为不可预测。也就是说 `config.kdl` 里 `--no-restore` + 手动快捷键这套设计，实际只在"开机后、还没手动开窗口"这段窗口期内成立。

  候选方案（当时提出；最终决定见下方）：
  - **A. 只在开机时做一次快照**：开机阶段先把 `session.json` 复制成 `session.boot.json`，恢复脚本改从该快照恢复。语义变为"随时可恢复到上次关机时的状态"，且不再受 5 分钟窗口限制。代价是新增一个开机步骤和一份文件，需严格保证它与 nirinit 启动的先后顺序（必须在 nirinit 首次覆盖之前完成）。
  - **B. 保留现状，只做提示**：在恢复脚本里读当前窗口数，若非空则发一条"当前已有 N 个窗口，继续恢复会产生重复"的通知，行为不变。
  - **C. 跟随上游**：当前二进制比公开源码新且带未公开的 `--no-restore`，上游是否有相关改进需再确认。

  **最终决定（2026-09-11，仓库负责人）**：采用 A 的加强版 = **冻结快照 + 智能跳过**，并在排查中发现该二进制来源不可复现（详见 P3-18），因此同时弃用 `--no-restore`。方案 B 被否决，因为它的提示只覆盖"是否重复"这一个症状，不解决"恢复到的是当前会话"这个根因。

~~[x] P3-18 会话恢复重构：冻结快照 + 智能跳过；同时解除 stow 阻塞（承接 P3-17 与本文件中的 stow 冲突条目）~~ — Agent: WorkBuddy / wb-agent-0911, 日期: 2026-09-11；修改: 新增 `home/.config/niri/scripts/nirinit-start.sh`、重写 `home/.config/niri/scripts/nirinit-restore.sh`、改 `home/.config/niri/config.kdl` 的 spawn-at-startup、改 `home/.stow-local-ignore`；验证: `bash -n`、`shellcheck -S error`、`niri validate`、隔离功能测试 5 场景、stow 实跑、stow 漂移全量复核

  实现要点（三项改动互相咬合，缺一不可）：

  1. **冻结快照（解决"恢复的是当前会话"）**。新增 `nirinit-start.sh` 作为开机包装：把 `session.json` **移**成 `session.prev.json`（用 mv 不是 cp，移走后 nirinit 找不到会话文件才不会恢复），再 `exec nirinit --save-interval 300`。恢复脚本改从 `session.prev.json` 读取，于是"上次会话"名副其实，任何时间按都能恢复到上次关机时的状态。
     - 只在 `session.json` 是**非空数组**时才覆盖 `prev.json`。因为 nirinit 启动时会因找不到会话文件而立刻写一份新的（开机时通常是空的），拿它去覆盖会毁掉有用的快照。
     - 用 `$XDG_RUNTIME_DIR` 下的标记文件保证**每次登录只冻结一次**，避免 niri 重载配置时重复冻结、把"当前会话"当成"上次会话"覆盖掉真快照（`$XDG_RUNTIME_DIR` 是 tmpfs，注销即清空，重新登录自然重置）。
     - 同时加了 flock 防重入，并给 exec 前的 fd 9 做 `exec 9>&-` 解除占用。
  2. **智能跳过（解决"开出重复窗口"）**。恢复脚本先 `niri msg --json windows` 取当前已在跑的 `app_id`，再用一条 jq 表达式把 `session.prev.json` 过滤成只含**尚未运行**的窗口，写回 `session.json` 后重启 nirinit。于是反复按是幂等的；若快照里的应用全都已在运行，脚本直接提示"无需恢复"并**不触碰正在运行的 nirinit**。
     - 关键顺序：**必须先确认旧 nirinit 已退出，再写 `session.json`**。旧实例收到 SIGTERM 时会做最后一次保存、把当前窗口状态写进 `session.json`，若写入在前就会被覆盖掉。
     - 拿不到窗口列表时不静默照旧执行（那正是旧版的重复行为），降级为 fuzzel 确认。
  3. **弃用 `--no-restore`（消除换机风险）**。两处传给 nirinit 的参数现在只剩 `--save-interval`，该参数在上游 0.2.2 中存在；而"移走会话文件即不恢复"的行为由上游 0.2.2 的 `restore_session` 早退分支保证（源码 393-401 行）。因此换机 `cargo install --locked nirinit` 装到的原版同样可用。`config.kdl` 里留了注释警告不要改回传 `--no-restore`。

  顺带修掉的真实故障：`.stow-local-ignore` 增加 `\.config/waypaper/config\.ini$` 规则后，stow 不再整体中止，实跑补上了两个缺失链接 —— 其中 **`~/.config/scripts/wallpaper-lib.sh` 此前从未链接成功**，而 `random-anime-wallpaper.sh` 与 `random-api-wallpaper.sh` 都要 source 它，**壁纸脚本此前一直是坏的**（修复前实测报 `No such file or directory`，修复后 source 与 `wallpaper_log` 函数均正常）。

  验证方法与结果：隔离功能测试 5 场景全过 —— A 非空 session.json 被正确冻结且原文件消失；B 同一次登录内重复触发不会覆盖快照；C 空 `session.json` 不摧毁已有快照；D 过滤逻辑正确且 JSON 字段完整保留（实测 11 个窗口、已在跑 3 个 → 待恢复 8 个）；E 全部在跑时过滤为空、走"无需恢复"分支。测试用假 HOME + 替身二进制（shebang 脚本，comm 不为 nirinit）完成，**全程未运行真实恢复脚本、未触碰用户正在运行的 nirinit**。stow 漂移全量复核：修复前 353 正常 / 3 异常，修复后仅剩 `.stow-local-ignore` 一项（它是 stow 控制文件，本就不该出现在 live，属正常）。

  剩余风险：① 本次仍未做真机端到端恢复（会杀掉正在运行的 nirinit 并重开全部应用），实际效果待用户下次登录后按一次确认；② `config.kdl` 的 spawn-at-startup 改动需**重新登录或 niri 重启**才生效，在那之前按 Mod+Shift+G 会提示"还没有可恢复的会话快照"（优雅降级，不会出错）；③ 快照里同一应用有多个窗口（如两个 `code`）时，智能跳过只能按 app_id 整体判断，无法只补其中一个 —— 这是 nirinit 快照不含窗口标题/唯一标识的固有限制，见"已知但暂不处理"。


~~[x] P3-19 会话恢复改为"会话结束时保存一次"：新增 nirinit-flush.service，周期保存降为崩溃兜底；撤销手动固定布局~~ — Agent: WorkBuddy / wb-agent-0911, 日期: 2026-09-11；修改: 新增 `home/.config/niri/scripts/nirinit-flush.sh` 与 `home/.config/systemd/user/nirinit-flush.service`、改两个脚本的 `SAVE_INTERVAL`、改 `binds.kdl`、登记 `systemd-user-units.txt`、删除 `nirinit-save.sh`；验证: `bash -n`、`shellcheck -S error`、`niri validate`、`systemd-analyze verify`、PID namespace 内 3 场景实测

  需求（仓库负责人）：在关机和重启之前自动保存一次，不要每隔几分钟保存。

  **关键发现（否决了朴素实现）**：nirinit 随 niri 一起被杀时，它的收尾保存有 **55% 概率失败**。统计 `~/.local/share/nirinit/nirinit.log`：正常关闭 42 次，其中 **23 次**报 `Failed to send data to Niri's IPC socket: Connection reset by peer (os error 104)`。根因是 niri 的 IPC socket 比 nirinit 收到 SIGTERM 更早消失，nirinit 已经问不到窗口列表。**因此单纯去掉周期保存会让快照长期停在空/过期状态，功能直接退化。**

  **解法**：本机 niri 是 systemd user unit（`/usr/lib/systemd/user/niri.service`，`Type=notify`，`BindsTo`/`Before=graphical-session.target`），且仓库已有同套路的现役范例 `niri-clip.service`（`PartOf=graphical-session.target` + `After=graphical-session.target` + `WantedBy=niri.service`）。据此新增 `nirinit-flush.service`：
  - 顺序推导：`niri.service` 声明 `Before=graphical-session.target` ⇒ 它在会话目标**之后**停止；本单元 `After=graphical-session.target` ⇒ 它在会话目标**之前**停止。故本单元先停、niri 后停，**其 `ExecStop` 执行时 niri 仍活着** → 此时杀掉 nirinit，收尾保存必然成功。
  - `oneshot` + `RemainAfterExit=yes` + `ExecStart=/bin/true`，只在被停止时触发 `ExecStop`；`TimeoutStopSec=20`；`WantedBy=niri.service`，因此 KDE 等其它会话下不会误触发。
  - `nirinit-flush.sh` 的三条设计约束：幂等（nirinit 未运行时必须安全无操作退出）、不重启 nirinit（会话即将结束，下次登录由 `spawn-at-startup` 负责）、不用 `set -e`（关机钩子的非致命失败不该让单元失败或拖慢关机）。

  同时：`nirinit-start.sh` / `nirinit-restore.sh` 的 `SAVE_INTERVAL` 由 300 改为 **1800**，周期保存降级为"崩溃/断电/被强杀时的兜底"；撤销上一轮实现的手动"固定布局"（删除 `nirinit-save.sh`、`binds.kdl` 的 Mod+Shift+S、`nirinit-restore.sh` 的 saved.json 优先逻辑）——新语义下"摆好布局 → 关机"即等于保存，多一套概念只会增加困惑；`systemd-user-units.txt` 登记新 unit（`setup.sh` 据此 enable，且 `setup.sh --units` 会校验成员资格）。

  验证：三个脚本 `bash -n` + `shellcheck -S error` 通过；`niri validate` 通过；`systemd-analyze verify` 对 unit **无任何语法/未知键告警**（唯一一次告警是 `%h` 在 root 身份下解析成 `/root`，属环境因素）；`nirinit-flush.sh` 在 **PID namespace** 内实测 3 场景全过 —— 未运行时安全无操作退出且退出码 0、运行中时停掉替身并完成收尾保存（写入 2 个窗口）、替身忽略 SIGTERM 时升级 SIGKILL 清除。测试带**安全联锁**：进入 namespace 后先确认看不到外部 nirinit，否则立即中止，全程未触碰用户真实运行的实例。

  剩余风险：① **本环境无法验证 unit 的 enable 行为与停止顺序**（`systemd-analyze --user` 起不来，没有 user manager），顺序推导有 `niri-clip` 的实证支撑，但需实机确认；② **本会话尚未 start 该单元**（`.wants` 链接已按 `systemctl --user enable` 的格式预置），需 `systemctl --user daemon-reload` 后再 `enable --now` 才在当前会话生效；③ 崩溃/断电/`kill -9` 不走会话结束流程，flush 不执行，由 1800s 周期保存兜底，最多丢 30 分钟；④ `systemctl --user restart niri` 时会话目标不一定停止，flush 可能不触发（同上由兜底覆盖）。

~~[x] P3-20 唤醒后音频自愈兜底：audio-resume-guard.service 监听 logind PrepareForSleep，唤醒后延迟重启 WirePlumber~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: 新增 `home/.config/niri/scripts/audio-resume-guard.sh` 与 `home/.config/systemd/user/audio-resume-guard.service`、登记 `systemd-user-units.txt`

  背景（当日实证）：suspend-then-hibernate 的 s2idle→休眠切换瞬间 WirePlumber `alsa.lua` nil 崩溃后进入坏状态——内置声卡 profile 卡 off、蓝牙耳机（QCY H3）不建节点，所有声音进 `auto_null` 虚拟输出，表现为"耳机已连但无声"；`systemctl --user restart wireplumber` 即恢复（上游 0.5.8~0.5.17 反复出现的 alsa.lua nil bug 家族，非本机特有）。本任务把该手动修复自动化。

  实现要点：原计划写 `/etc/systemd/system-sleep/` 钩子，因 Agent 运行环境无 sudo（同 P3-6 结论）改为**用户级 D-Bus 监听**——`dbus-monitor` 订阅 logind `PrepareForSleep`，见 `boolean false`（唤醒）后 sleep 5 再 `systemctl --user restart wireplumber.service`（只重启设备管家、不动 PipeWire 本体）。**关键坑**：系统总线上非 root 的 dbus-monitor 无法启用 new-style monitoring，回退 eavesdropping 后**匹配规则失效、全总线信号都会打印**，因此不能用"单行含 boolean false"判断（PropertiesChanged 的 `variant boolean false` 会误触发）；已改为两行状态机：先见 `member=PrepareForSleep`、紧随其后的 `boolean false` 才触发。脚本带 `GUARD_TEST`/`GUARD_TEST_SRC` 离线测试钩子；流结束以非零退出交给 `Restart=on-failure` 拉起。

  验证：`bash -n` + `shellcheck -S error` 通过；`systemd-analyze --user verify` 通过；离线样例测试（含 4 个诱饵：`PrepareForShutdown`、两条 PropertiesChanged `variant boolean false`、挂起 `boolean true`）0 误触发、真唤醒事件恰好触发 1 次、EOF 退出码 1；服务 `enable --now` 后 active，实机 live。

  剩余风险：① 真实 suspend-then-hibernate 端到端未跑（需下次真实唤醒后查 `journalctl --user -u audio-resume-guard` 确认触发）；② 每次唤醒会重启 wireplumber，约 0.5s 音频中断（无声设备场景下无感知）；③ `sleep 5` 期间若再次入睡（实际不可能）事件会漏，由下次唤醒补上。

~~[x] P3-21 swayosd 转 systemd 托管 + 蓝牙耳机按键调音量的浮窗反馈 + 键盘音量步进 2%~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: 新增 `home/.config/systemd/user/swayosd.service`、`home/.config/systemd/user/swayosd-volume-watch.service`、`home/.config/niri/scripts/swayosd-volume-watch.sh`；改 `home/.config/niri/config.kdl`（删 `spawn-sh-at-startup "sleep 3 && swayosd-server"`，注释指向新 unit）、`home/.config/niri/binds.kdl`（键盘步进 1%→2%）、登记 `systemd-user-units.txt`

  背景与定位：用户诉求"耳机按键步进 5 太粗、浮窗不显示"。核实结论：① 耳机机身键走蓝牙 AVRCP 绝对音量，步长（5~6%）由耳机固件决定**软件侧不可调**，且该路径不经 swayosd-client 故无任何浮窗；② 键盘/滚轮步进实际是 1%/2%（用户感知的 5 来自耳机键）；③ "浮窗不显示"两层原因——swayosd 0.3.2 默认显示时长约 1s 太短易错过 + 音频栈坏期间 server 假死（P3-20 场景）。

  方案：`swayosd.service`（`graphical-session.target` 拉起、`Restart=on-failure` 自愈、`--duration 2500` 延长显示）接管 server；新增 `swayosd-volume-watch` 守护（`pactl subscribe` 监听 sink 本体 change 事件，去重后 `swayosd-client --output-volume +0` 空操作仅显示）补上耳机按键等一切"旁路"音量变化的浮窗；键盘步进改 2% 与 waybar 滚轮一致。libinput-backend 为包自带系统级服务（负责大写锁等按键），未动。watch 脚本细节：启动先读基准音量防误弹、只匹配 `on sink #N` 排除 sink-input 播放流唤醒、断流非零退出交给 systemd 拉起。

  验证：`niri validate`、两个脚本 `bash -n` + `shellcheck -S error`、三个 unit `systemd-analyze --user verify` 全过；实机截图验证 4 项全过——键盘路径 `+2` 步进精确（0.27→0.29）且 1.2s 后浮窗仍在、大写锁 OSD 正常、`wpctl` 直改音量（=耳机按键路径）浮窗弹出、浮窗数值与实际一致。

  剩余风险：① 耳机按键步长本身仍是固件的 5~6%（只能补浮窗显示，不能调细）；② 部署时 stow 被 `home/.config/mimeapps.list` 的 live 普通文件冲突阻塞（`cannot stow ... neither a link nor a directory`，该文件在本次工作区已有他人未提交修改，非本任务引入、未处理），5 个新文件按 P3-16 先例以同风格相对软链手工部署，`readlink -f` 全部可解析（已于 2026-09-14 由 P3-24 收编漂移并转软链，阻塞解除）；③ `config.kdl` 的 spawn 删除需 niri 重启/重登录才彻底生效，当前已由本会话 `pkill swayosd-server` + `enable --now` 完成切换，无双重实例。

~~[x] P3-22 Mod+/ 快速终端改单实例调度：已开则召回复聚焦，未开才新开~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: 新增 `home/.config/niri/scripts/quick-terminal.sh`、改 `home/.config/niri/binds.kdl`（Mod+Slash 由内联 spawn kitty 改为 spawn-sh 调脚本，原注释掉的 `--single-instance` 写法保留）

  背景：原绑定每次按下都 `spawn kitty --class quickterminal`，连按会开一串浮动 kitty（rule.kdl:175 匹配 app-id 让其浮于左上角）。用户需求：只开一个，再按聚焦。

  实现：脚本先查 `niri msg --json windows` 有无 app_id=quickterminal 的窗口——有则 `move-window-to-workspace --window-id`（召回到当前工作区，取 is_focused 工作区的 name/idx 作引用）+ `focus-window --id` 聚焦；没有才启动 kitty（参数与原内联一致：`--class quickterminal -o font_size=10.0 -o background_opacity=0.8`）。**连按防抖**：新窗口注册到 niri 需几百毫秒，此窗口再查会误判"不存在"重复开窗，故启动时写毫秒时间戳到 `${XDG_RUNTIME_DIR}/niri-quickterminal.last`，0.8s 内的重复启动直接忽略。

  验证：`bash -n` + `shellcheck -S error` + `niri validate` 全过；实机测试——已有窗口时连续两次运行脚本窗口数保持 1 且 focused=true（召回复聚焦生效）；防抖分支用隔离副本（app-id 改不存在 + exec kitty 换 echo）测试：首按触发、0.3s 内连按被吞、0.9s 后恢复。软链按 P3-16 先例手工部署（stow 仍被 mimeapps.list 阻塞，同 P3-21 ②；该阻塞已于同日由 P3-24 解除）。

  剩余风险：① 防抖窗口 0.8s 内的"关了立刻重开"操作会被吞一次，属可接受的边缘情况；② 若用户手动开了多个 quickterminal（历史遗留的一串），脚本只召回第一个，多余的需要手动关一次。

~~[x] P3-23 waybar cava 频谱僵尸流自愈：cava.sh 检测"cava 进程存活但录音流丢失"并自动重启~~ — Agent: Trae CN / trae-agent-0914, 日期: 2026-09-14；修改: `home/.config/waybar/scripts/cava.sh`

  背景（当日实证）：suspend-then-hibernate 唤醒后 waybar 频谱条静止——cava 进程（16:38 启动）跨越休眠存活，但录音流被掐断（`pactl list source-outputs` 为空，用户播放中也是静态条），手动杀掉 cava 后 cava.sh 自动重启即恢复。旧逻辑只在"进程不存在"时重启 cava，进程活着就永远不自愈。

  实现：抽出 `start_cava()` 公用；新增 `cava_stream_ok()`——用 `pactl list source-outputs` 按 `application.process.id`（与 cava 子进程 pid 精确匹配，避免误认其他 cava 实例的流）校验录音流存活；主循环在进程存在时若流已死则 pkill+wait+重启；新建/重启后 2 轮宽限期防止流注册完成前的误杀；空闲分支重置宽限计数。

  验证：`bash -n` + `shellcheck -S error` 通过；隔离副本（独立锁文件）端到端实测——`pw-cli destroy` 掐断测试 cava 的录音流后约 1~2s 自动拉起新 cava 且新流建立、启动宽限期内无误杀；谓词三分支单测（活进程+有流→ok、无流→判死、空 pid→判死）全过。

  剩余风险：① 真实休眠唤醒场景未端到端复测（今日实证即该场景，恢复机制一致，下次唤醒后自然验证）；② 新增的每秒一次 `pactl list source-outputs` 仅在播放中执行，空闲路径仍零轮询。

~~[x] P3-24 xdg-open/MIME 配置健康审查与修复：mimeapps.list 收编漂移并恢复 stow 接管、修 clash 悬空关联、portal 补显式映射~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: `home/.config/mimeapps.list`、`home/.local/share/applications/clash-verge-handler.desktop`、`home/.config/xdg-desktop-portal/niri-portals.conf`

  审查结论（仓库 + live 双向盘点）：链路本身健康——xdg-utils 1.2.1 不识别 niri，`xdg-open` 落 generic 路径 → `gio open`（glib 2.88.3），解析逻辑与 GIO 的 mimeapps.list 完全等价；13 类常用 MIME/协议默认项全部解析到真实存在的 .desktop；`xdg-settings` 与 http/https/text/html 三处默认一致（google-chrome.desktop）；`BROWSER` 未设属正常；portal gnome+gtk 组合符合 niri 官方推荐。需修的是管理方式而非工具选择。

  修复内容：① `mimeapps.list` 恢复 stow 管理——原为全仓唯一未接管的相关文件（live 普通文件一直阻塞 stow，即 P3-21 ②），先把 live 独有的 `x-scheme-handler/workbuddy=workbuddy.desktop` 两行收编进仓库副本，再删 live 普通文件重跑 `stow -R`，软链指回仓库，后续新增文件可恢复用 stow 部署；② 修 4 处悬空的 `clash-verge.desktop`（clash-verge-rev 2.5.2 实际提供 `Clash Verge.desktop` 带空格 id）——[Default Applications] 两行改为 `clash-verge-handler.desktop`（同 P3-2 先例），[Added Associations] 两行改为 `Clash Verge.desktop;clash-verge-handler.desktop;`；③ `niri-portals.conf` 补回用户 override 覆盖丢失的三条发行版映射（Access=gtk、Notification=gtk、Secret=gnome-keyring，此前 Secret 靠回退机制才找到 gnome-keyring）；④ 删除 0 字节的弃用位置空文件 `~/.local/share/applications/mimeapps.list`；⑤ clash-verge-handler.desktop 的 MimeType 行补尾分号。

  验证：`xdg-mime query default x-scheme-handler/clash(-verge)` 直接返回 `clash-verge-handler.desktop`（修复前靠悬空条目回退）；回归 https→google-chrome、baiduyunguanjia→baidunetdisk、workbuddy→workbuddy、inode/directory→Nautilus、text/plain→neovide、pdf→wps 全过；`readlink -f ~/.config/mimeapps.list` 指向仓库；`stow -n -R` 预演零冲突；`desktop-file-validate` 通过；三个 portal unit 重启后 journal 无 error（gnome 后端 inactive 属 D-Bus 按需激活，busctl 可见其在总线上存活）；另实证 `xdg-mime default` 同值重写为**写穿软链**模式（软链存活、无格式扰动），与 waypaper.conf 同路。

  剩余风险：① 软链接管后，应用/GUI"设为默认"对 mimeapps.list 的写入会直接落到仓库文件产生 git churn（同 waypaper.conf 模式，属预期；若将来某程序改用"临时文件+rename"方式写入会把软链替换回普通文件、重新阻塞 stow，发现 stow 再报此冲突时按本任务第 ① 步同样处理即可）；② 包自带 `Clash Verge.desktop` 已登记为 Added 兜底，包 id 再变只需同步一行。

## P4 任务：全面体检与低风险优化（2026-09-14 三路只读审计）

来源：2026-09-14 仓库负责人委托的全面体检（仓库内容审计 + 系统状态审计 + shell 启动性能审计三路并行只读审查）。总结论：**系统整体健康**——0 个 failed unit、16 个仓库管理 unit 全部在岗（NRestarts=0）、仓库零死引用、.gitignore 无矛盾、无失控轮询、开机 27s 无拖慢关键链路的单元。需要动手的三类问题由 P4-1~P4-6 修复，系统侧发现与待办记录于本节和"已知但暂不处理的问题"。

~~[x] P4-1 fish `_cached_init` 缓存命中条件反转修复 + uv 补全双载去除~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: `home/.config/fish/conf.d/50-tools.fish`；验证: `fish -n`、交互启动计时 0.301s → 0.185s、缓存命中复核（第二次启动后缓存文件 mtime 不变）；剩余风险: 无（首次启动重建一次缓存属预期）

  背景：命中条件 `test (command -v $bin) -nt $cache` 缺 `not`——只有二进制比缓存新才用缓存（等于固定用过期缓存），稳态反而每次启动 fork 6 个进程重建 ~1MB init 脚本；且二进制升级后 `-nt` 恒真、旧缓存被永远 source。另 uv 补全（782KB）双载（`_cached_init` + 预加载列表各一次），已退出 `_cached_init` 由预加载统一加载。

~~[x] P4-2 smoke.zsh 过期 mise 断言修正 + fish 两处小修~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: `tests/zsh/smoke.zsh`（tool:mise → tool:fnm，P3-13 已移出 mise，原断言为既有失败）、`home/.config/fish/conf.d/35-pager.fish`（加载顺序注释修正：`-` 0x2D < `.` 0x2E，matugen 文件先于本文件加载）、`home/.config/fish/conf.d/fzf.fish`（`fzf_configure_bindings --history=` 去掉 ^R 死绑定）；验证: `tests/zsh/smoke.zsh` 27/27 PASS、`fish -n`、实机确认 `__fzf_search_history` 不再注册；剩余风险: fzf.fish 为 vendor 文件的本地偏离，若将来重新 fisher 安装需重做该改动

~~[x] P4-3 死补全/死模板清理与 fish 补全来源收编~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: 删除 30 个 fish 补全仓库副本（27 个与 `/usr/share/fish/vendor_completions.d` 包级补全重复；swaylock/hermes/chafa 三个对应工具实测未安装属死文件），保留 11 个手写补全（apt/dot/dota/f/fwatch/y/opencode/ffmpeg/fzf/fisher/fzf_configure_bindings）；`50-tools.fish` 预加载搜索链补 `vendor_completions.d` 一级（保证 eza/rg/zoxide 等删除后仍能 source 到包级补全，不被 carapace 占位挡住）；删除 matugen `scripts/inject_vscode.sh` + `templates/vscode-inject.json`（已被 setup.sh 从 settings.base.json 直出取代，全仓零引用）；`waybar/scripts/waybar-updates-refresh.hook` 补头部源副本身份说明；`xdg-terminals.list` 补 `com.mitchellh.ghostty.desktop`（kitty 仍居首）；live 侧同步清理 31 条悬空软链；验证: `fish -n`、vendor 补全 source 实测、fish 启动冒烟、`stow -n` 预演；剩余风险: 无——被删文件 git 历史可找回

~~[x] P4-4 包快照刷新与 niri profile 对齐（P3-6 闭环）~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: 重跑 `update-pkglist.sh`（原生 185 / AUR 30；cliphist-tui-git、swaylock-effects、trae-cn 移除，workbuddy/baidunetdisk-bin/wps-office-cn/zcode-bin/kd-bin/clash-verge-rev 等 8 月中旬以来新装应用如实入库）、`packages/niri.txt` 移除 cliphist 并补注释；验证: `bootstrap.sh --dry-run` 输出与系统实际一致

~~[x] P4-5 live 侧收尾与 stow 漂移复核~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: `~/.config/environment.d/im.conf` 悬空软链（审计发现时存在，执行时已消失，可能被用户/系统清理，目标状态达成，如实记录）；验证: `stow -n -v` 全绿（零冲突、零待补链接）

  **勘误（重要）**：系统审计报告的"mimeapps.list 是 live 普通文件非软链、阻塞 stow"及 P3-21 剩余风险 ② 为**误报**——`stat -c %F` 会跟随软链导致误判；`stat %N` 核实 mimeapps.list、xdg-desktop-portal/niri-portals.conf、applications/clash-verge-handler.desktop 三者均为指向仓库的 stow 软链，stow 现已完全畅通（P3-24 已于同日收编漂移）。审计期间工作区出现的三个文件未提交修改，本任务初判为"应用运行时经软链写入"，实为**并行 Agent 同日另一会话的 P3-24 在途工作**（mimeapps 收编 workbuddy 漂移、修 clash 悬空关联、portal 显式映射），已于 23:37 由其提交（be0cbad + 8ef94b9），不存在"自行还原"；本系列四个提交均未包含对方文件，符合协作规范。`xdg-mime query default x-scheme-handler/clash` 实测返回 clash-verge-handler.desktop，P3-2 的修复语义有效。

~~[x] P4-6 缓存谨慎清理（负责人拍板：保留 Trash，谨慎清理）~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: 删除 `~/.cache/thumbnails`（292M，可再生）与 `~/.cache/paru`（704M，AUR 构建缓存）；验证: `~/.cache` 6.9G → 5.8G；Trash（19G）按负责人决定保留不动

  查证结论（未处理）：`~/.cache/matugen-strategy/`（191M）是壁纸主题守护的**活跃缓存**（palettes + shrunk_images，last_wallpaper 当分钟仍在更新），删除会触发每次换壁纸重新生成，保留；`~/.cache/kit-deb-data.tar.xz`（410M，mtime 为 epoch）与 `~/.cache/aur-probe/data.tar.xz`（372M）经全仓与 ~/Projects/aur-local 查证均无脚本/包归属，疑似一次性下载遗留，待负责人拍板后处理。

~~[x] P4-8 系统侧（dotfiles 之外）体检与用户级清理~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14；修改: `systemctl --user disable --now ydotool.service`（grep 全配置确认零调用方，仅 2026-05 VSCode 历史草稿出现过）；删除 `~/.cache/aur-probe/`（Trae CN deb 数据层）与 `~/.cache/kit-deb-data.tar.xz`（WorkBuddy deb 数据层）共 782M——身份经 tar 内容列表确认，全盘 grep 无引用方，负责人批准后执行；核查结论（只读）：包缓存 25G 根因是 paccache.timer 从未启用、9 个孤儿包 Required By/Optional For 全为 None（主包 realesrgan-ncnn-vulkan-bin 为显式安装勿删）、`/etc/default/grub` GRUB_TIMEOUT=8 即 loader 7.3s 来源（引导器为 GRUB 2.14）、USB -71 定位为 Jieli 无线键鼠接收器硬件循环（软件无解）、baidunetdisk 崩溃为上游 Electron bug、btrfs 无任何快照（timeshift 未初始化）；验证: ydotool is-active=inactive/is-enabled=disabled、`~/.cache` 5.8G → 5.1G；剩余风险: paccache/journal/孤儿包/pacdiff/GRUB 提速等 sudo 清单待负责人执行（见"已知但暂不处理的问题"系统侧条目），swappiness/zram/pacman.conf 经核查已合理未改动

~~[x] P4-7 P4 审计记录收编与勘误（纯文档维护，无仓库代码改动；编号此前漏登，提交信息已引用）~~ — Agent: ZCode CLI / zcode-20260914, 日期: 2026-09-14（commit 3371b35），2026-09-17 由 P5-4 补登；内容: 新增 P4 任务区并记录 P4-1~P4-6 全部任务（Agent/日期/修改/验证/剩余风险）；P3-6 复核闭环（cliphist-tui-git、swaylock-effects 实测均已卸载，快照由 P4-4 刷新）；勘误 mimeapps.list 阻塞 stow 系 `stat -c %F` 跟随软链误报（P3-21 剩余风险 ② 一并修正）；已知问题区关闭缓存属主条目（实测已自愈 mio:mio）、补 kbd 改名条目的 sudoers 依赖说明，登记 bootstrap niri-clip 缺口与系统侧 sudo 待办清单；验证: `git log --format=%B -1 3371b35` 与本文件内容一致

## P5 任务：规范统一与第三轮历史遗留清理（2026-09-17 专项审计）

来源：2026-09-17 仓库负责人委托的专项审计（统一规范 / 代码结构 / 注释结构 / 冗余代码与不必要内容），两路只读审计代理（桌面配置、文档元数据）+ shell 侧自查，关键发现逐条人工复核后执行。原则与 P3/P4 一致：只清理有实证的死代码与漂移；有意保留项（mpris 模块、swaybg 备用后端、command-center 优雅降级分支、kbd-backlight-color.sh 的 sudoers 阻塞项、/home/mio 硬编码的 P1-4 拍板范围）一律不动。

~~[x] P5-1 niri 配置清理~~ — Agent: ZCode CLI / zcode-20260917, 日期: 2026-09-17；修改: `binds.kdl`（Mod+Shift+Slash 的 nirius `--app-id niri-binds` → `niri-hotkey-menu`，此前永远匹配不到窗口、召回全靠脚本内部 pgrep 兜底，现与脚本 `INSTANCE_CLASS`/rule.kdl 三方一致）；`config.kdl`（删 linuxqq-clipsync 注释残留行，clipsync 体系已弃）；`rule.kdl`（删已卸载应用的浮动 match：copyq / clipse-gui / btrfs-assistant，删 clipse 整条 window-rule，删 yesplaymusic 旧参数注释块——现行规则就在紧下方；**shorinclip/cliphist 注释块保留**，其自带的"已废弃，保留注释"标记是此前有意决策，按休眠配置策略不动）；拼写修正 niri-siderbar→niri-sidebar（2 处）、fuzzle→fuzzel；验证: `niri validate` config is valid、`grep` 复核零残留；剩余风险: 无（改动均为注释/死规则，仅 binds 的 app-id 修正有行为变化且方向为修复原设计意图）
~~[x] P5-2 脚本修复与头注统一~~ — Agent: ZCode CLI / zcode-20260917, 日期: 2026-09-17；修改: `dot-doctor.sh`（mise 移出核心命令列表、cliphist 移出可选列表——P3-13 已弃用，包未卸载所以此前不报错属侥幸）；`swayidle.sh`（LOCK_CMD 与 LOCK_READY_CMD 逐字符相同，合并为单变量）；`power-screenshot.sh`（删 LABEL_EDIT_YES/NO 四处死字符串，SC2034 实证）；`awww-overview-daemon.sh`（删未用 local candidate）；`screenshot.sh` 头注快捷键 Mod+P→Mod+Alt+A（与 binds.kdl 实际绑定一致，P3-16 同类）；补结构化头注 5 个：powermenu、niri-binds、niri-quick-switch-fuzzel.py、matugen-update.sh、toggle-random-api-wallpaper.sh（内容均经正文/调用方核实）；`niri_set_overview_blur_dark_bg.sh` → `niri-set-overview-blur-dark-bg.sh`（git mv，同步 toggle-overview-blur/wallpaper-theme-daemon/random-anime-wallpaper 4 处引用，live 悬空旧链已删、新链经并行会话 stow 实跑建好）；`toggle-touchpad.sh`/`toggle-overview-blur.sh` 头注更新为现状（touchpad 默认 off=禁用、两态切换；blur 的 waybar 中键入口处于注释休眠态）；`screenrec`/`select-network-tui.sh` 头注脚本名更正（screenrec 的 APP_NAME/STATE_DIR 保留 shorin 历史命名——改动会变更录屏保存目录与状态路径，仅正头注）；`cava.sh`/`check-updates.sh` 的 /tmp 锁与临时配置统一到 `${XDG_RUNTIME_DIR:-/tmp}` 惯例（hook 只 pkill 发信号不跑脚本，无跨用户锁竞态）；`command-center.sh`/`config.jsonc` 去 Shorin 显示文案（apt.fish 等的 `command -v shorin` 优雅降级分支属休眠集成，保留）；验证: 全部改动脚本 `bash -n` + `shellcheck -S error` 通过、`py_compile` 通过；剩余风险: 无
~~[x] P5-3 waybar/cava/systemd 清理~~ — Agent: ZCode CLI / zcode-20260917, 日期: 2026-09-17；修改: `config.jsonc` 头部 divider 注释改写（p 前缀表述系回滚前遗留，与现状不符；保留"实例名=CSS class 避免数字开头"的有效告诫）；`modules-dividers.jsonc` 删 7 个零引用定义（审计报 6 个 + 复验抓到漏删的 right_inv#1，删除后三方引用零缺口、mpris 有意保留项完好）；`style.css` backlight 死样式块补保留说明（模块因 NVIDIA 锁死整块注释禁用，样式备用）；13 个 user service 的 Description 统一为中文（9 个英文/混用改写，事实表述不变）、6 个缺 SyslogIdentifier 的 service 补齐（timer 无进程输出不需要）；验证: `systemd-analyze --user verify` 0 error、`daemon-reload` 实机生效、jsonc 去注释解析 OK、divider 三方一致性复验零缺口；剩余风险: Description 仅影响 systemctl 列表显示，SyslogIdentifier 影响 journalctl -t 标签（想按旧标签查历史日志需注意）
> 2026-09-18 勘误（Trae CN / trae-agent-0918）：P5-3 删除零引用 divider 时**误伤了 4 个仍在引用的定义**——`custom/left_div#7`、`left_div#8`、`right_div#5`、`right_div#6` 的 `format` 被写成空串（PUA 字形在批量编辑中被吞掉，肉眼不可见），导致 Waybar 对应位置的分隔符不再绘制、尖角变直边。已由 **P6-2** 按父版本恢复字形。教训：这类文件改完必须用码点复核，不能只看渲染是否"看着正常"。
~~[x] P5-4 根脚本与文档对齐~~ — Agent: ZCode CLI / zcode-20260917, 日期: 2026-09-17；修改: `setup.sh` 头注步骤清单补 3.5（VS Code settings 生成）/4.5（--enable-units），"五件事"改"以下几件事"，兜底 unit 数组注明"权威清单以 txt 为准"（uninstall.sh 同）；`auto-commit.sh` 重复节号 `# --- 4.` → 5；`update-pkglist.sh` 生成快照时写入"本机快照勿手改"注释头并重跑生成（原生 189 / AUR 31，reflector 系实机新装如实入库）——顺带落实了"generated 快照未标记为机器快照"的遗留条目；`README.md` unit 计数改引权威清单（不再写死数字防再漂移）、布局树补 `nirinit/`；`HOW.md` 补 setup 步骤 bullet、update-pkglist timer 引用改为可自洽的写法、删 fcitx5 cache 失效行（实测两处缓存目录均不存在）；`autocommit.md` 流程图"排除补全"改为白名单表述（generated-completions 在仓库外天然不涉及）、示例 message 补"；默认不 push"、补全条目措辞修正；`lint.yml` 两条英文注释译中；`.gitignore` 补 `__pycache__/`（P5-5 的并行建议项收编）；本文件 P0-7 归位至 P0 区、P2-1 补标题、P4-7 按提交 3371b35 补登；验证: `bash -n`/`shellcheck` 全过、`update-pkglist.sh` 实跑成功、stow -n 零冲突；剩余风险: 文档类改动无行为影响
~~[x] P5-5 niri 边缘点击切换窗口：左右屏幕边缘 8px 热区，左键点击 = focus-column-left/right（真全屏下同样生效）~~ — Agent: TraeCode CN / traecode-20260917, 日期: 2026-09-17；修改: 新增 `home/.config/niri/scripts/niri-edge-switch.py`、`home/.config/systemd/user/niri-edge-switch.service`；改 `home/.config/niri/layout.kdl`（struts left/right 8）、`systemd-user-units.txt`（登记）、`packages/niri.txt`（显式列出 gtk4-layer-shell / python-gobject）；验证: `python3 -m py_compile`、`niri validate`、`systemd-analyze --user verify`、stow 实跑零冲突、实机端到端点击测试（见下）

  需求（仓库负责人）：平铺时点屏幕左右边缘切换窗口，全屏软件也要能这样切。经确认拍板为「真全屏保持不变 + overlay 层边缘热区」，不做「检测到全屏就自动转成窗口化全屏 + 最大化列」的自动转换。

  **关键技术结论（决定了实现方式，含实测）**：
  1. **真全屏无法在配置层缩小**：niri 的真全屏窗口必定铺满整屏、且**忽略 struts**（官方 wiki 三种尺寸模式对比表里 Fullscreen 的 "Gaps & Struts" 即 Ignored，只有 maximize-column 是 Respected），所以"把全屏改小留边"这条路在 niri 里不通，只能在输入层做文章。
  2. **只有 overlay 层能盖在全屏之上**：官方文档明确 "Only the overlay layer will show up on top of full-screen windows"，热区因此放在 overlay 层，真全屏（视频 / 浏览器 / 游戏）下点击照样生效，且全屏画面完全不变。
  3. **热区自动避开顶栏（本机实测）**：niri 会把 overlay 表面放进"顶栏之下的可用区"——探针用 12px 红条验证，红色从 y≈45 物理像素（waybar 下沿）才开始，故无需硬编码栏高。
  4. **Python 必须预加载 libgtk4-layer-shell**：Python 会先加载 libwayland，直接跑会报 "Failed to initialize layer surface, GTK4 Layer Shell may have been linked after libwayland" 并崩溃；upstream 给的免重编译解法即 `LD_PRELOAD=/usr/lib/libgtk4-layer-shell.so`，unit 里设了 `Environment=LD_PRELOAD=`，脚本内另有一道自动 re-exec 兜底。

  实现要点：热区宽度与 `layout.kdl` 的 struts 保持一致（8px；现有 gaps 10 已大于它，故平铺时热区落在窗口外，不会压住窗口内容）；**只在聚焦窗口确实存在相邻列时才显示对应热区**，否则隐藏该表面让点击穿透给应用（单窗口全屏时屏幕边缘的点击仍归应用）；总览打开时热区全部隐藏。相邻列判断取自 `niri msg --json windows` 的 `pos_in_scrolling_layout`（按 workspace_id + 非浮动过滤后取列号极值），由 `niri msg --json event-stream` 触发、250ms 去抖合并；IPC 查询失败时保持原状态（不误伤功能）。

  验证方法与结果：静态 —— `python3 -m py_compile`、`niri validate`（config is valid）、`systemd-analyze --user verify`（无告警）、`stow -n` 预演零冲突后实跑部署（`.py` 与 `.service` 均为指向仓库的软链）。运行时 —— 服务 active + enabled；`niri msg --json layers` 中 `niri-edge-switch` 表面位于 Overlay 层，数量随聚焦状态在 1↔2 之间正确增减。端到端 —— 临时用 ydotool 注入指针（用户属 input 组；先以 overlay 探针确认底层确实收到指针事件：`PRESS n=1 at 4.0 609.0`），随后点左边缘 (4,640)：聚焦窗口 zcode(ws2 col3) → code(ws2 col2)；点右边缘 (2044,640)：zcode → trae-cn(ws2 col4)，左右双向均生效。测试后已停掉临时 ydotoold 并保持 `ydotool.service` 为 disabled（P4-8 的原状），临时探针脚本与截图全部删除。

  剩余风险：① 全屏时左右各 8px 的点击（含右键/中键/滚轮）被热区吃掉、不再传给应用——FPS 类游戏在屏幕边缘开火会点不到，需要时 `systemctl --user stop niri-edge-switch.service` 即可；② **未在"真实全屏窗口"上做端到端点击**（当前会话没有全屏窗口），overlay 高于全屏这一条依据官方文档 + overlay 层实测能收到指针事件推断；③ 多显示器下动作作用于"聚焦窗口所在显示器"的布局，与"点了哪块屏"无关（本机只有 eDP-1，未涉及）；④ 热区宽度有两处常量需同步（脚本 `STRIP_WIDTH` 与 `layout.kdl` 的 struts），改一处要记得改另一处。

## P6 任务：音频修复与 Waybar 呈现层回归修复（2026-09-18）

来源：仓库负责人委托的音频专项排查（"搞清输出/输入的自动切换机制、Waybar 是否及时反映状态、修掉现有问题"），以及随后报告的 Waybar 尖角分隔符变平问题。排查结论见各条目的背景描述；本机音频栈此前无任何仓库侧配置（全为上游默认），P6-1 是首次把音频策略纳入 dotfiles 管理。

~~[x] P6-1 音频输入输出与设备切换修复：恢复内置麦克风、清理过期默认设备、USB 声卡不再抢默认输出（**Waybar 侧改动已于同日按负责人要求回滚**）~~ — Agent: Trae CN / trae-agent-0918, 日期: 2026-09-18；修改: 新增 `home/.config/wireplumber/wireplumber.conf.d/50-audio-policy.conf`；`home/.config/waybar/modules.jsonc` 的 tooltip 改动已回滚（`git checkout`，无残留）；验证: 见下（规则覆盖实测 + 实机录音电平 + 两次 wireplumber 重启复核 + JSONC 检查）

  排查结论（全部依据本机脚本/状态文件/日志核对，非推测）：

  1. **切换机制的权威依据**：默认设备选择在 `/usr/share/wireplumber/scripts/default-nodes/`——「用户指定的默认设备」（`default.configured.*`，+30000）>「历史用过的设备」（+20001−i）> 按 `priority.session` 排序的最优设备（`find-best-default-node.lua` 配合 `lib/node-utils.lua` 的 `compare_nodes`）。节点优先级由监视器脚本算出：内置模拟输出 **1009**（`monitors/alsa.lua`：dev0→1000、analog +9）、蓝牙 A2DP 输出 **1010**（`monitors/bluez/name-node.lua`）、USB 模拟输出 **≈1100**（analog +9 且 usb 再 +100）；麦克风侧内置 **2009**、蓝牙 HFP **2010**。即：**没有"手动指定过默认设备"时，蓝牙耳机一连上就会自动接管（1010>1009，只差 1 分）；一旦手动指定过，该设备被 +30000 锁死，蓝牙/USB 都不再自动接管**。有线 3.5mm 走端口可用性（插入后 headphones 端口可用、扬声器不可用，选最高可用路由）。
  2. **发现 1（输入全无）**：内置声卡被状态文件 `default-profile` 钉在 `output:analog-stereo`（写入于 2026-05-24），内置麦克风根本不出现；叠加 USB 声卡不可用（见系统侧条目）、蓝牙当时未连，`wpctl status` 的 Sources 为空，Waybar 右键静音麦克风没有对象可操作。
  3. **发现 2（过期默认设备）**：`default.configured.audio.sink` 仍指向已不在场的 Jieli USB 声卡；该设备有 30 秒级掉线重连史，一旦出现就会凭 +30000 抢走默认输出。
  4. **发现 3（Waybar 死配置）**：核对 waybar 0.15.0 源码（`src/util/audio_backend.cpp`、`src/modules/pulseaudio.cpp`）——模块只渲染「默认输出」，`format-source`/`format-source-muted` 只有在 `format`/`tooltip-format` 里出现 `{format_source}` 时才被求值，原配置里它们是死配置；事件订阅为 `PA_SUBSCRIPTION_MASK_SERVER|SINK|SINK_INPUT|SOURCE|SOURCE_OUTPUT`，默认设备变化亚秒级刷新（**及时性无问题**）。
  5. **发现 4（麦克风增益爆表）**：ACP 把源音量映射为「Capture +30dB 再叠加 Internal Mic Boost +30dB」，100% 即 +60dB，实测 49% 采样撞顶削波。

  改动：
  * 新增 `home/.config/wireplumber/wireplumber.conf.d/50-audio-policy.conf`：`monitor.alsa.rules` 把 `node.name ~ alsa_output\.usb-.*` 的 `priority.session` 压到 700（低于内置 1009）→ USB 声卡不再自动抢占默认输出；只作用于输出节点，输入侧不动（USB 耳麦接上仍自动接管默认输入）；需要把 USB 声卡当主输出时手动选一次即写入 `default.configured` 并长期生效。文件头写明完整依据与行为。
  * ~~改 `home/.config/waybar/modules.jsonc`：`pulseaudio` 的 tooltip 改为「输出：{desc} {volume}% / 输入：{source_desc} {format_source}」~~ **已于同日回滚**：负责人 2026-09-18 指出 Waybar 属呈现层、不应由本任务改动（回滚前经 SIGUSR2 重载 + JSONC 检查确认无损，回滚后 `git diff -- home/.config/waybar/` 为空、`check_toml_jsonc.py` 仍通过）。麦克风状态改由 `wpctl get-volume @DEFAULT_AUDIO_SOURCE@` / pavucontrol 查看；若将来仍要在 Waybar 显示，按本条记录的 `{format_source}` 生效条件重新应用即可。
  * live 侧（不入库，属本机状态）：内置声卡切到 `output:analog-stereo+input:analog-stereo`；内置麦克风音量设 30%；用 `pw-metadata -n default 0 default.configured.audio.sink '{}'` 清掉过期默认设备（`state-default-nodes.lua` 的 store 钩子随即把 `default-nodes` 状态文件清空）。

  验证方法与结果：
  * **规则机制实测**：先把同一条规则临时指向 `alsa_output\.pci-.*`，重启 wireplumber 后 `wpctl inspect @DEFAULT_AUDIO_SINK@` 的 `priority.session` 由 1009 变 **700**（证明 `update-props` 能覆盖监视器算出的优先级、且 `priority.driver` 未被改动）；换成最终 USB 规则再重启，恢复 1009，journal 无配置报错。
  * **麦克风**：`pw-record` + `ffmpeg volumedetect`（录音时静音输出以免混入扬声器声）在 30% 增益下 mean **−37.6dB** / Max **−19.3dB**，无削波；跨两次 `wireplumber` 重启后软件音量、硬件增益（Capture 61 / Boost 0）、duplex profile、默认输入设备均保持（`default-routes`/`default-profile` 落盘）。
  * **过期默认设备**：清理后 `default-nodes` 状态文件为空、`wpctl status` 的 Settings 段不再列出该设备、当前默认输出（内置）不受影响，重启 wireplumber 后仍为空。
  * **Waybar**：`python3 tests/config/check_toml_jsonc.py` JSONC 解析通过；`pkill -SIGUSR2 waybar` 重载后进程存活、journal 无 fmt/配置报错。
  * 附测：内置麦克风对本机扬声器是正常**声学**串扰（30% 播放音量下 440Hz 定频在麦克风里 Max −23.3dB，输出静音后降到 −38.2dB），不是电路回环问题。

  剩余风险：① **USB 声卡的实际接管行为在重启前无法验证**——运行内核 7.2.4 的模块树已被内核升级删除，`snd-usb-audio` 加载不了，任何 USB 声卡现在都不生成声卡（见"已知但暂不处理的问题"系统侧条目）；重启到 7.2.6 后应按「插 USB 声卡不抢默认、蓝牙仍接管」复核一次。② 内置麦克风 30% 增益存在本机状态文件里，换机或清 `~/.local/state/wireplumber` 后会回到 100%（=+60dB 必削波）需重调；用 `device.routes.default-source-volume` 全局下调会波及蓝牙/USB 麦克风，未采用。③ 过程中出现过一次「profile 切换后首次改源音量时输出音量被一并写成同值」，随后用切 profile、改音量、静音往返四项操作均无法复现，暂记备查。④ 音频回滚核查时另外查明：**Waybar 配色（`colors.css` → `style.runtime.css`）随每次壁纸切换由 matugen 重生成**，而 `random-api-wallpaper.timer` 单元本身就是「每 8 分钟切换 API 随机壁纸」（`OnUnitActiveSec=8min`，9/13 实测 44 次、9/14 57 次），因此栏的整套配色每 8 分钟变一次属**既有设计**，非缺陷——负责人 2026-09-18 确认保持现状；排查时若见配色突变先查该 timer，不要再误判为 Waybar 配置被改动。

  > 附：本次一并核实的 Waybar 侧事实（供后人参考，未产生仓库改动）：`custom/cava` 在**无音频播放**时输出的是静态条（cava.sh 设计：空闲不启动 cava、零轮询），看起来像"频谱卡住"，有播放时会自动恢复；waybar 的 `pulseaudio` 模块只渲染默认输出，`format-source*` 需在 `format`/`tooltip-format` 中引用 `{format_source}` 才生效。

~~[x] P6-2 修复 P5-3 引入的 divider 字形丢失（Waybar 尖角分隔符变直边）~~ — Agent: Trae CN / trae-agent-0918, 日期: 2026-09-18；修改: `home/.config/waybar/modules-dividers.jsonc`（4 处 `format` 恢复字形，其余零改动）；验证: 逐项码点复核 + JSONC 解析 + 引用闭环 + 实机截图比对

  现象（仓库负责人报告）：Waybar 的分隔符由尖角变成平直边界（"变成了 |"）。定位：`modules-dividers.jsonc` 中有 **4 个仍被 config.jsonc 引用的定义 `format` 是空字符串**——`custom/left_div#7`、`custom/left_div#8`、`custom/right_div#5`、`custom/right_div#6`；空 format 的模块不绘制任何字形，该位置只剩相邻模块背景之间的直边（窗口标题左右两侧首当其冲，正是负责人看到的位置）。

  根因（git 实证，非推测）：commit `fc82100`（**P5-3，2026-09-18 00:03:32**）在删除 7 个零引用定义时，把上述 4 个仍在引用的定义的 `format` 一并写成了空串——该提交 diff 中可见 `- "format": "<字形>"` → `+ "format": ""` 的 4 组替换；父版本里这 4 个字形分别是 **U+E0B2**（left#7/#8）与 **U+E0B0**（right#5/#6）。属批量编辑时 PUA 私有区字形被吞掉（肉眼不可见，极易漏检）。

  修复：按父版本恢复这 4 个字形（`git diff` 为 4 增 4 删，无其它改动）；另全仓扫描确认没有其它模块的 format 被清空。

  验证：14 个 divider 逐项打印码点全部有字形（left 组 U+E0B2、right 组 U+E0B0）；`python3 tests/config/check_toml_jsonc.py` 通过；引用闭环 14 引用 = 14 定义；`pkill -SIGUSR2 waybar` 重载后截图比对——**修复前**窗口标题左侧是直边（无字形），**修复后**恢复为指向右侧的尖角（深色块延伸成箭头），符合 `#custom-right_div.5` 的配色意图。附带核实：该类分隔符的配色规则（`.5`/`.11` 等数字 class 选择器）仍有 16 条被 GTK4 判为 "Expected a valid selector" 而失效，但**不影响尖角形状**，且扩展名重命名方案（P2-8）曾按负责人要求回滚（`769cf62`），本次不动。

  剩余风险: 无（纯字形恢复，不涉及行为）。提醒后人：改这个文件后务必用码点复核（本次即用 `python3` 逐项打印 U+ 码点），不要只靠肉眼——PUA 字形在终端/编辑器里可能显示为空或与相邻字形混淆。

~~[x] P6-3 撤销 P6-1 的 USB 输出优先级压制规则（回归上游默认），并修掉内置声卡卡在不可用耳机路由的问题~~ — Agent: Trae CN / trae-agent-0921, 日期: 2026-09-21；修改: 删除 `home/.config/wireplumber/wireplumber.conf.d/50-audio-policy.conf` 及空目录（唯一仓库侧改动）；验证: 见下（优先级 700→1109 实测 + 路由/默认设备复核 + stow 预演 + journal 无配置报错）

  背景（负责人 2026-09-21 报告"有线耳机插上不自动切换，须手动从扬声器切"）：该耳机是 KTMicro Z2 USB 声卡（内核日志 22:21:08 接入新设备）。根因是 **P6-1 那条规则本身**——它把 USB 输出压到 `priority.session=700`（重启前实测），低于内置 1009，USB 输出无法再自动抢默认；而 Z2 的自然优先级是 **1109**（`priority.driver` 一直是 1109，未被规则改动）。排查中另查明一个既有状态问题：内置声卡（ALC256）的播放路由卡在 `analog-output-headphones`，而 ALSA 插孔状态是 `Front Headphone Jack=off`（该口未插东西），即路由停在一条 `available=no` 的路由上；按上游 `linking-utils.haveAvailableRoutes()`（`scripts/lib/linking-utils.lua:377-386`，由 `default-nodes/rescan.lua:110-114` 调用）该 sink 会被**剔除出默认设备候选**——内置扬声器既不出声、也无法被自动选为默认（这也解释了当时默认为何落在 Z2 上）。负责人拍板：USB 耳机要"插上就自动切"，按"不必要/徒增复杂度即优化掉"处理，故整个规则撤销而非缩窄。

  改动：
  * 删除 `home/.config/wireplumber/wireplumber.conf.d/50-audio-policy.conf`（P6-1 新增的唯一仓库侧音频配置）与其空目录：USB 输出回归自然优先级（USB 模拟 **1109** > 蓝牙 **1010** > 内置 **1009**），USB 耳机插上即自动接管，不再需要任何自定义规则；`~/.config/wireplumber` 是 stow 折叠链，仓库目录删除后该链悬空（见剩余风险 ②）。
  * live 侧（不入库，属本机状态）：`wpctl clear-default` 清掉排查期间临时钉的 `default.configured.audio.sink=Z2`——规则删除后 Z2 靠自然 1109 即接管，该钉成冗余（清后 `wpctl status` 的 Settings 段为空）；`pactl set-sink-port alsa_output.pci-0000_00_1f.3.analog-stereo analog-output-speaker` 把内置声卡路由从不可用耳机口切回扬声器口。

  验证方法与结果：
  * **规则确已移除**：重启 wireplumber 后 Z2 sink `priority.session` 由 **700 → 1109**（与自然值一致）；默认输出仍为 Z2（自然排序所得，非 configured 指定）；Settings 段为空。
  * **内置声卡**：`Route = analog-output-speaker (avail=unknown)`、`pactl` 报 `Active Port: analog-output-speaker` → 该 sink 恢复为合法默认候选，拔掉 Z2 后有回落目标。
  * **无配置报错**：重启后 journal 仅剩既有的 libcamera SPA 插件告警（与本次无关）；服务 active、NRestarts=0、单进程。
  * **部署与旁路**：`stow -n -d ~/dotfiles -t ~ home` 预演退出码 0、无冲突；输入侧未受影响（默认输入仍为 Z2 单声道，P6-1 的设计保留）。
  * 判断依据留档：近 30 天 `-71` 枚举失败计数为 0（本机 journal 仅保留当日，样本有限）；USB 掉线重连史见 P6-1 条目。

  剩余风险：
  ① **Jieli 无线接收器失去压制**：它是另一台 USB 音频设备，P6-1 记录有 30 秒级掉线重连/`-71` 枚举失败史。若它插着时出现默认设备乱跳，把 `monitor.alsa.rules` 的匹配缩窄到 `alsa_output\.usb-Jieli.*` 即可恢复保护（原文件可从 `git show 039f79b` 取回）。
  ② **悬空软链需人工清理**：本机 Agent 沙箱不允许写 `~/.config`，`~/.config/wireplumber` 现为指向已删除目录的悬空链（功能无影响：wireplumber 读取不存在的目录不报错），请负责人执行一次 `rm ~/.config/wireplumber`。→ **已闭环（2026-10-06）**：ZCode CLI 实测本机沙箱可写 `~/.config`，已 `rm` 清除，`stat` 确认路径不存在、wireplumber 服务仍 active。
  ③ 真实"插拔 USB 耳机自动切换"未端到端复测（需负责人拔插一次确认）；机制由自然优先级保证（1109/1010/1009）。
  ④ 重启 wireplumber 时上游会按状态文件复原各路由音量（本次内置声卡 40%→34%），属 `state-routes` 既有行为，非本次改动引入。
  ⑤ 附带线索：内置 3.5mm 孔的路由曾停在"已拔出的耳机口"而未自动切回，提示该卡插孔事件链可能不灵；将来若用 3.5mm 耳机发现同样不自动切，按此线索排查（与本次 USB 场景无关）。

~~[x] P6-4 swayidle 超时注释与实际数值对齐~~ — Agent: ZCode CLI / zcode-20261006, 日期: 2026-10-06；修改: `home/.config/niri/scripts/swayidle.sh` 仅 3 行行尾注释（跟随负责人 09-22 auto 提交的手调 600/1000/1500，注释仍是旧时长；另顺平 SCREEN 行的注释列对齐）；验证: `bash -n` 通过、`git diff` 确认无行为改动。同批收尾：P6-3 风险 ② 的悬空软链已由本 Agent 清理（见上）。

## P7 任务：壁纸下载脚本源池分层与去重补强（2026-10-06）

来源：仓库负责人审阅 `random-anime-wallpaper.sh` 时提出三点：① paiii / yande / xl0408 / horosama / mwm-pc 五个源"尽量少用"；② 确认下载是否有哈希去重、不希望重复下载同一张图；③ 顺带详细 review。

~~[x] P7-1 源池低频分层 + 去重补强（超分原图哈希墓碑 + 去重覆盖手工精选图）+ 修复 -S 指定保底源报"未知源"~~ — Agent: ZCode CLI / zcode-20261006, 日期: 2026-10-06；修改: `home/.config/scripts/random-anime-wallpaper.sh`（唯一改动文件）；验证: `bash -n`、`shellcheck -S error`、假 HOME 沙箱端到端 16 项断言全过（见下）

  review 结论与改动：

  1. **去重现状（负责人问题 ② 的回答）**：有 sha256 去重（`check_download_result` 对比 `.wall_hashes` 增量缓存，重复即换下一源），但实证存在两个漏放通道——
     * 日志统计（845 行，约 55 次成功下载）：去重命中 **0 次**、超分 **37 次**（67%）。超分产物替换原图后，原图哈希随文件删除从"按现存文件重建"的 `.wall_hashes` 中淘汰，同一张图下次再被抽到时去重必然漏放（二次超分后库内还会出现两张内容相同的超分图）。
     * 图库 241 张中 **56 张**为手工精选/旧命名图（非 `wall_*`），不在去重覆盖内，下载图与之撞图不被拦截。
     * 改动：新增 `.removed_hashes` 原图哈希墓碑（超分成功即登记原图哈希；去重时与 `.wall_hashes` 一并比对；超限 5000 行截断最旧）；`refresh_hash_cache` 扫描范围从 `wall_*` 扩为目录内全部非隐藏文件（含手工精选图）。
  2. **低频源分层（负责人问题 ①）**：新增 `LOW_PRIORITY_SOURCES=(paiii yande xl0408 horosama mwm-pc)`（负责人原话 "paili"/"mvm-pc" 按脚本源名映射为 paiii/mwm-pc；mwm-fj 是 mwm-pc 同站姊妹源，未被点名未动）。选源顺序分层：常规源（随机打乱、跳过最近使用 3 个）→ 低频源 → 保底源。常规池 15 个、扣最近后 ≥12，永远填满 `MAX_SOURCE_ATTEMPTS=3` 的尝试预算，故低频源在随机模式下实际几乎不会被轮到（效果等同移出轮换，但保留 `-S <name>` 强制入口与池内登记）；想偶尔轮到或彻底移除，改该数组即可。`-S` 强制低频/保底源均已实测可用。
  3. **顺带修复的既有 bug**：`-S alcy`（usage 明确列出的保底源）报"未知源"——`build_source_order` 的 -S 查找范围不含 `FALLBACK_SOURCE`；且强制源=保底源时函数尾部 `[ 条件 ] && echo` 短路为假后裸 `return` 把退出码 1 带出去（即使找到也判失败）。两处均修，两分支显式 `return 0`。
  4. **review 记录但不改的**：去重为字节级 sha256，同图以不同格式/重编码/元数据再次到达时无法识别（需感知哈希/pHash，见"已知但暂不处理"）；`KEEP_COUNT` 清理移出的图将来可能再入（符合"保留最近 1000 张"的语义）；重复图会消耗 3 次尝试预算（极端时本次失败，保底源在预算外兜底）。

  验证方法与结果：
  * `bash -n` + `shellcheck -S error` 通过。
  * 假 HOME + stub（curl/realesrgan/awww/notify-send）沙箱端到端 16 项 PASS：预置同图 → 各源全被拒（缓存去重）；首跑成功且超分 → 原图哈希入墓碑且 `.wall_hashes` 已无原图哈希 → 二跑同图被拒（墓碑去重，精确复现修复前漏放条件）；`-S alcy` 正常作为第 1 尝试；`build_source_order` 六态断言（随机分层 / 强制常规 / 强制低频 / 强制保底 / 未知源 rc=1 / 常规池清空退化全随机）。
  * 测试全程 `XDG_STATE_HOME` 隔离 + 真实日志行数哨兵复核。过程中发现并修正过一次脚手架漏配导致的真实日志污染（沙箱条目混入真实 log），已按边界截断恢复至原 845 行后重跑。

  剩余风险：① 墓碑/缓存均为路径无关的字节哈希，"同图不同字节"仍不可识别；② 低频源随机轮换命中率 ≈0 属预期（"尽量少用"的直接结果），可用 `grep '尝试 \[paiii\]' ~/.local/state/wallpaper/wallpaper.log` 观测。

## P8 任务：Chrome 原生 Wayland 收尾（2026-11-05）

来源：仓库负责人要求核实「Chrome 是否已是原生配置、只有密钥走 gnome」（2026-11-05 审计）。结论成立：`~/.config/chrome-flags.conf` 唯一有效 flag 是 `--password-store=gnome-libsecret`（其余为注释，wrapper `grep -v '^#'` 后只解析出这一个 token）；不加任何 ozone 参数启动实测落到 `ui/ozone/platform/wayland`；Secret Service 中存在 schema `chrome_libsecret_os_crypt_password_v2` 的 "Chrome Safe Storage" 条目。但审计同时暴露两处收尾遗漏，本批处理。

~~[x] P8-1 移除 `google-chrome.desktop` 与 chrome-flags.conf 的重复密钥 flag，并把该 desktop 文件收编进 stow~~ — Agent: WorkBuddy / wb-agent-1105, 日期: 2026-11-05；修改: 新增 `home/.local/share/applications/google-chrome.desktop`（原 live 手工副本收编，三个 `Exec` 去掉 `--password-store=gnome-libsecret`；密钥 flag 只留在 `~/.config/chrome-flags.conf`，由 `/usr/bin/google-chrome-stable` wrapper 统一注入，故终端与 nirinit 裸启动同样带 flag，不再依赖 desktop 条目）；验证: `desktop-file-validate` 通过（仓库路径与 live 软链路径各一次）、`diff live→仓库版` 仅 3 行 `Exec` 变化、`stow -n` 预演仅此一处冲突、`stow` 实跑建链成功、`xdg-mime query default x-scheme-handler/https|text/html` 仍返回 `google-chrome.desktop`、`grep -c password-store` 为 flags 1 / desktop 0

  剩余风险：① 该文件是系统 `google-chrome.desktop` 的手工精简副本（仅英文、`MimeType` 少了 `application/xhtml_xml`），Chrome 升级新增的 MimeType/Actions 不会自动合入，需人工比对；② `StartupWMClass=google-chrome` 取小写形态，与原生 Wayland 的 app_id 一致，若哪天退回 X11 需改回 `Google-chrome`。

~~[x] P8-2 修正 nirinit 的 Chrome `app_id` 映射大小写~~ — Agent: WorkBuddy / wb-agent-1105, 日期: 2026-11-05；修改: `home/.config/nirinit/config.toml` `[launch]` 段把 `"Google-chrome"` 改为小写 `"google-chrome"`（原生 Wayland 的 app_id，实测 `niri msg --json windows` 报 `google-chrome`；XWayland 客户端 niri 取 WM_CLASS class，对照当前聚焦的 WorkBuddy 报 `WorkBuddy` 可证），并保留大写形态作 X11 兜底、同步更新过时注释；验证: `tomllib` 解析通过（`[launch]`/`[skip]` 两键齐备、无未知字段）、按真实 app_id 精确匹配 `google-chrome` → `google-chrome-stable` 命中

  剩余风险：`~/.local/share/nirinit/session.json` 当前为空（每周期 1800s 才回写，属正常节奏），本次无法端到端复测恢复；若 XWayland 下 app_id 形态并非 `Google-chrome`，映射仍会失配。

## P10 任务：桌面动漫壁纸下载（2026-11-21）

~~[x] P10-1 排查重复壁纸并补强下载去重~~ — Agent: Codex Desktop / wallpaper-1121，日期 2026-11-21。图库 254 张中确认同图三版，SHA-256 各异。新增 `wallpaper-dedup.py`，增量缓存原图哈希和视觉指纹，沿用 `.removed_hashes`，记录最近 5000 张成功应用的原图。JSON 图源跳过已知的原图地址。验证通过 `bash -n`、`shellcheck -P SCRIPTDIR -x -S warning`、Python 编译检查、`niri validate` 和隔离 HOME 端到端测试，覆盖旧图重编码、超分、应用失败后重试、保底源与锁。已为当前图库建立索引。

~~[x] P10-2 验证并补充高清横屏二次元图源~~ — Agent: Codex Desktop / wallpaper-1121，日期 2026-11-21。新增 Elaina、妖狐、mtyqx、Konachan，每源抽样三张。修复 Wallhaven 抽到超范围页码和短列表空索引的问题。Wallhaven 常规源从满足分辨率条件的随机列表中选择收藏数至少 15 的作品，热门源取近一个月榜单首页。脚本在隔离 HOME 中以真实网络成功下载四个新源和两个 Wallhaven 源。按负责人选择，meimolihan 留作样图。

## 已知但暂不处理的问题

- `niri-pick` 有 5 条既有 ShellCheck 完整级别提示，涉及返回值、局部变量声明和翻译格式串。已将 P13 前后输出按规则及源代码逐项对比，仓库规定的错误级检查通过。留待独立整理该脚本时处理。

### P12 审查后续

- `[ ]` P12-8 核对屏幕共享和文件选择器后统一门户启动。Niri 配置直接运行 GNOME 门户，发行版的 D-Bus 描述也指向 systemd 用户服务。下一次独立 Niri 登录时分别验证浏览器共享屏幕、选择文件，再决定是否撤下手动启动。[Niri 门户说明](https://niri-wm.github.io/niri/Important-Software.html#portals)
- `[ ]` P12-9 区分 Niri 专用服务的启动与跨桌面启用。会话脚本已显式启动 5 个单元，裸 `--enable-units` 也可将它们挂入通用 `graphical-session.target`。验收应覆盖 Niri 和 KDE 分别登录时实际运行的服务与定时器。[Niri systemd 会话](https://niri-wm.github.io/niri/Example-systemd-Setup.html)

以下问题已在 2026-08-20 的 dotfiles 审查中确认，当前不在 Stow 链接修复范围内，后续按优先级处理，避免与本次部署修复混在一起：

~~[x] `stow -d ~/dotfiles -t ~ home` 曾整体中止、新增文件无法部署~~ — 2026-09-11 发现并同日由 P3-18 修复：在 `home/.stow-local-ignore` 增加 `\.config/waypaper/config\.ini$` 后冲突消失，stow 实跑补链成功。留档原文如下： 2026-09-11 由 WorkBuddy / wb-agent-0911 在 P3-16 期间发现：stow 预演报 `cannot stow dotfiles/home/.config/waypaper/config.ini over existing target .config/waypaper/config.ini since neither a link nor a directory`，随后 `All operations aborted`。原因是 P3-12 收编 waypaper 配置后，waypaper 运行时会用自身 schema 重写 `~/.config/waypaper/config.ini`（实测该文件已是 owner `mio` 的普通文件，且 `swww_transition_*` 五个字段被原样写回、`wallpaper` 路径也不同），链接因而断开。注意影响面：只要这一处冲突存在，**新增任何入库文件都无法用 stow 部署**（本次 P3-16 的 `config.toml` 只能按 stow 的相对链风格手工建链）。另 stow 预演还提示 `.config/scripts/wallpaper-lib.sh` 缺失待链。最终处理方式（2026-09-11，仓库负责人）：不采用 `--adopt`（会让 waypaper 的重写结果持续进入 git diff），改为让 stow **忽略**该文件——仓库内那份保留为"参考种子"，live 侧由 waypaper 自行维护。**遗留**：仓库副本与 live 会持续漂移且不再有链接关系，若将来 waypaper 配置需要随机器迁移，需另想办法（例如改名为 `.template` 由 setup 生成）。

- `[ ]` 会话快照无法区分同一应用的多个窗口：nirinit 的快照只记录 `app_id`（不含窗口标题等可区分标识），所以像"两个 VS Code 窗口"这种情况，P3-18 的智能跳过只能按 app_id 整体判断 —— 其中一个已经在跑时，另一个不会被补回来（2026-09-11 实测本机快照里 `code` 确有两条）。属 nirinit 数据结构层面的限制，非本仓库脚本能解决；若将来确实需要，只能跟上游或改用能记录标题的方案。
~~[x] nirinit `[launch]` 缺 VS Code 映射~~ — P8 期间发现，2026-11-21 由 Codex Desktop / components-1121 在 P11-3 修复。验证 `com.microsoft.VSCode.desktop` 的 `StartupWMClass` 对应 `code`。
- `[ ]` `~/.config/waypaper/config.ini` 现已退出 stow 管理（仅被忽略、仓库内保留为参考种子），其 live 副本与仓库副本会持续漂移且无链接关系，换机时该文件的配置不会自动带过去。见上方 waypaper 条目。
~~[x] 壁纸下载仅按 SHA-256 去重，同图换格式、重编码或换元数据时可能再次下载。~~ — P10-1 增加视觉指纹并用实图验证。
- `[ ]` 壁纸去重覆盖 `api-random-download` 下载目录和最近 5000 张成功下载记录，其他收藏目录另行维护。大幅裁剪或重调色、已从图库删除且早于保留历史的版本可能被当作新图。
~~[x] 统一 Node 版本管理器：`home/.config/zsh/integrations.zsh` 和 `home/.config/fish/conf.d/50-tools.fish` 仍同时初始化 `mise` 与 `fnm`，且文档与维护记录声明不一致。~~ — 2026-09-05 由 ZCode CLI / zcode-20260905 经 P3-13 闭环；最终拍板为统一 fnm（与本条目原建议的 mise 相反，负责人确认目前用不上 mise）；验证: fish -c 实测 + grep 无活跃 mise 初始化
- `[ ]` 统一脚本扩展名与解释器：`home/.config/niri/scripts/kbd-backlight-color.sh` 实际是 Fish 脚本；建议改名为 `.fish` 并同步调用方，避免 Bash/ShellCheck 误报。
  > 2026-09-14 P4 补充：改名被 sudoers 依赖阻塞——脚本经 `sudo -n (status filename) $argv`（kbd-backlight-color.sh:14）以自身绝对路径提权，`/etc/sudoers.d/kbd-backlight-color` 的 NOPASSWD 白名单钉死了 `.sh` 路径；改名须 root 协同改 sudoers，属高风险区暂缓，当前靠 shebang 解释执行、功能正常。
- `[ ]` 拆分 Stow 包：当前 `home/` 一次部署全部 Shell、Niri、主题和可选功能；建议拆分 `home-core`、`home-niri`、`home-dev`、`home-theme` 等按需部署的包。
- `[ ]` 分离通用配置与主机配置：审查 `output.kdl` 的显示器参数、NVIDIA/Clevo/触控板配置，以及 `autostart/stop-niri-session-services.desktop` 中的 `/home/mio` 绝对路径。
- `[ ]` 简化 Shell 工具链：在 Zinit/Fisher、fzf/Atuin、carapace、Starship 等重复能力中明确主方案，减少启动时网络访问和运行时初始化。
  > 2026-09-05 拍板（仓库负责人）：zsh 与 fish 为并列主力 shell，双 shell 是有意设计，不作为遗留移除；Node 版本管理统一 fnm、mise 移出 shell 初始化（P3-13 执行，Node 子项就此闭环，本条目其余重复能力收敛继续保留）。
~~[x] 将 `packages/pkglist.generated.txt` 与 foreign 快照明确标记为当前机器快照；默认 bootstrap 应优先使用精简 profile，避免新机器安装当前机器的全部软件。~~ — Codex Desktop / audit-1121，2026-11-21。P9-3，默认 core，快照显式选择。
- `[ ]` 审查 Matugen、动态壁纸、GTK/Fcitx5 定时主题和 Niri/Systemd 双重生命周期，明确基础功能与可选增强功能的边界。
~~[x] 清理未使用或疑似遗留脚本（`niri_auto_blur_bg.sh` 与 `waybar/scripts/old-longshot.sh` 均已确认零调用方并于 2026-09-02 删除）~~ — 2026-09-05 由 ZCode CLI / zcode-20260905 补充清理 live 侧悬空软链后闭环；验证: `tests/stow/integration.sh`
~~[x] 复核 `home/.gitconfig` 中当前工作区新增的 `safe.directory = *`；通用配置不应默认信任所有 Git 仓库。~~ — Agent: ZCode CLI / zcode-20260905, 日期: 2026-09-05；已实际删除（P3-3）；验证: `git config --global --list`
~~[x] shell init 缓存目录属主为 root，缓存自愈机制已失效~~ — 2026-09-14 由 ZCode CLI / zcode-20260914 经 P4 审计复核关闭：`~/.cache/zsh/init` 与 `~/.cache/fish/init` 实测属主均已为 `mio:mio`（2026-09-12 重建），无需 sudo；zsh 缓存正常命中；fish 侧"每次重建"的真正根因是 P4-1 修复的 `_cached_init` 条件反转 bug（与属主无关），已同日修复。留档原文：`~/.cache/zsh/init/` 与 `~/.cache/fish/init/`（含 atuin/carapace/starship 等缓存文件）曾为 `root:root`（755/644），`mio` 只读不可写，疑似此前某次 Agent 会话以 root 身份、`HOME=/home/mio` 跑过交互 shell 所致（2026-09-12 由 WorkBuddy / wb-agent-0912 在 Atuin 共享历史审计中发现）。
~~[x] 扩充真实 HOME 场景的 Stow/Setup/Uninstall 测试，覆盖普通文件冲突、断链、动态生成文件和无 Wayland/可选依赖场景。~~ — Codex Desktop / audit-1121，2026-11-21。P9-1、P9-2、P9-15，隔离 HOME 覆盖对应场景。

以下为 2026-09-14 P4 体检新增记录（均为低风险记录项或需 sudo 的负责人待办）：

~~[x] bootstrap.sh 的 niri profile 缺 niri-clip 安装步骤~~ — 2026-09-17 负责人拍板：**不处理**。niri-clip 为 cargo 自装二进制（`~/.cargo/bin`），换机时手动 `cargo install` 即可，不为单件工具扩 bootstrap 逻辑。（原发现留档：niri-clip 无 pacman 属主，被 niri-clip.service、Mod+V（binds.kdl）、waybar 剪贴板模块三处依赖。）
- `[ ]` 需 sudo 的系统侧待办（负责人执行，本机 Agent 无 sudo；2026-09-14 深查后更新）：
  - 包缓存 25G 的根因已查明：**paccache.timer 从未启用**（Arch 默认 preset 即 disabled，无 override）。执行 `sudo paccache -rk2 && sudo systemctl enable --now paccache.timer`（一次性清到每包留 2 份 + 每周自动清理）；
  - `sudo journalctl --vacuum-size=200M`（当前 745M）；
  - 9 个孤儿包已逐个画像：**Required By 与 Optional For 全部为 None**（`realesrgan-ncnn-vulkan-bin` 主包是显式安装、非孤儿，壁纸超分依赖它），删除无功能影响；`sudo pacman -Rns asar cmark-gfm gcc15 hyprwayland-scanner kd-bin-debug libayatana-indicator qpdf svt-hevc realesrgan-ncnn-vulkan-bin-debug`（两个 -debug 仅在需要调试 kd/realesrgan 崩溃时才有价值）；
  - 5 个 pacnew/pacsave 待 `sudo pacdiff` 合并：locale.gen.pacnew、pacman.d/mirrorlist.pacnew、tpm2-tss 两个 json.pacnew、xdg/fuzzel/fuzzel.ini.pacsave；
  - 可选：`sudo pacman -S --needed usbutils reflector`（本机连 lsusb 都没有；mirrorlist 421 条 Server 未收敛，reflector 可收敛到 10-20 条）；
  - 可选提速开机：`/etc/default/grub` 的 `GRUB_TIMEOUT=8` 是 systemd-analyze 里 loader 7.3s 的来源（引导器实为 **GRUB 2.14** 非 systemd-boot）；`GRUB_DEFAULT=saved` + `GRUB_SAVEDEFAULT=true` 已记住上次选择，可降到 `GRUB_TIMEOUT=2` 后 `grub-mkconfig -o /boot/grub/grub.cfg`，双系统选择不受影响（开机按 Esc 仍可进菜单）。
  - 2026-09-17 新增：**NVIDIA 时钟锁策略部署**（修空闲降频导致的窗口/工作区动画掉帧；根因已实测确认——手动 `sudo nvidia-smi -pm 1 && sudo nvidia-smi -lgc 1500,3105` 后掉帧消失，驱动侧 Persistence Mode=Disabled + DynamicPowerManagement=3 导致空闲降到 ~800MHz，同类上游问题见 niri issue #2516）。策略：**仅当 AC 供电且 niri 会话在运行**时 `-lgc 1200,3105`（下限 1200 为功耗/丝滑折中，负责人指定），其余情况（电池 / KDE 等其他 DE / 未登录）`-rgc` 解锁，两操作均幂等；udev 规则负责电源插拔的即时触发，niri 登录/退出/切 DE/唤醒由 60s timer 兜底重评估（udev 只在电源事件时触发，光靠它做不到"切到 KDE 撤锁"）。配置已于 2026-09-17 由 ZCode CLI 交付，待负责人执行（Agent 无 sudo）：

    ```bash
    # 0) 若建过此前消息里无条件开机锁的 nvidia-lock-clocks.service，先撤掉（未建过则此两行无效）
    sudo systemctl disable --now nvidia-lock-clocks.service 2>/dev/null
    sudo rm -f /etc/systemd/system/nvidia-lock-clocks.service

    # 1) 策略脚本：AC + niri 会话 → 锁 1200-3105；其余 → 解锁（均幂等）
    sudo tee /usr/local/sbin/nvidia-clock-lock >/dev/null <<'EOF'
    #!/bin/bash
    # NVIDIA 时钟锁策略执行器（由 nvidia-clock-reapply.service 触发）
    # AC 供电且 niri 会话运行时锁 SM 时钟下限（修空闲降频动画掉帧）；
    # 电池 / KDE 等其他 DE / 未登录时不锁（-rgc 只撤销残留锁，无副作用）。
    ac=0
    for f in /sys/class/power_supply/*/online; do
        [[ -e $f && "$(<"$f")" == 1 ]] && ac=1
    done
    ni=0
    pgrep -x niri >/dev/null && ni=1
    if [[ $ac == 1 && $ni == 1 ]]; then
        /usr/bin/nvidia-smi -lgc 1200,3105 && act=lock || act=lock-failed
    else
        /usr/bin/nvidia-smi -rgc && act=unlock || act=unlock-failed
    fi
    logger -t nvidia-clock-lock "ac=$ac niri=$ni -> $act"
    EOF
    sudo chmod 755 /usr/local/sbin/nvidia-clock-lock

    # 2) udev 规则：电源插拔即时触发重评估（是否真锁由脚本判断）
    sudo tee /etc/udev/rules.d/99-nvidia-clock-lock.rules >/dev/null <<'EOF'
    # NVIDIA 时钟锁：电源状态变化时触发 nvidia-clock-reapply.service
    # 仅当 AC + niri 会话同时满足才会真正锁频（判断在脚本内）
    ACTION=="change", SUBSYSTEM=="power_supply", ATTR{online}=="1", TAG+="systemd", ENV{SYSTEMD_WANTS}+="nvidia-clock-reapply.service"
    ACTION=="change", SUBSYSTEM=="power_supply", ATTR{online}=="0", TAG+="systemd", ENV{SYSTEMD_WANTS}+="nvidia-clock-reapply.service"
    EOF
    sudo udevadm control --reload

    # 3) 重评估服务 + 兜底定时器（覆盖开机、登录/退出 niri、切 KDE、唤醒）
    sudo tee /etc/systemd/system/nvidia-clock-reapply.service >/dev/null <<'EOF'
    [Unit]
    Description=Re-evaluate NVIDIA GPU clock lock (AC + niri session policy)

    [Service]
    Type=oneshot
    ExecStart=/usr/local/sbin/nvidia-clock-lock
    EOF
    sudo tee /etc/systemd/system/nvidia-clock-reapply.timer >/dev/null <<'EOF'
    [Unit]
    Description=Periodically re-evaluate NVIDIA GPU clock lock

    [Timer]
    OnBootSec=45
    OnUnitActiveSec=60
    AccuracySec=15

    [Install]
    WantedBy=timers.target
    EOF
    sudo systemctl daemon-reload

    # 4) 启用：持久模式服务（替代手敲 -pm 1）+ 兜底定时器
    sudo systemctl enable --now nvidia-persistenced.service nvidia-clock-reapply.timer

    # 5) 立即重评估一次并查看决策日志
    sudo systemctl start nvidia-clock-reapply.service
    journalctl -t nvidia-clock-lock -n 3 --no-pager
    ```

    验证：`nvidia-smi --query-gpu=clocks.sm --format=csv,noheader -l 3`（AC + niri 下应恒 ≥1200）；拔电源数秒内应回落 <1200、插回立即回升；登录 KDE 后 `journalctl -t nvidia-clock-lock` 应显示 `niri=0 -> unlock`。当前手动锁的 1500 会在首次重评估时被改写为 1200，无需重启。回滚：`sudo systemctl disable --now nvidia-clock-reapply.timer nvidia-persistenced.service && sudo rm -f /usr/local/sbin/nvidia-clock-lock /etc/udev/rules.d/99-nvidia-clock-lock.rules /etc/systemd/system/nvidia-clock-reapply.service /etc/systemd/system/nvidia-clock-reapply.timer && sudo udevadm control --reload && sudo systemctl daemon-reload`。
- ~~[x] `~/.cache/kit-deb-data.tar.xz`（410M）与 `~/.cache/aur-probe/data.tar.xz`（372M）无主遗留~~ — 2026-09-14 由 ZCode CLI / zcode-20260914 查明身份并经负责人批准删除：aur-probe/data.tar.xz 为 **Trae CN 的 deb 数据层**（AUR 探测一次性遗留）、kit-deb-data.tar.xz 为 **WorkBuddy Electron 应用的 deb 数据层**（kd-bin 相关探测遗留）；全盘 grep（~/Projects、shell 历史）无引用方；验证: `~/.cache` 5.8G → 5.1G。
- ~~[x] ydotool.service enabled 但不在 systemd-user-units.txt~~ — 2026-09-14 由 ZCode CLI / zcode-20260914 停用闭环：grep 全配置确认零调用方（仅 2026-05 的 VSCode 本地历史草稿出现过，早已弃用；waybar/脚本/niri 配置无引用），unit 属 ydotool 系统包非仓库管理；执行 `systemctl --user disable --now ydotool.service`；验证: is-active=inactive、is-enabled=disabled；回退方式 `systemctl --user enable --now ydotool.service`。
- `[ ]` 内核/硬件层噪音（每次唤醒必现，非桌面配置问题，仅记录）：内存温度传感器 `spd5118 PM: failed to resume async: error -6`（DDR5 传感器内核驱动已知问题，无害）；`usb 1-1 error -71` 已定位为一只 **Jieli 方案无线键鼠 USB 接收器**（idVendor=3654 idProduct=4a55，Intel xHCI 1 号口，非摄像头/蓝牙），30 秒周期性"枚举失败→power cycle→重连→掉线"循环，软件侧无解（-71=EPROTO），物理换 USB 口或换接收器即可验证；蓝牙 A2DP 唤醒后 connect failed 属 audio-resume-guard 自愈重启 wireplumber 的伴生噪音。
- `[ ]` 安全记录：9/14 18:31:24 `pam_unix(sudo:auth): auth could not identify password for [mio]`、22:52:02 `FAILED SU (to root) mio on pts/3`；前后（22:09~23:53）均有正常 sudo session，若均为负责人本人（输错密码/取消）可忽略，否则建议核对 pts/3 对应的终端来源。
- `[ ]` 备份缺口（建议项）：btrfs（/@ 与 /@home，compress=zstd:3,ssd,discard=async）当前**没有任何快照**——timeshift 已安装但从未初始化（无 systemd unit、无 /timeshift 目录），snapper 未装。是否启用由负责人决定；启用前不建议做大规模系统改动。
- `[ ]` **运行内核的模块树缺失 → USB 音频全部不可用**（2026-09-18 P6-1 排查实测）：运行内核 `7.2.4-zen2-1-zen`，但 `/lib/modules/` 只剩 `7.2.6-arch2-1` 与 `7.2.6-zen2-1-zen`（内核升级后未重启，旧模块树已被删除），`modinfo -n snd-usb-audio` 报 `Module not found`、`/proc/modules` 无 `snd_usb_audio` → **任何 USB 声卡/USB 耳麦都不会生成声卡**（实测 KTMicro Z2 的 AudioClass 接口无驱动绑定、`/proc/asound/cards` 只有内置与 NVIDIA，`aplay -l` 无 USB 卡）。这是"插上有线声卡没反应"的直接原因，且不止影响音频：本次启动期间**任何未加载的内核模块都无法再加载**。处理：**重启进入 7.2.6**（无需 sudo）；重启后建议复核 `modinfo -n snd-usb-audio` 可解析、插 USB 声卡能生成 sink/source、并复核 P6-1 的 USB 规则效果。另记录：Jieli（1-1，3654:4a55）与 KTMicro Z2（1-3，f122:f113）都仍有枚举/掉线记录（今日 Jieli 112 条、KTMicro 20 条；P4 已判定为硬件侧，换 USB 口/线验证）。
- `[ ]` 蓝牙耳机 A2DP 传输偶发失败（P6-1 现场记录，未复现）：2026-09-18 07:27:28 `pw.node: (bluez_output.84_AC_60_74_A6_E3.1-176) running -> error` + `spa.bluez5: Failure in Bluetooth audio transport /org/bluez/hci0/dev_84_AC_60_74_A6_E3/fd0`，与同期 USB 枚举风暴（07:26:54–07:27:51）时间重叠；9/17 20:22 与 9/14 21:51 另有 `a2dp-sink profile connect failed: Protocol not available`、HFP `Connection refused (111)`/`Transport endpoint is not connected (107)`（后者与 `bluetooth.autoswitch-to-headset-profile=true` 的麦克风保持行为有关，负责人拍板保持默认）。属"耳机已连但无声"的现场证据，需耳机在手时用 `journalctl -f` 实时复现定位。
- `[ ]` baidunetdisk 9/13 连续 4 次 SIGSEGV/SIGTRAP：`coredumpctl info` 显示崩在 `upload_service` 线程处理 `baiduyunguanjia://evoked-download` 深链（SEGV_MAPERR，无符号栈），属上游 Electron 客户端 bug，本地无可修项，等更新或改用网页版。
- `[ ]` 系统参数核查结论（无需改动，留档）：vm.swappiness=60 + zram0 zstd 16G（priority 100，实际用 1.2G→压缩后 306M）+ NVMe swap 30G 兜底（priority -1）属合理配置；pacman.conf 已有 Color、ParallelDownloads=5、DownloadUser=alpm；fstrim.timer 正常每周触发；启动 27.2s 中 firmware 11.4s + loader 7.3s 占 2/3，userspace 仅 6.0s 无可优化空间（critical-chain 无异常慢单元）。
~~[x] cava `theme = 'your-theme'` 占位行~~ — 2026-09-17 负责人拍板"以 matugen 取色为主"，当日由 ZCode CLI / zcode-20260917 执行：`home/.config/cava/config` 的该行转为注释态并注明拍板与恢复方法（固定主题可随时取消注释换 themes/ 下主题名）；已 `pkill cava` 由 cava.sh 自愈拉起使配置生效；matugen 模板输出目标核实为 `~/.config/cava/themes/matugen`（经 config 顶部 include 消费）。`themes/solarized_dark`、`themes/tricolor` 为备用主题文件，保留未删。
- `[ ]` Shell 工具链的其余候选待定。包括 fnm 的会话初始化、forgit 与 fzf 插件的取舍，以及已入库插件的 Fisher 管理方式。gh、uv 的按需补全已在 P12-7 完成。
~~[x] `__pycache__` 未被 .gitignore 忽略（P5-5 期间实测）：在仓库内跑 `python3 -m py_compile home/.config/niri/scripts/*.py` 会生成 `home/.config/niri/scripts/__pycache__/`（未跟踪文件），且 `stow` 会把它当仓库内容一并部署到 `~/.config`。本次生成的目录已删除、未改动 .gitignore 以免扩大范围；建议后续补一条 `__pycache__/` 规则（CI 为全新 checkout，暂不受影响）。~~ — Codex Desktop / audit-1121，2026-11-21。P9-1 复查时 Git 已忽略缓存，现已补齐 Stow 排除和部署测试。


### P9 审查后续

- `[?]` P9-16（高）背光脚本保留旧版 sudo 回退。系统管理员需核实旧授权是否仍指向用户可写文件，并迁移到受限设备权限或由 root 管理的入口。验收时检查系统规则和实体快捷键。
~~[x] P9-17 外部 aur-local 脚本缺失或不可执行时跳过定时检查~~ — Agent: Codex Desktop / components-1121，日期 2026-11-21。修改 `aur-local-check.service`、`tests/config/check-units.sh`、`HOW.md`。用 `systemd-analyze --user condition` 验证缺失、不可执行与可执行三种状态，17 个用户单元通过 verify。
- `[ ]` P9-18（中）桌面录屏、实际休眠唤醒及跨 Wayland socket 的验证沿用 P0-4、P0-5 和 P1-5。应在可中断的图形会话内执行，记录启动、停止和恢复结果。

## 协作前置检查

创建本计划时，工作区已有以下修改，后续 Agent 不得擅自还原：

```text
M  home/.config/Code/User/settings.json
M  home/.config/niri/output.kdl
M  home/.config/zsh/.zshrc
?? home/.config/fish/conf.d/fnm.fish
```

建议在开始并行开发前，先由仓库负责人决定这些修改是：

1. 保留并单独提交；
2. 放入某个任务；
3. 还原；
4. 放入本地 overlay，不进入通用仓库。

## Definition of Done

一个任务只有同时满足以下条件，才可以改成删除线完成状态：

- 代码或文档修改已完成；
- 任务范围内的验证命令通过；
- 没有覆盖其他 Agent 的修改；
- 没有新增密钥或机器私有数据；
- 本文已记录 Agent、日期、修改文件和验证结果；
- 如果存在已知限制，已写入“已知但暂不处理的问题”。
