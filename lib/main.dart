
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'sehir_verileri.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'turkce_sozluk.dart';
import 'arkadas_modu.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://oyrhsquhfqpbcionyrnr.supabase.co',
publishableKey: 'sb_publishable_t5UOc4D7lqUAIG_wFTxUog_ybc0G8zp',
  );

  runApp(const KelimeYoluApp());
}

class KelimeYoluApp extends StatelessWidget {
  const KelimeYoluApp({super.key});

  @override
      Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kelime Yolu',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF536DFE),
        ),
        useMaterial3: true,
      ),
      home: const AnaSayfa(),
    );
  }
}


class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

 @override
  Widget build(BuildContext context) {
    return const AnaSayfa();
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _isLoading = false;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

 

Future<void> _submit() async {
  final kullaniciAdi =
      _emailController.text.trim().toLowerCase();
  final sifre = _passwordController.text;

  if (kullaniciAdi.length < 6 || sifre.length < 6) {
    setState(() {
      _message = 'Nickname ve şifre en az 6 karakter olmalıdır.';
      _isError = true;
    });
    return;
  }

  final kod = kullaniciAdi.codeUnits
      .map((c) => c.toRadixString(16).padLeft(2, '0'))
      .join('-');

  final email = 'u$kod@kelimeyolu.app';

  setState(() {
    _isLoading = true;
    _message = null;
  });

  try {
    if (_isSignUp) {
      // Nicknames are unique regardless of letter case.
      // Check existing friend-search profiles before creating the auth user.
      // Profile lookup is an optional duplicate-name check. A missing table
      // or restrictive SELECT policy must not block Supabase Auth registration.
      try {
        final existingProfiles = await Supabase.instance.client
            .from('profiles')
            .select('id')
            .ilike('display_name', kullaniciAdi)
            .limit(1);

        if (existingProfiles.isNotEmpty) {
          if (mounted) {
            setState(() {
              _message =
                  'Bu nickname zaten kullanılıyor. Lütfen farklı bir nickname seç.';
              _isError = true;
            });
          }
          return;
        }
      } catch (profileError) {
        debugPrint('Nickname kontrolü yapılamadı; kayıt devam ediyor: $profileError');
      }

      final response =
          await Supabase.instance.client.auth.signUp(
        email: email,
        password: sifre,
        data: {'username': kullaniciAdi},
      );

      if (response.session == null && mounted) {
        setState(() {
          _message =
              'Hesap oluşturma isteği alındı ancak oturum açılamadı. Nickname ile kayıt sisteminde e-posta doğrulaması kapalı olmalıdır. Supabase Auth ayarlarını kontrol edin.';
          _isError = true;
        });
        return;
      }
    } else {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: sifre,
      );
    }
    final session =
    Supabase.instance.client.auth.currentSession;

if (mounted && session != null) {
  try {
    await Supabase.instance.client.from('profiles').upsert({
      'id': session.user.id,
      'display_name': kullaniciAdi,
    }, onConflict: 'id');
  } catch (e) {
    // Profile sync is optional until the profile migration is applied.
    debugPrint('Oyuncu profili senkronize edilemedi: $e');
  }

  final prefs = await SharedPreferences.getInstance();

  await prefs.setString('oyuncuAdi', kullaniciAdi);

  if (!mounted) return;

  Navigator.of(context).pop();
}
  } on AuthException catch (e) {
  if (mounted) {
    setState(() {
      final hata = e.message.toLowerCase();

      if (_isSignUp &&
          (hata.contains('already registered') ||
           hata.contains('already exists') ||
           hata.contains('duplicate'))) {
        _message =
            'Bu kullanıcı adı zaten alınmış. Lütfen başka bir kullanıcı adı seçin.';
      } else {
        _message = _isSignUp
            ? e.message
            : 'Kullanıcı adı veya şifre hatalı.';
      }

      _isError = true;
    });
  }
  } catch (e) {
    if (mounted) {
      setState(() {
        _message = 'Kayıt/giriş hatası: $e';
        _isError = true;
      });
    }
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}



@override
Widget build(BuildContext context) {
  return Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 20),
    child: Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF26094A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFFD12E),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA9B20FF),
            blurRadius: 25,
            spreadRadius: 3,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  _isSignUp ? 'Kayıt Ol' : 'Giriş Yap',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isSignUp = false;
                        _message = null;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_isSignUp
                          ? const Color(0xFFFFD12E)
                          : const Color(0xFF42166D),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Giriş'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isSignUp = true;
                        _message = null;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isSignUp
                          ? const Color(0xFFFFD12E)
                          : const Color(0xFF42166D),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kayıt Ol'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: 'Kullanıcı Adı (Nickname)',
                prefixIcon: const Icon(
                  Icons.person,
                  color: Colors.white70,
                ),
                filled: true,
                fillColor: const Color(0xFF48177A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _passwordController,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) =>
                  _isLoading ? null : _submit(),
              decoration: InputDecoration(
                hintText: 'Şifre',
                prefixIcon: const Icon(
                  Icons.lock,
                  color: Colors.white70,
                ),
                filled: true,
                fillColor: const Color(0xFF48177A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(
                _message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _isError
                      ? Colors.redAccent
                      : Colors.greenAccent,
                ),
              ),
            ],

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD12E),
                  foregroundColor: const Color(0xFF321052),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(
                        _isSignUp ? 'KAYIT OL  ›' : 'GİRİŞ YAP  ›',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
  
}



