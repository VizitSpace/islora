#!/usr/bin/env python3
"""Writes voice.json for the files in a folder: python3 manifest.py <dir> <base url>"""
import hashlib
import json
import os
import sys

d, base = sys.argv[1], sys.argv[2].rstrip("/")
MODELS = {"ru": "vosk-model-small-ru-0.22.zip", "uk": "vosk-model-small-uk-v3-small.zip",
          "en": "vosk-model-small-en-us-0.15.zip", "de": "vosk-model-small-de-0.15.zip",
          "es": "vosk-model-small-es-0.42.zip", "pt": "vosk-model-small-pt-0.3.zip",
          "zh": "vosk-model-small-cn-0.22.zip"}


def entry(name, **kw):
    p = os.path.join(d, name)
    h = hashlib.sha256(open(p, "rb").read()).hexdigest()
    e = {"url": base + "/" + name, "size": os.path.getsize(p), "sha256": h}
    e.update(kw)
    return e


files = [entry("islora-voice-engine-x64.zip", id="engine-x64", kind="engine", arch="x64", unzip=True, dir="engine",
               license="Apache-2.0 (Vosk)")]
for lang, name in MODELS.items():
    files.append(entry(name, id="model-" + lang, kind="model", lang=lang, unzip=True, strip=True, dir="models/" + lang,
                       license="Apache-2.0"))
    files.append(entry("nadya-%s.pack" % lang, id="voice-" + lang, kind="voice", lang=lang, dir="packs"))
# the phrases and commands of the assistant (sealed): new words without a new version of the program
if os.path.exists(os.path.join(d, "islora-voice-data.bin")):
    files.append(entry("islora-voice-data.bin", id="data", kind="data", dir="data"))
print(json.dumps({"version": 1, "files": files}, ensure_ascii=False, indent=1))
