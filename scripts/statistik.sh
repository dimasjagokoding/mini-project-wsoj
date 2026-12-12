#!/bin/bash

# ==========================================
# MINI PROJECT - DATA STATISTICS
# ==========================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CLEAN_DIR="$PROJECT_DIR/data/clean"
LOG="$PROJECT_DIR/logs/statistik.log"

mkdir -p "$PROJECT_DIR/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"
}

log "Memulai proses statistik..."

# 1. Mencari CSV dari folder tanggal terbaru
CSV_FILE=$(find "$CLEAN_DIR" \
    -mindepth 2 -maxdepth 2 \
    -type f -name "gabungan.csv" |
    sort | tail -n 1)

if [ -z "$CSV_FILE" ]; then
    CSV_FILE="$CLEAN_DIR/gabungan.csv"
fi

if [ ! -f "$CSV_FILE" ]; then
    CSV_FILE="$PROJECT_DIR/gabungan.csv"
fi

# 2. Memeriksa keberadaan file
if [ ! -f "$CSV_FILE" ]; then
    log "ERROR: File CSV tidak ditemukan"
    exit 1
fi

OUTPUT_DIR="$(dirname "$CSV_FILE")"
OUTPUT="$OUTPUT_DIR/statistik.txt"

# 3. Menghitung statistik
awk -F',' '
BEGIN {
    print "================================"
    print "       STATISTIK DATA KURS"
    print "================================"
    total = 0
    jumlah = 0
}
NR == 1 {
    next
}
{
    gsub(/"/, "", $1)
    gsub(/"/, "", $2)
    gsub(/"/, "", $3)
    gsub(/"/, "", $4)

    rate = $4 + 0

    if (rate > 0 && $4 ~ /^[0-9]+([.][0-9]+)?$/) {
        jumlah++

        if (jumlah == 1 || rate < minimum)
            minimum = rate

        if (jumlah == 1 || rate > maksimum)
            maksimum = rate

        total += rate
    }
}
END {
    print "Jumlah data valid :", jumlah

    if (jumlah > 0) {
        print "Rata-rata kurs    :", total / jumlah
        print "Kurs terendah     :", minimum
        print "Kurs tertinggi    :", maksimum
    } else {
        print "Tidak ada data valid"
    }

    print "================================"
}
' "$CSV_FILE" > "$OUTPUT"

# 4. Memeriksa hasil
if [ $? -eq 0 ]; then
    log "CSV sumber: $CSV_FILE"
    log "Statistik berhasil dibuat: $OUTPUT"
else
    log "ERROR: Gagal membuat statistik"
    exit 1
fi

log "Proses statistik selesai!"
