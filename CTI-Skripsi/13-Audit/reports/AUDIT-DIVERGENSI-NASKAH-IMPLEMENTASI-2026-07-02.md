# AUDIT DIVERGENSI: NASKAH SKRIPSI ↔ IMPLEMENTASI
**Tanggal:** 2026-07-02 | **Sumber naskah:** `DRAFT-SKRIPSI-FINAL-IQBAL.docx` (119.342 char, ground truth)
**Metode:** ekstraksi teks langsung dari `.docx` + verifikasi implementasi hidup (ES/Kibana/config). Tanpa asumsi.

> Catatan: `10-Bab3/Bab3.docx` dan `11-Bab4/Bab4.docx` **kosong** (26 char). Naskah nyata = `DRAFT-SKRIPSI-FINAL-IQBAL.docx`. File `.md` di `11-Bab4/` = laporan engineering pendukung.

---

## 1. Tabel Divergensi per-Bagian (bukti kutipan)

| # | Aspek | NASKAH (kutipan langsung) | IMPLEMENTASI NYATA | Kelas |
|---|-------|---------------------------|--------------------|-------|
| D-1 | **Jumlah skenario aktual** | *"Nmap (fase Reconnaissance) dan SSH Brute Force (Hydra)… Penelitian ini **TIDAK mencakup emulasi eksploitasi… Metasploit**"* → **2 skenario** | **3 skenario** (Nmap, Hydra, **Nikto**) | A |
| D-2 | **Skenario C** | *"Skenario C: Exploitation (**Privilege Escalation**)… Metasploit Framework"* — direncanakan lalu **di-exclude** | Tidak ada PrivEsc; digantikan **Nikto (Web Vuln Scan, T1595.002)** | A |
| D-3 | **Nikto** | **tidak disebut** di naskah | SID 1000030, bagian inti pengujian | A |
| D-4 | **Jumlah iterasi** | *"**14 iterasi** simulasi… skrip otomasi"* | **30 iterasi** (10×3, `cti-mttd-mttr-iqbal`=30) | A |
| D-5 | **MTTD Nmap** | *"**1,70** dtk (manual) / **3,36** (dashboard)"* | **2,5 dtk** | A |
| D-6 | **MTTD Hydra** | *"**18,62** dtk (manual) / **13,74** (dashboard)"* | **1,6 dtk** | A |
| D-7 | **MTTR** | *"**56,86–80,39 detik**… komponen dominan = waktu **operator**"* (manual) | **4,2 dtk** (otomatis Wazuh Active Response) | A |
| D-8 | **Metodologi Tahap 2** | *"Pengujian **Responden**: **10 partisipan** (5 praktisi + 5 mahasiswa), skema **Before-After**"* + kuesioner | **TIDAK dilakukan** | A |
| D-9 | **Detection Rate** | *"Penelitian ini **mengeksklusi**… Confusion Matrix atau **Detection Rate**"* | Diklaim **100%** (0 false negative) | A |
| D-10 | **Mode pengukuran** | **2 mode**: manual & dashboard | **1 mode** (otomatis) | A |
| D-11 | **Model respons** | Manual operator (dominan MTTR puluhan detik) | Otomatis Wazuh AR (~4 dtk) | A |
| D-12 | **Dashboard** | *"Dashboard CTI v2 PRO… **13 visualisasi** existing + **6 panel baru**"* | `cti-dashboard-final-v2`, 20 viz / 5 layer | B |
| D-13 | **Topologi zona** | 3 zona: Merah (Attacker), Biru (Victim: Suricata+Wazuh), **Hijau (Monitoring)** | Attacker/Victim/SOC — konsisten (SOC = Monitoring) | ✓ |
| D-14 | **Threat Score / MITRE / Pyramid / GeoIP** | Diklaim (KF-01…KF-06; Endsley; Bianco) | Ada & berfungsi (Threat Score baru dipulihkan) | ✓ |

## 2. Temuan TERPENTING (inti judul)

Judul penelitian: *"Optimisasi Visualisasi… **untuk Mendukung Pengambilan Keputusan** Operasional CTI"*.

- **Naskah** membuktikan klaim "mendukung pengambilan keputusan" melalui **uji Before-After 10 responden** (kondisi *Before* = tabel teks mentah di Discover; *After* = Dashboard CTI). Inilah bukti empiris bahwa **visualisasi membantu manusia** memutuskan lebih cepat.
- **Implementasi** membuktikan **kecepatan mesin** (MTTD/MTTR otomatis, deteksi 100%) — **tetapi TIDAK melakukan uji responden**.

