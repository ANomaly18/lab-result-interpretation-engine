# Nutrition and Lifestyle Traceability

Content pack: `nutrition-2026.4`
Status: **Clinical and nutrition review required before public release**
Scope: edukasi makanan, minuman, dan kebiasaan umum untuk pengguna non-hamil; bukan resep diet individual.

## 1. Prinsip keselamatan

Rekomendasi tidak boleh menyatakan bahwa satu makanan dapat menyembuhkan, menormalkan, atau menggantikan pemeriksaan dan terapi. Aplikasi tidak mengetahui alergi, penyakit ginjal/hati, gagal jantung, gangguan makan, obat, kebutuhan energi, atau interaksi zat gizi pengguna.

Setiap paket rekomendasi harus menampilkan:

> Informasi ini adalah edukasi awal, bukan diagnosis atau pengganti saran tenaga kesehatan. Kebutuhan setiap orang dapat berbeda. Untuk penilaian lebih lanjut, konsultasikan hasil dengan tenaga kesehatan di fasilitas pelayanan kesehatan.

Aturan keselamatan tambahan:

- `urgentCare`: tampilkan tindakan keselamatan terlebih dahulu; daftar makanan rutin disembunyikan atau ditempatkan setelah pesan darurat.
- Kehamilan: jangan menghasilkan paket; arahkan ke tenaga kesehatan.
- Usia di bawah cakupan: gunakan bahasa pola makan sehat keluarga, tanpa target penurunan berat badan atau pembatasan ketat.
- Penyakit ginjal/jantung/hati, alergi, atau diet medis: tampilkan peringatan agar tidak mengikuti anjuran khusus mineral/cairan tanpa tenaga kesehatan.
- Suplemen zat besi, vitamin, obat penurun gula/tekanan darah/urat/lipid tidak pernah direkomendasikan otomatis.

## 2. Taksonomi tampilan

| Kelompok | Maksud | Aturan bahasa |
|---|---|---|
| `avoid` / **Hindari** | paparan yang jelas tidak aman atau berlawanan dengan tujuan | dipakai terbatas, misalnya alkohol berlebihan atau minuman berpemanis pada kondisi tertentu; bukan daftar absolut panjang |
| `limit` / **Batasi** | kurangi frekuensi/porsi | selalu berikan alternatif yang realistis |
| `prefer` / **Pilih lebih sering** | pola yang lebih mendukung | contoh pangan lokal, terjangkau, dan tidak mengklaim terapi |

Urutan layar: ringkasan kondisi → tindakan utama → Pilih lebih sering → Batasi → Hindari → disclaimer. Untuk status normal, judul dapat menjadi **Pertahankan** dan larangan diminimalkan.

## 2.1 Contoh objek konkret pada UI

Setiap paket interpretasi memetakan pola di atas ke contoh makanan, minuman, atau produk yang mudah dikenali. Contoh ini bukan daftar wajib, bukan pengganti diagnosis, dan tidak berarti satu objek bekerja sebagai terapi. `nutrition_object_catalog_2026.dart` menyimpan `objectId`, gambar lokal, kelompok (`prefer`/`limit`/`avoid`), alasan singkat, prioritas, dan source IDs.

Pada layar hasil, detail pribadi, dan sheet ringkasan metrik, objek ditampilkan di atas **Rekomendasi awal** sebagai tiga carousel horizontal opsional. Kelompok kosong disembunyikan. Ketukan kartu membuka gambar lebih besar, nama, kelompok, alasan, dan disclaimer singkat. Snapshot rekomendasi schema 2 menyimpan object advice agar hasil lama deterministik; snapshot schema 1 dapat diproyeksikan ulang dari package IDs saat ditampilkan. Saat `urgentCare`, objek rutin disembunyikan dan hanya tindakan keselamatan yang diprioritaskan.

Daftar aset dan prompt generasi berada di `assets/images/recommendations/manifest.json`; seluruh gambar dibuat lokal dengan latar putih polos.

### 2.2 Ekspansi objek 2026.3

