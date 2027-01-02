"""Call Roblox Studio's MCP server from the command line.

python src/studio/mcp.py list                         list tools and their arguments
python src/studio/mcp.py call TOOL '{"a": 1}'         call one tool
python src/studio/mcp.py luau FILE.luau               run a Luau file in the open place
python src/studio/mcp.py shot NAME X,Y,Z X,Y,Z [LOOK] photo from a camera position, looking at a point, lit as day, dusk, gloom, night or office
Images are saved to renders/. Photos take turns through a lock file, because all callers share one viewport.
"""
import ctypes
import ctypes.wintypes
import base64
import json
import os
import queue
import subprocess
import sys
import threading
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TIMEOUT = float(os.environ.get("STUDIO_TIMEOUT", "120"))


class Studio:
    def __enter__(self):
        home = Path(os.environ["LOCALAPPDATA"]) / "Roblox"
        self.p = subprocess.Popen(["cmd.exe", "/c", ".\\mcp.bat"], cwd=home, stdin=subprocess.PIPE,
                                  stdout=subprocess.PIPE, encoding="utf-8")
        self.q, self.n = queue.Queue(), 0
        threading.Thread(target=self._read, daemon=True).start()
        self.request("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                    "clientInfo": {"name": "shortvideo", "version": "1"}})
        self._send({"jsonrpc": "2.0", "method": "notifications/initialized"})
        self.id = None
        for _ in range(20):  # Studio takes a few seconds to join a freshly started server
            text = self.call("list_roblox_studios", {})["content"][0]["text"]
            found = json.loads(text)["studios"]
            if found:
                self.id = found[0].get("id") or found[0].get("studio_id")
                print("STUDIO", found, file=sys.stderr)
                break
            time.sleep(1)
        return self

    def __exit__(self, *_):
        self.p.stdin.close()  # the server exits on EOF; Studio itself is untouched
        try:
            self.p.wait(5)
        except subprocess.TimeoutExpired:
            self.p.kill()

    def _read(self):
        for line in self.p.stdout:
            self.q.put(line)
        self.q.put(None)

    def _send(self, msg):
        self.p.stdin.write(json.dumps(msg) + "\n")
        self.p.stdin.flush()

    def request(self, method, params):
        self.n += 1
        self._send({"jsonrpc": "2.0", "id": self.n, "method": method, "params": params})
        end = time.time() + TIMEOUT
        while True:
            try:
                line = self.q.get(timeout=max(0.1, end - time.time()))
            except queue.Empty:
                raise SystemExit(f"{method}: no answer in {TIMEOUT:.0f}s")
            if line is None:
                raise SystemExit(f"{method}: Studio's server closed the connection")
            try:
                msg = json.loads(line)
            except ValueError:
                continue
            if msg.get("id") == self.n:
                if "error" in msg:
                    raise SystemExit(f"{method}: {msg['error']}")
                return msg["result"]

    def call(self, tool, args):
        for _ in range(15):  # the link drops briefly when another caller exits; nothing ran, so retrying is safe
            r = self.request("tools/call", {"name": tool, "arguments": args})
            if not any("No Roblox Studio instances" in c.get("text", "") for c in r.get("content", [])):
                break
            time.sleep(1)
        return r


def show(result, tag):
    for i, c in enumerate(result.get("content", [])):
        if c["type"] == "image":
            out = ROOT / "renders" / f"{tag}-{i}.{c.get('mimeType', 'image/png').split('/')[-1]}"
            out.parent.mkdir(exist_ok=True)
            out.write_bytes(base64.b64decode(c["data"]))
            print("IMAGE", out)
        else:
            print(c.get("text", c))
    if result.get("isError"):
        sys.exit(1)


def unminimise():
    """Studio's photos are blank while it is minimised; put it back behind the other windows, without taking focus."""
    user = ctypes.windll.user32
    hwnd = ctypes.wintypes.HWND

    @ctypes.WINFUNCTYPE(ctypes.c_bool, hwnd, ctypes.wintypes.LPARAM)
    def each(h, _):
        title = ctypes.create_unicode_buffer(200)
        user.GetWindowTextW(hwnd(h), title, 200)
        if title.value.endswith("- Roblox Studio") and user.IsIconic(hwnd(h)):
            user.ShowWindow(hwnd(h), 4)  # SW_SHOWNOACTIVATE
            user.SetWindowPos(hwnd(h), hwnd(1), 0, 0, 0, 0, 0x13)  # to the bottom; no move, resize or focus
            time.sleep(1.5)
        return True
    user.EnumWindows(each, 0)


class CameraLock:
    path = ROOT / "renders" / ".camera.lock"

    def __enter__(self):
        self.path.parent.mkdir(exist_ok=True)
        while True:
            try:
                os.close(os.open(self.path, os.O_CREAT | os.O_EXCL))
                unminimise()
                return
            except FileExistsError:
                try:
                    if time.time() - self.path.stat().st_mtime > 60:
                        self.path.unlink(missing_ok=True)
                except OSError:
                    pass
                time.sleep(0.5)

    def __exit__(self, *_):
        self.path.unlink(missing_ok=True)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    mode = sys.argv[1]
    with Studio() as s:
        if mode == "list":
            for t in s.request("tools/list", {})["tools"]:
                print(f"## {t['name']}\n{t.get('description', '')}\n{json.dumps(t['inputSchema'].get('properties', {}))}\n")
        elif mode == "call":
            show(s.call(sys.argv[2], json.loads(sys.argv[3]) if len(sys.argv) > 3 else {}), sys.argv[2])
        elif mode == "shot":
            name, eye, look = sys.argv[2], *([float(v) for v in a.split(",")] for a in sys.argv[3:5])
            look_as = lambda n: s.call("execute_luau", {"datamodel_type": "Edit", "code": f'require(game.ReplicatedStorage.Looks)("{n}")'})
            with CameraLock():
                if sys.argv[5:]:
                    look_as(sys.argv[5])
                    time.sleep(1)
                show(s.call("screen_capture", {"datamodel_type": "Edit", "capture_id": name,
                                               "camera_position": eye, "look_at_position": look}), name)
                if sys.argv[5:]:
                    look_as("day")
        elif mode == "luau":
            with CameraLock():  # one job in Studio at a time
                show(s.call("execute_luau", {"datamodel_type": "Edit", "code": Path(sys.argv[2]).read_text(encoding="utf-8")}), "luau")
        else:
            raise SystemExit(__doc__)