**Konsekuensi:** implementasi saat ini membuktikan *sistem cepat mendeteksi & merespons*, **belum** membuktikan secara empiris bahwa *visualisasi mengoptimalkan keputusan manusia* — padahal itulah **inti judul**. Ini gap metodologis, bukan sekadar selisih angka.

## 3. Interpretasi (dua desain penelitian)

Naskah dan implementasi menggambarkan **dua desain yang berbeda arah**:
- **Naskah** = studi berpusat manusia: 2 skenario, 14 iterasi + **uji persepsi analis (Before-After)**, MTTR manual, Detection Rate sengaja di-exclude.
- **Implementasi** = studi berpusat mesin: 3 skenario, 30 iterasi otomatis, **respons otomatis**, Detection Rate 100%, tanpa responden.

Sebagian besar **konsisten** di lapisan konsep (topologi, MITRE, Pyramid, Threat Score, ELK), tetapi **divergen** di lapisan metodologi & hasil.

## 4. Verdict Audit

- **Implementasi sistem:** solid & konsisten internal → **layak FREEZE secara teknis**.
- **Konsistensi naskah ↔ implementasi:** **BELUM** — 11 titik Kategori A (metodologi & hasil).
- **READY FOR DOCUMENTATION = BELUM**, sampai peneliti menetapkan **arah rekonsiliasi**.

## 5. Opsi Keputusan (peneliti)

- **Opsi A — Selaraskan naskah ke implementasi:** revisi naskah (3 skenario+Nikto, 30 iterasi, MTTR otomatis, tambah Detection Rate). *Risiko:* uji Before-After (bukti inti judul) hilang → klaim "mendukung keputusan" lemah kecuali ditambah.
- **Opsi B — Selaraskan implementasi ke naskah:** kembalikan 2 skenario+PrivEsc, 14 iterasi, MTTR manual, **lakukan uji 10 responden**. *Risiko:* melanggar freeze; MTTR manual lebih lemah dari otomatis.
- **Opsi C — Hibrida (rekomendasi auditor):** **pertahankan implementasi otomatis** (3 skenario, 30 iterasi, MTTR 4,2s, Detection Rate 100%) sebagai *Tahap 1 (kinerja sistem)*, **DAN lakukan uji Before-After 10 responden** (Tahap 2) yang sudah dirancang di naskah tetapi belum dieksekusi. Ini menutup gap inti judul tanpa membongkar implementasi.

---

## 6. KEPUTUSAN PENELITI (2026-07-02): **OPSI C — HIBRIDA**

Peneliti menetapkan arah rekonsiliasi = **Opsi C**:
- **Tahap 1 — Kinerja Sistem (SELESAI, dibekukan):** implementasi otomatis dipertahankan apa adanya — 3 skenario (Nmap/Hydra/Nikto), 30 iterasi terkontrol, respons otomatis (Wazuh AR, MTTR ≈ 4,2 s), MTTD ≈ 2,1 s, Detection Rate 100%. Threat Score (Endsley) telah dipulihkan. **Tidak ada perubahan sistem lagi.**
- **Tahap 2 — Efektivitas Visualisasi (BELUM, pekerjaan peneliti):** menjalankan uji **Before-After 10 responden** (5 praktisi TI + 5 mahasiswa) sesuai rancangan naskah §3.7 — *Before* = Kibana Discover (tabel mentah), *After* = Dashboard CTI. Instrumen kuesioner sudah dirancang di naskah dan akan dilengkapi pada tahap dokumentasi.
- **Naskah:** direvisi pada tahap dokumentasi agar konsisten (skenario, iterasi, MTTR otomatis, penambahan Detection Rate, penegasan dua tahap pengujian). Naskah TIDAK diubah sekarang.

### Konsekuensi status
- **IMPLEMENTASI SISTEM = FINAL** ✅
- **ARCHITECTURE FREEZE (sistem) = SUCCESS** ✅ (Kategori A teknis — Threat Score — telah ditutup)
- **PENELITIAN = belum lengkap** hingga Tahap 2 (uji responden) dijalankan oleh peneliti.
- **READY FOR DOCUMENTATION** = YA untuk komponen sistem & Tahap 1; dokumentasi Tahap 2 menyusul setelah uji responden.

---
*Audit ini tidak mengubah implementasi maupun naskah. Ia hanya melaporkan fakta & mencatat keputusan peneliti.*