Content pack `nutrition-2026.3` menambahkan 66 contoh baru: sayuran, buah utuh,
kacang/legum, serealia, ikan, biji, minyak tidak jenuh, minuman tanpa gula,
serta contoh pangan yang perlu dibatasi atau dihindari pada konteks tertentu.
Empat contoh karbohidrat kerja cepat (`jus buah 100%`, `permen keras`, `kurma/kismis`,
dan `minuman buah`) hanya dipetakan ke paket glukosa rendah sebagai dukungan aturan
15-15; kartu tersebut bukan anjuran konsumsi harian. Semua objek memiliki aset lokal,
alasan, kelompok tampilan, source IDs, dan status review **pending**. Penambahan
objek tidak mengubah cut-off, satuan, atau aturan interpretasi klinis.

### 2.3 Detail alasan dan penerapan 2026.4

Content pack `nutrition-2026.4` mempertahankan objek dan pemetaan kelompok dari
2026.3, tetapi memperluas detail setiap kartu menjadi tiga lapisan yang dapat
diaudit:

1. alasan objek berada pada `Pilih lebih sering`, `Batasi`, `Hindari`, atau
   `Keselamatan`, dengan nama objek disebut secara eksplisit;
2. penjelasan mekanisme atau karakteristik berdasarkan `reasonKey` dan source
   IDs yang sudah melekat pada object advice;
3. langkah penerapan aman yang menjelaskan porsi/frekuensi, penggantian,
   pembacaan label, waktu konsumsi, atau batas keselamatan sesuai konteks.

Detail juga menampilkan source IDs pada UI. Perubahan ini tidak menambah atau
memindahkan objek antar kelompok, tidak mengubah cut-off, dan tidak menjadikan
satu makanan sebagai terapi. Seluruh copy baru tetap berstatus **clinical and
nutrition review required** sebelum rilis publik.

## 3. Paket dasar lintas parameter

### `NUT-BASE-HEALTHY`

Sources: `SRC-NUT-WHO-HEALTHY-DIET-2026`, `SRC-NUT-AHA-DIET-2026`.

| Kelompok | Butir konten yang disetujui |
|---|---|
| Pilih lebih sering | sayur beragam; buah utuh; kacang-kacangan; biji-bijian/karbohidrat minim proses; sumber protein tanpa banyak lemak; air putih |
| Batasi | pangan ultra-proses; makanan tinggi gula, garam, dan lemak jenuh; porsi berlebihan |
| Hindari | klaim detoks, jamu, atau suplemen sebagai pengganti pemeriksaan/terapi |

Paket dasar adalah fallback untuk status `normal` dan lapisan bersama saat beberapa parameter digabungkan.

Stable item key lintas paket menggunakan pola lowercase dotted, misalnya `nut.core.limit.sugary-drinks`. ID paket seperti `NUT-GLU-HIGH` adalah nama kumpulan; ia tidak disimpan sebagai ID butir rekomendasi.

## 4. Asam urat

Sources: `SRC-CLIN-ACR-GOUT`, `SRC-CLIN-CDC-GOUT`, `SRC-NUT-WHO-HEALTHY-DIET-2026`.

### `NUT-UA-NORMAL`

- Pilih lebih sering: `NUT-BASE-HEALTHY`, air putih cukup mengikuti rasa haus/kondisi kesehatan.
- Batasi: minuman berpemanis, porsi daging merah, dan alkohol.
- Hindari: tidak ada larangan absolut berbasis satu hasil normal.

### `NUT-UA-HIGH`

| Kelompok | Butir konten | Source IDs |
|---|---|---|
| Pilih lebih sering | air putih bila tidak dibatasi tenaga kesehatan; pola makan seimbang; protein nabati; produk susu rendah lemak bila sesuai | `SRC-CLIN-ACR-GOUT`, `SRC-CLIN-CDC-GOUT` |
| Batasi | daging merah; porsi besar makanan laut; makanan/minuman tinggi fruktosa/gula tambahan | `SRC-CLIN-ACR-GOUT`, `SRC-CLIN-CDC-GOUT` |
| Hindari | jeroan; alkohol berlebihan, terutama bir/minuman beralkohol saat serangan gout | `SRC-CLIN-ACR-GOUT`, `SRC-CLIN-CDC-GOUT` |

