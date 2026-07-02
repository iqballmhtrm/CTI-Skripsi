# LEMBAR TUGAS RESPONDEN (TAHAP 2)

**Kode Responden:** R__ __

> Dibacakan/diberikan peneliti sebelum pengukuran. Tugas identik pada kondisi
> Before dan After; hanya media yang berbeda. Sistem TIDAK diubah.

---

## Skenario Insiden (kunci jawaban dipegang peneliti)
Pada rentang waktu tertentu, server target (`192.168.56.106`) menerima aktivitas
mencurigakan dari satu sumber. Tugas Anda: **temukan dan simpulkan** insiden.

## Pertanyaan tugas (jawab secepat & seakurat mungkin)
1. **Jenis serangan** apa yang terjadi? (pemindaian jaringan / brute force SSH / pemindaian web)
2. **IP sumber** serangan?
3. **Aset/target** yang diserang?
4. **Seberapa berbahaya** (prioritas) menurut Anda, dan **tindakan** apa yang direkomendasikan?

---

## KONDISI BEFORE — Kibana Discover (data mentah)
- Buka: `http://192.168.56.10:5601` → **Discover**
- Data view: `cti-research-alerts-iqbal`
- Rentang waktu: (peneliti set ke periode insiden)
- Anda hanya boleh membaca **tabel/JSON mentah** (tanpa dashboard).
- **Mulai stopwatch** saat layar tampil. Sebutkan jawaban Q1–Q4 → **stop stopwatch**.

**Dicatat peneliti:** T_before = ______ detik | Jawaban benar? Q1:__ Q2:__ Q3:__ Q4:__

---

## KONDISI AFTER — Dashboard CTI (visualisasi terkonteks)
- Buka: **Dashboards** → `CTI Platform — ELK Stack (Final)` (`cti-dashboard-final-v2`)
- Anda boleh memakai seluruh panel: KPI, Timeline, MITRE ATT&CK, Pyramid of Pain, Threat Score/Threat Actor, Peta.
- **Mulai stopwatch** saat dashboard tampil. Sebutkan jawaban Q1–Q4 → **stop stopwatch**.

**Dicatat peneliti:** T_after = ______ detik | Jawaban benar? Q1:__ Q2:__ Q3:__ Q4:__

---

## Kunci Jawaban (RAHASIA — pegangan peneliti)
| Item | Kunci (sesuai data penelitian) |
|------|-------------------------------|
| Jenis serangan | Sesuai skenario yang ditampilkan: **Pemindaian Layanan Jaringan (Nmap/T1046)** / **Brute Force SSH (Hydra/T1110.001)** / **Pemindaian Kerentanan Web (Nikto/T1595.002)** |
| IP sumber | **192.168.56.110** |
| Target | **192.168.56.106** (victim-node) |
| Prioritas/tindakan | Brute force → tinggi, blokir IP sumber; Recon (scan) → sedang, pantau/blokir |
