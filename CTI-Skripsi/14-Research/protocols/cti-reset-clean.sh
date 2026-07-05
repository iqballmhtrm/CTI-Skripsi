#!/usr/bin/env bash
# =====================================================================
# cti-reset-clean.sh — KOSONGKAN data lama sebelum pendataan real-time
# Dijalankan DI SOC. Agar dashboard terisi 100% dari pendataan baru
# (satu provenans). MAPPING & TEMPLATE index dipertahankan.
#
# Mengosongkan isi dokumen:
#   - cti-research-alerts-iqbal  (NIDS: Timeline/MITRE/Distribusi/Threat Actor)
#   - cti-mttd-mttr-iqbal        (metrik MTTD/MTTR + bobot)
#   - cti-hids-iqbal             (deteksi HIDS Wazuh + panel korelasi)
# Mengarsipkan:
#   - ukur.csv (hasil ukur naturalistik) -> pendataan baru mulai iter 1
#   - folder run orchestrator lama
# Data mentah cti-logs-iqbal-* TIDAK disentuh (ILM 3-hari auto-hapus).
#
# Usage:  ./cti-reset-clean.sh <ELASTIC_PASSWORD>
# =====================================================================
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "Usage: $0 <ELASTIC_PASSWORD>" >&2; exit 2; fi
ESPASS="$1"
ES="https://localhost:9200"
OUTDIR="/home/iqbal/research-archive/2026-06-21_controlled-run"
CSV="/home/iqbal/research-archive/naturalistik/ukur.csv"
IDX="cti-research-alerts-iqbal cti-mttd-mttr-iqbal cti-hids-iqbal"

es() { curl -s -k --connect-timeout 5 --max-time 30 -u elastic:"$ESPASS" "$@"; }
cnt() { es "$ES/$1/_count" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("count","?"))' 2>/dev/null || echo '?'; }

echo "=== SEBELUM reset ==="
for idx in $IDX; do printf "  %-28s : %s dokumen\n" "$idx" "$(cnt $idx)"; done

read -r -p "Hapus SEMUA data di atas + arsipkan ukur.csv? Ketik 'YA' untuk lanjut: " ok
[ "$ok" = "YA" ] || { echo "Dibatalkan."; exit 0; }

for idx in $IDX; do
  echo "-- mengosongkan $idx ..."
  es "$ES/$idx/_delete_by_query?conflicts=proceed&refresh=true" \
     -H 'Content-Type: application/json' -d '{"query":{"match_all":{}}}' \
     | python3 -c 'import sys,json;d=json.load(sys.stdin);print("   dihapus:",d.get("deleted","?"))' 2>/dev/null || echo "   (cek manual)"
done

if [ -f "$CSV" ]; then
  mv "$CSV" "${CSV%.csv}_ARSIP_$(date +%Y%m%d_%H%M%S).csv"
  echo "-- ukur.csv lama diarsipkan; pendataan baru mulai bersih (iter dari 1)."
fi
if [ -d "$OUTDIR" ]; then
  mv "$OUTDIR" "${OUTDIR}_ARSIP_$(date +%Y%m%d_%H%M%S)"
  echo "-- folder run lama diarsipkan."
fi

echo "=== SESUDAH reset ==="
for idx in $IDX; do printf "  %-28s : %s dokumen\n" "$idx" "$(cnt $idx)"; done
echo "SIAP pendataan. Satu perintah: ./kumpul-data.sh <ESPASS> <N_per_skenario>"
