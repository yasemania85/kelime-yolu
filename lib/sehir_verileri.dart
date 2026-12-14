class SehirBolumu {
  final String ad;
  final List<String> kelimeler;
  final List<String> ekKelimeler;
  final List<String> sorular;

  const SehirBolumu({
    required this.ad,
    required this.kelimeler,
    required this.ekKelimeler,
    required this.sorular,
  });
}

const List<SehirBolumu> sehirBolumleri = [
  SehirBolumu(
    ad: 'Türkiye Genel Kültür',
    kelimeler: [
      'OSMAN', 'FATİH', 'ANKARA', 'AĞRI', 'VAN',
      'KALP', 'GÜNEŞ', 'AKCİĞER', 'KLAVYE', 'MADALYA',
      'PAMUK', 'RÜZGAR', 'BANKA', 'TASARRUF', 'ÇİLLER',
      'BAKLAVA', 'ADANA', 'MANTI', 'KUYMAK', 'ÇAY',
    ],
    ekKelimeler: [
      'SON', 'ONA', 'NAM', 'HAT', 'FİT', 'İFA',
      'KAR', 'KAN', 'ARA', 'ANA', 'KARA', 'NAR', 'KANA',
      'ARI', 'AĞIR', 'KAP', 'KAL', 'ALP', 'GÜN', 'ŞEN',
      'KARE', 'ERK', 'ERİK', 'KİRA', 'KİR', 'ALEV', 'YEL',
      'KAY', 'YAK', 'KEL', 'KAV', 'ADAM', 'ALAY', 'YAMA',
      'MAYA', 'ADA', 'ALA', 'DAL', 'DAM', 'MAL', 'DAMA',
      'YADA', 'KUM', 'KAMU', 'KUPA', 'PUMA', 'PAK', 'ZAR',
      'GÜZ', 'GÜR', 'ARZ', 'ABA', 'KABA', 'BAK', 'TAR',
      'RAF', 'ART', 'SAT', 'TAS', 'TURA', 'TUR', 'USTA',
      'FAR', 'SUR', 'ÇİL', 'ÇİLE', 'LİRE', 'ELİ', 'ERİ',
      'BAL', 'KALA', 'LAVA', 'AKLA', 'ABLA', 'DANA',
      'MAT', 'ATI', 'ANT', 'KUMA', 'YUM',
    ],
    sorular: [
      'Osmanlı Devleti\'nin kurucusu kimdir?',
      'İstanbul\'u fetheden Osmanlı padişahı kimdir?',
      'Türkiye\'nin başkenti neresidir?',
      'Türkiye\'nin en yüksek dağı hangisidir?',
      'Türkiye\'nin en büyük gölü hangisidir?',
      'İnsan vücudunda kanı pompalayan organ nedir?',
      'Dünya\'ya ışık ve ısı veren yıldız hangisidir?',
      'İnsanların nefes almasını sağlayan organ nedir?',
      'Bilgisayarda yazı yazmak için kullanılan araç nedir?',
      'Olimpiyatlarda dereceye giren sporculara verilen ödüllerden biri nedir?',
      'Türkiye\'de tekstil üretiminde kullanılan önemli bir tarım ürünü nedir?',
      'Elektrik üretiminde kullanılan doğal enerji kaynağı nedir?',
      'Para saklamak ve finansal işlemler yapmak için kullanılan kurum nedir?',
      'İleride kullanmak için para biriktirmeye ne denir?',
      'Türkiye\'nin ilk kadın başbakanı kimdir?',
      'Gaziantep\'in meşhur fıstıklı tatlısı nedir?',
      'Adana\'nın meşhur kebabının adı nedir?',
      'Kayseri\'nin meşhur hamur işi nedir?',
      'Trabzon\'un meşhur mısır unlu yemeği nedir?',
      'Türk kültüründe misafirlere sıkça ikram edilen içecek nedir?',
    ],
  ),
  SehirBolumu(
    ad: 'Adana',
    kelimeler: [],
    ekKelimeler: [],
    sorular: [],
  ),
];
