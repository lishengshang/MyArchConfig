#!/usr/bin/env python3
"""Render the repository's Matugen templates in a temporary home without app hooks."""

import json
import os
from pathlib import Path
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


def main():
    settings = tomllib.loads((PACKAGE / ".config/matugen/config.toml").read_text())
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

        cfg = ["[config]", "reload_apps = false"]
        outputs = []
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
        subprocess.run(["fuzzel", "--check-config"], env=env, check=True)
        print(f"THEME_PASS: 默认配色与 {len(outputs)} 个 Matugen 模板")


if __name__ == "__main__":
    main()
