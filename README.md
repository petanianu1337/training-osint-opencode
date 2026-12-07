# Training OSINT dengan OpenCode

Repository peserta untuk pelatihan OSINT berbasis agentic AI. Seluruh target, persona, dan artefak
latihan bersifat sintetis. Gunakan repository ini hanya terhadap target yang tercantum dalam
[`SCOPE.md`](./SCOPE.md) dan [`config/allowed-targets.txt`](./config/allowed-targets.txt).

## Prasyarat

- Ubuntu Desktop/Server 24.04 atau Kali Linux yang masih mendapat pembaruan.
- Arsitektur `x86_64` atau `arm64`, RAM minimal 4 GiB, dan ruang kosong minimal 5 GiB.
- Akses `sudo` dan internet untuk mengambil dependency yang versinya sudah dikunci.
- Provider/model OpenCode yang diberikan instruktur. Model utama kelas adalah
  `kelontongai/glm-5.3-flash`; `kelontongai/deepseek-v4-flash` hanya menjadi fallback.

## Instalasi

```bash
git clone https://github.com/petanianu1337/training-osint-opencode.git
cd training-osint-opencode
./checks/preflight.sh --profile participant
./checks/verify.sh --framework-only
./install.sh --profile participant --dry-run
./install.sh --profile participant
./checks/verify.sh
```

Installer tidak mengubah SSH atau firewall. Detail Ubuntu/Kali dan troubleshooting tersedia di
[`participant/INSTALLATION.md`](./participant/INSTALLATION.md).

## Menjalankan latihan

1. Baca [`PARTICIPANT_RULES.md`](./PARTICIPANT_RULES.md) dan
   [`participant/osint-persona/CASE_BRIEF.md`](./participant/osint-persona/CASE_BRIEF.md).
2. Jalankan `opencode` dari root repository agar konfigurasi dan skill project-scoped ditemukan.
3. Buat workspace evidence dengan `osint-case init ST-09`.
4. Ikuti [`participant/PRACTICE_GUIDE.md`](./participant/PRACTICE_GUIDE.md) dan gunakan template
   pada direktori [`templates/`](./templates/).
5. Periksa submission sesuai [`participant/SUBMISSION.md`](./participant/SUBMISSION.md).

Health check lokal menggunakan `./checks/verify.sh`. Jika domain lab tidak tersedia, hentikan
request berulang dan tunggu paket fallback dari instruktur. Jangan mengganti target dengan layanan
publik.

## Materi peserta

- [`participant/slides/OSINT-dengan-OpenCode-Peserta.pptx`](./participant/slides/OSINT-dengan-OpenCode-Peserta.pptx)
- [`sesi1/`](./sesi1/) untuk konsep, instalasi, dan demo.
- [`sesi2/`](./sesi2/) untuk challenge, submission, dan reset workspace evidence.
- [`labs/osint-persona/artifacts/`](./labs/osint-persona/artifacts/) untuk artefak sintetis.

Repository ini sengaja tidak memuat answer key, source server lab, credential, konfigurasi VPS,
speaker notes, atau materi instruktur.

## Reset dan penghapusan

`osint-case init ST-09` membuat workspace kasus baru dengan permission privat. Setelah pelatihan,
hapus evidence, transcript, token, cookie, dan browser profile latihan maksimal tujuh hari, kecuali
ada kebijakan retensi tertulis yang berbeda. `./uninstall.sh --profile participant --dry-run`
menampilkan rencana penghapusan tool tanpa mengubah perangkat.

## Lisensi dan atribusi

Materi asli repository ini menggunakan lisensi MIT. Adaptasi dan dependency pihak ketiga tetap
memakai lisensinya masing-masing; lihat [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md).
