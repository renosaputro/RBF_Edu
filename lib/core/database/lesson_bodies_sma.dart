const Map<String, String> lessonBodiesSma = {

  'sma_mat_wajib_1': r'''
Bagian: Persamaan dan Fungsi Kuadrat
Bentuk umum persamaan kuadrat adalah:
$$ax^2 + bx + c = 0 \quad (a \neq 0)$$
Diskriminan ($D$) menentukan sifat akar-akarnya:
$$D = b^2 - 4ac$$
- Jika $D > 0$, terdapat 2 akar real berbeda.
- Jika $D = 0$, terdapat 1 akar real kembar.
- Jika $D < 0$, tidak memiliki akar real.

Bagian: Rumus Jumlah, Hasil Kali Akar, dan Titik Puncak
- Jumlah akar: $x_1 + x_2 = -\frac{b}{a}$
- Hasil kali akar: $x_1 \cdot x_2 = \frac{c}{a}$
- Sumbu simetri grafik $f(x) = ax^2 + bx + c$: $x_p = -\frac{b}{2a}$ dan nilai balik $y_p = f(x_p)$.

Subbagian: Contoh Soal Hitung
Tentukan nilai minimum fungsi $f(x) = x^2 - 4x + 7$:
1. Hitung sumbu simetri: $x_p = -\frac{-4}{2(1)} = 2$.
2. Substitusikan ke fungsi: $f(2) = 2^2 - 4(2) + 7 = 4 - 8 + 7 = 3$.
''',
  'sma_mat_wajib_2': r'''
Bagian: Perbandingan Trigonometri dan Sudut Istimewa
Pada segitiga siku-siku terhadap sudut $\theta$:
$$\sin \theta = \frac{\text{depan}}{\text{miring}}, \quad \cos \theta = \frac{\text{samping}}{\text{miring}}, \quad \tan \theta = \frac{\text{depan}}{\text{samping}}$$
Nilai sudut istimewa:
- $\sin 30^\circ = \frac{1}{2}, \quad \sin 45^\circ = \frac{1}{2}\sqrt{2}, \quad \sin 60^\circ = \frac{1}{2}\sqrt{3}$
- $\cos 30^\circ = \frac{1}{2}\sqrt{3}, \quad \cos 45^\circ = \frac{1}{2}\sqrt{2}, \quad \cos 60^\circ = \frac{1}{2}$
- $\tan 45^\circ = 1, \quad \sin^2 x + \cos^2 x = 1$

Bagian: Aturan Sinus dan Tanda Kuadran
- Kuadran I (semua positif), Kuadran II ($\sin$ positif), Kuadran III ($\tan$ positif), Kuadran IV ($\cos$ positif).
- Aturan Sinus pada segitiga sembarang: $\frac{a}{\sin A} = \frac{b}{\sin B} = \frac{c}{\sin C}$.

Subbagian: Contoh Soal Hitung Trigonometri
Jika $\sin \alpha = \frac{3}{5}$ dengan $\alpha$ sudut lancip, hitung $\cos \alpha$:
1. Sisi depan $= 3$, miring $= 5$, maka samping $= \sqrt{5^2 - 3^2} = \sqrt{16} = 4$.
2. Jadi $\cos \alpha = \frac{\text{samping}}{\text{miring}} = \frac{4}{5}$.
''',
  'sma_mat_wajib_3': r'''
Bagian: Barisan dan Deret Aritmatika serta Geometri
- Barisan Aritmatika (beda $b$): $U_n = a + (n - 1)b$ dan jumlah $n$ suku $S_n = \frac{n}{2}(2a + (n - 1)b)$.
- Barisan Geometri (rasio $r$): $U_n = a \cdot r^{n-1}$ dan jumlah $S_n = \frac{a(r^n - 1)}{r - 1}$ ($r \neq 1$).

Bagian: Statistika dan Peluang Dasar
- Rata-rata (mean): $\bar{x} = \frac{\sum x_i}{n}$.
- Median: nilai tengah data terurut; Modus: nilai paling sering muncul; Jangkauan: $x_{\max} - x_{\min}$.
- Peluang kejadian $A$: $P(A) = \frac{n(A)}{n(S)}$.

Subbagian: Contoh Soal Hitung Deret Aritmatika
Diketahui barisan aritmatika $5, 9, 13, 17, \dots$. Tentukan suku ke-10 ($U_{10}$):
- $a = 5$ dan $b = 9 - 5 = 4$.
- $U_{10} = 5 + (10 - 1) \times 4 = 5 + 36 = 41$.
''',

  'sma_mat_minat_1': r'''
Bagian: Metode Menghitung Limit Fungsi Aljabar
Untuk menentukan $\lim_{x \to c} f(x)$:
1. Lakukan substitusi langsung $x = c$.
2. Jika menghasilkan bentuk tak tentu $\frac{0}{0}$, faktorkan pembilang dan penyebut lalu coret faktor pembuat nol $(x - c)$, atau kalikan dengan akar sekawan.
3. Untuk limit menuju tak hingga ($\lim_{x \to \infty} \frac{P(x)}{Q(x)}$): jika pangkat tertinggi pembilang dan penyebut sama ($x^n$), nilainya adalah perbandingan koefisien pangkat tertingginya.

Bagian: Rumus Dasar Limit Trigonometri ($x \to 0$)
$$\lim_{x \to 0} \frac{\sin ax}{bx} = \frac{a}{b}, \qquad \lim_{x \to 0} \frac{\tan ax}{bx} = \frac{a}{b}$$

Subbagian: Contoh Soal Limit Pemfaktoran
Hitung $\lim_{x \to 4} \frac{x^2 - 16}{x - 4}$:
$$\lim_{x \to 4} \frac{(x - 4)(x + 4)}{x - 4} = \lim_{x \to 4} (x + 4) = 4 + 4 = 8$$
''',
  'sma_mat_minat_2': r'''
Bagian: Turunan Fungsi Aljabar dan Aturannya
Jika $f(x) = a \cdot x^n$, maka turunan pertamanya adalah:
$$f'(x) = a \cdot n \cdot x^{n-1}$$
Turunan konstanta $k$ adalah $0$.

Bagian: Aplikasi Turunan Fungsi
1. Gradien garis singgung kurva $y = f(x)$ di $x = c$ adalah $m = f'(c)$.
2. Titik stasioner (nilai balik maksimum/minimum) tercapai ketika $f'(x) = 0$.
3. Jika fungsi posisi $s(t)$ diketahui, kecepatan sesaatnya adalah $v(t) = s'(t)$.

Subbagian: Contoh Soal Hitung Gradien Kurva
Tentukan gradien garis singgung kurva $y = x^2 + 3x$ di titik $x = 1$:
1. Turunkan fungsi: $y' = 2x + 3$.
2. Substitusikan $x = 1$: $m = 2(1) + 3 = 5$.
''',
  'sma_mat_minat_3': r'''
Bagian: Integral Tak Tentu (Antiturunan)
Kebalikan dari turunan untuk $n \neq -1$ adalah:
$$\int a x^n \, dx = \frac{a}{n + 1} x^{n + 1} + C$$

Bagian: Integral Tentu dan Luas Daerah
Berdasarkan Teorema Dasar Kalkulus, jika $F'(x) = f(x)$ maka:
$$\int_{a}^{b} f(x) \, dx = F(b) - F(a)$$
Integral tentu dipakai untuk menghitung luas daerah di bawah kurva positif $y = f(x)$ pada selang $[a, b]$.

Subbagian: Contoh Soal Integral Tentu
Hitung nilai $\int_{0}^{2} 3x^2 \, dx$:
1. Antiturunan: $F(x) = \frac{3}{2+1} x^3 = x^3$.
2. Evaluasi batas: $F(2) - F(0) = 2^3 - 0^3 = 8$.
''',

  'sma_fisika_1': r'''
Bagian: Gerak Lurus Berubah Beraturan (GLBB) dan Jatuh Bebas
Pada gerak dengan percepatan tetap $a$:
$$v_t = v_0 + a \cdot t, \qquad s = v_0 \cdot t + \frac{1}{2} a \cdot t^2, \qquad v_t^2 = v_0^2 + 2 \cdot a \cdot s$$
Untuk gerak jatuh bebas ($v_0 = 0, a = g$): $v_t = \sqrt{2 \cdot g \cdot h}$. Luas daerah di bawah grafik $v-t$ sama dengan perpindahan benda.

Bagian: Komponen dan Resultan Vektor
- Vektor gaya $F$ bersudut $\theta$ terhadap sumbu-x: $F_x = F \cos \theta$ dan $F_y = F \sin \theta$.
- Resultan dua vektor saling tegak lurus ($90^\circ$): $R = \sqrt{F_1^2 + F_2^2}$.

Subbagian: Contoh Soal GLBB
Benda diam ($v_0 = 0$) bergerak dengan percepatan $4\text{ m/s}^2$ selama $5\text{ s}$. Jarak tempuhnya:
$$s = 0 + \frac{1}{2} \times 4 \times 5^2 = 2 \times 25 = 50\text{ m}$$
''',
  'sma_fisika_2': r'''
Bagian: Hukum Ohm, Arus Listrik, dan Rangkaian Hambatan
- Kuat arus listrik: $I = \frac{Q}{t}$ (Ampere), diukur dengan amperemeter terpasang seri.
- Hukum Ohm: $V = I \cdot R$ (Volt), tegangan diukur dengan voltmeter terpasang paralel.
- Rangkaian seri: $R_s = R_1 + R_2 + \dots$ (arus sama).
- Rangkaian paralel: $\frac{1}{R_p} = \frac{1}{R_1} + \frac{1}{R_2} + \dots$ (tegangan sama).

Bagian: Daya dan Energi Listrik
$$P = V \cdot I = I^2 R, \qquad W = P \cdot t = V \cdot I \cdot t$$

Subbagian: Contoh Soal Rangkaian dan Energi
Dua resistor $4\,\Omega$ dan $6\,\Omega$ disusun seri lalu diberi tegangan $20\text{ V}$.
1. Hambatan total: $R_s = 4 + 6 = 10\,\Omega$.
2. Arus mengalir: $I = \frac{V}{R_s} = \frac{20}{10} = 2\text{ A}$.
''',
  'sma_fisika_3': r'''
Bagian: Usaha, Energi Kinetik, Energi Potensial, dan Kekekalan Energi
- Usaha oleh gaya bersudut $\theta$: $W = F \cdot s \cos \theta$.
- Energi Kinetik: $E_k = \frac{1}{2} m v^2$ dan Energi Potensial: $E_p = m g h$.
- Hukum Kekekalan Energi Mekanik (tanpa gesekan): $E_{k1} + E_{p1} = E_{k2} + E_{p2}$.

Bagian: Momentum Linear dan Impuls
- Momentum: $p = m \cdot v$ (satuan $\text{kg}\cdot\text{m/s}$).
- Impuls: $I = F \cdot \Delta t = \Delta p = m(v_2 - v_1)$.

Subbagian: Contoh Soal Hitung Energi Kinetik
Benda bermassa $4\text{ kg}$ bergerak dengan kecepatan $5\text{ m/s}$. Berapa energi kinetiknya?
$$E_k = \frac{1}{2} \times 4 \times 5^2 = 2 \times 25 = 50\text{ J}$$
''',

  'sma_kimia_1': r'''
Bagian: Struktur Atom, Ion, dan Isotop
Pada notasi unsur $_{Z}^{A}X$:
- Nomor atom $Z =$ jumlah proton (dan jumlah elektron pada atom netral).
- Jumlah neutron $n = A - Z$.
- Pada ion bermuatan: kation $X^{q+}$ melepas $q$ elektron ($\text{elektron} = Z - q$), sedangkan anion $X^{q-}$ menangkap $q$ elektron ($\text{elektron} = Z + q$).
- Isotop adalah atom berjumlah proton sama ($Z$ sama) tetapi nomor massa $A$ berbeda. Massa atom relatif rata-rata:
$$A_r = \frac{(\%_1 \times m_1) + (\%_2 \times m_2)}{100}$$

Bagian: Konfigurasi Elektron dan Ikatan Kimia
Elektron kulit atom diisi berurutan K(2), L(8), M(18). Elektron pada kulit terluar disebut elektron valensi.
- Ikatan ion: serah terima elektron antara logam dan nonlogam (contoh: $\text{NaCl}$).
- Ikatan kovalen: pemakaian bersama pasangan elektron antar atom nonlogam (contoh: $\text{H}_2\text{O}, \text{CO}_2$).

Subbagian: Contoh Soal Hitung Partikel Ion
Ion magnesium $_{12}^{24}\text{Mg}^{2+}$ memiliki:
- Proton $= 12$, Neutron $= 24 - 12 = 12$, Elektron $= 12 - 2 = 10$.
''',
  'sma_kimia_2': r'''
Bagian: Konsep Mol dan Hubungan Stoikiometri
Satu mol zat mengandung $6{,}02 \times 10^{23}$ partikel (Bilangan Avogadro $L$). Rumus konversi mol ($n$):
$$n = \frac{m}{M_r} = \frac{N}{6{,}02 \times 10^{23}} = \frac{V_{\text{STP}}}{22{,}4\text{ L/mol}}$$
Massa molekul relatif ($M_r$) dihitung dengan menjumlahkan massa atom relatif ($A_r$) seluruh atom penyusunnya.

Bagian: Molaritas Larutan dan Pengenceran
- Molaritas: $M = \frac{n}{V(\text{liter})} = \frac{m}{M_r} \times \frac{1.000}{V(\text{mL})}$
- Rumus pengenceran larutan: $M_1 \cdot V_1 = M_2 \cdot V_2$.

Subbagian: Contoh Soal Hitung Molaritas
Hitung molaritas $4\text{ gram}$ NaOH ($M_r = 40$) yang dilarutkan hingga volume $500\text{ mL}$ ($0{,}5\text{ L}$):
1. Jumlah mol: $n = \frac{4}{40} = 0{,}1\text{ mol}$.
2. Molaritas: $M = \frac{0{,}1}{0{,}5} = 0{,}2\text{ M}$.
''',
  'sma_kimia_3': r'''
Bagian: Perhitungan pH Asam Kuat, Basa Kuat, dan Netralisasi
Skala pH berkisar dari 0 hingga 14 pada suhu $25^\circ\text{C}$ ($pH + pOH = 14$):
- Asam kuat valensi $a$: $[H^+] = M_a \times a$, lalu $pH = -\log[H^+]$.
- Basa kuat valensi $b$: $[OH^-] = M_b \times b$, lalu $pOH = -\log[OH^-]$ dan $pH = 14 - pOH$.
- Titrasi netralisasi asam-basa: $M_a \cdot V_a \cdot a = M_b \cdot V_b \cdot b$.

Bagian: Termokimia dan Perubahan Entalpi ($\Delta H$)
Reaksi eksoterm melepas kalor ($\Delta H < 0$), sedangkan endoterm menyerap kalor ($\Delta H > 0$). Kalor reaksi pada kalorimeter: $q = m \cdot c \cdot \Delta T$ dan $\Delta H = -\frac{q}{n}$.

Subbagian: Contoh Soal Hitung pH
Tentukan pH larutan $\text{H}_2\text{SO}_4$ $0{,}005\text{ M}$ (valensi asam $a = 2$):
1. $[H^+] = 0{,}005 \times 2 = 0{,}01\text{ M} = 10^{-2}\text{ M}$.
2. $pH = -\log(10^{-2}) = 2$.
''',

  'sma_biologi_1': r'''
Bagian: Enzim dan Mekanisme Metabolisme
Enzim adalah biokatalisator berbahan protein (apoenzim) yang mempercepat reaksi metabolisme di dalam sel dengan cara menurunkan energi aktivasi.
- Teori Lock and Key: sisi aktif enzim kaku dan hanya cocok dengan substrat spesifik.
- Aktivitas enzim dipengaruhi suhu (suhu terlalu tinggi merusak/mendenaturasi enzim), pH, dan inhibitor kompetitif.

Bagian: Katabolisme (Respirasi Sel) dan Anabolisme
1. Respirasi Aerob: pemecahan glukosa menghasilkan $CO_2$, $H_2O$, dan energi ATP ($\pm 36 - 38$ ATP) melalui Glikolisis (sitoplasma), Siklus Krebs, dan Transpor Elektron.
2. Respirasi Anaerob pada sel otot saat kurang oksigen menghasilkan asam laktat.
3. Anabolisme contohnya fotosintesis: reaksi terang di tilakoid/grana dan siklus Calvin di stroma.
''',
  'sma_biologi_2': r'''
Bagian: DNA, RNA, dan Sintesis Protein
Dogma sentral biologi molekuler: DNA -> mRNA -> Protein.
- Basa nitrogen DNA: Adenin (A) berpasangan dengan Timin (T), Guanin (G) berpasangan dengan Sitosin (C). Pada RNA, Timin diganti Urasil (U).
- Transkripsi berlangsung di inti sel (menyalin DNA ke mRNA), sedangkan Translasi terjadi di ribosom (merangkai asam amino).

Bagian: Hukum Mendel dan Perhitungan Rasio Persilangan
- Hukum Mendel I (Segregasi): persilangan monohibrid dominan penuh $Aa \times Aa$ menghasilkan rasio fenotipe $3 : 1$ ($75\%$ dominan, $25\%$ resesif) dan genotipe $1 : 2 : 1$ ($AA : Aa : aa$).
- Hukum Mendel II (Asortasi Bebas): persilangan dihibrid $AaBb \times AaBb$ menghasilkan rasio fenotipe F2 klasik $9 : 3 : 3 : 1$.

Subbagian: Contoh Hitung Persilangan
Jika disilangkan dua kacang polong berbiji bulat heterozigot ($Bb \times Bb$) dan dihasilkan 400 keturunan, berapa banyak keturunan yang berbiji keriput ($bb$)?
$$\text{Peluang } bb = \frac{1}{4}, \quad \text{Jumlah} = \frac{1}{4} \times 400 = 100\text{ tanaman}$$
''',
  'sma_biologi_3': '''
Bagian: Mutasi Gen dan Kromosom
Mutasi adalah perubahan materi genetik yang dapat diwariskan jika terjadi pada sel gamet. Mutasi gen meliputi substitusi basa (perubahan titik) serta delesi atau insersi (pergeseran kerangka baca). Kelainan terpaut kromosom X misalnya hemofilia dan buta warna.

Bagian: Teori Evolusi dan Bioteknologi Modern
- Seleksi alam (Charles Darwin): individu yang paling mampu beradaptasi terhadap lingkungan akan bertahan hidup dan mewariskan sifatnya.
- Bioteknologi konvensional memanfaatkan mikroorganisme utuh (seperti Saccharomyces cerevisiae untuk tape/roti, Rhizopus oryzae untuk tempe), sedangkan bioteknologi modern memanfaatkan rekayasa genetika (contohnya produksi hormon insulin manusia melalui plasmid bakteri).
''',

  'sma_ekonomi_1': r'''
Bagian: Hukum Permintaan, Penawaran, dan Keseimbangan Pasar
- Hukum Permintaan: jika harga ($P$) naik maka jumlah yang diminta ($Q_d$) turun (ceteris paribus).
- Hukum Penawaran: jika harga ($P$) naik maka jumlah yang ditawarkan ($Q_s$) naik.
- Keseimbangan pasar (ekuilibrium) terjadi ketika:
$$Q_d = Q_s$$
Biaya peluang (opportunity cost) adalah nilai alternatif terbaik yang dikorbankan saat menentukan pilihan ekonomi.

Subbagian: Contoh Soal Hitung Keseimbangan Pasar
Diketahui fungsi permintaan $Q_d = 40 - 2P$ dan penawaran $Q_s = 10 + 3P$. Tentukan harga ($P$) dan jumlah ($Q$) keseimbangan:
1. $40 - 2P = 10 + 3P \rightarrow 30 = 5P \rightarrow P = 6$.
2. Substitusikan ke $Q_d$: $Q = 40 - 2(6) = 28$.
''',
  'sma_ekonomi_2': r'''
Bagian: Perhitungan Pendapatan Nasional (PDB/GDP) dan Pendapatan per Kapita
Dengan pendekatan pengeluaran:
$$GDP = C + I + G + (X - M)$$
($C =$ konsumsi rumah tangga, $I =$ investasi, $G =$ belanja pemerintah, $X - M =$ ekspor neto).
Pendapatan per kapita dihitung dengan membagi PDB/PNB dengan jumlah penduduk suatu negara.

Bagian: Inflasi dan Indeks Harga Konsumen (IHK)
Inflasi adalah kenaikan harga barang dan jasa secara umum dan terus-menerus. Laju inflasi diukur dari kenaikan IHK:
$$\text{Laju Inflasi} = \frac{\text{IHK}_t - \text{IHK}_{t-1}}{\text{IHK}_{t-1}} \times 100\%$$
''',
  'sma_ekonomi_3': r'''
Bagian: Kebijakan Moneter dan Kebijakan Fiskal
- Kebijakan Moneter dijalankan Bank Indonesia (bank sentral) untuk menjaga stabilitas rupiah melalui suku bunga acuan (BI Rate), giro wajib minimum, dan operasi pasar terbuka.
- Kebijakan Fiskal dijalankan pemerintah melalui pengaturan tarif pajak dan pos pengeluaran APBN.

Bagian: Persamaan Dasar Akuntansi
Setiap transaksi keuangan selalu menjaga keseimbangan antara harta (aset) dan sumber pendanaannya:
$$\text{Aset} = \text{Liabilitas (Utang)} + \text{Ekuitas (Modal)}$$

Subbagian: Contoh Hitung Ekuitas
Sebuah usaha bimbel memiliki total aset Rp85.000.000 dan utang bank Rp25.000.000. Maka modal pemiliknya (ekuitas) adalah:
$$\text{Ekuitas} = 85.000.000 - 25.000.000 = \text{Rp}60.000.000$$
''',

  'sma_sejarah_1': '''
Bagian: Unsur Sejarah dan Cara Berpikir Diakronik serta Sinkronik
Peristiwa sejarah selalu melibatkan tiga unsur utama: manusia (pelaku), ruang (tempat), dan waktu.
- Berpikir diakronik (kronologis): menelusuri peristiwa memanjang dalam waktu tetapi menyempit dalam ruang.
- Berpikir sinkronik: mengkaji peristiwa secara mendalam pada kurun waktu tertentu dengan meluas dalam ruang.
- Sumber sejarah primer berasal langsung dari saksi mata atau peninggalan asli sejaman (arsip, prasasti).

Bagian: Pergerakan Nasional Menuju Kemerdekaan
Lahirnya Budi Utomo (1908), Sarekat Islam, Indische Partij, hingga Sumpah Pemuda (28 Oktober 1928) menumbuhkan kesadaran berbangsa Indonesia yang terstruktur.
''',
  'sma_sejarah_2': '''
Bagian: Proklamasi Kemerdekaan 17 Agustus 1945
Jepang menyerah kepada Sekutu pada 15 Agustus 1945. Golongan muda mengamankan Soekarno-Hatta ke Rengasdengklok (16 Agustus 1945) agar proklamasi segera diumumkan tanpa campur tangan Jepang. Teks proklamasi diketik oleh Sayuti Melik dan dibacakan pada 17 Agustus 1945 di Jl. Pegangsaan Timur No. 56 Jakarta.

Bagian: Diplomasi Mempertahankan Kedaulatan
Selain perjuangan bersenjata, diplomasi ditempuh melalui Perundingan Linggarjati, Renville, Roem-Royen, hingga Konferensi Meja Bundar (KMB) 1949 di Den Haag yang menghasilkan pengakuan kedaulatan Republik Indonesia.
''',
  'sma_sejarah_3': '''
Bagian: Dinamika Demokrasi Terpimpin, Orde Baru, dan Reformasi 1998
- Konferensi Asia-Afrika (KAA) 1955 di Gedung Merdeka Bandung melahirkan Dasasila Bandung dan memperkuat politik luar negeri bebas aktif.
- Surat Perintah Sebelas Maret (Supersemar) tahun 1966 menandai transisi ke masa Orde Baru yang memfokuskan pembangunan ekonomi lewat Pelita.
- Krisis moneter 1997-1998 memicu gerakan Reformasi 1998 yang menuntut pemberantasan KKN (Korupsi, Kolusi, Nepotisme), penegakan hukum, kebebasan pers, dan amendemen UUD 1945.
''',

  'sma_geografi_1': '''
Bagian: Empat Prinsip Utama dan Pendekatan Geografi
1. Prinsip Persebaran: fenomena alam dan sosial tersebar tidak merata di permukaan bumi.
2. Prinsip Interelasi: hubungan saling terkait antara satu gejala dan gejala lain.
3. Prinsip Deskripsi: pemaparan kondisi wilayah lewat peta, grafik, dan angka.
4. Prinsip Korologi: memadukan persebaran, interelasi, dan deskripsi pada suatu wilayah.
Pendekatan kelingkungan (ekologi) menganalisis interaksi manusia dengan lingkungan alamnya.

Bagian: Litosfer dan Lapisan Atmosfer
- Litosfer (kerak bumi) tersusun dari batuan beku (granit, basal), sedimen, dan metamorf. Posisi Indonesia di pertemuan tiga lempeng tektonik (Indo-Australia, Eurasia, Pasifik) memicu tingginya aktivitas gempa dan gunung api.
- Atmosfer terdiri dari troposfer (lapisan tempat cuaca, awan, hujan), stratosfer (tempat lapisan ozon O3 pelindung sinar UV), mesosfer, termosfer, dan eksosfer.
''',
  'sma_geografi_2': '''
Bagian: Siklus Hidrologi (Air)
Panas matahari menggerakkan peredaran air di Bumi melalui tahapan:
1. Evaporasi (penguapan air laut/danau) dan Transpirasi (penguapan dari tumbuhan).
2. Kondensasi (uap air mendingin menjadi awan).
3. Presipitasi (turunnya air hujan atau salju ke permukaan bumi).
4. Infiltrasi (peresapan air ke dalam tanah) dan Limpasan permukaan (aliran sungai kembali ke laut).

Bagian: Mitigasi Bencana Geologis dan Hidrometeorologis
Mitigasi bencana bertujuan mengurangi risiko korban dan kerugian melalui pemetaan daerah rawan banjir/longsor, pemasangan sistem peringatan dini tsunami, serta pelatihan jalur evakuasi warga.
''',
  'sma_geografi_3': r'''
Bagian: Penginderaan Jauh dan Sistem Informasi Geografis (SIG)
Penginderaan jauh memperoleh informasi objek di permukaan bumi tanpa menyentuhnya secara langsung, menggunakan sensor pada satelit atau pesawat udara.
Sistem Informasi Geografis (SIG) mengolah data spasial berlapis (overlay) untuk pemetaan tata guna lahan, zonasi rawan bencana, hingga penentuan lokasi fasilitas umum.

Bagian: Rumus Skala Peta dan Garis Kontur
$$\text{Skala} = \frac{\text{Jarak di Peta}}{\text{Jarak Sebenarnya}}, \qquad CI = \frac{1}{2.000} \times \text{Penyebut Skala}$$
($CI =$ Contour Interval atau selisih ketinggian antargaris kontur dalam meter).

Subbagian: Contoh Soal Hitung Skala dan Kontur
Peta topografi berskala $1 : 50.000$ memiliki interval kontur sebesar:
$$CI = \frac{50.000}{2.000} = 25\text{ meter}$$
''',

  'sma_sosiologi_1': '''
Bagian: Interaksi Sosial dan Agen Sosialisasi
Syarat utama terjadinya interaksi sosial adalah adanya kontak sosial (langsung maupun tidak langsung) dan komunikasi timbal balik.
Sosialisasi adalah proses individu mempelajari nilai, norma, dan peran sosial di masyarakat. Keluarga berperan sebagai agen sosialisasi primer yang menanamkan nilai dasar sejak dini, diikuti sekolah, kelompok sebaya, dan media massa.

Bagian: Nilai, Norma, dan Penyimpangan Sosial
Nilai dan norma sosial menjadi pedoman agar tercipta keteraturan masyarakat. Tindakan yang bertentangan dengan norma disebut penyimpangan sosial, yang dicegah melalui pengendalian sosial persuasif (imbauan/bimbingan) maupun koersif (sanksi tegas).
''',
  'sma_sosiologi_2': '''
Bagian: Stratifikasi Sosial dan Diferensiasi Sosial
- Stratifikasi sosial adalah pelapisan masyarakat secara bertingkat (vertikal) berdasarkan kekayaan ekonomi, pendidikan, kekuasaan, atau kehormatan.
- Diferensiasi sosial adalah penggolongan masyarakat secara sejajar (horizontal), seperti keragaman suku bangsa, agama, bahasa daerah, dan jenis profesi.

Bagian: Mobilitas Sosial Vertikal dan Horizontal
- Mobilitas vertikal naik (social climbing): peningkatan status sosial, misalnya staf diangkat menjadi manajer.
- Mobilitas vertikal turun (social sinking): penurunan status sosial.
- Mobilitas horizontal: perpindahan posisi sosial yang sederajat, misalnya seorang guru pindah mengajar dari SMA A ke SMA B dengan jabatan yang sama.
''',
  'sma_sosiologi_3': '''
Bagian: Penyelesaian Konflik dan Perubahan Budaya
Upaya meredakan konflik sosial melalui pihak ketiga antara lain:
- Mediasi: pihak ketiga hanya sebagai penengah pemberi saran, keputusan tetap di pihak bertikai.
- Arbitrase: pihak ketiga berwenang memberi keputusan yang mengikat kedua pihak.
Sementara dalam percampuran budaya: Akulturasi memadukan dua budaya tanpa menghilangkan jati diri budaya lama, sedangkan Asimilasi meleburkan perbedaan budaya hingga melahirkan budaya baru.

Bagian: Dampak Globalisasi di Bidang Pendidikan
Globalisasi mempermudah akses sumber belajar daring, pertukaran ilmu lintas negara, dan riset bersama, namun menuntut sikap kritis menyaring budaya luar serta menjaga kearifan lokal.
''',

  'sma_bindo_1': '''
Bagian: Teks Editorial (Tajuk Rencana)
Teks editorial ditulis oleh redaksi media massa untuk menyampaikan pandangan, sikap, dan kritik konstruktif terhadap isu aktual di masyarakat (sosial, pendidikan, ekonomi, atau politik).
Strukturnya terdiri atas:
1. Pengenalan isu (tesis masalah hangat).
2. Penyampaian argumen (didukung fakta data terukur dan alasan logis).
3. Penegasan ulang (simpulan atau rekomendasi solusi).

Bagian: Membedakan Kalimat Fakta dan Opini dalam Editorial
- Fakta memuat data angka resmi, tanggal, atau peristiwa yang dapat diverifikasi kebenarannya (contoh: "Berdasarkan data BPS tahun 2024, angka melek huruf naik menjadi 96%.").
- Opini memuat penilaian atau saran penulis dengan penanda seperti "seharusnya", "menurut saya", atau "tampaknya".
''',
  'sma_bindo_2': '''
Bagian: Sistematika dan Kebahasaan Karya Ilmiah
Karya ilmiah memaparkan hasil penelitian atau kajian secara objektif dan sistematis:
1. Pendahuluan (latar belakang, rumusan masalah, tujuan).
2. Tinjauan Pustaka (landasan teori).
3. Metode Penelitian.
4. Hasil dan Pembahasan.
5. Penutup (Simpulan yang menjawab rumusan masalah serta Saran).

Bagian: Kaidah Daftar Pustaka dan Judul Karya Ilmiah
- Daftar pustaka disusun secara alfabetis berdasarkan nama belakang penulis.
- Dalam karya ilmiah, kata ganti "aku" dihindari dan diganti istilah formal seperti "penulis" atau "peneliti".
- Judul karya ilmiah memakai huruf kapital pada setiap kata utama kecuali kata tugas di tengah ("terhadap", "dan", "dalam", "di") serta tanpa tanda titik di akhir judul.
''',
  'sma_bindo_3': '''
Bagian: Kalimat Efektif, Kata Serapan Baku, dan Koherensi Paragraf
Kalimat efektif menghindari pleonasme (pemborosan kata), menjaga kejelasan subjek-predikat, dan menggunakan kata baku sesuai KBBI:
- Baku: aktivitas (bukan aktifitas), kualitas (bukan kwalitas), teknik (bukan tehnik), analisis (bukan analisa).

Bagian: Pola Paragraf dan Konjungsi Antarkalimat
- Paragraf campuran menempatkan gagasan utama di awal lalu menegaskan kembali di akhir paragraf.
- Konjungsi antarkalimat pertentangan memakai kata "Namun," atau "Akan tetapi," sedangkan penanda akibat memakai "Oleh karena itu,".
''',

  'sma_bing_1': '''
Bagian: Analytical Exposition Text
Analytical Exposition aims to persuade readers that an idea or issue is important and worth attention.
- Generic Structure:
  1. Thesis: introduces the topic and states the writer's stance ("I strongly believe that...").
  2. Arguments: presents logical reasons supported by evidence using connectors ("Firstly", "In addition", "Furthermore").
  3. Reiteration: restates the writer's position at the end.

Bagian: Passive Voice in Academic Context
Passive Voice focuses on the action or object rather than the doer.
- Present Passive pattern: Subject + is/am/are + V3 (+ by agent). Example: "The laboratory is cleaned by the students every Friday."
- Past Passive pattern: Subject + was/were + V3.
''',
  'sma_bing_2': '''
Bagian: Three Types of Conditional Sentences (If Clauses)
1. Type 1 (Real possibility in the present or future):
   If + Simple Present (V1), Subject + will + V1.
   Example: "If you study consistently, you will pass the exam."
2. Type 2 (Unreal or imaginary condition in the present):
   If + Simple Past (V2/were), Subject + would + V1.
   Example: "If I had more time, I would join the debate club."
3. Type 3 (Unreal regret or condition in the past):
   If + Past Perfect (had + V3), Subject + would have + V3.
   Example: "If I had studied harder, I would have passed."
''',
  'sma_bing_3': '''
Bagian: Discussion Text and Concession Connectors
Discussion Text presents two contrasting viewpoints (arguments for/pro and arguments against/cons) before giving a balanced conclusion or recommendation.
- Contrast / Concession connectors: "Although", "Even though", "However", "On the other hand".
- Cause and Effect connectors: "Because of", "Due to", "Therefore", "Consequently".

Bagian: Reading Comprehension Strategy
To identify main ideas and implied meanings quickly: read the first and last sentences of each paragraph, pay attention to transition signals (however, in contrast, consequently), and distinguish facts from opinions.
''',

  'sma_informatika_1': '''
Bagian: Struktur Data Linear (Stack dan Queue)
1. Stack (Tumpukan): bekerja dengan prinsip LIFO (Last In, First Out), artinya data yang terakhir masuk ke dalam stack akan dikeluarkan pertama kali. Contoh nyata: tombol Undo pada editor teks atau tumpukan piring.
2. Queue (Antrean): bekerja dengan prinsip FIFO (First In, First Out), artinya data yang masuk pertama dilayani lebih dulu. Contoh nyata: antrean cetak dokumen pada printer.

Bagian: Struktur Data Pohon Biner (Binary Tree)
Binary Tree adalah struktur data hierarkis berbentuk simpul (node) di mana setiap simpul maksimal memiliki 2 anak: simpul kiri (left child) dan simpul kanan (right child).
''',
  'sma_informatika_2': r'''
Bagian: Algoritma Pencarian dan Kompleksitas Waktu (Big-O)
- Linear Search: memeriksa elemen satu per satu dari awal hingga akhir; bekerja pada data acak maupun terurut dengan kompleksitas waktu $O(n)$.
- Binary Search (Pencarian Biner): membagi ruang pencarian menjadi separuh pada setiap langkah dengan syarat data sudah terurut. Kompleksitas waktunya jauh lebih cepat, yaitu:
$$O(\log n)$$

Subbagian: Contoh Menghitung Langkah Maksimal Binary Search
Pada daftar terurut berisi $1.024$ data, Linear Search dapat memeriksa hingga $1.024$ langkah, sedangkan Binary Search maksimal hanya membutuhkan $\log_2(1024) = 10$ kali perbandingan karena $2^{10} = 1.024$.
''',
  'sma_informatika_3': '''
Bagian: Basis Data Relasional dan Perintah Dasar SQL
Dalam tabel basis data relasional, setiap baris dibedakan oleh kolom kunci unik yang disebut Primary Key (tidak boleh duplikat dan tidak boleh kosong/null).
Perintah SQL pokok:
1. SELECT nama, kelas FROM siswa; -> mengambil kolom tertentu dari tabel siswa.
2. INSERT INTO siswa (...) VALUES (...); -> menambahkan baris data baru.
3. UPDATE siswa SET ... WHERE ...; -> memperbarui data yang sudah ada.
4. DELETE FROM siswa WHERE ...; -> menghapus baris data tertentu.

Bagian: Jaringan Komputer dan Keamanan Protokol
Alamat numerik unik perangkat pada jaringan IP disebut IP Address, sedangkan alamat fisik kartu jaringan disebut MAC Address. Untuk menjaga kerahasiaan lalu lintas web antara browser dan server, digunakan protokol terenkripsi HTTPS.
''',
};
