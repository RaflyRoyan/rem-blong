# Rem Blong

Endless runner 3D untuk Android, berlatar kampung Indonesia. Rem sepeda Bejo blong, lomba makan kerupuk jadi berantakan, dan satu kampung mengejarnya.

*A 3D endless runner for Android set in an Indonesian neighbourhood. Bejo's brakes fail, he rides straight through a cracker-eating contest, and the whole neighbourhood gives chase. Built with Godot 4 and GDScript.*

<p align="center">
  <img src="docs/readme/main.gif" width="270" alt="Bejo minum jamu kuat, menabrak mobil sampai terpental, lalu akhirnya menabrak angkot dan tertangkap warga">
</p>

## Cerita

Bejo sedang pulang membawa gorengan. Di depannya, warga asyik lomba makan kerupuk. Ia menarik rem, dan remnya blong. Bejo menerobos lomba sampai tali kerupuknya ikut terseret. Warga mengira ia sengaja: "Berhenti! Kejar!" Bejo juga maunya berhenti.

Kalau tertangkap, ia dijewer. Pak RT lalu mencoba remnya, dan ternyata memang blong. Bejo tetap diceramahi.

<table>
  <tr>
    <td><img src="docs/readme/judul.jpg" alt="Layar judul"></td>
    <td><img src="docs/readme/salah-paham.jpg" alt="Warga peserta lomba marah: Berhenti! Kejar!"></td>
    <td><img src="docs/readme/gang.jpg" alt="Bersepeda di gang kampung"></td>
    <td><img src="docs/readme/jalan-raya.jpg" alt="Melaju di jalan raya yang macet"></td>
    <td><img src="docs/readme/pak-rt.jpg" alt="Pak RT menceramahi Bejo"></td>
  </tr>
  <tr align="center">
    <td>Judul</td>
    <td>Salah paham</td>
    <td>Gang kampung</td>
    <td>Jalan raya</td>
    <td>Ceramah Pak RT</td>
  </tr>
</table>

## Cara main

| Aksi | HP | PC |
|---|---|---|
| Pindah jalur | Geser kiri atau kanan | Panah kiri atau kanan |
| Lompat | Geser ke atas | Panah atas |
| Nunduk | Geser ke bawah | Panah bawah |

Sepeda tidak pernah bisa berhenti.

Menabrak mobil atau portal langsung mengakhiri permainan. Mulai 600 m ada portal yang palangnya naik-turun, jadi pemain harus memilih menunduk atau melompat. Mulai 800 m ada persimpangan tempat motor dan mobil tiba-tiba menyeberang.

Di gang, mulai 300 m, warga di pinggir jalan ikut melempar. Mereka berteriak dulu, lalu membidik jalur yang sedang dituju Bejo. Sandal bisa ditunduki, panci bisa dilompati, dan air cucian hanya bisa dihindari dengan pindah jalur. Lewat 1.200 m, dua warga bisa melempar bergantian dari kiri dan kanan.

Lubang, polisi tidur, lemparan, dan senggolan dari samping membuat warga mendekat 8 meter. Dua kali berdekatan berarti tertangkap.

| Item | Efek |
|---|---|
| Helm | Menahan satu benturan |
| Magnet | Menarik koin dari semua jalur selama 8 detik |
| Layang-layang | Mengangkat Bejo ke atas atap selama 6,5 detik: tanpa rintangan, isinya koin semua. Sepedanya tetap meluncur sendiri di bawah |
| Gorengan | Warga sibuk jajan selama 6 detik |
| Jamu kuat | Melaju 1,5 kali lebih cepat dan kebal selama 4 detik; mobil yang ditabrak terpental |

Koin masuk tabungan, lalu bisa dibelanjakan di warung. Setiap item punya tiga tingkat upgrade agar bekerja lebih lama. Ada juga tiga sepeda baru:

| Sepeda | Harga | Kelebihan |
|---|---|---|
| Sepeda mini | Rp 200 | Bonus 1 koin tiap 5 koin |
| BMX | Rp 500 | Pindah jalur 20% lebih cepat |
| Sepeda gunung | Rp 1.000 | Setelah oleng, warga tertinggal 50% lebih cepat |

Semuanya memakai koin game, tanpa uang asli. Remnya tetap blong.

## Yang menarik di balik layar

**Jalan acak yang selalu bisa dilewati.** Jalan disusun acak dari 34 potongan buatan tangan. [`fairness.gd`](scripts/logic/fairness.gd) memeriksa bahwa selalu ada jalur lolos dan cukup waktu untuk mencapainya. Uji otomatis menjalankan pemeriksaan ini pada 200 jalan acak, masing-masing 3 km.

**Aturan main terpisah dari tampilan.** Kecepatan, tabrakan, item, dan jarak warga ada di [`scripts/logic`](scripts/logic) dan berjalan tanpa grafis. Satu permainan penuh bisa disimulasikan di dalam uji.

**Semua model 3D dibuat dari kode.** Enam tokoh dipahat dengan *signed distance field* di [`tools/karakter`](tools/karakter), lalu disimpan sebagai GLB. Rumah, toko, dan kendaraan dirakit dari bentuk sederhana saat game berjalan.

**Adegan cerita dihitung dari waktu.** Adegan pembuka dan penutup adalah fungsi dari satu angka: detik ke berapa. Karena itu setiap adegan bisa dilewati atau diperiksa di titik mana pun.

**Musik dan efek suara juga dari kode.** Semuanya disintesis oleh [`suara.js`](tools/suara/suara.js). Suara tokoh dibuat dengan ElevenLabs.

**Warga ikut menghindar.** Para pengejar mengitari mobil, melompati lubang, dan menunduk di bawah portal.

<p align="center">
  <img src="docs/readme/tokoh.jpg" width="850" alt="Bejo, empat warga, dan Pak RT">
</p>

## Teknologi

- Godot 4.8 dan GDScript, dengan renderer Compatibility agar bisa berjalan di lebih banyak HP
- Node.js untuk membuat tokoh dan suara
- 193 uji otomatis
- Bermain tanpa internet; satu-satunya izin yang diminta adalah getar

## Menjalankan

Pasang [Godot 4.8](https://godotengine.org/download), lalu:

```bash
git clone https://github.com/RaflyRoyan/rem-blong.git
cd rem-blong
godot --headless --path . --import   # cukup sekali
godot --path .
```

Menjalankan semua uji (di Windows, pakai Git Bash):

```bash
bash run_tests.sh
```

Kalau `godot` tidak ada di PATH, isi variabel `GODOT` dengan lokasi programnya.

Membuat APK membutuhkan Android SDK, JDK, dan *export template* Godot yang sudah diatur di editor:

```bash
mkdir -p build
godot --headless --path . --export-debug "Android" build/rem-blong-debug.apk
```

## Isi proyek

| Folder | Isi |
|---|---|
| `scripts/logic` | Aturan main, tanpa grafis |
| `scripts/view` | Tokoh, jalan, kamera, layar, dan suara |
| `tests` | Uji otomatis |
| `tools` | Pembuat tokoh, suara, dan ikon |
| `docs/superpowers` | Rancangan game dan rencana pengerjaan |

## Status

Game sudah bisa dimainkan dari awal sampai tamat. Judul "Rem Blong" masih sementara, dan APK rilis belum tersedia.

## Kredit

Font Lilita One oleh Juan Montoreano (SIL OFL 1.1). Suara tokoh dibuat dengan [ElevenLabs](https://elevenlabs.io) dan hanya boleh dipakai untuk keperluan nonkomersial. Rinciannya ada di [CREDITS.md](CREDITS.md).
