#!/usr/bin/env python3
"""Exercise the Waybar module with isolated package managers and a temporary cache."""

import contextlib
import fcntl
import json
import os
from pathlib import Path
import select
import shutil
import signal
import subprocess
import tempfile
import time

SCRIPT = Path(__file__).resolve().parents[2] / "home/.config/waybar/scripts/check-updates.sh"


def main():
    with tempfile.TemporaryDirectory() as temporary:
        root = Path(temporary)
        commands = root / "bin"
        runtime = root / "run"
        commands.mkdir()
        runtime.mkdir(mode=0o700)
        for name in ("bash", "cat", "date", "jq", "mkdir", "mktemp", "mv", "rm", "stat"):
            (commands / name).symlink_to(shutil.which(name))
        (commands / "sleep").write_text('#!/bin/sh\nexec /usr/bin/sleep 0.25\n')
        (commands / "flock").write_text('#!/bin/sh\necho wait >> "$HOME/locks"\nexec /usr/bin/flock "$@"\n')
        (commands / "sleep").chmod(0o755)
        (commands / "flock").chmod(0o755)
        for name in ("checkupdates", "paru"):
            tool = commands / name
            tool.write_text(f'''#!/bin/sh
echo {name} >> "$HOME/calls"
cat "$HOME/{name}.stdout"
cat "$HOME/{name}.stderr" >&2
exit "$(cat "$HOME/{name}.status")"
''')
            tool.chmod(0o755)
        cache = root / ".cache/shorin-check-arch-updates/updates.json"
        env = {"HOME": str(root), "PATH": str(commands), "XDG_RUNTIME_DIR": str(runtime)}

        def reply(tool, status, stdout="", stderr=""):
            for key, value in (("status", str(status)), ("stdout", stdout), ("stderr", stderr)):
                (root / f"{tool}.{key}").write_text(value)

        @contextlib.contextmanager
        def module():
            with (root / "module.log").open("a") as log:
                process = subprocess.Popen([SCRIPT], env=env, start_new_session=True,
                                           stdout=subprocess.PIPE, stderr=log, text=True)
            try:
                yield process
            finally:
                if process.poll() is None:
                    os.killpg(process.pid, signal.SIGTERM)
                process.wait(timeout=5)
                process.stdout.close()

        def read(process):
            assert select.select([process.stdout], [], [], 8)[0], "Waybar 未输出状态"
            return json.loads(process.stdout.readline())

        def check():
            with module() as process:
                return read(process)

        def expire():
            os.utime(cache, times=(1, 1))

        reply("checkupdates", 2)
        reply("paru", 1)
        assert check()["alt"] == "updated"
        calls = (root / "calls").read_bytes()
        assert check()["alt"] == "updated" and (root / "calls").read_bytes() == calls

        reply("checkupdates", 0, "repo 1 -> 2\n")
        reply("paru", 0, "aur 2 -> 3\n")
        expire()
        assert check()["text"] == "2"
        outputs = {p: p.read_bytes() for p in cache.parent.glob("updates*")}
        for name, status, output, error in (("paru", 1, "", "network error"),
                                            ("paru", 7, "partial\n", ""), ("paru", 7, "", ""),
                                            ("checkupdates", 1, "partial\n", "")):
            reply(name, status, output, error)
            expire()
            result = check()
            assert result.get("class") == "stale" and result["text"] == "2", result
            assert all(p.read_bytes() == data for p, data in outputs.items())
            reply(name, 0)

        many = ['pkg\t"quoted" & <tag> 1 -> 2'] + [f"pkg{i} 1 -> 2" for i in range(1, 68)]
        reply("checkupdates", 0, "\n".join(many) + "\n")
        expire()
        result = check()
        assert result["text"] == "68" and "18 more" in result["tooltip"]
        assert "pkg49 " in result["tooltip"] and "pkg50 " not in result["tooltip"]
        assert "&amp;" in result["tooltip"] and "&lt;tag&gt;" in result["tooltip"]

        # 并发启动时共用一次查询。先持锁，等两个实例都到达 flock 再放行。
        expire()
        (root / "locks").write_text("")
        calls = (root / "calls").read_text().count("checkupdates")
        with (runtime / "waybar-updates.lock").open("w") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            with module() as first, module() as second:
                deadline = time.monotonic() + 5
                while len((root / "locks").read_text().splitlines()) < 2:
                    assert time.monotonic() < deadline, "并发实例尚未到达锁"
                    time.sleep(0.01)
                fcntl.flock(lock, fcntl.LOCK_UN)
                assert read(first)["text"] == read(second)["text"] == "68"
        assert (root / "calls").read_text().count("checkupdates") == calls + 1

        cache.unlink()
        reply("checkupdates", 1, stderr="unavailable")
        assert check()["alt"] == "error" and not cache.exists()
        cache.write_text("{")
        assert check()["alt"] == "error"
        (commands / "paru").unlink()
        reply("checkupdates", 2)
        assert check()["alt"] == "updated"
        with module() as process:
            assert read(process)["alt"] == "updated"
            reply("checkupdates", 1)
            process.send_signal(signal.SIGUSR1)
            assert read(process).get("class") == "stale"
            reply("checkupdates", 0, "recovered 2 -> 3\n")
            assert read(process)["text"] == "1"
        print("WAYBAR_PASS: 缓存、失败保全、无更新、长列表、并发与重试")


if __name__ == "__main__":
    main()
