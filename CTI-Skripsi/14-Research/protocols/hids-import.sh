#!/usr/bin/env bash
# =====================================================================
# hids-import.sh — Normalkan deteksi HIDS (Wazuh) SSH brute/auth-failure
# dari cti-logs -> cti-hids-iqbal (durabel, sensor=HIDS). Idempoten (_id deterministik).
# Juga menandai sensor=NIDS pada cti-research-alerts (yang belum bertag).
# Tujuan: memunculkan sisi HIDS agar klaim HIBRIDA (NIDS+HIDS) terlihat & terkorelasi.
# Usage: ./hids-import.sh <ELASTIC_PASSWORD>
# =====================================================================
set -uo pipefail
ESPASS="${1:?Usage: $0 <ESPASS>}"
ES="https://localhost:9200"
c(){ curl -sk --max-time 30 -u elastic:"$ESPASS" "$@"; }

echo "=== 1) Ambil deteksi HIDS asli (auth.log, authentication_failed/failures, ada srcip) ==="
RAW=$(c "$ES/cti-logs-iqbal-*/_search?size=1000" -H 'Content-Type: application/json' -d '{
 "query":{"bool":{
   "must":[{"term":{"location.keyword":"/var/log/auth.log"}},{"exists":{"field":"data.srcip"}}],
   "should":[{"term":{"rule.groups.keyword":"authentication_failed"}},{"term":{"rule.groups.keyword":"authentication_failures"}}],
   "minimum_should_match":1}},
 "_source":["@timestamp","rule.id","rule.description","rule.level","rule.groups","data.srcip","agent.name"],
 "sort":[{"@timestamp":"asc"}]}')

BULK=$(printf '%s' "$RAW" | python3 -c '
import sys,json,hashlib
d=json.load(sys.stdin); hits=d.get("hits",{}).get("hits",[])
out=[]
for h in hits:
    s=h["_source"]; r=s.get("rule",{}); da=s.get("data",{}); srcid=h.get("_id","")
    ip=da.get("srcip"); ts=s.get("@timestamp")
    if not ip or not ts: continue
    rid=str(r.get("id","")); 
    _id="hids-"+(srcid or hashlib.md5((ts+rid+str(ip)).encode()).hexdigest()[:16])
    doc={"@timestamp":ts,"sensor":"HIDS","attack_type":"hydra",
         "scenario":"SSH Brute Force (HIDS)","rule_id":rid,
         "rule_description":r.get("description"),"rule_level":r.get("level"),
         "agent":(s.get("agent",{}) or {}).get("name","victim-node"),
         "source":{"ip":ip},
         "mitre":{"technique_id":"T1110.001","technique_name":"Password Guessing","tactic":"Credential Access"}}
    out.append(json.dumps({"index":{"_index":"cti-hids-iqbal","_id":_id}}))
    out.append(json.dumps(doc,ensure_ascii=False))
print("\n".join(out))
')
N=$(printf '%s\n' "$BULK" | grep -c '"index"' || true)
echo "  kandidat HIDS: $N dokumen"
if [ "$N" -gt 0 ]; then
  printf '%s\n' "$BULK" | c -X POST "$ES/_bulk" -H 'Content-Type: application/x-ndjson' --data-binary @- \
   | python3 -c 'import sys,json;d=json.load(sys.stdin);ok=len([x for x in d.get("items",[]) if x.get("index",{}).get("status") in (200,201)]);print("  terindeks/diperbarui:",ok,"| errors:",d.get("errors"))'
fi

echo "=== 2) Tag sensor=NIDS pada cti-research-alerts (yang belum) ==="
c -X POST "$ES/cti-research-alerts-iqbal/_update_by_query?conflicts=proceed&refresh=true" -H 'Content-Type: application/json' -d '{
 "query":{"bool":{"must_not":[{"exists":{"field":"sensor"}}]}},
 "script":{"source":"ctx._source.sensor=\"NIDS\"","lang":"painless"}}' \
 | python3 -c 'import sys,json;d=json.load(sys.stdin);print("  NIDS ditandai:",d.get("updated","?"))' 2>/dev/null || echo "  (cek manual)"

c -X POST "$ES/cti-hids-iqbal/_refresh" >/dev/null 2>&1
echo "=== 3) Ringkasan per sensor ==="
c "$ES/cti-hids-iqbal/_count" | python3 -c 'import sys,json;print("  cti-hids-iqbal (HIDS):",json.load(sys.stdin).get("count"))'
c "$ES/cti-research-alerts-iqbal/_search?size=0" -H 'Content-Type: application/json' -d '{"aggs":{"s":{"terms":{"field":"sensor"}}}}' \
 | python3 -c 'import sys,json
a=json.load(sys.stdin).get("aggregations",{}).get("s",{}).get("buckets",[])
print("  cti-research-alerts per sensor:",[(b["key"],b["doc_count"]) for b in a] or "(sensor blm ada)")'
echo "=== SELESAI. Panel HIDS & korelasi akan terisi. ==="
