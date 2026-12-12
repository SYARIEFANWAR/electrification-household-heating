# Checklist Cross-Review (reviewer bukan pembuat)

**Yang di-review:** [file / PR]  **Reviewer:** [ ]  **Batas waktu:** 48 jam

## Fisika dan satuan
- [ ] Satuan konsisten dengan kontrak (SI, suhu °C di antarmuka)
- [ ] Tanda arah panas benar (positif = masuk ruangan)
- [ ] Tidak ada panas yang muncul dari ketiadaan (cek kasar neraca energi)
- [ ] Parameter masuk akal (nilai U, C, COP berada pada rentang realistis)

## Teknis
- [ ] Model berjalan dari sesi MATLAB baru
- [ ] Parameter yang wajib terbuka ada di mask
- [ ] Sinyal yang dilog bernama persis seperti kontrak
- [ ] Solver stabil, tidak ada peringatan algebraic loop yang mencurigakan

## Dokumentasi
- [ ] Asumsi tertulis (README folder atau decision log)
- [ ] Ada grafik atau angka hasil

## Catatan reviewer
- 
