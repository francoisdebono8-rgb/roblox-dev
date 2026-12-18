#!/usr/bin/env python3
"""The manifest of a native vertical take (OUTILLEUR, 18/12, INBOX-CM-PILOTE-RUELLE).

Studio's video capture (Roblox Studio MCP `video_capture`, the device simulator
at 540 x 960) writes, next to its video:
  manifest.json   the recording (size, length, `creation_timestamp_ms`) and its
                  timing: `game_clock_alignment` is "not_configured"
  pts.json        the time of each encoded frame (time base 1/90000)

This script puts every frame of that video on the clocks of the game:
  - the take's clock (F4's REC, seconds),
  - the game's clock (server time: the duel's, sceneFilm's),
  - the scene's clock (seconds from the scene's t = 0, its stalls taken out),
and the scene's beats, blows, events and K.O. on the video's clock.

    python3 tools/capture/native_take.py <capture dir> --f4 clock.json
            [--scene sceneFilmResult.json] [--offset 0.0] [--out nd_manifest.json]

  <capture dir>   the folder video_capture gave (manifest.json, pts.json, the .mp4)
  --f4            F4's clocks: Report:Invoke("clock") during the Play, after
                  STOP (several pages: give each file, in order)
  --scene         {"args":["sceneFilmResult"]} through NDDev, after the take
  --offset        seconds added to the video's wall clock, if a visible event
                  shows the alignment is off (the report says how to measure it)

The alignment: Studio dates the recording with the wall clock
(creation_timestamp_ms, then pts from the first encoded frame); F4 read the
wall clock, the game's clock and its own at REC and at STOP. Both run in the
same Studio on the same machine.
"""
import argparse
import bisect
import json
import os
import sys
from fractions import Fraction

SCHEMA = "nd-native-take/1"


