#!/usr/bin/env bash
# =====================================================================
# kumpul-data.sh — PENGUMPUL DATA TERUKUR (naturalistik)
# Menjalankan N pengukuran per skenario memakai ukur-serangan.sh.
#
# RESET ANTAR-PERCOBAAN (DIUNGKAP di Bab 3 — BUKAN rekayasa hasil):
#   Sebelum tiap percobaan, blokir IP penyerang dibuka (cti-unblock.sh) agar
#   serangan BENAR-BENAR SAMPAI ke sensor sehingga MTTD/MTTR dapat diukur.
#   Tiap percobaan dengan demikian independen. Nilai MTTD/MTTR tetap dari
#   timestamp NYATA (T0/T1/T2) — tidak ada yang dikarang atau dimuluskan.
#
# Usage:  ./kumpul-data.sh <ELASTIC_PASSWORD> [N_per_jenis=10]
# =====================================================================
set -uo pipefail
ESPASS="${1:?Usage: $0 <ESPASS> [N]}"
N="${2:-10}"
VICTIM_SSH="korban@192.168.56.106"
cd /home/iqbal

echo "=== KUMPUL DATA: ${N}x nmap + ${N}x hydra + ${N}x nikto ==="
echo "    (reset antar-percobaan DIUNGKAP; pengukuran dari timestamp nyata)"
for type in nmap hydra nikto; do
  echo "----- Skenario: $type -----"
  for i in $(seq 1 "$N"); do
    ssh -n -o BatchMode=yes -o StrictHostKeyChecking=no "$VICTIM_SSH" \
        "sudo -n /usr/local/sbin/cti-unblock.sh" >/dev/null 2>&1 || true
    sleep 1
    ./ukur-serangan.sh "$type" "$ESPASS"
    sleep 2
  done
done
echo "=== Semua serangan selesai — mengimpor OTOMATIS ke dashboard ==="
# Impor otomatis (idempoten: _id deterministik, aman diulang, tak menggandakan)
./ukur-import.sh "$ESPASS"   # -> panel MTTD/MTTR/Bobot/Insiden
./hids-import.sh "$ESPASS"   # -> panel HIDS (Deteksi per Sensor & Host)
echo "=== SELESAI. Semua panel terisi. Buka dashboard -> rentang Today. ==="
