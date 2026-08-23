# Clinical Rule Traceability

Rule set: `clinical-2026.1`
Status: **Clinical review required before public release**
Canonical context: non-pregnant; assumed capillary/POCT input where applicable; no device-specific calibration.

## 1. Safety statement

Matriks ini adalah kontrak mesin edukasi, bukan pedoman diagnosis mandiri. Satu hasil POCT, satu nilai Hb, satu lipid panel, atau satu tekanan darah tidak cukup untuk menetapkan diagnosis tanpa konteks, teknik pengukuran, konfirmasi, gejala, dan penilaian tenaga kesehatan.

Kehamilan tidak didukung. Usia di bawah cakupan sumber memakai fallback kelompok usia terendah dan wajib menghasilkan:

```text
outOfSupportedAgeRange = true
actionLevel >= repeatOrConfirm
disclaimer = "Rentang usia ini belum didukung secara khusus. Hasil memakai acuan usia terdekat dan hanya bersifat edukatif. Konsultasikan dengan tenaga kesehatan."
```

## 2. Status dan action level

| Status | Makna numerik |
|---|---|
| `veryLow` | sangat jauh di bawah threshold dan dapat memerlukan tindakan cepat |
| `low` | di bawah reference/cutoff |
| `normal` | di dalam reference/cutoff yang dipakai aplikasi |
| `caution` | borderline, mild, elevated, atau perlu pengulangan |
| `high` | di atas threshold tinggi |

| Action level | UI behavior |
|---|---|
| `selfCare` | pertahankan kebiasaan sehat dan cek berkala |
| `repeatOrConfirm` | ulang/konfirmasi dengan teknik dan fasilitas yang sesuai |
| `clinicalReview` | diskusikan dengan tenaga kesehatan/fasyankes |
| `urgentCare` | cari pertolongan segera; makanan bukan prioritas |

## 3. Unit dan evaluasi boundary

| Metric | Canonical unit | Display default |
|---|---|---|
| Uric acid | mg/dL | 1 decimal |
| Glucose | mg/dL | integer |
| Hemoglobin | g/dL | 1 decimal |
| Total/LDL/HDL/TG | mg/dL | integer |
| Blood pressure | mmHg | integer |
| BMI | kg/m² | 1 decimal |

Rule dievaluasi memakai full-precision canonical value. Rounding hanya untuk tampilan. Notasi `a-b` berarti inklusif kedua sisi kecuali ditulis `<` atau `>=`.

---

## 4. Asam urat

Sources: `SRC-CLIN-MAYO-URIC`, didukung `SRC-CLIN-ACR-GOUT`, `SRC-CLIN-CDC-GOUT`.

### 4.1 Reference interval laki-laki

| Rule population | Low reference | High reference | Rule ID prefix |
|---|---:|---:|---|
| <1 tahun | 2.4 | 5.4 | `RULE-UA-M-U1-FALLBACK` |
| 1-10 | 2.4 | 5.4 | `RULE-UA-M-01-10` |
| 11 | 2.7 | 5.9 | `RULE-UA-M-11` |
| 12 | 3.1 | 6.4 | `RULE-UA-M-12` |
| 13 | 3.4 | 6.9 | `RULE-UA-M-13` |
| 14 | 3.7 | 7.4 | `RULE-UA-M-14` |
| 15 | 4.0 | 7.8 | `RULE-UA-M-15` |
| >=16 | 3.7 | 8.0 | `RULE-UA-M-16P` |

### 4.2 Reference interval perempuan

| Rule population | Low | High | Rule ID prefix |
|---|---:|---:|---|
| <1 tahun | 2.1 | 4.9 | `RULE-UA-F-U1-FALLBACK` |
| 1 | 2.1 | 4.9 | `RULE-UA-F-01` |
| 2 | 2.1 | 5.0 | `RULE-UA-F-02` |
| 3 | 2.2 | 5.1 | `RULE-UA-F-03` |
| 4 | 2.3 | 5.2 | `RULE-UA-F-04` |
| 5 | 2.3 | 5.3 | `RULE-UA-F-05` |
| 6 | 2.3 | 5.4 | `RULE-UA-F-06` |
| 7-8 | 2.3 | 5.5 | `RULE-UA-F-07-08` |
| 9-10 | 2.3 | 5.7 | `RULE-UA-F-09-10` |
| 11 | 2.3 | 5.8 | `RULE-UA-F-11` |
| 12 | 2.3 | 5.9 | `RULE-UA-F-12` |
| >=13 | 2.7 | 6.1 | `RULE-UA-F-13P` |

### 4.3 Status derivation

