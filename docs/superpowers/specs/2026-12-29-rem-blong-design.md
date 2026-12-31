# Rem Blong: Rancangan Game

Tanggal: 29 Desember 2026
Status: disetujui 29 Desember 2026. Rem sandal dihapus 30 Desember 2026 atas permintaan pemilik.

"Rem Blong" adalah judul sementara. Bagian bertanda **[usulan]** adalah keputusan perancang yang belum dibahas dan boleh diubah.

## 1. Tujuan

Endless runner 3D bertema Indonesia untuk HP Android, dibuat sebagai karya portofolio.

**Berhasil jika:**
- APK terpasang dan berjalan lancar di HP Android kelas menengah.
- Pemain baru paham cerita dan kontrol dalam 30 detik pertama.
- Permainannya terasa sebagai sepeda tanpa rem, bukan Subway Surfers dengan gambar berbeda.
- Cuplikan 30 detik menarik ditonton di halaman portofolio.

**Dianggap gagal jika:**
- Rintangan terasa curang atau mustahil dihindari.
- Tawuran atau main hakim sendiri terlihat keren.
- Nama, karakter, atau tampilannya meniru Subway Surfers.

**Di luar versi ini:** iklan, pembelian, akun, papan skor online, toko kostum, lokasi kedua, rilis Play Store, iPhone, dan versi web.

## 2. Cerita

Seorang pemuda pulang naik sepeda, lalu belok ke gang yang ternyata sedang tawuran. Warga datang membubarkan. Semua pelaku kabur, tinggal dia yang kelihatan. "Itu satu lagi!" Dia mau berhenti untuk menjelaskan, tapi remnya blong. Makin ngebut, makin kelihatan bersalah.

**Batasan nada:**
- Tokoh utama adalah korban salah paham, bukan pelaku tawuran.
- Tokoh utama dan pelaku tawuran adalah orang dewasa berbaju biasa, tanpa seragam sekolah.
- Tawuran hanya muncul di intro sebagai kepulan debu kartun, tanpa darah atau senjata tajam.
- Warga membawa sapu, sandal, dan panci.
- Tertangkap berarti dijewer dan diceramahi Pak RT, tidak pernah dikeroyok.

## 3. Alur layar

1. **Judul:** pemuda di atas sepeda, logo, tabungan koin, dan rekor jarak. Selain logo dan angka tidak ada tulisan: tombol main, warung, dan suara berupa ikon. Ketukan di luar tombol juga memulai permainan.
2. **Intro, sekitar 10 detik:** bisa dilewati dengan ketukan. Selalu diputar penuh saat mulai dari layar judul. Saat main lagi dari layar tamat, hanya bagian akhirnya yang diputar, mulai dari "REM BLONG!!!" (2,5 detik).
3. **Main:** langsung menyambung dari intro. Pada permainan pertama, petunjuk geser muncul tepat sebelum rintangan yang membutuhkannya. **[usulan]**
4. **Tamat:** Pak RT berceramah dengan satu kalimat lucu acak, lalu layar hasil bergaya layar judul: jarak, koin yang didapat, tabungan, rekor, dan tombol ikon untuk warung, main lagi, dan layar judul. Rekor baru ditandai piala dan sinar emas.

Tombol jeda selalu ada saat bermain. Game juga otomatis jeda saat aplikasi ditinggalkan. Layar jeda bergaya layar judul: jarak, koin, tabungan, rekor, dan tombol ikon untuk layar judul, lanjut, dan suara.

```
+----------------------+
| 1.240 m      Rp 86 ||| jarak, koin, jeda
|                      |
|      [ANGKOT]        |
|  o             ~~~   | lubang, genangan
|                      |
|         \o/          | pemuda dan sepeda
|        warga         | terlihat saat dekat
|                      |
+----------------------+
```

## 4. Cara main

Layar tegak, kamera di belakang sepeda, tiga jalur.

| Gerakan | Aksi |
|---|---|
| Geser kiri/kanan | Pindah satu jalur |
| Geser atas | Lompat |
| Geser bawah | Nunduk |

Angka di bawah adalah nilai awal **[usulan]**, disimpan di satu tempat agar mudah disetel setelah dicoba.

### Kecepatan
- Mulai 12 m/detik, naik cepat sampai 20 m/detik pada 800 m, lalu pelan-pelan sampai 26 m/detik pada 2.500 m.
- Turunan menambah kecepatan 25%. Tanjakan menguranginya 25%.
- Pemain tidak pernah bisa berhenti.

