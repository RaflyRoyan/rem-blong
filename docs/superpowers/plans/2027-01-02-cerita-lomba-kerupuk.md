# Rencana: cerita lomba makan kerupuk

**Spec:** `docs/superpowers/specs/2027-01-02-cerita-lomba-kerupuk-design.md`

**Arsitektur:** adegan tetap fungsi dari waktu. Properti lomba ada di `Contest`, yang dimiliki `Stage` dan disembunyikan oleh `Stage.reset()`. Dikerjakan langsung di satu sesi.

## 1. Suara dan kalimat
- [x] `suara.js`: tambah `kejar`, hapus `bubar`, `satu_lagi`, `bejo_lho`, `bejo_bukan`, dan `pak_rt_1`. Nomor Pak RT digeser agar sama dengan `Lecture.LINES`.
- [x] `audio.gd` dan `lecture.gd` mengikuti. Uji: jumlah suara Pak RT sama dengan jumlah kalimat.

## 2. Properti
- [x] `contest.gd`: `hang(time)`, `snag(grip, since, dropped, seen)`, `clear()`.
- [x] `bike.gd`: tuas rem kanan terpisah, `droop(amount)` dari 0 sampai 1. `PlayerView.reset()` mengembalikannya ke 0.

## 3. Adegan
- [x] `intro.gd`: `CONTEST_SEEN` 2,7; `BRAKE_FAILS` 4,2; `CRASHES_THROUGH` 6,0; `STUNNED` 7,2; `ANGRY` 8,0; `ESCAPES` 9,7; `LENGTH` 11,0; `AGAIN_FROM = ANGRY`.
- [x] `ending.gd`: `BRAKE_TESTED` 6,0; `LECTURED` 8,0; `LENGTH` 12,0.
- [x] Hapus `brawlers`, debu, `Cast.perusuh`, `perusuh.glb`, dan resepnya.

## 4. Uji dan bukti
- [x] Sepeda tidak pernah melambat di pembuka.
- [x] Properti lomba hilang dan warga membawa barangnya lagi, kapan pun adegan dilewati.
- [x] Tuas rem lurus lagi saat bermain.
- [x] Semua uji lulus, tiap adegan dilihat dari tangkapan layar, README diperbarui, APK release dibuat ulang.