Untuk setiap interval `[L,H]`:

| Condition | Status | Action | Summary |
|---|---|---|---|
| value <2.0 | `veryLow` | `clinicalReview` | sangat rendah; hypouricemia dapat memiliki berbagai penyebab |
| 2.0 <= value <L | `low` | `repeatOrConfirm` | di bawah reference range |
| L <= value <=H | `normal` | `selfCare` | dalam reference range yang dipakai aplikasi |
| value >H | `high` | `clinicalReview` | di atas reference range; tidak sama dengan diagnosis gout |

Jika `L <=2.0`, rule very-low tetap memiliki prioritas, lalu low dimulai pada 2.0.

**Disclaimer wajib:** reference range dapat berbeda menurut metode/laboratorium. Hiperurisemia tidak selalu berarti gout dan gout memerlukan penilaian klinis.

---

## 5. Glukosa darah

Sources: `SRC-CLIN-KEMKES-CKG-2026`, `SRC-CLIN-ADA-2026-DIAG`, `SRC-CLIN-ADA-2026-HYPO`.

### 5.1 Common low rules

| Rule ID | Value mg/dL | Status | Action |
|---|---:|---|---|
| `RULE-GLU-ANY-VERY-LOW` | <54 | `veryLow` | `urgentCare` |
| `RULE-GLU-ANY-LOW` | 54-69 | `low` | `repeatOrConfirm`; urgent if confusion, fainting, seizure, unable to swallow |

Low rule mengalahkan subtype rules. Pada pengguna sadar dan dapat menelan, edukasi akut mengacu `NUT-GLU-LOW`; bila tidak sadar/tidak dapat menelan, jangan memberi makan/minum dan cari bantuan darurat.

### 5.2 Gula darah puasa (`fasting`)

Puasa berarti tanpa asupan kalori minimal 8 jam.

| Rule ID | Value mg/dL | Status | Action | UI wording |
|---|---:|---|---|---|
| `RULE-GLU-FAST-NORMAL` | 70-99 | `normal` | `selfCare` | rentang normal |
| `RULE-GLU-FAST-CAUTION` | 100-125 | `caution` | `repeatOrConfirm` | rentang peningkatan risiko/prediabetes; perlu konfirmasi |
| `RULE-GLU-FAST-HIGH` | >=126 | `high` | `clinicalReview` | memenuhi ambang skrining tinggi; diagnosis perlu hasil konfirmasi bila tidak ada hiperglikemia jelas |

### 5.3 Gula darah sewaktu (`random`)

| Rule ID | Value mg/dL | Status | Action | UI wording |
|---|---:|---|---|---|
| `RULE-GLU-RANDOM-NORMAL` | 70-139 | `normal` | `selfCare` | dalam rentang skrining normal yang dipakai aplikasi |
| `RULE-GLU-RANDOM-CAUTION` | 140-199 | `caution` | `repeatOrConfirm` | perlu pemeriksaan ulang/puasa sesuai arahan nakes |
| `RULE-GLU-RANDOM-HIGH` | >=200 | `high` | `clinicalReview` | tinggi; dapat menjadi kriteria diabetes hanya bila disertai gejala klasik/krisis, selain itu perlu konfirmasi |

Jika value >=200 dan terdapat haus/BAK berlebihan, berat turun tanpa sebab, muntah, napas cepat, penurunan kesadaran, atau dehidrasi berat, UI menaikkan pesan ke `urgentCare` berdasarkan symptom safety prompt, bukan diagnosis otomatis.

### 5.4 Dua jam setelah makan (`twoHourPostMeal`)

| Rule ID | Value mg/dL | Status | Action |
|---|---:|---|---|
| `RULE-GLU-2H-NORMAL` | 70-139 | `normal` | `selfCare` |
| `RULE-GLU-2H-CAUTION` | 140-199 | `caution` | `repeatOrConfirm` |
| `RULE-GLU-2H-HIGH` | >=200 | `high` | `clinicalReview` |

**Batasan:** ambang diagnostik ADA `2-h PG` secara formal merujuk OGTT 75 g, bukan makan biasa. Karena UX memakai “2 jam setelah makan”, hasil harus dilabeli edukasi/skrining dan tidak disebut diagnosis. Content review perlu memastikan istilah Indonesia tidak menyamakan GD2JPP dengan OGTT.

### 5.5 Population fallback

Kehamilan tidak didukung. Untuk usia <18, nilai numerik di atas digunakan sebagai fallback edukatif dengan age disclaimer dan tidak pernah menghasilkan label diagnosis.

---

## 6. Tekanan darah

