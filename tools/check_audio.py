#!/usr/bin/env python3
"""Lists clips the app needs but are missing, clips nothing uses, and duplicate clips.
Usage: python tools/check_audio.py"""
import hashlib, json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
need = {e["filename"] for e in json.loads((ROOT / "tools/voice_manifest.json").read_text(encoding="utf-8"))["entries"]}
have = {p.name: p for p in (ROOT / "assets/audio").glob("*.mp3")}

print(f"Needed: {len(need)}   Present: {len(have)}\n")
missing = sorted(need - set(have))
print(f"MISSING ({len(missing)}):"); [print("  ", n) for n in missing]
unused = sorted(set(have) - need)
print(f"\nUNUSED ({len(unused)}):"); [print("  ", n) for n in unused]
groups = {}
for n, p in have.items():
    groups.setdefault(hashlib.sha256(p.read_bytes()).hexdigest(), []).append(n)
dups = [sorted(v) for v in groups.values() if len(v) > 1]
print(f"\nDUPLICATES ({len(dups)} group(s), identical files):")
for g in dups: print("  ", " = ".join(g))
