#!/usr/bin/env bash
# dpa-os — build.sh (resumable driver)
# Drives the LFS 12.4 build in phases. See PLAN.md for the chapter mapping.
#
# Usage:
#   bash scripts/build.sh --help
#   bash scripts/build.sh --list
#   sudo bash scripts/build.sh --phase prepare [--dry-run]
#   sudo bash scripts/build.sh --phase toolchain   # NOT YET IMPLEMENTED
#
# Safety:
# - Phase 0 (prepare) is the ONLY phase implemented in this scaffold.
# - Later phases are stubs: they print a clear TODO and exit 1.
#   Do NOT fake a successful build — a half-built $LFS is worse than none.
# - This script refuses to run prepare if LFS is unset, empty, or "/".
# - Never run the build on the real laptop disk. Build in QEMU / a
#   dedicated partition or VM first (see PLAN.md Phase 0).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck disable=SC1091
if [ -f "$REPO_DIR/configs/dpa-os.conf" ]; then
  . "$REPO_DIR/configs/dpa-os.conf"
fi

LFS="${LFS:-/mnt/lfs}"
PHASE=""
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: build.sh --phase <name> [--dry-run] [--help]

Phases (see PLAN.md):
  prepare     Phase 0 — create $LFS, lfs user, directory layout (IMPLEMENTED)
  toolchain   Phase 1 — LFS Ch. 5 cross-toolchain (TODO, not implemented)
  chroot      Phase 2 — LFS Ch. 6-7 temp tools + chroot (TODO)
  system      Phase 3 — LFS Ch. 8 basic system software (TODO)
  config      Phase 4 — LFS Ch. 9 system configuration (TODO)
  kernel      Phase 5 — LFS Ch. 10 kernel + GRUB + fstab (TODO)
  blfs        Phase 6 — BLFS: LXQt, Python, git (TODO)
  image       Phase 7 — QEMU image / ISO from the finished system (TODO)

Options:
  --phase NAME   run one phase
  --dry-run      print what would be done, do nothing
  --list         list phases and exit
  --help         show this help
EOF
}

list_phases() {
  echo "prepare (implemented) | toolchain chroot system config kernel blfs image (TODO)"
}

die() { echo "error: $*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --phase) PHASE="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --list) list_phases; exit 0 ;;
    --help|-h) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

[ -n "$PHASE" ] || { usage >&2; exit 2; }

# --- Phase 0: prepare (LFS Ch. 2 + Ch. 4) — IMPLEMENTED ---
phase_prepare() {
  echo "== dpa-os Phase 0: prepare (LFS Ch. 2, 4) =="
  echo "LFS=$LFS  target=$LFS_TARGET  jobs=$DPA_JOBS"
  if [ -z "${LFS:-}" ] || [ "$LFS" = "/" ]; then
    die "LFS must be set to a dedicated directory, never / or empty (got: '${LFS:-}')"
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] would: mkdir -p $LFS/{etc,var,usr/{bin,lib,sbin},sources,tools}"
    echo "[dry-run] would: groupadd lfs / useradd lfs (if missing), chown lfs $LFS/{usr,lib,var,etc,bin,sbin,tools,sources}"
    echo "[dry-run] would: NOT touch any other disk or partition"
    return 0
  fi
  if [ "$(id -u)" -ne 0 ]; then
    die "phase prepare must run as root (sudo). It creates $LFS and the lfs user."
  fi
  mkdir -pv "$LFS"
  mkdir -pv "$LFS"/{etc,var,usr/{bin,lib,sbin},tools,sources}
  # LFS Ch. 4.2: the lfs user owns the build tree so the toolchain
  # is built as an unprivileged user, not as root.
  if ! getent group lfs >/dev/null; then groupadd lfs; echo "created group lfs"; fi
  if ! id lfs >/dev/null 2>&1; then
    useradd -s /bin/bash -g lfs -m -k /dev/null lfs
    echo "created user lfs"
  fi
  chown -v lfs "$LFS"/{usr,lib,var,etc,bin,sbin,tools,sources}
  # LFS Ch. 4.2: /tools symlink used by the cross-toolchain.
  if [ -e /tools ] || [ -L /tools ]; then
    echo "/tools already exists: $(readlink -f /tools)"
  else
    ln -sv "$LFS/tools" /
    echo "created /tools -> $LFS/tools"
  fi
  echo "Phase 0 done. Next: download sources (scripts/download-sources.sh), then Phase 1 (toolchain) — not yet implemented."
}

# --- Later phases: stubs, deliberately NOT implemented yet ---
todo_phase() {
  local name="$1" chapters="$2"
  echo "TODO: phase '$name' ($chapters) is NOT YET IMPLEMENTED."
  echo "See PLAN.md for the chapter mapping. Do not run a partial build."
  echo "Next build step: implement '$name' following the LFS 12.4 book exactly, one package at a time, with a test after each chapter."
  exit 1
}

case "$PHASE" in
  prepare)   phase_prepare ;;
  toolchain) todo_phase toolchain "LFS Ch. 5 cross-toolchain" ;;
  chroot)    todo_phase chroot "LFS Ch. 6-7 temp tools + chroot" ;;
  system)    todo_phase system "LFS Ch. 8 basic system software" ;;
  config)    todo_phase config "LFS Ch. 9 system configuration" ;;
  kernel)    todo_phase kernel "LFS Ch. 10 kernel + GRUB + fstab" ;;
  blfs)      todo_phase blfs "BLFS: LXQt, Xorg, Python, git, " ;;
  image)     todo_phase image "QEMU image / ISO packaging" ;;
  *) die "unknown phase: $PHASE (run --list)" ;;
esac
