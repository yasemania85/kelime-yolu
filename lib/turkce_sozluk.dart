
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