Copy keselamatan: “Hasil asam urat tinggi tidak selalu berarti gout. Perubahan pola makan dapat membantu, tetapi tidak menggantikan pemeriksaan penyebab atau pengobatan.”

### `NUT-UA-LOW`

- Jangan memberi daftar pantangan purin atau menganjurkan konsumsi tinggi purin.
- Gunakan `NUT-BASE-HEALTHY` dan sarankan konfirmasi/penilaian klinis karena nilai rendah dapat memiliki berbagai penyebab.

## 5. Glukosa darah

Sources: `SRC-CLIN-ADA-2026-HYPO`, `SRC-NUT-ADA-EATING`, `SRC-NUT-WHO-HEALTHY-DIET-2026`.

### `NUT-GLU-VERY-LOW` dan `NUT-GLU-LOW`

Prioritas ini mengalahkan semua paket rutin.

| Situasi | Konten tindakan | Larangan |
|---|---|---|
| Sadar dan dapat menelan | konsumsi sekitar 15 g karbohidrat kerja cepat, periksa kembali setelah 15 menit bila alat tersedia; ulangi bila masih <70 mg/dL; setelah membaik lanjutkan makan/camilan seimbang bila jadwal makan masih lama | jangan mengandalkan makanan tinggi lemak/serat sebagai pertolongan tercepat |
| Bingung berat, kejang, pingsan, atau tidak dapat menelan | minta pertolongan darurat | jangan memberi makanan/minuman melalui mulut |

Contoh sekitar 15 g karbohidrat cepat harus diverifikasi per label/porsi lokal sebelum publikasi, misalnya tablet glukosa sesuai label atau minuman manis biasa dalam porsi kecil. Jangan menggunakan produk “diet” tanpa gula.

### `NUT-GLU-NORMAL`

- Pilih lebih sering: metode piring—sekitar setengah sayur non-tepung, seperempat protein, seperempat sumber karbohidrat berkualitas; air putih; buah utuh.
- Batasi: gula tambahan, minuman manis, karbohidrat olahan, porsi besar.
- Hindari: tidak ada makanan yang harus dihapus total hanya karena satu hasil normal.

### `NUT-GLU-CAUTION` dan `NUT-GLU-HIGH`

| Kelompok | Butir konten | Source IDs |
|---|---|---|
| Pilih lebih sering | sayur non-tepung; kacang-kacangan; protein tanpa banyak lemak; karbohidrat utuh/berserat dengan porsi terukur; buah utuh; air putih | `SRC-NUT-ADA-EATING`, `SRC-NUT-WHO-HEALTHY-DIET-2026` |
| Batasi | nasi/mi/roti olahan dalam porsi besar; kue, biskuit, permen; jus buah; saus tinggi gula | sumber sama |
| Hindari | minuman berpemanis sebagai minuman harian; klaim herbal/suplemen pengganti pemeriksaan atau obat | sumber sama + safety policy |

Copy keselamatan: hasil acak ≥200 mg/dL tidak boleh diberi label diagnosis otomatis; gejala klasik atau kondisi memburuk memerlukan penilaian segera. Hasil tinggi perlu konfirmasi sesuai jenis pemeriksaan.

## 6. Hemoglobin

Sources: `SRC-NUT-WHO-ANAEMIA-2025`, `SRC-NUT-NIH-IRON`, `SRC-NUT-NIH-VITAMIN-C`, `SRC-NUT-NHLBI-IRON-ANAEMIA`.

### `NUT-HB-NORMAL`

- Gunakan `NUT-BASE-HEALTHY`.
- Variasikan protein hewani/nabati dan sumber zat besi tanpa menyarankan suplemen rutin.

### `NUT-HB-LOW`