class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  static const List<String> _profilAvatarlari = [
    '👸', '🧔', '👩‍🚀', '🧑‍🎤',
    '😎', '🐺', '🦉', '👨‍🚀',
    '🇹🇷', '🎮', '🏔️', '🗼',
  ];

  Future<void> _profilGorseliSec(BuildContext context, String mevcut) async {
    String secilen = mevcut;
    final sonuc = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, dialogSetState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 390),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3B0878), Color(0xFF18052F), Color(0xFF260744)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFFFD56A), width: 2),
              boxShadow: const [
                BoxShadow(color: Color(0xAAE83BFF), blurRadius: 24, spreadRadius: 2),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Profil Görseli Seç',
                        style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 13,
                  runSpacing: 13,
                  children: _profilAvatarlari.map((avatar) {
                    final aktif = secilen == avatar;
                    return InkWell(
                      borderRadius: BorderRadius.circular(40),
                      onTap: () => dialogSetState(() => secilen = avatar),
                      child: Container(
                        width: 62,
                        height: 62,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8D23D8), Color(0xFF32105B)],
                          ),
                          border: Border.all(
                            color: aktif ? const Color(0xFFFFD56A) : Colors.white70,
                            width: aktif ? 3 : 1.5,
                          ),
                          boxShadow: aktif
                              ? const [BoxShadow(color: Color(0xAAFFD56A), blurRadius: 12)]
                              : null,
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Center(child: Text(avatar, style: const TextStyle(fontSize: 31))),
                            if (aktif)
                              const Positioned(
                                right: -3,
                                bottom: -3,
                                child: CircleAvatar(
                                  radius: 11,
                                  backgroundColor: Color(0xFFFFD56A),
                                  child: Icon(Icons.check, color: Color(0xFF32105B), size: 15),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext, secilen),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC928),
                      foregroundColor: const Color(0xFF3B0878),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text('Seç ve Kaydet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (sonuc != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profilAvatar', sonuc);
      if (mounted) setState(() {});
    }
  }

  static const Color arkaPlan = Color(0xFF16072F);
  static const Color panel = Color(0xFF291052);
  static const Color mor = Color(0xFF8B35F5);
  static const Color sari = Color(0xFFFFC928);

  static const int _toplamBolumSayisi = 81;
  int _aktifBolumIndex = 0;
  int _tamamlananBolumSayisi = 0;
  int _anaEkranPuan = 0;

  @override
  void initState() {
    super.initState();
    _ilerlemeyiYukle();
  }

  bool _bolumOynanabilir(int index) {
    if (index < 0 || index >= sehirBolumleri.length) return false;
    final bolum = sehirBolumleri[index];
    return bolum.kelimeler.isNotEmpty &&
        bolum.kelimeler.length == bolum.sorular.length;
  }

  Future<void> _ilerlemeyiYukle() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final kayitliIndex = prefs.getInt('kelimeYolu_sehirIndex') ?? 0;
      final kayitliPuan = prefs.getInt('enYuksekPuan') ?? 0;
      final tamamlananKaydi = prefs.getInt('kelimeYolu_tamamlananBolum') ?? 0;
      final tamamlanan = tamamlananKaydi > kayitliIndex
          ? tamamlananKaydi
          : kayitliIndex;
      var hedefIndex = tamamlanan.clamp(0, _toplamBolumSayisi - 1);

      if (!_bolumOynanabilir(hedefIndex)) {
        for (var i = hedefIndex; i >= 0; i--) {
          if (_bolumOynanabilir(i)) {
            hedefIndex = i;
            break;
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _aktifBolumIndex = hedefIndex;
        _tamamlananBolumSayisi = tamamlanan;
        _anaEkranPuan = kayitliPuan;
      });

      // Ana ekranda gösterilen güncel puanı giriş yapmış profilin
      // tek liderlik kaydına aktar.
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null && kayitliPuan > 0) {
        try {
          final db = Supabase.instance.client;
          final profil = await db
              .from('profiles')
              .select('display_name')
              .eq('id', session.user.id)
              .maybeSingle();
          final ad = (profil?['display_name'] ??
                  session.user.userMetadata?['username'] ??
                  '')
              .toString()
              .trim();

          if (ad.isNotEmpty) {
            final mevcut = await db
                .from('leaderboard')
                .select('score')
                .eq('user_id', session.user.id)
                .maybeSingle();
            final sunucuPuani = (mevcut?['score'] as num?)?.toInt() ?? 0;
            final aktarilacakPuan =
                kayitliPuan > sunucuPuani ? kayitliPuan : sunucuPuani;
            if (aktarilacakPuan > 0) {
              await db.from('leaderboard').upsert({
                'user_id': session.user.id,
                'player_name': ad,
                'score': aktarilacakPuan,
              }, onConflict: 'user_id');
              debugPrint('Ana ekran puanı liderlik tablosuna aktarıldı: $ad - $aktarilacakPuan');
            }
          }
        } catch (e) {
          debugPrint('Ana ekran puanı liderlik senkron hatası: $e');
        }
      }
    } catch (e) {
      debugPrint('Ana ekran bölüm bilgisi yüklenemedi: $e');
    }
  }

  Future<void> _oyunaBasla() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OyunSayfasi()),
    );
    await _ilerlemeyiYukle();
  }

  Future<void> _bolumleriAc() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SehirlerSayfasi()),
    );
    await _ilerlemeyiYukle();
  }

  Widget _bolumKart(
    int index, {
    required bool kilitli,
    bool tamamlandi = false,
  }) {
    final bolum = index < sehirBolumleri.length
        ? sehirBolumleri[index]
        : null;
    final aktif = !kilitli && !tamamlandi;
    final baslik = 'Yeni Bölüm';
    final soruSayisi = bolum?.kelimeler.length ?? 20;
    final cerceveRengi = tamamlandi
        ? const Color(0xFF32D66B)
        : aktif
            ? sari
            : const Color(0xFF785C91);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: kilitli
              ? const [Color(0xFF241536), Color(0xFF170B27), Color(0xFF302044)]
              : tamamlandi
                  ? const [Color(0xFF12452D), Color(0xFF102C28), Color(0xFF173B2D)]
                  : const [Color(0xFF52109A), Color(0xFF30065E), Color(0xFF1C0738)],
        ),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: cerceveRengi, width: aktif ? 2.8 : 2),
        boxShadow: [
          if (aktif)
            BoxShadow(color: sari.withOpacity(0.42), blurRadius: 19, spreadRadius: 1),
          if (tamamlandi)
            const BoxShadow(color: Color(0x5532D66B), blurRadius: 15),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${index + 1}. BÖLÜM',
                  style: TextStyle(
                    color: tamamlandi
                        ? const Color(0xFF70F59A)
                        : aktif
                            ? sari
                            : Colors.white70,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  baslik,
                  style: TextStyle(
                    color: kilitli ? Colors.white60 : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tamamlandi
                      ? '$soruSayisi / $soruSayisi tamamlandı'
                      : kilitli
                          ? 'Önce ${_aktifBolumIndex + 1}. bölümü tamamla'
                          : '$soruSayisi soruluk bölüm · Oynamaya hazır',
                  style: TextStyle(
                    color: kilitli ? Colors.white54 : Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: tamamlandi
                  ? const Color(0x2232D66B)
                  : aktif
                      ? sari.withOpacity(0.16)
                      : Colors.black26,
              shape: BoxShape.circle,
              border: Border.all(color: cerceveRengi, width: 1.5),
            ),
            child: Icon(
              tamamlandi
                  ? Icons.check_rounded
                  : aktif ? Icons.play_arrow_rounded : Icons.circle_outlined,
              color: tamamlandi
                  ? const Color(0xFF70F59A)
                  : aktif
                      ? sari
                      : Colors.white70,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _altKartAc(String baslik) async {
    if (baslik == 'Skor Tablosu') {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi()));
    } else if (baslik == 'Maçlarım') {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlerSayfasi()));
    } else if (baslik == 'Turnuvalarım') {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const TurnuvalarimSayfasi()));
    } else if (baslik == 'Arkadaşlarım') {
      if (Supabase.instance.client.auth.currentSession == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Arkadaşlarını görmek için önce giriş yap.')));
        return;
      }
      await Navigator.push(context, MaterialPageRoute(builder: (_) => ArkadaslarimSayfasi()));
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: arkaPlan,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mobil = constraints.maxWidth < 700;

            return Row(
              children: [
                if (false)
                  Container(
                    width: 190,
                    color: const Color(0xFF200A43),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                       Image.asset(
  'assets/images/kelime_yolu_logo.png',
  width: 160,
  fit: BoxFit.contain,
), 
                        const SizedBox(height: 35),
                        _menu(Icons.home, 'Ana Menü'),
                        _menu(Icons.sports_esports, 'Oyuna Başla'),
   _menu(
  Icons.location_on,
  'Bölümler (Şehirler)',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SehirlerSayfasi(),
      ),
    );
  },
),
                        _menu(Icons.person, 'Profilim'),
                        _menu(Icons.emoji_events, 'Başarılarım'),
                        _menu(Icons.people, 'Arkadaşlarım'),
                        _menu(Icons.bar_chart, 'Sıralama'),
                        const Spacer(),
                        _menu(Icons.settings, 'Ayarlar'),
                        _menu(Icons.help, 'Yardım'),
                      ],
                    ),
                  ),
                Expanded(
                
                                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(mobil ? 12 : 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FutureBuilder<SharedPreferences>(
                          future: SharedPreferences.getInstance(),
                          builder: (context, snapshot) {
                            final prefs = snapshot.data;
                            final kayitliIsim = prefs?.getString('oyuncuAdi') ?? '';
                            final isim = kayitliIsim.trim().isNotEmpty
                                ? kayitliIsim.trim()
                                : 'Oyuncu';



return Container(
  width: double.infinity,
  padding: EdgeInsets.all(mobil ? 9 : 12),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF18052F), Color(0xFF5A08A8), Color(0xFF2A0753), Color(0xFF100321)],
      stops: [0, .38, .72, 1],
    ),
    borderRadius: BorderRadius.circular(28),
    border: Border.all(color: const Color(0xFFFF62E8), width: 2.2),
    boxShadow: const [
      BoxShadow(color: Color(0xAA9D18FF), blurRadius: 26, spreadRadius: 2),
      BoxShadow(color: Color(0x55FF4DDB), blurRadius: 10),
    ],  
  ),
  child: Row(
    children: [ 
Expanded(
  child: Align(
    alignment: Alignment.centerLeft,
    child: Image.asset(
      'assets/images/kelime_yolu_logo.png',
      height: mobil ? 68 : 105,
      fit: BoxFit.contain,
    ),
  ),
),
      SizedBox(width: mobil ? 8 : 12),
      Container(
        width: mobil ? 134 : 220,
        padding: EdgeInsets.symmetric(
          horizontal: mobil ? 7 : 10,
          vertical: mobil ? 7 : 10,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8D23D8), Color(0xFF3B086D), Color(0xFF21043F)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFFFD56A), width: 1.7),
          boxShadow: const [
            BoxShadow(color: Color(0x88E83BFF), blurRadius: 15, spreadRadius: 1),
          ],
        ),
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(40),
              onTap: () => _profilGorseliSec(
                context,
                prefs?.getString('profilAvatar') ?? '',
              ),
              child: CircleAvatar(
                radius: mobil ? 14 : 25,
                backgroundColor: mor,
                child: (prefs?.getString('profilAvatar') ?? '').isNotEmpty
                    ? Text(
                        prefs!.getString('profilAvatar')!,
                        style: TextStyle(fontSize: mobil ? 18 : 29),
                      )
                    : Icon(
                        Icons.person,
                        color: Colors.white,
                        size: mobil ? 17 : 30,
                      ),
              ),
            ),
            SizedBox(width: mobil ? 5 : 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Merhaba,',
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: mobil ? 9 : 14,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isim,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: mobil ? 11 : 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  
                SizedBox(height: mobil ? 1 : 5),
if (Supabase.instance.client.auth.currentSession != null)
  TextButton(
    onPressed: () async {
      await Supabase.instance.client.auth.signOut();
      final cikisPrefs = await SharedPreferences.getInstance();
      await cikisPrefs.remove('oyuncuAdi');
      if (context.mounted) setState(() {});
    },
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 18),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      alignment: Alignment.centerLeft,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.logout,
          color: Colors.white,
          size: mobil ? 14 : 18,
        ),
        SizedBox(width: mobil ? 5 : 7),
        Text(
          'Çıkış',
          style: TextStyle(
            color: Colors.white,
            fontSize: mobil ? 11 : 14,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: Colors.white,
          ),
        ),
      ],
    ),
  )
