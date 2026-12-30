"""Cold-boot regression for moving 1P output, independent of the swap meter.

Run after make swap30-rom. Requires the profiling frontend, a timing core
with the on-chip wait fix, and about 85 MiB of temporary disk space.
"""

import argparse
import csv
import os
from pathlib import Path
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
START, END = 2300, 2900


def measure(directory):
    with (directory / "live.csv").open() as stream:
        live = {int(r["frame"]): int(r["value"]) for r in csv.DictReader(stream)}
    changes = []
    previous = None
    for frame in range(START, END + 1):
        data = (directory / f"frame-{frame:04d}.rgb565").read_bytes()
        if len(data) != 320 * 224 * 2:
            raise ValueError(f"Expected 320x224 RGB565 at refresh {frame}")
        # Lower roadway region excludes the meter and scrolling sky.
        road = data[112 * 640 : 192 * 640]
        if previous is not None and road != previous:
            changes.append(frame)
        previous = road
    ticks = sum(live[i] != live[i - 1] for i in range(START + 1, END + 1))
    regular = sum(b - a == 2 for a, b in zip(changes, changes[1:]))
    print(f"10 s drive: {len(changes)} road changes, {ticks} live XYZ changes,"
          f" {regular} two-refresh intervals")
    # Allow occasional layer changes and missed deadlines, but reject both
    # repeated pictures and a simulation sped up to match the renderer.
    return 295 <= len(changes) <= 305 and 195 <= ticks <= 205 and regular >= 285


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rom", type=Path, default=ROOT / "build/vr_swap30.32x")
    parser.add_argument("--core", type=Path,
                        default=ROOT / "third_party/picodrive/picodrive_libretro_timing.so")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="swap30-") as tmp:
        directory = Path(tmp)
        script = directory / "drive.csv"
        with script.open("w") as stream:
            print("frame,mask", file=stream)
            for i in range(END + 1):
                start = 600 <= i <= 1405 and i % 200 < 6
                print(i, 8 if start else int(i >= 2100), sep=",", file=stream)
        env = {k: v for k, v in os.environ.items() if not k.startswith("VRD_")}
        env.update(VRD_LIBRETRO_CORE=str(args.core.resolve(strict=True)),
                   VRD_SH2_TIMING="1", VRD_SH2_TIMING_WAIT="mid",
                   VRD_INPUT_SCRIPT=str(script), VRD_RAM_TRACE=f"FF6116:6:{tmp}/live.csv",
                   VRD_VIDEO_DUMP_DIR=tmp, VRD_VIDEO_DUMP_START=str(START),
                   VRD_VIDEO_DUMP_END=str(END))
        subprocess.run([HERE / "profiling_frontend", args.rom.resolve(strict=True),
                        str(END + 1)], env=env, check=True, timeout=180)
        if not measure(directory):
            raise SystemExit("FAIL: expected 30 Hz road motion with 20 Hz live XYZ")


if __name__ == "__main__":
    main()
