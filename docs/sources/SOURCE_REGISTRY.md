# Source Registry

Versi registry: `2026.1`
Tanggal akses web: 13-14 Juli 2026 (WITA)
Status: **Baseline researched; clinical review required**.

Targeted recheck 13 Agustus 2026 (WITA) untuk perluasan pembelajaran
`content-2026.2`: WHO haemoglobin, hipertensi, obesitas, pola makan sehat,
kanker payudara, serviks, dan paru; CDC gout; NIH MedlinePlus lipid; serta NCI
kandung kemih. Halaman ADA 2026 menolak fetch otomatis (HTTP 403), sehingga
materi glukosa tetap memakai hasil riset baseline dan dilengkapi recheck
CDC/NIDDK yang dicatat sebagai source ID baru. Status seluruh konten tetap
**clinical review required**.

Pembaruan editorial 23 Agustus 2026 (WITA) menghasilkan `content-2026.4` dan
`nutrition-2026.4`. Seluruh 80 bagian pembelajaran diperluas menggunakan source
IDs modul yang sama, seluruh soal memperoleh distraktor kelima yang relevan,
dan detail 103 objek nutrisi kini menjelaskan alasan kategori serta penerapan
aman. Tidak ada sumber, cut-off, atau pemetaan rekomendasi baru; status review
klinis dan nutrisi tetap wajib sebelum rilis publik.

## 1. Aturan penggunaan sumber

Urutan prioritas:

1. regulasi/pedoman resmi Indonesia terbaru;
2. WHO dan organisasi kesehatan antar-pemerintah;
3. pedoman organisasi profesi;
4. lembaga kesehatan pemerintah;
5. katalog laboratorium rujukan untuk reference interval;
6. bahan proposal sebagai konteks, bukan sumber klinis final.

Setiap angka/rekomendasi dalam aplikasi harus menunjuk source ID. Tanggal akses bukan tanggal publikasi. Bila sumber berubah, simpan versi rule lama untuk reproducibility.

## 2. Bahan lokal dan desain

| ID | Sumber | Tahun | Lokasi | Digunakan untuk | Catatan |
|---|---|---:|---|---|---|
| `SRC-LOCAL-PROPOSAL-LHP` | Proposal “Pengembangan Fitur dan Uji Efektivitas Aplikasi Lab Health Pocket” | 2026 | `C:\Users\Laluh\Downloads\...UsulanLengkapPenelitian...pdf` | konteks produk, fitur lama, 4 kanker | Bukan sumber cut-off final; terdapat inkonsistensi sampel 90 vs 150 dan teknologi lama Kotlin |
| `SRC-LOCAL-IMPLEMENTATION-PLAN` | Rencana Implementasi LHP v2 | 2026 | `C:\Users\Laluh\Downloads\implementation_plan.md` | flow awal dan draft kebutuhan | Cut-off/rekomendasi draft diganti/ditapis oleh sumber resmi |
| `SRC-LOCAL-KALDU-PKV` | Repository Kaldu PKV | 2026 | `C:\Webbuilder\kaldupkv` | pola artikel, about, settings animation, routes | Reuse selektif; konten medis dummy tidak dianggap sumber |
| `SRC-DESIGN-PALETTE` | Palet gambar yang diberikan Tuan | 2026 | lampiran percakapan | warna brand | Sampel: `#FBF5DD`, `#E7E1B1`, `#306D29`, `#0D530E` |

## 3. Sumber klinis utama

