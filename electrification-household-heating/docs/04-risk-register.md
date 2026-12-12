# Risk Register

Skala: Kemungkinan (K) dan Dampak (D) = Rendah / Sedang / Tinggi. Tinjau di setiap sync mingguan.

| # | Risiko | K | D | Pencegahan | Jika terjadi | Pemilik |
|---|---|---|---|---|---|---|
| R1 | Integrasi gagal karena beda satuan, tanda panas, atau solver | T | T | Kontrak antarmuka dibekukan di M1, "walking skeleton" di M2, `check_interface.m` | Interface-change issue, sesi debug 1 jam bertiga | PM |
| R2 | Model rumah atau pemanas terlambat | S | T | Modular: tiap model bisa jalan sendiri dengan stub; versi sederhana dulu (v0.1) | Potong lingkup *Could*, pakai versi sederhana untuk integrasi | PM |
| R3 | Solver tidak stabil atau simulasi tahunan sangat lambat | S | S | Tetapkan `MaxStep`, uji hari tunggal dulu, pertimbangkan jalankan per musim | Sederhanakan model atau gunakan profil mingguan representatif | PM + Peran 1 |
| R4 | Konflik file `.slx` | S | S | Satu file = satu pemilik, kerja di branch, PR | Ambil versi salah satu, ulang pekerjaan yang lain dari catatan | Semua |
| R5 | Lisensi MATLAB atau toolbox Simscape tidak tersedia untuk salah satu anggota | S | T | Cek `ver` di minggu 1, siapkan MATLAB Online atau lisensi kampus | Pindahkan tugas yang butuh toolbox ke anggota yang punya akses | PM |
| R6 | Validasi memakan waktu tanpa batas | S | S | Validasi hanya tren dan relatif (lihat plan validasi) | Hentikan pada kriteria lulus yang sudah disepakati | PM |
| R7 | Anggota tidak responsif atau sibuk ujian | S | T | Aturan respons 24 jam, update harian, jadwal ujian dicatat di minggu 1 | Redistribusi tugas *Should/Could*, bicara dengan pembimbing | PM |
| R8 | Beban PM + Integrator terlalu berat | S | S | Integrator tidak membangun fisika dari nol, tugas dipecah kecil | Delegasikan sebagian analisis ke rekan setelah M4 | PM |
| R9 | Data cuaca tidak tersedia atau berformat sulit | S | S | Putuskan sumber data di M0, siapkan profil sintetis sebagai cadangan | Pakai profil sinusoidal sintetis dan nyatakan asumsinya | PM |