else
  TextButton(
    onPressed: () {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) => const AuthScreen(),
      );
    },
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 22),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    ),
    child: Text(
      'GİRİŞ YAP',
      style: TextStyle(
        color: Colors.amber,
        fontWeight: FontWeight.bold,
        fontSize: mobil ? 9 : 12,
      ),
    ),
  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);


                          },
                        ),
                        SizedBox(height: mobil ? 12 : 18),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(mobil ? 16 : 22),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF8D18F0), Color(0xFF4C0B9B), Color(0xFF250548)],
                            ),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: const Color(0xFFFF62E8), width: 2),
                            boxShadow: const [
                              BoxShadow(color: Color(0x885D00D8), blurRadius: 22, spreadRadius: 1),
                              BoxShadow(color: Color(0x44FF36D2), blurRadius: 9),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                '🔠 KELİME YOLU',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: mobil ? 22 : 27,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Harfleri keşfet, kelimelerin gücünü göster!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: mobil ? 12 : 18),
                        Container(
                          padding: EdgeInsets.all(mobil ? 14 : 18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF39106F), Color(0xFF21083F), Color(0xFF3B0878)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFFB22BFF), width: 1.6),
                            boxShadow: const [
                              BoxShadow(color: Color(0x995D00D8), blurRadius: 24, spreadRadius: 1),
                              BoxShadow(color: Color(0x33FF42E8), blurRadius: 8),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'OYUN BÖLÜMLERİ',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: mobil ? 16 : 18,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: mobil ? 10 : 13,
                                      vertical: mobil ? 6 : 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3B145F),
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: const Color(0xFFFFC928),
                                        width: 1.3,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          color: Color(0xFFFFC928),
                                          size: 19,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$_anaEkranPuan',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: mobil ? 13 : 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _bolumKart(
                                _aktifBolumIndex,
                                kilitli: !_bolumOynanabilir(_aktifBolumIndex),
                                tamamlandi: _aktifBolumIndex < _tamamlananBolumSayisi,
                              ),
                              if (_aktifBolumIndex + 1 < _toplamBolumSayisi) ...[
                                const SizedBox(height: 10),
                                _bolumKart(
                                  _aktifBolumIndex + 1,
                                  kilitli: true,
                                ),
                              ],
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _bolumleriAc,
                                  icon: const Icon(Icons.view_list_rounded),
                                  label: const Text('BÖLÜMLERİ GÖR'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: sari,
                                    side: const BorderSide(color: sari),
                                  ),
                                ),
                              ),

                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final darEkran = constraints.maxWidth < 650;

                                  Widget oyunButonu({
                                    required String baslik,
                                    required String altBaslik,
                                    required IconData ikon,
                                    required Color renk,
                                    required Color yaziRengi,
                                    required VoidCallback onPressed,
                                  }) {
                                    final parlak = renk == sari
                                        ? const Color(0xFFFFE45C)
                                        : renk == const Color(0xFFD90083)
                                            ? const Color(0xFFFF4FC6)
                                            : const Color(0xFFD75CFF);
                                    return Container(
                                      height: mobil ? 96 : 112,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            renk,
                                            Color.lerp(renk, Colors.black, .22)!,
                                            Color.lerp(renk, Colors.black, .42)!,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(25),
                                        border: Border.all(color: parlak, width: 2),
                                        boxShadow: [
                                          BoxShadow(color: parlak.withOpacity(.48), blurRadius: 17, spreadRadius: 1),
                                          BoxShadow(color: renk.withOpacity(.30), blurRadius: 7),
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          foregroundColor: yaziRengi,
                                          shadowColor: Colors.transparent,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
                                        ),
                                        onPressed: onPressed,
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(ikon, size: mobil ? 32 : 38,
                                              shadows: [Shadow(color: parlak, blurRadius: 12)]),
                                            const SizedBox(height: 5),
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(baslik, textAlign: TextAlign.center,
                                                style: TextStyle(fontSize: mobil ? 14 : 17, fontWeight: FontWeight.w900)),
                                            ),
                                            const SizedBox(height: 3),
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(altBaslik, textAlign: TextAlign.center,
                                                style: TextStyle(fontSize: mobil ? 10 : 12, fontWeight: FontWeight.w700)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }

                                  final butonlar = [
                                    oyunButonu(
                                      baslik: 'OYUNA BAŞLA',
                                      altBaslik: 'Tek kişilik oyun',
                                      ikon: Icons.play_arrow,
                                      renk: sari,
                                      yaziRengi: Colors.black,
                                      onPressed: _oyunaBasla,
                                    ),
                                    oyunButonu(
                                      baslik: 'ARKADAŞINLA OYNA',
                                      altBaslik: 'Arkadaşınla karşılıklı oyna',
                                      ikon: Icons.people,
                                      renk: const Color(0xFFD90083),
                                      yaziRengi: Colors.white,
                                      onPressed: () async {
                                        final session = Supabase.instance.client.auth.currentSession;
                                        if (session == null) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Arkadaşınla oynamak için önce kayıt ol veya giriş yap.')),
                                          );
                                          return;
                                        }
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => const ArkadasModuSayfasi()),
                                        );
                                      },
                                    ),
                                    oyunButonu(
                                      baslik: 'TURNUVA',
                                      altBaslik: 'Turnuvalara katıl',
                                      ikon: Icons.emoji_events,
                                      renk: const Color(0xFF7900D8),
                                      yaziRengi: Colors.white,
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => const TurnuvalarimSayfasi()),
                                        );
                                      },
                                    ),
                                  ];

                                  if (darEkran) {
                                    return Column(
                                      children: [
                                        for (var i = 0; i < butonlar.length; i++) ...[
                                          if (i > 0) const SizedBox(height: 10),
                                          SizedBox(
                                            width: double.infinity,
                                            child: butonlar[i],
                                          ),
                                        ],
                                      ],
                                    );
                                  }

                                  return Row(
                                    children: [
                                      for (var i = 0; i < butonlar.length; i++) ...[
                                        if (i > 0) const SizedBox(width: 12),
                                        Expanded(child: butonlar[i]),
                                      ],
                                    ],
                                  );
                                },
                              ),

                        SizedBox(height: mobil ? 12 : 16),
                        LayoutBuilder(
                          builder: (context, menuConstraints) {
                            final ratio = menuConstraints.maxWidth / 819;
                            final imageHeight = menuConstraints.maxWidth / (736 / 187);
                            final menuWidth = menuConstraints.maxWidth;
                            final menuHeight = menuWidth / (1254 / 200);
                            return Center(
                              child: SizedBox(
                                width: menuWidth,
                                height: menuHeight,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    SvgPicture.asset('assets/images/alt_menu_kartlari.svg', fit: BoxFit.contain),
                                    Row(children: [
                                      for (final item in const ['Skor Tablosu', 'Maçlarım', 'Turnuvalarım', 'Arkadaşlarım'])
                                        Expanded(child: InkWell(
                                          onTap: () => _altKartAc(item),
                                          child: const SizedBox.expand(),
                                        )),
                                    ]),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

 
static Widget _menu(
  IconData icon,
  String yazi, {
  VoidCallback? onTap,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 19),
    child: InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              yazi,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    ),
  );
}


  static Widget _kart(
    IconData icon,
    String yazi,
    Color renk,
    VoidCallback onTap,
  ) {
    final IconData buyukIkon = yazi == 'Maçlarım'
        ? Icons.sports_mma_rounded
        : yazi == 'Turnuvalarım'
            ? Icons.emoji_events_rounded
            : yazi == 'Arkadaşlarım'
                ? Icons.groups_rounded
                : Icons.bar_chart_rounded;
    final Color parlak = yazi == 'Skor Tablosu'
        ? const Color(0xFF22D9FF)
        : yazi == 'Maçlarım'
            ? const Color(0xFFFF4CBA)
            : yazi == 'Turnuvalarım'
                ? const Color(0xFF43FF9A)
                : const Color(0xFFDA54FF);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [renk.withOpacity(.98), renk.withOpacity(.72), const Color(0xFF16052D)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: parlak, width: 2),
          boxShadow: [
            BoxShadow(color: parlak.withOpacity(.48), blurRadius: 15, spreadRadius: 1),
            BoxShadow(color: renk.withOpacity(.35), blurRadius: 5, spreadRadius: -1),
          ],
        ),
        child: Stack(
          children: [
            Positioned(right: 8, top: 5, child: Icon(Icons.auto_awesome, color: Colors.white.withOpacity(.20), size: 17)),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(buyukIkon, color: Colors.white, size: 42, shadows: [Shadow(color: parlak, blurRadius: 13)]),
                    const SizedBox(height: 7),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(yazi, textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900,
                          shadows: [Shadow(color: Colors.black87, blurRadius: 5)])),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class LiderlerSayfasi extends StatefulWidget {
  const LiderlerSayfasi({super.key});
  @override
  State<LiderlerSayfasi> createState() => _LiderlerSayfasiState();
}

class _LiderlerSayfasiState extends State<LiderlerSayfasi> {
  final db = Supabase.instance.client;
  late Future<List<Map<String,dynamic>>> matches;
  String? get uid => db.auth.currentUser?.id;

  @override
  void initState() { super.initState(); matches = loadMatches(); }

  Future<List<Map<String,dynamic>>> loadMatches() async {
    final me = uid;
    if (me == null) return [];
    final mine = await db.from('friend_match_players')
      .select('match_id').eq('user_id', me);
    final ids = mine.map((e) => e['match_id'].toString()).toSet().toList();
    if (ids.isEmpty) return [];
    final matchRows = await db.from('friend_matches')
      .select('id,section_index,status,current_round,total_rounds,created_at,finished_at')
      .inFilter('id', ids).order('created_at', ascending: false).limit(100);
    final playerRows = await db.from('friend_match_players')
      .select('match_id,user_id,score,profiles(display_name)')
      .inFilter('match_id', ids);
    final playersByMatch = <String,List<Map<String,dynamic>>>{};
    for (final row in playerRows) {
      final p = Map<String,dynamic>.from(row);
      (playersByMatch[p['match_id'].toString()] ??= []).add(p);
    }
    return matchRows.map((row) {
      final m = Map<String,dynamic>.from(row);
      m['players'] = playersByMatch[m['id'].toString()] ?? [];
      return m;
    }).toList();
  }

  Future<void> refresh() async {
    final next = loadMatches();
    setState(() => matches = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFD45A);
    const neon = Color(0xFFE34CFF);
    const bg = Color(0xFF130522);
    const panel = Color(0xFF291044);
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFF32145B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('MAÇLARIM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        actions: [IconButton(tooltip: 'Yenile', onPressed: refresh, icon: const Icon(Icons.refresh_rounded))],
      ),
      body: FutureBuilder<List<Map<String,dynamic>>>(
        future: matches,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: gold));
          }
          if (snapshot.hasError) {
            return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
              mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.cloud_off_rounded, color: neon, size: 46),
                const SizedBox(height: 12),
                const Text('Maç bilgileri şu anda yüklenemiyor.', textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
                const SizedBox(height: 8),
                Text(snapshot.error.toString(), textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 11)),
                const SizedBox(height: 14),
                OutlinedButton.icon(onPressed: refresh, icon: const Icon(Icons.refresh),
                  label: const Text('Tekrar dene'), style: OutlinedButton.styleFrom(foregroundColor: gold, side: const BorderSide(color: gold))),
              ],
            )));
          }
          final rows = snapshot.data ?? [];
          final completed = rows.where((m) => m['status'] == 'completed').length;
          final active = rows.where((m) => m['status'] == 'active').length;
          final pending = rows.where((m) => m['status'] == 'pending').length;
          return RefreshIndicator(
            color: gold, onRefresh: refresh,
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 18, 16, 28), children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF512078), Color(0xFF25103F)]),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: neon.withValues(alpha: .75)),
                  boxShadow: [BoxShadow(color: neon.withValues(alpha: .16), blurRadius: 18)],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('MAÇ ÖZETİ', style: TextStyle(color: gold, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  const SizedBox(height: 13),
                  Row(children: [
                    _macOzetKutusu('Toplam', '${rows.length}', Icons.sports_esports_rounded),
                    _macOzetKutusu('Tamamlandı', '$completed', Icons.flag_rounded),
                    _macOzetKutusu('Devam ediyor', '${active + pending}', Icons.hourglass_top_rounded),
                  ]),
                ]),
              ),
              const SizedBox(height: 20),
              const Text('MAÇ GEÇMİŞİ', style: TextStyle(color: gold, fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 1)),
              const SizedBox(height: 10),
              if (rows.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
                  decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: neon.withValues(alpha: .5))),
                  child: const Column(children: [
                    Icon(Icons.sports_esports_outlined, color: neon, size: 48),
                    SizedBox(height: 12),
                    Text('Henüz maç geçmişin yok', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                    SizedBox(height: 7),
                    Text('Arkadaşlarınla oynadığın maçlar ve skorların burada listelenecek.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, height: 1.4)),
                  ]),
                )
              else
                ...rows.map((m) => _macGecmisKarti(m, uid ?? '', gold, neon, panel)),
            ]),
          );
        },
      ),
    );
  }

  Widget _macOzetKutusu(String label, String value, IconData icon) {
    return Expanded(child: Column(children: [
      Icon(icon, color: const Color(0xFFFFD45A), size: 21),
      const SizedBox(height: 5),
      Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 10)),
    ]));
  }

  Widget _macGecmisKarti(Map<String,dynamic> match, String me, Color gold, Color neon, Color panel) {
    final players = (match['players'] as List? ?? []).cast<Map<String,dynamic>>();
    final mine = players.where((p) => p['user_id'].toString() == me).firstOrNull;
    final opponent = players.where((p) => p['user_id'].toString() != me).firstOrNull;
    final myScore = (mine?['score'] as num?)?.toInt() ?? 0;
    final theirScore = (opponent?['score'] as num?)?.toInt() ?? 0;
    final opponentName = (opponent?['profiles'] as Map?)?['display_name']?.toString() ?? 'Rakip oyuncu';
    final status = match['status']?.toString() ?? '';
    final done = status == 'completed';
    final active = status == 'active';
    final won = done && myScore > theirScore;
    final draw = done && myScore == theirScore;
    final stateText = done ? (draw ? 'BERABERE' : won ? 'KAZANDIN' : 'KAYBETTİN') : active ? 'DEVAM EDİYOR' : status == 'pending' ? 'DAVET BEKLİYOR' : 'İPTAL';
    final stateColor = done ? (draw ? gold : won ? Colors.greenAccent : Colors.redAccent) : active ? Colors.cyanAccent : gold;
    final date = DateTime.tryParse(match['finished_at']?.toString() ?? match['created_at']?.toString() ?? '')?.toLocal();
    final dateText = date == null ? '' : '${date.day.toString().padLeft(2,'0')}.${date.month.toString().padLeft(2,'0')}.${date.year} • ${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF351450), Color(0xFF211034)]),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: neon.withValues(alpha: .55)),
        boxShadow: [BoxShadow(color: neon.withValues(alpha: .08), blurRadius: 10)],
      ),
      child: Column(children: [
        Row(children: [
          Icon(Icons.person_pin_circle_rounded, color: gold, size: 23),
          const SizedBox(width: 8),
          Expanded(child: Text(opponentName, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(color: stateColor.withValues(alpha: .12), borderRadius: BorderRadius.circular(20),
              border: Border.all(color: stateColor.withValues(alpha: .7))),
            child: Text(stateText, style: TextStyle(color: stateColor, fontSize: 9, fontWeight: FontWeight.w900))),
        ]),
        const SizedBox(height: 13),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _macSkor(myScore, 'SEN', gold),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 22), child: Text(':', style: TextStyle(color: Colors.white54, fontSize: 24, fontWeight: FontWeight.w900))),
          _macSkor(theirScore, 'RAKİP', Colors.white),
        ]),
        const SizedBox(height: 9),
        Row(children: [
          const Icon(Icons.format_list_numbered_rounded, color: Colors.white54, size: 14),
          const SizedBox(width: 5),
          Text('Bölüm ${(match['section_index'] as num? ?? 0).toInt() + 1}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
          const Spacer(),
          Text(dateText, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ]),
      ]),
    );
  }

  Widget _macSkor(int score, String label, Color color) => Column(children: [
    Text('$score', style: TextStyle(color: color, fontSize: 29, fontWeight: FontWeight.w900)),
    Text(label, style: const TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1)),
  ]);
}

class TurnuvalarimSayfasi extends StatefulWidget {
  const TurnuvalarimSayfasi({super.key});

  @override
  State<TurnuvalarimSayfasi> createState() => _TurnuvalarimSayfasiState();
}

