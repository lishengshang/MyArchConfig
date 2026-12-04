#!/usr/bin/env python3
"""Exercise wallpaper requests and real Matugen renders in disposable homes."""

import configparser
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import time


CONFIG = Path(__file__).resolve().parents[2] / "home/.config"


def environment(home):
    for directory in ("bin", "run", ".cache", ".config/scripts", ".local/share"):
        (home / directory).mkdir(parents=True)
    return {
        "HOME": str(home),
        "PATH": f"{home / 'bin'}:{os.environ['PATH']}",
        "XDG_RUNTIME_DIR": str(home / "run"),
        "XDG_CONFIG_HOME": str(home / ".config"),
        "XDG_CACHE_HOME": str(home / ".cache"),
        "XDG_DATA_HOME": str(home / ".local/share"),
        "XDG_CURRENT_DESKTOP": "niri",
    }


def executable(path, body):
    path.write_text("#!/bin/sh\nset -eu\n" + body + "\n")
    path.chmod(0o755)


def run(env, script, *arguments):
    result = subprocess.run(
        [script, *arguments], env=env, capture_output=True, text=True, timeout=20
    )
    assert result.returncode == 0, result.stdout + result.stderr


def wallpaper(path, color):
    path.write_bytes(b"P6\n32 32\n255\n" + bytes.fromhex(color) * (32 * 32))


def theme(path):
    config = configparser.ConfigParser()
    config.read(path)
    return config


