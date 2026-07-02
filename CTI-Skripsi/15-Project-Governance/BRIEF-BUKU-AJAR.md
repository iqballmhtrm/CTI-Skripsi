# BRIEF PENYUSUNAN BUKU AJAR (Tahap Dokumentasi — SETELAH sistem selesai)

> **JANGAN mulai menulis buku sampai sistem dinyatakan SELARAS & user setuju.**
> Dokumen ini menyimpan instruksi lengkap dari user (2026-07-02) untuk dipakai
> pada sesi dokumentasi. Sumber utama: `DRAFT-SKRIPSI-FINAL-IQBAL.docx`.

## Identitas
- Judul buku: **"SISTEM SECURITY OPERATIONS CENTER (SOC) BERBASIS ELK STACK, SURICATA, DAN WAZUH"**
- Berbasis skripsi: *"Optimisasi Visualisasi Data Log dan Alert Siber Melalui Dashboard ELK Stack untuk Mendukung Pengambilan Keputusan Operasional CTI"*
- Jenis: Buku Ajar Nasional (standar DIKTI / Buku Ajar PT / Politeknik / Penelitian Terapan). Bukan skripsi, bukan dokumentasi software, bukan tutorial instalasi. Transformasi ilmiah penelitian → buku ajar.
- Jika literatur umum ≠ implementasi penelitian, jelaskan KEDUANYA secara akademik.

## Peran penulis (multi-hat)
Chief Academic Writer, Chief Research Architect, Technical Editor, Network Security Architect, SOC Architect, CTI Researcher, ELK/Suricata/Wazuh/Kibana Specialist, Software Architect, HCI Researcher, Information Visualization Researcher, Decision Support System Researcher.

## Karakter penulisan
Bahasa Indonesia akademik, narasi mengalir, antar-bab terhubung. TIDAK seperti AI/ChatGPT/dokumentasi software. Hindari poin kecuali perlu. Hindari paragraf pendek. Bangun argumentasi ilmiah.

## Struktur WAJIB tiap BAB (urutan)
1. Capaian Pembelajaran 2. Tujuan Pembelajaran 3. Pendahuluan 4. Latar Belakang 5. Narasi Akademik 6. Konsep Dasar 7. Pembahasan 8. Tabel 9. Gambar 10. Implementasi Penelitian 11. Analisis 12. Ringkasan 13. Latihan 14. Referensi yang perlu dicari

## Pola berpikir tiap bab (jangan langsung ke komponen)
Permasalahan → Teori → Konsep → Implementasi → Evaluasi → Kesimpulan.
Tiap bab menjawab: mengapa konsep dibutuhkan; apa konsepnya; bagaimana bekerja; mengapa dipilih di penelitian; bagaimana implementasi; apa hasilnya; apa keterbatasannya.

## Komponen WAJIB (tidak boleh hilang)
Cyber/Information/Network Security, SOC, SIEM, CTI, Threat Intelligence/Hunting/Modeling, MITRE ATT&CK, Kill Chain, Diamond Model, Pyramid of Pain, IOC, IOA, TTP, Suricata, Wazuh, ELK (Elasticsearch, Logstash, Kibana, Filebeat), GeoIP, Alerting, Cases, Detection Rules, SOAR, Telegram, Threat Score, Dashboard, Visualization, Human Cognition, DSS, Knowledge Management, Data Analytics, Elastic Common Schema (ECS), JSON, YAML, Index, Aggregation, Correlation, Normalization, Enrichment, Filtering, ILM, Transform, Watcher, Machine Learning, MTTD, MTTR, Precision, Recall, False Positive/Negative, Deployment, Ubuntu, VM, VirtualBox, Docker, Git, GitHub, Flask, SQLite, REST API, Python, Best Practice, Troubleshooting, Future Research.

## Topologi & pipeline (rujukan implementasi)
- SOC Server: Ubuntu 24.04 — Elasticsearch, Logstash, Kibana, Wazuh Manager, SOAR Flask, **Suricata (monitor host-only, promiscuous)**
- Victim Node: Ubuntu — Wazuh Agent (+ Apache). *(Catatan: verifikasi 2026-07-02 menunjukkan Suricata berjalan di SOC, bukan victim — perlu rekonsiliasi dengan naskah, lihat CHECKPOINT-HANDOFF D-3.)*
- Attacker Node: Kali Linux — Nmap, Hydra, Nikto (IP .110)
- Pipeline: Traffic → Suricata → eve.json → Filebeat → Logstash (MITRE mapping → GeoIP → Threat Score) → Elasticsearch → Kibana → Dashboard → SOC Analyst → SOAR → Firewall

