# DPA-OS

OS Linux yang dibangun **dari nol** buat laptop Acer Aspire ES1-132 (x86_64), **tampilannya kayak Windows** tapi tetap ringan dan dioptimasi. Nama DPA dari username laptopmu, `depa`. Tujuannya: OS yang super ringan, nggak ada bloat, tampilan familiar kayak Windows, dan sudah siap buat coding. **Tanpa AI apapun** — keputusan 2026-11-30: tidak ada AI lokal maupun cloud di DPA-OS. Tidak ada Ollama / OpenCode / Hermes, tidak ada asisten AI, Copilot, atau layanan AI lain. OS ini murni sistem operasi, biar makin ringan dan privasi penuh.

> ⚠️ **Jujur dulu: ini baru scaffold, BUKAN OS yang sudah jadi.**
> Yang ada di repo ini baru rencana, config, dan script persiapan. Belum ada satu paket LFS pun yang di-build. Build LFS beneran itu butuh **5–20+ jam** (di laptop ini bisa lebih lama lagi karena CPU-nya cuma 2 core), dan harus dites di QEMU dulu. Jangan install apa pun ke laptop beneran sebelum QEMU boot-nya lolos.

## Tampilan kayak Windows — gimana caranya?

DPA-OS **bukan Windows beneran**, tapi Linux yang dibikin terasa kayak Windows. Desain lengkapnya di [docs/windows-look.md](docs/windows-look.md). Ringkasnya:

- Desktop **LXQt**, panel/taskbar di **bawah**, tombol Start di kiri bawah
- Start menu (lxqt-menu), taskbar + system tray + jam di kanan, kayak Windows
- Tema gelap/terang + ikon Windows-like, window button minimize / maximize / close di kanan atas
- File manager PCManFM-Qt, tampilan folder kayak Explorer
- Yang **nggak** ada: telemetry Windows, update paksa, bloat, dan beratnya Windows 11 — DPA-OS target idle RAM < 600 MB, Windows 11 di laptop ini bakal ngos-ngosan

## Kenapa LFS 12.4?

- **LFS 12.4** (rilis 1 September 2025) adalah versi SysVinit terakhir yang masih dirawat penuh — versi 13.x ke atas sudah systemd-only, jadi kalau mau SysVinit, 12.4 itu pilihan yang bener.
- Toolchain-nya sudah terverifikasi dari buku resmi: kernel **6.16.1**, GCC **15.2.0**, glibc **2.42**, binutils **2.45**, Python **3.13.7**.
- Buku resminya: https://www.linuxfromscratch.org/lfs/view/12.4/
- Download source-nya: https://www.linuxfromscratch.org/lfs/downloads/12.4/ (`wget-list-sysv`, `md5sums`)

## Target hardware — TERVERIFIKASI 2026-11-30

- Acer Aspire ES1-132, x86_64, UEFI
- CPU Intel Celeron N3350 @ 1.10GHz (2 core, max 2.4GHz, Apollo Lake)
- RAM **5,6 GiB**
- SSD **SATA 128GB JOINT H500** — **bukan eMMC, bukan NVMe**. Catatan: saat dicek 2026-11-30, disk laptop tinggal **5,8 GB kosong (95% penuh)** — bersihin dulu sebelum build/install apa pun
- Grafis Intel HD Graphics 500, driver `i915`
- WiFi **Intel Dual Band Wireless-AC 3168NGW [8086:24fb], driver `iwlwifi`** (firmware `iwlwifi-3168-*.ucode`)
- Ethernet Realtek RTL8111/8168, driver `r8169`
- Audio Intel, driver `snd_hda_intel`
- Ubuntu 26.04.1 LTS, kernel 7.0.0-38-generic (saat dicek)

## Yang akan ada di dpa-os

