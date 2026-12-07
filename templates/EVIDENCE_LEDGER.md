# Evidence Ledger — Case ST-09

Ledger ini mencatat dasar setiap claim. Satu baris hanya memuat satu observasi. Hasil tool tetap
merupakan lead sampai diverifikasi oleh sumber lain.

## Identitas kasus

- Peserta: `<isi nama atau ID peserta>`
- Case ID: `ST-09`
- Waktu mulai UTC: `<isi YYYY-MM-DDTHH:MM:SSZ>`
- Waktu selesai UTC: `<isi YYYY-MM-DDTHH:MM:SSZ>`

## Aturan pencatatan

- `Observation` hanya berisi hal yang terlihat langsung pada sumber atau output tool.
- `Inference` menjelaskan arti yang mungkin dari observation.
- `Contradiction` mencatat evidence yang melemahkan claim atau penjelasan alternatif.
- `Assessment` menyatakan penilaian setelah observation, inference, dan contradiction dibandingkan.
- Confidence hanya menggunakan `high`, `medium`, atau `low`.
- Status hanya menggunakan `confirmed`, `rejected`, atau `unresolved`.
- Gunakan waktu UTC. Untuk sumber web, simpan URL final dan screenshot. Untuk file, gunakan path
  relatif submission dan SHA-256. Gunakan `N/A` jika suatu field memang tidak berlaku.

## Ledger

| Evidence ID | Claim ID | Sumber atau URL final | Waktu akses UTC | Tool atau command | Artefak relatif | SHA-256 | Observation | Inference | Contradiction | Assessment | Confidence | Status |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| EV-01 | CL-01 | <isi URL atau nama sumber> | <isi waktu UTC> | <isi tool atau command> | <isi path atau N/A> | <isi hash atau N/A> | <isi fakta langsung> | <isi makna yang diduga> | <isi evidence pembantah atau none observed> | <isi penilaian> | <high/medium/low> | <confirmed/rejected/unresolved> |

Tambahkan baris baru untuk setiap evidence. Jangan menggabungkan beberapa sumber ke dalam satu
baris. Claim yang ditolak dan hasil kosong tetap dicatat karena keduanya memengaruhi kesimpulan.
