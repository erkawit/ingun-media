"""Prints why a Mac app ended, from the report macOS wrote about it."""
import json
import sys

body = open(sys.argv[1], encoding="utf-8").read().split("\n", 1)[1]
r = json.loads(body)
print(r.get("exception"), r.get("termination"), r.get("asi"))
images = r["usedImages"]
for f in r["threads"][r.get("faultingThread", 0)]["frames"][:30]:
    print(images[f["imageIndex"]].get("name"), f.get("symbol"), f.get("imageOffset"))
