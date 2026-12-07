# Sesi 2: Challenge Signal Trace

Durasi challenge adalah 45 menit. Semua persona, username, organisasi, profil, dan artefak dibuat
khusus untuk latihan. Target di luar allowlist tetap dilarang.

## Pertanyaan kasus

Tentukan profil mana yang dapat dikaitkan berdasarkan evidence, hasil mana yang harus ditolak,
serta informasi mana yang belum dapat dipastikan. Jangan menyimpulkan identitas hanya dari
username atau kemiripan visual.

## File yang digunakan

- `participant/osint-persona/CASE_BRIEF.md`.
- `participant/PRACTICE_GUIDE.md`.
- `templates/REPORT_TEMPLATE.md`.
- `templates/EVIDENCE_LEDGER.md`.
- `participant/SUBMISSION.md`.

Jangan membuka direktori `instructor`, source server, answer key, speaker notes, atau contoh laporan
instruktur.

## Checkpoint 45 menit

| Waktu | Aktivitas | Output minimum |
|---|---|---|
| 00:00–00:05 | Scope dan workspace | Case folder dan stop condition |
| 00:05–00:10 | Hipotesis | Claim ID dan negative control |
| 00:10–00:20 | Username dan browser | URL final, waktu, output, screenshot |
| 00:20–00:28 | Metadata | Output ExifTool dan hash artefak |
| 00:28–00:35 | Verification | Observation, inference, contradiction |
| 00:35–00:42 | Laporan | Verdict, confidence, dan limitation |
| 00:42–00:45 | Submission | Manifest SHA-256 dan checker PASS |

## Memulai

```bash
osint-case init ST-09
osint-case versions ST-09
```

Jalankan username collection hanya setelah instruktur menyatakan domain aktif dalam allowlist.
Jika domain belum aktif, gunakan paket fallback yang diberikan instruktur dan catat limitation.

## Aturan verdict

- `confirmed`: claim didukung evidence lintas-sumber dan tidak dibatalkan kontrol.
- `rejected`: evidence atau kontrol membantah claim.
- `unresolved`: evidence belum cukup atau saling bertentangan.

Hasil kosong, timeout, dan sumber yang tidak tersedia tetap dicatat. Jangan mencari target baru
untuk memaksa verdict.

## Penutupan

Ikuti `PROSEDUR_SUBMISSION.md`. Setelah checker lulus, hentikan tool dan jangan mengubah evidence
asli. Hapus credential sementara dan evidence sesuai kebijakan retensi setelah instruktur
menyatakan proses penilaian selesai.
