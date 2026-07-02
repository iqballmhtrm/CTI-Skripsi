# CHECKPOINT & HANDOFF — 2026-07-02

> Dokumen kesinambungan sesi. Status per pembaruan 2026-07-02 (sore):
> **SEBAGIAN BESAR SISTEM SUDAH SELARAS.** Masalah utama (dashboard duplikat,
> basemap, index kotor, arsitektur Suricata) sudah dibereskan. Sisa: verifikasi
> akhir + persetujuan user sebelum masuk tahap dokumentasi (Buku SOC & Draft Skripsi).
>
> **KOREKSI PENTING (D-3): Suricata BENAR di VICTIM-NODE** (sesuai naskah Bab3/4).
> Terverifikasi: alert `agent.name=victim-node`, Filebeat victim→Logstash SOC:5044,
> deteksi jalan TANPA promiscuous SOC (dites: nmap→.106 tetap masuk research index).
> WORKFLOW & README yang sempat keliru menyebut "Suricata di SOC" SUDAH dikoreksi
> ke victim. Promiscuous SOC di-reset ke `deny` (tidak diperlukan).

---

## 1. Ringkasan: apa yang sudah BERHASIL sesi ini

- **ATTACKER-NODE**: Kali 2026.1 di-rename, IP statis `192.168.56.110` (nmcli, eth1), tools nmap/hydra/nikto OK, `demo_attack.sh` di `/tmp`.
- **Promiscuous mode SOC**: `nicpromisc2 allow-all` (runtime) → Suricata SOC bisa lihat traffic `.110→.106`. **Belum persist** (hilang jika VM SOC reboot; jalankan lagi `VBoxManage controlvm SOC-SERVER nicpromisc2 allow-all`).
- **Pipeline real-time TERVERIFIKASI**: nmap/hydra/nikto → `cti-research-alerts-iqbal` bertambah real-time. Bug diperbaiki: `signature_id` jadi array (double-parse Filebeat+Logstash) → normalisasi ruby array→scalar di `soc-pipeline.conf`.
- **SOAR webhook** dibatasi ke alert research (cegah pipeline stall 114s).
- **Telegram**: filter hanya serangan berdampak (`<group>authentication_failures,...`), laporan non-teknis bahasa awam + WIB. Script redacted di `04-Wazuh/custom-telegram.py`.
- **Password ES di-rotate**: lama `lflqgBlyn...` MATI; baru `97f78a11a56d816749a5cadf90fd0f8e` (di memory `soc-credentials`, keystore Logstash `elastic_pass`). Kibana pakai `kibana_system` (tak terpengaruh).
- **Repo difinalisasi**: `.gitignore` (VM 64GB excluded), README root + CTI-Skripsi, cleanup 22 file. Commit s/d **Sprint 13 (4a69129)**, pushed ke GitHub `iqballmhtrm/CTI-SKRIPSI`.

---

## 2. MASALAH — kenapa sistem BELUM selaras (WAJIB dibereskan sesi berikut)

### M-1 ✅ SELESAI (2026-07-02): dashboard duplikat dibereskan
- Terverifikasi via API: **`cti-dashboard-final-v2` = SEHAT** (0 referensi cti-logs; pakai cti-research-alerts, cti-mttd-mttr, geoip, provinsi). **INI KANONIK.**
- Dihapus 3 dashboard lama/rusak: `dashboard-final-cti` (9 refs cti-logs), `v3-cti-dashboard-final` (CTI Dashboard V3, 98 panel), `cti-dashboard-main` (Monitoring Serangan). Plus **14 visualisasi orphan** yang refer cti-logs (7afca9a4).
- **Sekarang HANYA ADA 1 dashboard buatan user: `cti-dashboard-final-v2`.** Tidak ada duplikat.
- Export kanonik tetap `06-Dashboard/dashboard-final-v9.ndjson` (= export v2).

### M-2 ✅ SELESAI: referensi cti-logs 7afca9a4 dibersihkan
- Semua viz yang refer data view cti-logs dihapus dihapus (14 objek). Tidak ada lagi panel error "Could not locate data view".

### M-3: `cti-threat-score-iqbal` berisi data KOTOR
- Panel "Threat Score Actors" menampilkan **192.168.56.10 (SOC sendiri) dengan 504.592 alert_count** sebagai "threat actor" teratas — SALAH (SOC bukan penyerang; angka dari data lama pra-cleanup). Juga muncul IP publik acak (2001:..., 146.75.46.172). 106 docs. **Perlu dibersihkan/di-rebuild** agar hanya attacker penelitian (.110), atau panel diganti sumber ke `cti-research-alerts-iqbal`.