class _TurnuvalarimSayfasiState extends State<TurnuvalarimSayfasi> {
  Map<String, dynamic> _turnuva = {};
  bool _yukleniyor = true;
  bool _katiliyor = false;
  String? _hata;

  @override
  void initState() {
    super.initState();
    _turnuvayiYukle();
  }

  Future<void> _turnuvayiYukle() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
        if (mounted) setState(() { _yukleniyor = false; _hata = 'Katılmak için önce giriş yapmalısın.'; });
        return;
      }
      final sonuc = await Supabase.instance.client.rpc(
        'tournament_overview',
        params: {'p_local_balance': 0},
      );
      final prefs = await SharedPreferences.getInstance();
      final veri = Map<String, dynamic>.from(sonuc as Map);
      if (!mounted) return;
      setState(() {
        _turnuva = veri;
        _yukleniyor = false;
        _hata = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _yukleniyor = false; _hata = 'Turnuva bilgileri alınamadı. Supabase turnuva SQL kurulumu gerekli.'; });
      debugPrint('Turnuva yükleme hatası: $e');
    }
  }

  Future<void> _turnuvayaKatil() async {
    if (_katiliyor) return;
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      setState(() => _hata = 'Turnuvaya katılmak için giriş yapmalısın.');
      return;
    }
    setState(() { _katiliyor = true; _hata = null; });
    try {
      final prefs = await SharedPreferences.getInstance();
      final yerelYildiz = prefs.getInt('kelimeYolu_yildiz') ?? 0;
      final sonuc = await Supabase.instance.client.rpc(
        'join_tournament',
        params: {'p_local_balance': yerelYildiz},
      );
      final veri = Map<String, dynamic>.from(sonuc as Map);
      final kalan = (veri['balance'] as num?)?.toInt() ?? 0;
      await prefs.setInt('kelimeYolu_yildiz', kalan);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Turnuva grubuna katıldın! 25 yıldız ödül havuzuna eklendi.')),
      );
      await _turnuvayiYukle();
    } catch (e) {
      if (mounted) setState(() => _hata = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _katiliyor = false);
    }
  }

  static const Color _gold = Color(0xFFFFC928);
  static const Color _pink = Color(0xFFFF45E8);
  static const Color _panelBg = Color(0xFF2B0750);

  Widget _panel({required Widget child, EdgeInsets padding = const EdgeInsets.all(16)}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B0878), Color(0xFF1A0434), Color(0xFF2C0753)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _gold, width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x665D00D8), blurRadius: 14, spreadRadius: 1)],
      ),
      child: child,
    );
  }

  Widget _roundPill(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: _panelBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _pink, width: 1.2),
      ),
      child: Column(
        children: [
          Text(title, textAlign: TextAlign.center,
              style: const TextStyle(color: _gold, fontWeight: FontWeight.w900, fontSize: 13)),
          Text(subtitle, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _matchChip() {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF4B117B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _pink, width: 1),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person, color: Colors.white, size: 18),
          SizedBox(width: 5),
          Text('VS', style: TextStyle(color: _gold, fontWeight: FontWeight.w900, fontSize: 11)),
          SizedBox(width: 5),
          Icon(Icons.person, color: Colors.white, size: 18),
        ],
      ),
    );
  }

  Widget _bracket(BuildContext context) {
    final dar = MediaQuery.of(context).size.width < 700;
    final rounds = [
      _roundPill('Son 16', '1. Tur'),
      _roundPill('Çeyrek Final', '8 Kişi'),
      _roundPill('Yarı Final', '4 Kişi'),
      _roundPill('Final', '2 Kişi'),
    ];
    return _panel(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 14),
      child: Column(
        children: [
          const Text('TURNUVA SİSTEMİ',
              style: TextStyle(color: _gold, fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 15),
          if (dar)
            Column(
              children: [
                for (int i = 0; i < rounds.length; i++) ...[
                  Row(
                    children: [
                      Expanded(child: rounds[i]),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            _matchChip(),
                            _matchChip(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (i < rounds.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 5),
                      child: Icon(Icons.arrow_downward, color: _gold),
                    ),
                ],
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (int i = 0; i < rounds.length; i++) ...[
                  Expanded(
                    child: Column(
                      children: [
                        rounds[i],
                        const SizedBox(height: 10),
                        if (i == 0) ...[_matchChip(), _matchChip(), _matchChip()]
                        else if (i == 1 || i == 2) ...[_matchChip(), _matchChip()]
                        else const Icon(Icons.emoji_events, color: _gold, size: 52),
                      ],
                    ),
                  ),
                  if (i < rounds.length - 1)
                    const Icon(Icons.arrow_forward_rounded, color: _gold, size: 22),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _rule(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _gold, size: 21),
        const SizedBox(width: 9),
        Expanded(child: Text(text, style: const TextStyle(color: Colors.white, height: 1.25))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF16072F),
      appBar: AppBar(
        title: const Text('TURNUVA'),
        backgroundColor: const Color(0xFF291052),
        foregroundColor: Colors.white,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final dar = constraints.maxWidth < 760;
          final trophy = _panel(
            padding: const EdgeInsets.all(18),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.emoji_events_rounded, color: _gold, size: 92),
                SizedBox(height: 5),
                Text('TURNUVA', style: TextStyle(color: _gold, fontSize: 25, fontWeight: FontWeight.w900)),
                Text('ELEME HEYECANI', style: TextStyle(color: Colors.white70, letterSpacing: 2)),
              ],
            ),
          );
          final prize = _panel(
            child: Column(
              children: [
                const Text('ÖDÜL HAVUZU', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                SizedBox(height: 8),
                Icon(Icons.stars_rounded, color: _gold, size: 38),
                Text('${_turnuva['prize_pool'] ?? 0} yıldız birikti',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
                Text('Kazananın olacak',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          );
          final rules = _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TURNUVA KURALLARI',
                    style: TextStyle(color: _gold, fontWeight: FontWeight.w900, fontSize: 18)),
                const SizedBox(height: 14),
                _rule(Icons.star_rounded, 'Katılım bedeli: 25 yıldız.'),
                _rule(Icons.groups_rounded, 'Oyuncular en fazla 16 kişilik gruplarda eşleşir.'),
                _rule(Icons.looks_one_rounded, 'Her oyuncu aynı turnuvaya yalnızca 1 kez katılabilir.'),
                _rule(Icons.account_tree_rounded, 'Eleme usulünde kazananlar bir üst tura yükselir.'),
                _rule(Icons.flag_rounded, 'Kazananlar çeyrek final, yarı final ve büyük finale kadar ilerler.'),
                _rule(Icons.emoji_events_rounded, 'Turnuva şampiyonu ödül havuzundaki tüm yıldızları alır.'),
                _rule(Icons.refresh_rounded, 'Yeni turnuva açıldığında yeniden 25 yıldızla katılabilirsin.'),
              ],
            ),
          );
          final participants = _panel(
            child: Column(
              children: [
                const Icon(Icons.groups_rounded, color: Colors.white, size: 34),
                SizedBox(height: 5),
                Text('KATILIMCILAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text('${_turnuva['participants'] ?? 0} / 16', style: const TextStyle(color: _gold, fontSize: 24, fontWeight: FontWeight.w900)),
                SizedBox(height: 8),
                LinearProgressIndicator(value: (((_turnuva['participants'] as num?)?.toDouble() ?? 0) / 16).clamp(0.0, 1.0), minHeight: 9, backgroundColor: Color(0xFF6B438A), color: _gold),
              ],
            ),
          );
          final startInfo = _panel(
            child: const Row(
              children: [
                Icon(Icons.schedule_rounded, color: _gold, size: 30),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Turnuva açıldığında belirlenen başvuru süresi boyunca 25 yıldızla kayıt olabilirsin. Süre bitince başvurular kapanır; kayıtlı oyuncular çevrim içi olarak sırayla eşleşir ve eleme maçlarını oynar. Kazananlar bir üst tura çıkar ve büyük finale kadar devam eder.',
                      style: TextStyle(color: Colors.white, height: 1.25)),
                ),
              ],
            ),
          );
          final join = _panel(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const Icon(Icons.stars_rounded, color: _gold, size: 28),
                const SizedBox(height: 5),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _yukleniyor || _katiliyor || _turnuva['active'] != true ||
                            _turnuva['joined'] == true || _turnuva['status'] != 'registration'
                        ? null : _turnuvayaKatil,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: const Color(0xFF32105B),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      _yukleniyor ? 'KONTROL EDİLİYOR...' :
                      _katiliyor ? 'KAYIT YAPILIYOR...' :
                      _turnuva['joined'] == true ? 'KATILIMIN TAMAMLANDI' :
                      _turnuva['status'] == 'registration_closed' ? 'BAŞVURU SÜRESİ BİTTİ' :
                      '25 YILDIZLA KATIL',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _hata ?? (_turnuva['joined'] == true ? 'Bu turnuvaya kaydın alındı.' : 'Katılım bedeli: 25 yıldız'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _hata == null ? Colors.white70 : Colors.orangeAccent, fontSize: 11),
                ),
              ],
            ),
          );

          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              if (dar) ...[
                trophy,
                const SizedBox(height: 12),
                _bracket(context),
                const SizedBox(height: 12),
                rules,
                const SizedBox(height: 12),
                participants,
                const SizedBox(height: 10),
                prize,
                const SizedBox(height: 10),
                startInfo,
                const SizedBox(height: 10),
                join,
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 250, child: trophy),
                    const SizedBox(width: 14),
                    Expanded(child: _bracket(context)),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: rules),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 260,
                      child: Column(
                        children: [
                          participants,
                          const SizedBox(height: 10),
                          prize,
                          const SizedBox(height: 10),
                          startInfo,
                          const SizedBox(height: 10),
                          join,
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TurnuvaBilgiSatiri extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TurnuvaBilgiSatiri({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: const Color(0xFFFFC928), size: 21),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(color: Colors.white))),
    ],
  );
}

class LiderlikTablosuSayfasi extends StatelessWidget {
  const LiderlikTablosuSayfasi({super.key});

  Future<List<Map<String, dynamic>>> _oyunculariGetir() async {
    final db = Supabase.instance.client;

    // Eski skor kayıtlarında user_id boş olabilir. Bu kayıtları nickname
    // üzerinden kayıtlı profille eşleştir; yeni kayıtları user_id ile eşleştir.
    final skorlar = await db
        .from('leaderboard')
        .select('user_id, player_name, score')
        .gt('score', 0)
        .order('score', ascending: false);

    final profiller = await db
        .from('profiles')
        .select('id, display_name');

    final adlar = <String, String>{};
    final profilIdleriAdla = <String, String>{};
    for (final profil in profiller) {
      final id = profil['id'].toString();
      final ad = (profil['display_name'] ?? '').toString().trim();
      if (ad.isEmpty) continue;
      adlar[id] = ad;
      profilIdleriAdla[ad.toLowerCase()] = id;
    }

    final gorunenler = <String, Map<String, dynamic>>{};
    for (final skor in skorlar) {
      final hamUid = skor['user_id']?.toString();
      final eskiAd = (skor['player_name'] ?? '').toString().trim();

      // user_id olmayan eski satırları yalnızca kayıtlı bir profile
      // nickname eşleşmesi varsa dahil et; misafir skorları eklenmez.
      final uid = (hamUid != null && hamUid.isNotEmpty)
          ? hamUid
          : profilIdleriAdla[eskiAd.toLowerCase()];
      if (uid == null) continue;

      // Yeni satırlarda profil adı esas alınır; profil görünmüyorsa
      // user_id'li kayıt için leaderboard nickname'i yedek olarak kullanılır.
      final ad = (adlar[uid] ?? eskiAd).trim();
      if (ad.isEmpty) continue;

      // Aynı hesaba ait birden fazla eski/yeni satır varsa en yüksek puanı al.
      final onceki = gorunenler[uid];
      final puan = (skor['score'] as num?)?.toInt() ?? 0;
      final oncekiPuan = (onceki?['score'] as num?)?.toInt() ?? -1;
      if (onceki == null || puan > oncekiPuan) {
        gorunenler[uid] = {
          'user_id': uid,
          'player_name': ad,
          'score': puan,
        };
      }
    }

    final sonuc = gorunenler.values.toList()
      ..sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    return sonuc; // 0 puan üzerindeki tüm kayıtlı oyuncuları göster.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liderlik Tablosu')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _oyunculariGetir(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          }
          final oyuncular = snapshot.data ?? [];
          if (oyuncular.isEmpty) {
            return const Center(
              child: Text('Henüz puan kaydı bulunmuyor.'),
            );
          }
          return ListView.builder(
            itemCount: oyuncular.length,
            itemBuilder: (context, index) {
              final oyuncu = oyuncular[index];
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(oyuncu['player_name'].toString()),
                trailing: Text('${oyuncu['score']} puan'),
              );
            },
          );
        },
      ),
    );
  }
}

