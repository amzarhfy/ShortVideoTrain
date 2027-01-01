"""Save the work in case the PC crashes.

python src/studio/checkpoint.py             once
python src/studio/checkpoint.py --every 5   every 5 minutes until Studio closes

1. Copies Studio's newest recovery file (Studio writes one every 5 minutes) to backups/, keeping the last 12.
2. Commits every project file to the `checkpoints` branch and pushes it, leaving main and the working files alone.
To restore: open the newest backups/*.rbxl in Studio, or rebuild with the .luau files in src/studio/.
"""
import os
import shutil
import struct
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BACKUPS = ROOT / "backups"
AUTOSAVES = Path(os.environ["LOCALAPPDATA"]) / "Roblox/RobloxStudio/AutoSaves"
KEEP = 12


def instances(path):
    """Object count from the place file's header; 0 if the file is damaged."""
    head = path.read_bytes()[:24]
    return struct.unpack("<i", head[20:24])[0] if len(head) == 24 and head.startswith(b"<roblox!") else 0


def save_place():
    files = sorted(AUTOSAVES.glob("*.rbxl"), key=lambda p: p.stat().st_mtime)
    if not files:
        return "no recovery file from Studio yet"
    stamp = files[-1].stat().st_mtime
    out = BACKUPS / time.strftime("place-%Y%m%d-%H%M%S.rbxl", time.localtime(stamp))
    if not out.exists():
        BACKUPS.mkdir(exist_ok=True)
        tmp = out.with_suffix(".tmp")
        shutil.copy2(files[-1], tmp)
        if not instances(tmp):  # caught mid-write; the next round gets it
            tmp.unlink()
            return "recovery file not readable yet"
        tmp.replace(out)
        for old in sorted(BACKUPS.glob("place-*.rbxl"))[:-KEEP]:
            old.unlink()
    return f"{out.name}, {instances(out)} objects, {(time.time() - stamp) / 60:.0f} min old"


def git(*args, **env):
    return subprocess.run(["git", *args], cwd=ROOT, env=os.environ | env, capture_output=True, text=True, check=True).stdout.strip()


def save_files():
    index = git("rev-parse", "--path-format=absolute", "--git-path", "checkpoint-index")
    git("read-tree", "HEAD", GIT_INDEX_FILE=index)
    git("add", "-A", GIT_INDEX_FILE=index)
    tree = git("write-tree", GIT_INDEX_FILE=index)
    last = git("for-each-ref", "--format=%(objectname)", "refs/heads/checkpoints")
    if last and git("rev-parse", f"{last}^{{tree}}") == tree:
        return "files unchanged"
    parents = [a for p in dict.fromkeys([last, git("rev-parse", "HEAD")]) if p for a in ("-p", p)]
    commit = git("commit-tree", tree, *parents, "-m", time.strftime("Checkpoint %Y-%m-%d %H:%M"))
    git("update-ref", "refs/heads/checkpoints", commit)
    git("push", "-q", "origin", "refs/heads/checkpoints")
    return f"files pushed as {commit[:7]}"


def once():
    for name, job in (("place", save_place), ("files", save_files)):
        try:
            result = job()
        except (OSError, subprocess.CalledProcessError) as e:
            result = f"FAILED: {(getattr(e, 'stderr', '') or str(e)).strip()}"
        print(time.strftime("%H:%M"), name, "-", result, flush=True)


def studio_open():
    out = subprocess.run(["tasklist", "/FI", "IMAGENAME eq RobloxStudioBeta.exe", "/NH"], capture_output=True, text=True).stdout
    return "RobloxStudioBeta" in out


if __name__ == "__main__":
    once()
    if "--every" in sys.argv:
        minutes = float(sys.argv[sys.argv.index("--every") + 1])
        while studio_open():
            time.sleep(minutes * 60)
            once()
        print("Studio closed, stopping")
