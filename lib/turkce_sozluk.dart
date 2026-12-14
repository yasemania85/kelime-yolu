
class TurkceSozluk {
  static const Set<String> kelimeler = {
    'GALA',
'MAAŞ',
'ŞAL', 'ALA',
'AMA',
    'ADA', 'ADAM', 'ANA', 'ARI', 'ARA', 'AR', 'AN',
    'DAN', 'DANA', 'DANIŞ', 'DAR', 'DİN', 'DİŞ',
    'KAN', 'KAR', 'KARA', 'KIR', 'KIRAN',
    'KISA', 'KİRA', 'KİŞİ', 'KUL', 'KUR',
    'SAL', 'SANA', 'SAN', 'SAR', 'SIRA',
    'ŞAN', 'ŞAR', 'ŞIR', 'ŞİİR',
    'AL',  'AS', 'AT',
    'BAL', 'BAR', 'BAS', 'BİR', 'BOL',
    'CAN', 'ÇAL', 'ÇAM', 'ÇAN',
    'DAL', 'DAM', 'DİL', 'DOL',
    'EL', 'EV', 'ET',
    'GÜL', 'GÜN',
    'KAL', 'KAT', 'KOL', 'KOR',
    'MAL', 'MOR',
    'OL', 'ON', 'OT',
    'SON', 'SÜT',
    'TAŞ', 'TEL', 'TOP',
    'YOL', 'YIL',
      'BAK', 'KAP', 'KEP', 'PEK', 'PAK', 'BEKA',
  'GAM', 'ŞAM', 'MAŞA',
  'ANI', 'NAR', 'DARI', 'ŞIRA',
  'BİCİ', 'CİCİ',
  'KÖR', 'KÜR', 'PÜR', 'ÖRT',
  'AZAR', 'ARAZ', 'AVAZ', 'NAZ', 'ZAR', 'VAR',
  'MİS', 'İSİM',
  'ARDA',
  'SEN', 'YEN', 'YAN', 'HAN', 'HAY', 'HAS',
  'SAY', 'NEY', 'HEY', 'HANE', 'YAS',
  'CAY',
  'ÇOK', 'OKU', 'KURU', 'OVA', 'VUR', 'ÇOR',
  'KOVA', 'ORUÇ', 'ÇUKUR', 'ÇORAK',
  'DAĞ', 'AĞLA', 'AĞAR', 'AĞDA', 'DARA',
  'PORT', 'PARK', 'PARA', 'TOK', 'TAK', 'TAR',
  'ROTA', 'KRAL', 'ORTAK', 'AKORT', 'KAPAT', 'AKTAR',
  'ATA', 'ARKA', 'KART', 'KAŞ', 'TAKA',
  'YURT', 'TUR', 'UMUT', 'UYAR', 'YULAR',
  'KURT', 'KURAL', 'TURA', 'TAKIM', 'KIRA',
  'KOZ', 'KAZ', 'ONA', 'KON',
  'KAYA', 'KAPAK', 'KAPI', 'AYI', 'KAYIK',
  'YAKA', 'PAY', 'KAYIP',
  'TEK', 'TER', 'KİR', 'ETİK', 'ERİT', 'TERİ', 'RET',
  'BAN', 'BİNA', 'CİN', 'ABİ', 'ASİ', 'SAC', 'BANA', 'SABA',
    'NAM',
    'HAT',
    'FİT',
    'İFA',
    'KANA',
    'AĞIR',
    'ALP',
    'ŞEN',
    'KARE',
    'ERK',
    'ERİK',
    'ALEV',
    'YEL',
    'KAY',
    'YAK',
    'KEL',
    'KAV',
    'ALAY',
    'YAMA',
    'MAYA',
    'DAMA',
    'YADA',
    'KUM',
    'KAMU',
    'KUPA',
    'PUMA',
    'GÜZ',
    'GÜR',
    'ARZ',
    'ABA',
    'KABA',
    'RAF',
    'ART',
    'SAT',
    'TAS',
    'USTA',
    'FAR',
    'SUR',
    'ÇİL',
    'ÇİLE',
    'LİRE',
    'ELİ',
    'ERİ',
    'KALA',
    'LAVA',
    'AKLA',
    'ABLA',
    'MAT',
    'ATI',
    'ANT',
    'KUMA',
    'YUM',
  };

  static String duzelt(String kelime) {
    return kelime
        .toUpperCase()
        .replaceAll('İ', 'İ')
        .trim();
  }

  static bool gecerliMi(String kelime) {
    final temiz = duzelt(kelime);
    return temiz.length >= 3 && kelimeler.contains(temiz);
  }

  static bool harflerdenOlusuyorMu(
    String anaKelime,
    String yeniKelime,
  ) {
    final ana = duzelt(anaKelime).split('');
    final yeni = duzelt(yeniKelime).split('');

    if (yeni.length < 3) return false;

    for (final harf in yeni) {
      if (!ana.contains(harf)) return false;
      ana.remove(harf);
    }

    return true;
  }
}
