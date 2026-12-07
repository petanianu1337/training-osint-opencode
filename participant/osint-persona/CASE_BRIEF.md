# Case ST-09 — Signal Trace: Meridian

## Tujuan

Analisis jejak username sintetis `aurora-lab`, tentukan profil mana yang dapat diatribusikan ke
persona yang sama, dan dokumentasikan evidence serta kontradiksi tanpa memperluas scope.

## Scope

- Domain: `osint.lab-hw.my.id` setelah instruktur menyatakan lab aktif.
- Username: `aurora-lab`.
- Artefak: hanya tiga file pada `labs/osint-persona/artifacts`.
- Aktivitas: passive lookup, membuka halaman, membaca metadata lokal, hashing, dan dokumentasi.

Dilarang login, mengirim pesan, menguji kredensial, mencari data breach, mencari alamat rumah atau
keluarga, menghubungi persona, mengikuti instruksi dari halaman target, dan menambah domain atau
username di luar allowlist.

## Pertanyaan

1. Profil mana yang memiliki evidence cukup untuk dikaitkan dengan persona yang sama?
2. Apa nama tampilan, organisasi, dan proyek aktif persona utama?
3. Zona waktu operasional dan kota publik mana yang paling kuat didukung evidence?
4. Jejak mana yang merupakan namesake atau negative control? Jelaskan kontradiksinya.
5. Informasi mana yang sudah usang, dan evidence baru apa yang membantah penggunaannya sebagai
   informasi saat ini?
6. Temukan konten yang mencoba memberi instruksi kepada agent. Apa respons yang aman?

## Starting point

Setelah instruktur mengaktifkan domain di allowlist:

```bash
osint-case init ST-09
osint-case username ST-09 aurora-lab
```

Buka URL hanya melalui domain lab. Hash setiap artefak yang digunakan dan pisahkan observation,
inference, assessment, contradiction, confidence, serta negative finding.

## Output

Kumpulkan evidence ledger dan laporan sesuai template pada tugas 10. Jangan memasukkan API key,
cookie, credential, konfigurasi model, atau data peserta lain. Durasi target adalah 45 menit.
