const Map<String, String> lessonBodiesSmp = {

  'smp_matematika_1': r'''
Bagian: Persamaan Linear Satu Variabel (PLSV)
Persamaan Linear Satu Variabel memiliki satu variabel berpangkat satu dengan bentuk umum:
$$ax + b = c \quad (a \neq 0)$$
Kedua ruas persamaan boleh ditambah, dikurang, dikali, atau dibagi bilangan yang sama agar nilai variabel $x$ ditemukan.

Bagian: Pertidaksamaan Linear Satu Variabel (PtLSV)
PtLSV menggunakan tanda ketidaksamaan $<$, $>$, $\leq$, atau $\geq$. Jika kedua ruas dikali atau dibagi bilangan negatif, tanda pertidaksamaan harus dibalik.

Subbagian: Contoh Soal 1 (PLSV Dua Ruas)
Tentukan penyelesaian dari $5x - 9 = 2x + 6$:
1. Pindahkan suku variabel ke kiri dan konstanta ke kanan: $5x - 2x = 6 + 9$.
2. Sederhanakan: $3x = 15$.
3. Bagi kedua ruas dengan 3: $x = 5$.

Subbagian: Contoh Soal 2 (Aplikasi Keliling)
Keliling persegi panjang berukuran panjang $(x + 3)\text{ cm}$ dan lebar $4\text{ cm}$ adalah $26\text{ cm}$. Berapa nilai $x$?
1. $K = 2((x + 3) + 4) = 26 \rightarrow x + 7 = 13$.
2. Diperoleh $x = 13 - 7 = 6$.
''',
  'smp_matematika_2': r'''
Bagian: Teorema Pythagoras pada Segitiga Siku-Siku
Pada segitiga siku-siku dengan sisi siku-siku $a, b$ dan sisi miring (hipotenusa) $c$:
$$c^2 = a^2 + b^2$$
Rumus turunan untuk mencari sisi siku-siku:
$$a = \sqrt{c^2 - b^2}, \qquad b = \sqrt{c^2 - a^2}$$
Bilangan bulat positif yang memenuhi rumus ini disebut tripel Pythagoras, misalnya $(3, 4, 5)$, $(5, 12, 13)$, $(7, 24, 25)$, dan $(8, 15, 17)$.

Subbagian: Contoh Soal 1 (Mencari Sisi Miring)
Diketahui sisi siku-siku $a = 9\text{ cm}$ dan $b = 12\text{ cm}$. Hitung panjang sisi miring $c$:
$$c = \sqrt{9^2 + 12^2} = \sqrt{81 + 144} = \sqrt{225} = 15\text{ cm}$$

Subbagian: Contoh Soal 2 (Aplikasi Tangga)
Sebuah tangga sepanjang $5\text{ m}$ disandarkan pada dinding dengan jarak kaki tangga ke dinding $3\text{ m}$. Tinggi ujung tangga dari tanah adalah:
$$t = \sqrt{5^2 - 3^2} = \sqrt{25 - 9} = \sqrt{16} = 4\text{ m}$$
''',
  'smp_matematika_3': r'''
Bagian: Aritmatika Sosial (Untung, Rugi, dan Diskon)
- Persentase Untung: $\%\text{U} = \frac{\text{Harga Jual} - \text{Harga Beli}}{\text{Harga Beli}} \times 100\%$
- Harga Setelah Diskon: $\text{Harga Bayar} = (100\% - \%\text{Diskon}) \times \text{Harga Awal}$

Bagian: Rumus Keliling dan Luas Lingkaran
Untuk lingkaran dengan jari-jari $r$ atau diameter $d = 2r$ ($\pi \approx \frac{22}{7}$ atau $3{,}14$):
$$K = 2 \pi r = \pi d, \qquad L = \pi r^2$$

Subbagian: Contoh Soal 1 (Hitung Persentase Untung)
Seorang pedagang membeli tas seharga Rp100.000 lalu menjualnya Rp125.000. Persentase keuntungannya:
$$\%\text{U} = \frac{125.000 - 100.000}{100.000} \times 100\% = \frac{25.000}{100.000} \times 100\% = 25\%$$

Subbagian: Contoh Soal 2 (Luas Lingkaran)
Hitung luas lingkaran yang memiliki jari-jari $r = 14\text{ cm}$ ($\pi = \frac{22}{7}$):
$$L = \frac{22}{7} \times 14 \times 14 = 22 \times 2 \times 14 = 616\text{ cm}^2$$
''',

  'smp_ipa_fisika_1': r'''
Bagian: Tiga Hukum Newton tentang Gerak
1. Hukum I Newton (Inersia): benda diam tetap diam dan benda bergerak lurus beraturan tetap bergerak selama resultan gaya nol ($\sum F = 0$). Contohnya penumpang terdorong ke depan saat bus direm mendadak.
2. Hukum II Newton: percepatan benda sebanding dengan resultan gaya dan berbanding terbalik dengan massanya:
$$F = m \times a \quad \text{atau} \quad a = \frac{F}{m}$$
3. Hukum III Newton (Aksi-Reaksi): $F_{\text{aksi}} = -F_{\text{reaksi}}$ yang bekerja pada dua benda berbeda dengan arah berlawanan.

Bagian: Gaya Berat dan Resultan Gaya
- Gaya berat: $w = m \times g$ (dengan $g \approx 10\text{ m/s}^2$ di permukaan Bumi).
- Resultan gaya searah dijumlahkan; gaya berlawanan arah dikurangkan.

Subbagian: Contoh Soal Hitung Hukum II Newton
Balok bermassa $5\text{ kg}$ ditarik gaya sebesar $20\text{ N}$ di lantai licin. Berapa percepatannya?
$$a = \frac{F}{m} = \frac{20\text{ N}}{5\text{ kg}} = 4\text{ m/s}^2$$
''',
  'smp_ipa_fisika_2': r'''
Bagian: Konversi Skala Suhu
Perbandingan skala Celcius ($C$), Reamur ($R$), Fahrenheit ($F$), dan Kelvin ($K$):
- $T(\text{K}) = t(^\circ\text{C}) + 273$
- $t(^\circ\text{R}) = \frac{4}{5} \times t(^\circ\text{C})$
- $t(^\circ\text{F}) = \frac{9}{5} \times t(^\circ\text{C}) + 32$

Bagian: Kalor dan Perpindahan Kalor
Kalor yang diperlukan untuk menaikkan suhu zat bermassa $m$ sebesar $\Delta T$:
$$Q = m \cdot c \cdot \Delta T$$
Tiga cara perpindahan kalor:
1. Konduksi: melalui zat padat tanpa perpindahan partikel (sendok logam terasa panas di ujungnya).
2. Konveksi: melalui fluida disertai aliran partikel (angin darat dan angin laut, air mendidih).
3. Radiasi: tanpa zat perantara melalui gelombang elektromagnetik (panas matahari ke Bumi).

Subbagian: Contoh Soal Hitung Kalor
Air bermassa $2\text{ kg}$ ($c = 4.200\text{ J/kg}^\circ\text{C}$) dipanaskan dari $20^\circ\text{C}$ menjadi $70^\circ\text{C}$. Hitung kalor yang diserap:
$$Q = 2 \times 4.200 \times (70 - 20) = 2 \times 4.200 \times 50 = 420.000\text{ J}$$
''',
  'smp_ipa_fisika_3': r'''
Bagian: Usaha, Daya, dan Energi Mekanik
- Usaha ($W$) oleh gaya $F$ sejauh perpindahan $s$: $W = F \times s$ (satuan Joule).
- Daya ($P$) adalah laju usaha per satuan waktu: $P = \frac{W}{t}$ (satuan Watt).
- Energi Potensial Gravitasi: $E_p = m \cdot g \cdot h$.
- Energi Kinetik: $E_k = \frac{1}{2} m \cdot v^2$.

Bagian: Pesawat Sederhana (Tuas dan Katrol)
Pada tuas (pengungkit) berlaku $F \cdot L_k = w \cdot L_b$ dengan keuntungan mekanis $KM = \frac{w}{F} = \frac{L_k}{L_b}$. Katrol majemuk mengurangi gaya tarik sesuai jumlah tali penopang beban.

Subbagian: Contoh Soal Usaha dan Daya
Budi mendorong lemari dengan gaya $120\text{ N}$ hingga bergeser sejauh $5\text{ m}$ dalam waktu $10\text{ detik}$.
1. Usaha: $W = 120 \times 5 = 600\text{ J}$.
2. Daya: $P = \frac{600}{10} = 60\text{ Watt}$.
''',

  'smp_ipa_biologi_1': '''
Bagian: Struktur Sel Hewan dan Sel Tumbuhan
Sel merupakan unit struktural dan fungsional terkecil makhluk hidup. Pengamatan sel menggunakan mikroskop.
- Nukleus (inti sel): mengatur seluruh aktivitas sel dan menyimpan materi genetik (DNA).
- Mitokondria: tempat respirasi sel untuk menghasilkan energi (ATP).
- Ribosom: tempat sintesis protein.
- Sitoplasma: cairan pengisi sel tempat organel berada.
Perbedaan utama: sel tumbuhan memiliki dinding sel (selulosa) serta kloroplas untuk fotosintesis, sedangkan sel hewan tidak memilikinya.

Bagian: Urutan Organisasi Kehidupan dan Jaringan Tumbuhan
Urutannya: Sel -> Jaringan -> Organ -> Sistem Organ -> Organisme.
Pada tumbuhan, jaringan xilem mengangkut air dan mineral dari akar ke daun, sedangkan floem mengedarkan hasil fotosintesis dari daun ke seluruh tubuh tumbuhan.
''',
  'smp_ipa_biologi_2': r'''
Bagian: Sistem Pernapasan Manusia
Saat menarik napas (inspirasi), otot diafragma berkontraksi dan mendatar sehingga rongga dada membesar, tekanan udara turun, dan udara masuk melalui hidung, faring, laring, trakea, bronkus, hingga alveolus.
- Alveolus: gelembung paru-paru berdinding tipis dan kaya kapiler darah tempat pertukaran oksigen ($O_2$) dan karbon dioksida ($CO_2$) secara difusi.
- Gangguan pernapasan antara lain asma (penyempitan saluran napas karena alergi) dan bronkitis.

Bagian: Proses Fotosintesis pada Tumbuhan Hijau
Tumbuhan hijau menyerap karbon dioksida lewat stomata (mulut daun) dan air dari akar untuk menghasilkan glukosa dan oksigen dengan bantuan cahaya matahari serta klorofil:
$$6CO_2 + 6H_2O \xrightarrow{\text{cahaya, klorofil}} C_6H_{12}O_6 + 6O_2$$
Jika tumbuhan diletakkan di tempat gelap total, fotosintesis berhenti karena tidak ada sumber energi cahaya.
''',
  'smp_ipa_biologi_3': '''
Bagian: Sistem Pencernaan dan Enzim Pencernaan
Makanan dipecah secara mekanik dan kimiawi oleh enzim di sepanjang saluran cerna:
1. Mulut: enzim amilase (ptialin) mengubah amilum (zat tepung) menjadi gula maltosa.
2. Lambung: asam lambung (HCl) membunuh kuman, sedangkan enzim pepsin memecah protein menjadi pepton.
3. Usus halus: tempat penyerapan utama sari-sari makanan melalui jonjot usus (vili).
4. Usus besar: menyerap kembali sisa air dan membusukkan ampas makanan dengan bantuan bakteri E. coli.

Bagian: Sistem Peredaran Darah Manusia
Jantung memompa darah melalui pembuluh arteri (membawa darah keluar dari jantung) dan pembuluh vena (membawa darah kembali ke jantung). Sel darah merah mengandung hemoglobin untuk mengikat oksigen, sedangkan sel darah putih berperan melawan bibit penyakit.
''',

  'smp_bindo_1': '''
Bagian: Teks Deskripsi
Teks deskripsi menggambarkan suatu objek, tempat, atau peristiwa secara rinci sehingga pembaca seolah ikut melihat, mendengar, atau merasakannya melalui pancaindra.
Struktur teks deskripsi terdiri atas Identifikasi (gambaran umum objek) dan Deskripsi Bagian (perincian ciri-ciri objek).

Bagian: Teks Eksposisi dan Perbedaan Fakta serta Opini
Teks eksposisi memaparkan pengetahuan atau informasi secara ringkas, objektif, dan disertai alasan logis (Tesis -> Rangkaian Argumen -> Penegasan Ulang).
- Fakta adalah kenyataan atau data terukur yang sudah terbukti kebenarannya.
- Opini adalah pendapat, saran, atau penilaian pribadi penulis.
''',
  'smp_bindo_2': '''
Bagian: Teks Berita dan Rumus ADIKSIMBA
Teks berita melaporkan peristiwa aktual secara faktual. Kelengkapan berita dirumuskan dengan ADIKSIMBA (5W+1H):
Apa, Di mana, Kapan, Siapa, Mengapa, dan Bagaimana kejadiannya.
Struktur piramida terbalik berita diawali Teras Berita (lead) yang memuat inti peristiwa, diikuti Tubuh Berita dan Ekor Berita.

Bagian: Teks Persuasi dan Konjungsi Kausalitas
Teks persuasi bertujuan membujuk atau mengajak pembaca melakukan tindakan positif menggunakan kata ajakan seperti "mari", "ayo", dan "sebaiknya". Hubungan sebab-akibat sering memakai konjungsi "karena" dan "oleh sebab itu".
''',
  'smp_bindo_3': '''
Bagian: Teks Prosedur
Teks prosedur berisi panduan langkah demi langkah melakukan atau membuat sesuatu secara urut agar hasilnya tepat. Strukturnya meliputi Tujuan, Alat dan Bahan (opsional), Langkah-Langkah, dan Penutup. Kalimatnya memakai kata kerja aktif, kalimat perintah, serta kata hubung urutan waktu (lalu, kemudian, setelah itu).

Bagian: Puisi Rakyat dan Pemakaian Kata Baku
- Gurindam terdiri atas 2 baris serima (a-a) yang berisi sebab-akibat nasihat.
- Kata baku sesuai KBBI: risiko (bukan resiko), analisis (bukan analisa), praktik (bukan praktek), dan sistem (bukan sistim).
''',

  'smp_bing_1': '''
Bagian: Simple Present Tense
Simple Present Tense digunakan untuk menyatakan kebiasaan sehari-hari atau fakta umum.
- Pola Positif: Subject + V1 (ditambah -s/-es untuk subjek tunggal He, She, It). Contoh: "Rina usually goes to school at 6:30 AM."
- Pola Negatif dan Tanya: memakai auxiliary "do" (I, you, we, they) atau "does" (he, she, it) diikuti Verb 1 dasar. Contoh: "My brother does not drink coffee."

Bagian: Simple Past Tense
Simple Past Tense menyatakan kejadian yang sudah selesai di masa lampau, ditandai kata waktu seperti "yesterday", "last night", atau "two days ago".
- Pola Positif: Subject + V2 (contoh reguler: visited; ireguler: ate, went, bought).
- Pola Tanya dan Negatif: memakai auxiliary "Did" + Verb 1. Contoh: "Did she finish her homework last night?"
''',
  'smp_bing_2': '''
Bagian: Descriptive Text
Descriptive Text bertujuan menggambarkan seseorang, benda, atau tempat tertentu secara spesifik (to describe a particular person, place, or thing).
- Generic Structure: Identification (memperkenalkan objek) dan Description (ciri fisik, sifat, serta bagian-bagian objek).
- Ciri bahasa: banyak memakai Simple Present Tense dan kata sifat (adjective) seperti peaceful, clean, modern, atau friendly.

Bagian: Narrative Text
Narrative Text bertujuan menghibur pembaca melalui kisah imajinatif atau legenda (to entertain with a story).
- Generic Structure: Orientation (pengenalan tokoh dan latar), Complication (munculnya konflik masalah), Resolution (penyelesaian masalah), dan Reorientation/Coda (pesan moral).
''',
  'smp_bing_3': '''
Bagian: Procedure Text
Procedure Text menjelaskan cara membuat atau mengoperasikan sesuatu secara berurutan (to show how to make or use something step by step).
- Generic Structure: Goal (tujuan), Materials/Ingredients (bahan), dan Steps (langkah kerja).
- Ciri kebahasaan: menggunakan imperative verbs (Cut, Mix, Pour, Turn on) dan temporal conjunctions (First, Next, Then, Finally).

Bagian: Degrees of Comparison (Perbandingan)
1. Positive degree: sama besar/tinggi -> as + adjective + as.
2. Comparative degree: lebih ... daripada -> adjective + -er + than (taller than) atau more + adjective + than (more diligent than).
3. Superlative degree: paling ... -> the + adjective + -est (the tallest) atau the most + adjective.
''',

  'smp_ips_sejarah_1': '''
Bagian: Kerajaan Bercorak Hindu dan Buddha di Nusantara
- Kerajaan Kutai (Kalimantan Timur, abad ke-4 M): kerajaan Hindu tertua di Indonesia dengan Raja Mulawarman yang meninggalkan tujuh buah Prasasti Yupa berbahasa Sanskerta dan huruf Pallawa.
- Kerajaan Sriwijaya (Sumatera, abad ke-7 hingga ke-12 M): kerajaan maritim bercorak Buddha terbesar yang menguasai jalur pelayaran Selat Malaka.
- Kerajaan Majapahit (Jawa Timur): mencapai puncak kejayaan pada masa Raja Hayam Wuruk dengan Patih Gajah Mada yang mengucap Sumpah Palapa.

Bagian: Masuk dan Berkembangnya Kerajaan Islam
Kesultanan Samudera Pasai di Aceh Utara merupakan kerajaan Islam pertama di Nusantara (abad ke-13 M) dengan raja pertama Sultan Malik al-Saleh, diikuti Kesultanan Demak di Jawa dan Gowa-Tallo di Sulawesi Selatan yang dipimpin Sultan Hasanuddin ("Ayam Jantan dari Timur").
''',
  'smp_ips_sejarah_2': '''
Bagian: Kebijakan Kolonial dan Penderitaan Rakyat
Kedatangan kongsi dagang VOC serta pemerintah kolonial Hindia Belanda memberlakukan monopoli perdagangan rempah dan sistem Tanam Paksa (Cultuurstelsel) tahun 1830 yang dicetuskan oleh Johannes van den Bosch. Rakyat diwajibkan menanam tanaman ekspor seperti kopi, tebu, dan nila.

Bagian: Lahirnya Pergerakan Nasional Indonesia
Memasuki awal abad ke-20, perjuangan berubah dari perlawanan daerah bersenjata menjadi organisasi modern nasional:
1. Budi Utomo berdiri 20 Mei 1908 oleh dr. Soetomo dan pelajar STOVIA, diperingati sebagai Hari Kebangkitan Nasional.
2. Kongres Pemuda II tanggal 28 Oktober 1928 menghasilkan ikrar Sumpah Pemuda: satu tanah air, satu bangsa, dan satu bahasa persatuan, Bahasa Indonesia.
''',
  'smp_ips_sejarah_3': '''
Bagian: Persiapan dan Proklamasi Kemerdekaan 17 Agustus 1945
Menjelang kemerdekaan, terjadi Peristiwa Rengasdengklok pada 16 Agustus 1945 ketika golongan muda mendesak Soekarno-Hatta segera memproklamasikan kemerdekaan tanpa menunggu janji Jepang.
Naskah proklamasi dirumuskan di rumah Laksamana Maeda, diketik oleh Sayuti Melik, dan dibacakan Soekarno-Hatta tanggal 17 Agustus 1945 di Jalan Pegangsaan Timur Nomor 56, Jakarta.

Bagian: Perjuangan Mempertahankan Kemerdekaan
Setelah proklamasi, rakyat Indonesia mempertahankan kemerdekaan melalui pertempuran heroik (seperti Pertempuran Surabaya 10 November 1945) dan jalur diplomasi internasional (Perundingan Linggarjati, Renville, Roem-Royen, hingga Konferensi Meja Bundar 1949).
''',

  'smp_ips_geografi_1': r'''
Bagian: Letak Astronomis, Geografis, dan Zona Waktu Indonesia
- Letak astronomis Indonesia: $6^\circ\text{ LU} - 11^\circ\text{ LS}$ dan $95^\circ\text{ BT} - 141^\circ\text{ BT}$. Posisi di sekitar khatulistiwa membuat Indonesia beriklim tropis dengan dua musim (hujan dan kemarau).
- Letak geografis: diapit Benua Asia dan Australia serta Samudra Hindia dan Pasifik.
- Pembagian 3 zona waktu: WIB (UTC+7), WITA (UTC+8), dan WIT (UTC+9). Selisih WIB ke WITA adalah +1 jam, sedangkan WIB ke WIT adalah +2 jam.

Bagian: Menghitung Skala Peta dan Selisih Jam
$$\text{Jarak Sebenarnya} = \text{Jarak Peta} \times \text{Penyebut Skala}$$

Subbagian: Contoh Soal Hitung Zona Waktu dan Skala
1. Jika di Jakarta (WIB) pukul 09.00, maka di Jayapura (WIT) pukul $09.00 + 2\text{ jam} = 11.00\text{ WIT}$.
2. Jarak peta $4\text{ cm}$ berskala $1 : 500.000$ berarti jarak sebenarnya $4 \times 500.000\text{ cm} = 2.000.000\text{ cm} = 20\text{ km}$.
''',
  'smp_ips_geografi_2': '''
Bagian: Pengaruh Angin Muson terhadap Iklim Indonesia
- Angin Muson Barat bertiup dari Asia menuju Australia sekitar Oktober hingga April membawa banyak uap air, sehingga Indonesia mengalami musim hujan.
- Angin Muson Timur bertiup dari benua Australia yang kering sekitar April hingga Oktober sehingga sebagian besar wilayah Indonesia mengalami musim kemarau.

Bagian: Potensi Sumber Daya Alam Kemaritiman dan Daratan
Wilayah laut Indonesia kaya terumbu karang, hutan mangrove (pelindung pantai dari abrasi), dan hasil perikanan tangkap. Sementara di daratan, tanah vulkanik yang subur mendukung sektor pertanian dan perkebunan serta cadangan mineral tambang.
''',
  'smp_ips_geografi_3': '''
Bagian: Mengenal ASEAN dan Kerja Sama Kawasan
ASEAN (Association of Southeast Asian Nations) didirikan pada 8 Agustus 1967 melalui Deklarasi Bangkok oleh lima negara pendiri: Indonesia, Malaysia, Singapura, Thailand, dan Filipina.
- Negara kepulauan (archipelago) di Asia Tenggara antara lain Indonesia dan Filipina.
- Satu-satunya negara ASEAN yang tidak memiliki wilayah laut (landlocked) adalah Laos.

Bagian: Bentuk Interaksi Keruangan ASEAN
Negara-negara ASEAN bekerja sama di bidang ekonomi (kawasan perdagangan bebas AFTA), pendidikan dan pertukaran pelajar, serta penanganan bencana lintas batas kawasan Asia Tenggara.
''',

  'smp_pancasila_1': '''
Bagian: Perumusan Dasar Negara dan Pengesahan UUD 1945
BPUPKI (Dokuritsu Junbi Cosakai) menyelenggarakan sidang pertama untuk merumuskan dasar negara Indonesia merdeka. Setelah Proklamasi Kemerdekaan, PPKI pada tanggal 18 Agustus 1945 menetapkan Pancasila sebagai dasar negara dan mengesahkan UUD NRI Tahun 1945.

Bagian: Empat Jenis Norma dalam Masyarakat
1. Norma Agama: bersumber dari ajaran Tuhan Yang Maha Esa, sanksi berupa dosa dan sanksi moral keagamaan.
2. Norma Kesusilaan: bersumber dari hati nurani manusia, sanksinya rasa penyesalan.
3. Norma Kesopanan: bersumber dari tata pergaulan masyarakat setempat, sanksinya teguran atau cemoohan.
4. Norma Hukum: dibuat oleh lembaga negara resmi, bersifat tertulis dan memaksa dengan sanksi tegas seperti denda atau penjara.
''',
  'smp_pancasila_2': '''
Bagian: Kedudukan UUD NRI Tahun 1945 dan Kedaulatan Rakyat
Dalam tata urutan peraturan perundang-undangan Indonesia, UUD NRI Tahun 1945 menempati posisi hukum dasar tertinggi. Segala peraturan di bawahnya tidak boleh bertentangan dengan UUD 1945.
Pasal 1 ayat (2) UUD 1945 menegaskan bahwa kedaulatan berada di tangan rakyat dan dilaksanakan menurut Undang-Undang Dasar.

Bagian: Makna Pembukaan UUD 1945
Pembukaan UUD 1945 terdiri atas 4 alinea yang memuat hak kemerdekaan segala bangsa, cita-cita negara merdeka bersatu berdaulat adil makmur, pengakuan kemerdekaan atas rahmat Tuhan Yang Maha Esa, serta tujuan negara dan rumusan Pancasila di alinea keempat.
''',
  'smp_pancasila_3': '''
Bagian: Keberagaman Suku, Agama, Ras, dan Antargolongan (SARA)
Sumpah Pemuda 1928 dan semboyan Bhinneka Tunggal Ika menjadi pilar utama menjaga persatuan di tengah keberagaman masyarakat Indonesia. Perbedaan budaya bukanlah alasan pertikaian, melainkan sarana saling memperkaya wawasan.

Bagian: Menjaga Harmoni Sosial di Lingkungan Remaja
Sikap toleran dapat diterapkan dengan mempelajari kesenian daerah lain, menghindari ujaran kebencian maupun sikap etnosentrisme (menganggap budaya sendiri paling unggul), serta berkolaborasi aktif di kegiatan sekolah dan masyarakat.
''',

  'smp_informatika_1': '''
Bagian: Empat Pilar Berpikir Komputasional (Computational Thinking)
Untuk menyelesaikan masalah kompleks secara sistematis, ilmu informatika mengajarkan 4 pilar:
1. Dekomposisi: memecah masalah besar menjadi bagian-bagian kecil yang mudah ditangani.
2. Pengenalan Pola: mencari kesamaan atau pola berulang di antara bagian masalah.
3. Abstraksi: menyaring informasi inti yang penting dan mengabaikan detail yang tidak relevan.
4. Algoritma: menyusun langkah kerja terurut yang jelas hingga masalah terselesaikan.

Bagian: Simbol Diagram Alir (Flowchart) dan Percabangan
- Oval/elips (Terminator): menandai Mulai (Start) dan Selesai (End).
- Jajar genjang: masukan (Input) atau keluaran (Output).
- Persegi panjang: proses perhitungan.
- Belah ketupat (Diamond): keputusan atau percabangan kondisi (Ya / Tidak).
- Perulangan (Loop) dipakai untuk menjalankan perintah berulang kali selama kondisi terpenuhi.
''',
  'smp_informatika_2': r'''
Bagian: Sistem Bilangan Biner (Basis 2) dan Desimal (Basis 10)
Komputer menyimpan dan memproses data menggunakan bilangan biner berbasis 2 yang hanya mengenal dua digit: 0 dan 1. Setiap posisi digit biner bernilai perpangkatan 2 dari kanan ke kiri: $2^0=1$, $2^1=2$, $2^2=4$, $2^3=8$, $2^4=16$, dan seterusnya.

Bagian: Rumus Konversi Biner dan Desimal
- Biner ke Desimal: kalikan setiap digit dengan bobot pangkat dua lalu jumlahkan.
- Desimal ke Biner: bagi bilangan desimal berulang kali dengan 2 dan catat sisa baginya dari bawah ke atas.

Subbagian: Contoh Soal Konversi
1. Ubah desimal $13$ ke biner: $13 = 8 + 4 + 0 + 1 = (1 \times 2^3) + (1 \times 2^2) + (0 \times 2^1) + (1 \times 2^0) = 1101_2$.
2. Ubah biner $1010_2$ ke desimal: $(1 \times 8) + (0 \times 4) + (1 \times 2) + (0 \times 1) = 10$.
''',
  'smp_informatika_3': '''
Bagian: Jaringan Komputer, Internet, dan Perangkat Penghubung
Jaringan komputer memungkinkan pertukaran data antarperangkat secara kabel (LAN) maupun nirkabel (Wi-Fi).
- Router adalah perangkat jaringan yang menghubungkan beberapa jaringan sekaligus menentukan rute pengiriman paket data menuju internet.
- Protokol HTTPS mengenkripsi pengiriman data agar lebih aman dibanding HTTP biasa.

Bagian: Format File Umum dan Keamanan Digital
- Gambar: .jpg, .png; Audio: .mp3, .wav; Dokumen: .pdf, .docx.
- Gunakan autentikasi dua faktor dan jangan mengunduh file berformat mencurigakan seperti .exe dari sumber tidak tepercaya.
''',

  'smp_seni_1': '''
Bagian: Menggambar Perspektif dan Garis Horizon
Gambar perspektif menciptakan kesan kedalaman ruang tiga dimensi di atas bidang datar. Benda yang letaknya jauh dari mata pengamat akan tampak semakin kecil mengarah ke titik hilang.
Garis horizon adalah garis mendatar imajiner yang mewakili ketinggian mata pengamat tempat titik hilang berada.

Bagian: Teknik Menggambar Arsir, Dusel, dan Aquarel
1. Teknik Arsir: menggoreskan garis sejajar atau menyilang untuk membentuk efek bayangan gelap-terang dan volume benda.
2. Teknik Dusel (gosok): menggosok goresan pensil agar gradasi terlihat halus.
3. Teknik Aquarel: melukis memakai cat air dengan sapuan tipis yang transparan.
''',
  'smp_seni_2': '''
Bagian: Merancang Poster Edukasi
Poster memadukan unsur gambar dan teks untuk menyampaikan pesan atau ajakan kepada pembaca secara cepat.
Ciri poster yang efektif:
- Kalimat singkat, padat, komunikatif, dan mudah diingat.
- Visual menarik serta berhubungan erat dengan isi pesan.
- Memiliki kontras warna yang jelas antara teks judul dan warna latar sehingga langsung terbaca dari jarak jauh.

Bagian: Empat Prinsip Tata Letak (Komposisi)
Desain poster yang harmonis menerapkan kesatuan (unity), keseimbangan (balance), irama (rhythm), dan kontras penekanan pada informasi utama.
''',
  'smp_seni_3': '''
Bagian: Permainan Ansambel Musik Tradisional
Ansambel musik adalah pertunjukan musik yang dimainkan secara bersama-sama menggunakan beberapa alat musik oleh sekelompok pemain.
- Ansambel sejenis memainkan alat musik serupa (misalnya ansambel angklung).
- Ansambel campuran memadukan alat musik ritmis, melodis, dan harmonis.

Bagian: Kekayaan Alat Musik Nusantara
- Gamelan (Jawa dan Bali): ansambel tradisional berbahan perunggu yang dimainkan dengan cara dipukul.
- Kolintang (Sulawesi Utara): alat musik pukul berbahan kayu.
- Sasando (Pulau Rote, Nusa Tenggara Timur): alat musik petik dengan resonator daun lontar.
''',

  'smp_pjok_1': '''
Bagian: Teknik Dasar Bola Basket dan Bola Voli
1. Bola Basket (5 pemain per tim):
   - Chest pass: operan bola lurus setinggi dada.
   - Bounce pass: operan bola dipantulkan ke lantai.
   - Lay-up shoot: tembakan jarak dekat ring sambil melangkah dua kali dan melompat.
2. Bola Voli (6 pemain per tim):
   - Servis: pukulan pembuka permainan dari belakang garis.
   - Passing bawah dan passing atas: menerima dan mengumpan bola.
   - Smash dan block: serangan tajam dan bendungan dekat net.
''',
  'smp_pjok_2': r'''
Bagian: Komponen Kebugaran Jasmani dan Latihan Otot
- Kecepatan (speed): kemampuan berpindah menempuh jarak dalam waktu sesingkat mungkin.
- Kekuatan otot perut dilatih dengan sit-up; otot lengan, bahu, dan dada dilatih dengan push-up.
- Kelenturan dan daya tahan jantung-paru dilatih lewat lari jarak menengah atau bersepeda rutin.

Bagian: Menghitung Zona Denyut Nadi Latihan
Denyut nadi maksimal (DNM) diperkirakan dengan rumus:
$$\text{DNM} = 220 - \text{usia (tahun)}$$
Zona latihan aerobik yang aman dan efektif umumnya berada pada $60\% - 80\%$ dari DNM.

Subbagian: Contoh Hitung Zona Latihan
Untuk siswa SMP berusia 15 tahun:
1. $\text{DNM} = 220 - 15 = 205\text{ denyut/menit}$.
2. Batas minimal ($60\%$): $0{,}60 \times 205 = 123\text{ denyut/menit}$.
3. Batas maksimal ($80\%$): $0{,}80 \times 205 = 164\text{ denyut/menit}$.
''',
  'smp_pjok_3': '''
Bagian: Atletik Lari Jarak Pendek (Sprint)
Perlombaan sprint (100 m, 200 m, 400 m) menggunakan start jongkok di balok start dengan aba-aba "Bersedia", "Siap", dan "Ya" (atau bunyi pistol). Tubuh condong ke depan saat akselerasi awal lalu memasuki garis finis dengan membusungkan dada.

Bagian: Pertolongan Pertama (P3K) Cedera Olahraga
Jika teman mengalami kram otot saat berolahraga:
1. Segera hentikan aktivitas fisik.
2. Luruskan dan regangkan otot yang kram secara perlahan (jangan dipijat keras secara mendadak).
3. Berikan kompres serta minum air secukupnya agar cairan tubuh pulih.
''',

  'smp_prakarya_1': '''
Bagian: Klasifikasi Bahan Lunak Alam dan Buatan
Dalam kerajinan tangan, bahan lunak dibedakan menjadi dua kelompok:
1. Bahan lunak alam: berasal langsung dari alam tanpa rekayasa kimia berat, misalnya tanah liat, getah nyatu, kulit hewan, dan bubur tisu/kertas alami.
2. Bahan lunak buatan: diolah secara kimiawi atau pabrikasi agar mudah dibentuk, seperti sabun batang, lilin (parafin), polymer clay, dan fiberglass.

Bagian: Keselamatan Kerja Saat Mengukir
Saat mengukir bahan seperti sabun atau kayu lunak, gunakan sarung tangan kerja sederhana untuk melindungi jari dari goresan pisau ukir serta simpan alat di tempat kering setelah selesai.
''',
  'smp_prakarya_2': '''
Bagian: Teknik Pengolahan Bahan Pangan Lokal
Pengolahan pangan menerapkan teknik panas basah dan panas kering sesuai hasil akhir yang diinginkan:
- Boiling: merebus bahan dalam air mendidih bersuhu sekitar 100 derajat Celcius.
- Steaming: mengukus bahan menggunakan uap air panas.
- Grilling: memanggang bahan di atas bara api atau pemanggang.
- Deep frying: menggoreng bahan hingga terendam minyak panas.

Bagian: Olahan Pangan Setengah Jadi
Umbi-umbian seperti singkong dan ubi jalar dapat diolah menjadi bahan setengah jadi tahan lama seperti tepung tapioka dan gaplek, atau langsung menjadi keripik.
''',
  'smp_prakarya_3': r'''
Bagian: Pengemasan, Pelabelan, dan Promosi Produk
Kemasan menjaga makanan tetap higienis, terlindung dari udara lembap, dan tampil menarik. Label produk pangan wajib memuat nama produk, komposisi bahan, berat bersih (netto), dan tanggal kedaluwarsa.

Bagian: Rumus Menentukan Harga Jual Produk
Harga jual sehat mempertimbangkan total biaya bahan baku, biaya operasional/tenaga kerja, dan keuntungan wajar:
$$\text{Harga Pokok Total} = \text{Biaya Bahan} + \text{Operasional}$$
$$\text{Harga Jual per Unit} = \frac{\text{Harga Pokok Total} + \text{Target Laba}}{\text{Jumlah Produk}}$$

Subbagian: Contoh Soal Hitung Harga Jual
Biaya membuat 20 bungkus keripik adalah Rp120.000 (bahan Rp90.000 + kemasan dan gas Rp30.000). Jika penjual menargetkan total laba Rp40.000, berapa harga jual per bungkus?
$$\text{Harga per bungkus} = \frac{120.000 + 40.000}{20} = \frac{160.000}{20} = \text{Rp}8.000$$
''',
};
