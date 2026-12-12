# Decision Log

Catat keputusan penting di sini. Satu baris per keputusan.

| Tanggal | Keputusan | Alasan | Alternatif yang ditolak | Diputuskan oleh |
|---|---|---|---|---|
| 14 Des 2026 | **Rumah acuan:** satu lantai, ±100 m², tinggi langit-langit 2,5 m, satu zona di awal. Dua varian insulasi: *standar lama* dan *baik* | Cukup sederhana untuk selesai tepat waktu, cukup kaya untuk membandingkan efek insulasi | Multi-zona sejak awal (terlalu berisiko untuk M1-M2); jadi tugas *Could* di M3 | Tim |
| 14 Des 2026 | **Teknologi pemanas yang dibandingkan:** (1) pemanas resistif sebagai baseline, (2) storage radiator, (3) heat pump udara-ke-udara | Mewakili spektrum: efisiensi tetap (COP = 1), pergeseran beban, dan efisiensi bergantung suhu | Pemanas lantai dan boiler listrik: ditunda, kandidat perluasan | Tim |
| 14 Des 2026 | **Cuaca:** mulai dari profil sintetis sinusoidal (hari musim dingin tipikal) agar integrasi cepat jalan; lalu ganti dengan profil cuaca publik tahun meteorologi tipikal untuk satu kota | Tidak menunggu data untuk membangun skeleton; data nyata menyusul di M3 | Langsung data nyata di M1 (berisiko menunda) | Syarief + Raiz |
| 14 Des 2026 | **Setpoint:** 21 °C pukul 06.00-22.00, 17 °C malam. **Pita nyaman:** ±1 K | Pola umum rumah tangga, mudah dijelaskan | Setpoint tetap 21 °C (tidak mewakili setback malam) | Tim |
| 14 Des 2026 | **Solver:** variable-step `ode23t`, `MaxStep` 60 s, satu pilihan untuk model terintegrasi | Cocok untuk sistem termal kaku (stiff), cukup cepat untuk simulasi tahunan | Fixed-step (lebih lambat atau kurang akurat untuk dinamika termal) | Syarief + Raiz |
| 14 Des 2026 | **Validasi:** hanya tren dan perbandingan relatif (V1-V7), bukan pencocokan absolut dengan data rumah nyata | Data rumah nyata sulit diakses, risiko menghabiskan waktu | Validasi absolut | Tim |
| 14 Des 2026 | **Satu pemilik per file `.slx`**, kerja di branch, merge lewat PR dengan reviewer yang bukan penulis | `.slx` biner tidak bisa di-merge otomatis | Edit bersama pada file yang sama | Tim |
| 14 Des 2026 | **Ritme:** update harian di WhatsApp sebelum 20.00 WIB, sync Senin 19.00 WIB (30 menit), respons maks. 24 jam | Meminimalkan pertemuan tatap muka | Rapat mingguan panjang tatap muka | Tim |
