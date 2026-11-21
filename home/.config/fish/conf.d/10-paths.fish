# 与 environment.d/20-path.conf 保持相同顺序。fish_add_path 跳过不存在的目录。
fish_add_path --global --move \
    "$HOME/.local/bin" "$HOME/.local/share/uv/bin" "$HOME/.cargo/bin" "$HOME/.bun/bin"
