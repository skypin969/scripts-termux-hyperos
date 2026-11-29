#!/data/data/com.termux/files/usr/bin/bash
# ==========================================================
# scale-animation.sh
# Mengubah skala animasi Android menjadi 0.5 (butuh akses root)
# Tampilan: slider horizontal, skala 0 sampai 1
# ==========================================================

HIJAU='\033[1;32m'
KUNING='\033[1;33m'
MERAH='\033[1;31m'
CYAN='\033[1;36m'
ABU='\033[0;90m'
TEBAL='\033[1m'
RESET='\033[0m'

TARGET="0.5"
LEBAR=30                       # panjang slider dalam karakter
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

# Mengubah nilai desimal menjadi ratusan, contoh: 0.5 -> 50, 1.0 -> 100
# Nilai kosong, "null", atau tidak valid dianggap 100 (default Android)
ke_ratusan() {
    local v="$1" ip fp
    if ! [[ "$v" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        echo 100
        return
    fi
    ip=${v%%.*}
    fp=${v#*.}
    [ "$fp" = "$v" ] && fp=0
    fp="${fp}00"
    fp=${fp:0:2}
    echo $(( 10#$ip * 100 + 10#$fp ))
}

# Menggambar slider dengan posisi penanda dari nilai ratusan
# Contoh: slider 50  ->  ├───────────────●──────────────┤
slider() {
    local posisi=$(( $1 * LEBAR / 100 ))
    local hasil="" i
    for ((i = 0; i <= LEBAR; i++)); do
        if [ "$i" -eq "$posisi" ]; then
            hasil+="●"
        elif [ "$i" -eq $(( LEBAR / 2 )) ]; then
            hasil+="┆"
        else
            hasil+="─"
        fi
    done
    printf "%s" "$hasil"
}

# Menggerakkan penanda dari nilai awal ke nilai akhir
geser() {
    local dari=$1 ke=$2 langkah
    if [ "$dari" -le "$ke" ]; then
        for ((langkah = dari; langkah <= ke; langkah += 4)); do
            printf "\r  0 ├%s┤ 1   " "$(slider "$langkah")"
            sleep 0.03
        done
    else
        for ((langkah = dari; langkah >= ke; langkah -= 4)); do
            printf "\r  0 ├%s┤ 1   " "$(slider "$langkah")"
            sleep 0.03
        done
    fi
    printf "\r  0 ├%s┤ 1   " "$(slider "$ke")"
}

# ---------- Tampilan awal ----------
clear
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e "${CYAN}   SCALE ANIMATION${RESET}  ${ABU}target${RESET} ${TEBAL}${TARGET}${RESET}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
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

# ---------- Geser slider satu per satu ----------
TARGET_RATUSAN=$(ke_ratusan "$TARGET")
NO=0
for nama in "${PENGATURAN[@]}"; do
    NO=$((NO + 1))
    sebelum_teks=$(baca "$nama")
    sebelum=$(ke_ratusan "$sebelum_teks")
    [ -z "$sebelum_teks" ] || [ "$sebelum_teks" = "null" ] && sebelum_teks="default"

    echo -e "  ${KUNING}[$NO/$TOTAL]${RESET} ${TEBAL}$nama${RESET}"
    echo -e "        ${ABU}sekarang ${RESET}${sebelum_teks}  ${ABU}->${RESET}  ${TEBAL}${TARGET}${RESET}"
    echo ""

    geser "$sebelum" "$TARGET_RATUSAN"

    if ubah "$nama"; then
        printf "  ${HIJAU}✔ berhasil${RESET}\n"
    else
        printf "  ${MERAH}✗ gagal${RESET}\n"
        GAGAL=$((GAGAL + 1))
    fi
    echo ""
done

# ---------- Hasil akhir ----------
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
for nama in "${PENGATURAN[@]}"; do
    sekarang=$(baca "$nama")
    [ -z "$sekarang" ] || [ "$sekarang" = "null" ] && sekarang="default"
    if [ "$sekarang" = "$TARGET" ]; then
        tanda="${HIJAU}●${RESET}"
    else
        tanda="${MERAH}●${RESET}"
    fi
    printf "  %b  %-28s %s\n" "$tanda" "$nama" "$sekarang"
done
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"

if [ "$GAGAL" -eq 0 ]; then
    echo -e "  ${HIJAU}Selesai: ${TOTAL}/${TOTAL} pengaturan berhasil${RESET}"
else
    echo -e "  ${MERAH}Selesai: $GAGAL dari ${TOTAL} pengaturan gagal${RESET}"
fi
