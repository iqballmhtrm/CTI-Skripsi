# Index Template CTI — pelindung skema panel dashboard

Dua template ini **mengunci tipe field** yang dibutuhkan panel dashboard operasional,
agar jika index sampai dibuat ulang (mis. ter-drop, ES di-wipe, atau pindah host),
skema tetap benar dan **panel tidak kosong**.

| File | Index | Field kritis yang dikunci |
|------|-------|---------------------------|
| `cti-research-alerts-iqbal.template.json` | `cti-research-alerts-iqbal*` | `attack_type`, `scenario`, `data.src_ip`, `mitre.technique_id` = **keyword** (agregasi terms panel Timeline/Distribusi/Threat Actor/MITRE) |
| `cti-mttd-mttr-iqbal.template.json` | `cti-mttd-mttr-iqbal*` | `mttd_s`/`mttr_s`/`bobot` = **long** (avg/sum); `attack_type.keyword`, `status.keyword` untuk KPI & tabel |
| `cti-hids-iqbal.template.json` | `cti-hids-iqbal*` | deteksi HIDS Wazuh: `sensor`/`rule_description` = text+keyword, `source.ip`/`attack_type`/`mitre.*` = keyword (panel HIDS & korelasi NIDS↔HIDS) |

## Catatan endpoint (PENTING)
Elasticsearch lab ini melayani **HTTPS**, bukan HTTP. Selalu:
```bash
EP="elastic:<password>"; ES="https://localhost:9200"
curl -sk -u "$EP" "$ES/..."      # -k karena sertifikat self-signed; http:// akan gagal (code 000)
```

## Cara pasang (idempoten — aman diulang)
```bash
EP="elastic:<password>"; ES="https://localhost:9200"
curl -sk -u "$EP" -X PUT "$ES/_index_template/cti-research-alerts-iqbal" \
  -H 'Content-Type: application/json' -d @cti-research-alerts-iqbal.template.json
curl -sk -u "$EP" -X PUT "$ES/_index_template/cti-mttd-mttr-iqbal" \
  -H 'Content-Type: application/json' -d @cti-mttd-mttr-iqbal.template.json
# verifikasi:
curl -sk -u "$EP" "$ES/_cat/templates/cti-*iqbal?h=name,index_patterns,order"
```

Template hanya berlaku **saat index dibuat**; index yang sudah ada tidak berubah.
Skrip reset (`cti-reset-clean.sh`) memakai `_delete_by_query` — **tidak** men-drop index,
jadi dalam alur pendataan normal mapping tak pernah hilang. Template ini murni jaring pengaman.
