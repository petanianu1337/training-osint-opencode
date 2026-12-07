# Kebijakan CLI OSINT dan Evidence

CLI digunakan melalui `bin/osint-case` agar setiap kasus mempunyai direktori evidence terpisah.
Wrapper hanya menerima ID kasus, username, dan file yang memenuhi validasi. Wrapper tidak menerima
perintah shell bebas.

## Struktur evidence

Perintah `osint-case init CASE-ID` membuat struktur berikut:

```text
evidence/CASE-ID/
├── raw/
├── metadata/
├── sherlock/
├── screenshots/
├── commands.log
├── environment.txt
└── hashes.sha256
```

Direktori kasus memakai permission `0700`. `commands.log` mencatat waktu UTC dan argumen perintah
tanpa membaca shell history atau environment. `environment.txt` hanya mencatat sistem operasi,
arsitektur, dan versi tool. File `hashes.sha256` menyimpan hash serta path relatif workspace.

## Metadata

`osint-case metadata CASE-ID PATH` hanya menerima regular file di dalam workspace yang memiliki
entri `artifact:PATH` aktif di `allowed-targets.txt`. ExifTool dijalankan dalam mode baca dan hasil
disimpan di direktori `metadata`. File sumber tidak diubah.

## Username

`osint-case username CASE-ID USERNAME` hanya menerima username sintetis yang memiliki entri
`username:USERNAME` aktif. Domain dan URL lab juga harus aktif dalam allowlist.

Sherlock menggunakan `config/sherlock-sites.json`, bukan manifest situs publik. Manifest tersebut
berisi tepat lima endpoint di `https://osint.lab-hw.my.id`, sehingga worker Sherlock tidak melebihi
lima. Timeout per endpoint adalah 10 detik dan timeout keseluruhan adalah 45 detik. Wrapper
menghapus environment proxy sebelum menjalankan Sherlock serta tidak memberikan opsi Tor, proxy,
browse, wildcard username, NSFW, atau manifest jarak jauh.

Sherlock `0.16.2` tetap melakukan pemeriksaan versi singkat ke GitHub saat CLI dimulai. Request itu
merupakan pemeriksaan tool, bukan pemeriksaan target. Manifest exclusions jarak jauh tidak diambil
karena wrapper memakai manifest lokal dengan `--ignore-exclusions`. Hasil CSV dan log harus tetap
diverifikasi. Kecocokan username bukan bukti identitas final.

## Batas saat ini

Username sintetis dan tiga artefak Case ST-09 sudah aktif dalam `allowed-targets.txt`. Domain dan
URL tetap berstatus planned sampai deployment, DNS, serta HTTPS diverifikasi pada Task 12. Karena
wrapper username mewajibkan ketiga jenis entri tersebut, request jaringan tetap ditolak sampai
instruktur mengaktifkan domain dan URL. Bellingcat Auto Archiver dan theHarvester tidak dipasang
sebagai dependency default.
