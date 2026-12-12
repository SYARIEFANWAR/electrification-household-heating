# Validation Plan

Validasi dilakukan pada **tingkat tren dan perbandingan relatif**, bukan pencocokan absolut dengan data rumah nyata (yang sulit diakses). Contoh klaim yang valid: "pada profil cuaca X, pemanas A memakai energi lebih sedikit daripada B." Klaim absolut seperti "rumah ini memakai 4.213 kWh/tahun" tidak dibuat.

| ID | Uji | Cara | Kriteria lulus | Pemilik |
|---|---|---|---|---|
| V1 | Kekekalan energi | Bandingkan energi masuk (`∫Q_heat + Q_solar + Q_int`) dengan perubahan energi tersimpan + `∫Q_loss` | Selisih < 1 % | Integrator |
| V2 | Keadaan tunak | Beri `Q_heat` konstan, `T_amb` konstan, tunggu stabil | `T_in ≈ T_amb + Q/UA` (hitung tangan), galat < 2 % | Peran 1 |
| V3 | Konstanta waktu | Beri langkah (step) pada `T_amb` atau `Q_heat` | `τ ≈ C/UA` dari hitung tangan, galat < 10 % | Peran 1 |
| V4 | Pemanas resistif | Jalankan pemanas resistif | `P_elec = Q_heat` (COP = 1) di semua waktu | Peran 2 |
| V5 | Kurva COP heat pump | Sapuan `T_amb` | COP turun saat suhu luar turun, mengikuti kurva datasheet atau literatur yang dirujuk | Peran 2 |
| V6 | Arah sensitivitas | Naikkan insulasi, turunkan setpoint | Energi turun, arah sesuai logika fisika | Integrator |
| V7 | Reproduksibilitas | Clone baru repo, jalankan skrip utama | Angka laporan identik dengan yang dilaporkan | Semua |

Hasil setiap uji dicatat di `results/validation/` (grafik + 3 baris kesimpulan).
