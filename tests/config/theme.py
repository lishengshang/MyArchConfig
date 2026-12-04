#!/usr/bin/env python3
"""Render the repository's Matugen templates in a temporary home without app hooks."""

import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import tomllib

PACKAGE = Path(__file__).resolve().parents[2] / "home"


def home_path(path):
    relative = Path(path).relative_to("~")
    if ".." in relative.parts:
        raise ValueError(path)
    return relative


def terminal_colors(env):
    validation = subprocess.run(["ghostty", "+validate-config"], env=env, capture_output=True, text=True)
    assert validation.returncode == 0, validation.stdout + validation.stderr
    config = subprocess.check_output(["ghostty", "+show-config", "--changes-only"], env=env, text=True)
    kitty = subprocess.run(["kitty", "+runpy",
                            "import os; from kitty.config import load_config; "
                            "c = load_config(os.environ['XDG_CONFIG_HOME'] + '/kitty/kitty.conf'); "
                            "print(c.shell, c.background.as_sharp)"],
                           env=env, check=True, capture_output=True, text=True)
    assert "Could not find included config file" not in kitty.stderr, kitty.stderr
    shell, background = kitty.stdout.split()
    assert shell == "fish", shell
    return config.splitlines(), background


def main():
    matugen_dir = PACKAGE / ".config/matugen"
    configs = [tomllib.loads((matugen_dir / name).read_text()) for name in ("config.toml", "wallpaper.toml")]
    fixed_dark = {"waybar", "fuzzel", "mako", "niri"}
    assert fixed_dark <= configs[1]["templates"].keys()
    assert not fixed_dark.intersection(configs[0]["templates"])
    with tempfile.TemporaryDirectory() as directory:
        home = Path(directory)
        config = home / ".config"
        runtime = home / "run"
        runtime.mkdir(mode=0o700)
        env = {"PATH": os.environ["PATH"], "HOME": directory, "XDG_CONFIG_HOME": str(config),
               "XDG_CACHE_HOME": str(home / ".cache"), "XDG_RUNTIME_DIR": str(runtime)}
        fuzzel = config / "fuzzel"
        fuzzel.mkdir(parents=True)
        shutil.copyfile(PACKAGE / ".config/fuzzel/fuzzel.ini", fuzzel / "fuzzel.ini")
        (fuzzel / "colors.ini").touch()
        subprocess.run(["fuzzel", "--check-config"], env=env, check=True)

        for relative in ("ghostty/config", "kitty/kitty.conf"):
            target = config / relative
            target.parent.mkdir()
            target.symlink_to(PACKAGE / ".config" / relative)
        terminal_colors(env)

        waybar = config / "waybar"
        waybar.mkdir()
        for name in ("style.css", "fallback.css"):
            (waybar / name).symlink_to(PACKAGE / ".config/waybar" / name)
        reload_colors = PACKAGE / ".config/scripts/waybar-reload-colors.sh"
        stylesheet = waybar / "style.runtime.css"
        subprocess.run([reload_colors], env=env, check=True)
        style = stylesheet.read_text()
        assert style.startswith((waybar / "fallback.css").read_text())
        assert '@import "colors.css"' not in style
        used = set(re.findall(r"@(\w+)", style)) - {"define", "keyframes"}
        defined = set(re.findall(r"@define-color\s+(\w+)", style))
        assert used <= defined, used - defined
        initial_inode = stylesheet.stat().st_ino

        outputs = []
        for settings in configs:
            cfg = ["[config]", "reload_apps = false"]
            for name, template in settings["templates"].items():
                source = PACKAGE / home_path(template["input_path"])
                target = home / home_path(template["output_path"])
                target.parent.mkdir(parents=True, exist_ok=True)
                cfg.extend([f"[templates.{json.dumps(name)}]",
                            f"input_path = {json.dumps(str(source))}",
                            f"output_path = {json.dumps(str(target))}"])
                outputs.append(target)
            sandbox_config = home / "matugen.toml"
            sandbox_config.write_text("\n".join(cfg) + "\n")
            subprocess.run(["matugen", "--config", sandbox_config, "color", "hex", "#655988"],
                           env=env, check=True, stdout=subprocess.DEVNULL)
        for path in outputs:
            assert path.stat().st_size > 0, path
        subprocess.run([reload_colors], env=env, check=True)
        assert stylesheet.read_text().startswith((waybar / "colors.css").read_text())
        assert stylesheet.stat().st_ino == initial_inode
        ghostty, kitty = terminal_colors(env)
        ghostty_theme = (config / "ghostty/themes/Matugen").read_text().splitlines()
        assert next(line for line in ghostty_theme if line.startswith("background = ")) in ghostty
        kitty_theme = (config / "kitty/themes/matugen.conf").read_text().splitlines()
        assert f"background {kitty}" in [" ".join(line.split()) for line in kitty_theme]
        subprocess.run(["fuzzel", "--check-config"], env=env, check=True)
        print(f"THEME_PASS: Waybar、Fuzzel、Ghostty、Kitty 和 {len(outputs)} 个 Matugen 模板")


if __name__ == "__main__":
    main()
