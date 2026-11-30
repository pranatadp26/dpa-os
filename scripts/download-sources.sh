#!/usr/bin/env bash
# dpa-os — download-sources.sh
# Downloads the LFS 12.4 SysVinit source tarballs + patches and verifies MD5s.
#
# Official source (checked 2026-11-29):
#   https://www.linuxfromscratch.org/lfs/downloads/12.4/
#   - wget-list-sysv   (SysVinit edition — dpa-os uses SysVinit, not systemd)
#   - md5sums
#   - lfs-bootscripts-20250827.tar.xz
# Book, Ch. 3.1: "wget --input-file=wget-list-sysv --continue
#                 --directory-prefix=$LFS/sources" then "md5sum -c md5sums".
#
# Usage:
#   bash scripts/download-sources.sh [--dest DIR] [--dry-run] [--help]
#   LFS=/mnt/lfs bash scripts/download-sources.sh
#
# Default destination: $LFS/sources if LFS is set, else ./sources
# (in this repo). Nothing is downloaded by --dry-run; it only prints
# what WOULD be fetched and checks the list files are reachable.
# This script downloads ~500 MB of tarballs on a real run — do not run
# it casually on a metered connection.

set -u

BASE_URL="https://www.linuxfromscratch.org/lfs/downloads/12.4"
WGET_LIST="wget-list-sysv"
DEST="${LFS:-}/sources"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: download-sources.sh [--dest DIR] [--dry-run] [--help]

  --dest DIR   destination directory for sources (default: $LFS/sources, else ./sources)
  --dry-run    only fetch wget-list-sysv + md5sums and print the package list; download no tarballs
  --help       show this help

Official lists: https://www.linuxfromscratch.org/lfs/downloads/12.4/
  wget-list-sysv, md5sums, lfs-bootscripts-20250827.tar.xz
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dest) DEST="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

# If LFS was not set, fall back to ./sources relative to the repo root.
if [ -z "${LFS:-}" ] && [ "$DEST" = "/sources" ]; then
  DEST="./sources"
fi
# The ${LFS:-}/sources expansion above gives "/sources" when LFS is unset;
# fix that case explicitly.
if [ "$DEST" = "/sources" ]; then DEST="./sources"; fi

command -v wget >/dev/null || { echo "error: wget not found" >&2; exit 1; }
command -v md5sum >/dev/null || { echo "error: md5sum not found" >&2; exit 1; }

mkdir -p "$DEST"
echo "Destination: $DEST"
echo "Source lists: $BASE_URL/$WGET_LIST and $BASE_URL/md5sums"

# Fetch the list files themselves (small).
wget --continue --directory-prefix="$DEST" \
  "$BASE_URL/$WGET_LIST" "$BASE_URL/md5sums" \
  || { echo "error: could not fetch $WGET_LIST / md5sums from $BASE_URL" >&2; exit 1; }

echo "Packages in $WGET_LIST: $(grep -c . "$DEST/$WGET_LIST" 2>/dev/null || echo '?')"
if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY RUN — no tarballs downloaded. First 10 entries:"
  head -n 10 "$DEST/$WGET_LIST"
  echo "Run without --dry-run to download everything into $DEST."
  exit 0
fi

# Real download, resumable, exactly as the LFS book (Ch. 3.1) prescribes.
wget --input-file="$DEST/$WGET_LIST" --continue --directory-prefix="$DEST" \
  || { echo "error: wget download failed" >&2; exit 1; }

# Verify checksums inside the destination dir (md5sums lists bare filenames).
echo "Verifying MD5 checksums (md5sum -c md5sums)..."
(cd "$DEST" && md5sum -c md5sums) \
  || { echo "error: MD5 verification FAILED — do not build from these sources" >&2; exit 1; }

echo "OK: all LFS 12.4 SysV sources downloaded and MD5-verified in $DEST"
