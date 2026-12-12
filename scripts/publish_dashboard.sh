#!/bin/bash


PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLEAN_DIR="$PROJECT_DIR/data/clean"
WEB_DIR="/var/www/webhtml"

# Cari folder data cleaning terbaru
LATEST_DIR=$(find "$CLEAN_DIR" -mindepth 1 -maxdepth 1 -type d | sort | tail -n 1)

if [ -z "$LATEST_DIR" ]; then
    echo "Data clean tidak ditemukan."
    exit 1
fi

CSV_FILE="$LATEST_DIR/gabungan.csv"
STAT_FILE="$LATEST_DIR/statistik.txt"

# Periksa keberadaan file
if [ ! -f "$CSV_FILE" ] || [ ! -f "$STAT_FILE" ]; then
    echo "CSV atau statistik tidak ditemukan."
    exit 1
fi

# Salin data ke folder Apache
cp "$CSV_FILE" "$WEB_DIR/gabungan.csv"
cp "$STAT_FILE" "$WEB_DIR/statistik.txt"
cp "$PROJECT_DIR/riwayat_kurs.csv" "$WEB_DIR/riwayat_kurs.csv"
chmod 644 "$WEB_DIR/gabungan.csv"
chmod 644 "$WEB_DIR/statistik.txt"
chmod 644 "$WEB_DIR/riwayat_kurs.csv"


echo "Dashboard berhasil diperbarui."
echo "Sumber data: $LATEST_DIR"
# Salin status pipeline ke dashboard Apache
if [ -f "$PROJECT_DIR/logs/pipeline_status.txt" ]; then
    cp "$PROJECT_DIR/logs/pipeline_status.txt" "$WEB_DIR/pipeline_status.txt"
    chmod 644 "$WEB_DIR/pipeline_status.txt"
fi
