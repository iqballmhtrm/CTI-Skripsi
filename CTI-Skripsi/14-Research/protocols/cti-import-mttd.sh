#!/usr/bin/env bash
# =====================================================================
# cti-import-mttd.sh — IMPORT hasil iterations.csv -> cti-mttd-mttr-iqbal
# Dijalankan DI SOC SERVER SETELAH kampanye (run_controlled_iterations.sh) selesai.
# Membaca CSV pengukuran real-time & mengindeks tiap iterasi sbg 1 dokumen.
#
# Kolom CSV : iter,type,sid,T0_epoch,T1_epoch,T2_epoch,MTTD_s,MTTR_s,src_ip,status
# Field ES  : iter, attack_type, sid, T0_epoch, T1_epoch, T2_epoch,
#             mttd_s, mttr_s, src_ip, status, @timestamp (dari T0 epoch, UTC)
# Nilai kosong (nmap tanpa mitigasi) -> null (bukan 0) agar rata-rata sahih.
#
# Usage:  ./cti-import-mttd.sh <ELASTIC_PASSWORD> [path/iterations.csv]
# =====================================================================
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "Usage: $0 <ELASTIC_PASSWORD> [csv]" >&2; exit 2; fi
ESPASS="$1"
CSV="${2:-/home/iqbal/research-archive/2026-06-21_controlled-run/iterations.csv}"
[ -f "$CSV" ] || { echo "CSV tidak ditemukan: $CSV" >&2; exit 1; }
ES="https://localhost:9200"; INDEX="cti-mttd-mttr-iqbal"

echo "Import dari: $CSV"
BULK=$(python3 - "$CSV" <<'PY'
import sys,csv,json,datetime
out=[]
with open(sys.argv[1]) as f:
    for r in csv.DictReader(f):
        def i(v):
            v=(v or "").strip(); return int(v) if v not in ("","null","NA") else None
        t0=i(r["T0_epoch"])
        doc={"iter":i(r["iter"]),"attack_type":r["type"].strip(),"sid":r["sid"].strip(),
             "T0_epoch":t0,"T1_epoch":i(r["T1_epoch"]),"T2_epoch":i(r["T2_epoch"]),
             "mttd_s":i(r["MTTD_s"]),"mttr_s":i(r["MTTR_s"]),"src_ip":r["src_ip"].strip(),
             "status":r["status"].strip()}
        if t0 is not None:
            doc["@timestamp"]=datetime.datetime.fromtimestamp(t0,datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000Z")
        out.append(json.dumps({"index":{"_index":"cti-mttd-mttr-iqbal"}}))
        out.append(json.dumps(doc))
print("\n".join(out))
PY
)
N=$(printf '%s\n' "$BULK" | grep -c '"index"' || true)
echo "Menyiapkan $N dokumen ..."
printf '%s\n' "$BULK" | curl -s -k -u elastic:"$ESPASS" \
  "$ES/_bulk?refresh=true" -H 'Content-Type: application/x-ndjson' --data-binary @- \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);print("errors:",d.get("errors"),"| terindeks:",len([x for x in d.get("items",[]) if x.get("index",{}).get("status") in (200,201)]))'

echo "=== Verifikasi ==="
curl -s -k -u elastic:"$ESPASS" "$ES/$INDEX/_search?size=0" -H 'Content-Type: application/json' \
  -d '{"aggs":{"md":{"avg":{"field":"mttd_s"}},"mr":{"avg":{"field":"mttr_s"}},"c":{"value_count":{"field":"iter"}}}}' \
  | python3 -c 'import sys,json;a=json.load(sys.stdin)["aggregations"];print("  iterasi:",a["c"]["value"],"| avg MTTD:",round(a["md"]["value"] or 0,2),"s | avg MTTR:",round(a["mr"]["value"] or 0,2),"s")'
echo "SELESAI. Buka dashboard -> refresh (rentang: Today / Last 24 hours)."
