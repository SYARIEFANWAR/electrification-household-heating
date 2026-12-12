# Interface Contract (antarmuka antar model)

**Versi:** v0.1 (disepakati di kickoff sebagai dasar kerja), dibekukan menjadi **v1.0 di akhir Milestone 1**.
**Pemilik dokumen:** Integrator. **Perubahan:** hanya lewat issue *Interface change* + persetujuan ketiganya.

Nilai di bawah adalah kesepakatan awal tim. Boleh disempurnakan di sync minggu 1-3 lewat issue *Interface change*, lalu dibekukan.

## 1. Konvensi umum

| Hal | Aturan |
|---|---|
| Satuan | SI. Suhu di antarmuka dalam **°C**, daya **W**, energi pelaporan **kWh** |
| Waktu simulasi | detik, mulai dari 0 pada 00:00 hari pertama |
| Tanda aliran panas | **Positif = panas masuk ke ruangan** (heater memanaskan). Kehilangan panas diberi nama `Q_loss` dan dilaporkan positif |
| Tanda daya listrik | `P_elec` ≥ 0 (konsumsi) |
| Solver | Simscape: variable-step (mis. `ode23t`), `MaxStep` ≤ 60 s. Satu pilihan solver untuk model terintegrasi, diputuskan Integrator |
| Format log | `timeseries` dengan nama sinyal persis seperti tabel. Disimpan lewat Simulation Data Inspector atau `out.logsout` |

## 2. Koneksi fisik (Simscape)

| Koneksi | Dari | Ke | Catatan |
|---|---|---|---|
| `HeatIn` (Thermal conserving port) | Sistem pemanas | Node udara ruangan di model rumah | Satu-satunya jalur panas dari pemanas ke rumah |

## 3. Sinyal

### Model rumah (Peran 1)

| Nama | Arah | Satuan | Keterangan |
|---|---|---|---|
| `T_amb` | masuk | °C | Suhu luar dari profil cuaca (disediakan Integrator) |
| `Q_solar` | masuk | W | Perolehan panas matahari (0 jika belum dimodelkan) |
| `Q_int` | masuk | W | Perolehan panas internal: orang, alat (0 jika belum) |
| `T_in` | **keluar** | °C | Suhu udara ruangan |
| `T_mass` | keluar | °C | Suhu massa termal (opsional) |
| `Q_loss` | keluar | W | Total panas yang hilang ke luar |

### Sistem pemanas (Peran 2)

| Nama | Arah | Satuan | Keterangan |
|---|---|---|---|
| `T_in` | masuk | °C | Dari model rumah |
| `T_set` | masuk | °C | Setpoint (jadwal dari Integrator) |
| `T_amb` | masuk | °C | Diperlukan untuk COP heat pump |
| `Q_heat` | **keluar** | W | Panas yang diberikan ke ruangan (≥ 0) |
| `P_elec` | **keluar** | W | Daya listrik yang diserap (≥ 0) |
| `COP` | keluar | - | `Q_heat / P_elec`; untuk pemanas resistif = 1 |

### Disediakan Integrator

| Nama | Satuan | Keterangan |
|---|---|---|
| `T_amb` profil | °C | Hari musim dingin tipikal dan profil tahunan (lihat `data/README.md`) |
| `T_set` jadwal | °C | Contoh: 21 °C siang, 17 °C malam |
| Logger | - | Mencatat semua sinyal di atas |

## 4. Parameter yang wajib terbuka (masked parameters)

| Model | Parameter | Satuan |
|---|---|---|
| Rumah | luas lantai, tinggi, U-value tiap elemen, kapasitas panas `C`, laju infiltrasi | m², m, W/m²K, J/K, ACH |
| Pemanas | daya nominal, kurva COP vs `T_amb`, histeresis termostat | W, -, K |

## 5. Pemeriksaan kesesuaian
Sebelum PR ke `main`, jalankan `analysis/check_interface.m` *(Integrator menambahkannya di M1)*: memastikan semua sinyal wajib ada, satuan dan tanda sesuai.

## 6. Riwayat versi

| Versi | Tanggal | Perubahan | Disetujui |
|---|---|---|---|
| v0.1 | 14 Des 2026 | Draf awal disepakati di kickoff | Raiz, Michael, Syarief |
