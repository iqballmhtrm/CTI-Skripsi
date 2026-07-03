#!/usr/bin/env bash
# =====================================================================
# cti-reset-clean.sh — KOSONGKAN data lama sebelum kampanye real-time
# Dijalankan DI SOC SERVER. Menghapus SEMUA data penelitian lama agar
# dashboard terisi 100% dari kampanye baru (satu provenans, satu tanggal).
#
# Menghapus:
#   - cti-research-alerts-iqbal  (alert penelitian: Timeline/MITRE/Distribusi/Threat Actor)
#   - cti-mttd-mttr-iqbal        (metrik MTTD/MTTR + jumlah iterasi)
#   - folder hasil orchestrator lama (agar iterations.csv mulai bersih)
#
# Mapping index DIPERTAHANKAN (hanya isi dokumen yang dihapus).
# Data mentah cti-logs-iqbal-* TIDAK disentuh (ILM 3-hari auto-hapus;
#   baseline 24 Juni sudah kedaluwarsa) & orchestrator query per @timestamp.
#
# Usage:  ./cti-reset-clean.sh <ELASTIC_PASSWORD>
# =====================================================================
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "Usage: $0 <ELASTIC_PASSWORD>" >&2; exit 2; fi
ESPASS="$1"
ES="https://localhost:9200"
OUTDIR="/home/iqbal/research-archive/2026-06-21_controlled-run"

es() { curl -s -k --connect-timeout 5 --max-time 30 -u elastic:"$ESPASS" "$@"; }
cnt() { es "$ES/$1/_count" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("count","?"))' 2>/dev/null || echo '?'; }

echo "=== SEBELUM reset ==="
echo "  cti-research-alerts-iqbal : $(cnt cti-research-alerts-iqbal) dokumen"
echo "  cti-mttd-mttr-iqbal       : $(cnt cti-mttd-mttr-iqbal) dokumen"

read -r -p "Hapus SEMUA data di atas? Ketik 'YA' untuk lanjut: " ok
[ "$ok" = "YA" ] || { echo "Dibatalkan."; exit 0; }

for idx in cti-research-alerts-iqbal cti-mttd-mttr-iqbal; do
  echo "-- mengosongkan $idx ..."
  es "$ES/$idx/_delete_by_query?conflicts=proceed&refresh=true" \
     -H 'Content-Type: application/json' -d '{"query":{"match_all":{}}}' \
     | python3 -c 'import sys,json;d=json.load(sys.stdin);print("   dihapus:",d.get("deleted","?"))' 2>/dev/null || echo "   (cek manual)"
done

# folder orchestrator lama -> arsipkan agar CSV baru mulai bersih
if [ -d "$OUTDIR" ]; then
  mv "$OUTDIR" "${OUTDIR}_ARSIP_$(date +%Y%m%d_%H%M%S)"
  echo "-- folder run lama diarsipkan; iterations.csv akan dibuat baru."
fi

echo "=== SESUDAH reset ==="
echo "  cti-research-alerts-iqbal : $(cnt cti-research-alerts-iqbal) dokumen"
echo "  cti-mttd-mttr-iqbal       : $(cnt cti-mttd-mttr-iqbal) dokumen"
echo "SIAP untuk kampanye real-time. Jalankan: ./run_controlled_iterations.sh <ESPASS>"