### Jarak warga
- Jarak normal 12 m. Setelah mendekat, jaraknya pulih 1 m/detik. Mulai 500 m warga makin gigih: pemulihannya turun sampai setengahnya pada 2.500 m.
- Setiap senggolan mengurangi jarak 8 m. Jika menjadi 0 atau kurang, pemain tertangkap.
- Artinya, senggolan kedua dalam sekitar 4 detik berakhir tertangkap, dan sekitar 8 detik setelah 2.500 m.
- Tanjakan mengurangi jarak 1 m/detik, paling dekat sampai 9 m. Di bawah 9 m, tanjakan hanya menghentikan pemulihan. Jadi tanjakan tidak pernah membuat pemain tertangkap secara langsung.
- Warga terlihat dan terdengar makin jelas saat mendekat.

### Item

Ditambahkan 29 Desember 2026 atas permintaan pemilik. Semua item langsung bekerja saat diambil.

| Item | Efek | Lama |
|---|---|---|
| Helm | Menahan satu senggolan atau tabrakan, lalu terpental | Sampai terpakai |
| Magnet | Mengambil koin dari ketiga jalur | 8 detik |
| Gorengan | Warga kembali ke jarak normal, dan senggolan tidak membuat mereka mendekat | 6 detik |
| Jamu kuat | Kecepatan 1,5 kali dan kebal. Mobil dan portal yang ditabrak terpental | 4 detik |

- Satu item acak (selain layang-layang) muncul kira-kira tiap 500 m mulai dari 250 m, tidak pernah sama dua kali berturut-turut, dan tidak muncul di tutorial.
- Layang-layang (ditambahkan 30 Desember 2026) muncul kira-kira tiap 1.000 m, di tengah jeda dua item biasa.
  - Bejo terangkat 9 m selama 6,5 detik. Tidak ada rintangan, hanya koin yang berkelok antarjalur. Geser atas dan bawah tidak berfungsi.
  - Sepeda kosong tetap meluncur dan menghindar sendiri, dan warga mengejarnya.
  - Waktu item lain berhenti selama terbang. Magnet tetap menarik koin di udara.
  - Layang-layang berkedip sebelum turun, dan jalan dikosongkan sampai 2 detik setelah mendarat.
- Setelah jamu habis atau helm terpental, pemain kebal 1 detik dan Bejo berkedip.
- Mengambil item yang masih bekerja mengisi penuh waktunya, tidak menumpuk.
- Koin memercik saat diambil, terbang ke angka "Rp", dan bunyinya naik jika diambil beruntun.

### Skor
Skor adalah jarak dalam meter. Rekor jarak tersimpan di HP.

### Tabungan dan warung
Ditambahkan 30 Desember 2026.

- Koin masuk tabungan saat permainan selesai atau dijeda, masing-masing hanya sekali.
- Warung dibuka dari layar judul atau layar kalah. Tidak ada pembelian dengan uang asli.
- Warung berupa lapak bertenda: satu rak item, satu rak sepeda, dan meja kasir. Menyentuh barang hanya menampilkannya di meja; menyentuh sepeda juga mengganti sepeda Bejo di atas lapak. Membeli dan memakai lewat satu tombol besar di meja.
- Setiap item punya 3 tingkat: Rp 75, Rp 150, Rp 300.

| Item | Awal | 1 | 2 | 3 |
|---|---|---|---|---|
| Magnet | 8 dtk | 10 | 12 | 15 |
| Gorengan | 6 dtk | 8 | 10 | 12 |
| Jamu kuat | 4 dtk | 5 | 6 | 7 |
| Layang-layang | 6,5 dtk | 7 | 7,5 | 8 |
| Helm (kebal setelah kena) | 1 dtk | 1,5 | 2 | 2, tahan 2 benturan |

| Sepeda | Harga | Kelebihan |
|---|---|---|
| Sepeda lama | Gratis | - |
| Sepeda mini | Rp 200 | Bonus 1 koin tiap 5 koin |
| BMX | Rp 500 | Pindah jalur 20% lebih cepat |
| Sepeda gunung | Rp 1.000 | Jarak warga pulih 50% lebih cepat |

Tidak ada sepeda yang lebih kencang, karena lebih cepat berarti lebih susah.

## 5. Rintangan

