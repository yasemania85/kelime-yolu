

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
    ad: 'Adana',
    kelimeler: [
      // Yöresel yemekler
      'KEBAP',
      'ŞALGAM',
      'ŞIRDAN',
      'BİCİBİCİ',

      // Tarih ve kültür
      'TAŞKÖPRÜ',
      'ANAVARZA',
      'MİSİS',
      'VARDA',

      // Coğrafya
      'SEYHAN',
      'CEYHAN',
      'ÇUKUROVA',
      'ALADAĞLAR',

      // Turizm ve şehir yaşamı
      'PORTAKAL',
      'KARATAŞ',  
      'YUMURTALIK',
      'KOZAN',
      'KAPIKAYA',
      'TEKİR',

      // Şehir kültürü
      'SABANCI',
      'ADANA',
     ],
   ekKelimeler: [
  'ADA',
  'ANA',
  'DANA',
],

sorular: [
  'Adana’nın közde pişirilen meşhur yöresel yemeği nedir?',
  'Adana kebabının yanında içilen mor renkli içecek nedir?',
  'Baharatlı pirinçle doldurulan yöresel sakatat yemeği nedir?',
  'Adana’da buz ve nişastayla hazırlanan serinletici tatlı nedir?',
  'Seyhan Nehri üzerindeki ünlü tarihi köprünün adı nedir?',
  'Kozan yakınlarında bulunan antik kent hangisidir?',
  'Ceyhan Nehri yakınlarındaki tarihi yerleşim hangisidir?',
  'Hacıkırı yakınındaki ünlü demir yolu köprüsü hangisidir?',
  'Adana’dan geçen büyük nehrin adı nedir?',
  'Adana’nın doğusunda bulunan, nehirle aynı adı taşıyan ilçe hangisidir?',
  'Adana’nın içinde bulunduğu verimli tarım ovası hangisidir?',
  'Adana çevresinde bulunan ünlü dağ silsilesi hangisidir?',
  'Adana’da yetiştirilen turuncu renkli turunçgil meyvesi nedir?',
  'Adana’nın Akdeniz kıyısındaki sahil ilçesi hangisidir?',
  'Adana’nın deniz turizmiyle tanınan sahil ilçesi hangisidir?',
  'Tarihi kalesiyle tanınan Adana ilçesi hangisidir?',
  'Karaisalı’da bulunan ünlü doğa ve kanyon alanı hangisidir?',
  'Pozantı çevresinde bulunan yayla yerleşiminin adı nedir?',
  'Adana’daki büyük merkez caminin adında bulunan aile soyadı nedir?',
  'Kebabıyla ünlü, Türkiye’nin güneyindeki şehir hangisidir?',
],
  
  ),
];
