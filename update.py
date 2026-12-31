"""Steam Deck pack updates. Only the pack is replaced, never the runtime or saves."""
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import sys
import tempfile
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parent
API = "https://api.github.com/repos/VictimAutopsy/Starling/releases/"
PACK = "Starling.pck"
HEADER = struct.pack("<4sIIII", b"GDPC", 4, 4, 7, 2)


def fetch(endpoint, binary=False):
    req = Request(API + endpoint, headers={
        "User-Agent": "Starling-Deck",
        "Accept": "application/octet-stream" if binary else "application/vnd.github+json",
    })
    return urlopen(req, timeout=8 if binary else 3)


def latest():
    with fetch("latest") as response:
        return json.loads(response.read(1024 * 1024))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_atomic(path, text):
    with tempfile.TemporaryDirectory(dir=path.parent) as temp:
        stage = Path(temp) / "new"
        stage.write_text(text)
        stage.chmod(0o600)
        os.replace(stage, path)


def apply(root, release):
    pack = root / PACK
    state = root / ".harbor-release"
    tag = release["tag_name"]
    if release["draft"] or release["prerelease"] or not re.fullmatch(r"harbor-\d+-\d+", tag):
        return "Skipped unofficial release"
    # The Atlas preview shipped before a public release and has no local state.
    if tag == "harbor-1-1" and pack.exists():
        return "Waiting for a newer release than Harbor 1.1"
    rid = int(release["id"])
    if state.exists() and rid < int(state.read_text()) and pack.exists():
        return "Already current"
    asset, = [a for a in release["assets"] if a["name"] == PACK]
    size = int(asset["size"])
    checksum = asset["digest"]
    if not 1024 < size <= 256 * 1024**2 or not re.fullmatch("sha256:[a-f0-9]{64}", checksum):
        raise ValueError("Invalid release metadata")
    if pack.exists() and "sha256:" + digest(pack) == checksum:
        write_atomic(state, str(rid))
        return "Already current"
    else:
        with tempfile.TemporaryDirectory(dir=root) as temp:
            staged = Path(temp) / PACK
            with fetch("assets/" + str(int(asset["id"])), True) as response:
                with staged.open("wb") as output:
                    while chunk := response.read(262144):
                        if output.tell() + len(chunk) > size:
                            raise ValueError("Oversized pack")
                        output.write(chunk)
                    output.flush()
                    os.fsync(output.fileno())
            with staged.open("rb") as f:
                if f.read(len(HEADER)) != HEADER:
                    raise ValueError("Incompatible Godot runtime")
            if staged.stat().st_size != size or "sha256:" + digest(staged) != checksum:
                raise ValueError("Incomplete or corrupt download")
            if pack.exists():
                backup = Path(temp) / "backup"
                try:
                    os.link(pack, backup)
                except OSError:
                    # Some SD cards lack hard links.
                    shutil.copyfile(pack, backup)
                os.replace(backup, root / "Starling.previous.pck")
            os.replace(staged, pack)
    write_atomic(state, str(rid))
    return "Installed " + tag


def main():
    with (ROOT / ".harbor-lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if sys.argv[1:] == ["--rollback"]:
            previous = ROOT / "Starling.previous.pck"
            if not previous.exists():
                raise ValueError("No previous pack available")
            (ROOT / "updates.off").touch()
            os.replace(previous, ROOT / PACK)
            (ROOT / ".harbor-release").unlink(missing_ok=True)
            return "Previous pack restored. Updates paused."
        if (ROOT / "updates.off").exists():
            return "Updates paused"
        return apply(ROOT, latest())


if __name__ == "__main__":
    try:
        print(main())
    except Exception as exc:
        print("Update skipped.", type(exc).__name__, getattr(exc, "code", ""))
        sys.exit(1)
