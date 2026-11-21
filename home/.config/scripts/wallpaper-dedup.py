#!/usr/bin/env python3
"""Cache library fingerprints and remember images that were applied successfully."""

import base64
import hashlib
import json
import os
from pathlib import Path
import random
import shutil
import stat
import subprocess
import sys
import tempfile


INDEX_NAME = ".wallpaper-index.json"
HISTORY_LIMIT = 5000
THUMBNAIL_SIZE = 16
THUMBNAIL_BYTES = THUMBNAIL_SIZE ** 2 * 3
IMAGE_MIMES = {"jpeg", "png", "webp", "gif", "tiff", "bmp", "avif", "heic"}


def read_index(path):
    empty = {"files": {}, "history": []}
    try:
        index = json.loads(path.read_text(encoding="utf-8"))
        if (isinstance(index, dict) and isinstance(index.get("files"), dict)
                and isinstance(index.get("history"), list)):
            return index
    except FileNotFoundError:
        return empty
    except ValueError:
        pass
    print("壁纸去重索引损坏，将从图库重建", file=sys.stderr)
    return empty


def write_index(path, index):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, prefix=".wallpaper-index-",
                                     delete=False) as temp:
        try:
            json.dump(index, temp, separators=(",", ":"))
            temp.close()
            os.replace(temp.name, path)
        finally:
            Path(temp.name).unlink(missing_ok=True)


def sha256_file(path):
    digest = hashlib.sha256()
    with path.open("rb") as image:
        for block in iter(lambda: image.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def visual_fingerprint(path, magick):
    if not magick:
        return None

    # Keep a small RGB grid for comparison across formats and resizes.
    # The JPEG decoder can downsample up front, especially useful for the saved 2x copies.
    try:
        mime = subprocess.check_output(["file", "-b", "--mime-type", "--", path], text=True)
        if mime.strip().removeprefix("image/") not in IMAGE_MIMES:
            return None
        dimensions, _, pixels = subprocess.check_output(
            [magick, "-limit", "thread", "1", "-limit", "memory", "128MiB",
             "-limit", "map", "256MiB", "-limit", "disk", "512MiB",
             "-define", "jpeg:size=256x256", f"{path}[0]", "-auto-orient",
             "-format", "%w %h\n", "-write", "info:-", "-colorspace", "sRGB",
             "-background", "white", "-alpha", "remove", "-alpha", "off",
             "-thumbnail", f"{THUMBNAIL_SIZE}x{THUMBNAIL_SIZE}!", "-depth", "8", "rgb:-"],
            stderr=subprocess.DEVNULL, timeout=8,
        ).partition(b"\n")
        width, height = map(int, dimensions.split())
        if len(pixels) == THUMBNAIL_BYTES:
            return [width, height, base64.b64encode(pixels).decode("ascii")]
    except (subprocess.SubprocessError, ValueError):
        pass
    return None


def library_fingerprints(directory, cached, magick):
    files = {}
    for path in directory.iterdir():
        if path.name.startswith("."):
            continue
        try:
            info = path.lstat()
            if not stat.S_ISREG(info.st_mode):
                continue
            signature = [info.st_size, info.st_mtime_ns, info.st_ctime_ns]
            record = cached.get(path.name, {})
            if record.get("signature") != signature:
                record = {"signature": signature, "sha256": sha256_file(path),
                          "visual": visual_fingerprint(path, magick)}
            files[path.name] = record
        except FileNotFoundError:
            continue
    return files


def same_image(candidate, other):
    if not candidate or not other:
        return False
    width, height, pixels = candidate
    other_width, other_height, other_pixels = other
    ratio_a, ratio_b = width * other_height, other_width * height
    if abs(ratio_a - ratio_b) * 100 > 3 * max(ratio_a, ratio_b):
        return False

    pixels = base64.b64decode(pixels)
    other_pixels = base64.b64decode(other_pixels)
    if len(pixels) != THUMBNAIL_BYTES or len(other_pixels) != THUMBNAIL_BYTES:
        return False
    differences = [abs(a - b) for a, b in zip(pixels, other_pixels)]
    # Require close colors overall and few large changes. The latter keeps distinct
    # illustrations with the same white or dark background from matching.
    return (sum(differences) <= 3 * THUMBNAIL_BYTES
            and sum(d > 16 for d in differences) <= THUMBNAIL_BYTES // 20)


def check(directory, index_path, index, path, original_sha256, url):
    sha256 = sha256_file(path)
    hashes = {sha256, original_sha256}
    legacy_history = directory / ".removed_hashes"
    if legacy_history.exists() and hashes.intersection(legacy_history.read_text().splitlines()):
        print("重复壁纸（旧版原图 SHA-256）")
        return 1

    history = index["history"]
    for record in history:
        if hashes.intersection((record["sha256"], record["original_sha256"])):
            print("重复壁纸（下载历史 SHA-256）")
            return 1

    magick = shutil.which("magick") or shutil.which("convert")
    cached = index["files"] if index.get("magick") == magick else {}
    files = library_fingerprints(directory, cached, magick)
    if files != index["files"] or index.get("magick") != magick:
        index["files"] = files
        index["magick"] = magick
        write_index(index_path, index)

    for name, record in files.items():
        if record["sha256"] in hashes:
            print(f"重复壁纸（图库 SHA-256: {name}）")
            return 1

    visual = visual_fingerprint(path, magick)
    for name, record in files.items():
        if same_image(visual, record["visual"]):
            print(f"重复壁纸（视觉指纹: {name}）")
            return 1
    if any(same_image(visual, record["visual"]) for record in history):
        print("重复壁纸（下载历史视觉指纹）")
        return 1

    print(json.dumps({"sha256": sha256, "original_sha256": original_sha256,
                      "visual": visual, "url": url}, separators=(",", ":")))
    return 0


def main():
    directory, action, *args = sys.argv[1:]
    directory = Path(directory)
    index_path = directory / INDEX_NAME
    index = read_index(index_path)
    if action == "check":
        return check(directory, index_path, index, Path(args[0]), args[1], args[2])
    if action == "remember":
        index["history"] = [*index["history"], json.loads(args[0])][-HISTORY_LIMIT:]
        write_index(index_path, index)
        return 0
    if action == "pick":
        used = {record["url"] for record in index["history"]}
        choices = list(dict.fromkeys(url for line in sys.stdin
                                     if (url := line.strip()) and url not in used))
        if not choices:
            return 1
        print(random.choice(choices))
        return 0
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main())
    except OSError as error:
        print(error, file=sys.stderr)
        sys.exit(2)
