# Cerita baru: lomba makan kerupuk

Status: menunggu persetujuan.

## Tujuan

Cerita sekarang terasa tidak nyambung. Penyebab yang ditemukan di kode:

- Bejo melambat sampai hampir diam, baru berteriak "REM BLONG!!!".
- Warga menuduhnya ikut tawuran tanpa alasan yang terlihat.
- Rem blong dan tawuran adalah dua kebetulan yang tidak berhubungan.
- Di akhir, kesalahpahamannya tidak pernah terungkap.

Cerita baru punya satu penyebab: **remnya blong, jadi lombanya berantakan, jadi warga mengejar.** Pemain harus bisa memahaminya tanpa membaca teks.

## Pendekatan

1. **Maling gorengan.** Bejo tidak bisa berhenti untuk membayar. Jelas, tetapi butuh banyak suara baru.
2. **Tawuran dengan barang bukti.** Perubahan kecil, tetapi rem blong tetap kebetulan.
3. **Mengacaukan lomba 17 Agustus. Dipilih pemilik proyek.** Cocok dengan kampungnya dan lucu dilihat, tetapi butuh properti baru.

## Adegan pembuka, sekitar 11 detik

| Detik | Yang terlihat | Teks | Suara |
|---|---|---|---|
| 0,0 | Bejo meluncur santai | Bejo: "Pulang ah. Gorengannya keburu dingin..." | `bejo_pulang` |
| 2,7 | Empat warga berjajar, tangan di belakang, berebut menggigit kerupuk yang tergantung di tali. Spanduk lomba di atasnya | "LOMBA MAKAN KERUPUK" | Suasana saja |
| 4,2 | Bejo kaget dan menarik rem. Tuas rem terkulai, sepeda tetap kencang | Bejo: "REM BLONG!!!" | `bejo_rem_blong` |
| 6,0 | Bejo menerobos tengah barisan. Tali tersangkut di setang, kerupuk beterbangan | "KRAUK!" | `smash` |
| 7,2 | Warga melongo sebentar, lalu marah dan menunjuk | Warga: "BERHENTI! KEJAR!" | `kejar` (baru dirakit) |
| 9,7 | Warga berlari, kamera pindah ke posisi bermain | "KABUR!" | Keramaian |

- Sepeda tidak pernah melambat.
- Yang mengejar adalah empat peserta lomba itu sendiri. Mereka tertinggal di belakang Bejo karena ia baru saja melewati mereka.
- Tali kerupuk lepas dari setang saat permainan mulai, supaya tidak menutupi jalan.
- Main lagi dari layar tamat dimulai dari "BERHENTI! KEJAR!".
- Adegan tetap bisa dilewati dengan ketukan.

## Adegan penutup, sekitar 12 detik

1. Bejo tertangkap: "Ampun! Saya cuma lewat! Rem saya blong!" Tidak berubah.
2. Bejo dijewer. Tidak berubah.
3. **Baru, 2 detik:** Pak RT datang dan menekan tuas rem sepeda Bejo. Tuasnya terkulai. Teks: "Klek. Beneran blong." Warga berhenti marah.
4. Pak RT tetap berceramah dengan satu kalimat lucu acak.

Jadi Bejo terbukti jujur, tetapi tetap diceramahi.

## Suara

Tidak perlu rekaman ElevenLabs baru. `kejar` dirakit dari rekaman `berhenti`, `kejar`, dan `tangkap` yang sudah ada di `tools/suara/warga`. Suara yang tidak terpakai lagi dihapus dari game: `bejo_lho`, `bejo_bukan`, `bubar`, dan `satu_lagi`. Rekaman aslinya tetap disimpan.

Kalimat Pak RT "Kamu ini tawuran apa balapan sepeda?" dihapus karena tawurannya sudah tidak ada. Tersisa sembilan kalimat.

## Yang berubah

- `intro.gd`, `ending.gd`, `stage.gd`, `cast.gd`, `lecture.gd`, `audio.gd`, `game.gd`, dan `suara.js`
- Properti baru dari kode: tiang, tali, kerupuk, dan spanduk. Tuas rem dibuat bisa terkulai di semua sepeda.
- Pelaku tawuran dihapus, termasuk `perusuh.glb` dan resepnya di `pahat.js`.
- Uji alur, suara, tokoh, dan ceramah disesuaikan. Uji baru: sepeda tidak pernah melambat di pembuka, dan properti lomba hilang setelah adegan dilewati.
- Cerita di README, gambar "Salah paham", dan bagian cerita di desain utama diperbarui.

## Batasan

- Cara main, rintangan, kesulitan, dan tabungan tidak berubah.
- Bejo merusak lomba karena kecelakaan, bukan sengaja. Tidak ada yang terluka atau dikeroyok.
- Tidak menambah beban saat bermain: properti lomba disembunyikan begitu permainan mulai.

## Diserahkan ke pembuat

Sudut kamera, bentuk properti, dan penyetelan detik.