def check_render(home):
    env = environment(home)
    config = home / ".config"
    (config / "matugen/scripts").mkdir(parents=True)
    helper = "matugen/scripts/matugen-fcitx5.sh"
    (config / helper).symlink_to(CONFIG / helper)
    (config / "matugen/templates").symlink_to(CONFIG / "matugen/templates")
    for name in ("fcitx5-session-theme.sh", "waybar-reload-colors.sh"):
        (config / "scripts" / name).symlink_to(CONFIG / "scripts" / name)
    fcitx_config = config / "fcitx5/conf"
    fcitx_config.mkdir(parents=True)
    for name in ("classicui-niri.conf", "classicui-kde.conf"):
        (fcitx_config / name).symlink_to(CONFIG / "fcitx5/conf" / name)
    config_path = config / "matugen/config.toml"
    config_path.write_text(
        """[config]
reload_apps = false
[templates.swayosd]
input_path = '~/.config/matugen/templates/colors.css'
output_path = '~/.config/swayosd/colors.css'
"""
    )
    wallpaper_config = config_path.parent / "wallpaper.toml"
    wallpaper_config.write_text(
        """[config]
reload_apps = false
[templates.waybar]
input_path = '~/.config/matugen/templates/colors.css'
output_path = '~/.config/waybar/colors.css'
post_hook = 'bash ~/.config/scripts/waybar-reload-colors.sh'
[templates.fuzzel]
input_path = '~/.config/matugen/templates/fuzzel.ini'
output_path = '~/.config/fuzzel/colors.ini'
[templates.mako]
input_path = '~/.config/matugen/templates/mako-colors.conf'
output_path = '~/.config/mako/colors.conf'
[templates.niri]
input_path = '~/.config/matugen/templates/niri-colors.kdl'
output_path = '~/.config/niri/colors.kdl'
[templates.ghostty]
input_path = '~/.config/matugen/templates/ghostty-colors.conf'
output_path = '~/.config/ghostty/themes/Matugen'
"""
    )
    waybar = config / "waybar"
    waybar.mkdir()
    for name in ("style.css", "fallback.css"):
        (waybar / name).symlink_to(CONFIG / "waybar" / name)
    matugen = shutil.which("matugen")
    assert matugen, "matugen is required"
    env["REAL_MATUGEN"] = matugen
    executable(
        home / "bin/matugen",
        r"""for argument do
    case "$argument" in
        image|json) printf '%s\n' "$argument" >>"$HOME/matugen-calls"; break ;;
    esac
done
if [ "${MATUGEN_TEST_MANUAL:-}" = 1 ] && [ "${1:-}" = image ]; then
    set -- "$@" --source-color-index 1
fi
exec "$REAL_MATUGEN" "$@"
""",
    )
    executable(home / "bin/notify-send", "exit 0")
    executable(home / "bin/date", "echo 22")
    executable(
        home / "bin/busctl",
        r"""case " $* " in
    *" NameHasOwner s org.fcitx.Fcitx5 "*) echo 'b true' ;;
    *" ReloadAddonConfig s classicui "*)
        printf '%s\n' "$*" >>"$HOME/fcitx-reloads"
        if [ -e "$HOME/fail-reload" ]; then exit 7; fi
        ;;
    *) echo "unexpected busctl call: $*" >&2; exit 2 ;;
esac
""",
    )
    executable(
        home / "bin/fcitx5-remote",
        r'printf "%s\n" "$*" >>"$HOME/fcitx-remote-calls"; exit 2',
    )

    image = home / "壁纸 red.ppm"
    wallpaper(image, "ca242e")
    update = CONFIG / "scripts/matugen-update.sh"
    colors = waybar / "colors.css"
    style = waybar / "style.runtime.css"
    current = home / ".cache/.current_wallpaper"
    state = home / ".cache/matugen-strategy"
    last_applied = home / ".cache/matugen-update/last_wallpaper_path"
    profile = fcitx_config / "classicui.conf"
    output = home / ".local/share/fcitx5/themes"
    light = output / "Matugen-Light/theme.conf"
    dark = output / "Matugen-Dark/theme.conf"
    matugen_calls = home / "matugen-calls"
    reloads = home / "fcitx-reloads"
    terminal = config / "ghostty/themes/Matugen"
    swayosd = config / "swayosd/colors.css"
    dark_outputs = [colors, style, terminal, config / "fuzzel/colors.ini", config / "mako/colors.conf",
                    config / "niri/colors.kdl"]

    def dark_snapshot():
        return [(path.stat().st_mtime_ns, path.read_bytes()) for path in dark_outputs]

    run(env, update, "--appearance")
    assert not (state / "palettes").exists()
    run({**env, "XDG_CURRENT_DESKTOP": "KDE"}, update, image)
    assert not colors.exists() and not terminal.exists()

    run(env, update, "--cache-only", image)
    assert len(list((state / "palettes").glob("*.json"))) == 1
    assert matugen_calls.read_text().splitlines() == ["image"]
    assert not current.is_symlink()
    assert not any(path.exists() for path in (colors, style, last_applied, output, profile, reloads))

    run(env, update, "-f", image)
    original = colors.read_text()
    assert style.read_text().startswith(original)
    assert current.resolve() == image
    assert matugen_calls.read_text().splitlines().count("image") == 1
    assert "Theme=Matugen-Dark" in profile.read_text().splitlines()
    assert "UseDarkTheme=False" in profile.read_text().splitlines()
    assert theme(light)["Metadata"]["Name"] == "Matugen-Light"
    assert theme(dark)["Metadata"]["Name"] == "Matugen-Dark"
    assert (theme(light)["InputPanel"]["NormalColor"]
            != theme(dark)["InputPanel"]["NormalColor"])
    assert len(reloads.read_text().splitlines()) == 1

    colors.unlink()
    run(env, update, "-f", image)
    assert colors.read_text() == original
    assert style.read_text().startswith(original)
    assert matugen_calls.read_text().splitlines().count("image") == 1

    initial = image.stat()
    wallpaper(image, "0953ca")
    os.utime(image, ns=(initial.st_atime_ns, initial.st_mtime_ns + 1))
    assert image.stat().st_size == initial.st_size
    run(env, update, image)
    replacement = colors.read_text()
    assert replacement != original
    assert matugen_calls.read_text().splitlines().count("image") == 2
    assert len(reloads.read_text().splitlines()) == 3

    run(env, update, image)
    assert colors.read_text() == replacement
    assert len(reloads.read_text().splitlines()) == 3

    executable(home / "bin/date", "echo 12")
    dark_before = dark_snapshot()
    swayosd_dark = swayosd.read_text()
    run(env, update, "--appearance", image)
    assert swayosd.read_text() != swayosd_dark
    assert "Theme=Matugen-Light" in profile.read_text().splitlines()
    assert "UseDarkTheme=False" in profile.read_text().splitlines()
    assert len(reloads.read_text().splitlines()) == 4
    assert dark_snapshot() == dark_before

    # A changed template list should refresh the fixed outputs on an ordinary run.
    with wallpaper_config.open("a") as config_file:
        config_file.write("\n# Revised output layout\n")
    colors.write_text("stale colors\n")
    run(env, update, "--appearance", image)
    assert colors.read_text() == replacement
    assert style.read_text().startswith(replacement)
    assert len(reloads.read_text().splitlines()) == 4
    dark_before = dark_snapshot()
    run(env, update, "--appearance", image)
    assert dark_snapshot() == dark_before

    other_image = home / "another.ppm"
    wallpaper(other_image, "35ac38")
    fail_reload = home / "fail-reload"
    fail_reload.touch()
    result = subprocess.run([update, other_image], env=env, capture_output=True, timeout=20)
    assert result.returncode != 0, result.stdout + result.stderr
    assert current.resolve() == image and last_applied.read_text().strip() == str(image)
    fail_reload.unlink()
    run(env, update, image)
    assert colors.read_text() == replacement
    assert style.read_text().startswith(replacement)
    assert len(reloads.read_text().splitlines()) == 6
    assert not (home / "fcitx-remote-calls").exists()

    striped = home / "striped.ppm"
    stripes = ("ca242e", "0953ca", "35ac38", "8a2be2", "ffd355")
    striped.write_bytes(b"P6\n100 100\n255\n" + b"".join(bytes.fromhex(color) * 2000 for color in stripes))
    (state / "index_mode").write_text("random\n")
    run(env, update, striped)
    index_file = state / "current_index"
    first_index = index_file.read_text()
    run(env, update, striped)
    current_index = index_file.read_text()
    assert current_index != first_index

    terminal_before = (terminal.stat().st_mtime_ns, terminal.read_bytes())
    executable(home / "bin/date", "echo 22")
    run(env, update, "--appearance", striped)
    assert index_file.read_text() == current_index
    assert (terminal.stat().st_mtime_ns, terminal.read_bytes()) == terminal_before

    run({**env, "MATUGEN_TEST_MANUAL": "1"}, update, "-n", striped)
    assert not index_file.exists()
    terminal_before = (terminal.stat().st_mtime_ns, terminal.read_bytes())
    executable(home / "bin/date", "echo 12")
    run(env, update, "--appearance", striped)
    assert not index_file.exists()
    assert (terminal.stat().st_mtime_ns, terminal.read_bytes()) == terminal_before
    terminal.unlink()
    run(env, update, "--appearance", "-f", striped)
    assert terminal.read_bytes() == terminal_before[1]


