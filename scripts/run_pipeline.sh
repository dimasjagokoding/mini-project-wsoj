#!/bin/bash

PROJECT_DIR="/home/dimasjagokoding/mini-project"
LOG="$PROJECT_DIR/logs/pipeline.log"
STATUS_FILE="$PROJECT_DIR/logs/pipeline_status.txt"
WEB_DIR="/var/www/webhtml"

mkdir -p "$PROJECT_DIR/logs"
cd "$PROJECT_DIR" || exit 1

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"
}

update_status() {
    printf 'STATUS=%s\nLAST_RUN=%s\nMESSAGE=%s\n' \
        "$1" "$(date '+%Y-%m-%d %H:%M:%S')" "$2" \
        > "$STATUS_FILE"

    if [ -d "$WEB_DIR" ]; then
        cp "$STATUS_FILE" "$WEB_DIR/pipeline_status.txt"
        chmod 644 "$WEB_DIR/pipeline_status.txt"
    fi
}

run_step() {
    local name="$1"
    shift

    log "$name"

    if "$@" >> "$LOG" 2>&1; then
        log "$name berhasil."
    else
        log "$name gagal."
        update_status "FAILED" "$name gagal."
        exit 1
    fi
}

update_status "RUNNING" "Pipeline sedang berjalan."
log "Pipeline dimulai."

run_step "1. Mengambil data API." \
    /bin/bash "$PROJECT_DIR/scripts/update_data.sh"

run_step "2. Membersihkan data." \
    /bin/bash "$PROJECT_DIR/scripts/clean_data.sh"

run_step "3. Menyimpan snapshot kurs." \
    /usr/bin/python3 "$PROJECT_DIR/scripts/save_snapshot.py"

run_step "4. Menghitung statistik." \
    /bin/bash "$PROJECT_DIR/scripts/statistik.sh"

run_step "5. Memperbarui dashboard." \
    /bin/bash "$PROJECT_DIR/scripts/publish_dashboard.sh"

update_status "SUCCESS" "Semua proses pipeline berhasil."
log "Pipeline selesai dengan sukses."
