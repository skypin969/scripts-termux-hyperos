#!/data/data/com.termux/files/usr/bin/bash
# ==========================================================
# scale-animation.sh
# Mengubah skala animasi Android (butuh akses root)
# Pilih nilai dari menu, atau ketik sendiri antara 0 dan 1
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
LEBAR=$((ISI - 7))             # panjang slider (karakter)
PENGATURAN=(window_animation_scale transition_animation_scale animator_duration_scale)
TOTAL=${#PENGATURAN[@]}

# ---------- Fungsi bantu ----------

# Membaca nilai saat ini sebagai root
baca() {
    su -c "settings get global $1" 2>/dev/null | tr -d '\r'
}

# Mengubah nilai sebagai root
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

# Satu baris teks di dalam kotak, rata kiri dengan jarak satu spasi.
baris_kiri() {
    local warna="$1" teks="$2"
    local sisa=$(( ISI - ${#teks} ))
    printf " ${ORANYE}|${RESET} ${warna}%s${RESET}%*s ${ORANYE}|${RESET}\n" "$teks" "$sisa" ""
}

# Satu baris slider di dalam kotak (tanpa newline, supaya bisa ditimpa)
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
    printf "\r ${ORANYE}|${RESET} ${PUTIH}0${RESET} [%s] ${PUTIH}1${RESET}%*s ${ORANYE}|${RESET}" "$hasil" "$sisa" ""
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

# Menampilkan menu pilihan nilai (layar 1)
tampil_menu() {
    clear
    garis_atas
    baris "$PUTIH_TEBAL" "SCALE ANIMATION"
    baris "$PUTIH" "pilih nilai skala animasi"
    garis_tengah
    baris_kiri "$PUTIH" "[1] 0.0   mati (tanpa animasi)"
    baris_kiri "$PUTIH" "[2] 0.5   cepat (setengah durasi)"
    baris_kiri "$PUTIH" "[3] 1.0   normal (bawaan Android)"
    baris_kiri "$PUTIH" "[4] ketik sendiri (0 sampai 1)"
    garis_bawah
}

# Meminta nilai sendiri sampai benar (0 sampai 1)
minta_nilai_sendiri() {
    local masukan
    while true; do
        read -r -p "  Masukkan nilai (0 - 1): " masukan
        if [[ "$masukan" =~ ^[0-9]+(\.[0-9]+)?$ ]] && [ "$(ke_ratusan "$masukan")" -le 100 ]; then
            echo "$masukan"
            return
        fi
        echo -e "  ${MERAH}[X] Nilai harus antara 0 dan 1${RESET}" >&2
    done
}

# ---------- Cek su ----------
clear
garis_atas
baris "$PUTIH_TEBAL" "SCALE ANIMATION"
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

# ---------- Layar 1: pilih nilai ----------
tampil_menu
while true; do
    read -r -p "  Pilih nomor [1-4]: " pilihan
    case "$pilihan" in
        1) TARGET="0.0"; break ;;
        2) TARGET="0.5"; break ;;
        3) TARGET="1.0"; break ;;
        4) TARGET=$(minta_nilai_sendiri); break ;;
        *) echo -e "  ${MERAH}[X] Pilih angka 1 sampai 4${RESET}" >&2 ;;
    esac
done

# ---------- Layar 2: hasil setelah memilih ----------
clear
garis_atas
baris "$PUTIH_TEBAL" "SCALE ANIMATION"
baris "$PUTIH" "target: $TARGET"
garis_tengah

TARGET_RATUSAN=$(ke_ratusan "$TARGET")
GAGAL=0
NO=0
for nama in "${PENGATURAN[@]}"; do
    NO=$((NO + 1))
    sebelum_teks=$(baca "$nama")
    if [ -z "$sebelum_teks" ] || [ "$sebelum_teks" = "null" ]; then
        sebelum_teks="default"
    fi
    sebelum=$(ke_ratusan "$sebelum_teks")

    baris "$ORANYE" "[$NO/$TOTAL] $nama"
    baris "$PUTIH" "sekarang $sebelum_teks -> $TARGET"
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
baris "$PUTIH_TEBAL" "Hasil akhir"
for nama in "${PENGATURAN[@]}"; do
    sekarang=$(baca "$nama")
    if [ -z "$sekarang" ] || [ "$sekarang" = "null" ]; then
        sekarang="default"
    fi
    if [ "$(ke_ratusan "$sekarang")" -eq "$TARGET_RATUSAN" ]; then
        baris "$HIJAU" "[OK] $nama = $sekarang"
    else
        baris "$MERAH" "[X]  $nama = $sekarang"
        GAGAL=$((GAGAL + 1))
    fi
done
baris "" ""
if [ "$GAGAL" -eq 0 ]; then
    baris "$HIJAU" "Selesai: $TOTAL dari $TOTAL berhasil"
else
    baris "$MERAH" "Selesai: $GAGAL dari $TOTAL gagal"
fi
garis_bawah
