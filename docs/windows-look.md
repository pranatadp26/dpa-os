# DPA-OS — Tampilan Windows-like

DPA-OS itu Linux dari nol (LFS 12.4), tapi dibikin terasa kayak Windows.
Bukan Windows beneran — nggak ada lisensi Windows, nggak ada .exe yang jalan
langsung (pakai Wine kalau butuh), nggak ada telemetry dan update paksa.
Yang ditiru: **layout dan kebiasaan pakainya**, bukan kode Windows.

## 1. Layout yang ditiru

| Windows | DPA-OS (LXQt) |
| --- | --- |
| Taskbar di bawah, Start di kiri bawah | `lxqt-panel`, posisi `Bottom`, di bawah |
| Start menu | `lxqt-menu` / main menu, tombol Start di kiri panel |
| Taskbar: app yang lagi jalan + pinned | `lxqt-taskbar`, show only windows, pinned apps |
| System tray + jam di kanan bawah | `lxqt-tray`, `lxqt-clock`, volume + network + baterai |
| File Explorer | PCManFM-Qt, sidebar + folder, tampilan ikon/list |
| Window: minimize / maximize / close di kanan atas | Openbox, tema Windows-like, tombol di kanan |
| Desktop: ikon This PC / folder di desktop | `lxqt-desktop`, ikon Computer + Home |
| Settings | `lxqt-config`, dikelompokkan kayak Settings Windows |
| Search di Start | menu LXQt + `lxqt-runner` (Alt+F2) |

## 2. Paket yang dibutuhkan (Fase 6, BLFS)

- `lxqt-panel`, `lxqt-session`, `lxqt-config`, `lxqt-runner`, `lxqt-menu`
- `pcmanfm-qt`, `lxqt-notificationd`, `lxqt-powermanagement`
- `openbox` (window manager, ringan) + `obconf-qt`
- Tema: cari tema Openbox + LXQt yang Windows-like, misal tema gelap
  dengan aksen biru, dan ikon set yang mirip Windows (bukan tema bawaan
  yang polos). Tema itu cuma tampilan — jangan pasang tema yang butuh
  service berat.
- Font: font yang gampang dibaca di layar kecil (Aspire ini layarnya
  11,6 inci), ukuran default jangan terlalu kecil.
- Wallpaper: wallpaper default DPA-OS (nanti dibuat, bukan wallpaper
  Windows yang ber-copyright).

## 3. Config panel (target, bukan config final)

File yang akan dibuat di Fase 6, di `~/.config/lxqt/panel.conf`:

- Panel di bawah (`position=Bottom`), tinggi ~36px, warna gelap
- Widget kiri ke kanan: Start menu, taskbar, spacer, tray, clock
- Clock format kayak Windows: `HH:mm` + tanggal `dd/MM/yyyy`
- Show desktop button di ujung kanan (opsional, kayak Windows)

File `configs/lxqt-panel.conf` (template) akan ditambah di Fase 6 setelah
LXQt berhasil di-build — jangan bikin config-nya sekarang sebelum paketnya
ada, nanti malah nggak cocok versinya.

## 4. Yang sengaja TIDAK ditiru dari Windows

- Update paksa + restart paksa: tidak ada. Update di DPA-OS itu manual,
  karena LFS memang tidak punya package manager.
- Telemetry / iklan di Start menu: tidak ada.
- Antivirus bawaan yang berat: tidak ada. Jaga kebiasaan pakai yang aman.
- Cortana / asisten cloud / AI lokal: tidak ada di DPA-OS (keputusan 2026-11-30).
- Beratnya Windows 11: tidak. Target idle RAM DPA-OS < 600 MB di LXQt,
  sementara Windows 11 di Celeron N3350 + RAM 5,6 GB bakal ngos-ngosan
  dan disk 128 GB cepat habis.

## 5. Kriteria lolos (tampilan)

Ditambah ke kriteria QEMU di PLAN.md:

9. [ ] Desktop LXQt tampil dengan taskbar di bawah + Start menu di kiri.
10. [ ] Buka file manager, browser, dan terminal dari Start menu.
11. [ ] Window bisa minimize / maximize / close dari tombol kanan atas.
12. [ ] Idle RAM di LXQt < 600 MB.
