#!/usr/bin/env python3
"""Aggregate Q-028 v8 access chunks into per-CPU fetch histograms (M1 census).

Reads access-events-v8-*.bin chunks from a Q-028 observer log directory
(VRD_Q028_ACCESS_LOG run), keeps fetch records (kind_flags bit 0) in the
window [lo, hi), and writes census-fetch-histograms.json with the full
per-CPU per-PC histogram plus per-frame m68k fetch counts.

Record (q028_all_access_observer.inc): u64 seq; u32 frame, order, pc,
opcode_hash, raw, normalized, value, site; u16 slot; u8 cpu, agent,
kind_flags, width, irq_depth, reserved. 48 bytes; 64-byte chunk header.
"""
import json
import struct
import sys
from collections import Counter, defaultdict
from pathlib import Path

RECORD = struct.Struct("<QIIIIIIIIHBBBBBB")
HEADER = 64


def main():
    log_dir, lo, hi, out_path = Path(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    counts = {0: Counter(), 1: Counter(), 2: Counter()}
    m68k_per_frame = defaultdict(int)
    total = 0
    for chunk in sorted(log_dir.glob("access-events-v8-*.bin")):
        with chunk.open("rb") as f:
            f.read(HEADER)
            while True:
                buf = f.read(RECORD.size * 65536)
                if not buf:
                    break
                for rec in RECORD.iter_unpack(buf):
                    if not (rec[12] & 1):
                        continue
                    cpu, frame, pc = rec[10], rec[1], rec[3]
                    if cpu == 0:
                        m68k_per_frame[frame] += 1
                    if lo <= frame < hi:
                        counts[cpu][pc] += 1
                        total += 1
    out = {"window": [lo, hi], "fetch_records": total, "cpus": {},
           "m68k_fetches_per_frame": {str(k): v for k, v in sorted(m68k_per_frame.items())}}
    for cpu, name in ((0, "m68k"), (1, "master"), (2, "slave")):
        c = counts[cpu]
        out["cpus"][name] = {"fetches": sum(c.values()),
                             "pcs": [["0x%08X" % pc, k] for pc, k in c.most_common()]}
    json.dump(out, open(out_path, "w"))
    print("window fetches:", total)


if __name__ == "__main__":
    main()
