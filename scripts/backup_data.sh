#!/bin/bash

# ==========================================
# MINI PROJECT - DATA BACKUP
# ==========================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

SOURCE_DATA="$PROJECT_DIR/data/"
SOURCE_ARCHIVE="$PROJECT_DIR/archive/"
BACKUP_DIR="$PROJECT_DIR/backup/"

LOG="$PROJECT_DIR/logs/backup.log"

mkdir -p "$BACKUP_DIR" "$PROJECT_DIR/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"
}

log "Memulai proses backup..."

# 1. Backup data raw dan clean
if rsync -av "$SOURCE_DATA" "$BACKUP_DIR/data/"; then
    log "Backup data berhasil"
else
    log "ERROR: Backup data gagal"
    exit 1
fi

# 2. Backup arsip TAR.GZ
if [ -d "$SOURCE_ARCHIVE" ]; then
    if rsync -av "$SOURCE_ARCHIVE" "$BACKUP_DIR/archive/"; then
        log "Backup arsip berhasil"
    else
        log "ERROR: Backup arsip gagal"
        exit 1
    fi
fi

log "Proses backup selesai!"
