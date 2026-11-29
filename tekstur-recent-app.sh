#!/data/data/com.termux/files/usr/bin/bash
# ==========================================================
# tekstur-recent-app.sh
# Mengaktifkan Tekstur lanjutan HyperOS dan Recent app tumpuk
# (butuh akses root). Nilai bawaan dibaca dari HP saat script dijalankan.
# Tampilan: kotak 50 kolom
# ==========================================================

# Skema warna: oranye, putih, hijau (berhasil), merah (gagal)
ORANYE='\033[1;38;5;208m'
PUTIH='\033[0;97m'
PUTIH_TEBAL='\033[1;97m'
HIJAU='\033[1;32m'
MERAH='\033[1;31m'
RESET='\033[0m'

KOLOM=50                       # lebar kotak total (kolom)
ISI=$((KOLOM - 4))             # lebar area teks di dalam kotak
PROPS=(persist.sys.computility.cpulevel persist.sys.computility.gpulevel)
JUDUL_SCRIPT="TEKSTUR LANJUTAN & RECENT APP TUMPUK"

# ---------- Fungsi bantu ----------

# Membaca nilai properti saat ini (kosong ditampilkan sebagai "kosong")
baca_prop() {
    local v
    v=$(getprop "$1" 2>/dev/null | tr -d '\r')
    [ -z "$v" ] && v="kosong"
    echo "$v"
}

# Mengubah nilai properti sebagai root
ubah_prop() {
    su -c "setprop $1 $2" >/dev/null 2>&1
}

# Mengulang satu karakter sebanyak N kali
ulang() {
    local i
    for ((i = 0; i < $2; i++)); do
        printf "%s" "$1"
    done
}

# Garis-garis kotak (lebar total = KOLOM, dengan satu spasi di kiri)
garis_atas()   { printf " ${ORANYE}+"; ulang "-" $((KOLOM - 2)); printf "+${RESET}\n"; }
garis_tengah() { printf " ${ORANYE}+"; ulang "-" $((KOLOM - 2)); printf "+${RESET}\n"; }
garis_bawah()  { printf " ${ORANYE}+"; ulang "-" $((KOLOM - 2)); printf "+${RESET}\n"; }

