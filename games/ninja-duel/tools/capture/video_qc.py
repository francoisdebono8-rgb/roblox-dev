#!/usr/bin/env python3
"""CM preflight for footage. Flags possible black/frozen frames, measures the
distinct images per second, and makes contact sheets and a phone-size preview.
THIS CANNOT DETECT BAD ANIMATION, WRONG COMBAT, ROBLOX ERRORS OR ART DIRECTION.
Always review full-speed footage with a human and verify actual gameplay in Studio.
Usage: python3 tools/capture/video_qc.py /path/to/clip.mp4 [--min-distinct 28]
Requires installed ffmpeg + ffprobe; stdlib otherwise.

18/12 (CM): `distinct_per_second` counts, second by second, the images that
differ from the one before (ffmpeg mpdecimate). A Studio recording at 30 i/s
often holds only 15 different images in a second when Studio drops behind:
those seconds are `jumpy_seconds` (rule of 08/11: at least 28 different images
a second during the action, otherwise the take is redone). A still shot is
also counted low: judge the flagged seconds against the action in them.
`phone_preview.mp4` is the clip at phone size (540 px wide) to watch it as a
viewer would, with and without sound.
"""
import json, math, pathlib, re, subprocess, sys

def run(args):
    return subprocess.run(args, capture_output=True, text=True, check=False)

def distinct_per_second(src):
    """Seconds -> number of images mpdecimate keeps (images that differ from the last kept)."""
    res = run(["ffmpeg", "-hide_banner", "-loglevel", "debug", "-i", str(src),
               "-vf", "mpdecimate", "-an", "-f", "null", "-"])
    counts = {}
    for line in res.stderr.splitlines():
        if "mpdecimate" not in line or " keep " not in line and not line.rstrip().endswith("keep"):
            continue
        m = re.search(r"pts_time:([0-9.]+)", line)
        if m:
            sec = int(float(m.group(1)))
            counts[sec] = counts.get(sec, 0) + 1
    if not counts:
        return []
    return [{"second": s, "distinct": counts.get(s, 0)} for s in range(0, max(counts) + 1)]

def main():
    args = sys.argv[1:]
    min_distinct = 28
    if "--min-distinct" in args:
        i = args.index("--min-distinct")
        min_distinct = int(args[i + 1])
        del args[i:i + 2]
    if len(args) != 1:
        raise SystemExit("Usage: python3 tools/capture/video_qc.py CLIP.mp4 [--min-distinct 28]")
    src = pathlib.Path(args[0]).resolve()
    if not src.is_file():
        raise SystemExit(f"Missing video: {src}")
    probe = run(["ffprobe", "-v", "error", "-show_format", "-show_streams",
                 "-of", "json", str(src)])
    if probe.returncode:
        raise SystemExit("ffprobe failed: " + probe.stderr[-500:])
    meta = json.loads(probe.stdout)
    video = next((s for s in meta.get("streams", []) if s.get("codec_type") == "video"), {})
    audio = next((s for s in meta.get("streams", []) if s.get("codec_type") == "audio"), None)
    seconds = float(meta.get("format", {}).get("duration") or 0)
    folder = src.parent / (src.stem + "_qc")
    folder.mkdir(exist_ok=True)
    # 20 thumbnails/sheet, one per second. At most ceil(duration/20) sheets.
    sheets = max(1, math.ceil(seconds / 20))
    contact = run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i",
                   str(src), "-vf", "fps=1,scale=240:-2,tile=5x4",
                   "-frames:v", str(sheets), str(folder / "sheet_%02d.jpg")])
    black = run(["ffmpeg", "-hide_banner", "-loglevel", "info", "-i", str(src),
                 "-vf", "blackdetect=d=0.08:pix_th=0.03",
                 "-an", "-f", "null", "-"])
    freeze = run(["ffmpeg", "-hide_banner", "-loglevel", "info", "-i", str(src),
                  "-vf", "freezedetect=n=-55dB:d=0.18",
                  "-an", "-f", "null", "-"])
    phone = run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", str(src),
                 "-vf", "scale=540:-2", "-c:v", "libx264", "-preset", "veryfast", "-crf", "26",
                 "-c:a", "aac", "-b:a", "96k", str(folder / "phone_preview.mp4")])
    blacks = [line.strip() for line in black.stderr.splitlines() if "black_start:" in line]
    freezes = [line.strip() for line in freeze.stderr.splitlines()
               if "freeze_start:" in line or "freeze_end:" in line]
    per = distinct_per_second(src)
    # the last second is often partial: judge it on its length
    whole = [p for p in per if p["second"] + 1 <= seconds + 1e-6]
    jumpy = [p for p in whole if p["distinct"] < min_distinct]
    report = {
        "file": str(src), "duration_s": seconds,
        "width": video.get("width"), "height": video.get("height"),
        "frame_rate": video.get("avg_frame_rate"),
        "codec": video.get("codec_name"), "audio_present": bool(audio),
        "black_candidates": blacks, "freeze_candidates": freezes,
        "distinct_per_second": per, "min_distinct": min_distinct, "jumpy_seconds": jumpy,
        "contact_sheet_ok": contact.returncode == 0,
        "phone_preview_ok": phone.returncode == 0,
        "status": "HUMAN_VISUAL_REVIEW_REQUIRED",
        "limitations": "No automated check of limb animation, Roblox physics, spells, camera clipping or truthful match actions. "
                       "A still shot also counts few distinct images: judge jumpy_seconds against the action in them."
    }
    (folder / "report.json").write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(report, indent=2, ensure_ascii=False))
    print("QC assets:", folder)
    if contact.returncode:
        print("Contact sheet error:", contact.stderr[-500:])
    if not seconds or not video or contact.returncode:
        sys.exit(2)

if __name__ == "__main__":
    main()