Sources: `SRC-CLIN-KEMKES-CKG-2026`, `SRC-CLIN-KEMKES-HTN-2026`, `SRC-CLIN-AHA-LOW-BP`, `SRC-CLIN-WHO-HTN-2025`.

### 6.1 Classification

Engine mengevaluasi sistolik dan diastolik; kategori paling berat menang. Kedua nilai harus berasal dari satu input.

| Rule ID | Sistolik | Diastolik | Status | Detail | Action |
|---|---:|---:|---|---|---|
| `RULE-BP-LOW` | <90 **atau** | <60 | `low` | tekanan darah rendah | `selfCare` bila tanpa gejala; `clinicalReview` bila pusing/pingsan/lemah |
| `RULE-BP-NORMAL` | 90-129 **dan** | 60-84 | `normal` | normal | `selfCare` |
| `RULE-BP-CAUTION` | 130-139 **atau** | 85-89 | `caution` | prehipertensi/normal-tinggi | `repeatOrConfirm` |
| `RULE-BP-HIGH-G1` | 140-159 **atau** | 90-99 | `high` | hipertensi derajat 1 range | `clinicalReview` |
| `RULE-BP-HIGH-G2` | 160-179 **atau** | 100-109 | `high` | hipertensi derajat 2 range | `clinicalReview` lebih cepat |
| `RULE-BP-HIGH-G3` | >=180 **atau** | >=110 | `high` | hipertensi derajat 3 range | `clinicalReview` segera; `urgentCare` jika tanda kerusakan organ akut |

Conflict example: 150/105 -> G2 karena diastolik lebih berat. 125/55 -> low. Jika kombinasi low/high yang sangat tidak lazim, tampilkan verify-input prompt lalu kategori action tertinggi.

### 6.2 Urgent symptom triggers

Pada `RULE-BP-HIGH-G3`, symptom prompt sederhana:

- nyeri dada;
- sesak berat;
- kelemahan/baal satu sisi;
- sulit bicara/kebingungan;
- perubahan penglihatan berat;
- pingsan/kejang;
- sakit kepala sangat berat mendadak.

Jawaban “ya” -> `urgentCare`. Jawaban “tidak” tetap menganjurkan evaluasi segera/ulang terarah, bukan menunggu rekomendasi makanan.

### 6.3 Disclaimer

Satu pengukuran tidak menetapkan diagnosis hipertensi. Pengukuran harus dilakukan dengan manset sesuai ukuran, posisi benar, istirahat, dan konfirmasi sesuai tenaga kesehatan. Untuk usia <18, tabel dewasa adalah fallback dan flag usia wajib.

---

## 7. Hemoglobin

Primary lower/severity source: `SRC-CLIN-WHO-HB-2024`, `SRC-CLIN-WHO-HB-TABLE`. Upper reference: `SRC-CLIN-MAYO-HGB`. Nutrition/cause disclaimer: `SRC-NUT-WHO-ANAEMIA-2025`.

### 7.1 Age/sex bands

#### Usia 5-10 (fallback pediatric support)

| Age | Sex | Severe `<` | Moderate | Mild | Normal lower | Normal upper |
|---|---|---:|---:|---:|---:|---:|
| 5 | all | 8.0 | 8.0-10.9 | 11.0-11.4 | 11.5 | 14.3 |
| 6-8 | all | 8.0 | 8.0-10.9 | 11.0-11.4 | 11.5 | 14.3 |
| 9-10 | all | 8.0 | 8.0-10.9 | 11.0-11.4 | 11.5 | 14.7 |

#### Usia 11

WHO lower band masih 5-11; Mayo upper sex-specific grouping.

| Sex | Severe `<` | Moderate | Mild | Normal | High `>` |
|---|---:|---:|---:|---|---:|
| male | 8.0 | 8.0-10.9 | 11.0-11.4 | 11.5-15.7 | 15.7 |
| female | 8.0 | 8.0-10.9 | 11.0-11.4 | 11.5-14.8 | 14.8 |

#### Usia 12-14

| Sex | Severe `<` | Moderate | Mild | Normal | High `>` |
|---|---:|---:|---:|---|---:|
| male | 8.0 | 8.0-10.9 | 11.0-11.9 | 12.0-15.7 | 15.7 |
| female | 8.0 | 8.0-10.9 | 11.0-11.9 | 12.0-14.8 | 14.8 |

#### Usia 15-17

| Sex | Severe `<` | Moderate | Mild | Normal | High `>` |
|---|---:|---:|---:|---|---:|
| male | 8.0 | 8.0-10.9 | 11.0-12.9 | 13.0-16.9 | 16.9 |
| female | 8.0 | 8.0-10.9 | 11.0-11.9 | 12.0-14.8 | 14.8 |

