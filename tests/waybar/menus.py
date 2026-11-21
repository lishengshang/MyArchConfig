#!/usr/bin/env python3
"""Run actual Waybar click commands against a temporary home and harmless desktop tools."""

import json
from pathlib import Path
import runpy
import shutil
import subprocess
import tempfile

REPO = Path(__file__).resolve().parents[2]
SOURCE = REPO / "home/.config"
strip_jsonc = runpy.run_path(str(REPO / "tests/config/check_toml_jsonc.py"))["strip_jsonc"]
MODULES = json.loads(strip_jsonc((SOURCE / "waybar/modules.jsonc").read_text()))


def main():
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        config = root / ".config"
        niri = config / "niri/scripts"
        niri.mkdir(parents=True)
        (config / "niri/config.kdl").write_text('screenshot-path "~/Pictures/screenshots/%s.png"\n')
        (niri / "powermenu").symlink_to(SOURCE / "niri/scripts/powermenu")
        (config / "waybar").symlink_to(SOURCE / "waybar")
        cargo = root / ".cargo/bin"
        cargo.mkdir(parents=True)
        commands = root / "bin"
        commands.mkdir()
        for name in ("awk", "bash", "cat", "cut", "date", "grep", "ls", "mkdir", "sed",
                     "sha1sum", "sleep", "stat", "tail"):
            (commands / name).symlink_to(shutil.which(name))
        env = dict(HOME=tmp, PATH=str(commands), LANG="C.UTF-8")
        calls = root / "calls"
        replies = root / "replies"
        menus = root / "menus"

        def tool(name, body):
            path = commands / name
            path.write_text("#!/bin/sh\n" + body + "\n")
            path.chmod(0o755)
            return path

        def reply(*choices):
            calls.write_text("")
            menus.write_text("")
            replies.write_text("\n".join(choices) + "\n")

        def click(module, button="on-click"):
            subprocess.run(["/bin/sh", "-c", MODULES[module][button]], env=env,
                           check=True, timeout=5)

        tool("fuzzel", '''cat >> "$HOME/menus"
IFS= read -r answer < "$HOME/replies" || exit 1
tail -n +2 "$HOME/replies" > "$HOME/next"
cat "$HOME/next" > "$HOME/replies"
test -n "$answer" || exit 1
printf '%s\\n' "$answer"''')
        tool("niri", '''if test "$1 $2 $3 $4" = "msg action spawn --"; then
    shift 4; exec "$@"
fi
echo "niri $*" >> "$HOME/calls"
if test "$3" = screenshot-screen; then echo new-image > "$HOME/image"; fi''')
        tool("kitty", '''while test "$#" -gt 0; do
    if test "$1" = -e; then shift; exec "$@"; fi
    shift
done
exit 2''')
        tool("NetworkManager", 'test "$1" = --print-config && cat "$HOME/network.conf"')
        tool("systemctl", '''case "$1" in
    is-active) exit 0 ;;
    *) echo "systemctl $*" >> "$HOME/calls" ;;
esac''')
        tool("nmtui", 'echo nmtui >> "$HOME/calls"')
        impala = tool("impala", 'echo impala >> "$HOME/calls"')
        backend = root / "network.conf"
        for key, expected in (("wifi.backend=iwd", "impala"),
                              ("# wifi.backend=iwd", "nmtui"),
                              ("wifi.backend=iwd\n[device-other]\nwifi.backend=wpa_supplicant", "nmtui")):
            backend.write_text(f"[device]\n{key}\n")
            reply()
            click("network")
            assert calls.read_text().strip() == expected
        backend.write_text("[device]\nwifi.backend=iwd\n")
        impala.unlink()
        reply("联网工具")
        click("custom/actions")
        assert calls.read_text().strip() == "nmtui"

        (cargo / "niri-clip").symlink_to(tool("clip", 'echo "clip $*" >> "$HOME/calls"'))
        for answer, expected in (("", ""), ("取消", ""), ("清空历史", "clip wipe")):
            reply(answer)
            click("custom/clipboard", "on-click-right")
            assert calls.read_text().strip() == expected
            assert menus.read_text().splitlines()[0] == "取消"

        reply("")
        click("custom/wlogout")
        assert "Hibernate" in menus.read_text() and not calls.read_text()
        for module, answer, expected in (("custom/reboot", "No", ""),
                                         ("custom/reboot", "Yes", "systemctl reboot"),
                                         ("custom/logout", "Yes", "niri msg action quit --skip-confirmation")):
            reply(answer)
            click(module)
            assert calls.read_text().strip() == expected
            assert menus.read_text().splitlines()[0] == "No"

        tool("wl-paste", 'cat "$HOME/image"')
        editor = tool("satty", 'cat > "$HOME/edited"')
        settings = root / ".cache/waybar-power-screenshot-sh"
        settings.mkdir(parents=True)
        (settings / "editor").write_text("swappy\n")
        (root / "image").write_text("old-image\n")
        env["SHOT_BACKEND"] = "niri"
        reply("Settings", "Screenshot tool: satty", "Back", "Back", "Fullscreen")
        click("custom/screenshot", "on-click-right")
        assert "swappy" not in menus.read_text() and "satty" in menus.read_text().splitlines()
        assert (root / "edited").read_text() == "new-image\n"
        editor.unlink()
        reply("Fullscreen")
        click("custom/screenshot", "on-click-right")
        assert calls.read_text().strip() == "niri msg action screenshot-screen"
        assert "Edit:" not in menus.read_text()
    print("MENUS_PASS: shared network panel, screenshot editors, clipboard and power confirmations")


if __name__ == "__main__":
    main()