class OyunSayfasi extends StatefulWidget {
  const OyunSayfasi({super.key});

  @override
  State<OyunSayfasi> createState() => _OyunSayfasiState();
}

class _OyunSayfasiState extends State<OyunSayfasi> {
  int seviye = 0;
   int sehirIndex = 0;

  List<String> get kelimeler =>
      sehirBolumleri[sehirIndex].kelimeler;
int puan = 0;


int enYuksekPuan = 0;
String enYuksekPuanSahibi = '';
String oyuncuAdi = '';
List<String> harfler = [];
int yildiz = 0;
Set<String> bulunanEkKelimeler = {};

  List<int> secilenler = [];
  bool dogruCevap = false;
  bool oyunBitti = false;
  String mesaj = '';

  bool _bolumOynanabilir(int index) {
    if (index < 0 || index >= sehirBolumleri.length) return false;
    final bolum = sehirBolumleri[index];
    return bolum.kelimeler.isNotEmpty &&
        bolum.sorular.length == bolum.kelimeler.length;
  }

  int? _sonrakiOynanabilirBolum(int mevcutIndex) {
    for (int i = mevcutIndex + 1; i < sehirBolumleri.length; i++) {
      if (_bolumOynanabilir(i)) return i;
    }
    return null;
  }

  int get _sonOynanabilirBolumIndex {
    for (int i = sehirBolumleri.length - 1; i >= 0; i--) {
      if (_bolumOynanabilir(i)) return i;
    }
    return 0;
  }

  String get cevap => kelimeler[seviye];

String get soru => sehirBolumleri[sehirIndex].sorular[seviye];
 
@override
void initState() {
  super.initState();
  yeniSeviye();
  enYuksekPuaniYukle();
  ilerlemeyiYukle();
}

  Future<void> enYuksekPuaniYukle() async {
  final prefs = await SharedPreferences.getInstance();

  final kayitliEnYuksek = prefs.getInt('enYuksekPuan') ?? 0;
  final kayitliPuan = prefs.getInt('puan') ?? 0;
  final bolumPuani = prefs.getInt('kelimeYolu_puan') ?? 0;
  final guncelToplam = [kayitliEnYuksek, kayitliPuan, bolumPuani]
      .reduce((a, b) => a > b ? a : b);

  setState(() {
    enYuksekPuan = guncelToplam;
    puan = kayitliPuan;
    enYuksekPuanSahibi =
        prefs.getString('enYuksekPuanSahibi') ?? '';
    oyuncuAdi = prefs.getString('oyuncuAdi') ?? '';
  });

  // Kayıtlı cihaz skorunu oturum açmış oyuncunun çevrimiçi skoruna da aktar.
  if (Supabase.instance.client.auth.currentSession != null &&
      guncelToplam > 0) {
    await prefs.setInt('enYuksekPuan', guncelToplam);
    await liderlikTablosunaKaydet();
  }
}

Future<void> ilerlemeyiYukle() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    final kayitliSehir = prefs.getInt('kelimeYolu_sehirIndex') ?? 0;
    final tamamlananKaydi = prefs.getInt('kelimeYolu_tamamlananBolum') ?? 0;
    final tamamlanan = tamamlananKaydi > kayitliSehir
        ? tamamlananKaydi
        : kayitliSehir;

    // Oyun tamamlandıysa ancak yeni bölüm içeriği eklendiyse devam etmeye izin ver.
    final tamamlandi = prefs.getBool('kelimeYolu_oyunTamamlandi') ?? false;
    if (tamamlandi && !_bolumOynanabilir(tamamlanan)) {
      if (!mounted) return;
      setState(() {
        oyunBitti = true;
      });
      return;
    }
    if (tamamlandi && _bolumOynanabilir(tamamlanan)) {
      await prefs.setBool('kelimeYolu_oyunTamamlandi', false);
    }

    final kayitliSeviye = prefs.getInt('kelimeYolu_seviye') ?? 0;
    final kayitliPuan = prefs.getInt('kelimeYolu_puan') ?? 0;
    final kayitliYildiz = prefs.getInt('kelimeYolu_yildiz') ?? 0;

    var guvenliSehir = tamamlanan.clamp(0, sehirBolumleri.length - 1);
    if (!_bolumOynanabilir(guvenliSehir)) {
      for (var i = guvenliSehir; i >= 0; i--) {
        if (_bolumOynanabilir(i)) {
          guvenliSehir = i;
          break;
        }
      }
    }
    final sonSeviye = sehirBolumleri[guvenliSehir].kelimeler.length - 1;
    final guvenliSeviye = guvenliSehir == kayitliSehir
        ? kayitliSeviye.clamp(0, sonSeviye)
        : 0;

    if (!mounted) return;
    setState(() {
      sehirIndex = guvenliSehir;
      seviye = guvenliSeviye;
      puan = kayitliPuan;
      yildiz = kayitliYildiz;
      oyunBitti = false;
      yeniSeviye();
    });

    // Bulut kaydı yalnızca geçerli oturum ve oynanabilir bölüm varsa uygulanır.
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) return;

      final kayit = await Supabase.instance.client
          .from('adana_progress')
          .select('completed_level, completed_city')
          .eq('user_id', session.user.id)
          .maybeSingle();

      if (kayit == null || !mounted) return;

      final rawSehir = kayit['completed_city'];
      final rawSeviye = kayit['completed_level'];
      final sunucuSehir = rawSehir is num ? rawSehir.toInt() : 0;
      if (!_bolumOynanabilir(sunucuSehir)) return;

      final sunucuSonSeviye =
          sehirBolumleri[sunucuSehir].kelimeler.length - 1;
      final sunucuSeviye = (rawSeviye is num ? rawSeviye.toInt() : 0)
          .clamp(0, sunucuSonSeviye);

      setState(() {
        sehirIndex = sunucuSehir;
        seviye = sunucuSeviye;
        yeniSeviye();
      });
    } catch (e) {
      debugPrint('Bulut ilerlemesi alınamadı; yerel kayıt kullanılacak: $e');
    }
  } catch (e) {
    debugPrint('Yerel ilerleme yükleme hatası: $e');
  }
}



  



  void yeniSeviye() {
    harfler = cevap.split('')..shuffle();
    secilenler = [];
    bulunanEkKelimeler.clear();
    dogruCevap = false;
    mesaj = '';
  }

  void harfSec(int index) {
    if (!mounted || dogruCevap) return;
    if (index < 0 || index >= harfler.length) return;
    if (secilenler.contains(index)) return;
    if (secilenler.length >= cevap.length) return;

    setState(() {
      secilenler.add(index);
      mesaj = '${secilenler.length} / ${cevap.length} harf seçildi.';
    });
  }

void ipucuKullan() {
  if (dogruCevap) return;

  if (yildiz <= 0) {
    setState(() {
      mesaj = 'İpucu kullanmak için yıldızın yok!';
    });
    return;
  }

  bool secimDogruMu = true;

  for (int i = 0; i < secilenler.length; i++) {
    if (i >= cevap.length ||
        secilenler[i] < 0 ||
        secilenler[i] >= harfler.length ||
        harfler[secilenler[i]] != cevap[i]) {
      secimDogruMu = false;
      break;
    }
  }

  int siradakiHarf = secimDogruMu ? secilenler.length : 0;

  if (!secimDogruMu) {
    secilenler.clear();
  }

  if (siradakiHarf >= cevap.length) return;

  int dogruHarfIndex = -1;

  for (int i = 0; i < harfler.length; i++) {
    if (harfler[i] == cevap[siradakiHarf] &&
        !secilenler.contains(i)) {
      dogruHarfIndex = i;
      break;
    }
  }

  if (dogruHarfIndex == -1) return;

  setState(() {
    yildiz--;
    secilenler.add(dogruHarfIndex);
    mesaj = 'Bir doğru harf açıldı! ⭐';
  });

  if (secilenler.length == cevap.length) {
    kontrolEt();
  }
}

  void harfGeriAl(int index) {
  if (dogruCevap) return;
  if (index < 0 || index >= secilenler.length) return;

  setState(() {
    secilenler.removeAt(index);
    mesaj = '';
  });
}

 

Future<void> kontrolEt() async {
  if (secilenler.isEmpty) {
    setState(() {
      mesaj = 'Önce harfleri seç!';
    });
    return;
  }

 if (secilenler.any((index) => index < 0 || index >= harfler.length)) {
  setState(() {
    secilenler.clear();
    mesaj = 'Harfler yenilendi. Tekrar deneyin!';
  });
  return;
}

String bulunanKelime = secilenler
    .map((index) => harfler[index])
    .join();

  // Ana kelime doğruysa
  if (bulunanKelime == cevap) {
    setState(() {
      dogruCevap = true;
      puan += 10;

      if (puan >= enYuksekPuan) {
        enYuksekPuan = puan;
        enYuksekPuanSahibi = oyuncuAdi;
      }

      mesaj = 'Tebrikler! Doğru cevap! 🎉';
    });

    enYuksekPuaniKaydet();
    await ilerlemeyiKaydet();
    return;
  }

 
// Bonus kelime kontrolü
if (bulunanKelime.length >= 3 &&
    TurkceSozluk.gecerliMi(bulunanKelime) &&
    TurkceSozluk.harflerdenOlusuyorMu(cevap, bulunanKelime) &&
    !bulunanEkKelimeler.contains(bulunanKelime)) {
  setState(() {
    bulunanEkKelimeler.add(bulunanKelime);
    puan += 2;
    yildiz++;

    mesaj = 'Yeni kelime buldun! ⭐ 1 ipucu yıldızı kazandın!';

    secilenler.clear();
  });

  enYuksekPuaniKaydet();
  return;
}


  setState(() {
    mesaj = bulunanEkKelimeler.contains(bulunanKelime)
        ? 'Bu bonus kelimeyi zaten buldun!'
        : 'Olmadı, tekrar dene!';
  });
}

Future<void> enYuksekPuaniKaydet() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setInt('enYuksekPuan', enYuksekPuan);
  await prefs.setInt('puan', puan);
  await prefs.setString('enYuksekPuanSahibi', enYuksekPuanSahibi);

  // Kişisel en yüksek skor değiştikçe kayıtlı oyuncunun tek skor kaydını güncelle.
  await liderlikTablosunaKaydet();
}

