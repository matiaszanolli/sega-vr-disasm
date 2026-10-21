#!/usr/bin/env python3
"""Attribute census fetch histograms to named SH2 routines (M1 census).

Reads census-fetch-histograms.json, normalizes SH2 addresses to the ROM
source view (SDRAM $0600xxxx mirrors ROM $02020000+delta; cache-through
mirrors strip), attributes each PC to the nearest curated anchor at or below
it, and prints per-CPU routine shares. 68K PCs ($0088xxxx) convert to file
offsets for FUNCTION_QUICK_LOOKUP. Anchor addresses come from
analysis/SLAVE_SH2_DISPATCH_ARCHITECTURE.md, RENDERING_PIPELINE.md and
AGENTS.md; buckets are floor-ranges, so a label means "at or after this
anchor, before the next" — the label is the anchor address, not a proven
function boundary beyond the documented entry points.
"""
import bisect
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

ANCHORS = [
    (0x06000460, "master_dispatch_poll"), (0x06000592, "slave_dispatch_poll"),
    (0x06000608, "slave_poll_delay_loop"), (0x06000780, "master_jump_table"),
    (0x06000DC8, "entity_transform_pipeline"), (0x06000FA8, "cmd02_scene_renderer"),
    (0x060024DC, "entity_render_loop"), (0x06003024, "main_coordinator_short"),
    (0x060032D4, "display_list_init"), (0x06003368, "coord_transform"),
    (0x0600350A, "frustum_cull"), (0x0600358A, "span_filler_short"),
    (0x060036DE, "span_pipeline_loop_36DE"), (0x060039F0, "slave_scene_handler_39F0"),
    (0x06004274, "fb_span_writer_4274"), (0x060042AC, "fb_span_writer_42AC"),
    (0x060043F0, "completion_43F0"), (0x06004400, "dmac_dreq_handler_044xx"),
    (0x0600450A, "dreq_copy_wait_0450A"), (0x060048D0, "reciprocal_table"),
    (0x06004AD0, "huffman_renderer"),
]
ROM_ANCHORS = [(0x02222200, "engine_3d_core"), (0x02300000, "expansion_rom")]


def norm_sh2(pc):
    if 0x26000000 <= pc < 0x26010000 or 0x22000000 <= pc < 0x22400000:
        pc -= 0x20000000
    if 0x06000000 <= pc < 0x0600C000:
        return 0x02020000 + (pc - 0x06000000)
    return pc


def sh2_table():
    tbl = sorted([(0x02020000 + (a - 0x06000000), n) for a, n in ANCHORS]
                 + ROM_ANCHORS + [(0xC0000000, "sram_pipeline1_1748B")])
    return [t[0] for t in tbl], [t[1] for t in tbl]


def main():
    census = json.load(open(sys.argv[1]))
    starts, names = sh2_table()
    result = {}
    for cpu in ("master", "slave"):
        c = census["cpus"][cpu]
        per = {}
        for pc, k in c["pcs"]:
            a = norm_sh2(int(pc, 16))
            name = "sram_pipeline1_1748B" if a >= 0xC0000000 else \
                names[bisect.bisect_right(starts, a) - 1]
            per[name] = per.get(name, 0) + k
        tot = c["fetches"]
        result[cpu] = dict(sorted(per.items(), key=lambda x: -x[1]))
        print(f"\n=== {cpu} — {tot:,} fetches ===")
        for name, k in sorted(per.items(), key=lambda x: -x[1]):
            if k * 100 >= tot:
                print(f"  {k:>9,}  {100.0*k/tot:5.1f}%  {name}")
    json.dump(result, open(sys.argv[2], "w"), indent=1)


if __name__ == "__main__":
    main()