# Satu baris teks di dalam kotak, rata tengah.
# Teks harus ASCII agar lebarnya bisa dihitung dengan benar.
baris() {
    local warna="$1" teks="$2"
    local sisa=$(( ISI - ${#teks} ))
    local kiri=$(( sisa / 2 ))
    local kanan=$(( sisa - kiri ))
    printf " ${ORANYE}|${RESET}%*s${warna}%s${RESET}%*s${ORANYE}|${RESET}\n" \
        $(( kiri + 1 )) "" "$teks" $(( kanan + 1 )) ""
}

# Satu baris teks di dalam kotak, rata kiri dengan satu spasi di kiri
baris_kiri() {
    local warna="$1" teks="$2"
    local sisa=$(( ISI - ${#teks} ))
    printf " ${ORANYE}|${RESET} ${warna}%s${RESET}%*s ${ORANYE}|${RESET}\n" "$teks" "$sisa" ""
}

# Satu baris dengan dua warna: label dan nilai, rata kiri
baris_dua() {
    local w1="$1" t1="$2" w2="$3" t2="$4"
    local sisa=$(( ISI - ${#t1} - 1 - ${#t2} ))
    printf " ${ORANYE}|${RESET} ${w1}%s${RESET} ${w2}%s${RESET}%*s ${ORANYE}|${RESET}\n" \
        "$t1" "$t2" "$sisa" ""
}

# Baris prompt di dalam kotak, lalu garis penutup di bawahnya.
# Kursor dikembalikan ke posisi setelah teks prompt agar angka yang diketik tepat di situ.
baris_input() {
    local teks="$1"
    local sisa=$(( ISI - ${#teks} ))
    printf " ${ORANYE}|${RESET} ${PUTIH}%s${RESET}%*s ${ORANYE}|${RESET}\n" "$teks" "$sisa" ""
    garis_bawah
    printf "\033[2A\033[%dG" $(( 4 + ${#teks} ))
}

# Menampilkan layar input nilai (layar 1)
# Argumen $1: pesan error (boleh kosong)
tampil_menu() {
    clear
    garis_atas
    baris "$PUTIH_TEBAL" "$JUDUL_SCRIPT"
    baris "$PUTIH" "masukkan nilai"
    garis_tengah
    baris_kiri "$HIJAU" "Nilai sekarang (bawaan)"
    baris_dua "$ORANYE" "cpulevel :" "$PUTIH" "$BAWAAN_CPU"
    baris_dua "$ORANYE" "gpulevel :" "$PUTIH" "$BAWAAN_GPU"
    garis_tengah
    baris_dua "$ORANYE" "untuk aktifkan :" "$PUTIH" "5 atau 6"
    baris_dua "$ORANYE" "untuk kembali  :" "$PUTIH" "Ketika nilai bawaan"
    garis_tengah
    if [ -n "$1" ]; then
        baris_kiri "$MERAH" "$1"
        garis_tengah
    fi
    baris_input "Masukkan nilai : "
}

# ---------- Cek su ----------
clear
garis_atas
baris "$PUTIH_TEBAL" "$JUDUL_SCRIPT"
garis_tengah

if ! command -v su >/dev/null 2>&1; then
    baris "$MERAH" "[X] Perintah 'su' tidak ditemukan."
    baris "$PUTIH" "Pastikan perangkat sudah di-root."
    garis_bawah
    exit 1
fi

baris "$ORANYE" "Memeriksa akses root..."
if [ "$(su -c 'id -u' 2>/dev/null)" != "0" ]; then
    baris "$MERAH" "[X] Akses root ditolak."
    baris "$PUTIH" "Izinkan Termux di Magisk atau KernelSU,"
    baris "$PUTIH" "lalu jalankan ulang."
    garis_bawah
    exit 1
fi
baris "$HIJAU" "[OK] Akses root aktif"
garis_bawah
echo ""

# ---------- Baca nilai bawaan HP ----------
BAWAAN_CPU=$(baca_prop "${PROPS[0]}")
BAWAAN_GPU=$(baca_prop "${PROPS[1]}")

# ---------- Layar 1: masukkan nilai ----------
pesan=""
while true; do
    tampil_menu "$pesan"
    read -r NILAI
    if [[ "$NILAI" =~ ^[0-9]+$ ]] && [ "$NILAI" -le 10 ]; then
        break
    fi
    pesan="[X] Masukkan angka 0 sampai 10"
done

# ---------- Layar 2: hasil setelah memasukkan nilai ----------
clear
garis_atas
baris "$PUTIH_TEBAL" "$JUDUL_SCRIPT"
baris "$PUTIH" "target : $NILAI"
garis_tengah

GAGAL=0
for i in 0 1; do
    k="${PROPS[$i]}"
    sebelum=$(baca_prop "$k")
    baris_kiri "$ORANYE" "[$((i + 1))/2] $k"
    baris_kiri "$PUTIH" "sekarang $sebelum -> $NILAI"
    if ubah_prop "$k" "$NILAI"; then
        baris_kiri "$HIJAU" "[OK] berhasil"
    else
        baris_kiri "$MERAH" "[X] gagal"
        GAGAL=1
    fi
done
garis_tengah

# ---------- Hasil akhir ----------
BERHASIL=0
baris_kiri "$PUTIH_TEBAL" "Hasil akhir"
baris "" ""
for k in "${PROPS[@]}"; do
    sekarang=$(baca_prop "$k")
    if [ "$sekarang" = "$NILAI" ]; then
        baris_kiri "$HIJAU" "[OK] ${k##*.} = $sekarang"
        BERHASIL=$((BERHASIL + 1))
    else
        baris_kiri "$MERAH" "[X] ${k##*.} = $sekarang"
        GAGAL=1
    fi
done
baris "" ""
if [ "$GAGAL" -eq 0 ]; then
    baris_kiri "$HIJAU" "Selesai : $BERHASIL dari 2 berhasil"
else
    baris_kiri "$MERAH" "Selesai : $BERHASIL dari 2 berhasil"
fi
baris "" ""
baris_kiri "$ORANYE" "[!] Restart HP untuk menerapkan perubahan"
garis_bawah
