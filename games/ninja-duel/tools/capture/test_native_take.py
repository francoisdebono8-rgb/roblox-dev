#!/usr/bin/env python3
"""Tests of tools/capture/native_take.py (OUTILLEUR, 18/12): the frames of a
native vertical take on the take's, the game's and the scene's clocks.

    python3 tools/capture/test_native_take.py
"""
import importlib.util
import json
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("native_take", os.path.join(HERE, "native_take.py"))
nt = importlib.util.module_from_spec(spec)
spec.loader.exec_module(nt)

# A 4 s video at 30 fps, created at wall 1000.0; F4's REC 0.5 s in, STOP 3.5 s in;
# the server clock is the wall clock + 50 000 s; the scene's t = 0 at REC + 1 s,
# with a 0.2 s stall at scene time 1.5 s.
MANIFEST = {"schema_version": "1.0", "recording_id": "test", "creation_timestamp_ms": 1_000_000, "status": "completed",
            "video": {"file": "v.mp4", "duration_seconds": 4.0, "width": 1104, "height": 1952, "codec": "h264", "audio": True,
                      "encoded_frame_count": 120},
            "timing": {"file": "pts.json", "time_base": "1/90000", "origin": "first_encoded_frame", "game_clock_alignment": "not_configured"},
            "capture_health": {"observed_capture_drops": 0, "warnings": []}}
PTS = [{"frame_index": i, "pts": i * 3000} for i in range(120)]
SERVER = 50_000.0
F4 = {"label": "q04", "build": "BUILD x | RUNTIME y | capture @ z", "capture": {"mode": "native", "viewport": [540, 960]},
      "sceneT0": 1001.5 + SERVER, "duration": 3.0,
      "clock": {"start": {"os": 10.0, "server": 1000.5 + SERVER, "wall": 1000.5},
                "stop": {"os": 13.0, "server": 1003.5 + SERVER, "wall": 1003.5}},
      "frames": [[100 + i, round(i / 60, 3), round(1000.5 + SERVER + i / 60, 3), False, "ready#0" if i < 90 else "light#1"] for i in range(181)]}
RESULT = {"state": "done", "preset": "Pilot", "street": "Back Alleys", "avatar": "Leaf", "foe": "Legion", "take": 4,
          "t0": 1001.5 + SERVER, "stalls": [{"at": 1003.0 + SERVER, "since": 1.5, "lost": 0.2}],
          "beats": [{"beat": 1, "t": 0.5, "at": 1002.0 + SERVER, "since": 0.5, "who": "foe", "act": "CloneRasengan", "ok": True}],
          "hits": [{"at": 1003.2 + SERVER, "since": 1.5, "by": "avatar", "amount": 12, "tag": "Light"}],
          "events": [], "ko": {"at": 1003.4 + SERVER, "since": 1.7, "by": "avatar", "forced": False}}


def capture_dir():
    d = tempfile.mkdtemp()
    with open(os.path.join(d, "manifest.json"), "w") as f:
        json.dump(MANIFEST, f)
    with open(os.path.join(d, "pts.json"), "w") as f:
        json.dump(PTS, f)
    return d


def test_frames_land_on_the_game_clock():
    manifest, times = nt.load_capture(capture_dir())
    m = nt.build(manifest, times, F4, RESULT)
    a = m["game_clock_alignment"]
    assert a["status"] == "configured"
    assert a["take_rec_video_s"] == 0.5 and a["take_stop_video_s"] == 3.5 and a["take_inside_video"]
    assert a["scene_t0_video_s"] == 1.5
    # frame 45 (1.5 s): the scene's t = 0, take time 1.0
    k, v, server, take, scene, f4, beat = m["frames"][45]
    assert (v, take, scene) == (1.5, 1.0, 0.0) and server == 1001.5 + SERVER
    assert f4 == 160 and beat == "ready#0"


def test_the_stall_is_taken_out_of_the_scene_clock():
    manifest, times = nt.load_capture(capture_dir())
    m = nt.build(manifest, times, F4, RESULT)
    # 3.3 s of video = server 1003.3: 1.8 s after t = 0, minus the 0.2 s stall
    assert m["frames"][99][4] == 1.6
    assert m["scene"]["hits"][0]["video_s"] == 3.2 and m["scene"]["ko"]["scene_s"] == 1.7
    assert m["scene"]["beats"][0]["video_s"] == 2.0


def test_without_the_scene_result_f4s_t0_is_the_scene_clock():
    manifest, times = nt.load_capture(capture_dir())
    m = nt.build(manifest, times, F4)
    assert m["game_clock_alignment"]["scene_t0_video_s"] == 1.5 and m["scene"] is None
    assert m["frames"][99][4] == 1.8


def test_frames_outside_the_take_have_no_f4_frame():
    manifest, times = nt.load_capture(capture_dir())
    m = nt.build(manifest, times, F4)
    assert m["frames"][0][5] is None and m["frames"][119][5] is None


def test_an_offset_moves_the_whole_video():
    manifest, times = nt.load_capture(capture_dir())
    m = nt.build(manifest, times, F4, RESULT, offset=0.1)
    assert m["game_clock_alignment"]["scene_t0_video_s"] == 1.4


def test_a_take_without_clocks_is_refused():
    try:
        nt.merge_f4([{"frames": []}])
    except ValueError as e:
        assert "clocks" in str(e)
    else:
        raise AssertionError("a take without clocks was accepted")


def test_the_command_writes_the_manifest():
    d = capture_dir()
    f4 = os.path.join(d, "clock.json")
    res = os.path.join(d, "scene.json")
    with open(f4, "w") as f:
        json.dump(F4, f)
    with open(res, "w") as f:
        json.dump(RESULT, f)
    assert nt.main([d, "--f4", f4, "--scene", res]) == 0
    with open(os.path.join(d, "nd_manifest.json")) as f:
        m = json.load(f)
    assert m["schema"] == nt.SCHEMA and len(m["frames"]) == 120


def test_the_take_of_the_18th_evening():
    """q-native-2: sceneFilm in the Back Alleys, filmed by Studio at 540 x 960
    (its result through NDDev gives its arrays as numbered objects)."""
    d = os.path.join(HERE, "mesures", "2026-12-18_q-native-2")
    manifest, times = nt.load_capture(d)
    with open(os.path.join(d, "clock.json")) as f:
        f4 = nt.merge_f4([json.load(f)])
    with open(os.path.join(d, "scene.json")) as f:
        result = json.load(f)
    m = nt.build(manifest, times, f4, result)
    a = m["game_clock_alignment"]
    assert (a["take_rec_video_s"], a["take_stop_video_s"], a["scene_t0_video_s"]) == (6.406, 19.726, 7.525)
    assert a["take_inside_video"] and len(m["frames"]) == 605
    assert [b["act"] for b in m["scene"]["beats"]] == ["CloneRasengan", "AfterImage", "light", "light", "light", "DynamicEntry"]
    assert m["scene"]["ko"]["video_s"] == 12.805 and m["scene"]["ko"]["scene_s"] == 5.28
    # the video frame at the K.O.: on the scene's clock, and inside F4's take
    ko = min(m["frames"], key=lambda r: abs(r[1] - 12.805))
    assert abs(ko[4] - 5.28) < 0.04 and ko[5] is not None


def main():
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for t in tests:
        t()
    print(f"NativeTake: {len(tests)} passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
