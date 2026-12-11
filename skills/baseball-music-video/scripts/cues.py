"""Map section or shot starts to adjacent, half-open video frame ranges."""
import argparse
import json
import math
from pathlib import Path


def number(value, name):
    if type(value) not in (float, int) or not math.isfinite(value) or value < 0:
        raise ValueError(f"{name} must be a finite, nonnegative number")
    return value


def timeline(plan, duration, fps):
    if not isinstance(plan, dict):
        raise ValueError("expected a JSON object")
    if not number(duration, "duration") or not number(fps, "fps"):
        raise ValueError("duration and fps must be positive")
    cues = plan.get("cues")
    if not isinstance(cues, list) or not cues:
        raise ValueError("supply a nonempty cues array")
    marks = plan.get("anchors", [])
    if not isinstance(marks, list):
        raise ValueError("anchors must be times in seconds")
    for i, mark in enumerate(marks):
        number(mark, f"anchor {i}")
        if i and mark <= marks[i - 1]:
            raise ValueError("anchor times must increase")
    step = number(plan.get("bars_per_anchor", 4), "bars_per_anchor")
    if not step:
        raise ValueError("bars_per_anchor must be positive")

    end = math.ceil(duration * fps)
    rows = []
    for i, cue in enumerate(cues):
        if not isinstance(cue, dict) or ("bar" in cue) == ("seconds" in cue):
            raise ValueError(f"cue {i} needs exactly one of bar or seconds")
        if not isinstance(cue.get("shot"), str) or not cue["shot"].strip():
            raise ValueError(f"cue {i} needs a shot description")
        if "seconds" in cue:
            time = number(cue["seconds"], f"cue {i} seconds")
        else:
            bar = number(cue["bar"], f"cue {i} bar")
            position = bar / step
            if not marks or position > len(marks) - 1:
                raise ValueError(f"cue {i} is beyond the measured bars")
            j = int(position)
            time = marks[j]
            if position > j:
                time += (position - j) * (marks[j + 1] - marks[j])
        frame = round(time * fps)
        if i == 0 and time != 0:
            raise ValueError("the first cue must start at zero seconds")
        if time >= duration or frame >= end:
            raise ValueError(f"cue {i} starts past the last available frame")
        if rows:
            if frame <= rows[-1]["start"]:
                raise ValueError(f"cue {i} overlaps or rounds to an earlier cut")
            rows[-1]["stop"] = frame
        rows.append({**cue, "time": round(time, 6), "start": frame, "stop": end})
    return {"fps": fps, "seconds": duration, "frames": end, "cues": rows}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("plan", type=Path)
    parser.add_argument("--duration", type=float, required=True, help="seconds of finished audio")
    parser.add_argument("--fps", type=float, default=30)
    args = parser.parse_args()
    try:
        doc = json.loads(args.plan.read_text(encoding="utf-8"))
        result = timeline(doc, args.duration, args.fps)
    except (OSError, ValueError, OverflowError) as error:
        parser.error(str(error))
    print(json.dumps(result, ensure_ascii=False, indent=2))
