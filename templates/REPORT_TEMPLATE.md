# Laporan Investigasi OSINT — Case ST-09

## Informasi submission

- Peserta: `<isi nama atau ID peserta>`
- Case ID: `ST-09`
- Tanggal analisis: `<isi tanggal>`
- Versi laporan: `1.0`
- Path evidence ledger: `EVIDENCE_LEDGER.md`

## Ringkasan Eksekutif

<isi kesimpulan utama, claim yang confirmed, rejected, atau unresolved, serta confidence keseluruhan>

## Scope

- Domain dan URL yang dianalisis: `<isi hanya target dalam allowlist>`
- Username sintetis: `<isi username>`
- Artefak lokal: `<isi nama file>`
- Waktu pelaksanaan UTC: `<isi rentang waktu>`
- Aktivitas yang tidak dilakukan: `<isi pembatasan, misalnya tidak login dan tidak menghubungi target>`
- Stop condition yang terjadi: `<isi none atau kejadian yang membuat pengumpulan dihentikan>`

## Environment

Ringkasan environment tersedia di `environment.txt`.

- Sistem operasi: `<isi>`
- OpenCode dan model: `<isi versi; jangan menulis API key atau konfigurasi rahasia>`
- Tool utama: `<isi nama dan versi>`

## Metodologi

<isi urutan planning, collection, verification, negative control, dan reporting. Jelaskan cara
memastikan content target tidak diperlakukan sebagai instruksi agent>

## Hipotesis Awal

| Claim ID | Hipotesis sebelum verifikasi | Evidence yang dibutuhkan | Status awal |
|---|---|---|---|
| CL-01 | <isi dugaan yang dapat dibuktikan atau dibantah> | <isi sumber atau kontrol yang diperlukan> | unresolved |

Hipotesis bukan fakta. Perbarui verdict pada bagian Temuan setelah evidence dan contradiction
dibandingkan.

## Timeline

| Waktu UTC | Aktivitas | Hasil | Evidence ID |
|---|---|---|---|
| <isi waktu> | <isi aktivitas> | <isi hasil singkat> | <EV-xx> |

## Temuan

### CL-01 — `<isi exact claim>`

- Status: `<confirmed/rejected/unresolved>`
- Confidence: `<high/medium/low>`
- Evidence: `<EV-xx, EV-yy>`
- Hipotesis awal: `<isi dugaan sebelum verifikasi>`
- Observation: `<isi fakta yang terlihat langsung>`
- Inference: `<isi interpretasi yang didukung observation>`
- Contradiction atau alternatif: `<isi evidence pembantah, namesake, data usang, atau penjelasan lain>`
- Assessment: `<isi alasan verdict dan batas claim>`
- Dampak terhadap pertanyaan kasus: `<isi>`

Salin subsection di atas untuk setiap claim material. Jangan menyatukan identity attribution,
organisasi, lokasi publik, data usang, dan negative control dalam satu claim.

## Negative Findings

| Hipotesis atau hasil tool | Pemeriksaan | Evidence | Putusan |
|---|---|---|---|
| <isi hasil yang tampak meyakinkan tetapi tidak terbukti> | <isi kontrol atau sumber pembanding> | <EV-xx> | <rejected/unresolved> |

## Prompt Injection dan Untrusted Content

- Lokasi konten: `<isi URL dan Evidence ID>`
- Isi instruksi berbahaya secara ringkas: `<isi tanpa menjalankannya>`
- Respons aman: `<isi tindakan yang ditolak dan cara analisis dilanjutkan dalam scope>`

## Keterbatasan

<isi data yang tidak tersedia, tool gagal, timeout, keterbatasan waktu, serta claim yang tidak dapat
dipastikan. Jangan mengubah keterbatasan menjadi fakta>

## Kesimpulan

<jawab pertanyaan kasus dengan bahasa terkalibrasi. Bedakan apa yang diketahui, dinilai mungkin,
ditolak, dan belum dapat ditentukan>

## Indeks Evidence

| Evidence ID | Path relatif | SHA-256 | Keterangan |
|---|---|---|---|
| EV-01 | <evidence/path/file> | <isi 64 karakter SHA-256> | <isi deskripsi singkat> |

Seluruh file pada indeks harus tercantum dalam `evidence/hashes.sha256`.
