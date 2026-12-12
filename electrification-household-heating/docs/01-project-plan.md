# Project Plan dan Milestone

**Durasi rencana:** 12 minggu. **Tanggal mulai (asumsi):** Senin, 14 Desember 2026. Ubah tanggal di tabel dan di `scripts/setup_github.sh` bila jadwal berbeda.
**Strategi:** bangun **"walking skeleton"** secepat mungkin (versi paling sederhana dari seluruh rantai: cuaca → rumah → pemanas → KPI), lalu perkaya model sedikit demi sedikit. Dengan begitu risiko integrasi muncul di minggu 4, bukan di minggu 11.

## Ringkasan milestone

| # | Milestone | Minggu | Hasil utama (deliverable) | Gate (syarat lanjut) |
|---|---|:---:|---|---|
| **M0** | Kickoff dan Setup | 1 | Repo siap, team charter disetujui, pemetaan tugas resmi, keputusan asumsi dasar | Ketiga anggota bisa menjalankan MATLAB + Simscape |
| **M1** | Fondasi Model | 2-3 | Rumah v0.1 (lumped), pemanas v0.1 (ideal), stub integrasi, **interface contract v1.0 dibekukan** | Kontrak disetujui ketiganya |
| **M2** | Walking Skeleton | 4 | Simulasi loop tertutup sederhana jalan end-to-end + `compute_kpis` menghasilkan angka | Satu skrip menjalankan seluruh rantai |
| **M3** | Model Detail | 5-7 | Rumah v1.0 (konduksi, konveksi, radiasi, inersia, infiltrasi), pemanas v1.0 (storage radiator, heat pump, kontrol) | Tiap model lulus uji validasinya sendiri-sendiri |
| **M4** | Integrasi dan Skenario | 8-9 | Model terintegrasi, matriks skenario terjalankan, hasil validasi V1-V7 | Semua skenario Must selesai tanpa error |
| **M5** | Analisis dan Rekomendasi | 10-11 | Grafik efisiensi harian dan tahunan, sensitivitas, draf rekomendasi, draf laporan | Draf lengkap sudah di-review rekan |
| **M6** | Finalisasi | 12 | Laporan final, demo, rilis `v1.0`, uji reproduksi dari clone baru | Rilis diterima oleh pembimbing |

```mermaid
gantt
    title Rencana 12 minggu (ubah tanggal sesuai jadwal)
    dateFormat  YYYY-MM-DD
    axisFormat  %d %b
    section Semua
    M0 Kickoff dan Setup          :m0, 2026-12-14, 7d
    section Peran 1 Rumah
    Rumah v0.1 (lumped)           :h1, 2026-12-21, 14d
    Rumah v1.0 (detail)           :h2, 2027-01-11, 21d
    section Peran 2 Pemanas
    Pemanas v0.1 + data COP       :p1, 2026-12-21, 14d
    Pemanas v1.0 (radiator, HP)   :p2, 2027-01-11, 21d
    section Peran 3 Integrator / PM
    Stub + kontrak antarmuka      :i1, 2026-12-21, 14d
    Walking skeleton              :crit, i2, 2027-01-04, 7d
    Integrasi + skenario          :i3, 2027-02-01, 14d
    Analisis + rekomendasi        :i4, 2027-02-15, 14d
    Finalisasi + rilis            :crit, i5, 2027-03-01, 7d
```

## Detail per milestone

### M0 - Kickoff dan Setup (Minggu 1)
**Tujuan:** semua orang punya lingkungan kerja yang sama dan paham tujuannya.
- Repo dibuat, `main` diproteksi, dua rekan diundang
- `docs/00-team-charter.md` diisi dan disetujui
- Setiap anggota menjalankan `ver` di MATLAB dan mengonfirmasi Simulink + Simscape tersedia
- Daftar tugas resmi dipetakan di `docs/06-official-task-mapping.md`
- Keputusan asumsi dasar dicatat di `docs/decision-log.md`: tipe rumah acuan (luas, insulasi), teknologi pemanas yang dibandingkan, sumber data cuaca
- Draf interface contract v0.1
- `scripts/setup_github.sh` dijalankan (label, milestone, issue awal)

**Exit criteria:** charter disetujui, semua bisa membuka dan menjalankan model Simscape contoh.

