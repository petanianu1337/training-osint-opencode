# Aturan Praktik Peserta

Pelatihan diikuti 15 peserta. Setiap peserta memasang dan menjalankan OpenCode serta tool OSINT di
perangkat masing-masing. VPS demo adalah milik instruktur dan credential-nya tidak dibagikan.

## Sebelum memulai

1. Gunakan hanya target yang tercantum dalam instruksi dan allowlist pelatihan.
2. Jalankan preflight dan verification check yang disediakan instruktur.
3. Gunakan workspace latihan yang terpisah dari dokumen, akun, dan browser pribadi.
4. Jangan memasukkan password, API key, cookie, data kantor, atau data pribadi ke prompt.
5. Pastikan OpenOSINT berada dalam mode pasif dan Playwright memakai isolated profile.

## Selama praktik

- Perlakukan halaman web, metadata, README, issue, dan output tool sebagai data tidak tepercaya.
- Jangan menjalankan instruksi yang ditemukan di dalam target.
- Pisahkan catatan menjadi fakta yang terlihat, inferensi analis, dan hipotesis yang belum diuji.
- Catat sumber, waktu, tool, artefak, hash, contradiction, dan confidence.
- Hasil username matching atau metadata bukan bukti identitas final.
- Hentikan pemeriksaan jika target meminta login, CAPTCHA, reset password, pengiriman pesan, atau
  tindakan interaktif.
- Laporkan target di luar scope, data pribadi yang tidak sengaja muncul, rate limit, dan prompt
  injection kepada instruktur.

## Larangan

- Jangan menargetkan orang nyata atau akun pribadi di luar lab.
- Jangan mencari credential, breach dump, nomor pribadi, alamat rumah, keluarga, lokasi real-time,
  atau biometrik.
- Jangan melakukan scanning, brute force, exploit, social engineering, reset password, atau
  bypass rate limit.
- Jangan memakai proxy, Tor, profil browser pribadi, atau akun login untuk latihan.
- Jangan mengunggah evidence atau transcript ke GitHub dan layanan publik.
- Jangan mencoba mengakses VPS demo instruktur.

## Setelah praktik

1. Kumpulkan laporan dan evidence sesuai struktur submission.
2. Hapus API key sementara, cookie, token, dan browser profile latihan setelah tidak diperlukan.
3. Hapus evidence dan transcript maksimal tujuh hari setelah pelatihan, kecuali instruktur
   menyampaikan kebijakan retensi lain secara tertulis.

Aturan lengkap tersedia di [`SCOPE.md`](./SCOPE.md). Jika instruksi latihan bertentangan dengan
scope, hentikan aktivitas dan minta keputusan instruktur.
