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
| `scale-animation.sh` | Mengubah skala animasi window, transisi, dan animator. Pilih 0, 0.5, atau 1, atau ketik nilai sendiri antara 0 dan 1 |
| `disable-icon-name.sh` | Menonaktifkan nama ikon di home screen |

## Cara menjalankan

Cukup jalankan satu perintah di Termux. Perintah ini langsung mengambil script dari repo ini lalu menjalankannya.

Scale animation:

```
bash <(curl -sL https://raw.githubusercontent.com/skypin969/scripts-termux-hyperos/main/scale-animation.sh)
```

Setelah dijalankan, pilih nomor 1 sampai 4 di menu:

- `1` untuk 0.0 (animasi mati)
- `2` untuk 0.5 (cepat)
- `3` untuk 1.0 (normal)
- `4` untuk mengetik nilai sendiri antara 0 dan 1

Disable icon name:

```
bash <(curl -sL https://raw.githubusercontent.com/skypin969/scripts-termux-hyperos/main/disable-icon-name.sh)
```

Jika muncul permintaan izin root dari Magisk atau KernelSU, pilih **Izinkan**.

## Catatan keamanan

Script dijalankan langsung tanpa dibaca dulu. Hanya jalankan script dari repo ini, dan pastikan Anda mengecek isinya terlebih dahulu jika ingin memastikan.
