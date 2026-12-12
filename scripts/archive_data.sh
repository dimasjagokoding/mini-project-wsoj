#!/bin/bash

# ==========================================
# MINI PROJECT - DATA ARCHIVING
# ==========================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

DATA_DIR="$PROJECT_DIR/data"
ARCHIVE_DIR="$PROJECT_DIR/archive"
LOG="$PROJECT_DIR/logs/archive.log"

TODAY=$(date +%Y-%m-%d)

mkdir -p "$ARCHIVE_DIR" "$PROJECT_DIR/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"
}

log "Memulai proses pengarsipan..."

# Mengumpulkan folder tanggal dari raw dan clean
mapfile -t DATES < <(
    for DIR in "$DATA_DIR/raw" "$DATA_DIR/clean"; do
        if [ -d "$DIR" ]; then
            find "$DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n'
        fi
    done | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' | sort -u
)

FOUND=0

# Mengarsipkan folder yang tanggalnya lebih lama dari hari ini
for DATE in "${DATES[@]}"; do

    if [[ "$DATE" < "$TODAY" ]]; then

        ITEMS=()

        if [ -d "$DATA_DIR/raw/$DATE" ]; then
            ITEMS+=("raw/$DATE")
        fi

        if [ -d "$DATA_DIR/clean/$DATE" ]; then
            ITEMS+=("clean/$DATE")
        fi

        if [ ${#ITEMS[@]} -gt 0 ]; then

            OUTPUT="$ARCHIVE_DIR/data_$DATE.tar.gz"
            TMP_FILE=$(mktemp "$ARCHIVE_DIR/.archive.XXXXXX")

            if tar -czf "$TMP_FILE" -C "$DATA_DIR" "${ITEMS[@]}"; then
                mv -f "$TMP_FILE" "$OUTPUT"
                log "Berhasil mengarsipkan data tanggal $DATE"
                log "File arsip: $OUTPUT"
                FOUND=1
            else
                rm -f "$TMP_FILE"
                log "ERROR: Gagal mengarsipkan data $DATE"
                exit 1
            fi

        fi
    fi
done

if [ "$FOUND" -eq 0 ]; then
    log "Tidak ada folder tanggal lama untuk diarsipkan."
fi

log "Proses pengarsipan selesai!"