def wait_for_calls(log, expected, timeout=12):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if log.exists():
            calls = log.read_text().splitlines()
            if len(calls) >= len(expected):
                assert calls == expected, calls
                return
        time.sleep(0.02)
    raise AssertionError(f"expected {expected!r}; found {log.read_text() if log.exists() else ''!r}")


def check_requests(home):
    env = environment(home)
    scripts = home / ".config/scripts"
    waypaper = home / ".config/waypaper/config.ini"
    waypaper.parent.mkdir()
    images = [home / f"{name} wall.png" for name in ("first", "discarded", "newest")]
    for image in images:
        image.touch()

    executable(home / "bin/pgrep", 'test "$3" = "-x" && test "$4" = niri')
    executable(
        scripts / "matugen-update.sh",
        r"""printf '%s|%s\n' "${1:-}" "${2:-}" >>"$HOME/updates"
while [ -e "$HOME/hold" ]; do sleep 0.02; done
if [ "${1:-}" = -f ] && [ -e "$HOME/fail-wallpaper" ]; then
    exit 7
fi
if [ -e "$HOME/fail-once" ]; then
    rm -- "$HOME/fail-once"
    exit 7
fi
""",
    )
    executable(scripts / "niri-set-overview-blur-dark-bg.sh", 'echo done >>"$HOME/blurs"')

    def submit(image):
        waypaper.write_text(f"wallpaper = {image}\n")
        run(env, CONFIG / "scripts/wallpaper-post-command.sh", "--force")

    def appearance():
        run(env, CONFIG / "scripts/wallpaper-post-command.sh", "--appearance")

    hold = home / "hold"
    log = home / "updates"
    blur_log = home / "blurs"
    expected = [f"-f|{images[0]}"]
    hold.touch()
    submit(images[0])
    daemon = CONFIG / "scripts/wallpaper-theme-daemon.sh"
    with (home / "daemon.log").open("w") as output:
        process = subprocess.Popen(
            [daemon], env=env, stdout=output, stderr=output, start_new_session=True
        )
        try:
            wait_for_calls(log, expected)
            submit(images[1])
            submit(images[2])
            appearance()
            hold.unlink()
            expected.append(f"-f|{images[2]}")
            wait_for_calls(log, expected)
            wait_for_calls(blur_log, ["done"] * 2)
            submit(images[2])
            expected.append(expected[-1])
            wait_for_calls(log, expected)
            wait_for_calls(blur_log, ["done"] * 3)
            (home / "fail-once").touch()
            submit(images[0])
            expected.extend([f"-f|{images[0]}"] * 2)
            wait_for_calls(log, expected)
            wait_for_calls(blur_log, ["done"] * 4)

            appearance()
            expected.append("--appearance|")
            wait_for_calls(log, expected)

            (home / "fail-wallpaper").touch()
            submit(images[2])
            expected.append(f"-f|{images[2]}")
            wait_for_calls(log, expected)
            appearance()
            expected.extend([f"-f|{images[2]}"] * 2 + ["--appearance|"])
            wait_for_calls(log, expected, timeout=25)
            wait_for_calls(blur_log, ["done"] * 5)
        finally:
            try:
                os.killpg(process.pid, signal.SIGTERM)
            except ProcessLookupError:
                pass
            process.wait(timeout=5)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        check_render(root / "render")
        check_requests(root / "requests")
    print("THEME_PASS: cache, force repair, content changes, ClassicUI, coalescing and retries")
