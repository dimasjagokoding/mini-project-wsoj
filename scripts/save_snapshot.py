import csv
from pathlib import Path
from datetime import datetime

PROJECT_DIR = Path(__file__).resolve().parent.parent
CLEAN_DIR = PROJECT_DIR / "data" / "clean"
HISTORY_FILE = PROJECT_DIR / "riwayat_kurs.csv"

# Cari folder cleaning terbaru
folders = sorted(
    folder for folder in CLEAN_DIR.iterdir()
    if folder.is_dir()
)

if not folders:
    raise SystemExit("Folder data clean tidak ditemukan.")

latest_folder = folders[-1]
csv_file = latest_folder / "gabungan.csv"

if not csv_file.exists():
    raise SystemExit(f"File tidak ditemukan: {csv_file}")

# Waktu snapshot
timestamp = datetime.now().astimezone().isoformat(timespec="seconds")

# Baca data hasil cleaning
with csv_file.open("r", newline="", encoding="utf-8") as file:
    reader = csv.DictReader(file)
    rows = list(reader)

if not rows:
    raise SystemExit("Tidak ada data untuk disimpan.")

# Simpan snapshot tanpa menghapus riwayat sebelumnya
file_exists = HISTORY_FILE.exists() and HISTORY_FILE.stat().st_size > 0

with HISTORY_FILE.open("a", newline="", encoding="utf-8") as file:
    fieldnames = ["timestamp", "date", "base", "quote", "rate"]
    writer = csv.DictWriter(file, fieldnames=fieldnames)

    if not file_exists:
        writer.writeheader()

    for row in rows:
        writer.writerow({
            "timestamp": timestamp,
            "date": row["date"],
            "base": row["base"],
            "quote": row["quote"],
            "rate": row["rate"]
        })

print(f"Snapshot berhasil disimpan: {timestamp}")
print(f"Jumlah data: {len(rows)}")
print(f"File riwayat: {HISTORY_FILE}")
