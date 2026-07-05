#!/usr/bin/env bash
# kumpul-bergilir.sh <ESPASS> [N=10] — N pengukuran/skenario, SOURCE IP BERGILIR.
# Tiap serangan dari IP unik (ipvlan ns) -> blokir Wazuh per-IP BERMAKNA, TANPA unblock.
# Skenario "banyak penyerang". Impor otomatis di akhir.
set -uo pipefail
ESPASS="${1:?Usage: $0 <ESPASS> [N]}"; N="${2:-10}"
cd /home/iqbal
echo "=== KUMPUL IP-BERGILIR: ${N}x nmap + ${N}x hydra + ${N}x nikto ==="
echo "    (tiap serangan IP unik; blokir per-IP terukur; TANPA unblock)"
for type in nmap hydra nikto; do
  echo "----- Skenario: $type -----"
  for i in $(seq 1 "$N"); do
    ./ukur-bergilir.sh "$type" "$ESPASS"
    sleep 2
  done
done
echo "=== impor OTOMATIS ke dashboard ==="
./ukur-import.sh "$ESPASS"
./hids-import.sh "$ESPASS"
echo "=== SELESAI. Buka dashboard -> Today. Threat Actor menampilkan BANYAK IP penyerang. ==="