### M-4: `cti-logs-iqbal-*` tumbuh lagi
- `cti-logs-iqbal-2026.07.02` = 399.118 docs / 489 MB (Logstash terus menulis semua traffic — by design). ILM `cti-logs-retention-3d` auto-delete 3 hari. Pantau agar disk tidak penuh. `cti-mttd-mttr-iqbal-v2` (0 docs) = sisa, bisa dihapus.

### M-5: Attack Origin Map — `osm_basemap` ✕
- Layer basemap OSM tidak load (tile). Peta provinsi Indonesia + marker SOC muncul, tapi basemap jalanan tidak. Perlu cek `map.tilemap.url` di `kibana.yml` / konektivitas EMS.

### M-6: Banyak Data View sisa
- `logs-*`, `metrics-*`, security-solution (misconfig/vuln), `.kibana-event-log-*`, dll. Tidak dipakai penelitian. Kandidat hapus agar Kibana bersih (opsional, kosmetik).

### M-7: Inkonsistensi lokasi Suricata (dokumentasi)
- Terverifikasi Suricata di **SOC** (interface enp0s8, promiscuous). README & WORKFLOW sudah diselaraskan ke SOC. **Perlu cek Bab3/Bab4/Buku** — kemungkinan menyebut "Suricata di victim". Selaraskan naskah (butuh keputusan user; naskah belum boleh diedit sampai sistem selesai).

---

## 3. Keputusan PENDING (perlu input user)

| # | Keputusan | Rekomendasi |
|---|-----------|-------------|
| D-1 | Dashboard kanonik: `cti-dashboard-final-v2` (baru/bersih) atau perbaiki `dashboard-final-cti` (lama)? | Pakai v2, arsipkan lama |
| D-2 | `cti-threat-score` data kotor: rebuild bersih atau ganti sumber panel? | Rebuild dari research alerts (hanya .110) |
| D-3 | Rekonsiliasi klaim Suricata SOC vs victim di Bab3/4/Buku | Cek dulu, lalu selaraskan ke SOC |
| D-4 | Buku_SOC .docx: commit ke GitHub atau biarkan lokal? | Lokal (binary besar) |
| D-5 | Persist promiscuous saat VM SOC off berikutnya | Ya |

---

## 4. Kredensial (lihat memory `soc-credentials`)
- SSH SOC: `iqbal@192.168.56.10` / `123123` (sudo sama)
- ES `elastic`: `97f78a11a56d816749a5cadf90fd0f8e` (BARU, pasca-rotasi)
- ATTACKER Kali: `kali/kali`, IP `.110`
- Dashboard baru: `cti-dashboard-final-v2` | Dashboard lama rusak: `dashboard-final-cti`

---

## 5. Rencana langkah sesi berikut (urutan disarankan)

1. **Tetapkan dashboard kanonik** (D-1). Jika v2: verifikasi 21 panel v2 semua load dengan data bersih; hapus/arsipkan `dashboard-final-cti`; export ulang ndjson → `06-Dashboard/dashboard-final-v10.ndjson` (hapus v9).
2. **Bersihkan `cti-threat-score`** (M-3) atau alihkan panel ke `cti-research-alerts-iqbal`.
3. **Perbaiki OSM basemap** (M-5) di Attack Origin Map.
4. **Hapus data view sisa** (M-6) + `cti-mttd-mttr-iqbal-v2` kosong.
5. **Cek konsistensi Suricata** di Bab3/4 (M-7, D-3) — laporkan ke user sebelum edit naskah.
6. Persist promiscuous (D-5) saat VM off.
7. Setelah sistem SELARAS & user setuju → baru mulai dokumentasi (Buku SOC & Draft Skripsi).

---

## 6. State teknis penting
- 3 VM: SOC-SERVER (.10), VICTIM-NODE (.106), ATTACKER-NODE (.110) — semua running.
- Index penelitian: `cti-research-alerts-iqbal` (62 baseline), `cti-mttd-mttr-iqbal` (30), `cti-geoip-iqbal` (37), `indonesia-provinces-iqbal` (29).
- Suricata SOC monitor enp0s8, HOME_NET 192.168.0.0/16. Rules SID 1000010/20/30.
- Filter research Logstash: SID 1000010/20/30 → tulis `cti-research-alerts-iqbal` real-time (butuh promiscuous + sig_id_str normalize).
- Metrik: MTTD avg 2.1s, MTTR avg 4.2s, Detection 100%.
- Git: Sprint 13 (`4a69129`) pushed. Branch `master`.

*Catatan: dashboard menampilkan MTTD 2.1 & MTTR 4.2 dengan benar (dari cti-mttd-mttr), membuktikan fix MTTD sesi lalu berhasil.*