## Instruksi GAMBAR (tiap subbab wajib daftar gambar)
Untuk tiap gambar jelaskan: nama, tujuan, alasan diperlukan, lokasi pengambilan, perangkat, langkah, sudut, data yang harus terlihat, data yang disensor (hostname, IP publik, credential), resolusi minimal (mis. 1920×1080), format, caption akademik, penjelasan, hubungan dengan penelitian.

## Instruksi TABEL
Tiap tabel jelaskan: mengapa dibuat, apa yang dibandingkan, cara membaca, hubungan dengan penelitian.

## Hasil akhir
Buku ajar lengkap, konsisten dengan skripsi, tiap bab berkesinambungan, tidak kehilangan satu pun komponen penelitian, tidak mengurangi pembahasan. Boleh menambah teori pendukung/gambar/tabel/diagram agar lebih komprehensif dari skripsi, tetap konsisten dengan hasil penelitian.

---

## PRINSIP VISUALISASI (WAJIB dijelaskan di dokumentasi — BUKAN diimplementasi ulang di dashboard)

> Keputusan user (2026-07-02): dashboard tidak diubah lagi; prinsip berikut
> dijelaskan secara AKADEMIK di buku ajar/skripsi sebagai landasan teori dan
> justifikasi desain "Optimisasi Visualisasi". Ini pembeda ilmiah penelitian.

**1. Abstraksi (abstraction).** Menyederhanakan kompleksitas & hanya menampilkan
informasi relevan bagi pengguna. Analogi dashboard mobil: pengemudi cukup melihat
kecepatan/bahan bakar/temperatur, bukan ECU/CAN Bus/Fuel Injection/Sensor O2 —
detail teknis tetap ada di ECU (back-end). Analogi ke penelitian: MITRE sebagai
knowledge base internal di Elasticsearch; dashboard menampilkan nama teknik yang
komunikatif, kode teknis tersimpan untuk korelasi/referensi.

**2. Pengungkapan Bertahap (progressive disclosure).** Tampilkan informasi
inti dulu; detail teknis muncul saat pengguna meminta (klik).
Contoh alur: Dashboard → "Pemindaian Layanan Jaringan" → (klik) → MITRE ATT&CK:
Network Service Discovery, Technique ID T1046, Tactic Discovery → (klik) →
deskripsi lengkap, referensi, prosedur, mitigasi, deteksi.

**3. Reduksi Beban Kognitif (cognitive load) & User-Centered Visualization.**
Kode "T1046" bermakna bagi peneliti/praktisi MITRE, tetapi bagi pengguna
operasional nama "Network Service Discovery" / "Pemindaian Layanan Jaringan"
lebih komunikatif. Kode tetap bernilai sebagai *unique identifier* untuk
konsistensi dengan MITRE — disimpan di belakang layar (korelasi, pencarian,
referensi). Uji UX sederhana: Dashboard A (T1046, T1110.001, T1595.002) vs
Dashboard B (Pemindaian Layanan Jaringan, Brute Force Password, Pemindaian
Kerentanan Web) → B lebih mudah dipahami; pengguna tak perlu menghafal kode.

**Struktur data ideal (tetap tersimpan, ditampilkan selektif):**
`mitre.id` = T1046 · `mitre.name` = Network Service Discovery · `mitre.tactic` =
Discovery · `mitre.reference` = https://attack.mitre.org/... Yang DITAMPILKAN di
Kibana: nama teknik (bukan kode); kode muncul saat klik/ekspor laporan.

**Contoh sajian berorientasi keputusan (untuk buku/laporan):**

| Teknik Serangan | Taktik | Tingkat Risiko | Jumlah |
|-----------------|--------|----------------|--------|
| Pemindaian Layanan Jaringan | Penemuan (Discovery) | Sedang | 30 |
| Serangan Brute Force Password | Akses Kredensial (Credential Access) | Tinggi | 30 |
| Pemindaian Kerentanan Web | Pengintaian (Reconnaissance) | Tinggi | 30 |

Detail teknis (mis. `MITRE Technique ID: T1046`) ditampilkan saat pengguna
membuka detail atau mengekspor laporan.

**Kaitan dengan judul & kontribusi:** "Optimisasi Visualisasi" ≠ menampilkan
seluruh metadata, melainkan menyajikan informasi paling mudah dipahami pengambil
keputusan TANPA menghilangkan informasi penting. Dengan menjelaskan prinsip ini,
penelitian menunjukkan dashboard bukan hanya integrasi ELK + MITRE, tetapi
penerapan abstraksi + progressive disclosure + user-centered visualization —
selaras dengan tujuan mendukung pengambilan keputusan operasional.

---
*Acuan data hasil: MTTD avg 2.1s, MTTR avg 4.2s, Detection 100% (30 iterasi). Metrik & bukti dari sistem yang sudah divalidasi.*
