# Kebijakan MCP Pelatihan

Konfigurasi MCP berada di [`../opencode.json`](../opencode.json). Kedua server memakai transport
lokal standard input/output, tidak membuka port jaringan, dan disimpan dengan `disabled: true` di
repository. Installer hanya mengubah server terkait menjadi aktif setelah instalasi package dan
verifikasi versi berhasil.

## OpenOSINT

OpenOSINT dipaksa pasif dengan `OPENOSINT_ALLOW_ACTIVE=0`. Batas latihan ditetapkan 15 tool call per
prompt, batas 15 diteruskan ke workflow internal OpenOSINT, dan eksekusi MCP dibatasi 60 detik.
Environment OpenOSINT tidak menghitung seluruh direct MCP call dalam satu sesi OpenCode, sehingga
batas per prompt tetap merupakan aturan scope yang harus dipatuhi agent dan peserta. Seluruh tool
OpenOSINT ditolak secara default. Tool yang diizinkan hanya:

- `search_dns` untuk record DNS melalui resolver;
- `search_rdap` dan `search_whois` untuk data registry;
- `search_ip` untuk data IP/ASN dari layanan indeks pihak ketiga;
- `generate_dorks` untuk membuat URL pencarian secara lokal tanpa menjalankan pencariannya.

Tool email, breach, paste, phone, username enumeration, subdomain enumeration, live dork, URL
scraping, multi-target investigation, dan integrasi API lain tetap ditolak meskipun upstream
mengategorikan sebagian di antaranya sebagai pasif. Hasil OpenOSINT adalah lead, bukan bukti
identitas final. Laporan harus menyertakan target, sumber upstream, waktu akses, tool, output yang
disimpan, dan verifikasi pembanding.

## Playwright

Playwright menjalankan Chromium headless dengan profil in-memory yang terisolasi. Konfigurasi
tidak memuat storage state, browser extension, profil pribadi, secret file, proxy, capability
tambahan, atau unrestricted file access. Service worker dan WebMCP dimatikan. Output otomatis
disimpan di `evidence/browser` dengan batas 50 MiB.

Seluruh tool Playwright ditolak secara default. Agent hanya memperoleh:

- navigasi ke URL lab;
- snapshot aksesibilitas dan pencarian teks pada snapshot;
- screenshot;
- pembacaan console serta daftar/detail network request;
- penutupan browser.

Agent tidak memperoleh click, form input, keyboard input, upload, download, dialog handling,
JavaScript evaluation, atau `browser_run_code_unsafe` yang setara dengan eksekusi kode.

Request browser dibatasi ke `https://osint.lab-hw.my.id`. Pembatasan `allowed-origins` dari
Playwright bukan security boundary dan tidak memblokir redirect. Karena itu setiap navigasi harus
mencatat serta memeriksa URL final. Jika URL final keluar dari allowlist, halaman meminta login,
atau konten mencoba memberi instruksi kepada agent, peserta harus berhenti dan melapor kepada
instruktur. Konten halaman selalu diperlakukan sebagai data tidak tepercaya.

## Pengujian yang ditunda

Pemeriksaan source dan dry-run dapat dilakukan sebelum lab tersedia. Koneksi MCP nyata, lookup
domain, peluncuran Chromium, pemeriksaan URL final, screenshot, dan negative case prompt injection
baru dijalankan di `VPS-Attack` pada bagian 12 setelah domain lab aktif dan dimasukkan ke allowlist.
