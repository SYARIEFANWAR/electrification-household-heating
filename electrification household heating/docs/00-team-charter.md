# Team Charter (1 halaman)

> Disepakati di kickoff tim, 14 Desember 2026, dan disesuaikan untuk target selesai **30 Januari 2027**. Perubahan dibahas di sync mingguan dan dicatat di `decision-log.md`.
> Dokumen ini adalah kontrak kerja tim, bukan formalitas.

## 1. Tujuan bersama
Membangun model Simscape rumah tinggal yang dipanaskan secara listrik, membandingkan teknologi pemanas listrik, dan menghasilkan rekomendasi untuk **individu, industri, dan pemerintah** sebelum **30 Januari 2027**.

## 2. Peran dan kepemilikan

| Peran | Nama | GitHub | Memiliki (owner) | Tidak boleh mengubah tanpa izin |
|---|---|---|---|---|
| 1. Modeler Termal Rumah | Muhammad Raiz Belyaa | [@R41ZzZ](https://github.com/R41ZzZ) | `models/house_thermal/` | folder lain |
| 2. Modeler Sistem Pemanas | Michael Aditya Patria Wijanarko | [@MadutttYa](https://github.com/MadutttYa) | `models/heating_system/` | folder lain |
| 3. Integrator, Analis, **Project Manager** | Syarief Choirul Anwar | [@SYARIEFANWAR](https://github.com/SYARIEFANWAR) | `models/integrated/`, `analysis/`, `docs/`, `scripts/` | model milik Peran 1 dan 2 |

**Aturan emas:** satu file model Simulink (`.slx`) = satu pemilik. Karena `.slx` berformat biner dan tidak bisa di-merge otomatis, dua orang tidak boleh mengedit file yang sama.

Integrator **tidak membangun fisika dari nol**. Ia membuat *stub* (blok pengganti sederhana), menguji integrasi, menjalankan skenario, dan menganalisis hasil. Kalau Peran 1 atau 2 kewalahan, PM menolong lewat issue yang jelas, bukan dengan mengedit modelnya langsung.

## 3. Alat

| Kebutuhan | Alat |
|---|---|
| Model dan kode | GitHub (repo ini), MATLAB + Simulink + Simscape |
| Tugas dan milestone | GitHub Issues (satu pintu, tidak dipisah ke tempat lain) |
| Diskusi cepat | Grup WhatsApp tim (cepat), keputusan penting dicatat di GitHub Issues / `decision-log.md` |
| Dokumentasi & draf laporan | Notion & Google Docs |
| Pertemuan online | Google Meet |

## 4. Ritme komunikasi (asinkron lebih dulu)

| Ritme | Kapan | Isi |
|---|---|---|
| Update harian | Setiap hari kerja, sebelum 20.00 WIB, 1 pesan di kanal tim | Selesai X, besok Y, blocker Z (template: `docs/templates/daily-update.md`) |
| Sync mingguan | Setiap **Senin 19.00 WIB**, **30 menit**, online | Mengunci antarmuka, bukan mengerjakan tugas (agenda: `docs/templates/weekly-sync.md`) |
| Cross-review | Di setiap milestone, maks. 48 jam | Orang lain me-review, bukan pembuatnya (`docs/templates/cross-review-checklist.md`) |
| Milestone gate | Akhir tiap milestone | PM memimpin review go / no-go (`docs/templates/milestone-review.md`) |

## 5. Aturan main
1. **Batas respons pesan: 24 jam.** Tidak bisa membalas lebih dari itu? Kabari lebih dulu.
2. **Blocker dilaporkan hari itu juga** lewat issue bertemplate *Blocker*, jangan menunggu sync mingguan.
3. **Perubahan antarmuka** (sinyal, satuan, tanda arah panas, sample time) hanya lewat issue *Interface change* dan disetujui ketiganya. Lihat `docs/02-interface-contract.md`.
4. **`main` selalu bisa dijalankan.** Kerja di branch: `house/<fitur>`, `heater/<fitur>`, `integ/<fitur>`. Merge lewat Pull Request dengan 1 reviewer yang bukan penulis.
5. **Satuan SI** di semua antarmuka. Suhu dalam °C, daya dalam W, energi pelaporan dalam kWh.
6. **Keputusan penting dicatat** di `docs/decision-log.md` (apa, kenapa, siapa, kapan).
7. **Beda pendapat teknis:** coba dulu dua-duanya secara singkat (maks. 1 hari), pilih berdasarkan hasil. Jika masih buntu, PM memutuskan dan mencatatnya.
8. **Selalu bisa direproduksi:** hasil yang masuk laporan harus bisa dihasilkan ulang dari repo dengan satu skrip.

## 6. Definition of Done (berlaku untuk semua tugas)
- [ ] Berjalan dari sesi MATLAB baru, tanpa variabel yang hilang
- [ ] Hasil (grafik atau angka) terlampir di issue atau PR
- [ ] Sudah di-review oleh rekan
- [ ] Mengikuti kontrak antarmuka

## 7. Jika jadwal mundur (aturan potong lingkup)
Prioritas **Must / Should / Could** ada di label issue. Jika satu milestone mundur lebih dari 2 hari kerja, PM langsung memotong tugas *Could* lebih dulu, lalu *Should*. Tugas *Must* tidak dipotong tanpa persetujuan dosen atau pembimbing.

## 8. Persetujuan
- [x] Muhammad Raiz Belyaa  - [x] Michael Aditya Patria Wijanarko  - [x] Syarief Choirul Anwar

Disepakati bersama pada kickoff, 14 Desember 2026.
