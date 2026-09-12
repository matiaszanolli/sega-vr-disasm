#!/bin/bash
#
# Build both libretro cores.
#
# Two configurations are needed and they cannot share an object tree: the
# Makefile has no dependency on the use_sh2drc define, so switching it reuses
# stale objects and the link fails with an undefined sh2_execute_drc -- or, if
# it happens to link, produces a core that is a silent mix of the two. Each
# build therefore gets a full clean.
#
#   picodrive_libretro.so         DRC. Fast. Use for long profiling runs.
#   picodrive_libretro_timing.so  Interpreter, use_sh2drc=0. Slower, and the
#                                 only core where VRD_SH2_TIMING=1 works --
#                                 the recompiler keeps the live cycle count
#                                 packed in SR around a memory call, so the
#                                 wait-state charge cannot be applied there.
#
set -e
cd "$(dirname "$0")/third_party/picodrive"
J=${J:-8}

echo "==> Cleaning..."
make -f Makefile.libretro clean >/dev/null 2>&1 || true

echo "==> Building timing core (use_sh2drc=0)..."
make -f Makefile.libretro use_sh2drc=0 -j"$J" >/dev/null
mv picodrive_libretro.so picodrive_libretro_timing.so

echo "==> Cleaning..."
make -f Makefile.libretro clean >/dev/null 2>&1 || true

echo "==> Building DRC core..."
make -f Makefile.libretro -j"$J" >/dev/null

echo
ls -la picodrive_libretro.so picodrive_libretro_timing.so
