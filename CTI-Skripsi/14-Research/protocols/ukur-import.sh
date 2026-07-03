#!/usr/bin/env bash
# =====================================================================
# ukur-import.sh — impor hasil ukur-serangan (naturalistik) -> dashboard
# Membaca ukur.csv & mengindeks ke cti-mttd-mttr-iqbal, LENGKAP dengan
# field keterangan: status, bobot, keterangan (tampil di sensor & visual).
# source.ip diisi dari src_ip agar panel Threat Actor & Peta ikut terisi.
#
# Usage:  ./ukur-import.sh <ELASTIC_PASSWORD> [path/ukur.csv]
# =====================================================================
set -euo pipefail
if [ "$#" -lt 1 ]; then echo "Usage: $0 <ELASTIC_PASSWORD> [csv]" >&2; exit 2; fi
ESPASS="$1"
CSV="${2:-/home/iqbal/research-archive/naturalistik/ukur.csv}"
[ -f "$CSV" ] || { echo "CSV tidak ada: $CSV" >&2; exit 1; }
ES="https://localhost:9200"; INDEX="cti-mttd-mttr-iqbal"

BULK=$(python3 - "$CSV" <<'PY'
import sys,csv,json,datetime
out=[]
with open(sys.argv[1]) as f:
    for r in csv.DictReader(f):
        def i(v):
            v=(v or "").strip(); return int(v) if v not in ("","null","NA") else None
        t0=i(r["T0_epoch"])
        doc={"iter":i(r["iter"]),"attack_type":r["attack_type"].strip(),"sid":r["sid"].strip(),
             "T0_epoch":t0,"T1_epoch":i(r["T1_epoch"]),"T2_epoch":i(r["T2_epoch"]),
             "mttd_s":i(r["MTTD_s"]),"mttr_s":i(r["MTTR_s"]),
             "status":r["status"].strip(),"bobot":i(r["bobot"]),
             "keterangan":r["keterangan"].strip(),
             "src_ip":r["src_ip"].strip(),"source":{"ip":r["src_ip"].strip()}}
        if t0 is not None:
            doc["@timestamp"]=datetime.datetime.fromtimestamp(t0,datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000Z")
        out.append(json.dumps({"index":{"_index":"cti-mttd-mttr-iqbal"}}))
        out.append(json.dumps(doc))
print("\n".join(out))
PY
)
N=$(printf '%s\n' "$BULK" | grep -c '"index"' || true)
echo "Mengimpor $N catatan dari $CSV ..."
printf '%s\n' "$BULK" | curl -s -k -u elastic:"$ESPASS" "$ES/_bulk?refresh=true" \
  -H 'Content-Type: application/x-ndjson' --data-binary @- \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);print("errors:",d.get("errors"),"| terindeks:",len([x for x in d.get("items",[]) if x.get("index",{}).get("status") in (200,201)]))'

echo "=== Ringkasan (apa adanya) ==="
curl -s -k -u elastic:"$ESPASS" "$ES/$INDEX/_search?size=0" -H 'Content-Type: application/json' -d '{
 "aggs":{"per_status":{"terms":{"field":"status.keyword"},"aggs":{"b":{"sum":{"field":"bobot"}}}},
        "mttd":{"avg":{"field":"mttd_s"}},"mttr":{"avg":{"field":"mttr_s"}},"total_bobot":{"sum":{"field":"bobot"}}}}' \
 | python3 -c 'import sys,json
a=json.load(sys.stdin)["aggregations"]
print("  avg MTTD:",round(a["mttd"]["value"] or 0,2),"s | avg MTTR:",round(a["mttr"]["value"] or 0,2),"s")
print("  total bobot (skor respons):",int(a["total_bobot"]["value"] or 0))
for b in a["per_status"]["buckets"]:
    print("   -",b["key"],":",b["doc_count"],"kejadian | subtotal bobot",int(b["b"]["value"] or 0))'
echo "Buka dashboard -> Today. (status/bobot/keterangan bisa dilihat di Discover; panel visual menyusul)"
