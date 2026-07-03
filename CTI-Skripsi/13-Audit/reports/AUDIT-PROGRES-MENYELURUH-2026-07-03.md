# AUDIT PROGRES MENYELURUH — Sistem CTI SOC ELK Stack
**Tanggal:** 2026-07-03 · **Auditor:** sesi kerja Iqbal · **Ruang lingkup:** folder `CTI-Skripsi/`

---

## 1. RINGKASAN STATUS (checklist tingkat tinggi)

| # | Komponen | Status | Bukti |
|---|----------|--------|-------|
| 1 | Pipeline real-time 3 skenario (nmap/hydra/nikto) | ✅ SELESAI | demo live: 18 alert real-time terdeteksi |
| 2 | Dashboard 5 layer (Kibana `cti-dashboard-final-v2`) | ✅ SELESAI | 27 objek, semua panel render |
| 3 | KPI Layer 1 (Total/MTTD/MTTR/Iterasi) | ✅ DIPERBAIKI (B-40) | param metric dilengkapi |
| 4 | MITRE / Pyramid / Validasi (Layer 3) | ✅ SELESAI | T1046/T1110.001/T1595.002 |
| 5 | MTTD/MTTR per skenario (Layer 4) | ✅ SELESAI | 2,1s / 4,2s |
| 6 | Attack Origin Map + Threat Actor (Layer 5) | ✅ SELESAI | basemap lokal ES |
| 7 | Wazuh Active Response (firewall-drop) | ✅ SELESAI | blokir .110 saat hydra |
| 8 | Telegram non-teknis (hanya serangan berdampak) | ✅ SELESAI | `custom-telegram.py` |
| 9 | Keabsahan data (T0/T1/T2 epoch nyata) | ✅ TERVERIFIKASI | bukan angka karangan |
| 10 | Toolkit kampanye real-time (reset+import+runbook) | ✅ SIAP (B-41) | DRY_RUN 30/30 OK |
| 11 | **Kampanye data segar (self-execute)** | ⏳ MENUNGGU USER | runbook siap |
| 12 | **Tahap 2 — uji responden Before-After** | ⛔ BELUM | instrumen siap, kerja peneliti |
| 13 | **Konsolidasi 2 repo git (lihat §3)** | ⚠️ PERLU TINDAKAN | temuan audit |
| 14 | Dokumentasi kompleks (naskah/buku/blueprint) | ⛔ BELUM (tahap berikut) | — |

**Kesimpulan:** Sistem (Tahap 1) **fungsional & final**. Tersisa: (a) kampanye data segar oleh user, (b) beresi git, (c) Tahap 2 responden, (d) dokumentasi.

---

## 2. INVENTARIS FILE (alamat + fungsi)

### Sistem inti
| Alamat | Fungsi |
|--------|--------|
| `02-ELK/soc-pipeline.conf` | Pipeline Logstash: normalisasi + enrichment penelitian (SID→attack_type/MITRE/pyramid) |
| `03-Suricata/custom.rules` | Rule Suricata 3 skenario (SID 1000010/20/30) |
| `04-Wazuh/custom-telegram.py` | Notifikasi Telegram bahasa awam, filter level tinggi |
| `05-MITRE/mitre-mapping.yml` | Pemetaan SID → teknik MITRE ATT&CK |
| `06-Dashboard/dashboard-final-v9.ndjson` | **Export kanonik dashboard** (27 objek) — sumber impor Kibana |

### Riset & pengujian (INTI kampanye real-time)
| Alamat | Fungsi |
|--------|--------|
| `14-Research/protocols/run_controlled_iterations.sh` | Orchestrator 30 iterasi, ukur MTTD/MTTR real-time dari ES |
| `14-Research/protocols/cti-reset-clean.sh` | **BARU (B-41)** kosongkan data lama sebelum kampanye |
| `14-Research/protocols/cti-import-mttd.sh` | **BARU (B-41)** import iterations.csv → `cti-mttd-mttr-iqbal` |
| `14-Research/protocols/RUNBOOK-KAMPANYE-REALTIME.md` | **BARU (B-41)** SOP 3 langkah self-execute |
| `14-Research/datasets/iterations.csv` | Dataset hasil 30 iterasi (24 Juni — akan diganti data segar) |
| `07-Testing/PANDUAN-DEMO-SIDANG.md` | SOP demo sidang mandiri (B-39) |
| `07-Testing/demo_attack.sh` | Skrip demo cepat 3 serangan |
| `14-Research/tahap2-uji-responden/` | Instrumen Tahap 2 (protokol, kuesioner, lembar tugas, format rekap) |

