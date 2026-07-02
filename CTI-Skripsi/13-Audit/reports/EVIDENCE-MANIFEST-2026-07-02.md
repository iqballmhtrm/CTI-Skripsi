# INVENTARIS BUKTI PENELITIAN (EVIDENCE MANIFEST)
**Tanggal:** 2026-07-02 | **Status sistem:** ARCHITECTURE FREEZE (implementasi FINAL)
**Tujuan:** memastikan tidak ada artefak bukti yang hilang sebelum dokumentasi.

> Ground truth: repository ini + implementasi hidup di SOC (192.168.56.10).
> Kredensial & token TIDAK disimpan di repo (disensor).

---

## 1. Peta Bukti per Kategori (acuan konstitusi)

| Kategori | Artefak | Lokasi | Status |
|----------|---------|--------|--------|
| **Konfigurasi — Suricata** | `custom.rules` (SID 1000010/20/30) | `03-Suricata/`, `05-MITRE/` | ✅ ada |
| **Konfigurasi — Logstash/ELK** | `soc-pipeline.conf`, `elasticsearch.yml`, `kibana.yml`, `filebeat.yml`, `99-mitre-normalize.conf`, `logstash.conf` | `02-ELK/` | ✅ ada |
| **Konfigurasi — Wazuh** | `ossec.conf` (AR level 10 + integrasi), `custom-telegram.py` (redacted) | `04-Wazuh/` | ✅ ada |
| **Konfigurasi — MITRE** | `mitre-mapping.yml`, `mitre-mapping-changes.md`, `mitre-validation.txt` | `05-MITRE/` | ✅ ada |
| **Dashboard (export Kibana)** | `dashboard-final-v9.ndjson` (= `cti-dashboard-final-v2`, 27 objek) | `06-Dashboard/` | ✅ kanonik |
| **Dataset pengujian** | `iterations.csv` (30 iterasi, T0/T1/T2/MTTD/MTTR) | `14-Research/datasets/` | ✅ ada |
| **Hasil pengujian (Tahap 1)** | `nmap/hydra/nikto_validation_success.txt` | `07-Testing/` | ✅ ada |
| **Bukti alert (JSON)** | `final-{nmap,hydra,nikto}-suricata-alert.json`, `final-nmap-kibana-event.json`, `elasticsearch-alert-sample.json`, `elasticsearch-mitre-validation.json` | `09-Evidence/` | ✅ ada |
| **Validasi MITRE** | `mitre-validation-final.md`, `mitre-validation-after-fix.json` | `09-Evidence/` | ✅ ada |
| **Screenshot** | SOC (4 png), Dashboard/ELK/Wazuh (txt placeholder) | `08-Screenshots/` | ⚠️ sebagian txt |
| **Source code (SOAR)** | `soar_app.py`, templates, migrations, tests | `12-SOAR-Dashboard/` | ✅ ada |
| **Protokol & instrumen** | `PROTOCOL_30_CONTROLLED_ITERATIONS.md`, `run_controlled_iterations.sh`, `demo_attack.sh`, **`tahap2-uji-responden/`** | `14-Research/`, `07-Testing/` | ✅ ada (Tahap 2 baru) |
| **Audit & governance** | `AUDIT-DIVERGENSI-*.md`, `EVIDENCE-MANIFEST` (ini), R-00…R-14, checkpoint | `13-Audit/`, `15-Project-Governance/` | ✅ ada |
| **Diagram/topologi** | `Topologi-CTI.drawio`, `topologi_penelitian_elk_cti.png` | `01-Topologi/` | ✅ ada |
| **Commit Git** | riwayat B-19…B-32 | remote `iqballmhtrm/CTI-SKRIPSI` | ✅ ter-push |
| **Data hidup (bukan file repo)** | index `cti-research-alerts-iqbal`(62), `cti-mttd-mttr-iqbal`(30), `cti-threat-score-iqbal`(1, dipulihkan), `cti-geoip-iqbal`(37), `indonesia-provinces-iqbal`(29), `cti-soar-*` | ES di SOC | ✅ hidup |

## 2. Bukti Tahap 1 vs Tahap 2

- **Tahap 1 (Kinerja Sistem) — LENGKAP:** dataset 30 iterasi, alert JSON, validasi MITRE, export dashboard, metrik MTTD 2,1s / MTTR 4,2s / deteksi 100%, Threat Score (dipulihkan).
- **Tahap 2 (Efektivitas Visualisasi) — INSTRUMEN SIAP, DATA BELUM:** protokol, kuesioner, lembar tugas, format rekap tersedia di `14-Research/tahap2-uji-responden/`. **Data 10 responden belum dikumpulkan** (pekerjaan peneliti).

## 3. Catatan Fiksasi Folder (rekomendasi — TIDAK dieksekusi otomatis)

Artefak *tooling* lama (bukan bukti, bukan konfigurasi inti) yang bisa diarsip agar folder bersih — **menunggu persetujuan** sebelum dihapus:
- `06-Dashboard/`: `assemble_cti_dashboard.ps1`, `fix_visualizations_indexref.ps1`, `refresh_index_pattern_and_check.ps1`, `count_body.json` — skrip pembangun dashboard; hasil finalnya sudah `dashboard-final-v9.ndjson`.
- `05-MITRE/`: `patch_mitre.sh`, `reset_mitre_mapping.sh` — skrip patch; hasilnya sudah `mitre-mapping.yml`.
- `08-Screenshots/`: banyak berkas `.txt` placeholder — perlu **diganti screenshot asli** saat dokumentasi (lihat instruksi gambar di BRIEF-BUKU-AJAR).

## 4. Kesimpulan
Seluruh bukti **Tahap 1 lengkap & konsisten**; tidak ada artefak inti yang hilang. Kekurangan tunggal = **data Tahap 2 (uji responden)** yang memang belum dijalankan sesuai keputusan Opsi C. Repository siap dirujuk untuk dokumentasi.
