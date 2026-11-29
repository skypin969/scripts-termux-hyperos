# scripts-termux-hyperos

Kumpulan script untuk Termux yang butuh akses root (`su`) di HP Xiaomi dengan HyperOS.

## Syarat

- HP sudah di-root (Magisk atau KernelSU).
- Termux sudah diizinkan sebagai aplikasi root di Magisk atau KernelSU.
- Paket `curl` sudah terpasang di Termux:

```
pkg install curl
```

## Daftar script

| File | Fungsi |
|------|--------|
| `scale-animation.sh` | Mengubah skala animasi window, transisi, dan animator menjadi 0.0, 0.5, atau 1.0 |
| `disable-icon-name.sh` | Mengaktifkan atau menonaktifkan nama ikon di home screen |
| `tekstur-recent-app.sh` | Mengatur cpulevel dan gpulevel ke 6 untuk mengaktifkan Tekstur lanjutan & Recent app tumpuk & Gaya visual (HyperOS 3: Tekstur dan Recent app tumpuk; HyperOS 4: Tekstur dan Gaya visual) |

## Cara menjalankan

Cukup jalankan satu perintah di Termux. Perintah ini langsung mengambil script dari repo ini lalu menjalankannya.

### Scale animation

```
bash <(curl -sL https://raw.githubusercontent.com/skypin969/scripts-termux-hyperos/main/scale-animation.sh)
```

Setelah dijalankan, pilih nomor 1 sampai 3 di menu:

- `1` untuk 0.0 (animasi mati)
- `2` untuk 0.5 (cepat)
- `3` untuk 1.0 (normal)

### Disable icon name

```
bash <(curl -sL https://raw.githubusercontent.com/skypin969/scripts-termux-hyperos/main/disable-icon-name.sh)
```

Setelah dijalankan, ketik nilai di menu:

- `0` untuk mengaktifkan nama icon
- `1` untuk menonaktifkan nama icon

### Tekstur lanjutan & Recent app tumpuk & Gaya visual

```
bash <(curl -sL https://raw.githubusercontent.com/skypin969/scripts-termux-hyperos/main/tekstur-recent-app.sh)
```

Script menampilkan cpulevel dan gpulevel yang sedang aktif di HP Anda. Ketik `6` untuk mengaktifkan, lalu restart HP.

Hasilnya tergantung versi HyperOS:

- **HyperOS 3:** nilai `6` mengaktifkan Tekstur lanjutan dan Recent app tumpuk.
- **HyperOS 4:** nilai `6` mengaktifkan Tekstur lanjutan dan Gaya visual. Recent app tumpuk belum ditemukan cara mengaktifkannya.

Saran: jika sudah mengubah nilai ke 6, jangan dikembalikan ke nilai bawaan agar tidak bermasalah.

Jika muncul permintaan izin root dari Magisk atau KernelSU, pilih **Izinkan**.

## Catatan keamanan

Script dijalankan langsung tanpa dibaca dulu. Hanya jalankan script dari repo ini, dan pastikan Anda mengecek isinya terlebih dahulu jika ingin memastikan.
