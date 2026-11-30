# dpa-os — PLAN.md

Rencana build lengkap. Buku acuan: **Linux From Scratch 12.4 (SysVinit)**,
https://www.linuxfromscratch.org/lfs/view/12.4/ — ikuti buku itu persis,
file ini hanya peta jalan dan checkpoint, bukan pengganti buku.

## 0. Ringkasan keputusan

- Base: LFS 12.4 SysVinit, dirilis 1 September 2025. Toolchain: kernel 6.16.1,
  GCC 15.2.0, glibc 2.42, binutils 2.45, Python 3.13.7, lfs-bootscripts 20250827.
  Alasan pilih 12.4: ini versi SysVinit terakhir yang dirawat penuh; LFS 13.x
  ke atas sudah systemd-only (catatan rilis LFS 13.1: "We are no longer
  directly updating the System V version of LFS").
- Init: **SysVinit** — lebih ringan dan simpel daripada systemd, cocok buat
  RAM 5,6 GB (terverifikasi 2026-11-30). Konsekuensi: tidak ada `systemctl`, service diatur lewat
  lfs-bootscripts di `/etc/rc.d`.
- Target: x86_64 (`x86_64-lfs-linux-gnu`), hostname `dpa-os`,
  timezone `Asia/Jakarta`, locale `en_US.UTF-8`.
- Desktop: LXQt (BLFS). Browser: Ungoogled Chromium. Agent lokal:
  **Tanpa AI apapun** (keputusan 2026-11-30): tidak ada AI lokal maupun cloud di DPA-OS — tidak ada Ollama / OpenCode / Hermes, tidak ada asisten AI atau layanan AI lain.
- Build host: JANGAN build di Aspire langsung kalau ada pilihan lain.
  Buku LFS Bab 2.2.1 menyarankan CPU minimal 4 core dan RAM minimal 8 GB.
  Aspire 2 core / 5,6 GB RAM — build tetap bisa, tapi "significantly
  longer" kata buku. Perkiraan di bawah ini untuk host 4 core / 8 GB;
  di Aspire, kalikan 2–3x.

## 1. Kebutuhan

| Kebutuhan | Minimal | Disarankan |
| --- | --- | --- |
| Host CPU | 2 core | 4+ core |
| Host RAM | 4 GB (+ swap 2 GB) | 8 GB |
| Disk kosong | 10 GB (minimal LFS, Bab 2.4) | **20–30 GB** (LFS + BLFS + growth; buku: "A 30 GB partition is a reasonable size", "20 GB is a good compromise") |
| Host kernel | 5.4+ | 6.x |
| Host OS | Linux dengan glibc (bukan musl/Alpine) | Debian/Ubuntu/Fedora |
| Internet | untuk download ~500 MB source LFS + BLFS | stabil |

Cek host dulu: `bash scripts/host-check.sh` — harus PASS semua sebelum lanjut.
Perintah di host juga: `lscpu`, `free -h`, `lsblk`, `lspci -nnk` (buat
spek Aspire sudah terverifikasi 2026-11-30 (Celeron N3350, RAM 5,6 GB, WiFi iwlwifi AC 3168NGW, SSD SATA)).

## 2. Fase dan pemetaan bab LFS

### Fase 0 — Persiapan (LFS Bab 2–4) — script sudah ada
- `scripts/host-check.sh` — cek tool host (Bab 2.2).
- Partisi khusus LFS (Bab 2.4): minimal 10 GB, disarankan 20–30 GB ext4,
  + swap 2 GB, + partisi BIOS Boot 1 MB kalau GPT, + /boot 200 MB.
  JANGAN pakai partisi sistem yang sedang jalan.
- `scripts/download-sources.sh` — download `wget-list-sysv` + `md5sums`
  dari https://www.linuxfromscratch.org/lfs/downloads/12.4/,
  lalu `wget --input-file=wget-list-sysv --continue --directory-prefix=$LFS/sources`
  dan `md5sum -c md5sums` (Bab 3.1). Jumlah paket: ~83 paket LFS.
- `scripts/build.sh --phase prepare` — buat `$LFS` (default `/mnt/lfs`),
  layout direktori, user/group `lfs`, symlink `/tools` (Bab 2.6, 4.2–4.4).
- Checkpoint: `ls $LFS/sources` lengkap + MD5 lolos + `id lfs` ada.
- Estimasi: 0,5–1 jam (tergantung download).

### Fase 1 — Cross-toolchain (LFS Bab 5) — TODO
- Binutils-2.45 Pass 1, GCC-15.2.0 Pass 1, Linux-6.16.1 API Headers,
  Glibc-2.42, Libstdc++ dari GCC-15.2.0.
- Build sebagai user `lfs`, BUKAN root. Ikuti Bab 5 persis, jangan ubah
  urutan atau flag.
- Checkpoint: `$LFS/tools/bin/x86_64-lfs-linux-gnu-gcc --version` jalan,
  dan test compile hello world dengan cross-compiler.
- Estimasi: 1–3 jam (host 4 core), 3–6 jam (Aspire).

### Fase 2 — Temp tools + chroot (LFS Bab 6–7) — TODO
- Bab 6: M4, Ncurses, Bash, Coreutils, Diffutils, File, Findutils, Gawk,
  Grep, Gzip, Make, Patch, Sed, Tar, Xz, Binutils Pass 2, GCC Pass 2.
- Bab 7: masuk chroot, buat direktori/file penting, Gettext, Bison, Perl,
  Python-3.13.7, Texinfo, Util-linux, lalu bersihkan temp system.
- Checkpoint: bisa `chroot $LFS` dan `python3 --version` di dalam chroot.
- Estimasi: 1–2 jam (host 4 core), 2–4 jam (Aspire).

### Fase 3 — Sistem dasar (LFS Bab 8) — TODO
- ~70 paket: Man-pages, Iana-Etc, Glibc-2.42, Zlib, Bzip2, Xz, Lz4, Zstd,
  File, Readline, M4, Bc, Flex, Tcl, Expect, DejaGNU, Pkgconf, Binutils-2.45,
  GMP/MPFR/MPC, Attr, Acl, Libcap, Libxcrypt, Shadow, GCC-15.2.0, Ncurses,
  Sed, Psmisc, Gettext, Bison, Grep, Bash-5.3, Libtool, GDBM, Gperf, Expat,
  Inetutils, Less, Perl-5.42.0, XML::Parser, Intltool, Autoconf, Automake,
  OpenSSL-3.5.2, Kmod, Libelf, Libffi, Elfutils, Libtasn1, P11-kit, Tar,
  Texinfo, Vim, MarkupSafe, Jinja2, Meson, Coreutils-9.7, Check, Diffutils,
  Gawk, Findutils, Groff, GRUB-2.12, Less, Gzip, IPRoute2-6.16.0, Kbd,
  Libpipeline, Make, Patch, Man-DB, Procps, Psmisc, Systemd? TIDAK —
  SysVinit: SysVinit + Sysklogd + Sysvinit bootscripts, E2fsprogs, Util-linux,
  dan pembersihan akhir Bab 8.
- Checkpoint: setiap paket lolos test suite-nya (atau dicatat gagalnya);
  `ldd --version` di chroot menunjukkan glibc 2.42.
- Estimasi: 3–6 jam (host 4 core), 6–12 jam (Aspire). Ini fase terpanjang.

### Fase 4 — Konfigurasi sistem (LFS Bab 9) — TODO
- LFS-Bootscripts-20250827, konfigurasi network (DHCP/static),
  `/etc/fstab`, hostname `dpa-os`, timezone Asia/Jakarta,
  locale, keymap, `/etc/inputrc`, `/etc/shells`, systemd? tidak.
- Checkpoint: semua file di Bab 9 ada dan isinya sesuai hardware target.

### Fase 5 — Kernel + bootloader (LFS Bab 10) — TODO
- Linux-6.16.1: `make defconfig`, terapkan `configs/kernel.config`
  (fragment — HARUS diverifikasi dulu dengan `lspci`/`lsusb` Aspire,
  terutama driver WiFi (sudah terverifikasi: iwlwifi) dan storage (SATA, bukan eMMC/NVMe)), `make -j$(nproc)`,
  `make modules_install`, copy `bzImage` + `System.map` + `.config` ke /boot.
- GRUB-2.12: install ke disk QEMU dulu (bukan laptop), buat `grub.cfg`.
- `/etc/fstab` final.
- Checkpoint: kernel ter-build tanpa error, GRUB config valid.
- Estimasi: 0,5–1,5 jam.

### Fase 6 — BLFS: desktop + dev + agent (TODO, setelah base boot)
- Xorg, Mesa (Intel i915), LXQt + SDDM dengan tampilan Windows-like (lihat `docs/windows-look.md`: taskbar bawah, Start menu, tray + jam), font, audio (PulseAudio/PipeWire —
  pilih yang paling ringan; default: PipeWire kalau memungkinkan, kalau
  tidak PulseAudio), NetworkManager atau dhcpcd + wpa_supplicant.
- Dev: Python 3.13, git, curl, vim, htop.
- AI: **tidak ada sama sekali** — tidak ada Ollama / OpenCode / Hermes, tidak ada asisten AI atau layanan AI lain di DPA-OS (keputusan 2026-11-30).
- Browser: Ungoogled Chromium (build dari source itu berat — pertimbangkan
  binary / paket pihak ketiga yang tepercaya, atau tunda ke rilis berikutnya).
- Estimasi: 3–8 jam, tergantung berapa paket BLFS yang diambil.
  Chromium saja bisa makan waktu berjam-jam dan RAM besar — kemungkinan
  harus di-build di host yang lebih kuat, bukan di Aspire.

### Fase 7 — Image / ISO + tes QEMU (TODO)
- Buat disk image QEMU (qcow2, 30 GB) dari sistem yang sudah jadi,
  atau ISO live/installer (ini pekerjaan tambahan besar — rilis pertama
  cukup disk image QEMU + instruksi `dd` ke USB/disk).
- Tes di QEMU dengan `qemu-system-x86_64 -m 2048 -smp 2`.

## 3. Kriteria lolos tes QEMU (jangan install ke laptop sebelum ini lolos)

1. [ ] QEMU boot sampai login prompt, tanpa kernel panic.
2. [ ] Login sebagai root dan sebagai user biasa berhasil.
3. [ ] Network jalan: `ping -c 3 8.8.8.8` dan `ping -c 3 linuxfromscratch.org` lolos
      (atau minimal DHCP dapat IP).
4. [ ] Bisa jalanin binary yang di-build di LFS: `gcc --version`, `python3 --version`,
      `ls /usr/bin | head` normal.
5. [ ] Desktop LXQt bisa start (Fase 6): `startx` / SDDM muncul.
7. [ ] `df -h` dan `free -h` menunjukkan pemakaian idle yang wajar
      (target: idle RAM < 600 MB di LXQt; kalau lebih, cari service yang boros).
8. [ ] Reboot kedua tetap boot (bukan cuma sekali kebetulan).
9. [ ] Desktop LXQt tampil Windows-like: taskbar di bawah + Start menu di kiri.
10. [ ] Buka file manager, browser, dan terminal dari Start menu; window bisa minimize / maximize / close.
11. [ ] Idle RAM di LXQt < 600 MB.

## 4. Risiko yang sudah diketahui

- Build di Aspire (2 core / 5,6 GB RAM) akan sangat lama; GCC dan Chromium
  adalah titik paling berat. Solusi: build di host/VM yang lebih kuat.
- Driver WiFi Aspire sudah terverifikasi: Intel AC 3168NGW, `iwlwifi` — lihat `configs/kernel.config`.
- Storage sudah terverifikasi: SATA SSD, bukan eMMC/NVMe — jangan enable NVMe.
- Ungoogled Chromium dari source kemungkinan tidak muat di RAM 5,6 GB.
- LFS tidak punya package manager — update = rebuild paket manual.
  Itu disengaja (LFS memang begitu), tapi harus dicatat buat pengguna.

## 5. Urutan kerja berikutnya (next step)

1. Jalankan `bash scripts/host-check.sh` di host build, perbaiki FAIL-nya.
2. Jalankan `bash scripts/download-sources.sh --dry-run`, lalu download beneran.
3. Implementasi Fase 1 (`toolchain`) di `scripts/build.sh`, satu paket
   per commit, ikuti Bab 5 persis, dengan log per paket di `output/logs/`.
4. Lanjutkan Fase 2–5 dengan pola yang sama, lalu Fase 6–7.
5. Setiap fase: commit + catat waktu build dan error yang ditemui di PLAN ini.
