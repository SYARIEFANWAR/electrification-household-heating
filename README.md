# Electrification of Household Heating (Simscape)

Pemodelan dan simulasi **rumah tinggal yang dipanaskan secara listrik** di MATLAB / Simulink / Simscape: model termal rumah, model sistem pemanas listrik (mis. storage radiator dan heat pump), analisis efisiensi harian dan tahunan, serta rekomendasi untuk **individu, industri, dan pemerintah**.

Proyek ini mengacu pada proyek **Electrification of Household Heating** di [MATLAB and Simulink Challenge Project Hub](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Electrification%20of%20Household%20Heating).

![Gambaran sistem: rumah, kehilangan panas, pemanas listrik, dan jaringan listrik](electrification-household-heating/docs/images/hero-concept.png)

*Ilustrasi konsep, bukan hasil simulasi.*

**Project Manager:** Syarief Choirul Anwar

---

## Apa yang kami modelkan

Rumah kehilangan panas lewat dinding, jendela, atap, dan infiltrasi udara, dan mendapat panas dari pemanas, matahari, serta aktivitas penghuni. Pertanyaan kami: **teknologi pemanas listrik mana yang paling efisien, dan seberapa baik rumah menahan panasnya?**

### Rumah sebagai rangkaian listrik

Rumah disederhanakan menjadi jaringan RC: suhu = tegangan, aliran panas = arus, massa termal = kapasitor.

![Jaringan RC model termal rumah](electrification-household-heating/docs/images/house-rc-network.png)

### Tiga teknologi pemanas

![Perbandingan resistif, storage radiator, dan heat pump](electrification-household-heating/docs/images/heater-technologies.png)

### Arsitektur model

![Arsitektur model dan pemilik tiap bagian](electrification-household-heating/docs/images/architecture.png)

*Semua gambar di bagian ini adalah ilustrasi konsep. Sumber SVG ada di [`docs/images/src/`](electrification-household-heating/docs/images/src/).*

## Tim dan peran

| Peran | Nama | Fokus | Deliverable |
|---|---|---|---|
| 1. Modeler Termal Rumah | Muhammad Raiz Belyaa | Fisika bangunan di Simscape: konduksi, konveksi, radiasi, inersia | Model rumah yang stabil (`models/house_thermal/`) |
| 2. Modeler Sistem Pemanas | Michael Aditya Patria Wijanarko | Teknologi pemanas listrik, COP, konsumsi | Blok pemanas + perhitungan COP (`models/heating_system/`) |
| 3. Integrator, Analis, **PM** | Syarief Choirul Anwar | Integrasi, validasi, analisis data, rekomendasi, jadwal | Model terintegrasi, grafik efisiensi, rekomendasi (`models/integrated/`, `analysis/`, `docs/`) |

Kepemilikan file: **satu file `.slx` = satu pemilik.** Detail aturan ada di [`electrification-household-heating/docs/00-team-charter.md`](electrification-household-heating/docs/00-team-charter.md).

## Peta jalan (12 minggu)

![Peta jalan 12 minggu dan pembagian kerja](electrification-household-heating/docs/images/roadmap.png)

| Milestone | Minggu | Hasil utama |
|---|:---:|---|
| **M0** Kickoff dan Setup | 1 | Repo, charter, pemetaan tugas resmi, asumsi dasar |
| **M1** Fondasi Model | 2-3 | Rumah v0.1, pemanas v0.1, stub, **kontrak antarmuka v1.0** |
| **M2** Walking Skeleton | 4 | Simulasi loop tertutup end-to-end + KPI pertama |
| **M3** Model Detail | 5-7 | Rumah v1.0, pemanas v1.0 (storage radiator, heat pump) |
| **M4** Integrasi dan Skenario | 8-9 | Model terintegrasi, matriks skenario, validasi V1-V7 |
| **M5** Analisis dan Rekomendasi | 10-11 | Efisiensi harian dan tahunan, sensitivitas, draf laporan |
| **M6** Finalisasi | 12 | Laporan, demo, rilis `v1.0`, uji reproduksi |

Rincian, gate review, dan Gantt: [`electrification-household-heating/docs/01-project-plan.md`](electrification-household-heating/docs/01-project-plan.md).

### Status

- [ ] M0 Kickoff dan Setup
- [ ] M1 Fondasi Model
- [ ] M2 Walking Skeleton
- [ ] M3 Model Detail
- [ ] M4 Integrasi dan Skenario
- [ ] M5 Analisis dan Rekomendasi
- [ ] M6 Finalisasi dan Rilis

## Cara kerja tim

- **Komunikasi asinkron dulu.** Update harian 1 pesan (sebelum 20.00 WIB), batas respons 24 jam, blocker dilaporkan hari itu juga.
- **Sync mingguan 30 menit** untuk mengunci antarmuka, bukan mengerjakan tugas.
- **Cross-review** di setiap milestone, oleh orang yang bukan pembuatnya.
- **Antarmuka adalah kontrak.** Sinyal, satuan, tanda arah panas, dan sample time ada di [`electrification-household-heating/docs/02-interface-contract.md`](electrification-household-heating/docs/02-interface-contract.md). Perubahan hanya lewat issue *Interface change*.
- **Modular.** Setiap model bisa jalan sendiri dengan stub, jadi tidak ada yang menunggu model lain selesai total.
- **Validasi tren dan relatif**, bukan pencocokan absolut ([`electrification-household-heating/docs/03-validation-plan.md`](electrification-household-heating/docs/03-validation-plan.md)).

