#!/usr/bin/env bash
# dpa-os — host-check.sh
# Checks the BUILD HOST against LFS 12.4, Chapter 2.2 "Host System Requirements".
# Source (checked 2026-11-29):
#   https://www.linuxfromscratch.org/lfs/view/12.4/chapter02/hostreqs.html
#
# Usage:
#   bash scripts/host-check.sh
#   LFS=/mnt/lfs bash scripts/host-check.sh
#
# Exit 0 = all checks PASS (or only warnings). Exit 1 = at least one FAIL.
# This script only READS the host. It installs nothing and changes nothing,
# except a tiny g++ compile test in a temp dir (cleaned up afterwards).

set -u
LC_ALL=C
PATH=/usr/bin:/bin:/usr/sbin:/sbin

FAIL=0
WARN=0

pass() { printf 'PASS: %s\n' "$1"; }
fail() { printf 'FAIL: %s\n' "$1"; FAIL=1; }
warn() { printf 'WARN: %s\n' "$1"; WARN=1; }

# ver_check <label> <command> <minimum-version>
# Adapted from the LFS book's own version-check.sh (same logic, same minimums).
ver_check() {
  local label="$1" cmd="$2" min="$3" v=""
  if ! type -p "$cmd" >/dev/null 2>&1; then
    fail "$label: cannot find '$cmd' (need >= $min)"
    return
  fi
  v=$("$cmd" --version 2>&1 | grep -E -o '[0-9]+\.[0-9.]+[a-z]*' | head -n1)
  if [ -z "$v" ]; then
    fail "$label: could not parse a version from '$cmd --version'"
    return
  fi
  if printf '%s\n' "$min" "$v" | sort --version-sort --check 2>/dev/null; then
    pass "$label $v >= $min"
  else
    fail "$label $v is TOO OLD (need >= $min)"
  fi
}

echo "== dpa-os host check — LFS 12.4 =="
echo "Host: $(uname -srm)  |  $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo

echo "-- Tools (LFS 12.4, Ch. 2.2.2) --"
# Coreutils first: --version-sort needs Coreutils >= 7.0 (book's own note).
ver_check Coreutils sort 8.1
ver_check Bash bash 3.2
ver_check Binutils ld 2.13.1
ver_check Bison bison 2.7
ver_check Diffutils diff 2.8.1
ver_check Findutils find 4.2.31
ver_check Gawk gawk 4.0.1
ver_check GCC gcc 5.4
ver_check "GCC (C++)" g++ 5.4
ver_check Grep grep 2.5.1a
ver_check Gzip gzip 1.3.12
ver_check M4 m4 1.4.10
ver_check Make make 4.0
ver_check Patch patch 2.5.4
ver_check Perl perl 5.8.8
ver_check Python python3 3.4
ver_check Sed sed 4.1.5
ver_check Tar tar 1.22
ver_check Texinfo texi2any 5.0
ver_check Xz xz 5.0.0
# Extra tools the book's build also needs in practice (not in the 2.2 list,
# but required by download/build scripts and by BLFS later).
for t in bzip2 wget curl git qemu-system-x86_64; do
  if type -p "$t" >/dev/null 2>&1; then pass "extra tool: $t found"; else warn "extra tool: $t NOT found (needed later: bzip2/wget/curl/git for sources, qemu for testing)"; fi
done

echo
echo "-- Kernel --"
KVER="$(uname -r | grep -E -o '^[0-9.]+')"
if printf '%s\n' "5.4" "$KVER" | sort --version-sort --check 2>/dev/null; then
  pass "Linux kernel $KVER >= 5.4"
else
  fail "Linux kernel $KVER is TOO OLD (need >= 5.4)"
fi
if mount | grep -q 'devpts on /dev/pts' && [ -e /dev/ptmx ]; then
  pass "Linux kernel supports UNIX 98 PTY"
else
  fail "Linux kernel does NOT support UNIX 98 PTY"
fi

echo
echo "-- Symlinks (book requires these exact targets) --"
if readlink -f /bin/sh 2>/dev/null | grep -qi bash; then pass "/bin/sh -> bash"; else fail "/bin/sh is NOT bash ($(readlink -f /bin/sh 2>/dev/null || echo unknown))"; fi
if awk --version 2>&1 | grep -qi GNU; then pass "awk is GNU awk"; else fail "awk is NOT GNU awk"; fi
if yacc --version 2>&1 | grep -qi bison; then pass "yacc is Bison"; else fail "yacc is NOT Bison"; fi

echo
echo "-- Compiler smoke test --"
TMPD="$(mktemp -d)"
if printf 'int main(){}' | g++ -x c++ - -o "$TMPD/a.out" 2>/dev/null && [ -x "$TMPD/a.out" ]; then
  pass "g++ works"
else
  fail "g++ does NOT work"
fi
rm -rf "$TMPD"

echo
echo "-- Hardware / disk --"
CORES="$(nproc 2>/dev/null || echo 0)"
echo "CPU cores: $CORES"
if [ "$CORES" -ge 4 ]; then pass "CPU: $CORES cores (>= 4 recommended by the book)"; else warn "CPU: only $CORES core(s) — book recommends >= 4; build will be much slower"; fi
RAM_GB="$(free -g 2>/dev/null | awk '/^Mem:/ {print $2}')"
echo "RAM: ${RAM_GB:-?} GB"
if [ "${RAM_GB:-0}" -ge 8 ]; then pass "RAM: ${RAM_GB} GB (>= 8 GB recommended by the book)"; elif [ "${RAM_GB:-0}" -ge 4 ]; then warn "RAM: ${RAM_GB} GB — book recommends >= 8 GB; build will work but be slower, use swap"; else fail "RAM: ${RAM_GB:-?} GB — less than 4 GB is not enough to build GCC/glibc reliably"; fi
LFS_DIR="${LFS:-/mnt/lfs}"
FREE_GB="$(df -BG --output=avail "$(dirname "$LFS_DIR")" 2>/dev/null | tail -n1 | tr -dc '0-9')"
echo "Free disk near $LFS_DIR: ${FREE_GB:-?} GB (need >= 20 GB; book: 10 GB minimal, 20-30 GB recommended)"
if [ "${FREE_GB:-0}" -ge 20 ]; then pass "Disk: ${FREE_GB} GB free >= 20 GB"; elif [ "${FREE_GB:-0}" -ge 10 ]; then warn "Disk: only ${FREE_GB} GB free — minimal LFS needs ~10 GB, BLFS/desktop needs 20-30 GB"; else fail "Disk: only ${FREE_GB:-?} GB free — need at least 20 GB"; fi

echo
if [ "$FAIL" -ne 0 ]; then
  echo "RESULT: FAIL — fix the FAIL lines above before building."
  exit 1
elif [ "$WARN" -ne 0 ]; then
  echo "RESULT: PASS with warnings — build can start, but expect it to be slow / need extra tools."
  exit 0
else
  echo "RESULT: PASS — host looks ready for LFS 12.4."
  exit 0
fi
