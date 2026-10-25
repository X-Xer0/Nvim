#!/usr/bin/env python3
"""Real-TUI smoke test: boot Neovim under a pty and quit cleanly."""
import os
import pty
import select
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEST_ROOT = os.path.join(os.environ.get("TMPDIR", "/tmp"), "nvim-minimal-e2e")
STATE = os.path.join(TEST_ROOT, "state")
CACHE = os.path.join(TEST_ROOT, "cache")
os.makedirs(STATE, exist_ok=True)
os.makedirs(CACHE, exist_ok=True)

env = os.environ.copy()
env["XDG_STATE_HOME"] = STATE
env["XDG_CACHE_HOME"] = CACHE
env["TERM"] = "xterm-kitty"
env["COLORTERM"] = "truecolor"

pid, fd = pty.fork()
if pid == 0:
    os.chdir(ROOT)
    os.execvpe("nvim", ["nvim", "tests/fixtures/hello.cpp"], env)

captured = b""


def drain(seconds):
    global captured
    end = time.time() + seconds
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.1)
        if not r:
            continue
        try:
            chunk = os.read(fd, 65536)
        except OSError:
            return False
        if not chunk:
            return False
        captured += chunk
    return True


try:
    # Let the UI paint, then ask Neovim to quit through its normal command line.
    drain(1.5)
    os.write(fd, b":q\r")
    deadline = time.time() + 12
    while time.time() < deadline:
        done, status = os.waitpid(pid, os.WNOHANG)
        if done == pid:
            code = os.waitstatus_to_exitcode(status)
            if code == 0:
                print("e2e OK: TUI started and exited cleanly")
                sys.exit(0)
            print(captured.decode("utf-8", "replace"))
            print(f"e2e failed: nvim exited {code}", file=sys.stderr)
            sys.exit(1)
        drain(0.2)
except Exception as exc:  # noqa: BLE001
    print(f"e2e failed: {exc}", file=sys.stderr)
    try:
        os.kill(pid, 9)
    except OSError:
        pass
    sys.exit(1)

print(captured.decode("utf-8", "replace"))
print("e2e failed: timeout", file=sys.stderr)
try:
    os.kill(pid, 9)
except OSError:
    pass
sys.exit(1)
