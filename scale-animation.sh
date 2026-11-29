#!/data/data/com.termux/files/usr/bin/bash
# ==========================================================
# scale-animation.sh
# Mengubah skala animasi Android menjadi 0.5 (butuh akses root)
# Tampilan: kotak 50 kolom, hanya karakter ASCII agar lebarnya sama di semua font
# ==========================================================

# Skema warna: oranye, putih, hijau (berhasil), merah (gagal)
ORANYE='\033[1;38;5;208m'
PUTIH='\033[0;97m'
PUTIH_TEBAL='\033[1;97m'
HIJAU='\033[1;32m'
MERAH='\033[1;31m'
RESET='\033[0m'

# Nama lama tetap dipakai agar bagian lain script tidak berubah
KUNING="$ORANYE"
CYAN="$ORANYE"
ABU="$PUTIH"
TEBAL="$PUTIH_TEBAL"

TARGET="0.5"
KOLOM=50                       # lebar kotak total (kolom)
ISI=$((KOLOM - 4))             # lebar area teks di dalam kotak
LEBAR=$((ISI - 7))             # panjang slider (karakter), memenuhi area isi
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

# Mengulang satu karakter sebanyak N kali
ulang() {
    local i
    for ((i = 0; i < $2; i++)); do
        printf "%s" "$1"
    done
}

# Garis-garis kotak (lebar total = KOLOM)
garis_atas()   { printf "${CYAN}+"; ulang "-" $((KOLOM - 2)); printf "+${RESET}\n"; }
garis_tengah() { printf "${CYAN}+"; ulang "-" $((KOLOM - 2)); printf "+${RESET}\n"; }
garis_bawah()  { printf "${CYAN}+"; ulang "-" $((KOLOM - 2)); printf "+${RESET}\n"; }

# Satu baris teks di dalam kotak, dibuat rata tengah
# agar jarak kiri dan kanan kotak sama.
# Teks harus ASCII agar lebarnya bisa dihitung dengan benar.
baris() {
    local warna="$1" teks="$2"
    local sisa=$(( ISI - ${#teks} ))
    local kiri=$(( sisa / 2 ))
    local kanan=$(( sisa - kiri ))
    printf "${CYAN}|${RESET}%*s${warna}%s${RESET}%*s${CYAN}|${RESET}\n" \
        $(( kiri + 1 )) "" "$teks" $(( kanan + 1 )) ""
}

# Satu baris slider di dalam kotak (tanpa newline, supaya bisa ditimpa)
# Panjang visual: "0 " + "+" + (LEBAR+1) + "+" + " 1" = LEBAR + 7
# LEBAR dipilih agar slider memenuhi area isi kotak dengan jarak kiri-kanan sama.
slider_baris() {
    local posisi=$(( $1 * LEBAR / 100 ))
    local hasil="" i
    for ((i = 0; i <= LEBAR; i++)); do
        if [ "$i" -eq "$posisi" ]; then
            hasil+="O"
        elif [ "$i" -eq $(( LEBAR / 2 )) ]; then
            hasil+=":"
        else
            hasil+="-"
        fi
    done
    local sisa=$(( ISI - (LEBAR + 7) ))
    printf "\r${CYAN}|${RESET} ${ABU}0${RESET} [%s] ${ABU}1${RESET}%*s ${CYAN}|${RESET}" "$hasil" "$sisa" ""
}

# Menggeser penanda slider dari nilai awal ke nilai akhir
geser() {
    local dari=$1 ke=$2 langkah
    if [ "$dari" -le "$ke" ]; then
        for ((langkah = dari; langkah <= ke; langkah += 4)); do
            slider_baris "$langkah"
            sleep 0.03
        done
    else
        for ((langkah = dari; langkah >= ke; langkah -= 4)); do
            slider_baris "$langkah"
            sleep 0.03
        done
    fi
    slider_baris "$ke"
    printf "\n"
}

# ---------- Tampilan awal ----------
clear
garis_atas
baris "$TEBAL$CYAN" "SCALE ANIMATION"
baris "$ABU" "target: $TARGET"
garis_tengah

# ---------- Cek su ----------
if ! command -v su >/dev/null 2>&1; then
    baris "$MERAH" "[X] Perintah 'su' tidak ditemukan."
    baris "$ABU" "    Pastikan perangkat sudah di-root."
    garis_bawah
    exit 1
fi

baris "$KUNING" "Memeriksa akses root..."
if [ "$(su -c 'id -u' 2>/dev/null)" != "0" ]; then
    baris "$MERAH" "[X] Akses root ditolak."
    baris "$ABU" "    Izinkan Termux di Magisk atau KernelSU,"
    baris "$ABU" "    lalu jalankan ulang."
    garis_bawah
    exit 1
fi
baris "$HIJAU" "[OK] Akses root aktif"
baris "" ""

# ---------- Geser slider satu per satu ----------
TARGET_RATUSAN=$(ke_ratusan "$TARGET")
NO=0
for nama in "${PENGATURAN[@]}"; do
    NO=$((NO + 1))
    sebelum_teks=$(baca "$nama")
    if [ -z "$sebelum_teks" ] || [ "$sebelum_teks" = "null" ]; then
        sebelum_teks="default"
    fi
    sebelum=$(ke_ratusan "$sebelum_teks")

    baris "$KUNING" "[$NO/$TOTAL] $nama"
    baris "$ABU" "sekarang $sebelum_teks -> $TARGET"
    slider_baris "$sebelum"
    printf "\n"
    geser "$sebelum" "$TARGET_RATUSAN"

    if ubah "$nama"; then
        baris "$HIJAU" "[OK] berhasil"
    else
        baris "$MERAH" "[X] gagal"
        GAGAL=$((GAGAL + 1))
    fi
    baris "" ""
done

# ---------- Hasil akhir ----------
garis_tengah
baris "$TEBAL" "Hasil akhir"
for nama in "${PENGATURAN[@]}"; do
    sekarang=$(baca "$nama")
    if [ -z "$sekarang" ] || [ "$sekarang" = "null" ]; then
        sekarang="default"
    fi
    if [ "$sekarang" = "$TARGET" ]; then
        baris "$HIJAU" "[OK] $nama = $sekarang"
    else
        baris "$MERAH" "[X]  $nama = $sekarang"
    fi
done
baris "" ""
if [ "$GAGAL" -eq 0 ]; then
    baris "$HIJAU" "Selesai: $TOTAL dari $TOTAL berhasil"
else
    baris "$MERAH" "Selesai: $GAGAL dari $TOTAL gagal"
fi
garis_bawah