- Kernel minimal 6.16.1, dioptimasi buat Apollo Lake, tanpa driver yang nggak dipakai
- **SysVinit** (bukan systemd) — dipilih karena lebih ringan, lebih simpel, dan lebih gampang di-debug di laptop RAM kecil. Systemd itu berat dan kompleks; buat OS minimal, SysVinit + lfs-bootscripts sudah cukup.
- BusyBox / coreutils, bash, util-linux — tools dasar
- Desktop ringan **LXQt, tampilan Windows-like** (BLFS, setelah base system jalan) — lihat `docs/windows-look.md`
- Python 3.13, git, vim
- **Tanpa AI apapun** — tidak ada Ollama / OpenCode / Hermes, tidak ada asisten AI / layanan AI lain di DPA-OS (keputusan 2026-11-30)
- Ungoogled Chromium sebagai browser

Yang **nggak** akan ada: snap, flatpak, telemetry, service yang nggak perlu, desktop berat (GNOME/KDE).

## Fase build (0–7)

| Fase | Isi | Status |
| --- | --- | --- |
| 0 | Persiapan: host check, partisi, user `lfs`, download sources | ✅ script ada, build belum jalan |
| 1 | Cross-toolchain (LFS Bab 5) | ⏳ TODO |
| 2 | Temp tools + chroot (LFS Bab 6–7) | ⏳ TODO |
| 3 | Sistem dasar (LFS Bab 8) | ⏳ TODO |
| 4 | Konfigurasi sistem (LFS Bab 9) | ⏳ TODO |
| 5 | Kernel + GRUB (LFS Bab 10) | ⏳ TODO |
| 6 | BLFS: LXQt, Xorg, Python, git | ⏳ TODO |
| 7 | QEMU image / ISO, tes boot | ⏳ TODO |

Detail lengkapnya ada di [PLAN.md](PLAN.md).

## Cara jalanin (sekarang)

```bash
# 1. Cek host kamu siap atau belum (hanya baca, nggak ngubah apa-apa)
bash scripts/host-check.sh

# 2. Lihat daftar source yang akan di-download (tanpa download)
bash scripts/download-sources.sh --dry-run

# 3. Download beneran (~500 MB, butuh internet)
bash scripts/download-sources.sh

# 4. Persiapan $LFS (butuh root, dan HANYA fase ini yang sudah jalan)
sudo bash scripts/build.sh --phase prepare --dry-run
sudo bash scripts/build.sh --phase prepare
```

Fase 1–7 sekarang masih stub: kalau dijalankan, script-nya akan bilang TODO dan berhenti, bukan pura-pura berhasil.

## ⚠️ Safety — baca dulu sebelum build

1. **Backup data laptop dulu.** Build LFS itu utak-atik partisi dan bootloader; salah sedikit bisa bikin data hilang atau laptop nggak bisa boot.
2. **Tes di QEMU dulu, jangan langsung di laptop.** Kriteria lolos ada di PLAN.md (boot sampai login, network jalan, bisa jalanin binary).
3. **Jangan build di laptop langsung kalau bisa** — buku LFS menyarankan host minimal 4 core dan 8 GB RAM. Laptop ini cuma 2 core / 5,6 GB RAM, jadi build-nya akan sangat lama. Lebih baik build di mesin yang lebih kuat atau VM, terus image-nya yang dipindah.
4. **Ikuti buku LFS persis.** Jangan loncat versi paket — versi di atas itu yang sudah dites bareng. Kalau ada yang gagal, cek errata dulu: https://www.linuxfromscratch.org/lfs/errata/12.4/

## Isi repo

```
dpa-os/
├── README.md
├── PLAN.md
├── .gitignore
├── docs/
│   └── windows-look.md  # desain tampilan Windows-like (LXQt)
├── configs/
│   ├── dpa-os.conf    # config pusat build (versi, hostname, timezone, model)
│   └── kernel.config    # catatan/fragment config kernel (BELUM dites, WiFi iwlwifi sudah terverifikasi)
└── scripts/
    ├── host-check.sh          # cek host sesuai LFS 12.4 Bab 2.2
    ├── download-sources.sh    # download + verifikasi MD5 source LFS
    └── build.sh               # driver build per fase (baru fase 0 yang jalan)
```

## Status

- Scaffold DPA-OS v0.1.0 — 2026-11-30 (dari scaffold idris-os v0.1.0, diganti nama + tampilan Windows-like, spek laptop terverifikasi)
- Belum di-publish ke GitHub
- Belum ada build, belum ada ISO, belum ada QEMU test
