"""played.py MEDIA_JSON FOLDER [but...]: fails unless the app played every file
of the folder. The engine writes down a length only for what it could open."""
import json
import os
import sys

store, folder, *but = sys.argv[1:]
about = {k.replace("\\", "/").rsplit("/", 1)[-1]: v for k, v in json.load(open(store, encoding="utf-8"))["about"].items()}
bad = [f for f in sorted(os.listdir(folder)) if f not in but and not (about.get(f, [0, 0, 0, 0])[3] or 0) > 1000]
sys.stdout.reconfigure(encoding="utf-8")
print("known:", {k: v[3] for k, v in about.items()})
if bad:
    sys.exit(f"::error::Not played: {bad}")
print("All played")