Future<void> liderlikTablosunaKaydet() async {
  final db = Supabase.instance.client;
  final session = db.auth.currentSession;
  // Misafir oyuncular genel sıralamaya eklenmez.
  if (session == null || enYuksekPuan < 0) return;

  try {
    final profil = await db
        .from('profiles')
        .select('display_name')
        .eq('id', session.user.id)
        .maybeSingle();

    final ad = (profil?['display_name'] ??
            session.user.userMetadata?['username'] ??
            oyuncuAdi)
        .toString()
        .trim();

    if (ad.isEmpty) return;

    // Sunucudaki daha yüksek skor, eski cihaz kaydıyla geriye düşürülmez.
    final mevcut = await db
        .from('leaderboard')
        .select('score')
        .eq('user_id', session.user.id)
        .maybeSingle();
    final sunucuPuani = (mevcut?['score'] as num?)?.toInt() ?? 0;
    final aktarilacakPuan =
        enYuksekPuan > sunucuPuani ? enYuksekPuan : sunucuPuani;

    if (aktarilacakPuan <= 0) return;

    // user_id tekil anahtardır: her kayıtlı profil tek güncel skor satırı tutar.
    await db.from('leaderboard').upsert({
      'user_id': session.user.id,
      'player_name': ad,
      'score': aktarilacakPuan,
    }, onConflict: 'user_id');

    debugPrint('Liderlik skoru güncellendi: $ad - $aktarilacakPuan');
  } catch (e) {
    // Skor senkronu başarısız olsa da yerel oyun kaydı korunur.
    debugPrint('Liderlik skoru senkron hatası: $e');
  }
}







  
  
  
   
  

 
Future<void> sonrakiSeviye() async {
  if (seviye == kelimeler.length - 1) {
    final prefs = await SharedPreferences.getInstance();
    final yeniTamamlanan = sehirIndex + 1;
    final oncekiTamamlanan =
        prefs.getInt('kelimeYolu_tamamlananBolum') ?? 0;
    if (yeniTamamlanan > oncekiTamamlanan) {
      await prefs.setInt('kelimeYolu_tamamlananBolum', yeniTamamlanan);
    }

    final sonrakiBolum = _sonrakiOynanabilirBolum(sehirIndex);

    if (sonrakiBolum == null) {
      await ilerlemeyiKaydet();
      await liderlikTablosunaKaydet();
      await prefs.setBool('kelimeYolu_oyunTamamlandi', true);

      if (!mounted) return;
      setState(() {
        oyunBitti = true;
        mesaj = 'Tebrikler! Bölümü tamamladın. Yeni bölüm yakında açılacak!';
      });
      return;
    }

    await prefs.setBool('kelimeYolu_oyunTamamlandi', false);
    await prefs.setInt('kelimeYolu_sehirIndex', sonrakiBolum);
    await prefs.setInt('kelimeYolu_seviye', 0);

    if (!mounted) return;
    setState(() {
      sehirIndex = sonrakiBolum;
      seviye = 0;
      yeniSeviye();
      mesaj = '${sehirIndex + 1}. bölüm açıldı!';
    });
    return;
  }

  setState(() {
    seviye++;
    yeniSeviye();
  });
}