def load_json(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def load_capture(folder):
    manifest = load_json(os.path.join(folder, "manifest.json"))
    timing = manifest.get("timing") or {}
    pts_file = timing.get("file") or "pts.json"
    pts = load_json(os.path.join(folder, pts_file))
    base = Fraction(timing.get("time_base") or "1/90000")
    times = [float(p["pts"] * base) for p in sorted(pts, key=lambda p: p["frame_index"])]
    return manifest, times


def merge_f4(pages):
    """F4's Report "clock" pages -> one dict with all frames."""
    out = None
    for page in pages:
        if out is None:
            out = dict(page)
            out["frames"] = list(page.get("frames") or [])
        else:
            out["frames"].extend(page.get("frames") or [])
    if out is None:
        raise ValueError("no F4 clock given")
    clock = out.get("clock") or {}
    if not clock.get("start") or not clock.get("stop"):
        raise ValueError("F4's take has no clocks (start and stop): a take recorded with F4 before 18/12, or still running")
    return out


class Line:
    """y = y0 + (x - x0) * k, from two anchors."""

    def __init__(self, x0, y0, x1, y1):
        self.x0, self.y0 = x0, y0
        self.k = (y1 - y0) / (x1 - x0) if x1 != x0 else 1.0

    def __call__(self, x):
        return self.y0 + (x - self.x0) * self.k


def as_list(x):
    """A Luau array as Roblox's JSONEncode may give it: a list, or an object
    keyed "1", "2", ... (sceneFilmResult through NDDev gives the latter)."""
    if isinstance(x, dict):
        keys = [k for k in x if str(k).isdigit()]
        return [x[k] for k in sorted(keys, key=int)]
    return list(x or [])


def normalise_result(result):
    if not result:
        return result
    out = dict(result)
    for key in ("beats", "hits", "events", "stalls"):
        out[key] = as_list(result.get(key))
    return out


def scene_clock(result):
    """sceneFilmResult -> (t0 server time, stalls) and the function server -> scene time."""
    t0 = result.get("t0")
    stalls = sorted(result.get("stalls") or [], key=lambda s: s.get("at", 0))

    def since(server):
        lost = sum(s.get("lost", 0) for s in stalls if s.get("at", 0) <= server)
        return server - t0 - lost

    return t0, stalls, since


def r3(x):
    return None if x is None else round(x, 3)


def build(manifest, video_times, f4, result=None, offset=0.0, capture_dir=None):
    start, stop = f4["clock"]["start"], f4["clock"]["stop"]
    wall_to_server = Line(start["wall"], start["server"], stop["wall"], stop["server"])
    wall_to_take = Line(start["wall"], 0.0, stop["wall"], stop["os"] - start["os"])
    created = manifest["creation_timestamp_ms"] / 1000.0 + offset

    result = normalise_result(result)
    t0_scene, stalls, since = (None, [], None)
    if result and result.get("t0") is not None:
        t0_scene, stalls, since = scene_clock(result)
    elif f4.get("sceneT0") is not None:
        t0_scene = f4["sceneT0"]

        def since(server):
            return server - t0_scene

    f4_frames = f4.get("frames") or []
    f4_take_times = [fr[1] for fr in f4_frames]

    frames = []
    for k, v in enumerate(video_times):
        wall = created + v
        server = wall_to_server(wall)
        take = wall_to_take(wall)
        scene = since(server) if since else None
        f4_no, beat = None, None
        if f4_take_times and -0.05 <= take <= f4_take_times[-1] + 0.05:
            i = bisect.bisect_left(f4_take_times, take)
            if i >= len(f4_take_times) or (i > 0 and take - f4_take_times[i - 1] <= f4_take_times[i] - take):
                i -= 1
            i = max(0, i)
            f4_no = f4_frames[i][0]
            beat = f4_frames[i][4] or None
        frames.append([k, r3(v), r3(server), r3(take), r3(scene), f4_no, beat])

    def video_of_server(server):
        return r3(server - wall_to_server(created))

    def video_of_take(t):
        return r3(start["wall"] + t / wall_to_take.k - created) if wall_to_take.k else None

    duration = manifest.get("video", {}).get("duration_seconds") or (video_times[-1] if video_times else 0)
    alignment = {
        "status": "configured",
        "method": "wall clock: Studio's creation_timestamp_ms + pts (origin first_encoded_frame) against F4's anchors at REC and STOP",
        "offset_s": offset,
        "video_t0_wall": r3(created),
        "server_at_video_t0": r3(wall_to_server(created)),
        "take_rec_video_s": video_of_take(0.0),
        "take_stop_video_s": video_of_take(stop["os"] - start["os"]),
        "scene_t0_video_s": video_of_server(t0_scene) if t0_scene is not None else None,
        "server_per_wall": round(wall_to_server.k, 6),
        "take_inside_video": bool(video_of_take(0.0) is not None and video_of_take(0.0) >= -0.05
                                  and video_of_take(stop["os"] - start["os"]) <= duration + 0.05),
    }

    scene = None
    if result:
        def place(at):
            return {"video_s": video_of_server(at), "scene_s": r3(since(at)) if since else None}

        scene = {
            "state": result.get("state"), "preset": result.get("preset"), "street": result.get("street"),
            "avatar": result.get("avatar"), "foe": result.get("foe"), "take": result.get("take"),
            "t0_server": t0_scene, "stalls": stalls,
            "beats": [dict(place(b["at"]), beat=b.get("beat"), t=b.get("t"), who=b.get("who"), act=b.get("act"), ok=b.get("ok"))
                      for b in result.get("beats") or [] if b.get("at") is not None],
            "hits": [dict(place(h["at"]), by=h.get("by"), amount=h.get("amount"), tag=h.get("tag"))
                     for h in result.get("hits") or [] if h.get("at") is not None],
            "events": [dict(place(e["at"]), who=e.get("who"), event=e.get("event"))
                       for e in result.get("events") or [] if e.get("at") is not None],
            "ko": dict(place(result["ko"]["at"]), by=result["ko"].get("by"), forced=result["ko"].get("forced"))
            if isinstance(result.get("ko"), dict) and result["ko"].get("at") is not None else None,
        }

    video = dict(manifest.get("video") or {})
    return {
        "schema": SCHEMA,
        "capture": {"dir": capture_dir, "recording_id": manifest.get("recording_id"), "status": manifest.get("status"),
                    "video": video, "frames": len(video_times),
                    "observed_capture_drops": (manifest.get("capture_health") or {}).get("observed_capture_drops")},
        "take": {"label": f4.get("label"), "build": f4.get("build"), "capture": f4.get("capture"),
                 "duration": f4.get("duration"), "f4_frames": len(f4_frames)},
        "game_clock_alignment": alignment,
        "scene": scene,
        "frame_columns": ["video_frame", "video_s", "server_s", "take_s", "scene_s", "f4_frame", "beat"],
        "frames": frames,
    }


def summary(m):
    a = m["game_clock_alignment"]
    out = [f"video : {m['capture']['frames']} images, {m['capture']['video'].get('width')} x {m['capture']['video'].get('height')}, "
           f"{m['capture']['video'].get('duration_seconds')} s"]
    out.append(f"REC de F4 à {a['take_rec_video_s']} s de la vidéo, STOP à {a['take_stop_video_s']} s"
               + ("" if a["take_inside_video"] else "  (la prise dépasse la vidéo : lancer la capture avant REC, l'arrêter après STOP)"))
    if a["scene_t0_video_s"] is not None:
        out.append(f"t = 0 de la scène à {a['scene_t0_video_s']} s de la vidéo")
    sc = m.get("scene")
    if sc:
        for b in sc["beats"]:
            out.append(f"  {b['video_s']:>7} s  ({b['scene_s']} s de scène)  {b['who']} {b['act']}" + ("" if b.get("ok") else "  [refusé]"))
        if sc.get("ko"):
            out.append(f"  {sc['ko']['video_s']:>7} s  K.O. ({sc['ko']['by']})")
    return "\n".join(out)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("capture_dir")
    ap.add_argument("--f4", nargs="+", required=True)
    ap.add_argument("--scene")
    ap.add_argument("--offset", type=float, default=0.0)
    ap.add_argument("--out")
    args = ap.parse_args(argv)
    manifest, times = load_capture(args.capture_dir)
    f4 = merge_f4([load_json(p) for p in args.f4])
    result = load_json(args.scene) if args.scene else None
    m = build(manifest, times, f4, result, args.offset, os.path.abspath(args.capture_dir))
    out = args.out or os.path.join(args.capture_dir, "nd_manifest.json")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(m, f, ensure_ascii=False, indent=1)
    print(summary(m))
    print(f"→ {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
