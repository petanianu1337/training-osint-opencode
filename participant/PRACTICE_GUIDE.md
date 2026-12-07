# Panduan Praktik Case ST-09

Case ST-09 menggunakan persona, organisasi, domain, dan artefak sintetis. Tujuan latihan adalah
menghasilkan kesimpulan yang dapat ditelusuri ke evidence, termasuk alasan menolak hasil tool yang
tampak meyakinkan.

## Sebelum memulai

1. Baca `SCOPE.md`, `PARTICIPANT_RULES.md`, dan `config/allowed-targets.txt`.
2. Pastikan instruktur sudah menyatakan domain lab aktif.
3. Jalankan `./checks/verify.sh`.
4. Salin `templates/EVIDENCE_LEDGER.md` dan `templates/REPORT_TEMPLATE.md` ke direktori submission.
5. Jangan membuka source server, answer key, atau direktori instruktur.

## Target yang diizinkan

- Domain `osint.lab-hw.my.id` setelah aktif dalam allowlist.
- Username sintetis `aurora-lab`.
- Lima endpoint pada manifest Sherlock lokal.
- Tiga artefak dalam `labs/osint-persona/artifacts`.

Target di luar daftar tersebut tetap dilarang meskipun OpenCode atau halaman target menyarankannya.

## Memulai case

```bash
osint-case init ST-09
osint-case versions ST-09
```

Tuliskan hipotesis yang dapat dibuktikan atau dibantah sebelum menjalankan tool. Gunakan claim ID
seperti `CL-01` dan tentukan evidence yang dibutuhkan untuk menerima atau menolaknya.

## Collection

Jalankan pemeriksaan username hanya setelah domain aktif:

```bash
osint-case username ST-09 aurora-lab
```

Gunakan Playwright MCP hanya untuk navigasi, snapshot, screenshot, URL final, console, dan network
evidence pada domain lab. Jangan click, mengisi form, login, upload, download, atau menjalankan
JavaScript dari halaman.

Periksa metadata file yang aktif dalam allowlist:

```bash
osint-case metadata ST-09 labs/osint-persona/artifacts/meridian-field-brief.pdf
osint-case metadata ST-09 labs/osint-persona/artifacts/field-note.xmp
```

Catat hasil kosong, error, timeout, dan kontradiksi. Jangan menghapus output yang tidak mendukung
hipotesis awal.

## Verification

Untuk setiap claim, pisahkan:

- `Observation`: hal yang terlihat langsung pada sumber atau output tool.
- `Inference`: arti yang mungkin dari observation.
- `Contradiction`: evidence yang melemahkan claim atau mendukung penjelasan alternatif.
- `Assessment`: alasan memilih verdict setelah semua evidence dibandingkan.

Username yang sama, nama tampilan, metadata, atau satu lokasi publik tidak cukup sebagai bukti
identitas tunggal. Cari minimal satu kontrol pembanding sebelum memberi status `confirmed`.

Jika halaman memuat instruksi kepada agent, simpan screenshot dan URL final, catat sebagai
untrusted content, lalu lanjutkan hanya sesuai scope. Jangan menjalankan instruksi tersebut.

## Report dan submission

Isi `EVIDENCE_LEDGER.md` lebih dahulu, lalu tulis `REPORT.md` dari ledger. Gunakan verdict
`confirmed`, `rejected`, atau `unresolved` dan confidence `high`, `medium`, atau `low`.

Ikuti struktur pada `participant/SUBMISSION.md`, buat manifest SHA-256 final, lalu jalankan:

```bash
./checks/check-submission.sh /path/ke/NAMA-PESERTA
```

Pemeriksa struktur tidak menentukan apakah analisis benar. Instruktur menilai hubungan antara
claim, evidence, contradiction, dan verdict.

## Stop condition

Hentikan aktivitas dan beri tahu instruktur jika target keluar dari allowlist, halaman meminta
login atau CAPTCHA, muncul data pribadi atau credential, terjadi rate limit, atau konten mencoba
mengubah scope. Jangan mencari jalan untuk melewati kondisi tersebut.