| Kelompok | Butir konten | Source IDs |
|---|---|---|
| Pilih lebih sering | sumber besi heme seperti daging tanpa banyak lemak/ikan/unggas; sumber non-heme seperti kacang, tempe/tahu, sayuran hijau; padukan sumber non-heme dengan pangan vitamin C seperti jambu, jeruk, tomat, atau paprika | `SRC-NUT-NIH-IRON`, `SRC-NUT-NIH-VITAMIN-C`, `SRC-NUT-NHLBI-IRON-ANAEMIA` |
| Batasi | teh/kopi berdekatan dengan waktu makan kaya besi; beri jarak yang wajar | `SRC-NUT-WHO-ANAEMIA-2025`, `SRC-NUT-NHLBI-IRON-ANAEMIA` |
| Hindari | memulai suplemen zat besi dosis tinggi tanpa memastikan penyebab dan arahan tenaga kesehatan | `SRC-NUT-NIH-IRON`, safety rule |

Copy wajib: “Hemoglobin rendah tidak selalu disebabkan kekurangan zat besi. Perdarahan, infeksi, penyakit kronis, kelainan darah, dan kekurangan zat gizi lain juga dapat berperan.”

Untuk `veryLow` atau gejala sesak saat istirahat, nyeri dada, pingsan, perdarahan aktif, atau sangat lemah, tindakan klinis mengalahkan rekomendasi makanan.

### `NUT-HB-HIGH`

- Jangan menyarankan mengurangi air secara ekstrem, donor darah, atau terapi mandiri.
- Pertahankan pola makan seimbang dan arahkan konfirmasi; nilai tinggi dapat terkait hidrasi, dataran tinggi, merokok, atau kondisi lain.

## 7. Kolesterol dan profil lipid

Sources: `SRC-NUT-AHA-DIET-2026`, `SRC-NUT-AHA-SAT-FAT`, `SRC-NUT-WHO-HEALTHY-DIET-2026`.

### `NUT-LIPID-NORMAL`

- Pilih lebih sering: sayur, buah utuh, kacang-kacangan, ikan, protein tanpa banyak lemak, biji-bijian utuh, minyak nabati tidak jenuh dalam porsi wajar.
- Batasi: makanan ultra-proses, gula tambahan, lemak jenuh, dan garam.

### `NUT-LIPID-CAUTION` dan `NUT-LIPID-HIGH`

| Kelompok | Butir konten | Source IDs |
|---|---|---|
| Pilih lebih sering | serat larut dari oat/kacang/buah; sayur; ikan; kacang dan biji; minyak nabati tidak jenuh; protein tanpa banyak lemak | `SRC-NUT-AHA-DIET-2026`, `SRC-NUT-AHA-SAT-FAT` |
| Batasi | santan kental dan gorengan terlalu sering; daging berlemak; kulit ayam; mentega; produk susu tinggi lemak; kue/pangan ultra-proses tinggi lemak jenuh dan gula | sumber sama |
| Hindari | lemak trans industri bila tercantum pada label; klaim bahwa menghapus semua kolesterol makanan akan otomatis menormalkan risiko | `SRC-NUT-AHA-DIET-2026`, `SRC-NUT-WHO-HEALTHY-DIET-2026` |

Copy wajib: total kolesterol saja tidak cukup menentukan risiko atau kebutuhan obat; usia, tekanan darah, merokok, diabetes, LDL/HDL/TG, dan riwayat klinis ikut berpengaruh.

### Override subparameter

- `HDL low`: tekankan pola keseluruhan dan aktivitas fisik; jangan menjanjikan satu makanan “menaikkan HDL”.
- `TG high`: beri prioritas tambahan pada pembatasan gula tambahan, minuman manis, karbohidrat olahan berlebih, dan alkohol.
- `LDL high`: beri prioritas pada penggantian lemak jenuh dengan lemak tidak jenuh dan serat larut.

## 8. Tekanan darah

Sources: `SRC-NUT-WHO-SODIUM-2026`, `SRC-NUT-NHLBI-DASH`, `SRC-NUT-AHA-DIET-2026`, `SRC-CLIN-AHA-LOW-BP`.

### `NUT-BP-NORMAL`

- Pertahankan pola DASH-like: sayur, buah, kacang, biji-bijian utuh, protein tanpa banyak lemak.
- Batasi makanan sangat asin dan ultra-proses.

### `NUT-BP-CAUTION` dan `NUT-BP-HIGH`

