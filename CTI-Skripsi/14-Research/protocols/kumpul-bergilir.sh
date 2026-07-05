#!/usr/bin/env bash
# kumpul-bergilir.sh <ESPASS> [N=10] — N/skenario, SOURCE IP BERGILIR, TAMPILAN REAL-TIME.
# Tiap serangan IP unik (ipvlan ns) -> blokir Wazuh per-IP BERMAKNA, tanpa unblock.
# Impor berjalan BERKALA (tiap 12s) selama batch -> panel MTTD/MTTR/HIDS terisi LIVE.
set -uo pipefail
ESPASS="${1:?Usage: $0 <ESPASS> [N]}"; N="${2:-10}"
cd /home/iqbal
# --- refresher LIVE: impor tiap 12 detik selama batch berjalan ---
( while true; do ./ukur-import.sh "$ESPASS" >/dev/null 2>&1; ./hids-import.sh "$ESPASS" >/dev/null 2>&1; sleep 12; done ) &
REFRESHER=$!
trap 'kill "$REFRESHER" 2>/dev/null' EXIT
echo "=== KUMPUL IP-BERGILIR (tampilan REAL-TIME): ${N}x nmap + ${N}x hydra + ${N}x nikto ==="
echo "    (tiap serangan IP unik; panel terisi LIVE tiap ~12s)"
for type in nmap hydra nikto; do
  echo "----- Skenario: $type -----"
  for i in $(seq 1 "$N"); do
    ./ukur-bergilir.sh "$type" "$ESPASS"
    sleep 2
  done
done
kill "$REFRESHER" 2>/dev/null
echo "=== impor FINAL ==="
./ukur-import.sh "$ESPASS"; ./hids-import.sh "$ESPASS"
echo "=== SELESAI. Dashboard terisi live; Threat Actor menampilkan banyak IP. ==="