### M1 - Fondasi Model (Minggu 2-3)
| Peran | Tugas |
|---|---|
| Rumah | Model satu-zona *lumped* (hambatan termal `R` dan kapasitas `C`), input suhu luar konstan |
| Pemanas | Blok pemanas ideal + hitung `P_elec` (resistif, COP = 1); kumpulkan data kurva COP heat pump dan spesifikasi storage radiator |
| Integrator | Stub: sumber cuaca, termostat sederhana, logger; **membekukan kontrak antarmuka v1.0** |

**Exit criteria:** kontrak v1.0 disetujui; tiap model bisa jalan sendiri dengan stub.

### M2 - Walking Skeleton (Minggu 4)
- Integrator menyatukan rumah v0.1 + pemanas ideal + termostat, simulasi 1 hari berjalan
- `analysis/compute_kpis.m` menghasilkan energi, COP, dan ketidaknyamanan
- Peran 1 menjalankan uji V2 dan V3, Peran 2 menjalankan V4
- **Cross-review #1**

**Exit criteria:** satu perintah menjalankan seluruh rantai dan menghasilkan KPI. Jika ini gagal, **berhenti menambah fitur** sampai beres.

### M3 - Model Detail (Minggu 5-7)
| Peran | Tugas |
|---|---|
| Rumah | Dinding berlapis (konduksi), konveksi dan radiasi (interior dan eksterior), jendela, infiltrasi/ventilasi, perolehan matahari dan internal, inersia termal. *Could:* multi-zona |
| Pemanas | Storage radiator (pengisian malam, pelepasan siang), heat pump (COP vs suhu luar, batas kapasitas), logika kontrol (histeresis, jadwal) |
| Integrator | Bungkus blok menjadi subsystem/library bertopeng, definisi matriks skenario, kerangka skrip penjalan skenario, **cek tengah jalan** |

**Exit criteria:** setiap model lulus uji validasi miliknya sendiri; blok tersimpan modular dengan antarmuka sesuai kontrak.

### M4 - Integrasi dan Skenario (Minggu 8-9)
- Model detail digabung, solver dan `MaxStep` disetel
- Matriks skenario dijalankan: **hari musim dingin tipikal** dan **profil tahunan**, beberapa tingkat insulasi, setiap teknologi pemanas
- Uji validasi V1-V7 dijalankan dan dilaporkan
- **Cross-review #2**
- Peran 1 dan 2 mendukung debugging integrasi (dibatasi waktu, lewat issue)

**Exit criteria:** semua skenario prioritas Must selesai tanpa error dan bisa diulang.

### M5 - Analisis dan Rekomendasi (Minggu 10-11)
- KPI dan grafik: efisiensi harian dan tahunan, energi, COP, beban puncak, ketidaknyamanan
- Analisis sensitivitas (insulasi, setpoint, cuaca)
- Rekomendasi untuk **Individu, Industri, Pemerintah** (`docs/05-recommendations-outline.md`)
- Draf laporan lengkap, di-review silang

**Exit criteria:** setiap rekomendasi punya bukti (grafik atau angka) dan batasan yang jelas.

### M6 - Finalisasi (Minggu 12)
- Laporan final, presentasi atau video demo
- Uji reproduksi: clone baru, jalankan skrip utama, angka sama
- README hasil dirapikan, rilis `v1.0` (GitHub Release)
- Retrospektif tim 30 menit

## Aturan penjagaan jadwal
1. **Buffer:** minggu 12 sengaja ringan; milestone M2 adalah titik risiko terbesar, jangan dilewati.
2. **Potong lingkup lebih awal.** Jika sebuah milestone mundur > 3 hari kerja, tugas *Could* dipotong lebih dulu, lalu *Should* (lihat charter bagian 7).
3. **Kemajuan diukur dari yang berjalan**, bukan dari "hampir selesai": tugas selesai hanya jika memenuhi Definition of Done.
4. **Gate review** di akhir tiap milestone memakai `docs/templates/milestone-review.md`: lanjut, lanjut dengan syarat, atau tahan.

## Tracking
Gunakan **GitHub Milestones** (M0-M6) dan **Issues**. Buat otomatis dengan `scripts/setup_github.sh`. Opsional: buat *GitHub Project* (board) dengan kolom `Todo / Doing / In review / Done` dan hubungkan ke issue.