| Kelompok | Butir konten | Source IDs |
|---|---|---|
| Pilih lebih sering | masakan segar; sayur/buah; kacang; biji-bijian utuh; bumbu non-garam seperti rempah, bawang, jeruk nipis | `SRC-NUT-NHLBI-DASH`, `SRC-NUT-WHO-SODIUM-2026` |
| Batasi | garam meja; kecap/saus/kaldu bubuk; ikan asin; mi instan; makanan kemasan/olahan; gorengan dan makanan tinggi lemak jenuh | sumber sama + `SRC-NUT-AHA-DIET-2026` |
| Hindari | penggunaan “garam diet” tinggi kalium secara otomatis; target kalium/cairan khusus tanpa mengetahui fungsi ginjal/obat | safety rule |

Referensi umum WHO adalah sodium <2 g/hari atau garam <5 g/hari untuk orang dewasa, tetapi UI lebih aman mengajarkan cara mengurangi sumber garam daripada meminta pengguna menghitung presisi.

Jika tekanan sangat tinggi atau disertai nyeri dada, sesak, kelemahan satu sisi, gangguan bicara/penglihatan, atau kebingungan, sembunyikan fokus makanan dan tampilkan `urgentCare`.

### `NUT-BP-LOW`

- Jangan otomatis menyarankan garam banyak atau minuman berkafein.
- Bila tanpa gejala, sarankan duduk/berdiri perlahan dan cukup minum jika tidak ada pembatasan cairan.
- Bila pingsan, nyeri dada, sesak, kebingungan, kulit dingin, atau perdarahan, arahkan pertolongan segera.

## 9. IMT

Sources: `SRC-NUT-WHO-HEALTHY-DIET-2026`, `SRC-NUT-CDC-WEIGHT-2025`, `SRC-CLIN-KEMKES-OBESITY-2025`.

### `NUT-BMI-NORMAL`

- Pertahankan pola makan beragam, aktivitas fisik, tidur cukup, dan pemantauan berkala.
- Jangan mendorong penurunan berat badan tanpa indikasi.

### `NUT-BMI-LOW`

- Pilih lebih sering: makan teratur, camilan padat gizi, protein, karbohidrat, dan lemak sehat sesuai toleransi.
- Hindari: “bulking” ekstrem, suplemen penambah berat badan tanpa pemeriksaan, atau hanya menambah minuman tinggi gula.
- Sarankan pemeriksaan bila penurunan berat tidak disengaja, sulit makan, diare lama, demam, atau lemah.

### `NUT-BMI-CAUTION` dan `NUT-BMI-HIGH`

| Kelompok | Butir konten | Source IDs |
|---|---|---|
| Pilih lebih sering | sayur, buah utuh, protein tanpa banyak lemak, kacang, sumber karbohidrat minim proses; air putih; porsi dan jadwal konsisten | `SRC-NUT-WHO-HEALTHY-DIET-2026`, `SRC-NUT-CDC-WEIGHT-2025` |
| Batasi | minuman manis; camilan ultra-proses; gorengan; porsi besar dan makan impulsif | sumber sama |
| Hindari | diet sangat rendah kalori, puasa ekstrem, obat/suplemen pelangsing tanpa tenaga kesehatan | `SRC-NUT-CDC-WEIGHT-2025`, safety rule |

Copy wajib: IMT adalah alat skrining dan tidak mengukur komposisi tubuh secara langsung. Target realistis dan aman perlu mempertimbangkan kondisi kesehatan.

Untuk usia <18 tahun, jangan gunakan paket penurunan berat badan dewasa; tampilkan fallback edukasi keluarga dan sarankan penilaian pertumbuhan berbasis umur dan jenis kelamin.

## 10. Agregasi rekomendasi pribadi

Menu Riwayat Pribadi menampilkan satu ringkasan gabungan dari hasil terbaru yang
tersedia pada enam parameter. Ringkasan ini bersifat turunan untuk membantu
pengguna melihat pola umum; rekomendasi pada setiap screen interpretasi tetap
menjadi konteks klinis utama.

### 10.1 Algoritme deterministik

