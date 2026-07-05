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

## 6. Mengapa MTTD/MTTR Diukur pada Serangan Terkendali (Justifikasi untuk Penguji)

**Pertanyaan yang wajar muncul:** "Mengapa MTTD/MTTR tercatat *per pengukuran* dan bukan otomatis *setiap ada serangan*?"

### 6.1 Satu pengukuran = satu serangan NYATA
Setiap iterasi pengukuran **meluncurkan satu serangan sungguhan** (nmap/hydra/nikto asli dari host penyerang), bukan penyisipan angka. Jadi "per iterasi" dan "per serangan" adalah hal yang **sama** — N iterasi berarti N serangan nyata yang terukur. Tidak ada data yang dikarang.

### 6.2 Sistem memiliki DUA lapisan dengan pemicu berbeda (sengaja)

| Lapisan | Sumber data | Pemicu | Yang dijawab |
|---------|-------------|--------|--------------|
| **Operasional (real-time)** | `cti-research-alerts-iqbal` | **Otomatis, setiap serangan** (termasuk organik) | "Apa yang sedang terjadi?" — Total Alert, Timeline, Threat Actor, MITRE |
| **Pengukuran kinerja** | `cti-mttd-mttr-iqbal` | Serangan **terkendali** (T0 diketahui) | "Seberapa cepat sistem mendeteksi & merespons?" — MTTD, MTTR, bobot |

Lapisan operasional **tetap bereaksi terhadap setiap serangan** secara otomatis. Yang memerlukan kondisi terkendali hanyalah **pengukuran kinerja**.

### 6.3 Alasan fundamental: MTTD memerlukan T0 sebagai *ground-truth*
Definisi terkunci: **MTTD = T1 − T0**, dengan **T0 = detik peluncuran serangan**.

- T0 hanya **dapat diketahui secara pasti bila peneliti sendiri yang meluncurkan** serangan.
- Untuk penyerang **organik/acak**, waktu mulai serangan **tidak pernah diketahui** oleh sistem (yang terekam hanyalah *saat alert muncul*, bukan *saat serangan dimulai*).
- Menghitung MTTD tanpa T0 yang sahih akan **memaksa mengarang titik awal** — justru melanggar prinsip kejujuran data (Bagian 4).

Karena itu, mengukur MTTD melalui **serangan terkendali dengan T0 tercatat** adalah **prosedur baku pada penelitian IDS/SOC**, bukan kelemahan sistem — melainkan syarat agar angka MTTD **valid dan dapat direplikasi penguji**.

### 6.4 Catatan: MTTR secara teknis bisa otomatis, MTTD tidak
- **MTTR = T2 − T1** = (waktu blokir) − (waktu deteksi). Keduanya **timestamp nyata di Elasticsearch**, sehingga MTTR *bisa* dihitung otomatis untuk setiap serangan (bahkan organik) tanpa T0.
- **MTTD tetap memerlukan T0** sehingga tak dapat diotomasi untuk serangan organik.
- Demi **konsistensi satu kerangka pengukuran** (MTTD dan MTTR dilaporkan dari populasi serangan yang sama), penelitian ini memilih **mengukur keduanya pada serangan terkendali**. Opsi menambah "MTTR operasional otomatis" tetap terbuka bila diperlukan sebagai pelengkap.

### 6.5 Ringkasan sikap (untuk kalimat pembelaan sidang)
> Sistem membedakan **kesadaran situasional** (otomatis, setiap serangan → dashboard operasional) dari **pengukuran kinerja deteksi–respons** (serangan terkendali dengan T0 tercatat). Pemisahan ini **disengaja dan sesuai kaidah ilmiah**: MTTD hanya bermakna bila titik awal serangan (T0) diketahui pasti, dan itu hanya terpenuhi pada serangan terkendali. Setiap serangan terkendali tetap **serangan nyata**, nilainya berasal dari **selisih timestamp asli**, dan hasil yang gagal terdeteksi pun **dicatat apa adanya**.

## 7. Deteksi Hibrida NIDS + HIDS (bukti integrasi & korelasi)

Sesuai RM1/Tujuan-1 (integrasi HIDS *Wazuh* + NIDS *Suricata*) dan Tujuan-2 (korelasi event), serangan **SSH Brute Force** yang sama dibuktikan terdeteksi oleh **dua sensor heterogen**:

