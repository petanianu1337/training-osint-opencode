# Instalasi dan Troubleshooting

Panduan ini berlaku untuk Ubuntu Desktop 24.04, Ubuntu Server 24.04, dan Kali Linux yang masih
mendapat pembaruan. Peserta memasang tool pada perangkat masing-masing. `VPS-Attack` hanya dipakai
instruktur dan credential-nya tidak dibagikan.

## Kebutuhan minimum

- Arsitektur `x86_64` atau `arm64`.
- RAM 4 GiB. Chromium lebih nyaman dengan RAM 8 GiB.
- Ruang kosong minimal 5 GiB pada filesystem workspace.
- Akses internet untuk package resmi, package yang sudah dipin, model OpenCode, dan domain lab.
- Hak `sudo` untuk memasang dependency sistem.
- Workspace latihan yang tidak berisi dokumen pribadi, credential, atau konfigurasi browser utama.

## Tahap 1: pemeriksaan tanpa instalasi

Masuk ke root repository yang diberikan instruktur, lalu jalankan:

```bash
./checks/preflight.sh --profile participant
./checks/verify.sh --framework-only
./install.sh --profile participant --dry-run
```

`preflight.sh` hanya membaca identitas OS, arsitektur, RAM, disk, PATH, dan ketersediaan command.
Dry-run hanya menampilkan rencana modul. Kedua perintah tidak mengubah SSH, firewall, user, port,
atau service.

Pastikan `SCAFFOLD_ONLY=false` di `versions.env` sebelum menjalankan instalasi nyata. Release
pelatihan sudah dibuka setelah pengujian Task 12 selesai.

## Tahap 2: instalasi setelah instruktur membuka lock

Pada release pelatihan yang sudah dibuka, jalankan:

```bash
./install.sh --profile participant
./checks/verify.sh
```

Installer memproses dependency sistem, pemeriksaan OpenCode, empat skill project-scoped,
OpenOSINT MCP, Playwright MCP dengan Chromium terisolasi, serta Sherlock dan helper evidence.
Jangan menjalankan modul installer secara acak kecuali instruktur sedang melakukan troubleshooting.

## Memulai OpenCode

Jalankan OpenCode dari root repository agar konfigurasi dan skill project-scoped dapat ditemukan:

```bash
opencode
```

Pilih provider dan model yang disetujui instruktur. Simpan API key melalui mekanisme credential
provider atau environment lokal. Jangan menulis API key di prompt, screenshot, transcript,
`opencode.json`, laporan, atau repository.

## Pemeriksaan sebelum praktik

```bash
./checks/verify.sh
osint-case init ST-09
```

Perintah kedua membuat workspace evidence dengan permission `0700`. Perintah username baru dapat
dijalankan setelah instruktur mengaktifkan domain dan URL lab dalam allowlist.

## Troubleshooting

### OS tidak didukung

Gunakan Ubuntu atau Kali Linux. Installer menolak distro lain karena nama package dan perilaku
runtime belum diuji. Jangan memaksa instalasi dengan menghapus pemeriksaan OS.

### RAM atau disk kurang

Tutup aplikasi berat, kosongkan ruang pada filesystem workspace, lalu jalankan preflight kembali.
Jika Chromium gagal karena resource, gunakan fallback evidence statis yang diberikan instruktur.

### `opencode: command not found`

Buka terminal baru setelah instalasi. Pastikan `${HOME}/.local/bin` tersedia di `PATH`:

```bash
export PATH="${HOME}/.local/bin:${PATH}"
opencode --version
```

Jangan memasang OpenCode melalui Snap sebagai jalan pintas karena versi dan lokasi binary dapat
berbeda dari versi yang dipin pelatihan.

### Versi OpenCode berbeda

Catat output `opencode --version` dan sampaikan kepada instruktur tanpa menyertakan konfigurasi
provider. Installer mempertahankan instalasi yang kompatibel dan tidak boleh menimpa konfigurasi
yang sudah ada tanpa review.

### Model tidak merespons

Periksa konektivitas dan status provider. Jangan mengirim API key melalui chat. Jika provider tetap
gagal, gunakan alur manual pada fallback exercise dan lanjutkan pencatatan evidence.

### MCP tidak muncul

Pastikan OpenCode dijalankan dari root repository. Periksa bahwa instalasi selesai dan
`checks/verify.sh` lulus. Jangan mengaktifkan capability tambahan atau menghapus allowlist.

### Chromium atau Playwright gagal

Jalankan `checks/verify.sh`, periksa ruang disk, lalu ulangi dari terminal baru. Jangan memakai
profil browser pribadi. Gunakan fallback screenshot dan snapshot statis bila instruktur
mengaktifkannya.

### Sherlock tidak menemukan profil

Pastikan instruktur sudah mengaktifkan domain serta URL lab dan DNS dapat menyelesaikan
`osint.lab-hw.my.id`. Hasil kosong tetap dicatat sebagai negative finding. Jangan mengganti
manifest lokal dengan daftar situs publik.

### Domain lab tidak dapat dibuka

Hentikan request berulang. Catat waktu, pesan error, dan hasil DNS yang relevan. Tunggu keputusan
instruktur atau gunakan paket fallback. Jangan memindai alamat IP VPS.

### Kali Linux menolak instalasi Python global

Itu merupakan perlindungan environment Python. Installer menggunakan `pipx` atau environment
terisolasi. Jangan memakai `sudo pip install` atau flag yang menonaktifkan perlindungan package
sistem.

## Penghapusan setelah pelatihan

Hapus API key sementara, cookie, token, dan browser profile latihan segera setelah tidak diperlukan.
Hapus evidence serta transcript maksimal tujuh hari setelah pelatihan, kecuali kantor memberikan
kebijakan retensi tertulis yang berbeda.