| Rintangan | Ukuran | Cara lolos | Jika kena |
|---|---|---|---|
| Lubang | 1 jalur | Pindah atau lompat | Senggolan |
| Genangan | 1 jalur | Pindah atau lompat | Aman, hanya cipratan. Jika ada ranting tertancap, ada lubang di dalamnya: senggolan |
| Polisi tidur | 3 jalur | Lompat | Senggolan |
| Angkot ngetem | 1 jalur | Pindah | Dari depan: tamat. Dari samping: senggolan, sepeda kembali ke jalur asal |
| Portal | 3 jalur | Nunduk | Tamat |
| Portal otomatis (mulai 600 m) | 3 jalur | Palang naik-turun dan berhenti 1 detik sebelum Bejo tiba. Berhenti di atas: nunduk. Berhenti di bawah: lompat | Tamat |
| Motor menyeberang (mulai 800 m) | 1 jalur | Pindah | Tamat |
| Mobil menyeberang di jalan raya (mulai 800 m) | 2 jalur | Pindah ke jalur sisi datangnya | Tamat |
| Sandal terbang (gang, mulai 300 m) | 1 jalur | Pindah jalur atau nunduk | Oleng |
| Air cucian (gang, mulai 300 m) | 1 jalur | Pindah jalur | Oleng, Bejo basah sebentar |
| Panci (gang, mulai 300 m) | 1 jalur | Pindah jalur atau lompat | Oleng |

Lemparan warga: pelempar berteriak 2 detik sebelumnya dan melempar 1,1 detik sebelumnya, ke jalur yang sedang dituju Bejo saat itu. Barangnya tidak mengejar. Tidak ada tanda jalur sasaran di jalan; pemain membaca ayunan tangan dan arah terbang barangnya. Mulai 1.200 m dua warga bisa melempar bergantian.

Portal otomatis dan dua kendaraan yang menyeberang ditambahkan 30 Desember 2026. Jalur di sisi datangnya kendaraan selalu aman. Klakson dan tanda "!" di tepi layar muncul 1,6 detik sebelumnya. Rintangan ini tidak pernah muncul dua kali berturut-turut, dan lebih sering setelah 1.200 m.

Kemacetan di jalan raya memakai aturan angkot, dengan beberapa mobil dan angkot diam berjajar dan menyisakan celah.

**Aturan adil:**
- Lubang boleh muncul tiba-tiba, tetapi tandanya (retakan atau ranting) terlihat minimal 1,2 detik sebelum sepeda tiba, pada kecepatan saat itu.
- Selalu ada minimal satu jalan lolos yang bisa dicapai dari jalur mana pun.
- Rintangan 3 jalur berjarak minimal 1,2 detik dari rintangan lain.

## 6. Jalan

- Permainan dimulai di gang kampung: tembok bata, jemuran, warung, motor parkir, tiang listrik.
- Setelah sekitar 600 m, gang tembus ke jalan raya macet: angkot, ruko, spanduk, pembatas jalan. **[usulan]**
- Setelah itu kedua suasana bergantian tiap 600 m, tanpa akhir.
- Jalan tersusun dari potongan sepanjang 40 m yang dirancang tangan dan dipilih acak sesuai tingkat kesulitan. Ini menjaga aturan adil lebih mudah daripada menaruh rintangan sepenuhnya acak.
- Target awal: 8 potongan gang dan 8 potongan jalan raya. **[usulan]**
- Potongan punya empat tingkat. Diperketat 31 Desember 2026 karena pemilik merasa game terlalu gampang dan tidak makin susah. Tingkat 4 adalah irama rapat (jalur zig-zag, celah di antara dua mobil yang berlubang, lubang beruntun) yang hanya menyisakan satu jalan lolos.
- Sebelum layang-layang jalan sedikit melonggar, supaya ada tempat untuk mengambilnya.

| Jarak | Tingkat potongan |
|---|---|
| 0-150 m | 1 |
| 150-400 m | 1-2 |
| 400-700 m | 1-3 |
| 700-1.200 m | 2-3 |
| 1.200-1.800 m | 2-4 |
| 1.800-3.000 m | 3-4 |
| Setelah 3.000 m | 4, ditambah portal otomatis, persimpangan, dan lemparan beruntun |

## 7. Tampilan dan suara

