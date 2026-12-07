#!/usr/bin/env python3
"""Batch voice generator for Bailingu (standard library only).

Reads tools/voice_manifest.json and saves MP3 clips into assets/audio/.
Secrets come from environment variables, never from this file:
  ELEVENLABS_API_KEY   your ElevenLabs API key
  ELEVENLABS_VOICE_ID  the voice id you picked on the website

Examples:
  python tools/generate_voices.py --dry-run
  python tools/generate_voices.py
  python tools/generate_voices.py --only syl_ring.mp3 --force
  python tools/generate_voices.py --variants 3          # extra takes -> tools/voice_candidates/
"""
import argparse, json, os, sys, time, urllib.request, urllib.error
from pathlib import Path

# ---------------- SETTINGS (change these) ----------------
SETTINGS = {
    "model_id": "eleven_v4",      # Eleven v4 (docs: elevenlabs.io/docs/overview/models)
    "language_code": "ceb",       # Cebuano (ISO 639-3; the models page lists it as "ceb")
    "stability": 0.5,
    "similarity_boost": 0.75,
    "speed": 1.0,
    "output_format": "mp3_44100_128",
}
# ----------------------------------------------------------

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "tools" / "voice_manifest.json"
AUDIO_DIR = ROOT / "assets" / "audio"
CANDIDATES = ROOT / "tools" / "voice_candidates"
API = "https://api.elevenlabs.io/v1/text-to-speech/{voice}?output_format={fmt}"


def synth(text, key, voice, seed=None, retries=4):
    body = {
        "text": text,
        "model_id": SETTINGS["model_id"],
        "language_code": SETTINGS["language_code"],
        "voice_settings": {
            "stability": SETTINGS["stability"],
            "similarity_boost": SETTINGS["similarity_boost"],
            "speed": SETTINGS["speed"],
        },
    }
    if seed is not None:
        body["seed"] = seed
    data = json.dumps(body).encode("utf-8")
    url = API.format(voice=voice, fmt=SETTINGS["output_format"])
    for attempt in range(1, retries + 1):
        req = urllib.request.Request(url, data=data, method="POST", headers={
            "xi-api-key": key, "Content-Type": "application/json", "Accept": "audio/mpeg"})
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            detail = e.read().decode("utf-8", "replace")[:300]
            if e.code in (429, 500, 502, 503, 504) and attempt < retries:
                wait = 2 ** attempt
                print(f"    temporary error {e.code}, retrying in {wait}s...")
                time.sleep(wait)
                continue
            # Never echo headers (they hold the key); the server's message is safe.
            raise SystemExit(f"ElevenLabs error {e.code}: {detail}")
        except (urllib.error.URLError, TimeoutError) as e:
            if attempt < retries:
                wait = 2 ** attempt
                print(f"    network problem ({e.__class__.__name__}), retrying in {wait}s...")
                time.sleep(wait)
                continue
            raise SystemExit(f"Network error: {e}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--force", action="store_true", help="redo clips that already exist")
    ap.add_argument("--only", metavar="FILENAME", help="only this clip, e.g. syl_ring.mp3")
    ap.add_argument("--dry-run", action="store_true", help="count clips and characters, send nothing")
    ap.add_argument("--variants", type=int, default=0, metavar="N",
                    help="save N extra takes per clip into tools/voice_candidates/ (not assets)")
    a = ap.parse_args()

    entries = json.loads(MANIFEST.read_text(encoding="utf-8"))["entries"]
    if a.only:
        entries = [e for e in entries if e["filename"] == a.only]
        if not entries:
            raise SystemExit(f"{a.only} is not in tools/voice_manifest.json")

    todo = []
    for e in entries:
        exists = (AUDIO_DIR / e["filename"]).exists()
        if a.variants or a.force or not exists:
            todo.append(e)
    skipped = len(entries) - len(todo)
    takes = max(a.variants, 1)
    chars = sum(len(e["speak_as"]) for e in todo) * takes

    if a.dry_run:
        print(f"Model {SETTINGS['model_id']}, language {SETTINGS['language_code']}")
        print(f"Would generate {len(todo)} clip(s) x {takes} take(s), skipping {skipped} existing.")
        print(f"Characters to send: {chars}  (check your credits; nothing was sent)")
        for e in todo:
            print(f"  {e['filename']:<20} speak_as={e['speak_as']!r}")
        return

    key, voice = os.environ.get("ELEVENLABS_API_KEY"), os.environ.get("ELEVENLABS_VOICE_ID")
    if not key or not voice:
        raise SystemExit("Set ELEVENLABS_API_KEY and ELEVENLABS_VOICE_ID first (see the steps I gave you).")

    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    for i, e in enumerate(todo, 1):
        name = e["filename"]
        if a.variants:
            CANDIDATES.mkdir(parents=True, exist_ok=True)
            for n in range(1, a.variants + 1):
                print(f"[{i}/{len(todo)}] {name} take {n}/{a.variants}  ({e['speak_as']!r})")
                (CANDIDATES / f"{Path(name).stem}_v{n}.mp3").write_bytes(synth(e["speak_as"], key, voice, seed=n))
        else:
            print(f"[{i}/{len(todo)}] {name}  ({e['speak_as']!r})")
            (AUDIO_DIR / name).write_bytes(synth(e["speak_as"], key, voice))
        time.sleep(0.4)  # be gentle with the rate limit
    print(f"Done. {len(todo)} clip(s) saved to {'tools/voice_candidates/' if a.variants else 'assets/audio/'}.")


if __name__ == "__main__":
    main()