| Sensor | Level | Sumber | Contoh deteksi | Jumlah (batch validasi) |
|--------|-------|--------|----------------|:---:|
| **NIDS (Suricata)** | Jaringan | `eve.json` (SID 1000020) | pola trafik SSH brute (ambang 5/60s) | 8 alert |
| **HIDS (Wazuh)** | Host | `/var/log/auth.log` | `sshd: brute force…`, `authentication failed`, `PAM: User login failed` | 63 alert |

- Deteksi HIDS dinormalkan oleh `protocols/hids-import.sh` ke index **`cti-hids-iqbal`** (durabel), field `sensor="HIDS"`, `attack_type="hydra"`, MITRE **T1110.001** (Credential Access). Filter: `location=/var/log/auth.log` + `rule.groups ∈ {authentication_failed, authentication_failures}` + `data.srcip` ada (mengecualikan login sukses/sesi ditutup).
- Alert NIDS ditandai `sensor="NIDS"` (idempoten via importer). Panel **"Deteksi per Sensor (NIDS vs HIDS)"** memakai index-pattern gabungan `cti-research-alerts-iqbal,cti-hids-iqbal`.
- **Nilai riset:** menegaskan **heterogenitas data teratasi** (satu dashboard, dua sumber) dan **korelasi lintas-sensor** — serangan tunggal tampak dari sudut jaringan *dan* host, memperkuat keyakinan analis (mengurangi *false confidence* deteksi sepihak).
- Semua angka = **hitung nyata** dari log Wazuh/Suricata; tak ada penyisipan. Arsitektur memakai **index + importer terpisah** (tanpa mengubah pipeline produksi) demi stabilitas.

## 8. Mode "IP Bergilir" — Skenario Banyak Penyerang (opsional, lebih realistis)

Selain metode **satu-penyerang + reset-terungkap** (Bagian 3), tersedia mode **IP-bergilir**: **tiap serangan datang dari alamat IP sumber yang berbeda** (192.168.56.111–230), sehingga menyerupai **banyak penyerang** (mis. botnet).

**Cara teknis (tanpa mengubah tool serangan):**
- Tiap serangan dijalankan di dalam **`ip netns` (network namespace)** dengan antarmuka **`ipvlan` mode L2** (`protocols/atk-ns.sh` di Kali). ipvlan memakai **MAC induk yang sama** sehingga lolos filter jaringan host-only VirtualBox — nmap/hydra/nikto **asli** berjalan di dalam namespace memakai IP unik itu sebagai sumber.
- Pengukur `protocols/ukur-bergilir.sh` (di SOC) memberi IP bergilir, mencatat T0, meluncurkan serangan, lalu **query T1/T2 yang difilter per IP unik** (`src_ip=IP` untuk deteksi, `data.srcip=IP` untuk blokir). `protocols/kumpul-bergilir.sh` menjalankan N/skenario + impor otomatis.

**Keunggulan ilmiah dibanding auto-unblock:**
- **Blokir Wazuh tetap BERMAKNA** — tiap IP diblokir **independen**; MTTR terukur nyata **tanpa** membatalkan blokir. (Auto-unblock membatalkan respons → MTTR jadi tak sahih; mode ini menghindarinya.)
- **Tanpa reset/unblock antar-serangan** — karena serangan berikutnya memakai IP baru yang belum diblokir.
- **Threat Actor menampilkan banyak IP** → visual lebih kaya & realistis.
- Korelasi blokir↔deteksi menjadi **bersih** (dipasangkan lewat IP unik), membuka jalan MTTR-otomatis yang sahih.

**Bukti uji (batch validasi 6 serangan, 6 IP .111–.116):** tiap IP terdeteksi & (untuk hydra/nikto) diblokir sendiri-sendiri; MTTD/MTTR terukur per-IP; Threat Actor menampilkan 6 penyerang berbeda.

> **Catatan lingkup:** mode ini mengubah skenario menjadi **banyak penyerang** — bila dipakai untuk skripsi, Batasan Bab 1 perlu menyebutkannya. Untuk skenario **satu-penyerang terkendali** (Batasan saat ini), metode reset-terungkap (Bagian 3) sudah sah. IP-bergilir adalah **peningkatan realisme opsional**.
