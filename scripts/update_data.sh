#!/bin/bash

# ==========================================
# MINI PROJECT - DATA UPDATE PIPELINE
# API FRANKFURTER
# ==========================================

# Menentukan lokasi project secara otomatis
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

JSON="$PROJECT_DIR/gabungan.json"
CSV="$PROJECT_DIR/gabungan.csv"
LOG="$PROJECT_DIR/logs/update.log"

mkdir -p "$PROJECT_DIR/logs"

# Fungsi mencatat aktivitas
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"
}

log "Memulai proses update data..."

# Daftar API
URLS=(
    "https://api.frankfurter.dev/v2/rate/USD/JPY"
    "https://api.frankfurter.dev/v2/rate/EUR/IDR"
    "https://api.frankfurter.dev/v2/rate/USD/IDR"
    "https://api.frankfurter.dev/v2/rate/JPY/IDR"
    "https://api.frankfurter.dev/v2/rate/MYR/IDR"
)

# Membuat folder sementara
TMP_DIR=$(mktemp -d "$PROJECT_DIR/.update.XXXXXX")

# Menghapus folder sementara saat script selesai
trap 'rm -rf "$TMP_DIR"' EXIT

# Mengambil data dari seluruh API
for i in "${!URLS[@]}"; do

    FILE="$TMP_DIR/$i.json"

    log "Mengambil data: ${URLS[$i]}"

    if ! curl -fsSL --retry 2 --retry-delay 2 \
        --max-time 30 "${URLS[$i]}" -o "$FILE"; then

        log "ERROR: Gagal mengambil data API"
        exit 1
    fi

    # Validasi struktur JSON
    if ! jq -e '
        type == "object" and
        (.date | type == "string") and
        (.base | type == "string") and
        (.quote | type == "string") and
        (.rate | type == "number")
    ' "$FILE" > /dev/null; then

        log "ERROR: Struktur JSON tidak sesuai"
        exit 1
    fi

done

# Menggabungkan lima JSON menjadi satu array
if ! jq -s '.' "$TMP_DIR"/*.json > "$TMP_DIR/gabungan.json"; then
    log "ERROR: Gagal menggabungkan JSON"
    exit 1
fi

# Mengubah JSON gabungan menjadi CSV
if ! jq -r '
    ["date", "base", "quote", "rate"],
    (.[] | [.date, .base, .quote, .rate])
    | @csv
' "$TMP_DIR/gabungan.json" > "$TMP_DIR/gabungan.csv"; then

    log "ERROR: Gagal membuat CSV"
    exit 1
fi

# Mengganti file lama setelah semua proses berhasil
mv "$TMP_DIR/gabungan.json" "$JSON"
mv "$TMP_DIR/gabungan.csv" "$CSV"

log "JSON berhasil diperbarui"
log "CSV berhasil diperbarui"
log "Total pasangan mata uang: ${#URLS[@]}"
log "Proses update selesai!"
