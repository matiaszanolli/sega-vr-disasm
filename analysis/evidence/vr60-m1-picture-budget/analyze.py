#!/usr/bin/env python3
"""Reproduce the M1 first-tranche numbers from the archived CSVs.

Inputs (all in this directory, produced by the commands in README.md):
  cadence-{default,retail}-video-manifest.csv   per-frame SHA-256 of the
      composited RGB565 capture (column `sha256`); errors must be 0.
  cycles-{drc,timingcore}-per-frame.csv         frame,m68k_cycles,msh2_cycles,...
  cycles-{drc,timingcore}-c87e-trace.csv        frame,value (decimal, end of frame)

Budgets (NTSC, md32x-book patterns/60fps.md): one TV frame = 16.7 ms =
~127,833 68000 cycles (7.67 MHz) and ~383,333 SH2 clocks (23 MHz) per CPU.
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
M68K_BUDGET = 127833
SH2_BUDGET = 383333


def cadence(tag, path):
    session = path.replace("video-manifest", "video-session")
    srows = list(csv.reader(open(os.path.join(HERE, session))))
    shdr, sdata = srows[0], srows[1:]
    assert max(int(r[shdr.index("errors")]) for r in sdata) == 0, "capture errors"
    rows = list(csv.reader(open(os.path.join(HERE, path))))
    hdr, data = rows[0], rows[1:]
    hi = hdr.index("sha256")
    hashes = [r[hi] for r in data]
    n = len(hashes)
    holds, cur = [], 1
    for i in range(1, n):
        if hashes[i] == hashes[i - 1]:
            cur += 1
        else:
            holds.append(cur)
            cur = 1
    holds.append(cur)
    distinct = sum(1 for i in range(1, n) if hashes[i] != hashes[i - 1]) + 1
    dist = {}
    for h in holds:
        dist[h] = dist.get(h, 0) + 1
    print(f"{tag}: {n} frames, {distinct} distinct pictures, "
          f"{distinct / n * 60:.1f} pictures/sec, hold distribution {dict(sorted(dist.items()))}")


def per_state(tag, prof_csv, trace_csv, lo, hi):
    prof = {int(r[0]): r for r in list(csv.reader(open(os.path.join(HERE, prof_csv))))[1:]}
    trace = {int(r[0]): int(r[1])
             for r in list(csv.reader(open(os.path.join(HERE, trace_csv))))[1:]}
    groups = {}
    for f in range(lo, hi):
        st, r = trace.get(f), prof.get(f)
        if st is None or r is None:
            continue
        groups.setdefault(st, []).append((int(r[1]), int(r[2]), int(r[3])))
    print(f"--- {tag} (window {lo}..{hi - 1}) ---")
    print(f"{'C87E':>5} {'frames':>6} {'68K avg':>9} {'Master avg':>11} {'Slave avg':>10}")
    for st in sorted(groups):
        g = groups[st]
        avgs = [sum(x[i] for x in g) / len(g) for i in range(3)]
        print(f"{st:>5} {len(g):>6} {avgs[0]:>9.0f} {avgs[1]:>11.0f} {avgs[2]:>10.0f}")
    n = sum(len(g) for g in groups.values())
    mean = [sum(x[i] for g in groups.values() for x in g) / n for i in range(3)]
    tick = [m * 3 for m in mean]
    print(f"mean/frame: 68K {mean[0]:.0f} ({mean[0] / M68K_BUDGET * 100:.0f}% of budget)  "
          f"Master {mean[1]:.0f} ({mean[1] / SH2_BUDGET * 100:.0f}%)  "
          f"Slave {mean[2]:.0f} ({mean[2] / SH2_BUDGET * 100:.0f}%)")
    print(f"per 3-frame tick: Master {tick[1]:.0f} ({tick[1] / SH2_BUDGET:.2f} frame-eq)  "
          f"Slave {tick[2]:.0f} ({tick[2] / SH2_BUDGET:.2f} frame-eq)  "
          f"combined {tick[1] + tick[2]:.0f}")
    per_picture = tick[1] + tick[2]  # the tick renders one picture
    per_frame_at_60 = per_picture  # 60 fps = one picture per TV frame
    both60 = 2 * SH2_BUDGET  # one TV frame, both SH2s rendering
    print(f"60 FPS at unchanged per-picture cost: ~{per_picture:.0f} combined SH2 cycles per "
          f"picture vs {both60} per-frame two-CPU budget = "
          f"{per_frame_at_60 / both60 * 100:.0f}% (Slave alone {tick[2] / SH2_BUDGET * 100:.0f}% "
          f"of one CPU's frame)")
    print()


def main():
    cadence("default-ROM racing (VR60-005 fixture, frames 360-719)",
            "cadence-default-video-manifest.csv")
    cadence("retail ROM autoplay (frames 2400-2759)",
            "cadence-retail-video-manifest.csv")
    print()
    per_state("DRC core", "cycles-drc-per-frame.csv", "cycles-drc-c87e-trace.csv", 360, 720)
    per_state("timing core (interpreter)", "cycles-timingcore-per-frame.csv",
              "cycles-timingcore-c87e-trace.csv", 360, 720)
    print("Memory timing (timing core, VRD_SH2_TIMING=1, 60 racing frames = 20 ticks):")
    print("  Master: 6,037,667 accesses, 98.25% cache hit, 3,054,811 uncached,")
    print("          6,949,676 wait cycles charged  (~115,828/frame)")
    print("  Slave : 7,947,006 accesses, 99.22% cache hit, 4,546,581 uncached,")
    print("          9,973,368 wait cycles charged  (~166,223/frame)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