### Audit & tata kelola
| Alamat | Fungsi |
|--------|--------|
| `13-Audit/reports/AUDIT-DIVERGENSI-NASKAH-IMPLEMENTASI-2026-07-02.md` | Divergensi naskah↔implementasi + keputusan Opsi C |
| `13-Audit/reports/EVIDENCE-MANIFEST-2026-07-02.md` | Inventaris bukti |
| `13-Audit/reports/AUDIT-PROGRES-MENYELURUH-2026-07-03.md` | **Dokumen ini** |
| `15-Project-Governance/CHECKPOINT-HANDOFF-2026-07-02.md` | Handoff antar-sesi (baca dulu tiap lanjut) |
| `15-Project-Governance/BRIEF-BUKU-AJAR.md` | Brief buku ajar + prinsip visualisasi |
| `15-Project-Governance/PETA-DOKUMENTASI.md` | Peta dokumentasi |

### Dokumen NASKAH (⚠️ FROZEN — tak boleh diedit sampai sistem tuntas & user setuju)
| Alamat | Status |
|--------|--------|
| `../DRAFT-SKRIPSI-FINAL-IQBAL.docx` | GROUND TRUTH (Bab3/4 docx kosong) |
| `Buku_SOC_ELK_Suricata_Wazuh_Polinema_Press_YA.docx` | Buku ajar (BELUM di-commit di git manapun) |

---

## 3. ⚠️ TEMUAN SERIUS — DUA REPO GIT BERSARANG

Ada **dua repository git menumpuk** pada file yang sama:

| Repo | Lokasi | Branch/commit | File dilacak | Uncommitted |
|------|--------|---------------|--------------|-------------|
| LUAR | `c:/Users/mohiq/VirtualBox VMs/.git` | `master`, **B-34..B-41** | 158 (156 di CTI-Skripsi) | bersih (kecuali Buku .docx) |
| DALAM | `c:/Users/mohiq/VirtualBox VMs/CTI-Skripsi/.git` | `R-01..R-10` | 356 | **250 perubahan** |

**Risiko:**
1. Perbaikan terbaru (B-40 KPI, B-41 toolkit) HANYA ada di **repo LUAR**. Repo DALAM tidak punya & malah menyimpan 250 perubahan tak ter-commit (hapus skrip lama, ubah pipeline/rules).
2. `.git` dalam **tidak di-ignore** repo luar → saat push GitHub bisa membingungkan (histori ganda, file tak sinkron).
3. Melanggar prinsip "finalisasi repo tunggal sebelum GitHub".

**Rekomendasi (perlu keputusan user — JANGAN otomatis, berisiko):**
- **Opsi A (disarankan):** Jadikan repo LUAR kanonik. Hapus `CTI-Skripsi/.git` (repo dalam), agar CTI-Skripsi jadi folder biasa di repo luar. Pastikan tidak ada file penting yang HANYA ada di histori repo dalam sebelum menghapus.
- **Opsi B:** Jadikan repo DALAM kanonik. Commit 250 perubahan, lalu pindahkan perbaikan B-40/B-41 ke repo dalam; hapus pelacakan CTI-Skripsi dari repo luar.
- Sebelum eksekusi: backup `.git` kedua repo.

---

## 4. CHECKLIST MENUJU SELESAI (urutan yang disepakati)

**A. Beresi sistem** (hampir tuntas)
- [x] Pipeline, dashboard 5 layer, Telegram, Wazuh AR
- [x] KPI Layer 1 (B-40)
- [x] Toolkit kampanye real-time (B-41)
- [ ] **Kampanye data segar** — user jalankan 3 langkah runbook
- [ ] Verifikasi dashboard "Today" semua panel terisi + screenshot
- [ ] **Konsolidasi 2 repo git** (Opsi A/B)

**B. Ambil data simulasi** (Tahap 2)
- [ ] Uji responden Before-After 10 orang (instrumen di `14-Research/tahap2-uji-responden/`)
- [ ] Rekap data → `FORMAT-REKAP-DATA.csv`

**C. Dokumentasi kompleks** (tahap terakhir)
- [ ] Revisi naskah per Opsi C (rujukkan Bab4 ke Dashboard v2)
- [ ] Buku ajar (BRIEF sudah ada)
- [ ] Blueprint sistem

---

## 5. STATUS DATA SISTEM (per audit)
- `cti-research-alerts-iqbal`: 82 dok (62 baseline 24 Jun + 20 demo) — akan direset
- `cti-mttd-mttr-iqbal`: 30 dok (MTTD 2,1s / MTTR 4,2s) — akan direset
- Dashboard `cti-dashboard-final-v2`: 27 objek, sehat
- Detection Rate: 100% (30/30)