- Low-poly kartun, warna cerah, suasana berganti acak di tengah permainan: siang, senja, atau malam, cerah atau hujan, dengan transisi halus. Saat hujan aspal basah dan memantul; malam hari papan nama dan lampu menyala. Cuaca tidak mengubah aturan main. Diganti dari sore hari pada 30 Desember 2026 atas permintaan pemilik. Kualitas pantulan dan ketajaman turun sendiri jika HP tidak mencapai 50 fps.
- Bentuk dibuat dari kode dan bentuk dasar, atau memakai aset gratis berlisensi CC0. Sumber dan lisensi setiap aset dicatat di `CREDITS.md`.
- Tidak memakai merek asli pada warung, spanduk, atau kendaraan.
- HP bergetar saat senggolan. Kamera sedikit melebar saat ngebut.
- Suara: rantai sepeda, teriakan warga, klakson, cipratan, serta satu musik latar bernuansa dangdut atau koplo berlisensi bebas. Jika musik yang cocok tidak ditemukan, game tetap selesai dengan efek suara saja.

## 8. Pendekatan yang dipertimbangkan

| Pilihan | Kelebihan | Kekurangan |
|---|---|---|
| **Godot 4 (dipilih)** | APK native, gratis, scene dan kode berupa teks | Kurang dikenal studio dibanding Unity |
| Unity | APK native, paling dikenal studio | Lebih banyak langkah manual di editor |
| Three.js + Capacitor | Satu kode untuk web dan APK | Berjalan di WebView, berisiko patah-patah |

Godot 4 dipilih karena targetnya APK dan game ini bergantung pada rasa ngebut yang lancar.

## 9. Teknis

- Godot 4 versi stabil terbaru, bahasa GDScript.
- Renderer **Compatibility**, supaya jalan di lebih banyak HP murah. **[usulan]**
- Sepeda memakai gerak dan deteksi tabrakan sederhana, bukan simulasi fisika penuh, agar kontrolnya konsisten.
- Potongan jalan dan rintangan dipakai ulang, tidak terus dibuat dan dihapus.
- Target 60 fps di HP kelas menengah dan APK di bawah 100 MB. **[usulan]**
- Tidak meminta izin internet. Satu-satunya izin adalah getar.

**Bagian utama:**

| Bagian | Tugas |
|---|---|
| Alur game | Pindah antara judul, intro, main, dan tamat |
| Pemain | Membaca gesekan, pindah jalur, lompat, nunduk |
| Kecepatan | Kecepatan dasar, kemiringan |
| Warga | Menghitung jarak kejaran dan tertangkap |
| Jalan | Memilih dan mendaur ulang potongan jalan |
| Rintangan | Menentukan aman, senggolan, atau tamat |
| Simpanan | Rekor, status petunjuk, dan pengaturan suara |

Jika file simpanan rusak atau hilang, game mulai dengan nilai awal dan tidak berhenti.

**Kondisi laptop saat diperiksa:** Git, Java, dan `adb` tersedia, dengan SDK Android diarahkan ke `C:\Android`. Godot tidak ditemukan di PATH. Kecocokan versi Java dan kelengkapan SDK untuk ekspor Godot belum diperiksa.

## 10. Pengujian

- **Otomatis:** perhitungan kecepatan, jarak warga, hasil tiap rintangan, simpanan, dan aturan adil pada semua potongan jalan serta sambungannya.
- **Di HP asli:** gesekan, getar, fps, jeda saat aplikasi ditinggalkan, dan pemasangan APK dari nol.
- **Ke orang lain:** minta 3 orang mencoba tanpa penjelasan. Catat apakah mereka paham kontrol dan kenapa mereka kalah.

## 11. Urutan pengerjaan

1. **Rasa bermain:** balok polos, tiga jalur, kecepatan, dan jarak warga, langsung sebagai APK di HP.
2. **Permainan lengkap:** lima rintangan, potongan jalan, skor, dan layar tamat.
3. **Tampilan:** gang, jalan raya, karakter, intro, dan suara.
4. **Portofolio:** penyetelan, APK bertanda tangan, dan rekaman gameplay 30 detik.

Tahap 1 harus sudah seru dengan balok polos sebelum lanjut ke tampilan.

## 12. Diserahkan ke pembuat

Bentuk detail model, isi tiap potongan jalan, kalimat ceramah Pak RT, tata letak rinci, dan penyetelan angka, selama batasan nada dan aturan adil tetap dipenuhi.
