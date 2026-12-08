
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
          surface: const Color(0xFF151D33),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1020),
          foregroundColor: Color(0xFF0B1020),
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF151D33),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFF293653)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF151D33),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF34415F)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF22D3EE), width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7C3AED),
            foregroundColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF67E8F9),
            side: const BorderSide(color: Color(0xFF22D3EE)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Color(0xFF22D3EE),
          linearTrackColor: Color(0xFF293653),
        ),
      ),
      home: const AuthGate(),
    );
  }
}


class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (client.auth.currentSession != null) {
          return const AnaSayfa();
        }
        return const AuthScreen();
      },
    );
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

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: Uri.base.origin,
      );
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _isError = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'Google ile giriş başlatılamadı. Lütfen tekrar dene.';
          _isError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.length < 6) {
      setState(() {
        _message = 'E-posta adresini gir ve en az 6 karakterli bir şifre kullan.';
        _isError = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      if (_isSignUp) {
        final response = await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
        );
        if (response.session == null && mounted) {
          setState(() {
            _message = 'Kayıt alındı. E-posta adresine gelen doğrulama bağlantısını aç, ardından giriş yap.';
            _isError = false;
          });
        }
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _isError = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'Bir hata oluştu. Lütfen tekrar dene.';
          _isError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 0,
                color: const Color(0xFF151D33),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, size: 64, color: Color(0xFF22D3EE)),
                      const SizedBox(height: 12),
                      const Text(
                        'KELİME YOLU',
                        style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: Color(0xFFF4F6FF)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isSignUp ? 'Yeni oyuncu hesabı oluştur' : 'Hesabına giriş yap',
                        style: const TextStyle(fontSize: 17),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'E-posta',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        decoration: const InputDecoration(
                          labelText: 'Şifre (en az 6 karakter)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        onSubmitted: (_) => _isLoading ? null : _submit(),
                      ),
                      if (_message != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _message!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _isError ? Colors.red : Colors.green),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          child: _isLoading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                              : Text(_isSignUp ? 'KAYIT OL' : 'GİRİŞ YAP'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _isLoading ? null : _signInWithGoogle,
                          icon: const Icon(Icons.login),
                          label: const Text('GOOGLE İLE GİRİŞ YAP'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _isLoading
                            ? null
                            : () => setState(() {
                                  _isSignUp = !_isSignUp;
                                  _message = null;
                                }),
                        child: Text(_isSignUp ? 'Zaten hesabın var mı? Giriş yap' : 'Hesabın yok mu? Kayıt ol'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const List<String> kelimeler = [
  'ELMA',
  'KALEM',
  'KİTAP',
  'MASA',
  'ARABA',
  'DENİZ',
  'BULUT',
  'ÇİÇEK',
  'KEDİ',
  'OKUL',
];

class AnaSayfa extends StatelessWidget {
  const AnaSayfa({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B5CF6), Color(0xFF22D3EE)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 27),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'KELİME YOLU',
                                  style: TextStyle(
                                    color: Color(0xFFF4F6FF),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.3,
                                  ),
                                ),
                                Text(
                                  'Zihninin sınırlarını keşfet',
                                  style: TextStyle(color: Color(0xFF9AA8C7), fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Çıkış yap',
                            onPressed: () async {
                              await Supabase.instance.client.auth.signOut();
                            },
                            icon: const Icon(Icons.logout_rounded, color: Color(0xFF9AA8C7)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF30205F), Color(0xFF172B50), Color(0xFF123B50)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(color: const Color(0xFF53658F).withOpacity(0.55)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF7C3AED).withOpacity(0.18),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Text(
                                '✦  KELİME MACERASI',
                                style: TextStyle(
                                  color: Color(0xFFB9F5FF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Her harfte\nyeni bir keşif.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                height: 1.12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Harfleri birleştir, gizli kelimeyi bul ve kendi rekorunu kır.',
                              style: TextStyle(
                                color: Color(0xFFD6E2FF),
                                fontSize: 15,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF22D3EE),
                                  foregroundColor: const Color(0xFF071323),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: () async {
                                  final adController = TextEditingController();
                                  final prefs = await SharedPreferences.getInstance();
                                  final kayitliAd = prefs.getString('oyuncuAdi') ?? '';
                                  adController.text = kayitliAd;

                                  final ad = await showDialog<String>(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text('Oyuncu adını gir'),
                                      content: TextField(
                                        controller: adController,
                                        decoration: const InputDecoration(hintText: 'Oyuncu adın'),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dialogContext),
                                          child: const Text('İptal'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            adController.text.trim(),
                                          ),
                                          child: const Text('Devam et'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (ad == null || ad.isEmpty) return;
                                  await prefs.setString('oyuncuAdi', ad);
                                  if (!context.mounted) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const OyunSayfasi()),
                                  );
                                },
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.play_arrow_rounded, size: 28),
                                    SizedBox(width: 8),
                                    Text(
                                      'MACERAYA BAŞLA',
                                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      FutureBuilder<int>(
                        future: SharedPreferences.getInstance().then(
                          (prefs) => prefs.getInt('enYuksekPuan') ?? 0,
                        ),
                        builder: (context, snapshot) {
                          return Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: const Color(0xFF151D33),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: const Color(0xFF293653)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF22D3EE).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(Icons.bolt_rounded, color: Color(0xFF22D3EE), size: 27),
                                ),
                                const SizedBox(width: 13),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('EN YÜKSEK PUAN', style: TextStyle(color: Color(0xFF9AA8C7), fontSize: 11, letterSpacing: 1)),
                                      SizedBox(height: 4),
                                      Text('Kişisel rekorun', style: TextStyle(color: Color(0xFFF4F6FF), fontSize: 15, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${snapshot.data ?? 0}',
                                  style: const TextStyle(
                                    color: Color(0xFF67E8F9),
                                    fontSize: 27,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      FutureBuilder<String>(
                        future: SharedPreferences.getInstance().then((prefs) async {
                          final puan = prefs.getInt('enYuksekPuan') ?? 0;
                          final isim = prefs.getString('enYuksekPuanSahibi') ?? '';
                          if (puan == 100 && isim.isEmpty) {
                            await prefs.setString('enYuksekPuanSahibi', 'Yasemin');
                            return 'Yasemin';
                          }
                          return isim;
                        }),
                        builder: (context, snapshot) {
                          final isim = snapshot.data ?? '';
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
                            decoration: BoxDecoration(
                              color: const Color(0xFF151D33),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFF293653)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.emoji_events_rounded, color: Color(0xFFFBBF24), size: 23),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    isim.isEmpty ? 'Rekor sahibi henüz belirlenmedi' : 'Rekor sahibi: $isim',
                                    style: const TextStyle(color: Color(0xFFDCE6FF), fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi()),
                          );
                        },
                        icon: const Icon(Icons.leaderboard_rounded),
                        label: const Text('LİDERLİK TABLOSU'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          foregroundColor: const Color(0xFFB9F5FF),
                          side: const BorderSide(color: Color(0xFF344B70)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Center(
                        child: Text(
                          '10 seviye seni bekliyor',
                          style: TextStyle(color: Color(0xFF7888A8), fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LiderlikTablosuSayfasi extends StatelessWidget {
  const LiderlikTablosuSayfasi({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liderlik Tablosu'),
      ),
      body: FutureBuilder(
        future: Supabase.instance.client
            .from('leaderboard')
            .select('player_name, score')
          .order('score', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Hata: ${snapshot.error}'),
            );
          }

         final hamOyuncular = snapshot.data ?? [];

final Map<String, dynamic> enYuksekPuanlar = {};

for (final oyuncu in hamOyuncular) {
  final ad = oyuncu['player_name'].toString();

  if (!enYuksekPuanlar.containsKey(ad)) {
    enYuksekPuanlar[ad] = oyuncu;
  }
}

final oyuncular = enYuksekPuanlar.values.take(10).toList(); 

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
                leading: CircleAvatar(
                  child: Text('${index + 1}'),
                ),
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
 
int puan = 0;


int enYuksekPuan = 0;
String enYuksekPuanSahibi = '';
String oyuncuAdi = '';
List<String> harfler = [];


  List<int> secilenler = [];
  bool dogruCevap = false;
  bool oyunBitti = false;
  String mesaj = '';

  String get cevap => kelimeler[seviye];

  @override
  void initState() {
    super.initState();
    yeniSeviye();
  enYuksekPuaniYukle();
  }
  Future<void> enYuksekPuaniYukle() async {
  final prefs = await SharedPreferences.getInstance();

  setState(() {
  enYuksekPuan = prefs.getInt('enYuksekPuan') ?? 0;

  enYuksekPuanSahibi =
      prefs.getString('enYuksekPuanSahibi') ?? '';

  oyuncuAdi = prefs.getString('oyuncuAdi') ?? '';
});
    

}



  



  void yeniSeviye() {
    harfler = cevap.split('')..shuffle();
    secilenler = [];
    dogruCevap = false;
    mesaj = '';
  }

  void harfSec(int index) {
    if (dogruCevap || secilenler.contains(index)) return;

    if (secilenler.length < cevap.length) {
      setState(() {
        secilenler.add(index);
        mesaj = '';
      });
    }
  }

  void harfGeriAl(int index) {
    if (dogruCevap) return;

    setState(() {
      secilenler.removeAt(index);
      mesaj = '';
    });
  }

 
void kontrolEt() {
  if (secilenler.length != cevap.length) {
    setState(() {
      mesaj = 'Önce tüm harfleri seç!';
    });
    return;
  }

  String bulunanKelime = secilenler
      .map((index) => harfler[index])
      .join();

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
  } else {
    setState(() {
      mesaj = 'Olmadı, tekrar dene!';
    });
  }
}
Future<void> enYuksekPuaniKaydet() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setInt('enYuksekPuan', enYuksekPuan);

  await prefs.setString(
    'enYuksekPuanSahibi',
    enYuksekPuanSahibi,
  );
}
Future<void> liderlikTablosunaKaydet() async {
  try {
    debugPrint('Puan gönderiliyor: $oyuncuAdi - $puan');

    await Supabase.instance.client.from('leaderboard').insert({
      'player_name': oyuncuAdi,
      'score': puan,
    });

    debugPrint('PUAN BAŞARIYLA KAYDEDİLDİ!');
  } catch (e) {
    debugPrint('PUAN KAYIT HATASI: $e');
  }
}







  
  
  
   
  

  Future<void> sonrakiSeviye() async {
    if (seviye == kelimeler.length - 1) {
      await liderlikTablosunaKaydet();

      setState(() {
        oyunBitti = true;
      });
      return;
    }

    setState(() {
      seviye++;
      yeniSeviye();
    });
  }

  void oyunuYenidenBaslat() {
    setState(() {
      seviye = 0;
      puan = 0;
      oyunBitti = false;
      yeniSeviye();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (oyunBitti) {
      return Scaffold(
        backgroundColor: const Color(0xFF0B1020),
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
                const Text(
                  '10 seviyeyi de tamamladın!',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                Text(
                  'Toplam puanın: $puan',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF22D3EE),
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
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        title: const Text('Kelime Yolu'),
        backgroundColor: const Color(0xFF0B1020),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SEVİYE ${seviye + 1} / ${kelimeler.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  Text(
                    'PUAN: $puan',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                      color: Color(0xFF22D3EE),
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
              const SizedBox(height: 40),
              const Text(
                'Harfleri birleştir ve kelimeyi bul!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 35),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 7,
                children: List.generate(cevap.length, (index) {
                  return GestureDetector(
                    onTap: () => harfGeriAl(index),
                    child: Container(
                      width: 52,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF151D33),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF22D3EE),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        index < secilenler.length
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
              const SizedBox(height: 40),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 12,
                children: List.generate(harfler.length, (index) {
                  bool kullanildi = secilenler.contains(index);

                  return ElevatedButton(
                    onPressed: kullanildi
                        ? null
                        : () => harfSec(index),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(58, 60),
                      textStyle: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: Text(harfler[index]),
                  );
                }),
              ),
              const SizedBox(height: 25),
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
        ),
      ),
    );
  }
}
