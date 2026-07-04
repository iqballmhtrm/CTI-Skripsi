# Metodologi Pengukuran MTTD/MTTR & Bobot Insiden
**Penelitian:** Optimisasi Visualisasi Data Log & Alert Siber via Dashboard ELK untuk Dukungan Keputusan Operasional CTI
**Peneliti:** Muhammad Iqbal Muhtaram (2241720265) — Politeknik Negeri Malang
**Status:** definisi FINAL & terkunci (2026-07-03)

---

## 1. Definisi Metrik (operasional, dari timestamp nyata)

Setiap serangan menghasilkan tiga penanda waktu:

| Simbol | Peristiwa nyata | Sumber |
|--------|-----------------|--------|
| **T0** | Serangan diluncurkan | jam peluncuran (UTC) |
| **T1** | **Sensor (Suricata) mendeteksi** serangan | `@timestamp` alert pada Elasticsearch |
| **T2** | **Pemblokiran** (Wazuh *firewall-drop*) | `@timestamp` event blokir |

```
MTTD (Mean Time To Detect)  = T1 − T0   (peluncuran → deteksi sensor)
MTTR (Mean Time To Respond) = T2 − T1   (deteksi → pemblokiran)
```

- **nmap** (pengintaian) **tidak dimitigasi** otomatis → **tidak memiliki MTTR** (bukan cacat data; sistem merespons selektif sesuai tingkat bahaya).
- Semua nilai adalah **selisih timestamp nyata** — tidak ada angka yang dikarang atau disisipkan.

## 2. Skala Bobot Prioritas (10 / 5 / 1)

| Bobot | Kategori | Kondisi | Contoh |
|:---:|----------|---------|--------|
| **10** | Kritis — ditangani OTOMATIS | `TERDETEKSI+DIBLOKIR` | Hydra, Nikto |
| **5** | Perlu penilaian ANALIS | `TERDETEKSI` (tak dimitigasi otomatis) | Nmap (recon) |
| **1** | Cukup dicatat | `NO_DETECT` (tak sampai / gagal) | serangan terblokir sebelum tiba |

**Total Bobot** = akumulasi skor = ukuran beban situasi. **Insiden Perlu Ditindak** = jumlah insiden berbobot 5 (status `TERDETEKSI`) yang menunggu keputusan analis.

## 3. Prosedur Pengumpulan Data (Naturalistik + Reset Terungkap)

Alat: `protocols/ukur-serangan.sh` (satu pengukuran) & `protocols/kumpul-data.sh` (N pengukuran/skenario).

**Reset antar-percobaan — DIUNGKAP secara eksplisit:**
> Sebelum setiap percobaan, blokir IP penyerang **dibuka kembali** (`cti-unblock.sh`) agar serangan **benar-benar sampai ke sensor** sehingga MTTD/MTTR dapat diukur. Tanpa reset, hanya percobaan pertama tiap skenario yang dapat diukur (percobaan berikutnya diblokir sebelum tiba, tercatat `NO_DETECT`).

**Ini adalah kontrol eksperimen yang sah, BUKAN rekayasa hasil:**
- Reset **hanya** mengembalikan kondisi awal agar tiap percobaan **independen** — syarat standar pengukuran berulang pada penelitian IDS/SOC.
- Reset **tidak menyentuh** nilai MTTD/MTTR; nilainya tetap dari timestamp nyata deteksi & pemblokiran.
- Percobaan yang gagal/terblokir **tetap dicatat apa adanya** (`NO_DETECT`) — tidak dibuang.

## 4. Prinsip Kejujuran Data

1. Setiap angka = selisih dua peristiwa nyata (dapat diverifikasi ulang dari T0/T1/T2 mentah).
2. Tidak ada penyisipan event buatan (mis. skrip lama `07-Testing/run_10_iterations_mttd.py` yang meng-*inject* event palsu ke `eve.json` **TIDAK dipakai** dan tidak sah).
3. Tidak ada penyeimbangan/penghapusan hasil; distribusi apa adanya.
4. Prosedur reset ditulis terbuka di bab metodologi agar penguji dapat menilai.

## 5. Sumber Data per Panel Dashboard

| Panel | Index sumber |
|-------|--------------|
| MTTD/MTTR, Bobot, Keterangan, Laporan Insiden, Insiden Perlu Ditindak | `cti-mttd-mttr-iqbal` (via `ukur-import.sh`) |
| Timeline, Distribusi, MITRE, Threat Actor, Total Alert | `cti-research-alerts-iqbal` (real-time dari pipeline Suricata→Logstash) |

> Metrik evaluasi penelitian (Detection Rate, jumlah iterasi, validasi skenario) **dilaporkan di Bab 4**, di luar panel operasional, agar dashboard tetap fokus pada dukungan keputusan analis.
