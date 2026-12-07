# Struktur Submission Peserta

Kumpulkan satu direktori dengan nama aman berupa huruf, angka, titik, garis bawah, atau tanda
hubung. Gunakan ID peserta jika nama lengkap mengandung spasi.

```text
NAMA-PESERTA/
├── REPORT.md
├── EVIDENCE_LEDGER.md
├── environment.txt
└── evidence/
    ├── raw/
    ├── metadata/
    ├── sherlock/
    ├── screenshots/
    └── hashes.sha256
```

`REPORT.md` dan `EVIDENCE_LEDGER.md` dibuat dari file pada direktori `templates`. Salin output
kasus yang relevan dari workspace `evidence/ST-09` ke kategori yang sesuai. `environment.txt`
hanya memuat sistem operasi dan versi tool. Jangan menggunakan perintah seperti `env`, `set`, atau
menyalin seluruh konfigurasi OpenCode karena outputnya dapat mengandung secret.

Transcript AI boleh disertakan di `evidence/raw/transcript/` sebagai lampiran opsional setelah API
key, cookie, Authorization header, prompt yang berisi data pribadi, dan konfigurasi provider
dihapus. Transcript tidak menggantikan evidence ledger dan akan ikut diperiksa serta di-hash.

## Membuat manifest final

Jalankan perintah berikut dari dalam direktori submission setelah seluruh file selesai disalin:

```bash
find REPORT.md EVIDENCE_LEDGER.md environment.txt evidence \
  -type f ! -path 'evidence/hashes.sha256' -print0 \
  | sort -z \
  | xargs -0 sha256sum -- > evidence/hashes.sha256
```

Manifest harus memakai path relatif dan tidak boleh menunjuk ke file di luar direktori submission.
Setiap file evidence wajib mempunyai hash.

## Pemeriksaan sebelum dikumpulkan

Jalankan dari root `Training-OSINT`:

```bash
./checks/check-submission.sh /path/ke/NAMA-PESERTA
```

Pemeriksa menolak file wajib yang hilang, placeholder yang belum diisi, symlink, special file,
manifest rusak, evidence tanpa hash, indikasi credential, lebih dari 500 file, total ukuran di atas
100 MiB, atau satu file di atas 25 MiB. Pemeriksa tidak menilai benar atau salahnya kesimpulan.

Jangan mengumpulkan API key, password, cookie, token, private key, browser profile, `.env`, source
server instruktur, answer key, konfigurasi VPS, atau evidence peserta lain.
