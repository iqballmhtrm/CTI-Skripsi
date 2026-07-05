#!/usr/bin/env bash
# =====================================================================
# ukur-bergilir.sh <nmap|hydra|nikto> <ESPASS> — ukur MTTD/MTTR dgn SOURCE IP BERGILIR
# Tiap serangan dari IP unik (192.168.56.111..230) via ipvlan namespace di Kali.
# Blokir Wazuh per-IP tetap BERMAKNA (tak perlu unblock). Skenario "banyak penyerang".
# T0=peluncuran, T1=deteksi Suricata (src_ip=IP unik), T2=blokir (data.srcip=IP unik).
# =====================================================================
set -uo pipefail
TYPE="${1:?}"; ESPASS="${2:?}"
ES="https://localhost:9200"; INDEX="cti-logs-iqbal-*"
VICTIM="192.168.56.106"; ATTACKER="kali@192.168.56.110"
DETECT_TIMEOUT=60; MITIG_TIMEOUT=60
OUTDIR="/home/iqbal/research-archive/naturalistik"; mkdir -p "$OUTDIR"
CSV="$OUTDIR/ukur.csv"
[ -f "$CSV" ] || echo "iter,attack_type,sid,T0_epoch,T1_epoch,T2_epoch,MTTD_s,MTTR_s,status,bobot,keterangan,src_ip" > "$CSV"
ITER=$(( $(wc -l < "$CSV") ))
# IP bergilir unik: 111 + (iter-1) mod 120  -> 111..230 (hindari reuse dalam satu batch)
OCT=$(( 111 + (ITER-1) % 120 )); SRC="192.168.56.$OCT"
case "$TYPE" in
  nmap)  SID=1000010;; hydra) SID=1000020;; nikto) SID=1000030;;
  *) echo "type: nmap|hydra|nikto" >&2; exit 2;;
esac
[ "$TYPE" = "nmap" ] && MITIG_TIMEOUT=4
es(){ curl -s -k --max-time 15 -u elastic:"$ESPASS" "$@"; }
get_ts(){
  local ts
  ts=$(es "$ES/$INDEX/_search?size=1" -H 'Content-Type: application/json' -d "$1" \
       | python3 -c 'import sys,json
try:
  h=json.load(sys.stdin)["hits"]["hits"]; print(h[0]["_source"]["@timestamp"] if h else "")
except: print("")' 2>/dev/null)
  [ -n "$ts" ] && date -u -d "$ts" +%s || echo ""
}
echo "=== ITER $ITER | $TYPE | SID $SID | SRC $SRC (IP bergilir) ==="
T0=$(date -u +%s); T0iso=$(date -u -d "@$T0" +%Y-%m-%dT%H:%M:%S.000Z)
echo "[T0] $T0iso — serang ASLI dari $SRC (ipvlan namespace)..."
ssh -n -o BatchMode=yes -o StrictHostKeyChecking=no "$ATTACKER" "echo kali | sudo -S bash /home/kali/atk-ns.sh $SRC $TYPE $VICTIM" >/dev/null 2>&1 &
APID=$!
QA="{\"size\":1,\"sort\":[{\"@timestamp\":{\"order\":\"asc\"}}],\"_source\":[\"@timestamp\"],\"query\":{\"bool\":{\"must\":[{\"term\":{\"data.alert.signature_id\":$SID}},{\"term\":{\"src_ip.keyword\":\"$SRC\"}},{\"range\":{\"@timestamp\":{\"gte\":\"$T0iso\"}}}]}}}"
QB="{\"size\":1,\"sort\":[{\"@timestamp\":{\"order\":\"asc\"}}],\"_source\":[\"@timestamp\"],\"query\":{\"bool\":{\"must\":[{\"match_phrase\":{\"rule.description\":\"Host Blocked by firewall-drop Active Response\"}},{\"term\":{\"data.srcip.keyword\":\"$SRC\"}},{\"range\":{\"@timestamp\":{\"gte\":\"$T0iso\"}}}]}}}"
T1=""; w=0
while [ -z "$T1" ] && [ $w -lt $DETECT_TIMEOUT ]; do sleep 1; w=$((w+1)); T1=$(get_ts "$QA"); done
T2=""; w=0
if [ -n "$T1" ]; then
  while [ -z "$T2" ] && [ $w -lt $MITIG_TIMEOUT ]; do sleep 1; w=$((w+1)); T2=$(get_ts "$QB"); done
fi
# hentikan sisa serangan (nikto lambat) — pengukuran sudah ketangkap
w=0; while kill -0 "$APID" 2>/dev/null && [ $w -lt 10 ]; do sleep 1; w=$((w+1)); done
kill "$APID" 2>/dev/null || true
ssh -n -o BatchMode=yes "$ATTACKER" "echo kali | sudo -S pkill -9 -f 'nikto|hydra|nmap'" >/dev/null 2>&1 || true
MTTD=""; MTTR=""
if [ -z "$T1" ]; then STATUS="NO_DETECT"; BOBOT=1; KET="Tidak terdeteksi (serangan gagal sampai / di bawah ambang)"
elif [ -z "$T2" ]; then MTTD=$((T1-T0)); [ "$MTTD" -lt 0 ] && MTTD=0; STATUS="TERDETEKSI"; BOBOT=5; KET="Terdeteksi ${MTTD}s; perlu penilaian analis (tak dimitigasi otomatis)"
else MTTD=$((T1-T0)); [ "$MTTD" -lt 0 ] && MTTD=0; MTTR=$((T2-T1)); [ "$MTTR" -lt 0 ] && MTTR=0; STATUS="TERDETEKSI+DIBLOKIR"; BOBOT=10; KET="Terdeteksi ${MTTD}s, IP $SRC diblokir otomatis; respons ${MTTR}s"; fi
echo "$ITER,$TYPE,$SID,$T0,${T1:-},${T2:-},${MTTD:-},${MTTR:-},$STATUS,$BOBOT,\"$KET\",$SRC" >> "$CSV"
echo "[HASIL] SRC=$SRC status=$STATUS bobot=$BOBOT MTTD=${MTTD:-NA}s MTTR=${MTTR:-NA}s"