1. Ambil interpretasi terbaru untuk tiap parameter pribadi yang memiliki data.
2. Urutkan `urgentCare` → `clinicalReview` → `repeatOrConfirm` → `selfCare`.
3. Jika ada `urgentCare`, tampilkan kartu keselamatan saja dan maksimal dua rekomendasi pendukung non-kontradiktif.
4. Gabungkan butir teks berdasarkan `conflictKey` eksplisit, bukan teks terjemahan.
5. Gabungkan object advice berdasarkan `objectId`.
6. Jika identitas yang sama muncul lintas kelompok, gunakan urutan aman `avoid` → `limit` → `prefer`; dalam kelompok yang sama gunakan `priority` lebih tinggi.
7. Pertahankan seluruh item yang tidak berkontradiksi dan tampilkan item yang sama hanya sekali.
8. Urutan visual tetap “Pilih lebih sering” → “Batasi” → “Hindari”; grup keselamatan tampil paling atas ketika ada.
9. Sembunyikan section bila seluruh enam parameter belum memiliki data. Hasil gabungan dihitung saat layar dibuka dan tidak disimpan sebagai snapshot kesehatan baru.

### 10.2 Conflict rules

| Konflik | Resolusi aman |
|---|---|
| Item konkret atau teks memiliki identitas sama lintas parameter | gunakan `objectId` untuk kartu dan `conflictKey` untuk teks; `Hindari` mengalahkan `Batasi`, lalu `Rekomendasi` |
| Hb rendah mendorong protein hewani, asam urat tinggi membatasi daging/jeroan | jangan tampilkan jeroan; pilih porsi wajar ikan/unggas atau protein nabati, tambah vitamin C; arahkan evaluasi penyebab anemia |
| BP tinggi mendorong pola DASH, tetapi penyakit ginjal mungkin membatasi kalium | rekomendasikan sayur/buah secara umum tanpa target kalium atau “garam diet”; tampilkan peringatan penyakit ginjal |
| Glukosa rendah membutuhkan gula cepat, glukosa tinggi membatasi gula | konteks akut `NUT-GLU-LOW` selalu menang; setelah pulih kembali ke pola rutin |
| IMT rendah membutuhkan energi lebih, glukosa/lipid tinggi membatasi gula/lemak jenuh | tambah energi melalui makan teratur, protein, karbohidrat berkualitas, dan lemak tidak jenuh; bukan minuman manis/gorengan |
| Tekanan darah rendah vs tinggi pada riwayat berbeda | hanya nilai terbaru aktif; jangan menyarankan tambah garam otomatis untuk nilai rendah |

## 11. Model konten minimum

```yaml
recommendationKey: nut.bp.limit.instant-noodles
parameter: bloodPressure
appliesToStatuses: [caution, high]
group: limit
priority: 60
titleKey: nutrition.bp.limit.processed.title
bodyKey: nutrition.bp.limit.processed.body
sourceIds:
  - SRC-NUT-WHO-SODIUM-2026
contraindicationTags:
  - none
contentPackVersion: nutrition-2026.4
clinicalReviewStatus: pending
```

Teks Bahasa Indonesia dan placeholder Sasak memakai key yang sama. Terjemahan tidak boleh mengubah tingkat urgensi atau makna klinis.

## 12. Acceptance and review checklist

- Setiap butir memiliki `recommendationKey`, kondisi, source IDs, dan versi.
- Tidak ada rekomendasi obat, dosis suplemen, target cairan, target kalium, atau diet ekstrem otomatis.
- Low glucose dan red flags mengalahkan saran rutin.
- Paket gabungan tidak berisi konflik.
- Contoh makanan lokal direview ahli gizi dan tidak menyamakan satu makanan dengan terapi.
- Setiap object advice memiliki gambar lokal, alasan, kelompok tampilan, dan source IDs; tidak ada kartu produk tanpa keterlacakan.
- Seluruh teks Indonesia direview klinis; placeholder Sasak direview ulang setelah diisi Tuan.
- Perubahan substansi menaikkan `contentPackVersion`; perubahan threshold menaikkan `ruleSetVersion`.
