# Electrification of Household Heating (Simscape)

Pemodelan dan simulasi **rumah tinggal yang dipanaskan secara listrik** di MATLAB / Simulink / Simscape: model termal rumah, model sistem pemanas listrik (mis. storage radiator dan heat pump), analisis efisiensi harian dan tahunan, serta rekomendasi untuk **individu, industri, dan pemerintah**.

Proyek ini mengacu pada proyek **Electrification of Household Heating** di [MATLAB and Simulink Challenge Project Hub](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Electrification%20of%20Household%20Heating).

![Gambaran sistem: rumah, kehilangan panas, pemanas listrik, dan jaringan listrik](electrification%20household%20heating/docs/images/hero-concept.png)

*Ilustrasi konsep, bukan hasil simulasi.*

**Project Manager:** Syarief Choirul Anwar · **Target Selesai:** 30 Januari 2027

---

## Apa yang kami modelkan

Rumah kehilangan panas lewat dinding, jendela, atap, dan infiltrasi udara, dan mendapat panas dari pemanas, matahari, serta aktivitas penghuni. Pertanyaan kami: **teknologi pemanas listrik mana yang paling efisien, dan seberapa baik rumah menahan panasnya?**

### Rumah sebagai rangkaian listrik

Rumah disederhanakan menjadi jaringan RC: suhu = tegangan, aliran panas = arus, massa termal = kapasitor.

![Jaringan RC model termal rumah](electrification%20household%20heating/docs/images/house-rc-network.png)

### Tiga teknologi pemanas

![Perbandingan resistif, storage radiator, dan heat pump](electrification%20household%20heating/docs/images/heater-technologies.png)

### Arsitektur model

![Arsitektur model dan pemilik tiap bagian](electrification%20household%20heating/docs/images/architecture.png)

*Semua gambar di bagian ini adalah ilustrasi konsep. Sumber SVG tersedia di [docs/images/src/](electrification%20household%20heating/docs/images/src/).*

## Tim dan peran

