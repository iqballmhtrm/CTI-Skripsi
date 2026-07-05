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
BULAN=["Januari","Februari","Maret","April","Mei","Juni","Juli","Agustus","September","Oktober","November","Desember"]
def laporan(at,status,src,t0):
    if at=="hydra": jenis="Upaya Pembobolan Kata Sandi"; penj="Ada pihak yang mencoba menebak kata sandi untuk masuk ke sistem secara paksa dan berulang kali."; bahaya="TINGGI \U0001F534"
    elif at=="nikto": jenis="Upaya Serangan ke Situs Web"; penj="Ada pihak yang mencoba menyerang atau memindai celah keamanan pada situs web server."; bahaya="TINGGI \U0001F534"
    elif at=="nmap": jenis="Pemindaian Jaringan (Port Scanning)"; penj="Ada pihak yang memetakan pintu-pintu (port) jaringan server untuk mencari celah masuk."; bahaya="SEDANG \U0001F7E0"
    else: jenis="Aktivitas Serangan Terdeteksi"; penj="Terdeteksi aktivitas mencurigakan yang berpotensi membahayakan sistem."; bahaya="SEDANG \U0001F7E0"
    if status=="TERDETEKSI+DIBLOKIR": tindakan="Alamat penyerang sudah otomatis diblokir."
    elif status=="TERDETEKSI": tindakan="Terdeteksi; belum dimitigasi (aktivitas pengintaian)."
    else: tindakan="Serangan tidak sampai / tidak terdeteksi (kemungkinan sudah diblokir sebelumnya)."
    waktu="-"
    if t0 is not None:
        dt=datetime.datetime.fromtimestamp(t0,datetime.timezone.utc)+datetime.timedelta(hours=7)
        waktu="%02d %s %d, %02d:%02d WIB"%(dt.day,BULAN[dt.month-1],dt.year,dt.hour,dt.minute)
    m ="\U0001F6A8 PERINGATAN KEAMANAN\n"
    m+="──────────\n\n"
    m+=jenis+"\n\n"
    m+="\U0001F534 Tingkat Bahaya : "+bahaya+"\n"
    m+="\U0001F4CD Asal Serangan  : "+src+"\n"
    m+="\U0001F3AF Server Sasaran : victim-node\n"
    m+="\U0001F550 Waktu          : "+waktu+"\n\n"
    m+="\U0001F4AC Penjelasan:\n"+penj+"\n\n"
    m+="✅ Tindakan Sistem:\n"+tindakan
    return m
out=[]
with open(sys.argv[1]) as f:
    for r in csv.DictReader(f):
        def i(v):
            v=(v or "").strip(); return int(v) if v not in ("","null","NA") else None
        t0=i(r["T0_epoch"]); at=r["attack_type"].strip(); st=r["status"].strip(); src=r["src_ip"].strip()
        doc={"iter":i(r["iter"]),"attack_type":at,"sid":r["sid"].strip(),
             "T0_epoch":t0,"T1_epoch":i(r["T1_epoch"]),"T2_epoch":i(r["T2_epoch"]),
             "mttd_s":i(r["MTTD_s"]),"mttr_s":i(r["MTTR_s"]),
             "status":st,"bobot":i(r["bobot"]),
             "keterangan":r["keterangan"].strip(),
             "laporan_insiden":laporan(at,st,src,t0),
             "src_ip":src,"source":{"ip":src}}
        if t0 is not None:
            doc["@timestamp"]=datetime.datetime.fromtimestamp(t0,datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000Z")
        _id="mttd-%s-%s-%s"%(t0,at,doc["iter"])
        out.append(json.dumps({"index":{"_index":"cti-mttd-mttr-iqbal","_id":_id}}))
        out.append(json.dumps(doc,ensure_ascii=False))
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
