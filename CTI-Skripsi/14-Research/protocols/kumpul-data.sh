#!/usr/bin/env bash
# kumpul-data.sh <ESPASS> [N=10] — N/skenario, satu-penyerang + reset-terungkap, TAMPILAN REAL-TIME.
# Impor berkala (tiap 12s) selama batch -> panel terisi LIVE.
set -uo pipefail
ESPASS="${1:?Usage: $0 <ESPASS> [N]}"; N="${2:-10}"
VICTIM_SSH="korban@192.168.56.106"
cd /home/iqbal
( while true; do ./ukur-import.sh "$ESPASS" >/dev/null 2>&1; ./hids-import.sh "$ESPASS" >/dev/null 2>&1; sleep 12; done ) &
REFRESHER=$!
trap 'kill "$REFRESHER" 2>/dev/null' EXIT
echo "=== KUMPUL DATA (tampilan REAL-TIME): ${N}x nmap + ${N}x hydra + ${N}x nikto ==="
echo "    (reset antar-percobaan DIUNGKAP; panel terisi LIVE tiap ~12s)"
for type in nmap hydra nikto; do
  echo "----- Skenario: $type -----"
  for i in $(seq 1 "$N"); do
    ssh -n -o BatchMode=yes -o StrictHostKeyChecking=no "$VICTIM_SSH" "sudo -n /usr/local/sbin/cti-unblock.sh" >/dev/null 2>&1 || true
    sleep 1
    ./ukur-serangan.sh "$type" "$ESPASS"
    sleep 2
  done
done
kill "$REFRESHER" 2>/dev/null
echo "=== impor FINAL ==="
./ukur-import.sh "$ESPASS"; ./hids-import.sh "$ESPASS"
echo "=== SELESAI. Dashboard terisi live. ==="
