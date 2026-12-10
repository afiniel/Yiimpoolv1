#!/usr/bin/env python3
"""Accumulate GitHub traffic (clones = installer runs, views = page views).

GitHub only keeps 14 days of traffic, so each run merges the daily numbers
into history.json and writes shields.io endpoint badges with all-time totals.
Usage: traffic_stats.py <repo owner/name> <output dir>   (needs GH_TOKEN)
"""
import json
import os
import sys
import urllib.request

repo, out = sys.argv[1], sys.argv[2]
token = os.environ["GH_TOKEN"]


def get(path):
    req = urllib.request.Request(
        f"https://api.github.com/repos/{repo}/traffic/{path}",
        headers={"Authorization": f"Bearer {token}", "Accept": "application/vnd.github+json"},
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)


os.makedirs(out, exist_ok=True)
hist_path = os.path.join(out, "history.json")
history = {"clones": {}, "views": {}}
if os.path.exists(hist_path):
    with open(hist_path) as f:
        history = json.load(f)

for kind in ("clones", "views"):
    for day in get(kind).get(kind, []):
        date = day["timestamp"][:10]
        # A day can still grow until it is over: keep the larger reading.
        old = history[kind].get(date, {"count": 0, "uniques": 0})
        history[kind][date] = {
            "count": max(old["count"], day["count"]),
            "uniques": max(old["uniques"], day["uniques"]),
        }

with open(hist_path, "w") as f:
    json.dump(history, f, indent=1, sort_keys=True)


def total(kind, key):
    return sum(d[key] for d in history[kind].values())


def badge(name, label, value, color):
    with open(os.path.join(out, f"{name}.json"), "w") as f:
        json.dump({"schemaVersion": 1, "label": label, "message": f"{value:,}", "color": color}, f)


badge("installs", "installer runs", total("clones", "count"), "brightgreen")
badge("installers", "unique installers", total("clones", "uniques"), "green")
badge("views", "repo views", total("views", "count"), "blue")
badge("visitors", "unique visitors", total("views", "uniques"), "informational")
print(f"clones={total('clones', 'count')} views={total('views', 'count')} days={len(history['clones'])}")
