# PETA DOKUMENTASI — Hubungan Implementasi ↔ Pengujian ↔ Bab
**Tanggal:** 2026-07-02 | **Sifat:** KERANGKA (belum menulis bab) | **Acuan:** Opsi C (Hibrida)

> Peta ini menautkan setiap klaim/konsep ke artefak nyata dan ke lokasi bab,
> agar seluruh dokumen (skripsi & buku ajar) konsisten dengan implementasi beku.
> Tidak ada narasi bab di sini; hanya struktur & traceability.

---

## 1. Traceability Inti: Konsep → Implementasi → Bukti → Bab

| Konsep/Klaim | Artefak implementasi (bukti) | Skripsi (bab) | Buku Ajar (bab) |
|--------------|------------------------------|---------------|-----------------|
| Topologi 3 zona (Attacker/Victim/SOC) | `01-Topologi/`, VM lab | Bab 3.3 | Bab Arsitektur SOC |
| Deteksi jaringan (NIDS) | Suricata@victim, `03-Suricata/custom.rules` (SID 1000010/20/30) | Bab 3.4/4 | Bab Suricata |
| Deteksi host (HIDS) | Wazuh Agent, `04-Wazuh/ossec.conf` | Bab 3.4/4 | Bab Wazuh |
| Pipeline & normalisasi ECS | `02-ELK/soc-pipeline.conf`, Filebeat→Logstash | Bab 3.4/4 | Bab ELK/Logstash |
| Enrichment MITRE ATT&CK | translate + `05-MITRE/mitre-mapping.yml` → `mitre.technique_id/name/tactic` | Bab 4 | Bab MITRE ATT&CK |
| Pyramid of Pain | Logstash classifier → `pyramid.layer` | Bab 2.5.4/4 | Bab Pyramid of Pain |
| GeoIP | Logstash geoip → `cti-geoip-iqbal` | Bab 4 | Bab GeoIP |
| **Threat Score (Endsley SA)** | transform `cti-threat-score-transform` → `cti-threat-score-iqbal` (alert_count, unique_techniques, unique_tactics) | Bab 4 | Bab Threat Score/DSS |
| Visualisasi keputusan | `06-Dashboard/dashboard-final-v9.ndjson` (`cti-dashboard-final-v2`) | Bab 3.4.2/4 | Bab Kibana/Dashboard |
| Respons otomatis | Wazuh AR firewall-drop, `04-Wazuh` | Bab 4 | Bab SOAR/Response |
| Pelaporan Telegram | `04-Wazuh/custom-telegram.py` (filter+awam) | Bab 4 | Bab SOAR/Telegram |
| **Tahap 1 — MTTD/MTTR** | `14-Research/datasets/iterations.csv` (30), `cti-mttd-mttr-iqbal` | Bab 3.6/Hasil | Bab Evaluasi (MTTD/MTTR) |
| **Tahap 2 — Efektivitas visual** | `14-Research/tahap2-uji-responden/` (instrumen) → data menyusul | Bab 3.7/Hasil | Bab DSS/HCI |
| Deteksi 100% | `09-Evidence/*` + rekap 30 iterasi | Bab Hasil | Bab Evaluasi |

## 2. Struktur Skripsi Final (revisi sesuai Opsi C)
- **Bab 1 Pendahuluan** — latar, rumusan, tujuan (judul: optimisasi visualisasi → keputusan).
- **Bab 2 Tinjauan Pustaka** — CTI, SOC, SIEM, MITRE, Kill Chain, Diamond, Pyramid, Endsley (Threat Score), HCI/visualisasi, MTTD/MTTR.
- **Bab 3 Metodologi** — topologi; **3 skenario (Nmap/Hydra/Nikto)**; **Tahap 1: 30 iterasi otomatis**; **Tahap 2: uji Before-After 10 responden**; definisi MTTD/MTTR; Detection Rate.
  - ⚠️ **Revisi wajib vs draft:** skenario C (PrivEsc→**Nikto**), iterasi (14→**30**), MTTR (manual→**otomatis + tetap laporkan Tahap 2**), tambah Detection Rate, tegaskan dua tahap.
- **Bab 4 Implementasi** — pipeline, enrichment, dashboard, Threat Score, respons.
- **Bab 5 Hasil & Pembahasan** — Tahap 1 (MTTD 2,1s/MTTR 4,2s/deteksi 100%) + **Tahap 2 (hasil responden, uji beda, % penurunan waktu, Cronbach's Alpha)**.
- **Bab 6 Penutup** — simpulan menjawab RQ; keterbatasan; future work.

## 3. Struktur Buku Ajar (acuan BRIEF-BUKU-AJAR)
Tiap bab: capaian & tujuan pembelajaran → pendahuluan → narasi akademik → konsep dasar → pembahasan → tabel → gambar → implementasi penelitian → analisis → ringkasan → latihan → referensi. Pola: Permasalahan → Teori → Konsep → Implementasi → Evaluasi → Kesimpulan.
- Urutan bab buku mengikuti **model mental sistem** (bukan per-software): Cyber Attack → Collection → Processing → Enrichment → Repository → Visualization → Decision Support → Response → Evaluation → Knowledge Improvement.

## 4. Kebutuhan Gambar (ringkas — detail per gambar disusun saat penulisan)
Setiap subbab implementasi memerlukan screenshot **asli** (ganti `.txt` placeholder di `08-Screenshots/`), dengan spesifikasi per instruksi gambar di `BRIEF-BUKU-AJAR.md` (nama, tujuan, node, langkah, data yang terlihat/disensor, resolusi ≥1920×1080, caption akademik, bab). Prioritas: dashboard 5 layer, MITRE panel, Threat Score, alur Telegram, eve.json, pipeline Logstash.

## 5. Urutan Kerja Dokumentasi (disarankan)
1. Jalankan **Tahap 2** (kumpulkan data 10 responden) → lengkapi Bab 5.
2. Ambil **screenshot asli** sesuai daftar gambar.
3. Revisi **naskah skripsi** sesuai peta §2 (selaraskan ke implementasi + hasil Tahap 2).
4. Susun **buku ajar** bab-per-bab (§3), gunakan implementasi nyata sebagai contoh (bukan fiktif).
5. **Blueprint engineering** & finalisasi.
