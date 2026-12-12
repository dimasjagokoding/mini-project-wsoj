#!/bin/bash

# ==========================================
# MINI PROJECT - DATA CLEANING
# ==========================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

INPUT="$PROJECT_DIR/gabungan.json"
LOG="$PROJECT_DIR/logs/clean.log"

RUN_DATE=$(date +%Y-%m-%d)

RAW_DIR="$PROJECT_DIR/data/raw/$RUN_DATE"
CLEAN_DIR="$PROJECT_DIR/data/clean/$RUN_DATE"

mkdir -p "$RAW_DIR" "$CLEAN_DIR" "$PROJECT_DIR/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"
}

log "Memulai proses cleaning..."

# 1. Memeriksa file input
if [ ! -f "$INPUT" ]; then
    log "ERROR: File gabungan.json tidak ditemukan"
    exit 1
fi

# 2. Memeriksa struktur JSON
if ! jq -e 'type == "array" and length > 0' "$INPUT" > /dev/null; then
    log "ERROR: Struktur JSON tidak valid atau kosong"
    exit 1
fi

# 3. Menyimpan salinan data mentah
cp "$INPUT" "$RAW_DIR/gabungan.json"

# 4. Membuat file sementara
TMP_FILE=$(mktemp "$CLEAN_DIR/.clean.XXXXXX")
trap 'rm -f "$TMP_FILE"' EXIT

# 5. Cleaning data
if ! jq '
    [
        .[]
        | select(
            (.date | type == "string" and test("^\\d{4}-\\d{2}-\\d{2}$"))
            and
            (.base | type == "string" and test("^[A-Z]{3}$"))
            and
            (.quote | type == "string" and test("^[A-Z]{3}$"))
            and
            (.rate | type == "number" and . > 0)
        )
    ]
    | unique_by([.date, .base, .quote])
    | sort_by([.date, .base, .quote])
' "$INPUT" > "$TMP_FILE"; then

    log "ERROR: Cleaning gagal"
    exit 1
fi

# 6. Memastikan hasil cleaning tidak kosong
if ! jq -e 'length > 0' "$TMP_FILE" > /dev/null; then
    log "ERROR: Tidak ada data valid setelah cleaning"
    exit 1
fi

# 7. Mengubah JSON bersih menjadi CSV
if ! jq -r '
    (["date", "base", "quote", "rate"] | @csv),
    (.[] | [.date, .base, .quote, .rate] | @csv)
' "$TMP_FILE" > "$CLEAN_DIR/gabungan.csv"; then

    log "ERROR: Gagal membuat CSV"
    exit 1
fi

# 8. Menghitung jumlah data
TOTAL_AWAL=$(jq 'length' "$INPUT")
TOTAL_BERSIH=$(jq 'length' "$TMP_FILE")
TOTAL_DIHAPUS=$((TOTAL_AWAL - TOTAL_BERSIH))

log "Data awal: $TOTAL_AWAL"
log "Data bersih: $TOTAL_BERSIH"
log "Data dihapus: $TOTAL_DIHAPUS"
log "CSV tersimpan di data/clean/$RUN_DATE/"
log "Proses cleaning selesai!"
