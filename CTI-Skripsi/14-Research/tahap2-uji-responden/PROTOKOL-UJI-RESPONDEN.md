# PROTOKOL UJI RESPONDEN (TAHAP 2) — Efektivitas Visualisasi Before-After

**Penelitian:** Optimisasi Visualisasi Data Log dan Alert Siber Melalui Dashboard ELK Stack untuk Mendukung Pengambilan Keputusan Operasional CTI
**Peneliti:** Muhammad Iqbal Muhtaram (2241720265) — Politeknik Negeri Malang
**Acuan naskah:** DRAFT-SKRIPSI-FINAL §3.7 (Partisipan & Evaluasi Pengambil Keputusan)

> Tahap 2 melengkapi Tahap 1 (kinerja sistem otomatis). Tahap 2 membuktikan
> bagian inti judul: **apakah visualisasi (Dashboard CTI) mengoptimalkan
> kecepatan & kualitas keputusan analis dibanding data mentah.** Instrumen ini
> siap dijalankan; sistem TIDAK diubah.

---

## 1. Tujuan
Mengukur secara empiris efektivitas Dashboard CTI dalam mendukung pengambilan keputusan operasional, dengan membandingkan dua kondisi pada responden yang sama:
- **Before** — analis menelaah bukti serangan melalui **Kibana Discover** (tabel/JSON mentah).
- **After** — analis menelaah insiden yang sama melalui **Dashboard CTI `cti-dashboard-final-v2`** (visualisasi terkonteks: MITRE, Pyramid, Threat Score, Timeline).

## 2. Partisipan
- **Jumlah:** 10 responden.
- **Komposisi:** 5 praktisi TI + 5 mahasiswa program studi terkait (untuk menilai konsistensi lintas tingkat pengalaman).
- **Kriteria:** memahami dasar keamanan jaringan; belum pernah melihat dashboard penelitian ini sebelumnya (menghindari bias familiarity).

## 3. Variabel & Data yang Dicatat
| Variabel | Definisi | Cara ukur |
|----------|----------|-----------|
| **T_before** | Waktu identifikasi serangan pada kondisi Before (detik) | Stopwatch, dari mulai membuka Discover hingga responden menyatakan jawaban |
| **T_after** | Waktu identifikasi serangan pada kondisi After (detik) | Stopwatch, dari mulai membuka Dashboard hingga responden menyatakan jawaban |
| **Δ (penurunan)** | T_before − T_after (detik) dan persentase | Dihitung |
| **Akurasi jawaban** | Benar/salah identifikasi jenis & sumber serangan | Kunci jawaban peneliti |
| **Skor kuesioner** | 5 butir skala Likert 1–5 (lihat KUESIONER) | Kuesioner After |

## 4. Kondisi Uji (kontrol bias)
- **Counterbalancing:** untuk mencegah *learning effect*, urutan skenario diacak antar responden, tetapi kondisi **Before selalu mendahului After** pada skenario yang **berbeda** namun setara tingkat kesulitannya (mis. Before pakai skenario Nmap, After pakai skenario Hydra) — ATAU gunakan jeda + dataset berbeda hari agar insiden tidak dihafal. (Peneliti menetapkan salah satu; catat pilihannya.)
- **Lingkungan identik:** perangkat, resolusi layar, dan pencahayaan sama untuk semua responden.
- **Tanpa intervensi:** peneliti tidak membimbing selama pengukuran waktu.

## 5. Prosedur (per responden, ±20 menit)
1. **Pembukaan (2')** — jelaskan tujuan, minta persetujuan (informed consent), isi data demografi (peran, pengalaman).
2. **Briefing tugas (1')** — bacakan Lembar Tugas (lihat LEMBAR-TUGAS-RESPONDEN).
3. **Kondisi BEFORE (≤5')** — buka **Kibana Discover** (`http://192.168.56.10:5601` → Discover, data view `cti-research-alerts-iqbal`). Mulai stopwatch. Responden mencari: (a) jenis serangan, (b) IP sumber, (c) target. Catat **T_before** & jawaban.
4. **Kondisi AFTER (≤5')** — buka **Dashboard CTI** (`cti-dashboard-final-v2`). Mulai stopwatch. Responden mencari hal yang sama. Catat **T_after** & jawaban.
5. **Kuesioner (3')** — responden mengisi 5 butir Likert + komentar terbuka.
6. **Penutup (1')** — terima kasih, simpan lembar.

## 6. Teknik Analisis Data (acuan §3.8 naskah)
- **Deskriptif:** rata-rata & simpangan baku T_before, T_after, Δ, dan skor Likert per butir; pisahkan kelompok praktisi vs mahasiswa.
- **Uji beda:** **Paired-sample t-test** (atau **Wilcoxon signed-rank** bila data tidak normal) atas pasangan (T_before, T_after) untuk menguji H0: tidak ada perbedaan waktu identifikasi.
- **Efektivitas:** persentase penurunan waktu rata-rata = (mean T_before − mean T_after) / mean T_before × 100%.
- **Reliabilitas kuesioner:** Cronbach's Alpha atas 5 butir Likert.
- **Interpretasi:** kaitkan dengan klaim "Optimisasi Visualisasi mendukung pengambilan keputusan".

## 7. Etika
- Informed consent tertulis; data responden dianonimkan (kode R01–R10).
- Tidak ada risiko; partisipasi sukarela; data hanya untuk penelitian.

## 8. Luaran Tahap 2 (untuk Bab Hasil)
- Tabel rekap T_before/T_after/Δ per responden (FORMAT-REKAP-DATA).
- Hasil uji statistik (t-test/Wilcoxon) + persentase penurunan.
- Skor kuesioner + Cronbach's Alpha.
- Narasi: pembuktian empiris efektivitas dashboard terhadap keputusan analis.
