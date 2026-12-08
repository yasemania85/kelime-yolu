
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

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  String oyuncuAdi = 'Oyuncu';
  String avatar = '🦊';

  final List<String> avatarlar = ['🦊', '🐼', '🐯', '🦁', '🐸', '🐵', '🐻', '🐨'];

  @override
  void initState() {
    super.initState();
    _profilYukle();
  }

  Future<void> _profilYukle() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      oyuncuAdi = prefs.getString('oyuncuAdi') ?? 'Oyuncu';
      avatar = prefs.getString('oyuncuAvatar') ?? '🦊';
    });
  }

  Future<void> _profilDuzenle() async {
    final controller = TextEditingController(text: oyuncuAdi == 'Oyuncu' ? '' : oyuncuAdi);
    String secilenAvatar = avatar;

    final sonuc = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Oyuncu profilin'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: const Color(0xFFEDE2FF),
                child: Text(secilenAvatar, style: const TextStyle(fontSize: 42)),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Avatarını seç', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: avatarlar.map((item) => InkWell(
                  onTap: () => setDialogState(() => secilenAvatar = item),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: secilenAvatar == item ? const Color(0xFFE5D5FF) : const Color(0xFFF3F0F8),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: secilenAvatar == item ? const Color(0xFF8B45F5) : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(child: Text(item, style: const TextStyle(fontSize: 27))),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: controller,
                maxLength: 18,
                decoration: const InputDecoration(
                  labelText: 'Oyuncu adın',
                  hintText: 'Bir takma ad yaz',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Gerçek adını kullanmak zorunda değilsin.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) return;
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Profili kaydet'),
            ),
          ],
        ),
      ),
    );

    if (sonuc == true && controller.text.trim().isNotEmpty) {
      final yeniAd = controller.text.trim();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('oyuncuAdi', yeniAd);
      await prefs.setString('oyuncuAvatar', secilenAvatar);
      if (!mounted) return;
      setState(() {
        oyuncuAdi = yeniAd;
        avatar = secilenAvatar;
      });
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF24105B),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF42118F), Color(0xFF251064), Color(0xFF100B3D)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _roundHomeIcon(
                              icon: Icons.settings_rounded,
                              onTap: () {
                                showDialog<void>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('Oyun ayarları'),
                                    content: const Text('Tema: Renkli & Enerjik'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(dialogContext),
                                        child: const Text('Tamam'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 10),
                            _roundHomeIcon(
                              icon: Icons.volume_up_rounded,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Ses ayarları sonraki aşamada eklenecek.')),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: _profilDuzenle,
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.13),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: Colors.white.withOpacity(0.20)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFE7A3),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: Center(child: Text(avatar, style: const TextStyle(fontSize: 31))),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('MERHABA,', style: TextStyle(color: Color(0xFFE2D3FF), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                                      const SizedBox(height: 3),
                                      Text(
                                        oyuncuAdi,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900),
                                      ),
                                      const Text('Profilini düzenlemek için dokun', style: TextStyle(color: Color(0xFFD7C7FF), fontSize: 10)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.edit_rounded, color: Colors.white70, size: 20),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7C2DFF), Color(0xFF4C1D95), Color(0xFF24105B)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF3DCE).withOpacity(0.22),
                                blurRadius: 35,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _LogoTile(letter: 'K', color: Color(0xFFFFC928), angle: -0.12),
                                  SizedBox(width: 5),
                                  _LogoTile(letter: 'E', color: Color(0xFF21D4FD), angle: 0.08),
                                  SizedBox(width: 5),
                                  _LogoTile(letter: 'L', color: Color(0xFFFF8A24), angle: -0.06),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Text('KELİME', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 43, height: 0.98, fontWeight: FontWeight.w900, letterSpacing: 1.2, shadows: [Shadow(color: Color(0xFF160044), blurRadius: 8, offset: Offset(0, 4))])),
                              const Text('YOLU', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFFFD43B), fontSize: 43, height: 1.0, fontWeight: FontWeight.w900, letterSpacing: 2, shadows: [Shadow(color: Color(0xFF160044), blurRadius: 8, offset: Offset(0, 4))])),
                              const SizedBox(height: 10),
                              const Text('Harfleri keşfet, kelimelerin gücünü göster!', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFE9DDFF), fontSize: 14)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 60,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFB800),
                              foregroundColor: const Color(0xFF32105E),
                              elevation: 8,
                              shadowColor: const Color(0xFFFFB800).withOpacity(0.35),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: () async {
                              final prefs = await SharedPreferences.getInstance();
                              final kayitliAd = prefs.getString('oyuncuAdi') ?? '';
                              if (kayitliAd.isEmpty) {
                                await _profilDuzenle();
                              }
                              final guncelPrefs = await SharedPreferences.getInstance();
                              final ad = guncelPrefs.getString('oyuncuAdi') ?? '';
                              if (ad.isEmpty || !context.mounted) return;
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const OyunSayfasi()));
                            },
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_arrow_rounded, size: 30),
                                SizedBox(width: 9),
                                Text('OYUNA BAŞLA', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 13),
                        _homeActionButton(
                          context,
                          label: 'SKOR TABLOSU',
                          icon: Icons.bar_chart_rounded,
                          colors: const [Color(0xFF18B7FF), Color(0xFF0878E8)],
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi())),
                        ),
                        const SizedBox(height: 13),
                        _homeActionButton(
                          context,
                          label: 'LİDERLER',
                          icon: Icons.emoji_events_rounded,
                          colors: const [Color(0xFFFF4BB8), Color(0xFFB832E8)],
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi())),
                        ),
                        const SizedBox(height: 13),
                        Row(
                          children: [
                            Expanded(
                              child: _homeActionButton(
                                context,
                                label: 'YARDIM',
                                icon: Icons.help_outline_rounded,
                                colors: const [Color(0xFF8B45F5), Color(0xFF6428D8)],
                                onTap: () => showDialog<void>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('Nasıl oynanır?'),
                                    content: const Text('Harfleri seçerek gizli kelimeyi bul. Doğru cevaplarla puan kazan ve seviyeleri tamamla.'),
                                    actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Anladım'))],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _homeActionButton(
                                context,
                                label: 'ÇIKIŞ YAP',
                                icon: Icons.logout_rounded,
                                colors: const [Color(0xFF7338E8), Color(0xFF5122B8)],
                                onTap: () async => Supabase.instance.client.auth.signOut(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        FutureBuilder<int>(
                          future: SharedPreferences.getInstance().then((prefs) => prefs.getInt('enYuksekPuan') ?? 0),
                          builder: (context, snapshot) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8F5FF),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 7))],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE23C83), width: 3)),
                                    child: const Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text('4', style: TextStyle(color: Color(0xFF28134F), fontSize: 21, fontWeight: FontWeight.w900)),
                                          Text('Seviye', style: TextStyle(color: Color(0xFF665A7A), fontSize: 9)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Container(width: 1, height: 42, color: const Color(0xFFD9D1E8)),
                                  const SizedBox(width: 14),
                                  const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB800), size: 30),
                                  const SizedBox(width: 9),
                                  const Expanded(child: Text('EN YÜKSEK PUAN', style: TextStyle(color: Color(0xFF665A7A), fontSize: 10, fontWeight: FontWeight.bold))),
                                  Text('${snapshot.data ?? 0}', style: const TextStyle(color: Color(0xFF28134F), fontSize: 23, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 13),
                        const Center(child: Text('Kelime maceran seni bekliyor!', style: TextStyle(color: Color(0xFFD7C7FF), fontSize: 12, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

Widget _roundHomeIcon({required IconData icon, required VoidCallback onTap}) {
  return Material(
    color: Colors.white.withOpacity(0.16),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(width: 42, height: 42, child: Icon(icon, color: Colors.white, size: 21)),
    ),
  );
}

Widget _homeActionButton(
  BuildContext context, {
  required String label,
  required IconData icon,
  required List<Color> colors,
  required VoidCallback onTap,
}) {
  return SizedBox(
    height: 52,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: colors.last.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 5)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 21),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LogoTile extends StatelessWidget {
  final String letter;
  final Color color;
  final double angle;

  const _LogoTile({required this.letter, required this.color, required this.angle});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 43,
        height: 45,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), blurRadius: 7, offset: Offset(0, 4)),
          ],
        ),
        child: Center(
          child: Text(letter, style: const TextStyle(color: Color(0xFF24105B), fontSize: 27, fontWeight: FontWeight.w900)),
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