Future<void> ilerlemeyiKaydet() async {
  final bolumTamamlandi = seviye == kelimeler.length - 1;
  final sonrakiBolum = bolumTamamlandi
      ? _sonrakiOynanabilirBolum(sehirIndex)
      : null;

  // Bir sonraki oynanabilir bölüm yoksa boş bölüm numarasını kaydetme.
  final kaydedilecekSehir = bolumTamamlandi && sonrakiBolum != null
      ? sonrakiBolum
      : sehirIndex;
  final kaydedilecekSeviye = bolumTamamlandi && sonrakiBolum != null
      ? 0
      : (bolumTamamlandi ? seviye : seviye + 1);

  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('kelimeYolu_sehirIndex', kaydedilecekSehir);
    await prefs.setInt('kelimeYolu_seviye', kaydedilecekSeviye);
    await prefs.setInt('kelimeYolu_puan', puan);
    await prefs.setInt('kelimeYolu_yildiz', yildiz);

    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      await Supabase.instance.client.from('adana_progress').upsert({
        'user_id': session.user.id,
        'completed_city': kaydedilecekSehir,
        'completed_level': kaydedilecekSeviye,
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
  } catch (e) {
    // Yerel kayıt tamamlandı; bulut senkronu başarısız olsa da oyun sürer.
    debugPrint('İlerleme kayıt/senkron hatası: $e');
  }
}



  Future<void> oyunuYenidenBaslat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kelimeYolu_oyunTamamlandi', false);
    await prefs.setInt('kelimeYolu_sehirIndex', 0);
    await prefs.setInt('kelimeYolu_seviye', 0);
    await prefs.setInt('kelimeYolu_puan', 0);
    if (!mounted) return;
    setState(() {
      sehirIndex = 0;
      seviye = 0;
      puan = 0;
      oyunBitti = false;
      yeniSeviye();
    });
  }

  Widget _oyunYanButonu({
    required IconData ikon,
    required String baslik,
    required String alt,
    required VoidCallback onTap,
    required bool dar,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B087A),
          foregroundColor: const Color(0xFFFFD54F),
          padding: EdgeInsets.symmetric(vertical: dar ? 9 : 13, horizontal: 2),
          elevation: 7,
          shadowColor: const Color(0xFFB000FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Color(0xFFE83BFF), width: 1.5),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: dar ? 21 : 27),
            const SizedBox(height: 3),
            Text(baslik, textAlign: TextAlign.center,
              style: TextStyle(fontSize: dar ? 10 : 12, fontWeight: FontWeight.bold)),
            if (alt.isNotEmpty)
              Text(alt, textAlign: TextAlign.center,
                style: TextStyle(fontSize: dar ? 9 : 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (oyunBitti) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6FF),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                  size: 100,
                ),

                const SizedBox(height: 20),
                Text(
  'TEBRİKLER ${oyuncuAdi.toUpperCase()}!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  '${kelimeler.length} kelimeyi de tamamladın!',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                Text(
                  'Toplam puanın: $puan',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF536DFE),
                  ),
                ),
                const SizedBox(height: 35),
                ElevatedButton(
                  onPressed: oyunuYenidenBaslat,
                  child: const Text('YENİDEN OYNA'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Ana menüye dön'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF100020),

appBar: AppBar(
  backgroundColor: const Color(0xFF100020),
  elevation: 0,
  centerTitle: false,
  leading: IconButton(
    onPressed: () => Navigator.pop(context),
    icon: Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFF3B0764),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFFFD54F),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x333B0764),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(
        Icons.arrow_back_rounded,
        color: Color(0xFFFFD54F),
        size: 22,
      ),
    ),
  ),
 title: Image.asset(
  'assets/images/kelime_yolu_logo.png',
  height: 48,
  fit: BoxFit.contain,
),
),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final darEkran = constraints.maxWidth < 600;
            return SingleChildScrollView(
              padding: EdgeInsets.all(darEkran ? 12 : 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // SOL: SEVİYE
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: darEkran ? 9 : 14,
                      vertical: darEkran ? 7 : 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF260044),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: const Color(0xFFFFD21F), width: 1.5),
                      boxShadow: const [BoxShadow(color: Color(0xFFB000FF), blurRadius: 8)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.layers, color: const Color(0xFFFFD21F), size: darEkran ? 16 : 20),
                        SizedBox(width: darEkran ? 4 : 6),
                        Text(
                          'SEVİYE ${seviye + 1} / ${kelimeler.length}',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: darEkran ? 10 : 15),
                        ),
                      ],
                    ),
                  ),
                  // ORTA: İPUCU
                  Expanded(
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.lightbulb, color: const Color(0xFFFFD21F), size: darEkran ? 17 : 22),
                          const SizedBox(width: 4),
                          Text(
                            'İPUCU: $yildiz',
                            style: TextStyle(color: const Color(0xFF7895FF), fontSize: darEkran ? 11 : 17, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // SAĞ: PUAN
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: darEkran ? 9 : 14,
                      vertical: darEkran ? 7 : 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF260044),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: const Color(0xFFFFD21F), width: 1.5),
                      boxShadow: const [BoxShadow(color: Color(0xFFB000FF), blurRadius: 8)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, color: const Color(0xFFFFD21F), size: darEkran ? 16 : 21),
                        const SizedBox(width: 4),
                        Text(
                          'PUAN: $puan',
                          style: TextStyle(color: const Color(0xFFFFD21F), fontWeight: FontWeight.bold, fontSize: darEkran ? 10 : 15),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              LinearProgressIndicator(
                value: (seviye + 1) / kelimeler.length,
                minHeight: 9,
                borderRadius: BorderRadius.circular(10),
              ),
              SizedBox(height: darEkran ? 18 : 30),

Container(
  width: double.infinity,
  padding: const EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 18,
  ),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      colors: [
        Color(0xFF3B087A),
        Color(0xFF190038),
      ],
    ),
    borderRadius: BorderRadius.circular(22),
    border: Border.all(
      color: const Color(0xFFCE65FF),
      width: 2,
    ),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFFB52CFF).withOpacity(0.35),
        blurRadius: 15,
        spreadRadius: 2,
      ),
    ],
  ),
  child: Text(
    soru,
    textAlign: TextAlign.center,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: Color(0xFFFFD36F),
    ),
  ),
),

              SizedBox(height: darEkran ? 18 : 28),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: darEkran ? 5 : 7,
                children: List.generate(cevap.length, (index) {
                  return GestureDetector(
                    onTap: () => harfGeriAl(index),
                    child: Container(
                      width: darEkran ? (constraints.maxWidth / (cevap.length > 8 ? 9 : cevap.length + 1)).clamp(30.0, 52.0) : 52,
                      height: darEkran ? 50 : 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF536DFE),
                          width: 2,
                        ),
                      ),
                      child: Text(
 index < secilenler.length &&
        secilenler[index] < harfler.length
    ? harfler[secilenler[index]]
    : '?',

                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: darEkran ? 18 : 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: darEkran ? 52 : 68,
                    child: Column(
                      children: [
                        _oyunYanButonu(ikon: Icons.lightbulb, baslik: 'İpucu', alt: '⭐ $yildiz', onTap: ipucuKullan, dar: darEkran),
                        const SizedBox(height: 12),
                        _oyunYanButonu(ikon: Icons.text_fields, baslik: 'Harf Aç', alt: '⭐ 1', onTap: ipucuKullan, dar: darEkran),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, circleConstraints) {
                        final diameter = circleConstraints.maxWidth.clamp(176.0, darEkran ? 230.0 : 330.0);
                        final tile = (diameter * 0.235).clamp(40.0, 66.0);
                        return Center(
                          child: Container(
                            width: diameter,
                            height: diameter,
                            padding: EdgeInsets.all(darEkran ? 8 : 14),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF21003D),
                              border: Border.all(color: const Color(0xFFE83BFF), width: 2.5),
                              boxShadow: const [BoxShadow(color: Color(0xFFB000FF), blurRadius: 18, spreadRadius: 2)],
                            ),
                            child: Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: darEkran ? 3 : 8,
                                runSpacing: darEkran ? 3 : 8,
                                children: List.generate(harfler.length, (index) {
                                  final kullanildi = secilenler.contains(index);
                                  return Semantics(
                                    button: true,
                                    enabled: !kullanildi,
                                    label: '${harfler[index]} harfini seç',
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: kullanildi ? null : () => harfSec(index),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 140),
                                        width: tile,
                                        height: tile,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: kullanildi
                                              ? const Color(0xFF8A6B9C)
                                              : const Color(0xFFFFC928),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFFFFE77A),
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFB000FF).withOpacity(kullanildi ? 0.15 : 0.45),
                                              blurRadius: kullanildi ? 3 : 9,
                                              spreadRadius: kullanildi ? 0 : 1,
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          harfler[index],
                                          style: TextStyle(
                                            color: kullanildi ? Colors.white70 : const Color(0xFF260044),
                                            fontSize: darEkran ? 20 : 25,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: darEkran ? 52 : 68,
                    child: Column(
                      children: [
                        _oyunYanButonu(
                          ikon: Icons.shuffle, baslik: 'Karıştır', alt: '',
                          onTap: () {
                            setState(() {
                              harfler.shuffle();
                              secilenler.clear();
                              mesaj = 'Harfler karıştırıldı.';
                            });
                          },
                          dar: darEkran,
                        ),
                        const SizedBox(height: 12),
                        _oyunYanButonu(
                          ikon: Icons.star, baslik: 'Ekstra', alt: 'Kelime',
                          onTap: () {
                            setState(() {
                              mesaj = '3 veya daha fazla harfle bonus kelime oluşturup kontrol et!';
                            });
                          },
                          dar: darEkran,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                mesaj,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: dogruCevap ? Colors.green : Colors.deepOrange,
                ),
              ),


const SizedBox(height: 12),
              
              if (dogruCevap)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: sonrakiSeviye,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(
                      seviye == kelimeler.length - 1
                          ? 'OYUNU TAMAMLA'
                          : 'SONRAKİ SEVİYE',
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: kontrolEt,
                    child: const Text('KELİMEYİ KONTROL ET'),
                  ),
                ),
              TextButton(
                onPressed: () {
                  setState(() {
                    secilenler.clear();
                    mesaj = '';
                  });
                },
                child: const Text('Harfleri temizle'),
              ),
               OutlinedButton.icon(
  onPressed: () {
    Navigator.pop(context);
  },
  icon: const Icon(Icons.home_outlined),
  label: const Text('ANA MENÜYE DÖN'),
),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class SehirlerSayfasi extends StatefulWidget {
  const SehirlerSayfasi({super.key});

  @override
  State<SehirlerSayfasi> createState() => _SehirlerSayfasiState();
}

class _SehirlerSayfasiState extends State<SehirlerSayfasi> {
  static const int _toplamBolumSayisi = 81;
  static const int _kartSayisiSayfa = 4;

  final PageController _pageController = PageController();
  int _aktifBolumIndex = 0;
  int _tamamlananBolumSayisi = 0;
  int _aktifSeviye = 0;
  int _sayfaIndex = 0;
  bool _yukleniyor = true;

  int get _sayfaSayisi =>
      (_toplamBolumSayisi + _kartSayisiSayfa - 1) ~/ _kartSayisiSayfa;

  bool _bolumOynanabilir(int index) {
    if (index < 0 || index >= sehirBolumleri.length) return false;
    final bolum = sehirBolumleri[index];
    return bolum.kelimeler.isNotEmpty &&
        bolum.kelimeler.length == bolum.sorular.length;
  }

  @override
  void initState() {
    super.initState();
    _ilerlemeyiYukle();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _ilerlemeyiYukle() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final kayitliIndex = prefs.getInt('kelimeYolu_sehirIndex') ?? 0;
      final tamamlananKaydi = prefs.getInt('kelimeYolu_tamamlananBolum') ?? 0;
      final tamamlanan = tamamlananKaydi > kayitliIndex
          ? tamamlananKaydi
          : kayitliIndex;
      var hedefIndex = tamamlanan.clamp(0, _toplamBolumSayisi - 1);

      if (!_bolumOynanabilir(hedefIndex)) {
        for (var i = hedefIndex; i >= 0; i--) {
          if (_bolumOynanabilir(i)) {
            hedefIndex = i;
            break;
          }
        }
      }

      final seviyeKaydi = prefs.getInt('kelimeYolu_seviye') ?? 0;
      if (!mounted) return;
      setState(() {
        _aktifBolumIndex = hedefIndex;
        _tamamlananBolumSayisi = tamamlanan;
        _aktifSeviye = hedefIndex == kayitliIndex ? seviyeKaydi : 0;
        _yukleniyor = false;
      });

      final hedefSayfa = hedefIndex ~/ _kartSayisiSayfa;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pageController.hasClients) return;
        _pageController.jumpToPage(hedefSayfa);
        if (_sayfaIndex != hedefSayfa) {
          setState(() => _sayfaIndex = hedefSayfa);
        }
      });
    } catch (e) {
      debugPrint('Bölüm listesi ilerleme bilgisi yüklenemedi: $e');
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  Future<void> _aktifBolumuAc() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OyunSayfasi()),
    );
    await _ilerlemeyiYukle();
  }

  IconData _bolumIkonu(int index) {
    const ikonlar = <IconData>[
      Icons.auto_stories_rounded,
      Icons.location_city_rounded,
      Icons.account_balance_rounded,
      Icons.castle_rounded,
      Icons.landscape_rounded,
      Icons.temple_buddhist_rounded,
      Icons.museum_rounded,
      Icons.terrain_rounded,
      Icons.water_rounded,
      Icons.forest_rounded,
      Icons.sailing_rounded,
      Icons.flight_rounded,
      Icons.rocket_launch_rounded,
      Icons.science_rounded,
      Icons.sports_soccer_rounded,
      Icons.palette_rounded,
      Icons.theater_comedy_rounded,
      Icons.restaurant_rounded,
      Icons.factory_rounded,
      Icons.explore_rounded,
    ];
    return ikonlar[index % ikonlar.length];
  }

  Widget _bolumManzara(int index) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final scene = index % 4;
        final column = scene % 2;
        final row = scene ~/ 2;

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: -column * w,
                top: -row * h,
                width: w * 2,
                height: h * 2,
                child: Image.asset(
                  'assets/images/kelime_yolu_bolum_atlasi.jpg',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bolumKarti(int index) {
    final bolum = index < sehirBolumleri.length
        ? sehirBolumleri[index]
        : null;
    final tamamlandi = index < _tamamlananBolumSayisi;
    final oynanabilir = _bolumOynanabilir(index);
    final aktif = index == _aktifBolumIndex && oynanabilir && !tamamlandi;
    final kilitli = !tamamlandi && !aktif;
    final toplamSoru = bolum?.kelimeler.length ?? 20;
    final ilerleme = tamamlandi
        ? toplamSoru
        : aktif
            ? _aktifSeviye.clamp(0, toplamSoru)
            : 0;

    final vurgu = tamamlandi
        ? const Color(0xFFFFC928)
        : aktif
            ? const Color(0xFFE83BFF)
            : const Color(0xFF85709A);

    const gorselRenkleri = <List<Color>>[
      [Color(0xFF5420B8), Color(0xFF172C88)],
      [Color(0xFF8A2C91), Color(0xFF263A9A)],
      [Color(0xFF9A5424), Color(0xFF49216F)],
      [Color(0xFF245B9C), Color(0xFF34206F)],
      [Color(0xFF176C79), Color(0xFF29206F)],
      [Color(0xFF6B328D), Color(0xFF1D347B)],
    ];
    final gorselRengi = gorselRenkleri[index % gorselRenkleri.length];

    return GestureDetector(
      onTap: aktif ? _aktifBolumuAc : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: kilitli
              ? const Color(0xFF21152F)
              : const Color(0xFF321052),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: vurgu, width: tamamlandi ? 2.5 : 2),
          boxShadow: [
            if (aktif)
              BoxShadow(
                color: const Color(0xFFE83BFF).withOpacity(0.30),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            if (tamamlandi)
              const BoxShadow(
                color: Color(0x55FFC928),
                blurRadius: 12,
              ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${index + 1}. Bölüm',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: tamamlandi
                        ? const Color(0xFF18B957)
                        : aktif
                            ? const Color(0xFF8B35F5)
                            : const Color(0xFF3B3048),
                    shape: BoxShape.circle,
                    border: Border.all(color: vurgu, width: 1.5),
                  ),
                  child: Icon(
                    tamamlandi
                        ? Icons.check_rounded
                        : aktif ? Icons.play_arrow_rounded : Icons.circle_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gorselRengi,
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _bolumManzara(index),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.star_rounded,
                  color: const Color(0xFFFFC928),
                  size: 19,
                ),
                const SizedBox(width: 4),
                Text(
                  '$ilerleme / $toplamSoru',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: tamamlandi
                    ? const Color(0xFF17A94C)
                    : aktif
                        ? const Color(0xFFFFC928)
                        : const Color(0xFF51485B),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                tamamlandi
                    ? 'Tamamlandı'
                    : aktif
                        ? '▶  Oyna'
                        : 'Sıradaki',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: aktif
                      ? const Color(0xFF321052)
                      : Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF16072F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16072F),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          'assets/images/kelime_yolu_logo.png',
          height: 48,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(
              child: Icon(Icons.person_outline_rounded, color: Color(0xFFFFC928)),
            ),
          ),
        ],
      ),
      body: _yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final mobil = constraints.maxWidth < 700;
                final bolumIlerlemesi = _tamamlananBolumSayisi.clamp(
                  0,
                  _toplamBolumSayisi,
                );

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFFD34D),
                              Color(0xFFFFA900),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66FFC928),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: const Text(
                          'BÖLÜM SEÇİMİ',
                          style: TextStyle(
                            color: Color(0xFF321052),
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Builder(
                        builder: (context) {
                          final kartGenisligi =
                              (constraints.maxWidth - 32 - 24) / 4;
                          final kartYuksekligi =
                              (kartGenisligi / 0.66).clamp(230.0, 285.0);
                          final kartOrani = kartGenisligi / kartYuksekligi;

                          return Column(
                            children: [
                              SizedBox(
                                height: kartYuksekligi,
                                child: PageView.builder(
                                  controller: _pageController,
                                  itemCount: _sayfaSayisi,
                                  onPageChanged: (page) {
                                    setState(() => _sayfaIndex = page);
                                  },
                                  itemBuilder: (context, page) {
                                    final ilkIndex = page * _kartSayisiSayfa;
                                    final kalan = _toplamBolumSayisi - ilkIndex;
                                    final adet = kalan < _kartSayisiSayfa
                                        ? kalan
                                        : _kartSayisiSayfa;

                                    return GridView.count(
                                      physics: const NeverScrollableScrollPhysics(),
                                      padding: const EdgeInsets.all(3),
                                      crossAxisCount: 4,
                                      crossAxisSpacing: 6,
                                      mainAxisSpacing: 6,
                                      childAspectRatio: kartOrani,
                                      children: List.generate(
                                        adet,
                                        (offset) => _bolumKarti(ilkIndex + offset),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 7),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: _sayfaIndex > 0
                                        ? () => _pageController.previousPage(
                                              duration: const Duration(milliseconds: 220),
                                              curve: Curves.easeOut,
                                            )
                                        : null,
                                    icon: const Icon(Icons.chevron_left_rounded),
                                    color: const Color(0xFFE83BFF),
                                  ),
                                  Text(
                                    'Sayfa ${_sayfaIndex + 1} / $_sayfaSayisi',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Row(
                                    children: List.generate(
                                      5,
                                      (dot) => Container(
                                        width: 7,
                                        height: 7,
                                        margin: const EdgeInsets.symmetric(horizontal: 3),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: dot == (_sayfaIndex % 5)
                                              ? const Color(0xFFFFC928)
                                              : Colors.white38,
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _sayfaIndex + 1 < _sayfaSayisi
                                        ? () => _pageController.nextPage(
                                              duration: const Duration(milliseconds: 220),
                                              curve: Curves.easeOut,
                                            )
                                        : null,
                                    icon: const Icon(Icons.chevron_right_rounded),
                                    color: const Color(0xFFE83BFF),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D0A54),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFB000FF),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFFC928),
                                  size: 32,
                                ),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Bölüm İlerlemesi',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$bolumIlerlemesi / $_toplamBolumSayisi Tamamlandı',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: LinearProgressIndicator(
                                value: bolumIlerlemesi / _toplamBolumSayisi,
                                minHeight: 12,
                                backgroundColor: const Color(0xFF633078),
                                valueColor: const AlwaysStoppedAnimation(
                                  Color(0xFFFFC928),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton.icon(
                          onPressed: _bolumOynanabilir(_aktifBolumIndex) &&
                                  _aktifBolumIndex >= _tamamlananBolumSayisi
                              ? _aktifBolumuAc
                              : null,
                          icon: const Icon(Icons.play_arrow_rounded, size: 30),
                          label: const Text(
                            'OYUNA BAŞLA',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFC928),
                            foregroundColor: const Color(0xFF321052),
                            disabledBackgroundColor: const Color(0xFF51485B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final session = Supabase.instance.client.auth.currentSession;
                                if (session == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Arkadaşınla oynamak için önce giriş yap.')),
                                  );
                                  return;
                                }
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ArkadasModuSayfasi()),
                                );
                              },
                              icon: const Icon(Icons.people_alt_rounded),
                              label: const Text('Arkadaşınla Oyna'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Color(0xFFE83BFF)),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Turnuva modu hazırlanıyor.'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.emoji_events_rounded),
                              label: const Text('Turnuva'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Color(0xFFE83BFF)),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}


class BolumManzaraPainter extends CustomPainter {
  const BolumManzaraPainter({
    required this.index,
    required this.kilitli,
  });

  final int index;
  final bool kilitli;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final palettes = <List<Color>>[
      [const Color(0xFF263B9B), const Color(0xFFFF8C75)],
      [const Color(0xFF34258E), const Color(0xFFFFB45C)],
      [const Color(0xFF3A287B), const Color(0xFFFFA45E)],
      [const Color(0xFF174C9C), const Color(0xFFB9D8FF)],
      [const Color(0xFF145B78), const Color(0xFF5DD6C4)],
      [const Color(0xFF55258B), const Color(0xFFFFC66E)],
    ];
    final colors = palettes[index % palettes.length];
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colors.first, colors.last],
      ).createShader(rect);
    canvas.drawRect(rect, sky);

    final sunPaint = Paint()..color = const Color(0xFFFFE5A0).withOpacity(0.85);
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.25),
      size.height * 0.12,
      sunPaint,
    );

    final ground = Paint()..color = const Color(0xFF20154E).withOpacity(0.72);
    final groundPath = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.48, size.height * 0.58, size.width, size.height * 0.73)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(groundPath, ground);

    void drawMountain(double x, double peakY, double width, Color color) {
      final p = Path()
        ..moveTo(x, size.height * 0.82)
        ..lineTo(x + width * 0.48, peakY)
        ..lineTo(x + width, size.height * 0.82)
        ..close();
      canvas.drawPath(p, Paint()..color = color);
    }

    void drawBalloon(double x, double y, double scale) {
      final balloonRect = Rect.fromCenter(
        center: Offset(x, y),
        width: size.width * 0.13 * scale,
        height: size.height * 0.34 * scale,
      );
      canvas.drawOval(
        balloonRect,
        Paint()..color = const Color(0xFFFFD05A),
      );
      canvas.drawArc(
        balloonRect,
        0.15,
        2.8,
        false,
        Paint()
          ..color = const Color(0xFF9D315B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final basket = Rect.fromCenter(
        center: Offset(x, y + balloonRect.height * 0.62),
        width: size.width * 0.055 * scale,
        height: size.height * 0.055 * scale,
      );
      canvas.drawLine(
        Offset(x - balloonRect.width * 0.2, y + balloonRect.height * 0.36),
        basket.topCenter,
        Paint()..color = const Color(0xFF6A3A2A)..strokeWidth = 1.3,
      );
      canvas.drawLine(
        Offset(x + balloonRect.width * 0.2, y + balloonRect.height * 0.36),
        basket.topCenter,
        Paint()..color = const Color(0xFF6A3A2A)..strokeWidth = 1.3,
      );
      canvas.drawRect(basket, Paint()..color = const Color(0xFF6A3A2A));
    }

    switch (index % 4) {
      case 0:
        // İstanbul silüeti, cami kubbeleri, minareler ve Boğaz köprüsü.
        final water = Paint()..color = const Color(0xFF123D86);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
          water,
        );
        final building = Paint()..color = const Color(0xFF30205F);
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.08, size.height * 0.53, size.width * 0.48, size.height * 0.22),
          building,
        );
        final dome = Paint()..color = const Color(0xFFFFC95C);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * 0.31, size.height * 0.53),
            width: size.width * 0.35,
            height: size.height * 0.30,
          ),
          dome,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * 0.31, size.height * 0.57),
            width: size.width * 0.30,
            height: size.height * 0.26,
          ),
          Paint()..color = const Color(0xFF293B91),
        );
        for (final x in [0.12, 0.23, 0.43, 0.53]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(size.width * x, size.height * 0.23, size.width * 0.018, size.height * 0.45),
              const Radius.circular(3),
            ),
            Paint()..color = const Color(0xFFFFD36B),
          );
          canvas.drawCircle(
            Offset(size.width * (x + 0.009), size.height * 0.22),
            size.width * 0.012,
            Paint()..color = const Color(0xFFFFD36B),
          );
        }
        final bridge = Paint()
          ..color = const Color(0xFFFFD36B)
          ..strokeWidth = 2.2
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(size.width * 0.52, size.height * 0.57),
          Offset(size.width * 0.98, size.height * 0.57),
          bridge,
        );
        canvas.drawLine(
          Offset(size.width * 0.60, size.height * 0.37),
          Offset(size.width * 0.60, size.height * 0.73),
          bridge,
        );
        canvas.drawLine(
          Offset(size.width * 0.88, size.height * 0.37),
          Offset(size.width * 0.88, size.height * 0.73),
          bridge,
        );
        canvas.drawLine(
          Offset(size.width * 0.60, size.height * 0.37),
          Offset(size.width * 0.88, size.height * 0.37),
          bridge,
        );
        for (var i = 0; i < 5; i++) {
          canvas.drawLine(
            Offset(size.width * (0.60 + i * 0.07), size.height * 0.37),
            Offset(size.width * (0.60 + i * 0.07), size.height * 0.57),
            bridge..strokeWidth = 0.8,
          );
        }
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(
            Offset(size.width * (0.08 + i * 0.23), size.height * (0.82 + (i % 2) * 0.07)),
            Offset(size.width * (0.20 + i * 0.23), size.height * (0.82 + (i % 2) * 0.07)),
            Paint()..color = const Color(0xFF58CFFF)..strokeWidth = 1.4,
          );
        }
        break;
      case 1:
        // Kapadokya vadisi ve sıcak hava balonları.
        drawMountain(-size.width * 0.05, size.height * 0.34, size.width * 0.55, const Color(0xFFB65D43));
        drawMountain(size.width * 0.36, size.height * 0.42, size.width * 0.72, const Color(0xFF8D4A54));
        final rock = Paint()..color = const Color(0xFFE7A45A);
        for (var i = 0; i < 5; i++) {
          final x = size.width * (0.08 + i * 0.19);
          final h = size.height * (0.20 + (i % 3) * 0.035);
          final p = Path()
            ..moveTo(x, size.height * 0.82)
            ..lineTo(x + size.width * 0.045, size.height * 0.82 - h * 0.72)
            ..lineTo(x + size.width * 0.08, size.height * 0.82 - h)
            ..lineTo(x + size.width * 0.12, size.height * 0.82 - h * 0.68)
            ..lineTo(x + size.width * 0.15, size.height * 0.82)
            ..close();
          canvas.drawPath(p, rock);
        }
        drawBalloon(size.width * 0.27, size.height * 0.34, 1.0);
        drawBalloon(size.width * 0.60, size.height * 0.25, 0.72);
        drawBalloon(size.width * 0.82, size.height * 0.43, 0.55);
        break;
      case 2:
        // Efes antik kenti: sütunlar, alınlık ve taş basamaklar.
        final stone = Paint()..color = const Color(0xFFFFD18A);
        final darkStone = Paint()..color = const Color(0xFF9A5B3D);
        final roof = Path()
          ..moveTo(size.width * 0.12, size.height * 0.43)
          ..lineTo(size.width * 0.50, size.height * 0.17)
          ..lineTo(size.width * 0.88, size.height * 0.43)
          ..close();
        canvas.drawPath(roof, stone);
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.14, size.height * 0.42, size.width * 0.72, size.height * 0.09),
          darkStone,
        );
        for (var i = 0; i < 6; i++) {
          final x = size.width * (0.19 + i * 0.12);
          canvas.drawRect(
            Rect.fromLTWH(x, size.height * 0.49, size.width * 0.065, size.height * 0.34),
            stone,
          );
          canvas.drawRect(
            Rect.fromLTWH(x - size.width * 0.012, size.height * 0.48, size.width * 0.09, size.height * 0.035),
            darkStone,
          );
          canvas.drawRect(
            Rect.fromLTWH(x - size.width * 0.012, size.height * 0.81, size.width * 0.09, size.height * 0.035),
            darkStone,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.08, size.height * 0.86, size.width * 0.84, size.height * 0.045),
          darkStone,
        );
        break;
      case 3:
        // Karlı dağlar, taş kale ve bayrak.
        drawMountain(-size.width * 0.08, size.height * 0.18, size.width * 0.70, const Color(0xFF8AB7E8));
        drawMountain(size.width * 0.32, size.height * 0.12, size.width * 0.78, const Color(0xFFD9E9FF));
        final snow = Paint()..color = const Color(0xFFF5F5FF);
        final peak = Path()
          ..moveTo(size.width * 0.15, size.height * 0.39)
          ..lineTo(size.width * 0.30, size.height * 0.18)
          ..lineTo(size.width * 0.39, size.height * 0.34)
          ..lineTo(size.width * 0.48, size.height * 0.14)
          ..lineTo(size.width * 0.67, size.height * 0.42)
          ..close();
        canvas.drawPath(peak, snow);
        final castle = Paint()..color = const Color(0xFFD69A3D);
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.48, size.height * 0.53, size.width * 0.42, size.height * 0.29),
          castle,
        );
        for (var i = 0; i < 4; i++) {
          canvas.drawRect(
            Rect.fromLTWH(size.width * (0.46 + i * 0.12), size.height * 0.47, size.width * 0.09, size.height * 0.10),
            castle,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.73, size.height * 0.27, 1.5, size.height * 0.23),
          Paint()..color = const Color(0xFFFFE5A0),
        );
        final flag = Path()
          ..moveTo(size.width * 0.74, size.height * 0.28)
          ..lineTo(size.width * 0.91, size.height * 0.32)
          ..lineTo(size.width * 0.74, size.height * 0.39)
          ..close();
        canvas.drawPath(flag, Paint()..color = const Color(0xFFE33D52));
        break;
    }

    // Alt kenarda kartın görseline derinlik veren hafif ışık.
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.88, size.width, size.height * 0.12),
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.transparent, const Color(0xFF16072F).withOpacity(0.30)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant BolumManzaraPainter oldDelegate) =>
      oldDelegate.index != index || oldDelegate.kilitli != kilitli;
}

