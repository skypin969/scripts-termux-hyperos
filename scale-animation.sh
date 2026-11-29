#!/data/data/com.termux/files/usr/bin/bash
# ==========================================================
# scale-animation.sh
# Mengubah skala animasi Android menjadi 0.5 (butuh akses root)
# ==========================================================

MERAH='\033[1;31m'
HIJAU='\033[1;32m'
KUNING='\033[1;33m'
BIRU='\033[1;36m'
ABU='\033[0;90m'
TEBAL='\033[1m'
RESET='\033[0m'

TARGET="0.5"
PENGATURAN=(window_animation_scale transition_animation_scale animator_duration_scale)
TOTAL=${#PENGATURAN[@]}
GAGAL=0

# ---------- Fungsi bantu ----------

# Membaca nilai saat ini sebagai root
baca() {
    su -c "settings get global $1" 2>/dev/null | tr -d '\r'
}

# Mengubah nilai menjadi TARGET sebagai root
ubah() {
    su -c "settings put global $1 $TARGET" >/dev/null 2>&1
}

# Mengganti nilai kosong atau "null" menjadi "default"
nilai_bersih() {
    if [ -z "$1" ] || [ "$1" = "null" ]; then
        echo "default"
    else
        echo "$1"
    fi
}

# Membuat bar progres, contoh: bar 50
bar() {
    local persen=$1
    local lebar=24
    local isi=$(( persen * lebar / 100 ))
    local hasil="" i
    for ((i = 0; i < lebar; i++)); do
        if [ "$i" -lt "$isi" ]; then
            hasil+="█"
        else
            hasil+="░"
        fi
    done
    printf "%s" "$hasil"
}

# Membuat garis horizontal sepanjang 44 karakter
garis() {
    local i
    for ((i = 0; i < 44; i++)); do
        printf "═"
    done
}

# Menampilkan judul dalam kotak
kotak() {
    echo -e "${BIRU}╔$(garis)╗${RESET}"
    printf "${BIRU}║${RESET}%-44s${BIRU}║${RESET}\n" "  $1"
    echo -e "${BIRU}╚$(garis)╝${RESET}"
}

# ---------- Tampilan awal ----------
clear
kotak "SCALE ANIMATION  ->  $TARGET"
echo ""

# ---------- Cek su ----------
if ! command -v su >/dev/null 2>&1; then
    echo -e "  ${MERAH}✗ Perintah 'su' tidak ditemukan.${RESET}"
    echo -e "${ABU}    Pastikan perangkat sudah di-root.${RESET}"
    exit 1
fi

echo -e "  ${KUNING}◌ Memeriksa akses root...${RESET}"
if [ "$(su -c 'id -u' 2>/dev/null)" != "0" ]; then
    echo -e "  ${MERAH}✗ Akses root ditolak${RESET}"
    echo -e "${ABU}    Izinkan Termux di Magisk atau KernelSU, lalu jalankan ulang.${RESET}"
    exit 1
fi
echo -e "  ${HIJAU}✔ Akses root aktif${RESET}"
echo ""
echo -e "  ${TEBAL}Mengubah ${TOTAL} pengaturan animasi${RESET}"
echo ""

# ---------- Ubah nilai satu per satu ----------
NO=0
for nama in "${PENGATURAN[@]}"; do
    NO=$((NO + 1))
    sebelum=$(nilai_bersih "$(baca "$nama")")

    echo -e "  ${KUNING}[$NO/$TOTAL]${RESET} ${TEBAL}$nama${RESET}"
    printf "        %s  ->  %s\n" "$sebelum" "$TARGET"

    for p in 0 25 50 75 100; do
        printf "\r        ${BIRU}%s${RESET} %3d%%" "$(bar "$p")" "$p"
        sleep 0.08
    done

    if ubah "$nama"; then
        printf "\r        ${HIJAU}%s${RESET} 100%%  ${HIJAU}✔${RESET}\n" "$(bar 100)"
    else
        printf "\r        ${MERAH}%s${RESET}   ${MERAH}✗ gagal${RESET}\n" "$(bar 0)"
        GAGAL=$((GAGAL + 1))
    fi
    echo ""
done

# ---------- Hasil akhir ----------
echo -e "  ${TEBAL}Hasil akhir${RESET}"
for nama in "${PENGATURAN[@]}"; do
    sekarang=$(nilai_bersih "$(baca "$nama")")
    if [ "$sekarang" = "$TARGET" ]; then
        tanda="${HIJAU}✔${RESET}"
    else
        tanda="${MERAH}✗${RESET}"
    fi
    printf "  %b  %-28s %s\n" "$tanda" "$nama" "$sekarang"
done
echo ""

if [ "$GAGAL" -eq 0 ]; then
    kotak "SELESAI - semua pengaturan berhasil"
else
    kotak "SELESAI - $GAGAL pengaturan gagal"
fi