| Peran | Nama | Fokus | Deliverable |
|---|---|---|---|
| 1. Modeler Termal Rumah | Muhammad Raiz Belyaa ([@R41ZzZ](https://github.com/R41ZzZ)) | Fisika bangunan di Simscape: konduksi, konveksi, radiasi, inersia | Model rumah yang stabil (`models/house_thermal/`) |
| 2. Modeler Sistem Pemanas | Michael Aditya Patria Wijanarko ([@MadutttYa](https://github.com/MadutttYa)) | Teknologi pemanas listrik, COP, konsumsi | Blok pemanas + perhitungan COP (`models/heating_system/`) |
| 3. Integrator, Analis, **PM** | Syarief Choirul Anwar ([@SYARIEFANWAR](https://github.com/SYARIEFANWAR)) | Integrasi, validasi, analisis data, rekomendasi, jadwal | Model terintegrasi, grafik efisiensi, rekomendasi (`models/integrated/`, `analysis/`, `docs/`) |

Kepemilikan file: **satu file `.slx` = satu pemilik.** Detail aturan ada di [00-team-charter.md](electrification%20household%20heating/docs/00-team-charter.md).

## Peta jalan (23 Des 2026 – 30 Jan 2027)

| Milestone | Tenggat | Hasil utama |
|---|:---:|---|
| **M1** Setup & Fondasi Model | 28 Des 2026 | Semua bisa jalankan Simscape, rumah v0.1, pemanas v0.1, **kontrak antarmuka v1.0 dibekukan** |
| **M2** Model Detail & Walking Skeleton | 10 Jan 2027 | Model rumah detail + pemanas listrik (storage radiator / heat pump) jalan dengan stub & KPI |
| **M3** Integrasi, Skenario & Validasi | 20 Jan 2027 | Model terintegrasi, simulasi harian & tahunan jalan, validasi tren selesai |
| **M4** Analisis, Rekomendasi & Rilis | 30 Jan 2027 | Grafik efisiensi, rekomendasi (Individu/Industri/Pemerintah), laporan final, rilis `v1.0` |

### Status

- [ ] M1 Setup & Fondasi Model (28 Des 2026)
- [ ] M2 Model Detail & Walking Skeleton (10 Jan 2027)
- [ ] M3 Integrasi, Skenario & Validasi (20 Jan 2027)
- [ ] M4 Analisis, Rekomendasi & Rilis (30 Jan 2027)

## Cara kerja tim

- **Pelacakan tugas terpusat di [GitHub Issues](https://github.com/SYARIEFANWAR/electrification-household-heating/issues).**
- **Komunikasi asinkron dulu.** Update harian 1 pesan (sebelum 20.00 WIB), batas respons 24 jam, blocker dilaporkan hari itu juga.
- **Sync mingguan 30 menit** (Senin 19.00 WIB) untuk mengunci antarmuka, bukan mengerjakan tugas.
- **Cross-review** di setiap milestone, oleh orang yang bukan pembuatnya.
- **Antarmuka adalah kontrak.** Sinyal, satuan, tanda arah panas, dan sample time ada di [02-interface-contract.md](electrification%20household%20heating/docs/02-interface-contract.md). Perubahan hanya lewat issue *Interface change*.
- **Modular.** Setiap model bisa jalan sendiri dengan stub, jadi tidak ada yang menunggu model lain selesai total.
- **Validasi tren dan relatif**, bukan pencocokan absolut ([03-validation-plan.md](electrification%20household%20heating/docs/03-validation-plan.md)).

### Alur Git

```text
main                 selalu bisa dijalankan, hanya lewat Pull Request
 ├─ house/<fitur>     Peran 1 (@R41ZzZ)
 ├─ heater/<fitur>    Peran 2 (@MadutttYa)
 └─ integ/<fitur>     Peran 3 (@SYARIEFANWAR)
```

Pull Request butuh 1 reviewer yang bukan penulis (template ada di `.github/`). Karena `.slx` berformat biner, jangan pernah mengedit file milik orang lain.

## Struktur repositori

```text
.
├── README.md
└── electrification household heating/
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
    │   ├── house_thermal/       # Peran 1 (@R41ZzZ)
    │   ├── heating_system/      # Peran 2 (@MadutttYa)
    │   ├── integrated/          # Peran 3 (@SYARIEFANWAR)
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

Fungsi penghitungnya: [compute_kpis.m](electrification%20household%20heating/analysis/compute_kpis.m).

## Hasil

> Diisi di M4 sebelum 30 Januari 2027. Gambar di bawah masih **placeholder**: ganti dengan screenshot asli (PNG, nama file sama) di `docs/images/`.

| Model rumah (Simscape) | Model pemanas (Simscape) |
|---|---|
| ![Model rumah](electrification%20household%20heating/docs/images/simscape-house-model.png) | ![Model pemanas](electrification%20household%20heating/docs/images/simscape-heater-model.png) |

| Suhu dalam ruangan vs setpoint | Energi dan COP per teknologi |
|---|---|
| ![Hasil suhu](electrification%20household%20heating/docs/images/sim-result-temperature.png) | ![Hasil efisiensi](electrification%20household%20heating/docs/images/sim-result-efficiency.png) |

## Lisensi dan data

Tentukan lisensi repo bersama tim. Catat sumber dan lisensi setiap data di `electrification household heating/data/README.md`.

## Tim

**Project Manager dan Integrator:** Syarief Choirul Anwar ([@SYARIEFANWAR](https://github.com/SYARIEFANWAR))  
**Modeler Termal Rumah:** Muhammad Raiz Belyaa ([@R41ZzZ](https://github.com/R41ZzZ))  
**Modeler Sistem Pemanas:** Michael Aditya Patria Wijanarko ([@MadutttYa](https://github.com/MadutttYa))