### Alur Git

```
main                 selalu bisa dijalankan, hanya lewat Pull Request
 ├─ house/<fitur>    Peran 1
 ├─ heater/<fitur>   Peran 2
 └─ integ/<fitur>    Peran 3
```

Pull Request butuh 1 reviewer yang bukan penulis (template ada di `.github/`). Karena `.slx` berformat biner, jangan pernah mengedit file milik orang lain.

## Memulai (PM, sekali saja)

1. Buat repo kosong di GitHub, lalu push `README.md` dan folder `electrification-household-heating/` ini.
2. Di *Settings → Branches*, proteksi `main` (wajib PR dan 1 review) bila tersedia.
3. Undang kedua rekan. Jika ingin, isi `electrification-household-heating/.github/CODEOWNERS` dengan username mereka (opsional).
4. Buat milestone dan issue awal secara otomatis:

```bash
gh auth login                      # sekali saja
DRY_RUN=1 ./electrification-household-heating/scripts/setup_github.sh   # lihat dulu apa yang akan dibuat
START_DATE=2026-12-14 ./electrification-household-heating/scripts/setup_github.sh
# opsional: tambahkan ASSIGNEE_HOUSE=<username> ASSIGNEE_HEAT=<username> agar issue otomatis ditugaskan
```

Skrip membuat 11 label, 7 milestone (M0-M6) dengan tenggat tiap Jumat, dan 43 issue awal lengkap dengan peran, prioritas (Must / Should / Could), dan Definition of Done. Aman dijalankan ulang: yang sudah ada dilewati. `START_DATE` adalah hari Senin minggu pertama.

5. **Buka [`electrification-household-heating/docs/06-official-task-mapping.md`](electrification-household-heating/docs/06-official-task-mapping.md)** dan cocokkan rencana dengan daftar tugas resmi di halaman proyek MathWorks (Milestone 0).

## Struktur repositori

```
.
├── README.md
└── electrification-household-heating/
    ├── .github/                 # template issue dan PR, CODEOWNERS
    ├── docs/
    │   ├── 00-team-charter.md   # kontrak tim 1 halaman
    │   ├── 01-project-plan.md   # milestone, gate, Gantt
    │   ├── 02-interface-contract.md
    │   ├── 03-validation-plan.md
    │   ├── 04-risk-register.md
    │   ├── 05-recommendations-outline.md
    │   ├── 06-official-task-mapping.md
    │   ├── decision-log.md
    │   ├── images/              # gambar README (PNG) + sumber SVG di src/
    │   └── templates/           # update harian, sync mingguan, milestone review, cross-review
    ├── models/
    │   ├── house_thermal/       # Peran 1
    │   ├── heating_system/      # Peran 2
    │   ├── integrated/          # Peran 3 (stub, model terintegrasi)
    │   └── shared/              # pustaka dan parameter bersama
    ├── analysis/                # compute_kpis.m, skrip skenario dan grafik
    ├── data/                    # cuaca, tarif, data datasheet (dengan sumbernya)
    ├── results/                 # hasil simulasi, validasi, grafik
    ├── reports/                 # laporan dan presentasi
    └── scripts/                 # setup_github.sh, seed_issues.tsv
```

## KPI yang dilaporkan

| KPI | Definisi |
|---|---|
| Energi listrik | `∫ P_elec dt` dalam kWh |
| COP periode | Panas yang diberikan / energi listrik |
| Beban puncak | `max(P_elec)` dalam kW |
| Ketidaknyamanan | Derajat-jam di bawah (setpoint − band) |
| Waktu nyaman | Persen waktu dengan `|T_in − T_set| ≤ band` |

Fungsi penghitungnya: [`electrification-household-heating/analysis/compute_kpis.m`](electrification-household-heating/analysis/compute_kpis.m).

## Hasil

> Diisi di Milestone 5 dan 6. Gambar di bawah masih **placeholder**: ganti dengan screenshot asli (PNG, nama file sama) di `docs/images/`.

| Model rumah (Simscape) | Model pemanas (Simscape) |
|---|---|
| ![Model rumah](electrification-household-heating/docs/images/simscape-house-model.png) | ![Model pemanas](electrification-household-heating/docs/images/simscape-heater-model.png) |

| Suhu dalam ruangan vs setpoint | Energi dan COP per teknologi |
|---|---|
| ![Hasil suhu](electrification-household-heating/docs/images/sim-result-temperature.png) | ![Hasil efisiensi](electrification-household-heating/docs/images/sim-result-efficiency.png) |

## Lisensi dan data

Tentukan lisensi repo bersama tim. Catat sumber dan lisensi setiap data di `electrification-household-heating/data/README.md`.

## Tim

**Project Manager dan Integrator:** Syarief Choirul Anwar ([@SYARIEFANWAR](https://github.com/SYARIEFANWAR))
**Modeler Termal Rumah:** Muhammad Raiz Belyaa
**Modeler Sistem Pemanas:** Michael Aditya Patria Wijanarko