#### Dewasa non-hamil

| Sex | Severe `<` | Moderate | Mild | Normal | High `>` |
|---|---:|---:|---:|---|---:|
| male | 8.0 | 8.0-10.9 | 11.0-12.9 | 13.0-16.6 | 16.6 |
| female | 8.0 | 8.0-10.9 | 11.0-11.9 | 12.0-15.0 | 15.0 |

WHO severity table menyebut dewasa 15-65; untuk >65 aplikasi memperpanjang adult sex range sebagai screening dengan disclaimer bahwa reference interval dapat berbeda.

### 7.2 Status mapping

| Severity/reference | Status | Action | Rule suffix |
|---|---|---|---|
| severe anaemia range | `veryLow` | `urgentCare` bila sesak istirahat, nyeri dada, pingsan, sangat lemah; selain itu `clinicalReview` segera | `VERY-LOW` |
| moderate anaemia range | `low` | `clinicalReview` | `LOW` |
| mild anaemia range | `caution` | `repeatOrConfirm` / `clinicalReview` | `CAUTION` |
| normal interval | `normal` | `selfCare` | `NORMAL` |
| above upper reference | `high` | `repeatOrConfirm` / `clinicalReview` | `HIGH` |

Rule ID form: `RULE-HGB-{ageBand}-{sex}-{suffix}`.

### 7.3 Hb-specific disclaimers

- Hb rendah adalah tanda, bukan penyebab; tidak semua anemia disebabkan kekurangan zat besi.
- Aplikasi tidak menganjurkan suplemen zat besi atau obat.
- Hb tinggi dapat berhubungan dengan dehidrasi atau kondisi lain dan memerlukan konfirmasi.
- WHO cutoffs dapat memerlukan penyesuaian altitude/smoking; lokasi dan smoking tidak dikumpulkan, sehingga app tidak menyesuaikan.
- Kehamilan tidak didukung.
- Usia <5 memakai tabel umur 5 sebagai fallback dengan flag usia.

---

## 8. Lipid profile

Sources: `SRC-CLIN-KEMKES-CKG-2026`, `SRC-CLIN-MEDLINE-TOTAL-CHOL`, `SRC-CLIN-MEDLINE-LIPIDS`, `SRC-CLIN-NHLBI-PEDS-LIPID`, `SRC-CLIN-ACC-AHA-LIPID-2026`.

### 8.1 Total cholesterol

| Population | Normal | Caution | High | Rule IDs |
|---|---:|---:|---:|---|
| <=19 years | <170 | 170-199 | >=200 | `RULE-TC-PED-*` |
| >=20 years | <200 | 200-239 | >=240 | `RULE-TC-ADULT-*` |

Status: normal/caution/high. Action caution `repeatOrConfirm`; high `clinicalReview`.

External check uses total cholesterol only. Personal history may include full profile.

### 8.2 LDL cholesterol

| Population | Normal | Caution | High | Notes |
|---|---:|---:|---:|---|
| <=19 years | <110 | 110-129 | >=130 | pediatric general cutoff |
| >=20 years | <100 | 100-129 | >=130 | Kemenkes calls >=130 abnormal; personal targets may be lower by CVD risk |

### 8.3 HDL cholesterol

Karena higher HDL umumnya favorable, status `high` tidak digunakan untuk HDL.

| Population | Low | Normal | Optimal sublabel |
|---|---:|---:|---:|
| <=19 years | <=45 | >45 | not separately classified |
| adult male | <40 | 40-59 | >=60 |
| adult female | <50 | 50-59 | >=60 |

Low -> `status=low`, `actionLevel=clinicalReview` dalam konteks profil risiko; normal/optimal -> `status=normal`.

### 8.4 Triglycerides

| Population | Normal | Caution | High | Very high detail |
|---|---:|---:|---:|---:|
| age 0-9 | <75 | 75-99 | >=100 | n/a |
| age 10-19 | <90 | 90-129 | >=130 | n/a |
| >=20 | <150 | 150-199 | 200-499 | >=500 |

Adult >=500 tetap `status=high` tetapi `actionLevel=clinicalReview` segera karena tingkat sangat tinggi perlu evaluasi. Jangan menyarankan terapi obat.

### 8.5 Combined panel behavior

- Interpretasikan setiap analyte secara terpisah.
- Overall card mengambil action level tertinggi dan menampilkan seluruh abnormal analytes.
- Jangan menghitung risiko kardiovaskular hanya dari total cholesterol.
- Treatment target LDL bergantung risiko, riwayat, usia, diabetes, penyakit ginjal, dan lain-lain yang tidak dikumpulkan.
- Untuk usia di bawah pediatric band source, pakai band terendah + flag.

