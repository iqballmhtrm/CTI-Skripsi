#!/usr/bin/env bash
# =====================================================================
# ukur-serangan.sh — ALAT UKUR NATURALISTIK MTTD/MTTR (JUJUR, APA ADANYA)
# Dijalankan DI SOC. Anda kendalikan: jenis & jumlah serangan sesuka Anda.
#
# DEFINISI TERKUNCI (disepakati 2026-07-03):
#   T0 = jam peluncuran serangan (UTC)
#   T1 = SAAT SENSOR (Suricata) MENDETEKSI serangan  = @timestamp alert
#   T2 = SAAT PEMBLOKIRAN (Wazuh firewall-drop)       = @timestamp event blokir
#   MTTD = T1 - T0   (attack -> terdeteksi sensor)
#   MTTR = T2 - T1   (terdeteksi -> diblokir)
#
# PRINSIP KEJUJURAN:
#   - TIDAK membuka blokir. TIDAK memaksa jumlah/urutan.
#   - Serangan gagal/terblokir -> dicatat NO_DETECT apa adanya (tak dibuang).
#   - Menyimpan T0/T1/T2 MENTAH + status + bobot + keterangan.
#
# BOBOT (skor prioritas insiden, skala 10/5/1):
#   10 = TERDETEKSI+DIBLOKIR (kritis, ditangani OTOMATIS sistem)
#    5 = TERDETEKSI (perlu penilaian/tindakan ANALIS)
#    1 = NO_DETECT (tidak sampai / cukup dicatat)
#
# Usage:  ./ukur-serangan.sh <nmap|hydra|nikto> <ELASTIC_PASSWORD>
# =====================================================================
set -uo pipefail
TYPE="${1:-}"; ESPASS="${2:-}"
if [ -z "$TYPE" ] || [ -z "$ESPASS" ]; then echo "Usage: $0 <nmap|hydra|nikto> <ESPASS>" >&2; exit 2; fi

ES="https://localhost:9200"; INDEX="cti-logs-iqbal-*"
ATTACKER="kali@192.168.56.110"; VICTIM="192.168.56.106"; SRC="192.168.56.110"
DETECT_TIMEOUT=60      # detik tunggu deteksi (T1)
MITIG_TIMEOUT=60       # detik tunggu blokir (T2)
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
# nmap = recon, tak pernah memicu blokir -> tak perlu tunggu T2 lama
[ "$TYPE" = "nmap" ] && MITIG_TIMEOUT=4

es(){ curl -s -k --max-time 15 -u elastic:"$ESPASS" "$@"; }
# Ambil @timestamp (epoch) event PERTAMA yg cocok dgn query -> waktu deteksi/blokir NYATA sensor
get_ts(){
  local ts
  ts=$(es "$ES/$INDEX/_search?size=1" -H 'Content-Type: application/json' -d "$1" \
       | python3 -c 'import sys,json
try:
  h=json.load(sys.stdin)["hits"]["hits"]; print(h[0]["_source"]["@timestamp"] if h else "")
except: print("")' 2>/dev/null)
  [ -n "$ts" ] && date -u -d "$ts" +%s || echo ""
}

echo "=== ITER $ITER | $TYPE | SID $SID ==="
T0=$(date -u +%s); T0iso=$(date -u -d "@$T0" +%Y-%m-%dT%H:%M:%S.000Z)
echo "[T0] $T0iso  — meluncurkan serangan ASLI (tanpa unblock)..."
ssh -n -o BatchMode=yes -o StrictHostKeyChecking=no "$ATTACKER" "$CMD" >/dev/null 2>&1 &
APID=$!

QA="{\"size\":1,\"sort\":[{\"@timestamp\":{\"order\":\"asc\"}}],\"_source\":[\"@timestamp\"],\"query\":{\"bool\":{\"must\":[{\"term\":{\"data.alert.signature_id\":$SID}},{\"range\":{\"@timestamp\":{\"gte\":\"$T0iso\"}}}]}}}"
QB="{\"size\":1,\"sort\":[{\"@timestamp\":{\"order\":\"asc\"}}],\"_source\":[\"@timestamp\"],\"query\":{\"bool\":{\"must\":[{\"match_phrase\":{\"rule.description\":\"Host Blocked by firewall-drop Active Response\"}},{\"range\":{\"@timestamp\":{\"gte\":\"$T0iso\"}}}]}}}"

# T1 = waktu SENSOR mendeteksi (timestamp alert Suricata)
T1=""; w=0
while [ -z "$T1" ] && [ $w -lt $DETECT_TIMEOUT ]; do sleep 1; w=$((w+1)); T1=$(get_ts "$QA"); done
# T2 = waktu PEMBLOKIRAN (hanya jika sudah terdeteksi)
T2=""; w=0
if [ -n "$T1" ]; then
  while [ -z "$T2" ] && [ $w -lt $MITIG_TIMEOUT ]; do sleep 1; w=$((w+1)); T2=$(get_ts "$QB"); done
fi
# Pengukuran (T1/T2) sudah lengkap. Beri jeda singkat lalu HENTIKAN sisa serangan
# (mis. nikto yang menggantung setelah IP diblokir) agar iterasi tidak lama.
w=0; while kill -0 "$APID" 2>/dev/null && [ $w -lt 10 ]; do sleep 1; w=$((w+1)); done
kill "$APID" 2>/dev/null || true
ssh -n -o BatchMode=yes -o StrictHostKeyChecking=no "$ATTACKER" "pkill -9 -f 'nikto|hydra|nmap'" >/dev/null 2>&1 || true

MTTD=""; MTTR=""
if [ -z "$T1" ]; then
  STATUS="NO_DETECT"; BOBOT=1
  KET="Tidak terdeteksi (kemungkinan IP masih terblokir dari serangan sebelumnya atau gagal konek)"
elif [ -z "$T2" ]; then
  MTTD=$((T1-T0)); [ "$MTTD" -lt 0 ] && MTTD=0
  STATUS="TERDETEKSI"; BOBOT=5
  KET="Terdeteksi sensor dalam ${MTTD}s; perlu penilaian analis (tidak dimitigasi otomatis)"
else
  MTTD=$((T1-T0)); [ "$MTTD" -lt 0 ] && MTTD=0
  MTTR=$((T2-T1)); [ "$MTTR" -lt 0 ] && MTTR=0
  STATUS="TERDETEKSI+DIBLOKIR"; BOBOT=10
  KET="Terdeteksi ${MTTD}s, lalu IP diblokir otomatis; waktu respons ${MTTR}s"
fi
echo "$ITER,$TYPE,$SID,$T0,${T1:-},${T2:-},${MTTD:-},${MTTR:-},$STATUS,$BOBOT,\"$KET\",$SRC" >> "$CSV"

echo "[HASIL] status=$STATUS | bobot=$BOBOT | MTTD=${MTTD:-NA}s | MTTR=${MTTR:-NA}s"
echo "        $KET"
echo "        tercatat -> $CSV  (apa adanya, tanpa rekayasa)"
