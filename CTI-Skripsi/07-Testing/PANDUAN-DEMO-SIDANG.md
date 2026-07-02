# PANDUAN DEMO SIDANG — SOC ELK Stack CTI
**Untuk:** Muhammad Iqbal Muhtaram (2241720265) | Dipakai saat presentasi/sidang

> Ikuti berurutan. Semua perintah diketik di terminal masing-masing VM.
> Kredensial: SOC/Victim `iqbal` · Attacker `kali/kali` (sudo password sama).

---

## A. PERSIAPAN (5–10 menit sebelum mulai)

**1. Nyalakan 3 VM berurutan** (VirtualBox):
1. `SOC-SERVER` → tunggu ±2 menit (ELK berat)
2. `VICTIM-NODE`
3. `ATTACKER-NODE`

**2. Di VICTIM-NODE — pastikan sensor siap (PENTING):**
```bash
sudo systemctl restart suricata filebeat
systemctl is-active suricata filebeat        # harus: active active
```
> Langkah ini WAJIB setelah boot agar Suricata memuat ulang rules & Filebeat
> menyambung ke SOC. Tanpa ini, sebagian serangan bisa tak terdeteksi.

**3. Di SOC-SERVER — pastikan semua service jalan:**
```bash
systemctl is-active elasticsearch kibana logstash filebeat wazuh-manager
# harus: active x5
```

**4. Buka Dashboard di browser** (laptop host):
- `http://192.168.56.10:5601` → menu **Dashboards** → **"CTI Platform — ELK Stack (Final)"**
- Set rentang waktu **Last 90 days**, klik **Refresh** → seluruh panel harus berisi
  (KPI, Timeline, MITRE, Pyramid, MTTD/MTTR, Threat Actor, Peta)
- (Opsional) aktifkan auto-refresh 5 detik lewat ikon jam.

**5. Buka channel Telegram** "NETWORK SECURITY INCIDENT REPORTING" (untuk lihat laporan otomatis).

**6. Di ATTACKER-NODE — verifikasi IP & tools:**
```bash
ip -4 addr show eth1 | grep 192.168.56.110    # harus muncul .110
command -v nmap hydra nikto                     # ketiganya ada
```

---

## B. EKSEKUSI DEMO (target = VICTIM 192.168.56.106)

Jalankan dari **ATTACKER-NODE**. Beri jeda ±10 detik antar skenario agar penguji melihat dashboard ter-update.

**Skenario 1 — Port Scanning (Nmap → MITRE T1046):**
```bash
sudo nmap -sS -T4 -p 1-1000 192.168.56.106
```

**Skenario 2 — SSH Brute Force (Hydra → MITRE T1110.001):**
```bash
# wordlist singkat
printf 'admin\nroot\n123456\npassword\n123123\ntoor\nletmein\nqwerty\ntest\nkali\n' > /tmp/wl.txt
hydra -l root -P /tmp/wl.txt -t 8 ssh://192.168.56.106
```

**Skenario 3 — Web Vulnerability Scan (Nikto → MITRE T1595.002):**
```bash
nikto -h http://192.168.56.106
```

---

## C. YANG DITUNJUKKAN KE PENGUJI (narasi)

Setelah tiap serangan, tunjuk dashboard (auto-refresh):
- **Layer 1** — "Total Alert" & KPI bertambah; **Detection Rate 100%**.
- **Layer 2** — Timeline memunculkan event baru; Distribusi per skenario ber-update.
- **Layer 3** — MITRE ATT&CK (T1046/T1110.001/T1595.002), Pyramid of Pain (TTPs), Validasi Skenario.
- **Layer 4** — MTTD & MTTR (kecepatan deteksi ±2 dtk, respons ±4 dtk).
- **Layer 5** — Threat Actor (IP .110) & Peta asal serangan.
- **Telegram** — untuk Hydra (level 10), muncul **laporan insiden otomatis** berbahasa awam + IP diblokir Wazuh.

Narasi kunci: *"Sistem mengubah log mentah menjadi keputusan — analis langsung tahu apa, seberapa bahaya, teknik apa, dan sistem meresponsnya otomatis."*

---

## D. TROUBLESHOOTING CEPAT

| Gejala | Solusi |
|--------|--------|
| Panel "No results" | Pastikan rentang waktu **Last 90 days**, klik Refresh |
| Serangan tak muncul di dashboard | Di VICTIM: `sudo systemctl restart suricata filebeat`; ulangi serangan |
| Hydra/Nikto tak terdeteksi | Pastikan service victim aktif (SSH:22 & Apache:80 hidup): `systemctl is-active ssh apache2` di victim |
| Dashboard lambat | Kurangi rentang waktu; matikan auto-refresh saat menjelaskan |
| Ingin data bersih (hanya hasil 30 iterasi) | Cukup tampilkan dashboard tanpa menjalankan serangan baru |

---

## E. CATATAN PENTING
- **Hasil penelitian (30 iterasi, MTTD/MTTR, deteksi 100%) sudah tersimpan permanen** di dashboard — valid untuk sidang tanpa perlu serangan live.
- Serangan live hanyalah **demonstrasi kemampuan real-time** (nilai tambah).
- Untuk **Tahap 2 (uji responden)**, lihat `14-Research/tahap2-uji-responden/`.
