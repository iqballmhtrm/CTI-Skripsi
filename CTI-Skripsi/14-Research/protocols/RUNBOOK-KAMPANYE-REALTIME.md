# RUNBOOK — Kampanye Data Real-Time (Ambil Ulang Semua Data)
**Untuk:** Muhammad Iqbal Muhtaram (2241720265)
**Tujuan:** Seluruh data penelitian (alert + MTTD/MTTR) berasal dari **satu kampanye segar** yang Anda eksekusi sendiri — provenans tunggal, tanggal tunggal, absah untuk sidang. Mengakhiri semua kejanggalan akibat mencampur data lama (24 Juni) dengan data baru.

> Semua LULUS uji: prasyarat ✅, harness DRY_RUN ✅ (30/30 query ES valid), parser import ✅ (30 dokumen).

---

## PRA-SYARAT (sudah diverifikasi 2026-07-03)
| Item | Status |
|---|---|
| SOC .10, VICTIM .106, ATTACKER .110 online | ✅ |
| SSH SOC→attacker (tanpa password) & SOC→victim | ✅ |
| nmap / hydra / nikto di attacker | ✅ |
| Wordlist `/home/kali/cti_small.txt` (21 baris) | ✅ |
| `cti-unblock.sh` di victim + akun `testuser` | ✅ |
| Skrip: `run_controlled_iterations.sh`, `cti-reset-clean.sh`, `cti-import-mttd.sh` di `/home/iqbal/` | ✅ |

**Sebelum mulai — di VICTIM-NODE** (WAJIB setelah boot):
```bash
sudo systemctl restart suricata filebeat
systemctl is-active suricata filebeat        # harus: active active
```

---

## 3 LANGKAH (semua dijalankan di SOC-SERVER)

Ganti `<ESPASS>` dengan password elastic Anda.

### Langkah 1 — Kosongkan data lama
```bash
cd /home/iqbal
./cti-reset-clean.sh <ESPASS>
# ketik: YA  (untuk konfirmasi)
```
Menghapus `cti-research-alerts-iqbal` + `cti-mttd-mttr-iqbal` & mengarsipkan folder run lama. Dashboard akan kosong sementara — itu benar.

### Langkah 2 — Jalankan kampanye real-time (30 iterasi)
```bash
./run_controlled_iterations.sh <ESPASS>
```
- Otomatis: 10 Nmap + 10 Hydra + 10 Nikto, target 192.168.56.106.
- Tiap iterasi: mengukur **T0** (serangan), **T1** (alert masuk ES), **T2** (Wazuh blokir) → MTTD/MTTR real-time.
- **Durasi ±30–40 menit** (ada jeda 60 dtk antar-iterasi agar threshold rule reset). Biarkan berjalan; jangan tutup terminal.
- Hasil ditulis ke `research-archive/2026-06-21_controlled-run/iterations.csv`.
- Saat berjalan, buka dashboard → panel Timeline/MITRE/Distribusi terisi **live**.

### Langkah 3 — Import metrik MTTD/MTTR ke dashboard
```bash
./cti-import-mttd.sh <ESPASS>
```
Membaca `iterations.csv` → mengisi `cti-mttd-mttr-iqbal`. Menampilkan verifikasi (iterasi, avg MTTD, avg MTTR).

---

## SETELAH SELESAI
- Buka **dashboard** → rentang waktu **Today** / **Last 24 hours** (karena SEMUA data kini bertanggal hari ini — tidak perlu 90 hari lagi).
- Periksa seluruh 5 layer terisi:
  - Layer 1 KPI: Total Alert, MTTD, MTTR, Iterasi (30), Detection Rate.
  - Layer 2 Timeline & Distribusi.
  - Layer 3 MITRE / Pyramid / Validasi.
  - Layer 4 MTTD & MTTR per skenario.
  - Layer 5 Threat Actor & Peta.
- Screenshot untuk lampiran skripsi.

## CATATAN ILMIAH
- **MTTR nmap kosong itu BENAR** — port scanning (recon) tidak dimitigasi otomatis; hanya hydra & nikto (level 10) yang diblokir Wazuh. Ini justru menunjukkan sistem merespons selektif sesuai tingkat bahaya.
- Angka MTTD/MTTR baru mungkin sedikit berbeda dari 24 Juni (mis. 1,9 vs 2,1 dtk) — **itu wajar & sah**; itu hasil pengukuran nyata Anda sendiri.
- Bila 1–2 iterasi berstatus `NO_DETECT`: ulangi hanya bila perlu, atau catat apa adanya (kejujuran data). Biasanya karena Filebeat/Suricata belum siap → pastikan Langkah "restart suricata filebeat" sudah dilakukan.

## TROUBLESHOOTING
| Gejala | Solusi |
|---|---|
| Banyak `NO_DETECT` | Di victim: `sudo systemctl restart suricata filebeat`; ulang Langkah 2 |
| Hydra selalu `NO_MITIG` | Normal bila blokir belum aktif; cek `sudo systemctl is-active wazuh-manager` di SOC |
| Import "errors: true" | Cek path CSV; jalankan `./cti-import-mttd.sh <ESPASS> <path/iterations.csv>` |
| Dashboard tetap kosong | Set rentang **Today**, klik Refresh; hard-refresh browser (Ctrl+Shift+R) |
