#!/usr/bin/env python3
"""Exercise the spectrum worker, a second bar and Pulse events without a sound server."""

import contextlib
import fcntl
import os
from pathlib import Path
import select
import signal
import subprocess
import tempfile
import time

SCRIPT = Path(__file__).resolve().parents[2] / "home/.config/waybar/scripts/cava.sh"
IDLE = "▁" * 10
FRAME = "▁▂▃▄▅▆▇█▁▂"


def line(process, expected, timeout=8):
    assert select.select([process.stdout], [], [], timeout)[0], f"timeout waiting for {expected}"
    value = process.stdout.readline().decode().strip()
    assert value == expected, (value, expected)


@contextlib.contextmanager
def worker(env):
    with subprocess.Popen([SCRIPT], env=env, stdout=subprocess.PIPE, bufsize=0,
                          start_new_session=True) as process:
        try:
            yield process
        finally:
            try:
                os.killpg(process.pid, signal.SIGTERM)
            except ProcessLookupError:
                pass
            process.wait(timeout=5)


def main():
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        env = dict(os.environ, LC_ALL="C", XDG_RUNTIME_DIR=tmp, PATH=f"{root}:{os.environ['PATH']}")
        events_path = root / "events"
        os.mkfifo(events_path)
        pactl = root / "pactl"
        pactl.write_text('''#!/bin/sh
cd "$XDG_RUNTIME_DIR" || exit 1
case "$*" in
    subscribe) exec cat events ;;
    "-f json list sink-inputs")
        echo query >> queries
        if test -e playing; then echo '[{"corked":false}]'; else echo '[]'; fi ;;
    "-f json list source-outputs")
        if test -s stream; then
            printf '[{"properties":{"application.process.id":"%s"}}]\\n' "$(cat stream)"
        else echo '[]'; fi ;;
    *) exit 2 ;;
esac
''')
        cava = root / "cava"
        cava.write_text('''#!/bin/sh
cd "$XDG_RUNTIME_DIR" || exit 1
echo "$$" > stream
test ! -e ignore-term || trap '' TERM
printf '0;1;2;3;4;5;6;7;0;1;\\n'
exec sleep 300
''')
        pactl.chmod(0o755)
        cava.chmod(0o755)

        with open(os.open(events_path, os.O_RDWR), "wb", buffering=0) as events:
            def event():
                events.write(b"Event 'change' on sink-input #1\n")

            with worker(env) as first, worker(env) as second:
                line(first, IDLE)
                line(second, IDLE)
                (root / "playing").touch()
                event()
                ready = select.select([first.stdout, second.stdout], [], [], 5)[0]
                assert len(ready) == 1, "only one bar should render"
                owner, standby = (first, second) if ready[0] == first.stdout else (second, first)
                line(owner, FRAME)
                stream = root / "stream"
                old_engine = int(stream.read_text())
                lock = root / "cava.sh.lock"
                engine_fds = Path(f"/proc/{old_engine}/fd").iterdir()
                assert not any(fd.readlink() == lock for fd in engine_fds), "Cava inherited the lock"

                # 音频仍在播放，但休眠让监控流消失。应重建进程并恢复输出。
                (root / "ignore-term").touch()
                stream.unlink()
                line(owner, FRAME)
                assert int(stream.read_text()) != old_engine
                # 新引擎忽略 TERM 时，暂停也应能返回空闲状态。
                (root / "playing").unlink()
                event()
                line(owner, IDLE)
                queries = (root / "queries").read_bytes()
                events.write(b"Event 'change' on client #2\n")
                time.sleep(1.2)
                assert (root / "queries").read_bytes() == queries

                (root / "playing").touch()
                event()
                line(owner, FRAME)
                old_engine = int(stream.read_text())
                # 模拟工作进程异常死亡，仅对测试进程发信号。
                owner.kill()
                owner.wait(timeout=3)
                line(standby, FRAME)
                assert int(stream.read_text()) != old_engine
                standby.terminate()
                standby.wait(timeout=3)
                with lock.open() as handle:
                    fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
    print("CAVA_PASS: frames, idle events, lost stream, FD ownership and second-output takeover")


if __name__ == "__main__":
    main()
