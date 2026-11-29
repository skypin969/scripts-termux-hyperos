#!/data/data/com.termux/files/usr/bin/bash
# ==========================================================
# scale-animation.sh
# Mengubah skala animasi Android menjadi 0.5 (butuh akses root)
# ==========================================================

MERAH='\033[1;31m'
HIJAU='\033[1;32m'
KUNING='\033[1;33m'
BIRU='\033[1;36m'
RESET='\033[0m'

garis() {
    echo -e "${BIRU}=============================================${RESET}"
}

# Mengubah satu nilai animasi menjadi 0.5 sebagai root
ubah() {
    su -c "settings put global $1 0.5" >/dev/null 2>&1
}

# Membaca nilai animasi saat ini sebagai root
baca() {
    su -c "settings get global $1" 2>/dev/null
}

# ---------- Tampilan awal ----------
clear
garis
echo -e "${BIRU}           SCALE ANIMATION  ->  0.5${RESET}"
garis
echo ""

# ---------- Cek su ----------
if ! command -v su >/dev/null 2>&1; then
    echo -e "${MERAH}[✗] Perintah 'su' tidak ditemukan.${RESET}"
    echo "    Pastikan perangkat sudah di-root."
    exit 1
fi

echo -e "${KUNING}[..] Memeriksa akses root...${RESET}"
if [ "$(su -c 'id -u' 2>/dev/null)" != "0" ]; then
    echo -e "${MERAH}[✗] Akses root ditolak.${RESET}"
    echo "    Izinkan Termux di aplikasi Magisk atau KernelSU, lalu jalankan ulang."
    exit 1
fi
echo -e "${HIJAU}[✓] Akses root berhasil${RESET}"
echo ""

# ---------- Ubah nilai animasi ----------
GAGAL=0

echo -e "${KUNING}[1/3]${RESET} window_animation_scale"
if ubah window_animation_scale; then
    echo -e "      ${HIJAU}✓ berhasil${RESET}"
else
    echo -e "      ${MERAH}✗ gagal${RESET}"
    GAGAL=$((GAGAL + 1))
fi

echo -e "${KUNING}[2/3]${RESET} transition_animation_scale"
if ubah transition_animation_scale; then
    echo -e "      ${HIJAU}✓ berhasil${RESET}"
else
    echo -e "      ${MERAH}✗ gagal${RESET}"
    GAGAL=$((GAGAL + 1))
fi

echo -e "${KUNING}[3/3]${RESET} animator_duration_scale"
if ubah animator_duration_scale; then
    echo -e "      ${HIJAU}✓ berhasil${RESET}"
else
    echo -e "      ${MERAH}✗ gagal${RESET}"
    GAGAL=$((GAGAL + 1))
fi

echo ""

# ---------- Cek hasil ----------
echo -e "${BIRU}Nilai sekarang:${RESET}"
echo "  window_animation_scale     : $(baca window_animation_scale)"
echo "  transition_animation_scale : $(baca transition_animation_scale)"
echo "  animator_duration_scale    : $(baca animator_duration_scale)"
echo ""

garis
if [ "$GAGAL" -eq 0 ]; then
    echo -e "${HIJAU}           SELESAI, SEMUA BERHASIL${RESET}"
else
    echo -e "${MERAH}           SELESAI, $GAGAL LANGKAH GAGAL${RESET}"
fi
garis
