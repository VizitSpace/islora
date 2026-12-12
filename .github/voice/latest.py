#!/usr/bin/env python3
"""Writes voice-latest.json (read by ISLORA 1.8.2 and newer):

    python3 latest.py <voice.json of the release> <dir with the .latest files> <base url>

The engine and the speech models are taken from the first list as they are (those files are not
uploaded again). The newest voice packs and phrases are the *.latest.* files of this folder; each
entry says the name it is saved under (nadya-<lang>.pack, islora-voice-data.bin). voice.json itself
stays untouched for 1.8.0 and 1.8.1.
"""
import hashlib, json, os, struct, sys

first, d, base = sys.argv[1], sys.argv[2], sys.argv[3].rstrip("/")
old = json.load(open(first, encoding="utf-8"))
files = [f for f in old["files"] if f["kind"] in ("engine", "model")]


def entry(asset, name, **kw):
    p = os.path.join(d, asset)
    b = open(p, "rb").read()
    e = {"url": base + "/" + asset, "name": name, "size": len(b), "sha256": hashlib.sha256(b).hexdigest()}
    e.update(kw)
    return e, b[:8]


for lang in ("ru", "uk", "en", "de", "es", "pt", "zh"):
    e, head = entry("nadya-%s.latest.pack" % lang, "nadya-%s.pack" % lang, id="voice-" + lang, kind="voice", lang=lang, dir="packs")
    if head[:4] != b"ISLV" or struct.unpack("<I", head[4:8])[0] != 2:
        sys.exit("latest.py: nadya-%s.latest.pack is not sealed (ISLV v2)" % lang)
    files.append(e)
e, head = entry("islora-voice-data.latest.bin", "islora-voice-data.bin", id="data", kind="data", dir="data")
if head[:4] != b"ISLD":
    sys.exit("latest.py: islora-voice-data.latest.bin is not sealed")
files.append(e)
print(json.dumps({"version": 1, "files": files}, ensure_ascii=False, indent=1))
