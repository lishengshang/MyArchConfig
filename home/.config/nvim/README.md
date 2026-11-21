# Neovim

这套配置使用 LazyVim，插件版本记录在 `lazy-lock.json`。首次启动需要 Git 和网络。已有 lazy.nvim 时，启动直接读取本地插件管理器。

首次下载失败时，交互式 Neovim 仍可编辑文件，`nvim --headless` 返回状态码 1。恢复网络后再次启动即可重试。

| 配置 | 位置 |
|---|---|
| 编辑选项和快捷键 | [lua/config/](lua/config/) |
| 插件与配色覆盖 | [lua/plugins/](lua/plugins/) |
| 插件版本 | [lazy-lock.json](lazy-lock.json) |

Matugen 生成配色文件 `generated.lua`。缺少配色时使用 Neovim 自带的 `habamax`。插件安装与锁文件操作见 [lazy.nvim 文档](https://lazy.folke.io/usage)。
