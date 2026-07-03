#!/usr/bin/env bash
# =====================================================================
# ukur-serangan.sh — ALAT UKUR NATURALISTIK MTTD/MTTR (JUJUR, APA ADANYA)
# Dijalankan DI SOC. Anda kendalikan: jenis & jumlah serangan sesuka Anda.
#
# DEFINISI TERKUNCI (disepakati 2026-07-03):
#   T0 = jam peluncuran serangan (UTC)
#   T1 = jam saat alert PERTAMA bisa DITEMUKAN di Elasticsearch  (pilihan b:
#        "terdeteksi" = terlihat/terambil di dashboard, mencakup pipeline)
#   T2 = jam saat event firewall-drop (blokir Wazuh) bisa ditemukan di ES
#   MTTD = T1 - T0 ;  MTTR = T2 - T1
#
# PRINSIP KEJUJURAN:
#   - TIDAK membuka blokir. TIDAK memaksa jumlah/urutan.
#   - Serangan gagal/terblokir -> dicatat NO_DETECT apa adanya (tak dibuang).
#   - Menyimpan T0/T1/T2 MENTAH + status + bobot + keterangan.
#
# BOBOT (skor kelengkapan deteksi->respons):
#   0 = NO_DETECT | 1 = TERDETEKSI (tanpa mitigasi) | 2 = TERDETEKSI+DIBLOKIR
#
# Usage:  ./ukur-serangan.sh <nmap|hydra|nikto> <ELASTIC_PASSWORD>
# =====================================================================
set -uo pipefail
TYPE="${1:-}"; ESPASS="${2:-}"
if [ -z "$TYPE" ] || [ -z "$ESPASS" ]; then echo "Usage: $0 <nmap|hydra|nikto> <ESPASS>" >&2; exit 2; fi

ES="https://localhost:9200"; INDEX="cti-logs-iqbal-*"
ATTACKER="kali@192.168.56.110"; VICTIM="192.168.56.106"; SRC="192.168.56.110"
DETECT_TIMEOUT=60      # detik tunggu T1
MITIG_TIMEOUT=60       # detik tunggu T2
OUTDIR="/home/iqbal/research-archive/naturalistik"; mkdir -p "$OUTDIR"
CSV="$OUTDIR/ukur.csv"
[ -f "$CSV" ] || echo "iter,attack_type,sid,T0_epoch,T1_epoch,T2_epoch,MTTD_s,MTTR_s,status,bobot,keterangan,src_ip" > "$CSV"
ITER=$(( $(wc -l < "$CSV") ))   # header = baris 1 -> iterasi pertama = 1

case "$TYPE" in
  nmap)  SID=1000010; CMD="nmap -sS -T4 -p 1-1000 $VICTIM";;
  hydra) SID=1000020; CMD="printf 'admin\nroot\n123456\npassword\ntoor\nletmein\nqwerty\ntest\nkali\nubuntu\n' > /tmp/wl.txt; hydra -l root -P /tmp/wl.txt -t 4 ssh://$VICTIM";;
  nikto) SID=1000030; CMD="nikto -h http://$VICTIM";;
  *) echo "type harus: nmap | hydra | nikto" >&2; exit 2;;
esac

es(){ curl -s -k --max-time 15 -u elastic:"$ESPASS" "$@"; }
count_since(){ # $1=json-query -> prints hit count
  es "$ES/$INDEX/_search?size=0" -H 'Content-Type: application/json' -d "$1" \
    | python3 -c 'import sys,json
try: print(json.load(sys.stdin)["hits"]["total"]["value"])
except: print(0)' 2>/dev/null || echo 0
}

echo "=== ITER $ITER | $TYPE | SID $SID ==="
T0=$(date -u +%s); T0iso=$(date -u -d "@$T0" +%Y-%m-%dT%H:%M:%S.000Z)
echo "[T0] $T0iso  — meluncurkan serangan ASLI (tanpa unblock)..."
ssh -n -o BatchMode=yes -o StrictHostKeyChecking=no "$ATTACKER" "$CMD" >/dev/null 2>&1 &
APID=$!

QA="{\"query\":{\"bool\":{\"must\":[{\"term\":{\"data.alert.signature_id\":$SID}},{\"range\":{\"@timestamp\":{\"gte\":\"$T0iso\"}}}]}}}"
QB="{\"query\":{\"bool\":{\"must\":[{\"match_phrase\":{\"rule.description\":\"Host Blocked by firewall-drop Active Response\"}},{\"range\":{\"@timestamp\":{\"gte\":\"$T0iso\"}}}]}}}"

# T1 = saat alert TERLIHAT di ES (pilihan b)
T1=""; w=0
while [ -z "$T1" ] && [ $w -lt $DETECT_TIMEOUT ]; do
  sleep 1; w=$((w+1))
  [ "$(count_since "$QA")" -gt 0 ] && T1=$(date -u +%s)
done
# T2 = saat blokir TERLIHAT di ES (hanya jika sudah terdeteksi)
T2=""; w=0
if [ -n "$T1" ]; then
  while [ -z "$T2" ] && [ $w -lt $MITIG_TIMEOUT ]; do
    sleep 1; w=$((w+1))
    [ "$(count_since "$QB")" -gt 0 ] && T2=$(date -u +%s)
  done
fi
wait "$APID" 2>/dev/null || true

MTTD=""; MTTR=""
if [ -z "$T1" ]; then
  STATUS="NO_DETECT"; BOBOT=0
  KET="Tidak terdeteksi (kemungkinan IP masih terblokir dari serangan sebelumnya atau gagal konek)"
elif [ -z "$T2" ]; then
  MTTD=$((T1-T0)); STATUS="TERDETEKSI"; BOBOT=1
  KET="Terdeteksi dalam ${MTTD}s; tidak dimitigasi (recon/kebijakan)"
else
  MTTD=$((T1-T0)); MTTR=$((T2-T1)); STATUS="TERDETEKSI+DIBLOKIR"; BOBOT=2
  KET="Terdeteksi ${MTTD}s, IP diblokir otomatis; waktu respons ${MTTR}s"
fi
echo "$ITER,$TYPE,$SID,$T0,${T1:-},${T2:-},${MTTD:-},${MTTR:-},$STATUS,$BOBOT,\"$KET\",$SRC" >> "$CSV"

echo "[HASIL] status=$STATUS | bobot=$BOBOT | MTTD=${MTTD:-NA}s | MTTR=${MTTR:-NA}s"
echo "        $KET"
echo "        tercatat -> $CSV  (apa adanya, tanpa rekayasa)"
