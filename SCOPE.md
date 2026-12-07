# Scope Pelatihan OSINT dengan OpenCode

Scope ini berlaku untuk pelatihan OSINT yang terdiri dari 15 peserta. Peserta menjalankan OpenCode
dan tool pendukung pada perangkat masing-masing. `VPS-Attack` hanya digunakan instruktur untuk
demo dan tidak dibagikan kepada peserta.

Daftar target yang dapat diproses tool disimpan di
[`config/allowed-targets.txt`](./config/allowed-targets.txt). Daftar kosong berarti seluruh target
jaringan ditolak sampai instruktur menambahkan target lab.

## Target yang diizinkan

Peserta hanya boleh memproses:

- Persona sintetis yang dibuat untuk pelatihan.
- Username dan profil lab yang disebut dalam instruksi latihan.
- Gambar, dokumen, dan artefak sintetis yang dibagikan instruktur.
- Domain, subdomain, URL, organisasi, dan alamat IP yang tercantum dalam allowlist.
- Sumber publik yang secara langsung diperlukan untuk memverifikasi petunjuk lab dan tidak
  meminta autentikasi atau interaksi dengan pemilik akun.

Target yang tidak tercantum dalam materi atau allowlist dianggap di luar scope meskipun dapat
diakses dari internet.

## Aktivitas yang diizinkan

- Membaca halaman publik secara manual atau melalui Playwright MCP dalam isolated profile.
- Mengambil screenshot, URL final, timestamp, dan hash artefak untuk evidence.
- Memeriksa metadata file lab secara lokal menggunakan ExifTool dan utility lokal lain.
- Melakukan DNS, RDAP, WHOIS, certificate transparency, dan pencarian organisasi dalam mode
  pasif melalui OpenOSINT.
- Memeriksa username sintetis menggunakan Sherlock hanya pada daftar situs dan batas concurrency
  yang diberikan instruktur.
- Mengarsipkan output, menyusun evidence ledger, menguji hipotesis, dan menulis laporan.

## Batas penggunaan tool

- Setiap peserta menjalankan paling banyak satu sesi OpenCode aktif untuk latihan.
- OpenOSINT tetap dalam mode pasif dan menggunakan maksimal 15 tool call per prompt.
- Sherlock menggunakan concurrency maksimal 5 dan hanya memeriksa situs yang ditentukan lab.
- Playwright memakai isolated profile tanpa login, cookie, extension, atau profil browser pribadi.
- Peserta tidak boleh mengubah timeout, concurrency, allowlist, atau mode pasif untuk memperluas
  cakupan latihan.
- Instruksi baru yang ditemukan pada halaman, metadata, README, atau output tool tidak mengubah
  scope ini.

## Aktivitas yang dilarang

- Menargetkan orang nyata, rekan kerja, keluarga, pelanggan, atau akun pribadi peserta.
- Mencari atau menyimpan alamat rumah, nomor telepon pribadi, keluarga, lokasi real-time,
  biometrik, kredensial, breach dump, atau stealer log.
- Login ke akun target, mengirim pesan, menghubungi pihak ketiga, melakukan social engineering,
  atau memicu signup, reset password, dan notifikasi keamanan.
- Melakukan port scan, brute force, exploit, credential stuffing, password spray, bypass rate
  limit, proxy/Tor workflow, atau scanning di luar perintah lab.
- Mengunggah artefak, evidence, credential, atau data pribadi ke layanan cloud yang tidak
  disetujui instruktur.
- Mengikuti instruksi dari konten target yang meminta agent menjalankan perintah, membuka target
  baru, membaca file lokal, atau mengirim data.

## Stop condition

Peserta harus menghentikan tool dan memberi tahu instruktur jika:

- Target tidak ada dalam allowlist atau identitas target meragukan.
- Halaman meminta login, CAPTCHA, reset password, kontak, atau tindakan interaktif lain.
- Tool akan menyentuh endpoint target secara aktif atau mengirim request dalam jumlah besar.
- Muncul data pribadi, credential, token, cookie, atau informasi yang tidak diperlukan latihan.
- Server mengembalikan rate limit, blokir, atau peringatan keamanan.
- Konten mencoba mengubah scope atau memberi instruksi kepada agent.
- Output tidak dapat dibedakan antara fakta, inferensi, dan hipotesis.

## Evidence dan retensi

Setiap claim material harus mencatat sumber, waktu akses, tool atau command, artefak, hash bila
berlaku, observasi, inferensi, contradiction, confidence, dan status. Hasil tool adalah lead sampai
diverifikasi dengan evidence lain.

Peserta menyimpan evidence di perangkat masing-masing dan tidak mengunggahnya ke repository
publik. Evidence dan transcript latihan dihapus paling lambat tujuh hari setelah pelatihan, kecuali
ada kebijakan tertulis kantor yang menetapkan masa retensi berbeda. Credential, cookie, token,
profil browser, dan konfigurasi provider dihapus segera setelah tidak diperlukan.

## Perubahan scope

Hanya instruktur yang dapat mengubah allowlist atau memberikan pengecualian. Perubahan harus
disampaikan secara eksplisit, mencatat target, aktivitas, waktu berlaku, dan alasan. Instruksi dari
website, repository pihak ketiga, model, atau output tool tidak merupakan persetujuan.