| ID | Organisasi/judul | Tahun | URL | Dipakai untuk | Kekuatan/catatan |
|---|---|---:|---|---|---|
| `SRC-CLIN-KEMKES-CKG-2026` | Kemenkes RI, Kepmenkes HK.01.07/Menkes/84/2026 Petunjuk Teknis Cek Kesehatan Gratis | 2026 | [JDIH](https://jdih.kemkes.go.id/storage/documents/pdfs/2026kepmenkes084.pdf) | BP, GDP/GDS, IMT Asia, lipid panel, tindak lanjut, kanker | Sumber nasional utama; aplikasi tidak menyalin rekomendasi obat |
| `SRC-CLIN-KEMKES-HTN-2026` | Kemenkes RI, PNPK Tata Laksana Hipertensi Dewasa | 2026 | [PDF](https://keslan.kemkes.go.id/unduhan/fileunduhan1780387327_362636.pdf) | klasifikasi BP dewasa, single-reading disclaimer, krisis | Pedoman klinis nasional; diagnosis tetap memerlukan proses klinis |
| `SRC-CLIN-WHO-HTN-2025` | WHO, Hypertension fact sheet | 2025 | [WHO](https://www.who.int/news-room/fact-sheets/detail/hypertension) | sifat sering tanpa gejala, konfirmasi hari berbeda, tanda sangat tinggi | Sumber global pendukung |
| `SRC-CLIN-AHA-LOW-BP` | American Heart Association, Low Blood Pressure | 2024 | [AHA](https://www.heart.org/en/health-topics/high-blood-pressure/the-facts-about-high-blood-pressure/low-blood-pressure-when-blood-pressure-is-too-low) | hipotensi <90/60 dan gejala | Edukasi profesi; penyebab/tatalaksana individual |
| `SRC-CLIN-AHA-HOME-BP-2024` | American Heart Association, Monitoring blood pressure at home | 2024/current | [AHA](https://www.heart.org/en/health-topics/house-calls/how-to-measure-your-blood-pressure-at-home) | alat lengan atas tervalidasi, persiapan, posisi, dua pembacaan | Teknik pengukuran di rumah; bukan diagnosis |
| `SRC-CLIN-ADA-2026-DIAG` | ADA, Standards of Care 2026: Diagnosis and Classification of Diabetes | 2026 | [Diabetes Care](https://diabetesjournals.org/care/article/49/Supplement_1/S27/163926/2-Diagnosis-and-Classification-of-Diabetes) | GDP, 2h OGTT, random glucose, kebutuhan konfirmasi | Pedoman profesi terbaru; random >=200 diagnostik hanya dengan gejala klasik/krisis |
| `SRC-CLIN-ADA-2026-HYPO` | ADA, Standards of Care 2026: Glycemic Goals and Hypoglycemia | 2026 | [Diabetes Care](https://diabetesjournals.org/care/article/49/Supplement_1/S132/163927/6-Glycemic-Goals-Hypoglycemia-and-Hyperglycemic) | <70, <54, penanganan glukosa cepat dan recheck 15 menit | Utama untuk low/very-low glucose |
| `SRC-CLIN-NIDDK-DIAG-2026` | NIH/NIDDK, Diabetes Tests & Diagnosis | 2026 access | [NIDDK](https://www.niddk.nih.gov/health-information/diabetes/overview/tests-diagnosis) | perbedaan fasting/random/OGTT, satu hasil, konfirmasi diagnosis | Sumber pemerintah pelengkap ADA; meter rumahan tidak menetapkan diagnosis |
| `SRC-CLIN-CDC-HYPO-2024` | CDC, Treatment of Low Blood Sugar | 2024 | [CDC](https://www.cdc.gov/diabetes/treatment/treatment-low-blood-sugar-hypoglycemia.html) | <70, aturan 15-15, hipoglikemia berat | Sumber pemerintah pelengkap ADA untuk edukasi tindakan awal |
| `SRC-CLIN-NCCIH-SUPPLEMENT-INTERACTIONS-2026` | NCCIH, How Medications and Supplements Can Interact | 2026 access | [NCCIH](https://www.nccih.nih.gov/health/know-science/how-medications-and-supplements-can-interact/introduction) | interaksi obat/suplemen dan pentingnya disclosure ke tenaga kesehatan | Edukasi keamanan; tidak memberi instruksi obat individual |
| `SRC-CLIN-WHO-HB-2024` | WHO, Guideline on haemoglobin cutoffs | 2024 | [WHO](https://www.who.int/publications/i/item/9789240088542) | cutoff dan tingkat anemia per umur/sex | Sumber global utama; pregnancy di luar scope |
| `SRC-CLIN-WHO-HB-TABLE` | WHO/NCBI Bookshelf, Table of anaemia severity | 2024 | [NCBI](https://www.ncbi.nlm.nih.gov/books/NBK602185/table/ch5.tab3/) | tabel exact g/L/g/dL | Reproduksi tabel WHO; lisensi WHO perlu diperhatikan untuk konten |
| `SRC-CLIN-MAYO-HGB` | Mayo Clinic Laboratories, Hemoglobin Blood reference values | 2026 access | [Mayo Labs](https://www.mayocliniclabs.com/test-catalog/Overview/801417) | upper reference dan rentang umur/sex | Reference interval laboratorium; hasil POCT/lab lain dapat berbeda |
| `SRC-CLIN-MAYO-URIC` | Mayo Clinic Laboratories, Uric Acid Serum | 2026 access | [Mayo Labs](https://www.mayocliniclabs.com/test-catalog/overview/8440) | range asam urat umur/sex, hypouricemia <2 | Reference interval; bukan diagnosis gout |
| `SRC-CLIN-ACR-GOUT` | American College of Rheumatology, Gout guideline/patient guidance | 2020/current page | [Guideline](https://rheumatology.org/gout-guideline) | perbedaan hiperurisemia/gout dan prinsip lifestyle | Organisasi profesi; aplikasi tidak mengatur urate-lowering therapy |
| `SRC-CLIN-CDC-GOUT` | CDC, Gout | 2024 access | [CDC](https://www.cdc.gov/arthritis/gout/index.html) | risk foods/drinks dan fakta tidak semua hiperurisemia menjadi gout | Lembaga pemerintah, consumer-facing |
| `SRC-CLIN-MEDLINE-TOTAL-CHOL` | NIH MedlinePlus, Total cholesterol | 2024/current | [MedlinePlus](https://medlineplus.gov/ency/article/007813.htm) | total <200, 200-239, >=240 | Consumer reference; range lab dapat berbeda |
| `SRC-CLIN-MEDLINE-LIPIDS` | NIH MedlinePlus, Cholesterol Levels | 2024/current | [MedlinePlus](https://medlineplus.gov/lab-tests/cholesterol-levels/) | adult/pediatric total, LDL, HDL, TG overview | Target individual bergantung risiko |
| `SRC-CLIN-NHLBI-PEDS-LIPID` | NHLBI, Integrated Cardiovascular Health Guidelines for Children | 2012 | [NHLBI](https://www.nhlbi.nih.gov/health-topics/integrated-guidelines-for-cardiovascular-health-and-risk-reduction-in-children-and-adolescents/integrated-guidelines-for-cardiovascular-health-and-risk-reduction-in-children-and-adolescents-full-report) | pediatric lipid cutoffs | Lebih lama tetapi authoritative pediatric source; review saat ada update |
| `SRC-CLIN-ACC-AHA-LIPID-2026` | ACC/AHA, updated dyslipidemia guideline announcement | 2026 | [ACC](https://www.acc.org/about-acc/press-releases/2026/03/13/18/01/accaha-issue-updated-guideline-for-managing-lipids-cholesterol) | batas interpretasi total tidak cukup untuk risiko/terapi | Mendukung disclaimer risk-based, bukan source angka utama |
| `SRC-CLIN-KEMKES-OBESITY-2025` | Kemenkes RI, PNPK Obesitas | 2025 | [Kemenkes PDF](https://www.kemkes.go.id/app_asset/file_content_download/177312583169afc0c7201788.69076896.pdf) | Asia-Pacific BMI >=23/25, BMI sebagai screening | Sumber nasional; waist tidak digunakan sesuai keputusan produk |
| `SRC-CLIN-WHO-OBESITY-2025` | WHO, Obesity and overweight | 2025 | [WHO](https://www.who.int/news-room/fact-sheets/detail/obesity-and-overweight) | BMI screening dan pediatric BMI-for-age warning | Menegaskan kategori anak berbeda dari dewasa |
| `SRC-CLIN-WHO-CHILD-BMI` | WHO, overweight age 5-19 | current | [WHO](https://www.who.int/data/nutrition/nlis/info/overweight-in-school-age-children-and-adolescents) | bukti bahwa 5-19 membutuhkan sex/age-specific BMI | Dipakai untuk disclaimer fallback, bukan engine percentile baseline |
| `SRC-CLIN-CDC-BMI` | CDC, Adult BMI Categories | 2024 | [CDC](https://www.cdc.gov/bmi/adult-calculator/bmi-categories.html) | BMI adalah screening, bukan diagnosis | Pendukung umum; angka Asia memakai Kemenkes |

## 4. Sumber nutrisi dan lifestyle

| ID | Organisasi/judul | Tahun | URL | Dipakai untuk |
|---|---|---:|---|---|
| `SRC-NUT-WHO-HEALTHY-DIET-2026` | WHO, Healthy diet | 2026 | [WHO](https://www.who.int/en/news-room/fact-sheets/detail/healthy-diet) | pola makan seimbang, whole grains, buah/sayur, serat, gula, lemak, sodium |
| `SRC-NUT-WHO-SODIUM-2026` | WHO, Sodium reduction | 2026 | [WHO](https://www.who.int/news-room/fact-sheets/detail/sodium-reduction) | sodium <2 g/hari, garam <5 g, processed food |
| `SRC-NUT-AHA-DIET-2026` | AHA, Diet and Lifestyle Recommendations | 2026 | [AHA](https://www.heart.org/en/healthy-living/healthy-eating/eat-smart/nutrition-basics/aha-diet-and-lifestyle-recommendations) | heart-healthy overall pattern, unsaturated fats, minimally processed food |
| `SRC-NUT-AHA-SAT-FAT` | AHA, Saturated Fats | 2024 | [AHA](https://www.heart.org/en/healthy-living/healthy-eating/eat-smart/fats/saturated-fats) | mengganti saturated dengan unsaturated, bukan sekadar larangan cholesterol food |
| `SRC-NUT-NHLBI-DASH` | NHLBI, DASH | 2026 access | [NHLBI](https://www.nhlbi.nih.gov/health/dash/living-with-dash) | dietary pattern untuk tekanan darah | Potassium target tidak ditampilkan otomatis karena fungsi ginjal tidak diketahui |
| `SRC-NUT-ADA-EATING` | American Diabetes Association, Eating Well | current | [ADA](https://diabetes.org/food-nutrition/eating-healthy) | diabetes plate, portion, quality carbs |
| `SRC-NUT-WHO-ANAEMIA-2025` | WHO, Anaemia fact sheet | 2025 | [WHO](https://www.who.int/news-room/fact-sheets/detail/anaemia) | banyak penyebab anemia; iron-rich food, vitamin C, tea/coffee timing |
| `SRC-NUT-NIH-IRON` | NIH ODS, Iron Fact Sheet for Health Professionals | current | [NIH](https://ods.od.nih.gov/factsheets/Iron-HealthProfessional/) | heme/non-heme iron, absorption, supplement risks |
| `SRC-NUT-NIH-VITAMIN-C` | NIH ODS, Vitamin C Fact Sheet | current | [NIH](https://ods.od.nih.gov/factsheets/VitaminC-HealthProfessional/) | vitamin C improves non-heme iron absorption |
| `SRC-NUT-NHLBI-IRON-ANAEMIA` | NHLBI, Iron-deficiency anaemia | 2022 | [NHLBI](https://www.nhlbi.nih.gov/health/anemia/iron-deficiency-anemia) | food examples dan tea reducing absorption |
| `SRC-NUT-CDC-WEIGHT-2025` | CDC, Steps for Losing Weight | 2025 | [CDC](https://www.cdc.gov/healthy-weight-growth/losing-weight/index.html) | gradual sustainable weight management, no crash diet |
| `SRC-NUT-WHO-PHYSICAL-ACTIVITY-2024` | WHO, Physical activity fact sheet | 2024/current | [WHO](https://www.who.int/news-room/fact-sheets/detail/physical-activity) | manfaat aktivitas dan konteks aktivitas mingguan orang dewasa | Sesuaikan kemampuan; kondisi klinis memerlukan arahan profesional |
| `SRC-NUT-CDC-SLEEP-2024` | CDC, About Sleep | 2024/current | [CDC](https://www.cdc.gov/sleep/about/index.html) | kebutuhan tidur dewasa dan kebiasaan tidur sehat | Edukasi umum; masalah menetap perlu evaluasi |

## 5. Sumber kanker dan pembelajaran

| ID | Organisasi/judul | Tahun | URL | Dipakai untuk |
|---|---|---:|---|---|
| `SRC-CAN-KEMKES-NETWORK-2024` | Kemenkes, Juknis Jejaring Pengampuan Pelayanan Kanker | 2024 | [PDF](https://renbut.kemkes.go.id/regulasi/Kepdirjen%20Nomor%20HK.02.02.D.40555.2024%20tentang%20Petunjuk%20Teknis%20Penyelenggaraan%20Rumah%20Sakit%20Jejaring%20Pengampuan%20Pelayanan%20Kanker.pdf) | konteks deteksi dini payudara, serviks, paru di Indonesia |
| `SRC-CAN-WHO-GENERAL-2026` | WHO, Cancer | 2026 | [WHO](https://www.who.int/news-room/fact-sheets/detail/cancer) | prinsip pencegahan dan deteksi dini |
| `SRC-CAN-WHO-BREAST-2026` | WHO, Breast cancer | 2026 | [WHO](https://www.who.int/news-room/fact-sheets/detail/breast-cancer) | tanda, early diagnosis, screening distinction |
| `SRC-CAN-WHO-CERVICAL-2026` | WHO, Cervical cancer | 2026 | [WHO](https://www.who.int/news-room/fact-sheets/detail/cervical-cancer) | HPV, vaksin, screening, tanda |
| `SRC-CAN-WHO-LUNG-2026` | WHO, Lung cancer | 2026 | [WHO](https://www.who.int/news-room/fact-sheets/detail/lung-cancer) | tobacco/paparan, gejala, high-risk screening context |
| `SRC-CAN-NCI-BLADDER` | US National Cancer Institute, Bladder Cancer Symptoms | 2023 | [NCI](https://www.cancer.gov/types/bladder/symptoms) | hematuria dan gejala lain |
| `SRC-CAN-KEMKES-BLADDER` | Kemenkes Keslan, Kanker Kandung Kemih | 2022 | [Kemenkes](https://keslan.kemkes.go.id/view_artikel/1909/kanker-kandung-kemih) | konteks bahasa Indonesia, gejala |
| `SRC-CAN-USPSTF-BLADDER` | USPSTF, Bladder Cancer Screening | 2011/current page | [USPSTF](https://www.uspreventiveservicestaskforce.org/uspstf/document/RecommendationStatementFinal/bladder-cancer-in-adults-screening) | evidence insufficient untuk screening asymptomatic adults |

## 6. Privasi, Play Store, dan teknis

| ID | Sumber | Tahun | URL | Dipakai untuk |
|---|---|---:|---|---|
| `SRC-LAW-ID-PDP-2022` | UU RI No. 27/2022 Pelindungan Data Pribadi | 2022 | [JDIH Komdigi](https://jdih.komdigi.go.id/produk_hukum/view/id/832/t/undangundang%2Bnomor%2B27%2Btahun%2B2022) | data kesehatan sebagai data spesifik, consent/security/minimization |
| `SRC-LAW-ID-REKAM-MEDIS-2022` | Permenkes No. 24/2022 Rekam Medis | 2022 | [JDIH Kemenkes](https://jdih.kemkes.go.id/common/dokumen/2022permenkes024.pdf) | prinsip keamanan/kerahasiaan; applicability formal perlu legal review |
| `SRC-PLAY-HEALTH-DECLARATION` | Google Play, Health Apps Declaration | current | [Play Console Help](https://support.google.com/googleplay/android-developer/answer/14738291?hl=en) | declaration requirement |
| `SRC-PLAY-HEALTH-POLICY` | Google Play, Health Content and Services | current | [Play Console Help](https://support.google.com/googleplay/android-developer/answer/16679511?hl=en) | disclaimer, privacy policy, harmful/misleading health functionality |
| `SRC-PLAY-DATA-SAFETY` | Google Play, Data Safety | current | [Play Console Help](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) | disclosure of health/personal data and SDK behavior |
| `SRC-PLAY-USER-DATA` | Google Play, User Data policy | current | [Play Console Help](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) | privacy policy content, retention/deletion, sensitive data |
| `SRC-ANDROID-APP-ID` | Android Developers, Configure app module | 2026 | [Android](https://developer.android.com/build/configure-app-module?hl=en) | application ID/namespace and immutability after publication |
| `SRC-FONT-GOOGLE-FONTS` | Google Fonts | current | [Google Developers](https://developers.google.com/fonts) | font open-source availability/license check |
| `SRC-FONT-GOOGLE-SANS` | Google Sans specimen | current | [Google Fonts](https://fonts.google.com/specimen/Google%2BSans) | selected primary font |

## 7. Sumber yang sengaja tidak dijadikan dasar final

- Cut-off dalam `implementation_plan.md`: berguna sebagai draft, tetapi beberapa angka/larangan terlalu sederhana.
- Screenshot dan UI proposal lama: referensi historis, bukan design contract.
- Dummy articles Kaldu PKV: pola data/UI saja; beberapa teks memiliki encoding rusak dan klaim perlu diverifikasi ulang.
- Blog komersial, hasil pencarian tanpa penerbit, social media, dan artikel tanpa review klinis: tidak dipakai sebagai sumber rule.

## 8. Review cadence

Periksa registry:

- sebelum setiap release publik;
- ketika Kemenkes/WHO/organisasi profesi menerbitkan update;
- ketika clinical reviewer meminta koreksi;
- paling lambat 12 bulan setelah review terakhir untuk source yang berubah cepat;
- segera jika link mati atau pedoman dicabut.

Perubahan sumber harus memicu evaluasi apakah `ruleSetVersion`, `contentVersion`, atau keduanya perlu dinaikkan.
