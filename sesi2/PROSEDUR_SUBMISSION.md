# Prosedur Submission Case ST-09

Dokumen ini merangkum pengumpulan hasil Sesi 2. Struktur dan pemeriksaan teknis tetap mengikuti
`../participant/SUBMISSION.md` sebagai sumber utama.

## Informasi yang diisi instruktur

| Item | Nilai |
|---|---|
| Kanal pengumpulan | `<isi kanal kantor>` |
| Alamat atau path | `<isi URL atau path>` |
| Batas waktu | `<isi tanggal dan waktu Asia/Jakarta>` |
| Batas ukuran | `100 MiB` |
| Kanal fallback | `<isi kanal fallback>` |
| Kontak kendala | `<isi kontak instruktur>` |

Jangan menulis password, private key, API key, atau credential VPS pada dokumen ini.

## Membuat skeleton

Salin file template ke direktori kerja di luar source materi:

```bash
mkdir -p NAMA-PESERTA/evidence/{raw,metadata,sherlock,screenshots}
cp templates/REPORT_TEMPLATE.md NAMA-PESERTA/REPORT.md
cp templates/EVIDENCE_LEDGER.md NAMA-PESERTA/EVIDENCE_LEDGER.md
cp sesi2/SUBMISSION_TEMPLATE/environment.txt NAMA-PESERTA/environment.txt
```

Nama direktori menggunakan 1 sampai 64 huruf, angka, titik, underscore, atau hyphen. Gunakan ID
peserta jika nama lengkap mengandung spasi.

## Sebelum pengumpulan

1. Isi laporan, ledger, dan `environment.txt` tanpa secret.
2. Salin hanya evidence yang dirujuk laporan.
3. Buat `evidence/hashes.sha256` menggunakan perintah pada `participant/SUBMISSION.md`.
4. Jalankan pemeriksa:

   ```bash
   ./checks/check-submission.sh /path/ke/NAMA-PESERTA
   ```

5. Perbaiki kegagalan struktur tanpa mengubah evidence asli.
6. Arsipkan hanya jika kanal pengumpulan meminta ZIP:

   ```bash
   zip -X -r NAMA-PESERTA.zip NAMA-PESERTA/
   unzip -t NAMA-PESERTA.zip
   sha256sum NAMA-PESERTA.zip
   ```

## File yang tidak dikumpulkan

- API key, password, token, cookie, browser profile, `.env`, atau konfigurasi provider.
- Source server, answer key, slide internal, file VPS, dan direktori `instructor`.
- Cache tool, dependency, seluruh workspace, atau evidence peserta lain.
- Target, artefak, atau transcript yang tidak berkaitan dengan Case ST-09.

## Receipt

Catat nama file, ukuran, SHA-256, waktu upload, kanal, submission ID, dan status. Submission
dianggap terkunci setelah kanal atau instruktur memberikan konfirmasi penerimaan.
