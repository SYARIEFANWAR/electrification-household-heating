# Kerangka Rekomendasi

Kolom *Draf rekomendasi* kini berisi **hipotesis awal** tim. Di Milestone 5 setiap hipotesis dikonfirmasi, direvisi, atau dibuang berdasarkan **hasil simulasi**, bukan opini. Setiap rekomendasi harus menunjuk ke satu grafik atau angka di `results/`.

| Audiens | Pertanyaan yang dijawab | Bukti dari simulasi | Draf rekomendasi |
|---|---|---|---|
| **Individu / rumah tangga** | Pemanas listrik mana yang paling hemat untuk tipe rumah ini? Apa dampak insulasi dan setpoint? | KPI energi, COP harian, sensitivitas insulasi | **Hipotesis, belum terbukti:** heat pump memberi konsumsi listrik terendah pada cuaca ringan, keunggulannya mengecil saat suhu luar sangat rendah; insulasi yang lebih baik menurunkan energi pada semua teknologi. |
| **Industri** (produsen pemanas, pengembang) | Di mana efisiensi hilang? Apa yang perlu ditingkatkan dari sisi produk? | COP vs suhu luar, perilaku beban puncak | **Hipotesis, belum terbukti:** COP heat pump turun saat suhu luar turun, sehingga peluang produk ada pada kinerja suhu rendah dan kontrol yang menghindari siklus on-off. |
| **Pemerintah** | Kebijakan apa yang paling efektif (standar insulasi, insentif, tarif)? | Konsumsi puncak, perbandingan skenario | **Hipotesis, belum terbukti:** standar insulasi dan tarif waktu-penggunaan (off-peak) menurunkan beban puncak, terutama untuk storage radiator. |

Aturan penulisan: satu rekomendasi = satu klaim + satu bukti + satu batasan ("berlaku untuk rumah tipe ... pada cuaca ...").