---

## 9. Indeks Massa Tubuh

Sources utama: `SRC-CLIN-KEMKES-CKG-2026`, `SRC-CLIN-KEMKES-OBESITY-2025`. Pediatric disclaimer: `SRC-CLIN-WHO-OBESITY-2025`, `SRC-CLIN-WHO-CHILD-BMI`.

Formula:

```text
BMI = weightKg / (heightCm / 100)^2
```

### 9.1 Adult Asia-Pacific classification (>=18)

| Rule ID | BMI | Status | Detail | Action |
|---|---:|---|---|---|
| `RULE-BMI-ADULT-LOW` | <18.5 | `low` | underweight | `clinicalReview` bila tidak disengaja/gejala; otherwise repeat/self-care |
| `RULE-BMI-ADULT-NORMAL` | 18.5-22.9 | `normal` | normal | `selfCare` |
| `RULE-BMI-ADULT-CAUTION` | 23.0-24.9 | `caution` | overweight | `selfCare` + gradual lifestyle review |
| `RULE-BMI-ADULT-HIGH-1` | 25.0-29.9 | `high` | obesity class I (Asia-Pacific) | `clinicalReview` |
| `RULE-BMI-ADULT-HIGH-2` | >=30.0 | `high` | obesity class II | `clinicalReview` |

### 9.2 Under-18 fallback

Per keputusan produk, tabel adult Asia-Pacific dipakai sebagai fallback agar flow tetap sederhana. Namun WHO menyatakan BMI anak/remaja seharusnya dinilai menurut usia dan jenis kelamin.

Rules: `RULE-BMI-U18-FALLBACK-*` dengan:

- `outOfSupportedAgeRange=true`;
- tidak menampilkan label diagnosis obesitas definitif;
- wording “estimasi berdasarkan rentang dewasa terdekat”;
- tidak menghasilkan calorie deficit, weight-loss target, atau food restriction untuk anak;
- action abnormal minimal `clinicalReview`.

### 9.3 BMI disclaimer

IMT adalah alat screening dan tidak mengukur komposisi tubuh secara langsung. Kondisi klinis, massa otot, pertumbuhan, dan distribusi lemak dapat mengubah makna.

---

## 10. Age fallback matrix

| Metric | Supported detailed range | Fallback behavior |
|---|---|---|
| Uric acid | >=1 (sex/age intervals) | <1 -> age 1/lowest band + flag |
| Glucose | adult screening/diagnosis sources | <18 -> same numeric screening ranges + flag, no diagnostic wording |
| Blood pressure | >=18 Kemenkes adult | <18 -> adult lowest table + flag, recommend pediatric review |
| Hemoglobin | >=5 in app detailed table | <5 -> age 5 + flag; pregnancy unsupported |
| Lipids | pediatric/adult general ranges | below lowest source -> lowest band + flag |
| BMI | >=18 Asia-Pacific | <18 -> adult fallback + strong warning; no weight-loss prescription |

## 11. Symptom content rules

Symptoms are educational content, not inputs for primary numeric classification except safety escalation. Every symptom block MUST say:

> Sebagian orang dapat mengalami gejala berikut, tetapi gejala ini tidak memastikan penyebab dan hasil angka tunggal bukan diagnosis.

Never assert symptoms that are poorly specific as evidence of cholesterol/uric acid diagnosis. For high cholesterol, default text should state it often has no symptoms.

## 12. Rule QA matrix

For every boundary `B`, generate tests:

- `B - epsilon`;
- `B`;
- `B + epsilon`;
- alternate input unit producing the same canonical value;
- age one day below/at band transition;
- male/female where relevant;
- missing/unknown sex failure;
- out-of-supported-age fallback;
- snapshot rule/source/recommendation IDs.

For BP, test every combination around 90/60, 130/85, 140/90, 160/100, 180/110 and verify worst-component selection.

## 13. Required clinical review decisions

1. Approve Mayo-based uric/Hb upper ranges for generic POCT use.
2. Approve extending WHO Hb severity to >65.
3. Approve under-age fallback wording for glucose/BP/BMI.
4. Confirm whether `twoHourPostMeal` remains distinct from formal OGTT in UI.
5. Approve urgent symptom prompts and emergency wording.
6. Approve pediatric lipid bands or restrict full lipid interpretation to older users.
7. Confirm all unit conversion constants and display rounding against selected POCT devices if devices become known.
