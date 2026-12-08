/// Kelime Yolu - Adana bölümü
/// Ana kelimeler ve ipuçları. Bonus kelimeler, Türkçe sözlük doğrulaması
/// tamamlandıktan sonra ilgili seviyelere eklenecektir.
class OyunSeviyesi {
  final int seviye;
  final String cevap;
  final String konu;
  final String ipucu;

  const OyunSeviyesi({
    required this.seviye,
    required this.cevap,
    required this.konu,
    required this.ipucu,
  });
}

class Bolum {
  final String id;
  final String sehir;
  final String slogan;
  final List<OyunSeviyesi> seviyeler;

  const Bolum({
    required this.id,
    required this.sehir,
    required this.slogan,
    required this.seviyeler,
  });
}

const Bolum adanaBolumu = Bolum(
  id: 'adana',
  sehir: 'Adana',
  slogan: 'Çukurova’nın lezzetini ve tarihini keşfet!',
  seviyeler: [
    OyunSeviyesi(seviye: 1, cevap: 'KEBAP', konu: 'Adana mutfağı', ipucu: 'Adana ile özdeşleşmiş, közde pişirilen yöresel lezzet.'),
    OyunSeviyesi(seviye: 2, cevap: 'PAMUK', konu: 'Tarım', ipucu: 'Çukurova’da yetiştirilen, tekstilde kullanılan beyaz tarım ürünü.'),
    OyunSeviyesi(seviye: 3, cevap: 'SEYHAN', konu: 'Coğrafya', ipucu: 'Adana’dan geçen nehir ve aynı adı taşıyan ilçe.'),
    OyunSeviyesi(seviye: 4, cevap: 'CEYHAN', konu: 'Coğrafya', ipucu: 'Adana’nın doğusunda bulunan ilçe ve nehir adı.'),
    OyunSeviyesi(seviye: 5, cevap: 'ŞALGAM', konu: 'Yerel içecek', ipucu: 'Adana kebabının yanında sıkça içilen mor renkli içecek.'),
    OyunSeviyesi(seviye: 6, cevap: 'KOZAN', konu: 'İlçe ve tarih', ipucu: 'Tarihi kalesiyle tanınan Adana ilçesi.'),
    OyunSeviyesi(seviye: 7, cevap: 'ŞIRDAN', konu: 'Yerel yemek', ipucu: 'Adana sokak lezzetleri arasında bulunan yöresel yemek.'),
    OyunSeviyesi(seviye: 8, cevap: 'KARPUZ', konu: 'Tarım', ipucu: 'Çukurova’da yaz aylarında yetiştirilen büyük ve sulu meyve.'),
    OyunSeviyesi(seviye: 9, cevap: 'MİSİS', konu: 'Tarih', ipucu: 'Ceyhan Nehri kıyısındaki antik yerleşim.'),
    OyunSeviyesi(seviye: 10, cevap: 'VARDA', konu: 'Tarih ve mimari', ipucu: 'Adana’nın Karaisalı ilçesindeki ünlü tarihi demir yolu köprüsü.'),
    OyunSeviyesi(seviye: 11, cevap: 'PORTAKAL', konu: 'Tarım', ipucu: 'Çukurova’da yetişen, turunçgillerden, turuncu renkli meyve.'),
    OyunSeviyesi(seviye: 12, cevap: 'YÜREĞİR', konu: 'İlçe ve kültür', ipucu: 'Adana’nın merkez ilçelerinden biri.'),
    OyunSeviyesi(seviye: 13, cevap: 'KARATAŞ', konu: 'Coğrafya', ipucu: 'Adana’nın Akdeniz kıyısındaki ilçesi.'),
    OyunSeviyesi(seviye: 14, cevap: 'ANAVARZA', konu: 'Antik kent', ipucu: 'Kozan yakınlarında bulunan antik kent ve tarihi kalıntılar.'),
    OyunSeviyesi(seviye: 15, cevap: 'YUMURTALIK', konu: 'İlçe ve sahil', ipucu: 'Adana’nın sahili ve deniz kıyısıyla bilinen ilçesi.'),
    OyunSeviyesi(seviye: 16, cevap: 'TAŞKÖPRÜ', konu: 'Tarih ve mimari', ipucu: 'Seyhan Nehri üzerinde bulunan, Adana’nın simge tarihi köprüsü.'),
    OyunSeviyesi(seviye: 17, cevap: 'BİCİBİCİ', konu: 'Yerel tatlı', ipucu: 'Adana’da özellikle yazın tüketilen buzlu yöresel tatlı.'),
    OyunSeviyesi(seviye: 18, cevap: 'DEMİRSPOR', konu: 'Spor', ipucu: 'Adana’nın mavi-lacivert renkleriyle tanınan futbol kulübünün adı.'),
    OyunSeviyesi(seviye: 19, cevap: 'ADANASPOR', konu: 'Spor', ipucu: 'Adana’yı temsil eden turuncu-beyaz renkli futbol kulübü.'),
    OyunSeviyesi(seviye: 20, cevap: 'KARATEPE', konu: 'Tarih ve kültür', ipucu: 'Aslantaş yakınındaki, Geç Hitit döneminden kalma açık hava müzesiyle tanınan yer.'),
  ],
);
