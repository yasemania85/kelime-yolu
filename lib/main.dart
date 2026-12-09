
import 'dart:async';
import 'dart:math';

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
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session == null) return const NicknameAuthScreen();
        return const AnaSayfa();
      },
    );
  }
}

class NicknameAuthScreen extends StatefulWidget {
  const NicknameAuthScreen({super.key});

  @override
  State<NicknameAuthScreen> createState() => _NicknameAuthScreenState();
}

class _NicknameAuthScreenState extends State<NicknameAuthScreen> {
  final _nickname = TextEditingController();
  final _password = TextEditingController();
  bool _kayitModu = false;
  bool _yukleniyor = false;
  bool _sifreGizli = true;
  String? _hata;

  String _hesapEpostasi(String nickname) =>
      '${nickname.trim().toLowerCase()}@accounts.kelimeyolu.app';

  Future<void> _gonder() async {
    final nick = _nickname.text.trim();
    final sifre = _password.text;
    if (nick.length < 3 || nick.length > 18 ||
        !RegExp('^[a-zA-Z0-9_]+

class NicknameAuthScreen extends StatefulWidget {
  const NicknameAuthScreen({super.key});
  @override
  State<NicknameAuthScreen> createState() => _NicknameAuthScreenState();
}

class _NicknameAuthScreenState extends State<NicknameAuthScreen> {
  final _nickname = TextEditingController();
  final _password = TextEditingController();
  bool _kayitModu = false;
  bool _yukleniyor = false;
  bool _sifreGizli = true;
  String? _hata;

  String _hesapEpostasi(String nickname) {
    return nickname.trim().toLowerCase() + '@accounts.kelimeyolu.app';
  }

  Future<void> _gonder() async {
    final nick = _nickname.text.trim();
    final sifre = _password.text;
    if (nick.length < 3 || nick.length > 18 ||
        !RegExp('^[a-zA-Z0-9_]+$').hasMatch(nick)) {
      setState(() => _hata = 'Nickname 3-18 karakter olmalı; İngilizce harf, rakam ve alt çizgi kullan.');
      return;
    }
    if (sifre.length < 8) {
      setState(() => _hata = 'Şifre en az 8 karakter olmalı.');
      return;
    }
    setState(() { _yukleniyor = true; _hata = null; });
    final client = Supabase.instance.client;
    try {
      final email = _hesapEpostasi(nick);
      if (_kayitModu) {
        final existing = await client.from('player_nicknames')
            .select('player_id')
            .eq('nickname_normalized', nick.toLowerCase())
            .maybeSingle();
        if (existing != null) {
          setState(() => _hata = 'Bu nickname zaten kullanılıyor.');
          return;
        }
        final response = await client.auth.signUp(email: email, password: sifre);
        final user = response.user;
        if (user == null) throw Exception('Hesap oluşturulamadı.');
        await client.from('player_nicknames').insert({
          'nickname': nick,
          'nickname_normalized': nick.toLowerCase(),
          'player_id': user.id,
        });
        await client.from('player_profiles').insert({
          'user_id': user.id,
          'nickname': nick,
        });
        if (response.session == null) {
          setState(() => _hata = 'Hesap oluşturuldu. Şimdi giriş yapabilirsin.');
          setState(() => _kayitModu = false);
        }
      } else {
        await client.auth.signInWithPassword(email: email, password: sifre);
      }
    } on AuthException catch (e) {
      setState(() => _hata = e.message);
    } on PostgrestException catch (e) {
      setState(() => _hata = e.code == '23505' ? 'Bu nickname zaten kullanılıyor.' : 'Profil kaydedilemedi: ' + e.message);
    } catch (e) {
      setState(() => _hata = 'İşlem tamamlanamadı. Bilgilerini kontrol et.');
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  void dispose() {
    _nickname.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🧩', style: TextStyle(fontSize: 54)),
                    const SizedBox(height: 8),
                    const Text('KELİME YOLU', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(_kayitModu ? 'Oyuncu hesabını oluştur' : 'Oyuncu hesabına giriş yap'),
                    const SizedBox(height: 24),
                    TextField(controller: _nickname, textInputAction: TextInputAction.next, maxLength: 18, decoration: const InputDecoration(labelText: 'Nickname', prefixIcon: Icon(Icons.person_outline), counterText: '')),
                    const SizedBox(height: 12),
                    TextField(controller: _password, obscureText: _sifreGizli, onSubmitted: (_) { if (!_yukleniyor) _gonder(); }, decoration: InputDecoration(labelText: 'Şifre', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => _sifreGizli = !_sifreGizli), icon: Icon(_sifreGizli ? Icons.visibility : Icons.visibility_off)))),
                    if (_hata != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text(_hata!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent))),
                    const SizedBox(height: 20),
                    SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _yukleniyor ? null : _gonder, child: _yukleniyor ? const CircularProgressIndicator() : Text(_kayitModu ? 'KAYIT OL' : 'GİRİŞ YAP'))),
                    TextButton(onPressed: _yukleniyor ? null : () => setState(() { _kayitModu = !_kayitModu; _hata = null; }), child: Text(_kayitModu ? 'Zaten hesabın var mı? Giriş yap' : 'Hesabın yok mu? Kayıt ol')),
                  ],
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
  String playerId = '';
  bool _ilkNickIsteniyor = false;
  int enYuksekPuan = 0;
  int toplamPuan = 0;
  int aktifMenu = 0;

  final List<String> avatarlar = ['🦊', '🐼', '🐯', '🦁', '🐸', '🐵', '🐻', '🐨'];
  static const Color mor = Color(0xFF8B35FF);
  static const Color koyuMor = Color(0xFF17063D);
  static const Color altin = Color(0xFFFFC928);

  final List<Map<String, dynamic>> menu = const [
    {'title': 'Ana Menü', 'icon': Icons.home_rounded},
    {'title': 'Oyuna Başla', 'icon': Icons.sports_esports_rounded},
    {'title': 'Bölümler (Şehirler)', 'icon': Icons.location_on_rounded},
    {'title': 'Profilim', 'icon': Icons.person_rounded},
    {'title': 'Başarılarım', 'icon': Icons.emoji_events_rounded},
    {'title': 'Arkadaşlarım', 'icon': Icons.groups_rounded},
    {'title': 'Sıralama', 'icon': Icons.leaderboard_rounded},
    {'title': 'Günlük Ödül', 'icon': Icons.card_giftcard_rounded},
    {'title': 'Ayarlar', 'icon': Icons.settings_rounded},
    {'title': 'Yardım', 'icon': Icons.help_rounded},
  ];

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
      playerId = prefs.getString('playerId') ?? '';
      avatar = prefs.getString('oyuncuAvatar') ?? '🦊';
      enYuksekPuan = prefs.getInt('enYuksekPuan') ?? 0;
      toplamPuan = prefs.getInt('toplamPuan') ?? enYuksekPuan;
    });
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final profile = await Supabase.instance.client
            .from('player_profiles')
            .select('nickname, avatar')
            .eq('user_id', user.id)
            .maybeSingle();
        if (profile != null && mounted) {
          setState(() {
            oyuncuAdi = profile['nickname'] as String;
            avatar = (profile['avatar'] as String?) ?? '🦊';
            playerId = user.id;
          });
          await prefs.setString('oyuncuAdi', oyuncuAdi);
          await prefs.setString('playerId', user.id);
          await prefs.setString('oyuncuAvatar', avatar);
        }
      } catch (e) {
        debugPrint('Profil yüklenemedi: $e');
      }
    }
  }

  Future<void> _profilDuzenle() async {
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
                        color: secilenAvatar == item ? mor : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(child: Text(item, style: const TextStyle(fontSize: 27))),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 12),
              Text('Nickname: $oyuncuAdi',
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Profili kaydet'),
            ),
          ],
        ),
      ),
    );

    if (sonuc == true) {
      try {
        final user = Supabase.instance.client.auth.currentUser;
        if (user == null) return;
        await Supabase.instance.client
            .from('player_profiles')
            .update({'avatar': secilenAvatar})
            .eq('user_id', user.id);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('oyuncuAvatar', secilenAvatar);
        if (!mounted) return;
        setState(() => avatar = secilenAvatar);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil güncellenemedi. Tekrar dene.')),
          );
        }
      }
    }
  }

  void _oyunaBasla() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OyunSayfasi()),
    );
  }

  void _menuSec(int index) {
    // Oyun yalnızca ana ekrandaki büyük "OYUNA BAŞLA" düğmesinden açılır.
    // Menüdeki "Oyuna Başla" kısayolu oyuncuyu ana ekrana geri getirir.
    if (index == 1) {
      setState(() => aktifMenu = 0);
      return;
    }
    if (index == 6) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi()));
      return;
    }
    if (index == 7) {
      _bilgiDialog('Günlük ödül', 'Günlük ödül ve hediye sistemi hazırlanıyor. Bu alan etkinleştirildiğinde ödüllerini buradan toplayabileceksin.');
      return;
    }
    setState(() => aktifMenu = index);
  }

  void _bilgiDialog(String baslik, String metin) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(baslik),
        content: Text(metin),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Widget _yanMenu({required bool dar}) {
    return Container(
      width: dar ? 76 : 218,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF26065D), Color(0xFF13052F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(right: BorderSide(color: Color(0xFF7130B9), width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 22),
          const _KelimeYoluLogo(compact: false),
          const SizedBox(height: 26),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final secili = aktifMenu == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Material(
                    color: secili ? const Color(0xFF8A20E8) : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => _menuSec(index),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: dar ? 0 : 12, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: secili ? Border.all(color: const Color(0xFFE98BFF), width: 1.4) : null,
                          boxShadow: secili
                              ? [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.35), blurRadius: 13)]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: dar ? MainAxisAlignment.center : MainAxisAlignment.start,
                          children: [
                            Icon(menu[index]['icon'] as IconData, color: Colors.white, size: 22),
                            if (!dar) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  menu[index]['title'] as String,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: secili ? FontWeight.w900 : FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (!dar)
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFBDA0E8), fontSize: 10)),
            ),
        ],
      ),
    );
  }

  Widget _ustProfil() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobil = constraints.maxWidth < 680;
        final profil = InkWell(
          onTap: _profilDuzenle,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6420A8), Color(0xFF35106F)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF9D42E9)),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFE7A3),
                    border: Border.all(color: const Color(0xFFFF65E5), width: 3),
                  ),
                  child: Center(child: Text(avatar, style: const TextStyle(fontSize: 33))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Merhaba,', style: TextStyle(color: Color(0xFFD9BFFF), fontSize: 12)),
                      Text(oyuncuAdi, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      const _MiniEtiket(icon: Icons.star_rounded, label: 'Seviye 4'),
                    ],
                  ),
                ),
                const Icon(Icons.edit_rounded, color: Colors.white70),
              ],
            ),
          ),
        );
        final sayaclar = Row(
          mainAxisAlignment: mobil ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            _ustSayac(Icons.star_rounded, '$toplamPuan', const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            _ustSayac(Icons.diamond_rounded, '0', const Color(0xFFFF65DC)),
            const SizedBox(width: 8),
            _ustIcon(Icons.notifications_none_rounded, () => _bilgiDialog('Bildirimler', 'Yeni bildirimlerin burada görünecek.')),
            const SizedBox(width: 8),
            _ustIcon(Icons.settings_rounded, () => _menuSec(8)),
          ],
        );
        if (mobil) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [profil, const SizedBox(height: 10), sayaclar],
          );
        }
        return Row(
          children: [
            Expanded(child: profil),
            const SizedBox(width: 12),
            sayaclar,
          ],
        );
      },
    );
  }

  Widget _ustSayac(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2B0A59),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB52BFF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _ustIcon(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF40117C),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 42, height: 42, child: Icon(icon, color: Colors.white)),
      ),
    );
  }

  Widget _anaIcerik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ustProfil(),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0xFFB82EFF), width: 1.5),
            gradient: const LinearGradient(
              colors: [Color(0xFF5B10C6), Color(0xFF250C65), Color(0xFF101B75)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.20), blurRadius: 24)],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const _KelimeYoluLogo(compact: true),
                    const SizedBox(height: 10),
                    const Text('Harfleri keşfet, kelimelerin gücünü göster!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _HarfBalonu(),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _bolumKarti(),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, box) {
            final count = box.maxWidth > 850 ? 4 : (box.maxWidth > 510 ? 2 : 2);
            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: box.maxWidth > 850 ? 1.55 : 1.45,
              children: [
                _kisayol('Skor Tablosu', Icons.bar_chart_rounded, const [Color(0xFF09B9FF), Color(0xFF086DE2)], () => _menuSec(6)),
                _kisayol('Liderler', Icons.emoji_events_rounded, const [Color(0xFFFF3DAF), Color(0xFFB51EE5)], () => _menuSec(6)),
                _kisayol('Başarılarım', Icons.military_tech_rounded, const [Color(0xFF08D7A2), Color(0xFF008B83)], () => _menuSec(4)),
                _kisayol('Arkadaşlarım', Icons.groups_rounded, const [Color(0xFF9A39FF), Color(0xFF5411D7)], () => _menuSec(5)),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final dar = box.maxWidth < 720;
            final cards = [
              _ozetKarti(),
              _basariKarti(),
              _arkadasKarti(),
            ];
            if (dar) {
              return Column(
                children: cards.map((card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(width: double.infinity, child: card),
                )).toList(),
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cards.map((card) => Expanded(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: card),
              )).toList(),
            );
          },
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF7714D7), Color(0xFF3A0C87)]),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFED4CFF), width: 1.5),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD22E), size: 28),
              SizedBox(width: 12),
              Flexible(
                child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              SizedBox(width: 8),
              Icon(Icons.location_on_rounded, color: Color(0xFFFFD22E)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bolumKarti() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(colors: [Color(0xFF7D16C9), Color(0xFF320B79)]),
        border: Border.all(color: const Color(0xFFCE42FF), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.22), blurRadius: 18)],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final yatay = box.maxWidth > 570;
          final gorsel = Container(
            height: yatay ? 190 : 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB36B), Color(0xFFB84A99), Color(0xFF3B4CB2), Color(0xFF132C68)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                const Positioned(right: 18, top: 10, child: Icon(Icons.mosque_rounded, color: Color(0xFFFFE7B3), size: 76)),
                const Positioned(left: 22, top: 24, child: Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFE7A3), size: 34)),
                const Positioned(left: 16, bottom: 12, child: Icon(Icons.water_rounded, color: Color(0xFF7BE4FF), size: 64)),
                Positioned(
                  left: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('ADANA', style: TextStyle(color: Colors.white, fontSize: 33, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 8)])),
                      Text('Tarih, kültür, lezzet ve daha fazlası…',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 13,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: const Color(0xFF6B0BAA), borderRadius: BorderRadius.circular(20)),
                    child: const Text('📍  1. BÖLÜM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          );
          final ilerleme = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Bölüm ilerlemesi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text('0 / 20 Seviye', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: const LinearProgressIndicator(
                  value: 0,
                  minHeight: 12,
                  backgroundColor: Color(0xFF17043F),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: const [
                  Icon(Icons.star_rounded, color: Color(0xFFFFD42A), size: 28),
                  SizedBox(width: 7),
                  Expanded(child: Text('Kazanılan yıldızlar', style: TextStyle(color: Colors.white))),
                  Text('0', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 17),
              SizedBox(
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _oyunaBasla,
                  icon: const Icon(Icons.play_arrow_rounded, size: 30),
                  label: const Text('OYUNA BAŞLA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC400),
                    foregroundColor: const Color(0xFF32105E),
                    elevation: 8,
                    shadowColor: const Color(0xFFFFC400),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
          );
          return yatay
              ? Row(children: [Expanded(flex: 5, child: gorsel), const SizedBox(width: 16), Expanded(flex: 4, child: ilerleme)])
              : Column(children: [gorsel, const SizedBox(height: 15), ilerleme]);
        },
      ),
    );
  }

  Widget _kisayol(String title, IconData icon, List<Color> colors, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
            boxShadow: [BoxShadow(color: colors.last.withOpacity(0.25), blurRadius: 13, offset: const Offset(0, 5))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(title, textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A0A62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8E2BD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _ozetKarti() {
    return _panel('Profil özeti', Icons.person_rounded, Column(
      children: [
        _istatistikSatiri(Icons.star_rounded, 'Seviye', '4'),
        _istatistikSatiri(Icons.emoji_events_rounded, 'En yüksek puan', '$enYuksekPuan'),
        _istatistikSatiri(Icons.sports_esports_rounded, 'Oynanan bölüm', '1'),
        _istatistikSatiri(Icons.flag_rounded, 'Tamamlanan seviye', '0'),
        _istatistikSatiri(Icons.bar_chart_rounded, 'Toplam puan', '$toplamPuan'),
      ],
    ));
  }

  Widget _istatistikSatiri(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD42A), size: 19),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _basariKarti() {
    return _panel('Başarılarım', Icons.military_tech_rounded, Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _Rozet(icon: Icons.workspace_premium_rounded, color: Color(0xFFFFB900)),
            _Rozet(icon: Icons.menu_book_rounded, color: Color(0xFF36BFFF)),
            _Rozet(icon: Icons.track_changes_rounded, color: Color(0xFFFF42C8)),
          ],
        ),
        const SizedBox(height: 15),
        const Text('Başarı rozetleri oyun ilerledikçe açılacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 10),
        const LinearProgressIndicator(
          value: 0,
          minHeight: 8,
          backgroundColor: Color(0xFF17043F),
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
        ),
      ],
    ));
  }

  Widget _arkadasKarti() {
    return _panel('Arkadaşlarım', Icons.groups_rounded, Column(
      children: [
        const Icon(Icons.people_alt_rounded, color: Color(0xFFDAA5FF), size: 40),
        const SizedBox(height: 8),
        const Text('Arkadaş listen henüz boş.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        const Text('Arkadaş ekleme ve çevrimiçi rakip sistemi yakında burada olacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _bilgiDialog('Arkadaşlarım', 'Arkadaş ekleme, istek gönderme ve arkadaşlarınla yarışma özellikleri sonraki geliştirme aşamasında eklenecek.'),
          child: const Text('Arkadaşları keşfet'),
        ),
      ],
    ));
  }

  Widget _bolumlerSayfasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Şehir bölümleri', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Türkiye’yi kelimelerle keşfet. Her şehir 20 seviyeden oluşacak.',
            style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        _bolumKarti(),
        const SizedBox(height: 14),
        _panel('Sıradaki şehirler', Icons.map_rounded, const Column(
          children: [
            _SehirSatiri(sehir: 'Ankara', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'İzmir', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'Bursa', durum: 'Kilitli'),
          ],
        )),
      ],
    );
  }

  Widget _profilSayfasi() {
    return _panel('Oyuncu profilim', Icons.person_rounded, Column(
      children: [
        CircleAvatar(radius: 43, backgroundColor: const Color(0xFFFFE7A3), child: Text(avatar, style: const TextStyle(fontSize: 45))),
        const SizedBox(height: 10),
        Text(oyuncuAdi, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('En yüksek puan: $enYuksekPuan', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: _profilDuzenle, icon: const Icon(Icons.edit), label: const Text('Profili düzenle')),
      ],
    ));
  }

  Widget _bolumIcerigi() {
    switch (aktifMenu) {
      case 2:
        return _bolumlerSayfasi();
      case 3:
        return _profilSayfasi();
      case 4:
        return _basariKarti();
      case 5:
        return _arkadasKarti();
      case 8:
        return _panel('Ayarlar', Icons.settings_rounded, Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.volume_up_rounded, color: Colors.white),
              title: const Text('Ses ayarları'),
              subtitle: const Text('Ses seçenekleri sonraki aşamada eklenecek.'),
              onTap: () => _bilgiDialog('Ses ayarları', 'Ses açma ve kapatma kontrolü sonraki aşamada eklenecek.'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout_rounded, color: Colors.white),
              title: const Text('Çıkış yap'),
              onTap: () => Supabase.instance.client.auth.signOut(),
            ),
          ],
        ));
      case 9:
        return _panel('Yardım', Icons.help_rounded, const Text(
          'Harfleri seçerek gizli kelimeyi bul. Doğru cevaplarla puan kazan. Şehir bölümlerini tamamlayarak yeni şehirlerin kilidini aç.',
          style: TextStyle(color: Colors.white),
        ));
      default:
        return _anaIcerik();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: koyuMor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final genis = constraints.maxWidth >= 900;
            final dar = constraints.maxWidth < 520;
            return Row(
              children: [
                if (genis) _yanMenu(dar: false),
                Expanded(
                  child: Column(
                    children: [
                      if (!genis)
                        Container(
                          height: 66,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xFF26065D), Color(0xFF13052F)]),
                          ),
                          child: Row(
                            children: [
                              const _KelimeYoluLogo(compact: true),
                              const Spacer(),
                              _ustIcon(Icons.menu_rounded, () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  backgroundColor: const Color(0xFF22064E),
                                  builder: (sheetContext) => SafeArea(
                                    child: ListView(
                                      shrinkWrap: true,
                                      children: List.generate(menu.length, (index) => ListTile(
                                        leading: Icon(menu[index]['icon'] as IconData, color: Colors.white),
                                        title: Text(menu[index]['title'] as String, style: const TextStyle(color: Colors.white)),
                                        onTap: () {
                                          Navigator.pop(sheetContext);
                                          _menuSec(index);
                                        },
                                      )),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF26075C), Color(0xFF170640), Color(0xFF10052F)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(dar ? 13 : 22),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1120),
                                child: _bolumIcerigi(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width < 900
          ? Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1B0643),
                border: Border(top: BorderSide(color: Color(0xFF7130B9))),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _altMenu(Icons.home_rounded, 'Ana Menü', 0),
                    _altMenu(Icons.sports_esports_rounded, 'Oyna', 1),
                    _altMenu(Icons.map_rounded, 'Şehirler', 2),
                    _altMenu(Icons.person_rounded, 'Profil', 3),
                    _altMenu(Icons.groups_rounded, 'Arkadaş', 5),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _altMenu(IconData icon, String label, int index) {
    final secili = aktifMenu == index;
    return InkWell(
      onTap: () => _menuSec(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: secili ? const Color(0xFFFFD42A) : Colors.white70, size: 21),
            Text(label, style: TextStyle(color: secili ? const Color(0xFFFFD42A) : Colors.white70, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

class _KelimeYoluLogo extends StatelessWidget {
  final bool compact;
  const _KelimeYoluLogo({required this.compact});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 24.0 : 33.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LogoTile(letter: 'K', color: const Color(0xFFFFC928), angle: -0.12),
            const SizedBox(width: 3),
            _LogoTile(letter: 'E', color: const Color(0xFF21D4FD), angle: 0.08),
            const SizedBox(width: 3),
            _LogoTile(letter: 'L', color: const Color(0xFFFF8A24), angle: -0.06),
          ],
        ),
        const SizedBox(height: 5),
        Text('KELİME', style: TextStyle(color: Colors.white, fontSize: size, height: 0.95, fontWeight: FontWeight.w900)),
        Text('YOLU', style: TextStyle(color: const Color(0xFFFFD42A), fontSize: size, height: 1, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _MiniEtiket extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniEtiket({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF8D20E8), borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: const Color(0xFFFFD42A), size: 14),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
      ]),
    );
  }
}

class _HarfBalonu extends StatelessWidget {
  const _HarfBalonu();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 125,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF28DFFF), width: 2),
              boxShadow: [BoxShadow(color: const Color(0xFF1B9FFF).withOpacity(0.4), blurRadius: 18)],
            ),
          ),
          const Positioned(top: 0, right: 36, child: _HarfKarti(harf: 'A', renk: Color(0xFFB52DFF), boyut: 55)),
          const Positioned(left: 5, bottom: 15, child: _HarfKarti(harf: 'B', renk: Color(0xFF4930FF), boyut: 37)),
          const Positioned(right: 4, bottom: 10, child: _HarfKarti(harf: 'C', renk: Color(0xFF00B889), boyut: 35)),
          const Positioned(left: 14, top: 7, child: Icon(Icons.auto_awesome, color: Color(0xFFFFD42A), size: 18)),
        ],
      ),
    );
  }
}

class _HarfKarti extends StatelessWidget {
  final String harf;
  final Color renk;
  final double boyut;
  const _HarfKarti({required this.harf, required this.renk, required this.boyut});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [renk, renk.withOpacity(0.72)]),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [BoxShadow(color: renk.withOpacity(0.5), blurRadius: 12)],
      ),
      child: Center(child: Text(harf, style: TextStyle(color: Colors.white, fontSize: boyut * 0.55, fontWeight: FontWeight.w900))),
    );
  }
}

class _Rozet extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Rozet({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 58,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color, width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 10)],
      ),
      child: Icon(icon, color: color, size: 32),
    );
  }
}

class _SehirSatiri extends StatelessWidget {
  final String sehir;
  final String durum;
  const _SehirSatiri({required this.sehir, required this.durum});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.lock_rounded, color: Color(0xFFBCA5DA)),
      title: Text(sehir, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      trailing: Text(durum, style: const TextStyle(color: Colors.white54, fontSize: 12)),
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
  int yildizlar = 0;
  final Set<String> kazanilanBonusKelimeler = {};

  // Her bölümde yalnızca sözlükte tanımlı, anlamlı anagramlar bonus verir.
  static const Map<String, Set<String>> bonusKelimeler = {
    'ELMA': {'AMEL'},
    'MASA': {'ASMA'},
    'DENİZ': {'ZİNDE'},
    'KİTAP': {'PATİK'},
  };

  String get cevap => kelimeler[seviye];

  @override
  void initState() {
    super.initState();
    yeniSeviye();
    enYuksekPuaniYukle();
    yildizlariYukle();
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



  



  Future<void> yildizlariYukle() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      yildizlar = prefs.getInt('kelimeYoluYildizlar') ?? 0;
      kazanilanBonusKelimeler
        ..clear()
        ..addAll(prefs.getStringList('kelimeYoluBonusKelimeler') ?? []);
    });
  }

  Future<void> yildizlariKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('kelimeYoluYildizlar', yildizlar);
    await prefs.setStringList('kelimeYoluBonusKelimeler', kazanilanBonusKelimeler.toList());
  }

  void ipucuKullan() {
    if (yildizlar < 1) {
      setState(() => mesaj = 'İpucu için en az 1 yıldızın olmalı.');
      return;
    }
    if (dogruCevap || secilenler.length >= cevap.length) return;

    final siradakiHarf = cevap[secilenler.length];
    var harfIndex = -1;
    for (var i = 0; i < harfler.length; i++) {
      if (harfler[i] == siradakiHarf && !secilenler.contains(i)) {
        harfIndex = i;
        break;
      }
    }
    if (harfIndex == -1) return;

    setState(() {
      yildizlar--;
      secilenler.add(harfIndex);
      mesaj = 'Bir harf açıldı. ⭐';
    });
    yildizlariKaydet();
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

 
Future<void> kontrolEt() async {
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
    final bonuslar = bonusKelimeler[cevap] ?? <String>{};
    final bonusAnahtari = '$seviye:$bulunanKelime';
    final bonusGecerli = bonuslar.contains(bulunanKelime);

    setState(() {
      if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
        yildizlar++;
        kazanilanBonusKelimeler.add(bonusAnahtari);
        mesaj = 'Harika! "$bulunanKelime" anlamlı bir ek kelime. +1 yıldız kazandın! ⭐';
      } else if (bonusGecerli) {
        mesaj = 'Bu ek kelime için yıldızını zaten kazandın.';
      } else {
        mesaj = '';
      }
      secilenler.clear();
    });
    if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
      await yildizlariKaydet();
    } else if (bonusGecerli) {
      await yildizlariKaydet();
    }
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
                  Row(
                    children: [
                      Text(
                        '⭐ $yildizlar',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFFFFC928),
                        ),
                      ),
                      const SizedBox(width: 14),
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
              else ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: yildizlar > 0 ? ipucuKullan : null,
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: Text('İPUCU KULLAN (⭐ 1)  •  Bakiye: $yildizlar'),
                  ),
                ),
                const SizedBox(height: 8),
                if (secilenler.isNotEmpty &&
                    secilenler.map((index) => harfler[index]).join() != cevap &&
                    cevap.startsWith(
                      secilenler.map((index) => harfler[index]).join(),
                    ))
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Kısmen doğru',
                      style: TextStyle(
                        color: Color(0xFF22D3EE),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: kontrolEt,
                    child: const Text('KELİMEYİ KONTROL ET'),
                  ),
                ),
              ],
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
).hasMatch(nick)) {
      setState(() => _hata = 'Nickname 3-18 karakter olmalı; yalnızca İngilizce harf, rakam ve _ kullanabilirsin.');
      return;
    }
    if (sifre.length < 8) {
      setState(() => _hata = 'Şifre en az 8 karakter olmalı.');
      return;
    }

    setState(() { _yukleniyor = true; _hata = null; });
    final client = Supabase.instance.client;
    final email = _hesapEpostasi(nick);
    try {
      if (_kayitModu) {
        final normalized = nick.toLowerCase();
        final existing = await client.from('player_nicknames')
            .select('player_id')
            .eq('nickname_normalized', normalized)
            .maybeSingle();
        if (existing != null) {
          setState(() => _hata = 'Bu nickname zaten kullanılıyor. Başka bir tane seç.');
          return;
        }
        final response = await client.auth.signUp(
          email: email,
          password: sifre,
          data: {'nickname': nick},
        );
        final user = response.user;
        if (user == null) throw Exception('Hesap oluşturulamadı.');
        await client.from('player_nicknames').insert({
          'nickname': nick,
          'nickname_normalized': nick.toLowerCase(),
          'player_id': user.id,
        });
        await client.from('player_profiles').insert({
          'user_id': user.id,
          'nickname': nick,
        });
        if (response.session == null) {
          setState(() => _hata = 'Hesap oluşturuldu. Giriş yapmak için tekrar deneyebilirsin.');
        }
      } else {
        await client.auth.signInWithPassword(email: email, password: sifre);
      }
    } on AuthException catch (e) {
      setState(() => _hata = e.message);
    } on PostgrestException catch (e) {
      setState(() => _hata = e.code == '23505'
          ? 'Bu nickname zaten kullanılıyor.'
          : 'Profil kaydedilemedi: ${e.message}');
    } catch (e) {
      setState(() => _hata = 'İşlem tamamlanamadı. Bilgilerini kontrol edip tekrar dene.');
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  void dispose() {
    _nickname.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🧩', style: TextStyle(fontSize: 54)),
                    const SizedBox(height: 8),
                    const Text('KELİME YOLU',
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(_kayitModu ? 'Oyuncu hesabını oluştur' : 'Oyuncu hesabına giriş yap'),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _nickname,
                      textInputAction: TextInputAction.next,
                      maxLength: 18,
                      decoration: const InputDecoration(
                        labelText: 'Nickname',
                        prefixIcon: Icon(Icons.person_outline),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: _sifreGizli,
                      onSubmitted: (_) => _yukleniyor ? null : _gonder(),
                      decoration: InputDecoration(
                        labelText: 'Şifre',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _sifreGizli = !_sifreGizli),
                          icon: Icon(_sifreGizli ? Icons.visibility : Icons.visibility_off),
                        ),
                      ),
                    ),
                    if (_kayitModu)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('Nickname 3-18 karakter, şifre en az 8 karakter olmalı.',
                            style: TextStyle(color: Colors.white60, fontSize: 12)),
                      ),
                    if (_hata != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(_hata!, style: const TextStyle(color: Colors.redAccent),
                            textAlign: TextAlign.center),
                      ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _yukleniyor ? null : _gonder,
                        child: _yukleniyor
                            ? const CircularProgressIndicator()
                            : Text(_kayitModu ? 'KAYIT OL' : 'GİRİŞ YAP'),
                      ),
                    ),
                    TextButton(
                      onPressed: _yukleniyor ? null : () => setState(() {
                        _kayitModu = !_kayitModu;
                        _hata = null;
                      }),
                      child: Text(_kayitModu
                          ? 'Zaten hesabın var mı? Giriş yap'
                          : 'Hesabın yok mu? Kayıt ol'),
                    ),
                  ],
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
  String playerId = '';
  bool _ilkNickIsteniyor = false;
  int enYuksekPuan = 0;
  int toplamPuan = 0;
  int aktifMenu = 0;

  final List<String> avatarlar = ['🦊', '🐼', '🐯', '🦁', '🐸', '🐵', '🐻', '🐨'];
  static const Color mor = Color(0xFF8B35FF);
  static const Color koyuMor = Color(0xFF17063D);
  static const Color altin = Color(0xFFFFC928);

  final List<Map<String, dynamic>> menu = const [
    {'title': 'Ana Menü', 'icon': Icons.home_rounded},
    {'title': 'Oyuna Başla', 'icon': Icons.sports_esports_rounded},
    {'title': 'Bölümler (Şehirler)', 'icon': Icons.location_on_rounded},
    {'title': 'Profilim', 'icon': Icons.person_rounded},
    {'title': 'Başarılarım', 'icon': Icons.emoji_events_rounded},
    {'title': 'Arkadaşlarım', 'icon': Icons.groups_rounded},
    {'title': 'Sıralama', 'icon': Icons.leaderboard_rounded},
    {'title': 'Günlük Ödül', 'icon': Icons.card_giftcard_rounded},
    {'title': 'Ayarlar', 'icon': Icons.settings_rounded},
    {'title': 'Yardım', 'icon': Icons.help_rounded},
  ];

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
      playerId = prefs.getString('playerId') ?? '';
      avatar = prefs.getString('oyuncuAvatar') ?? '🦊';
      enYuksekPuan = prefs.getInt('enYuksekPuan') ?? 0;
      toplamPuan = prefs.getInt('toplamPuan') ?? enYuksekPuan;
    });
    if ((oyuncuAdi == 'Oyuncu' || playerId.isEmpty) && mounted && !_ilkNickIsteniyor) {
      _ilkNickIsteniyor = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _profilDuzenle(ilkKayit: true);
      });
    }
  }

  String _yeniPlayerId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final h = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '\${h.substring(0,8)}-\${h.substring(8,12)}-\${h.substring(12,16)}-\${h.substring(16,20)}-\${h.substring(20)}';
  }

  Future<bool> _nickKaydet(String girilenNick) async {
    final prefs = await SharedPreferences.getInstance();
    if (playerId.isEmpty) playerId = _yeniPlayerId();
    final nick = girilenNick.trim();
    final key = nick.toLowerCase();
    try {
      final mevcut = await Supabase.instance.client
          .from('player_nicknames')
          .select('player_id')
          .eq('nickname_normalized', key)
          .maybeSingle();
      if (mevcut != null && mevcut['player_id'] != playerId) return false;
      if (mevcut == null) {
        await Supabase.instance.client.from('player_nicknames').insert({
          'nickname': nick,
          'nickname_normalized': key,
          'player_id': playerId,
        });
      } else {
        await Supabase.instance.client
            .from('player_nicknames')
            .update({'nickname': nick})
            .eq('nickname_normalized', key)
            .eq('player_id', playerId);
      }
      await prefs.setString('playerId', playerId);
      await prefs.setString('oyuncuAdi', nick);
      return true;
    } on PostgrestException catch (e) {
      if (e.code == '23505') return false;
      rethrow;
    }
  }

  Future<void> _profilDuzenle({bool ilkKayit = false}) async {
    final controller = TextEditingController(text: oyuncuAdi == 'Oyuncu' ? '' : oyuncuAdi);
    String secilenAvatar = avatar;
    final sonuc = await showDialog<bool>(
      context: context,
      barrierDismissible: !ilkKayit,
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
                        color: secilenAvatar == item ? mor : Colors.transparent,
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
                  labelText: 'Kullanıcı nick name’in',
                  hintText: 'Benzersiz bir takma ad yaz',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 6),
              const Text('Gerçek adını kullanmak zorunda değilsin.',
                  style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          actions: [
            if (!ilkKayit) TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().length >= 3) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Profili kaydet'),
            ),
          ],
        ),
      ),
    );

    if (sonuc == true && controller.text.trim().isNotEmpty) {
      try {
        final kaydedildi = await _nickKaydet(controller.text);
        if (!mounted) return;
        if (!kaydedildi) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bu nick name zaten alınmış. Başka bir isim dene.')),
          );
          controller.dispose();
          await _profilDuzenle(ilkKayit: ilkKayit);
          return;
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('oyuncuAvatar', secilenAvatar);
        if (!mounted) return;
        setState(() {
          oyuncuAdi = controller.text.trim();
          avatar = secilenAvatar;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nick name kaydedilemedi. İnternet bağlantını kontrol et.')),
          );
        }
      }
    }
    controller.dispose();
  }

  void _oyunaBasla() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OyunSayfasi()),
    );
  }

  void _menuSec(int index) {
    // Oyun yalnızca ana ekrandaki büyük "OYUNA BAŞLA" düğmesinden açılır.
    // Menüdeki "Oyuna Başla" kısayolu oyuncuyu ana ekrana geri getirir.
    if (index == 1) {
      setState(() => aktifMenu = 0);
      return;
    }
    if (index == 6) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi()));
      return;
    }
    if (index == 7) {
      _bilgiDialog('Günlük ödül', 'Günlük ödül ve hediye sistemi hazırlanıyor. Bu alan etkinleştirildiğinde ödüllerini buradan toplayabileceksin.');
      return;
    }
    setState(() => aktifMenu = index);
  }

  void _bilgiDialog(String baslik, String metin) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(baslik),
        content: Text(metin),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Widget _yanMenu({required bool dar}) {
    return Container(
      width: dar ? 76 : 218,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF26065D), Color(0xFF13052F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(right: BorderSide(color: Color(0xFF7130B9), width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 22),
          const _KelimeYoluLogo(compact: false),
          const SizedBox(height: 26),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final secili = aktifMenu == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Material(
                    color: secili ? const Color(0xFF8A20E8) : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => _menuSec(index),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: dar ? 0 : 12, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: secili ? Border.all(color: const Color(0xFFE98BFF), width: 1.4) : null,
                          boxShadow: secili
                              ? [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.35), blurRadius: 13)]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: dar ? MainAxisAlignment.center : MainAxisAlignment.start,
                          children: [
                            Icon(menu[index]['icon'] as IconData, color: Colors.white, size: 22),
                            if (!dar) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  menu[index]['title'] as String,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: secili ? FontWeight.w900 : FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (!dar)
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFBDA0E8), fontSize: 10)),
            ),
        ],
      ),
    );
  }

  Widget _ustProfil() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobil = constraints.maxWidth < 680;
        final profil = InkWell(
          onTap: _profilDuzenle,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6420A8), Color(0xFF35106F)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF9D42E9)),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFE7A3),
                    border: Border.all(color: const Color(0xFFFF65E5), width: 3),
                  ),
                  child: Center(child: Text(avatar, style: const TextStyle(fontSize: 33))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Merhaba,', style: TextStyle(color: Color(0xFFD9BFFF), fontSize: 12)),
                      Text(oyuncuAdi, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      const _MiniEtiket(icon: Icons.star_rounded, label: 'Seviye 4'),
                    ],
                  ),
                ),
                const Icon(Icons.edit_rounded, color: Colors.white70),
              ],
            ),
          ),
        );
        final sayaclar = Row(
          mainAxisAlignment: mobil ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            _ustSayac(Icons.star_rounded, '$toplamPuan', const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            _ustSayac(Icons.diamond_rounded, '0', const Color(0xFFFF65DC)),
            const SizedBox(width: 8),
            _ustIcon(Icons.notifications_none_rounded, () => _bilgiDialog('Bildirimler', 'Yeni bildirimlerin burada görünecek.')),
            const SizedBox(width: 8),
            _ustIcon(Icons.settings_rounded, () => _menuSec(8)),
          ],
        );
        if (mobil) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [profil, const SizedBox(height: 10), sayaclar],
          );
        }
        return Row(
          children: [
            Expanded(child: profil),
            const SizedBox(width: 12),
            sayaclar,
          ],
        );
      },
    );
  }

  Widget _ustSayac(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2B0A59),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB52BFF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _ustIcon(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF40117C),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 42, height: 42, child: Icon(icon, color: Colors.white)),
      ),
    );
  }

  Widget _anaIcerik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ustProfil(),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0xFFB82EFF), width: 1.5),
            gradient: const LinearGradient(
              colors: [Color(0xFF5B10C6), Color(0xFF250C65), Color(0xFF101B75)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.20), blurRadius: 24)],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const _KelimeYoluLogo(compact: true),
                    const SizedBox(height: 10),
                    const Text('Harfleri keşfet, kelimelerin gücünü göster!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _HarfBalonu(),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _bolumKarti(),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, box) {
            final count = box.maxWidth > 850 ? 4 : (box.maxWidth > 510 ? 2 : 2);
            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: box.maxWidth > 850 ? 1.55 : 1.45,
              children: [
                _kisayol('Skor Tablosu', Icons.bar_chart_rounded, const [Color(0xFF09B9FF), Color(0xFF086DE2)], () => _menuSec(6)),
                _kisayol('Liderler', Icons.emoji_events_rounded, const [Color(0xFFFF3DAF), Color(0xFFB51EE5)], () => _menuSec(6)),
                _kisayol('Başarılarım', Icons.military_tech_rounded, const [Color(0xFF08D7A2), Color(0xFF008B83)], () => _menuSec(4)),
                _kisayol('Arkadaşlarım', Icons.groups_rounded, const [Color(0xFF9A39FF), Color(0xFF5411D7)], () => _menuSec(5)),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final dar = box.maxWidth < 720;
            final cards = [
              _ozetKarti(),
              _basariKarti(),
              _arkadasKarti(),
            ];
            if (dar) {
              return Column(
                children: cards.map((card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(width: double.infinity, child: card),
                )).toList(),
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cards.map((card) => Expanded(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: card),
              )).toList(),
            );
          },
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF7714D7), Color(0xFF3A0C87)]),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFED4CFF), width: 1.5),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD22E), size: 28),
              SizedBox(width: 12),
              Flexible(
                child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              SizedBox(width: 8),
              Icon(Icons.location_on_rounded, color: Color(0xFFFFD22E)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bolumKarti() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(colors: [Color(0xFF7D16C9), Color(0xFF320B79)]),
        border: Border.all(color: const Color(0xFFCE42FF), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.22), blurRadius: 18)],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final yatay = box.maxWidth > 570;
          final gorsel = Container(
            height: yatay ? 190 : 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB36B), Color(0xFFB84A99), Color(0xFF3B4CB2), Color(0xFF132C68)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                const Positioned(right: 18, top: 10, child: Icon(Icons.mosque_rounded, color: Color(0xFFFFE7B3), size: 76)),
                const Positioned(left: 22, top: 24, child: Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFE7A3), size: 34)),
                const Positioned(left: 16, bottom: 12, child: Icon(Icons.water_rounded, color: Color(0xFF7BE4FF), size: 64)),
                Positioned(
                  left: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('ADANA', style: TextStyle(color: Colors.white, fontSize: 33, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 8)])),
                      Text('Tarih, kültür, lezzet ve daha fazlası…',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 13,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: const Color(0xFF6B0BAA), borderRadius: BorderRadius.circular(20)),
                    child: const Text('📍  1. BÖLÜM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          );
          final ilerleme = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Bölüm ilerlemesi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text('0 / 20 Seviye', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: const LinearProgressIndicator(
                  value: 0,
                  minHeight: 12,
                  backgroundColor: Color(0xFF17043F),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: const [
                  Icon(Icons.star_rounded, color: Color(0xFFFFD42A), size: 28),
                  SizedBox(width: 7),
                  Expanded(child: Text('Kazanılan yıldızlar', style: TextStyle(color: Colors.white))),
                  Text('0', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 17),
              SizedBox(
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _oyunaBasla,
                  icon: const Icon(Icons.play_arrow_rounded, size: 30),
                  label: const Text('OYUNA BAŞLA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC400),
                    foregroundColor: const Color(0xFF32105E),
                    elevation: 8,
                    shadowColor: const Color(0xFFFFC400),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
          );
          return yatay
              ? Row(children: [Expanded(flex: 5, child: gorsel), const SizedBox(width: 16), Expanded(flex: 4, child: ilerleme)])
              : Column(children: [gorsel, const SizedBox(height: 15), ilerleme]);
        },
      ),
    );
  }

  Widget _kisayol(String title, IconData icon, List<Color> colors, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
            boxShadow: [BoxShadow(color: colors.last.withOpacity(0.25), blurRadius: 13, offset: const Offset(0, 5))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(title, textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A0A62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8E2BD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _ozetKarti() {
    return _panel('Profil özeti', Icons.person_rounded, Column(
      children: [
        _istatistikSatiri(Icons.star_rounded, 'Seviye', '4'),
        _istatistikSatiri(Icons.emoji_events_rounded, 'En yüksek puan', '$enYuksekPuan'),
        _istatistikSatiri(Icons.sports_esports_rounded, 'Oynanan bölüm', '1'),
        _istatistikSatiri(Icons.flag_rounded, 'Tamamlanan seviye', '0'),
        _istatistikSatiri(Icons.bar_chart_rounded, 'Toplam puan', '$toplamPuan'),
      ],
    ));
  }

  Widget _istatistikSatiri(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD42A), size: 19),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _basariKarti() {
    return _panel('Başarılarım', Icons.military_tech_rounded, Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _Rozet(icon: Icons.workspace_premium_rounded, color: Color(0xFFFFB900)),
            _Rozet(icon: Icons.menu_book_rounded, color: Color(0xFF36BFFF)),
            _Rozet(icon: Icons.track_changes_rounded, color: Color(0xFFFF42C8)),
          ],
        ),
        const SizedBox(height: 15),
        const Text('Başarı rozetleri oyun ilerledikçe açılacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 10),
        const LinearProgressIndicator(
          value: 0,
          minHeight: 8,
          backgroundColor: Color(0xFF17043F),
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
        ),
      ],
    ));
  }

  Widget _arkadasKarti() {
    return _panel('Arkadaşlarım', Icons.groups_rounded, Column(
      children: [
        const Icon(Icons.people_alt_rounded, color: Color(0xFFDAA5FF), size: 40),
        const SizedBox(height: 8),
        const Text('Arkadaş listen henüz boş.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        const Text('Arkadaş ekleme ve çevrimiçi rakip sistemi yakında burada olacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _bilgiDialog('Arkadaşlarım', 'Arkadaş ekleme, istek gönderme ve arkadaşlarınla yarışma özellikleri sonraki geliştirme aşamasında eklenecek.'),
          child: const Text('Arkadaşları keşfet'),
        ),
      ],
    ));
  }

  Widget _bolumlerSayfasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Şehir bölümleri', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Türkiye’yi kelimelerle keşfet. Her şehir 20 seviyeden oluşacak.',
            style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        _bolumKarti(),
        const SizedBox(height: 14),
        _panel('Sıradaki şehirler', Icons.map_rounded, const Column(
          children: [
            _SehirSatiri(sehir: 'Ankara', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'İzmir', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'Bursa', durum: 'Kilitli'),
          ],
        )),
      ],
    );
  }

  Widget _profilSayfasi() {
    return _panel('Oyuncu profilim', Icons.person_rounded, Column(
      children: [
        CircleAvatar(radius: 43, backgroundColor: const Color(0xFFFFE7A3), child: Text(avatar, style: const TextStyle(fontSize: 45))),
        const SizedBox(height: 10),
        Text(oyuncuAdi, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('En yüksek puan: $enYuksekPuan', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: _profilDuzenle, icon: const Icon(Icons.edit), label: const Text('Profili düzenle')),
      ],
    ));
  }

  Widget _bolumIcerigi() {
    switch (aktifMenu) {
      case 2:
        return _bolumlerSayfasi();
      case 3:
        return _profilSayfasi();
      case 4:
        return _basariKarti();
      case 5:
        return _arkadasKarti();
      case 8:
        return _panel('Ayarlar', Icons.settings_rounded, Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.volume_up_rounded, color: Colors.white),
              title: const Text('Ses ayarları'),
              subtitle: const Text('Ses seçenekleri sonraki aşamada eklenecek.'),
              onTap: () => _bilgiDialog('Ses ayarları', 'Ses açma ve kapatma kontrolü sonraki aşamada eklenecek.'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout_rounded, color: Colors.white),
              title: const Text('Çıkış yap'),
              onTap: () => Supabase.instance.client.auth.signOut(),
            ),
          ],
        ));
      case 9:
        return _panel('Yardım', Icons.help_rounded, const Text(
          'Harfleri seçerek gizli kelimeyi bul. Doğru cevaplarla puan kazan. Şehir bölümlerini tamamlayarak yeni şehirlerin kilidini aç.',
          style: TextStyle(color: Colors.white),
        ));
      default:
        return _anaIcerik();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: koyuMor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final genis = constraints.maxWidth >= 900;
            final dar = constraints.maxWidth < 520;
            return Row(
              children: [
                if (genis) _yanMenu(dar: false),
                Expanded(
                  child: Column(
                    children: [
                      if (!genis)
                        Container(
                          height: 66,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xFF26065D), Color(0xFF13052F)]),
                          ),
                          child: Row(
                            children: [
                              const _KelimeYoluLogo(compact: true),
                              const Spacer(),
                              _ustIcon(Icons.menu_rounded, () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  backgroundColor: const Color(0xFF22064E),
                                  builder: (sheetContext) => SafeArea(
                                    child: ListView(
                                      shrinkWrap: true,
                                      children: List.generate(menu.length, (index) => ListTile(
                                        leading: Icon(menu[index]['icon'] as IconData, color: Colors.white),
                                        title: Text(menu[index]['title'] as String, style: const TextStyle(color: Colors.white)),
                                        onTap: () {
                                          Navigator.pop(sheetContext);
                                          _menuSec(index);
                                        },
                                      )),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF26075C), Color(0xFF170640), Color(0xFF10052F)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(dar ? 13 : 22),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1120),
                                child: _bolumIcerigi(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width < 900
          ? Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1B0643),
                border: Border(top: BorderSide(color: Color(0xFF7130B9))),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _altMenu(Icons.home_rounded, 'Ana Menü', 0),
                    _altMenu(Icons.sports_esports_rounded, 'Oyna', 1),
                    _altMenu(Icons.map_rounded, 'Şehirler', 2),
                    _altMenu(Icons.person_rounded, 'Profil', 3),
                    _altMenu(Icons.groups_rounded, 'Arkadaş', 5),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _altMenu(IconData icon, String label, int index) {
    final secili = aktifMenu == index;
    return InkWell(
      onTap: () => _menuSec(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: secili ? const Color(0xFFFFD42A) : Colors.white70, size: 21),
            Text(label, style: TextStyle(color: secili ? const Color(0xFFFFD42A) : Colors.white70, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

class _KelimeYoluLogo extends StatelessWidget {
  final bool compact;
  const _KelimeYoluLogo({required this.compact});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 24.0 : 33.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LogoTile(letter: 'K', color: const Color(0xFFFFC928), angle: -0.12),
            const SizedBox(width: 3),
            _LogoTile(letter: 'E', color: const Color(0xFF21D4FD), angle: 0.08),
            const SizedBox(width: 3),
            _LogoTile(letter: 'L', color: const Color(0xFFFF8A24), angle: -0.06),
          ],
        ),
        const SizedBox(height: 5),
        Text('KELİME', style: TextStyle(color: Colors.white, fontSize: size, height: 0.95, fontWeight: FontWeight.w900)),
        Text('YOLU', style: TextStyle(color: const Color(0xFFFFD42A), fontSize: size, height: 1, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _MiniEtiket extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniEtiket({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF8D20E8), borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: const Color(0xFFFFD42A), size: 14),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
      ]),
    );
  }
}

class _HarfBalonu extends StatelessWidget {
  const _HarfBalonu();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 125,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF28DFFF), width: 2),
              boxShadow: [BoxShadow(color: const Color(0xFF1B9FFF).withOpacity(0.4), blurRadius: 18)],
            ),
          ),
          const Positioned(top: 0, right: 36, child: _HarfKarti(harf: 'A', renk: Color(0xFFB52DFF), boyut: 55)),
          const Positioned(left: 5, bottom: 15, child: _HarfKarti(harf: 'B', renk: Color(0xFF4930FF), boyut: 37)),
          const Positioned(right: 4, bottom: 10, child: _HarfKarti(harf: 'C', renk: Color(0xFF00B889), boyut: 35)),
          const Positioned(left: 14, top: 7, child: Icon(Icons.auto_awesome, color: Color(0xFFFFD42A), size: 18)),
        ],
      ),
    );
  }
}

class _HarfKarti extends StatelessWidget {
  final String harf;
  final Color renk;
  final double boyut;
  const _HarfKarti({required this.harf, required this.renk, required this.boyut});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [renk, renk.withOpacity(0.72)]),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [BoxShadow(color: renk.withOpacity(0.5), blurRadius: 12)],
      ),
      child: Center(child: Text(harf, style: TextStyle(color: Colors.white, fontSize: boyut * 0.55, fontWeight: FontWeight.w900))),
    );
  }
}

class _Rozet extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Rozet({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 58,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color, width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 10)],
      ),
      child: Icon(icon, color: color, size: 32),
    );
  }
}

class _SehirSatiri extends StatelessWidget {
  final String sehir;
  final String durum;
  const _SehirSatiri({required this.sehir, required this.durum});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.lock_rounded, color: Color(0xFFBCA5DA)),
      title: Text(sehir, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      trailing: Text(durum, style: const TextStyle(color: Colors.white54, fontSize: 12)),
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
  int yildizlar = 0;
  final Set<String> kazanilanBonusKelimeler = {};

  // Her bölümde yalnızca sözlükte tanımlı, anlamlı anagramlar bonus verir.
  static const Map<String, Set<String>> bonusKelimeler = {
    'ELMA': {'AMEL'},
    'MASA': {'ASMA'},
    'DENİZ': {'ZİNDE'},
    'KİTAP': {'PATİK'},
  };

  String get cevap => kelimeler[seviye];

  @override
  void initState() {
    super.initState();
    yeniSeviye();
    enYuksekPuaniYukle();
    yildizlariYukle();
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



  



  Future<void> yildizlariYukle() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      yildizlar = prefs.getInt('kelimeYoluYildizlar') ?? 0;
      kazanilanBonusKelimeler
        ..clear()
        ..addAll(prefs.getStringList('kelimeYoluBonusKelimeler') ?? []);
    });
  }

  Future<void> yildizlariKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('kelimeYoluYildizlar', yildizlar);
    await prefs.setStringList('kelimeYoluBonusKelimeler', kazanilanBonusKelimeler.toList());
  }

  void ipucuKullan() {
    if (yildizlar < 1) {
      setState(() => mesaj = 'İpucu için en az 1 yıldızın olmalı.');
      return;
    }
    if (dogruCevap || secilenler.length >= cevap.length) return;

    final siradakiHarf = cevap[secilenler.length];
    var harfIndex = -1;
    for (var i = 0; i < harfler.length; i++) {
      if (harfler[i] == siradakiHarf && !secilenler.contains(i)) {
        harfIndex = i;
        break;
      }
    }
    if (harfIndex == -1) return;

    setState(() {
      yildizlar--;
      secilenler.add(harfIndex);
      mesaj = 'Bir harf açıldı. ⭐';
    });
    yildizlariKaydet();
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

 
Future<void> kontrolEt() async {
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
    final bonuslar = bonusKelimeler[cevap] ?? <String>{};
    final bonusAnahtari = '$seviye:$bulunanKelime';
    final bonusGecerli = bonuslar.contains(bulunanKelime);

    setState(() {
      if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
        yildizlar++;
        kazanilanBonusKelimeler.add(bonusAnahtari);
        mesaj = 'Harika! "$bulunanKelime" anlamlı bir ek kelime. +1 yıldız kazandın! ⭐';
      } else if (bonusGecerli) {
        mesaj = 'Bu ek kelime için yıldızını zaten kazandın.';
      } else {
        mesaj = '';
      }
      secilenler.clear();
    });
    if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
      await yildizlariKaydet();
    } else if (bonusGecerli) {
      await yildizlariKaydet();
    }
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
                  Row(
                    children: [
                      Text(
                        '⭐ $yildizlar',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFFFFC928),
                        ),
                      ),
                      const SizedBox(width: 14),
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
              else ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: yildizlar > 0 ? ipucuKullan : null,
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: Text('İPUCU KULLAN (⭐ 1)  •  Bakiye: $yildizlar'),
                  ),
                ),
                const SizedBox(height: 8),
                if (secilenler.isNotEmpty &&
                    secilenler.map((index) => harfler[index]).join() != cevap &&
                    cevap.startsWith(
                      secilenler.map((index) => harfler[index]).join(),
                    ))
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Kısmen doğru',
                      style: TextStyle(
                        color: Color(0xFF22D3EE),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: kontrolEt,
                    child: const Text('KELİMEYİ KONTROL ET'),
                  ),
                ),
              ],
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
).hasMatch(nick)) {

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
  String playerId = '';
  bool _ilkNickIsteniyor = false;
  int enYuksekPuan = 0;
  int toplamPuan = 0;
  int aktifMenu = 0;

  final List<String> avatarlar = ['🦊', '🐼', '🐯', '🦁', '🐸', '🐵', '🐻', '🐨'];
  static const Color mor = Color(0xFF8B35FF);
  static const Color koyuMor = Color(0xFF17063D);
  static const Color altin = Color(0xFFFFC928);

  final List<Map<String, dynamic>> menu = const [
    {'title': 'Ana Menü', 'icon': Icons.home_rounded},
    {'title': 'Oyuna Başla', 'icon': Icons.sports_esports_rounded},
    {'title': 'Bölümler (Şehirler)', 'icon': Icons.location_on_rounded},
    {'title': 'Profilim', 'icon': Icons.person_rounded},
    {'title': 'Başarılarım', 'icon': Icons.emoji_events_rounded},
    {'title': 'Arkadaşlarım', 'icon': Icons.groups_rounded},
    {'title': 'Sıralama', 'icon': Icons.leaderboard_rounded},
    {'title': 'Günlük Ödül', 'icon': Icons.card_giftcard_rounded},
    {'title': 'Ayarlar', 'icon': Icons.settings_rounded},
    {'title': 'Yardım', 'icon': Icons.help_rounded},
  ];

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
      playerId = prefs.getString('playerId') ?? '';
      avatar = prefs.getString('oyuncuAvatar') ?? '🦊';
      enYuksekPuan = prefs.getInt('enYuksekPuan') ?? 0;
      toplamPuan = prefs.getInt('toplamPuan') ?? enYuksekPuan;
    });
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final profile = await Supabase.instance.client
            .from('player_profiles')
            .select('nickname, avatar')
            .eq('user_id', user.id)
            .maybeSingle();
        if (profile != null && mounted) {
          setState(() {
            oyuncuAdi = profile['nickname'] as String;
            avatar = (profile['avatar'] as String?) ?? '🦊';
            playerId = user.id;
          });
          await prefs.setString('oyuncuAdi', oyuncuAdi);
          await prefs.setString('playerId', user.id);
          await prefs.setString('oyuncuAvatar', avatar);
        }
      } catch (e) {
        debugPrint('Profil yüklenemedi: $e');
      }
    }
  }

  Future<void> _profilDuzenle() async {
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
                        color: secilenAvatar == item ? mor : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(child: Text(item, style: const TextStyle(fontSize: 27))),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 12),
              Text('Nickname: $oyuncuAdi',
                  style: const TextStyle(color: Colors.white70)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Profili kaydet'),
            ),
          ],
        ),
      ),
    );

    if (sonuc == true) {
      try {
        final user = Supabase.instance.client.auth.currentUser;
        if (user == null) return;
        await Supabase.instance.client
            .from('player_profiles')
            .update({'avatar': secilenAvatar})
            .eq('user_id', user.id);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('oyuncuAvatar', secilenAvatar);
        if (!mounted) return;
        setState(() => avatar = secilenAvatar);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil güncellenemedi. Tekrar dene.')),
          );
        }
      }
    }
  }

  void _oyunaBasla() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OyunSayfasi()),
    );
  }

  void _menuSec(int index) {
    // Oyun yalnızca ana ekrandaki büyük "OYUNA BAŞLA" düğmesinden açılır.
    // Menüdeki "Oyuna Başla" kısayolu oyuncuyu ana ekrana geri getirir.
    if (index == 1) {
      setState(() => aktifMenu = 0);
      return;
    }
    if (index == 6) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi()));
      return;
    }
    if (index == 7) {
      _bilgiDialog('Günlük ödül', 'Günlük ödül ve hediye sistemi hazırlanıyor. Bu alan etkinleştirildiğinde ödüllerini buradan toplayabileceksin.');
      return;
    }
    setState(() => aktifMenu = index);
  }

  void _bilgiDialog(String baslik, String metin) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(baslik),
        content: Text(metin),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Widget _yanMenu({required bool dar}) {
    return Container(
      width: dar ? 76 : 218,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF26065D), Color(0xFF13052F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(right: BorderSide(color: Color(0xFF7130B9), width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 22),
          const _KelimeYoluLogo(compact: false),
          const SizedBox(height: 26),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final secili = aktifMenu == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Material(
                    color: secili ? const Color(0xFF8A20E8) : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => _menuSec(index),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: dar ? 0 : 12, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: secili ? Border.all(color: const Color(0xFFE98BFF), width: 1.4) : null,
                          boxShadow: secili
                              ? [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.35), blurRadius: 13)]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: dar ? MainAxisAlignment.center : MainAxisAlignment.start,
                          children: [
                            Icon(menu[index]['icon'] as IconData, color: Colors.white, size: 22),
                            if (!dar) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  menu[index]['title'] as String,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: secili ? FontWeight.w900 : FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (!dar)
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFBDA0E8), fontSize: 10)),
            ),
        ],
      ),
    );
  }

  Widget _ustProfil() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobil = constraints.maxWidth < 680;
        final profil = InkWell(
          onTap: _profilDuzenle,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6420A8), Color(0xFF35106F)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF9D42E9)),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFE7A3),
                    border: Border.all(color: const Color(0xFFFF65E5), width: 3),
                  ),
                  child: Center(child: Text(avatar, style: const TextStyle(fontSize: 33))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Merhaba,', style: TextStyle(color: Color(0xFFD9BFFF), fontSize: 12)),
                      Text(oyuncuAdi, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      const _MiniEtiket(icon: Icons.star_rounded, label: 'Seviye 4'),
                    ],
                  ),
                ),
                const Icon(Icons.edit_rounded, color: Colors.white70),
              ],
            ),
          ),
        );
        final sayaclar = Row(
          mainAxisAlignment: mobil ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            _ustSayac(Icons.star_rounded, '$toplamPuan', const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            _ustSayac(Icons.diamond_rounded, '0', const Color(0xFFFF65DC)),
            const SizedBox(width: 8),
            _ustIcon(Icons.notifications_none_rounded, () => _bilgiDialog('Bildirimler', 'Yeni bildirimlerin burada görünecek.')),
            const SizedBox(width: 8),
            _ustIcon(Icons.settings_rounded, () => _menuSec(8)),
          ],
        );
        if (mobil) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [profil, const SizedBox(height: 10), sayaclar],
          );
        }
        return Row(
          children: [
            Expanded(child: profil),
            const SizedBox(width: 12),
            sayaclar,
          ],
        );
      },
    );
  }

  Widget _ustSayac(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2B0A59),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB52BFF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _ustIcon(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF40117C),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 42, height: 42, child: Icon(icon, color: Colors.white)),
      ),
    );
  }

  Widget _anaIcerik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ustProfil(),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0xFFB82EFF), width: 1.5),
            gradient: const LinearGradient(
              colors: [Color(0xFF5B10C6), Color(0xFF250C65), Color(0xFF101B75)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.20), blurRadius: 24)],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const _KelimeYoluLogo(compact: true),
                    const SizedBox(height: 10),
                    const Text('Harfleri keşfet, kelimelerin gücünü göster!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _HarfBalonu(),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _bolumKarti(),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, box) {
            final count = box.maxWidth > 850 ? 4 : (box.maxWidth > 510 ? 2 : 2);
            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: box.maxWidth > 850 ? 1.55 : 1.45,
              children: [
                _kisayol('Skor Tablosu', Icons.bar_chart_rounded, const [Color(0xFF09B9FF), Color(0xFF086DE2)], () => _menuSec(6)),
                _kisayol('Liderler', Icons.emoji_events_rounded, const [Color(0xFFFF3DAF), Color(0xFFB51EE5)], () => _menuSec(6)),
                _kisayol('Başarılarım', Icons.military_tech_rounded, const [Color(0xFF08D7A2), Color(0xFF008B83)], () => _menuSec(4)),
                _kisayol('Arkadaşlarım', Icons.groups_rounded, const [Color(0xFF9A39FF), Color(0xFF5411D7)], () => _menuSec(5)),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final dar = box.maxWidth < 720;
            final cards = [
              _ozetKarti(),
              _basariKarti(),
              _arkadasKarti(),
            ];
            if (dar) {
              return Column(
                children: cards.map((card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(width: double.infinity, child: card),
                )).toList(),
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cards.map((card) => Expanded(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: card),
              )).toList(),
            );
          },
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF7714D7), Color(0xFF3A0C87)]),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFED4CFF), width: 1.5),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD22E), size: 28),
              SizedBox(width: 12),
              Flexible(
                child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              SizedBox(width: 8),
              Icon(Icons.location_on_rounded, color: Color(0xFFFFD22E)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bolumKarti() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(colors: [Color(0xFF7D16C9), Color(0xFF320B79)]),
        border: Border.all(color: const Color(0xFFCE42FF), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.22), blurRadius: 18)],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final yatay = box.maxWidth > 570;
          final gorsel = Container(
            height: yatay ? 190 : 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB36B), Color(0xFFB84A99), Color(0xFF3B4CB2), Color(0xFF132C68)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                const Positioned(right: 18, top: 10, child: Icon(Icons.mosque_rounded, color: Color(0xFFFFE7B3), size: 76)),
                const Positioned(left: 22, top: 24, child: Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFE7A3), size: 34)),
                const Positioned(left: 16, bottom: 12, child: Icon(Icons.water_rounded, color: Color(0xFF7BE4FF), size: 64)),
                Positioned(
                  left: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('ADANA', style: TextStyle(color: Colors.white, fontSize: 33, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 8)])),
                      Text('Tarih, kültür, lezzet ve daha fazlası…',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 13,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: const Color(0xFF6B0BAA), borderRadius: BorderRadius.circular(20)),
                    child: const Text('📍  1. BÖLÜM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          );
          final ilerleme = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Bölüm ilerlemesi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text('0 / 20 Seviye', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: const LinearProgressIndicator(
                  value: 0,
                  minHeight: 12,
                  backgroundColor: Color(0xFF17043F),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: const [
                  Icon(Icons.star_rounded, color: Color(0xFFFFD42A), size: 28),
                  SizedBox(width: 7),
                  Expanded(child: Text('Kazanılan yıldızlar', style: TextStyle(color: Colors.white))),
                  Text('0', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 17),
              SizedBox(
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _oyunaBasla,
                  icon: const Icon(Icons.play_arrow_rounded, size: 30),
                  label: const Text('OYUNA BAŞLA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC400),
                    foregroundColor: const Color(0xFF32105E),
                    elevation: 8,
                    shadowColor: const Color(0xFFFFC400),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
          );
          return yatay
              ? Row(children: [Expanded(flex: 5, child: gorsel), const SizedBox(width: 16), Expanded(flex: 4, child: ilerleme)])
              : Column(children: [gorsel, const SizedBox(height: 15), ilerleme]);
        },
      ),
    );
  }

  Widget _kisayol(String title, IconData icon, List<Color> colors, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
            boxShadow: [BoxShadow(color: colors.last.withOpacity(0.25), blurRadius: 13, offset: const Offset(0, 5))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(title, textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A0A62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8E2BD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _ozetKarti() {
    return _panel('Profil özeti', Icons.person_rounded, Column(
      children: [
        _istatistikSatiri(Icons.star_rounded, 'Seviye', '4'),
        _istatistikSatiri(Icons.emoji_events_rounded, 'En yüksek puan', '$enYuksekPuan'),
        _istatistikSatiri(Icons.sports_esports_rounded, 'Oynanan bölüm', '1'),
        _istatistikSatiri(Icons.flag_rounded, 'Tamamlanan seviye', '0'),
        _istatistikSatiri(Icons.bar_chart_rounded, 'Toplam puan', '$toplamPuan'),
      ],
    ));
  }

  Widget _istatistikSatiri(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD42A), size: 19),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _basariKarti() {
    return _panel('Başarılarım', Icons.military_tech_rounded, Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _Rozet(icon: Icons.workspace_premium_rounded, color: Color(0xFFFFB900)),
            _Rozet(icon: Icons.menu_book_rounded, color: Color(0xFF36BFFF)),
            _Rozet(icon: Icons.track_changes_rounded, color: Color(0xFFFF42C8)),
          ],
        ),
        const SizedBox(height: 15),
        const Text('Başarı rozetleri oyun ilerledikçe açılacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 10),
        const LinearProgressIndicator(
          value: 0,
          minHeight: 8,
          backgroundColor: Color(0xFF17043F),
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
        ),
      ],
    ));
  }

  Widget _arkadasKarti() {
    return _panel('Arkadaşlarım', Icons.groups_rounded, Column(
      children: [
        const Icon(Icons.people_alt_rounded, color: Color(0xFFDAA5FF), size: 40),
        const SizedBox(height: 8),
        const Text('Arkadaş listen henüz boş.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        const Text('Arkadaş ekleme ve çevrimiçi rakip sistemi yakında burada olacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _bilgiDialog('Arkadaşlarım', 'Arkadaş ekleme, istek gönderme ve arkadaşlarınla yarışma özellikleri sonraki geliştirme aşamasında eklenecek.'),
          child: const Text('Arkadaşları keşfet'),
        ),
      ],
    ));
  }

  Widget _bolumlerSayfasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Şehir bölümleri', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Türkiye’yi kelimelerle keşfet. Her şehir 20 seviyeden oluşacak.',
            style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        _bolumKarti(),
        const SizedBox(height: 14),
        _panel('Sıradaki şehirler', Icons.map_rounded, const Column(
          children: [
            _SehirSatiri(sehir: 'Ankara', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'İzmir', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'Bursa', durum: 'Kilitli'),
          ],
        )),
      ],
    );
  }

  Widget _profilSayfasi() {
    return _panel('Oyuncu profilim', Icons.person_rounded, Column(
      children: [
        CircleAvatar(radius: 43, backgroundColor: const Color(0xFFFFE7A3), child: Text(avatar, style: const TextStyle(fontSize: 45))),
        const SizedBox(height: 10),
        Text(oyuncuAdi, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('En yüksek puan: $enYuksekPuan', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: _profilDuzenle, icon: const Icon(Icons.edit), label: const Text('Profili düzenle')),
      ],
    ));
  }

  Widget _bolumIcerigi() {
    switch (aktifMenu) {
      case 2:
        return _bolumlerSayfasi();
      case 3:
        return _profilSayfasi();
      case 4:
        return _basariKarti();
      case 5:
        return _arkadasKarti();
      case 8:
        return _panel('Ayarlar', Icons.settings_rounded, Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.volume_up_rounded, color: Colors.white),
              title: const Text('Ses ayarları'),
              subtitle: const Text('Ses seçenekleri sonraki aşamada eklenecek.'),
              onTap: () => _bilgiDialog('Ses ayarları', 'Ses açma ve kapatma kontrolü sonraki aşamada eklenecek.'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout_rounded, color: Colors.white),
              title: const Text('Çıkış yap'),
              onTap: () => Supabase.instance.client.auth.signOut(),
            ),
          ],
        ));
      case 9:
        return _panel('Yardım', Icons.help_rounded, const Text(
          'Harfleri seçerek gizli kelimeyi bul. Doğru cevaplarla puan kazan. Şehir bölümlerini tamamlayarak yeni şehirlerin kilidini aç.',
          style: TextStyle(color: Colors.white),
        ));
      default:
        return _anaIcerik();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: koyuMor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final genis = constraints.maxWidth >= 900;
            final dar = constraints.maxWidth < 520;
            return Row(
              children: [
                if (genis) _yanMenu(dar: false),
                Expanded(
                  child: Column(
                    children: [
                      if (!genis)
                        Container(
                          height: 66,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xFF26065D), Color(0xFF13052F)]),
                          ),
                          child: Row(
                            children: [
                              const _KelimeYoluLogo(compact: true),
                              const Spacer(),
                              _ustIcon(Icons.menu_rounded, () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  backgroundColor: const Color(0xFF22064E),
                                  builder: (sheetContext) => SafeArea(
                                    child: ListView(
                                      shrinkWrap: true,
                                      children: List.generate(menu.length, (index) => ListTile(
                                        leading: Icon(menu[index]['icon'] as IconData, color: Colors.white),
                                        title: Text(menu[index]['title'] as String, style: const TextStyle(color: Colors.white)),
                                        onTap: () {
                                          Navigator.pop(sheetContext);
                                          _menuSec(index);
                                        },
                                      )),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF26075C), Color(0xFF170640), Color(0xFF10052F)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(dar ? 13 : 22),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1120),
                                child: _bolumIcerigi(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width < 900
          ? Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1B0643),
                border: Border(top: BorderSide(color: Color(0xFF7130B9))),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _altMenu(Icons.home_rounded, 'Ana Menü', 0),
                    _altMenu(Icons.sports_esports_rounded, 'Oyna', 1),
                    _altMenu(Icons.map_rounded, 'Şehirler', 2),
                    _altMenu(Icons.person_rounded, 'Profil', 3),
                    _altMenu(Icons.groups_rounded, 'Arkadaş', 5),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _altMenu(IconData icon, String label, int index) {
    final secili = aktifMenu == index;
    return InkWell(
      onTap: () => _menuSec(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: secili ? const Color(0xFFFFD42A) : Colors.white70, size: 21),
            Text(label, style: TextStyle(color: secili ? const Color(0xFFFFD42A) : Colors.white70, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

class _KelimeYoluLogo extends StatelessWidget {
  final bool compact;
  const _KelimeYoluLogo({required this.compact});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 24.0 : 33.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LogoTile(letter: 'K', color: const Color(0xFFFFC928), angle: -0.12),
            const SizedBox(width: 3),
            _LogoTile(letter: 'E', color: const Color(0xFF21D4FD), angle: 0.08),
            const SizedBox(width: 3),
            _LogoTile(letter: 'L', color: const Color(0xFFFF8A24), angle: -0.06),
          ],
        ),
        const SizedBox(height: 5),
        Text('KELİME', style: TextStyle(color: Colors.white, fontSize: size, height: 0.95, fontWeight: FontWeight.w900)),
        Text('YOLU', style: TextStyle(color: const Color(0xFFFFD42A), fontSize: size, height: 1, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _MiniEtiket extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniEtiket({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF8D20E8), borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: const Color(0xFFFFD42A), size: 14),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
      ]),
    );
  }
}

class _HarfBalonu extends StatelessWidget {
  const _HarfBalonu();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 125,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF28DFFF), width: 2),
              boxShadow: [BoxShadow(color: const Color(0xFF1B9FFF).withOpacity(0.4), blurRadius: 18)],
            ),
          ),
          const Positioned(top: 0, right: 36, child: _HarfKarti(harf: 'A', renk: Color(0xFFB52DFF), boyut: 55)),
          const Positioned(left: 5, bottom: 15, child: _HarfKarti(harf: 'B', renk: Color(0xFF4930FF), boyut: 37)),
          const Positioned(right: 4, bottom: 10, child: _HarfKarti(harf: 'C', renk: Color(0xFF00B889), boyut: 35)),
          const Positioned(left: 14, top: 7, child: Icon(Icons.auto_awesome, color: Color(0xFFFFD42A), size: 18)),
        ],
      ),
    );
  }
}

class _HarfKarti extends StatelessWidget {
  final String harf;
  final Color renk;
  final double boyut;
  const _HarfKarti({required this.harf, required this.renk, required this.boyut});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [renk, renk.withOpacity(0.72)]),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [BoxShadow(color: renk.withOpacity(0.5), blurRadius: 12)],
      ),
      child: Center(child: Text(harf, style: TextStyle(color: Colors.white, fontSize: boyut * 0.55, fontWeight: FontWeight.w900))),
    );
  }
}

class _Rozet extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Rozet({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 58,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color, width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 10)],
      ),
      child: Icon(icon, color: color, size: 32),
    );
  }
}

class _SehirSatiri extends StatelessWidget {
  final String sehir;
  final String durum;
  const _SehirSatiri({required this.sehir, required this.durum});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.lock_rounded, color: Color(0xFFBCA5DA)),
      title: Text(sehir, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      trailing: Text(durum, style: const TextStyle(color: Colors.white54, fontSize: 12)),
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
  int yildizlar = 0;
  final Set<String> kazanilanBonusKelimeler = {};

  // Her bölümde yalnızca sözlükte tanımlı, anlamlı anagramlar bonus verir.
  static const Map<String, Set<String>> bonusKelimeler = {
    'ELMA': {'AMEL'},
    'MASA': {'ASMA'},
    'DENİZ': {'ZİNDE'},
    'KİTAP': {'PATİK'},
  };

  String get cevap => kelimeler[seviye];

  @override
  void initState() {
    super.initState();
    yeniSeviye();
    enYuksekPuaniYukle();
    yildizlariYukle();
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



  



  Future<void> yildizlariYukle() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      yildizlar = prefs.getInt('kelimeYoluYildizlar') ?? 0;
      kazanilanBonusKelimeler
        ..clear()
        ..addAll(prefs.getStringList('kelimeYoluBonusKelimeler') ?? []);
    });
  }

  Future<void> yildizlariKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('kelimeYoluYildizlar', yildizlar);
    await prefs.setStringList('kelimeYoluBonusKelimeler', kazanilanBonusKelimeler.toList());
  }

  void ipucuKullan() {
    if (yildizlar < 1) {
      setState(() => mesaj = 'İpucu için en az 1 yıldızın olmalı.');
      return;
    }
    if (dogruCevap || secilenler.length >= cevap.length) return;

    final siradakiHarf = cevap[secilenler.length];
    var harfIndex = -1;
    for (var i = 0; i < harfler.length; i++) {
      if (harfler[i] == siradakiHarf && !secilenler.contains(i)) {
        harfIndex = i;
        break;
      }
    }
    if (harfIndex == -1) return;

    setState(() {
      yildizlar--;
      secilenler.add(harfIndex);
      mesaj = 'Bir harf açıldı. ⭐';
    });
    yildizlariKaydet();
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

 
Future<void> kontrolEt() async {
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
    final bonuslar = bonusKelimeler[cevap] ?? <String>{};
    final bonusAnahtari = '$seviye:$bulunanKelime';
    final bonusGecerli = bonuslar.contains(bulunanKelime);

    setState(() {
      if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
        yildizlar++;
        kazanilanBonusKelimeler.add(bonusAnahtari);
        mesaj = 'Harika! "$bulunanKelime" anlamlı bir ek kelime. +1 yıldız kazandın! ⭐';
      } else if (bonusGecerli) {
        mesaj = 'Bu ek kelime için yıldızını zaten kazandın.';
      } else {
        mesaj = '';
      }
      secilenler.clear();
    });
    if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
      await yildizlariKaydet();
    } else if (bonusGecerli) {
      await yildizlariKaydet();
    }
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
                  Row(
                    children: [
                      Text(
                        '⭐ $yildizlar',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFFFFC928),
                        ),
                      ),
                      const SizedBox(width: 14),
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
              else ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: yildizlar > 0 ? ipucuKullan : null,
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: Text('İPUCU KULLAN (⭐ 1)  •  Bakiye: $yildizlar'),
                  ),
                ),
                const SizedBox(height: 8),
                if (secilenler.isNotEmpty &&
                    secilenler.map((index) => harfler[index]).join() != cevap &&
                    cevap.startsWith(
                      secilenler.map((index) => harfler[index]).join(),
                    ))
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Kısmen doğru',
                      style: TextStyle(
                        color: Color(0xFF22D3EE),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: kontrolEt,
                    child: const Text('KELİMEYİ KONTROL ET'),
                  ),
                ),
              ],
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
).hasMatch(nick)) {
      setState(() => _hata = 'Nickname 3-18 karakter olmalı; yalnızca İngilizce harf, rakam ve _ kullanabilirsin.');
      return;
    }
    if (sifre.length < 8) {
      setState(() => _hata = 'Şifre en az 8 karakter olmalı.');
      return;
    }

    setState(() { _yukleniyor = true; _hata = null; });
    final client = Supabase.instance.client;
    final email = _hesapEpostasi(nick);
    try {
      if (_kayitModu) {
        final normalized = nick.toLowerCase();
        final existing = await client.from('player_nicknames')
            .select('player_id')
            .eq('nickname_normalized', normalized)
            .maybeSingle();
        if (existing != null) {
          setState(() => _hata = 'Bu nickname zaten kullanılıyor. Başka bir tane seç.');
          return;
        }
        final response = await client.auth.signUp(
          email: email,
          password: sifre,
          data: {'nickname': nick},
        );
        final user = response.user;
        if (user == null) throw Exception('Hesap oluşturulamadı.');
        await client.from('player_nicknames').insert({
          'nickname': nick,
          'nickname_normalized': nick.toLowerCase(),
          'player_id': user.id,
        });
        await client.from('player_profiles').insert({
          'user_id': user.id,
          'nickname': nick,
        });
        if (response.session == null) {
          setState(() => _hata = 'Hesap oluşturuldu. Giriş yapmak için tekrar deneyebilirsin.');
        }
      } else {
        await client.auth.signInWithPassword(email: email, password: sifre);
      }
    } on AuthException catch (e) {
      setState(() => _hata = e.message);
    } on PostgrestException catch (e) {
      setState(() => _hata = e.code == '23505'
          ? 'Bu nickname zaten kullanılıyor.'
          : 'Profil kaydedilemedi: ${e.message}');
    } catch (e) {
      setState(() => _hata = 'İşlem tamamlanamadı. Bilgilerini kontrol edip tekrar dene.');
    } finally {
      if (mounted) setState(() => _yukleniyor = false);
    }
  }

  @override
  void dispose() {
    _nickname.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🧩', style: TextStyle(fontSize: 54)),
                    const SizedBox(height: 8),
                    const Text('KELİME YOLU',
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(_kayitModu ? 'Oyuncu hesabını oluştur' : 'Oyuncu hesabına giriş yap'),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _nickname,
                      textInputAction: TextInputAction.next,
                      maxLength: 18,
                      decoration: const InputDecoration(
                        labelText: 'Nickname',
                        prefixIcon: Icon(Icons.person_outline),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: _sifreGizli,
                      onSubmitted: (_) => _yukleniyor ? null : _gonder(),
                      decoration: InputDecoration(
                        labelText: 'Şifre',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _sifreGizli = !_sifreGizli),
                          icon: Icon(_sifreGizli ? Icons.visibility : Icons.visibility_off),
                        ),
                      ),
                    ),
                    if (_kayitModu)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('Nickname 3-18 karakter, şifre en az 8 karakter olmalı.',
                            style: TextStyle(color: Colors.white60, fontSize: 12)),
                      ),
                    if (_hata != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(_hata!, style: const TextStyle(color: Colors.redAccent),
                            textAlign: TextAlign.center),
                      ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _yukleniyor ? null : _gonder,
                        child: _yukleniyor
                            ? const CircularProgressIndicator()
                            : Text(_kayitModu ? 'KAYIT OL' : 'GİRİŞ YAP'),
                      ),
                    ),
                    TextButton(
                      onPressed: _yukleniyor ? null : () => setState(() {
                        _kayitModu = !_kayitModu;
                        _hata = null;
                      }),
                      child: Text(_kayitModu
                          ? 'Zaten hesabın var mı? Giriş yap'
                          : 'Hesabın yok mu? Kayıt ol'),
                    ),
                  ],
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
  String playerId = '';
  bool _ilkNickIsteniyor = false;
  int enYuksekPuan = 0;
  int toplamPuan = 0;
  int aktifMenu = 0;

  final List<String> avatarlar = ['🦊', '🐼', '🐯', '🦁', '🐸', '🐵', '🐻', '🐨'];
  static const Color mor = Color(0xFF8B35FF);
  static const Color koyuMor = Color(0xFF17063D);
  static const Color altin = Color(0xFFFFC928);

  final List<Map<String, dynamic>> menu = const [
    {'title': 'Ana Menü', 'icon': Icons.home_rounded},
    {'title': 'Oyuna Başla', 'icon': Icons.sports_esports_rounded},
    {'title': 'Bölümler (Şehirler)', 'icon': Icons.location_on_rounded},
    {'title': 'Profilim', 'icon': Icons.person_rounded},
    {'title': 'Başarılarım', 'icon': Icons.emoji_events_rounded},
    {'title': 'Arkadaşlarım', 'icon': Icons.groups_rounded},
    {'title': 'Sıralama', 'icon': Icons.leaderboard_rounded},
    {'title': 'Günlük Ödül', 'icon': Icons.card_giftcard_rounded},
    {'title': 'Ayarlar', 'icon': Icons.settings_rounded},
    {'title': 'Yardım', 'icon': Icons.help_rounded},
  ];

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
      playerId = prefs.getString('playerId') ?? '';
      avatar = prefs.getString('oyuncuAvatar') ?? '🦊';
      enYuksekPuan = prefs.getInt('enYuksekPuan') ?? 0;
      toplamPuan = prefs.getInt('toplamPuan') ?? enYuksekPuan;
    });
    if ((oyuncuAdi == 'Oyuncu' || playerId.isEmpty) && mounted && !_ilkNickIsteniyor) {
      _ilkNickIsteniyor = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _profilDuzenle(ilkKayit: true);
      });
    }
  }

  String _yeniPlayerId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final h = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '\${h.substring(0,8)}-\${h.substring(8,12)}-\${h.substring(12,16)}-\${h.substring(16,20)}-\${h.substring(20)}';
  }

  Future<bool> _nickKaydet(String girilenNick) async {
    final prefs = await SharedPreferences.getInstance();
    if (playerId.isEmpty) playerId = _yeniPlayerId();
    final nick = girilenNick.trim();
    final key = nick.toLowerCase();
    try {
      final mevcut = await Supabase.instance.client
          .from('player_nicknames')
          .select('player_id')
          .eq('nickname_normalized', key)
          .maybeSingle();
      if (mevcut != null && mevcut['player_id'] != playerId) return false;
      if (mevcut == null) {
        await Supabase.instance.client.from('player_nicknames').insert({
          'nickname': nick,
          'nickname_normalized': key,
          'player_id': playerId,
        });
      } else {
        await Supabase.instance.client
            .from('player_nicknames')
            .update({'nickname': nick})
            .eq('nickname_normalized', key)
            .eq('player_id', playerId);
      }
      await prefs.setString('playerId', playerId);
      await prefs.setString('oyuncuAdi', nick);
      return true;
    } on PostgrestException catch (e) {
      if (e.code == '23505') return false;
      rethrow;
    }
  }

  Future<void> _profilDuzenle({bool ilkKayit = false}) async {
    final controller = TextEditingController(text: oyuncuAdi == 'Oyuncu' ? '' : oyuncuAdi);
    String secilenAvatar = avatar;
    final sonuc = await showDialog<bool>(
      context: context,
      barrierDismissible: !ilkKayit,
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
                        color: secilenAvatar == item ? mor : Colors.transparent,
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
                  labelText: 'Kullanıcı nick name’in',
                  hintText: 'Benzersiz bir takma ad yaz',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 6),
              const Text('Gerçek adını kullanmak zorunda değilsin.',
                  style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          actions: [
            if (!ilkKayit) TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().length >= 3) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Profili kaydet'),
            ),
          ],
        ),
      ),
    );

    if (sonuc == true && controller.text.trim().isNotEmpty) {
      try {
        final kaydedildi = await _nickKaydet(controller.text);
        if (!mounted) return;
        if (!kaydedildi) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bu nick name zaten alınmış. Başka bir isim dene.')),
          );
          controller.dispose();
          await _profilDuzenle(ilkKayit: ilkKayit);
          return;
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('oyuncuAvatar', secilenAvatar);
        if (!mounted) return;
        setState(() {
          oyuncuAdi = controller.text.trim();
          avatar = secilenAvatar;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nick name kaydedilemedi. İnternet bağlantını kontrol et.')),
          );
        }
      }
    }
    controller.dispose();
  }

  void _oyunaBasla() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OyunSayfasi()),
    );
  }

  void _menuSec(int index) {
    // Oyun yalnızca ana ekrandaki büyük "OYUNA BAŞLA" düğmesinden açılır.
    // Menüdeki "Oyuna Başla" kısayolu oyuncuyu ana ekrana geri getirir.
    if (index == 1) {
      setState(() => aktifMenu = 0);
      return;
    }
    if (index == 6) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LiderlikTablosuSayfasi()));
      return;
    }
    if (index == 7) {
      _bilgiDialog('Günlük ödül', 'Günlük ödül ve hediye sistemi hazırlanıyor. Bu alan etkinleştirildiğinde ödüllerini buradan toplayabileceksin.');
      return;
    }
    setState(() => aktifMenu = index);
  }

  void _bilgiDialog(String baslik, String metin) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(baslik),
        content: Text(metin),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Widget _yanMenu({required bool dar}) {
    return Container(
      width: dar ? 76 : 218,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF26065D), Color(0xFF13052F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(right: BorderSide(color: Color(0xFF7130B9), width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 22),
          const _KelimeYoluLogo(compact: false),
          const SizedBox(height: 26),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              itemCount: menu.length,
              itemBuilder: (context, index) {
                final secili = aktifMenu == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Material(
                    color: secili ? const Color(0xFF8A20E8) : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => _menuSec(index),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: dar ? 0 : 12, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: secili ? Border.all(color: const Color(0xFFE98BFF), width: 1.4) : null,
                          boxShadow: secili
                              ? [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.35), blurRadius: 13)]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: dar ? MainAxisAlignment.center : MainAxisAlignment.start,
                          children: [
                            Icon(menu[index]['icon'] as IconData, color: Colors.white, size: 22),
                            if (!dar) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  menu[index]['title'] as String,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: secili ? FontWeight.w900 : FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (!dar)
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFBDA0E8), fontSize: 10)),
            ),
        ],
      ),
    );
  }

  Widget _ustProfil() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mobil = constraints.maxWidth < 680;
        final profil = InkWell(
          onTap: _profilDuzenle,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6420A8), Color(0xFF35106F)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF9D42E9)),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFE7A3),
                    border: Border.all(color: const Color(0xFFFF65E5), width: 3),
                  ),
                  child: Center(child: Text(avatar, style: const TextStyle(fontSize: 33))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Merhaba,', style: TextStyle(color: Color(0xFFD9BFFF), fontSize: 12)),
                      Text(oyuncuAdi, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      const _MiniEtiket(icon: Icons.star_rounded, label: 'Seviye 4'),
                    ],
                  ),
                ),
                const Icon(Icons.edit_rounded, color: Colors.white70),
              ],
            ),
          ),
        );
        final sayaclar = Row(
          mainAxisAlignment: mobil ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            _ustSayac(Icons.star_rounded, '$toplamPuan', const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            _ustSayac(Icons.diamond_rounded, '0', const Color(0xFFFF65DC)),
            const SizedBox(width: 8),
            _ustIcon(Icons.notifications_none_rounded, () => _bilgiDialog('Bildirimler', 'Yeni bildirimlerin burada görünecek.')),
            const SizedBox(width: 8),
            _ustIcon(Icons.settings_rounded, () => _menuSec(8)),
          ],
        );
        if (mobil) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [profil, const SizedBox(height: 10), sayaclar],
          );
        }
        return Row(
          children: [
            Expanded(child: profil),
            const SizedBox(width: 12),
            sayaclar,
          ],
        );
      },
    );
  }

  Widget _ustSayac(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2B0A59),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB52BFF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _ustIcon(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF40117C),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 42, height: 42, child: Icon(icon, color: Colors.white)),
      ),
    );
  }

  Widget _anaIcerik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ustProfil(),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0xFFB82EFF), width: 1.5),
            gradient: const LinearGradient(
              colors: [Color(0xFF5B10C6), Color(0xFF250C65), Color(0xFF101B75)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.20), blurRadius: 24)],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const _KelimeYoluLogo(compact: true),
                    const SizedBox(height: 10),
                    const Text('Harfleri keşfet, kelimelerin gücünü göster!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const _HarfBalonu(),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _bolumKarti(),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, box) {
            final count = box.maxWidth > 850 ? 4 : (box.maxWidth > 510 ? 2 : 2);
            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: box.maxWidth > 850 ? 1.55 : 1.45,
              children: [
                _kisayol('Skor Tablosu', Icons.bar_chart_rounded, const [Color(0xFF09B9FF), Color(0xFF086DE2)], () => _menuSec(6)),
                _kisayol('Liderler', Icons.emoji_events_rounded, const [Color(0xFFFF3DAF), Color(0xFFB51EE5)], () => _menuSec(6)),
                _kisayol('Başarılarım', Icons.military_tech_rounded, const [Color(0xFF08D7A2), Color(0xFF008B83)], () => _menuSec(4)),
                _kisayol('Arkadaşlarım', Icons.groups_rounded, const [Color(0xFF9A39FF), Color(0xFF5411D7)], () => _menuSec(5)),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final dar = box.maxWidth < 720;
            final cards = [
              _ozetKarti(),
              _basariKarti(),
              _arkadasKarti(),
            ];
            if (dar) {
              return Column(
                children: cards.map((card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(width: double.infinity, child: card),
                )).toList(),
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cards.map((card) => Expanded(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: card),
              )).toList(),
            );
          },
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF7714D7), Color(0xFF3A0C87)]),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFED4CFF), width: 1.5),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD22E), size: 28),
              SizedBox(width: 12),
              Flexible(
                child: Text('Şehirleri keşfet, kelimelerle Türkiye’yi dolaş!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              SizedBox(width: 8),
              Icon(Icons.location_on_rounded, color: Color(0xFFFFD22E)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bolumKarti() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(colors: [Color(0xFF7D16C9), Color(0xFF320B79)]),
        border: Border.all(color: const Color(0xFFCE42FF), width: 1.5),
        boxShadow: [BoxShadow(color: const Color(0xFFB52BFF).withOpacity(0.22), blurRadius: 18)],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final yatay = box.maxWidth > 570;
          final gorsel = Container(
            height: yatay ? 190 : 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB36B), Color(0xFFB84A99), Color(0xFF3B4CB2), Color(0xFF132C68)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                const Positioned(right: 18, top: 10, child: Icon(Icons.mosque_rounded, color: Color(0xFFFFE7B3), size: 76)),
                const Positioned(left: 22, top: 24, child: Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFE7A3), size: 34)),
                const Positioned(left: 16, bottom: 12, child: Icon(Icons.water_rounded, color: Color(0xFF7BE4FF), size: 64)),
                Positioned(
                  left: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('ADANA', style: TextStyle(color: Colors.white, fontSize: 33, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 8)])),
                      Text('Tarih, kültür, lezzet ve daha fazlası…',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 13,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: const Color(0xFF6B0BAA), borderRadius: BorderRadius.circular(20)),
                    child: const Text('📍  1. BÖLÜM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          );
          final ilerleme = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Bölüm ilerlemesi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  Text('0 / 20 Seviye', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: const LinearProgressIndicator(
                  value: 0,
                  minHeight: 12,
                  backgroundColor: Color(0xFF17043F),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: const [
                  Icon(Icons.star_rounded, color: Color(0xFFFFD42A), size: 28),
                  SizedBox(width: 7),
                  Expanded(child: Text('Kazanılan yıldızlar', style: TextStyle(color: Colors.white))),
                  Text('0', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 17),
              SizedBox(
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _oyunaBasla,
                  icon: const Icon(Icons.play_arrow_rounded, size: 30),
                  label: const Text('OYUNA BAŞLA', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC400),
                    foregroundColor: const Color(0xFF32105E),
                    elevation: 8,
                    shadowColor: const Color(0xFFFFC400),
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ],
          );
          return yatay
              ? Row(children: [Expanded(flex: 5, child: gorsel), const SizedBox(width: 16), Expanded(flex: 4, child: ilerleme)])
              : Column(children: [gorsel, const SizedBox(height: 15), ilerleme]);
        },
      ),
    );
  }

  Widget _kisayol(String title, IconData icon, List<Color> colors, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
            boxShadow: [BoxShadow(color: colors.last.withOpacity(0.25), blurRadius: 13, offset: const Offset(0, 5))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(title, textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel(String title, IconData icon, Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A0A62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8E2BD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFFFFD42A)),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _ozetKarti() {
    return _panel('Profil özeti', Icons.person_rounded, Column(
      children: [
        _istatistikSatiri(Icons.star_rounded, 'Seviye', '4'),
        _istatistikSatiri(Icons.emoji_events_rounded, 'En yüksek puan', '$enYuksekPuan'),
        _istatistikSatiri(Icons.sports_esports_rounded, 'Oynanan bölüm', '1'),
        _istatistikSatiri(Icons.flag_rounded, 'Tamamlanan seviye', '0'),
        _istatistikSatiri(Icons.bar_chart_rounded, 'Toplam puan', '$toplamPuan'),
      ],
    ));
  }

  Widget _istatistikSatiri(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD42A), size: 19),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12))),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _basariKarti() {
    return _panel('Başarılarım', Icons.military_tech_rounded, Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _Rozet(icon: Icons.workspace_premium_rounded, color: Color(0xFFFFB900)),
            _Rozet(icon: Icons.menu_book_rounded, color: Color(0xFF36BFFF)),
            _Rozet(icon: Icons.track_changes_rounded, color: Color(0xFFFF42C8)),
          ],
        ),
        const SizedBox(height: 15),
        const Text('Başarı rozetleri oyun ilerledikçe açılacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 10),
        const LinearProgressIndicator(
          value: 0,
          minHeight: 8,
          backgroundColor: Color(0xFF17043F),
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF12E6A0)),
        ),
      ],
    ));
  }

  Widget _arkadasKarti() {
    return _panel('Arkadaşlarım', Icons.groups_rounded, Column(
      children: [
        const Icon(Icons.people_alt_rounded, color: Color(0xFFDAA5FF), size: 40),
        const SizedBox(height: 8),
        const Text('Arkadaş listen henüz boş.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        const Text('Arkadaş ekleme ve çevrimiçi rakip sistemi yakında burada olacak.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _bilgiDialog('Arkadaşlarım', 'Arkadaş ekleme, istek gönderme ve arkadaşlarınla yarışma özellikleri sonraki geliştirme aşamasında eklenecek.'),
          child: const Text('Arkadaşları keşfet'),
        ),
      ],
    ));
  }

  Widget _bolumlerSayfasi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Şehir bölümleri', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Türkiye’yi kelimelerle keşfet. Her şehir 20 seviyeden oluşacak.',
            style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        _bolumKarti(),
        const SizedBox(height: 14),
        _panel('Sıradaki şehirler', Icons.map_rounded, const Column(
          children: [
            _SehirSatiri(sehir: 'Ankara', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'İzmir', durum: 'Kilitli'),
            _SehirSatiri(sehir: 'Bursa', durum: 'Kilitli'),
          ],
        )),
      ],
    );
  }

  Widget _profilSayfasi() {
    return _panel('Oyuncu profilim', Icons.person_rounded, Column(
      children: [
        CircleAvatar(radius: 43, backgroundColor: const Color(0xFFFFE7A3), child: Text(avatar, style: const TextStyle(fontSize: 45))),
        const SizedBox(height: 10),
        Text(oyuncuAdi, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text('En yüksek puan: $enYuksekPuan', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: _profilDuzenle, icon: const Icon(Icons.edit), label: const Text('Profili düzenle')),
      ],
    ));
  }

  Widget _bolumIcerigi() {
    switch (aktifMenu) {
      case 2:
        return _bolumlerSayfasi();
      case 3:
        return _profilSayfasi();
      case 4:
        return _basariKarti();
      case 5:
        return _arkadasKarti();
      case 8:
        return _panel('Ayarlar', Icons.settings_rounded, Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.volume_up_rounded, color: Colors.white),
              title: const Text('Ses ayarları'),
              subtitle: const Text('Ses seçenekleri sonraki aşamada eklenecek.'),
              onTap: () => _bilgiDialog('Ses ayarları', 'Ses açma ve kapatma kontrolü sonraki aşamada eklenecek.'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout_rounded, color: Colors.white),
              title: const Text('Çıkış yap'),
              onTap: () => Supabase.instance.client.auth.signOut(),
            ),
          ],
        ));
      case 9:
        return _panel('Yardım', Icons.help_rounded, const Text(
          'Harfleri seçerek gizli kelimeyi bul. Doğru cevaplarla puan kazan. Şehir bölümlerini tamamlayarak yeni şehirlerin kilidini aç.',
          style: TextStyle(color: Colors.white),
        ));
      default:
        return _anaIcerik();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: koyuMor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final genis = constraints.maxWidth >= 900;
            final dar = constraints.maxWidth < 520;
            return Row(
              children: [
                if (genis) _yanMenu(dar: false),
                Expanded(
                  child: Column(
                    children: [
                      if (!genis)
                        Container(
                          height: 66,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xFF26065D), Color(0xFF13052F)]),
                          ),
                          child: Row(
                            children: [
                              const _KelimeYoluLogo(compact: true),
                              const Spacer(),
                              _ustIcon(Icons.menu_rounded, () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  backgroundColor: const Color(0xFF22064E),
                                  builder: (sheetContext) => SafeArea(
                                    child: ListView(
                                      shrinkWrap: true,
                                      children: List.generate(menu.length, (index) => ListTile(
                                        leading: Icon(menu[index]['icon'] as IconData, color: Colors.white),
                                        title: Text(menu[index]['title'] as String, style: const TextStyle(color: Colors.white)),
                                        onTap: () {
                                          Navigator.pop(sheetContext);
                                          _menuSec(index);
                                        },
                                      )),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF26075C), Color(0xFF170640), Color(0xFF10052F)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(dar ? 13 : 22),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1120),
                                child: _bolumIcerigi(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width < 900
          ? Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1B0643),
                border: Border(top: BorderSide(color: Color(0xFF7130B9))),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _altMenu(Icons.home_rounded, 'Ana Menü', 0),
                    _altMenu(Icons.sports_esports_rounded, 'Oyna', 1),
                    _altMenu(Icons.map_rounded, 'Şehirler', 2),
                    _altMenu(Icons.person_rounded, 'Profil', 3),
                    _altMenu(Icons.groups_rounded, 'Arkadaş', 5),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _altMenu(IconData icon, String label, int index) {
    final secili = aktifMenu == index;
    return InkWell(
      onTap: () => _menuSec(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: secili ? const Color(0xFFFFD42A) : Colors.white70, size: 21),
            Text(label, style: TextStyle(color: secili ? const Color(0xFFFFD42A) : Colors.white70, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

class _KelimeYoluLogo extends StatelessWidget {
  final bool compact;
  const _KelimeYoluLogo({required this.compact});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 24.0 : 33.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LogoTile(letter: 'K', color: const Color(0xFFFFC928), angle: -0.12),
            const SizedBox(width: 3),
            _LogoTile(letter: 'E', color: const Color(0xFF21D4FD), angle: 0.08),
            const SizedBox(width: 3),
            _LogoTile(letter: 'L', color: const Color(0xFFFF8A24), angle: -0.06),
          ],
        ),
        const SizedBox(height: 5),
        Text('KELİME', style: TextStyle(color: Colors.white, fontSize: size, height: 0.95, fontWeight: FontWeight.w900)),
        Text('YOLU', style: TextStyle(color: const Color(0xFFFFD42A), fontSize: size, height: 1, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _MiniEtiket extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniEtiket({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF8D20E8), borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: const Color(0xFFFFD42A), size: 14),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
      ]),
    );
  }
}

class _HarfBalonu extends StatelessWidget {
  const _HarfBalonu();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 125,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF28DFFF), width: 2),
              boxShadow: [BoxShadow(color: const Color(0xFF1B9FFF).withOpacity(0.4), blurRadius: 18)],
            ),
          ),
          const Positioned(top: 0, right: 36, child: _HarfKarti(harf: 'A', renk: Color(0xFFB52DFF), boyut: 55)),
          const Positioned(left: 5, bottom: 15, child: _HarfKarti(harf: 'B', renk: Color(0xFF4930FF), boyut: 37)),
          const Positioned(right: 4, bottom: 10, child: _HarfKarti(harf: 'C', renk: Color(0xFF00B889), boyut: 35)),
          const Positioned(left: 14, top: 7, child: Icon(Icons.auto_awesome, color: Color(0xFFFFD42A), size: 18)),
        ],
      ),
    );
  }
}

class _HarfKarti extends StatelessWidget {
  final String harf;
  final Color renk;
  final double boyut;
  const _HarfKarti({required this.harf, required this.renk, required this.boyut});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [renk, renk.withOpacity(0.72)]),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [BoxShadow(color: renk.withOpacity(0.5), blurRadius: 12)],
      ),
      child: Center(child: Text(harf, style: TextStyle(color: Colors.white, fontSize: boyut * 0.55, fontWeight: FontWeight.w900))),
    );
  }
}

class _Rozet extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Rozet({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 58,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color, width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 10)],
      ),
      child: Icon(icon, color: color, size: 32),
    );
  }
}

class _SehirSatiri extends StatelessWidget {
  final String sehir;
  final String durum;
  const _SehirSatiri({required this.sehir, required this.durum});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.lock_rounded, color: Color(0xFFBCA5DA)),
      title: Text(sehir, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      trailing: Text(durum, style: const TextStyle(color: Colors.white54, fontSize: 12)),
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
  int yildizlar = 0;
  final Set<String> kazanilanBonusKelimeler = {};

  // Her bölümde yalnızca sözlükte tanımlı, anlamlı anagramlar bonus verir.
  static const Map<String, Set<String>> bonusKelimeler = {
    'ELMA': {'AMEL'},
    'MASA': {'ASMA'},
    'DENİZ': {'ZİNDE'},
    'KİTAP': {'PATİK'},
  };

  String get cevap => kelimeler[seviye];

  @override
  void initState() {
    super.initState();
    yeniSeviye();
    enYuksekPuaniYukle();
    yildizlariYukle();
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



  



  Future<void> yildizlariYukle() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      yildizlar = prefs.getInt('kelimeYoluYildizlar') ?? 0;
      kazanilanBonusKelimeler
        ..clear()
        ..addAll(prefs.getStringList('kelimeYoluBonusKelimeler') ?? []);
    });
  }

  Future<void> yildizlariKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('kelimeYoluYildizlar', yildizlar);
    await prefs.setStringList('kelimeYoluBonusKelimeler', kazanilanBonusKelimeler.toList());
  }

  void ipucuKullan() {
    if (yildizlar < 1) {
      setState(() => mesaj = 'İpucu için en az 1 yıldızın olmalı.');
      return;
    }
    if (dogruCevap || secilenler.length >= cevap.length) return;

    final siradakiHarf = cevap[secilenler.length];
    var harfIndex = -1;
    for (var i = 0; i < harfler.length; i++) {
      if (harfler[i] == siradakiHarf && !secilenler.contains(i)) {
        harfIndex = i;
        break;
      }
    }
    if (harfIndex == -1) return;

    setState(() {
      yildizlar--;
      secilenler.add(harfIndex);
      mesaj = 'Bir harf açıldı. ⭐';
    });
    yildizlariKaydet();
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

 
Future<void> kontrolEt() async {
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
    final bonuslar = bonusKelimeler[cevap] ?? <String>{};
    final bonusAnahtari = '$seviye:$bulunanKelime';
    final bonusGecerli = bonuslar.contains(bulunanKelime);

    setState(() {
      if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
        yildizlar++;
        kazanilanBonusKelimeler.add(bonusAnahtari);
        mesaj = 'Harika! "$bulunanKelime" anlamlı bir ek kelime. +1 yıldız kazandın! ⭐';
      } else if (bonusGecerli) {
        mesaj = 'Bu ek kelime için yıldızını zaten kazandın.';
      } else {
        mesaj = '';
      }
      secilenler.clear();
    });
    if (bonusGecerli && !kazanilanBonusKelimeler.contains(bonusAnahtari)) {
      await yildizlariKaydet();
    } else if (bonusGecerli) {
      await yildizlariKaydet();
    }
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
                  Row(
                    children: [
                      Text(
                        '⭐ $yildizlar',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFFFFC928),
                        ),
                      ),
                      const SizedBox(width: 14),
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
              else ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: yildizlar > 0 ? ipucuKullan : null,
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: Text('İPUCU KULLAN (⭐ 1)  •  Bakiye: $yildizlar'),
                  ),
                ),
                const SizedBox(height: 8),
                if (secilenler.isNotEmpty &&
                    secilenler.map((index) => harfler[index]).join() != cevap &&
                    cevap.startsWith(
                      secilenler.map((index) => harfler[index]).join(),
                    ))
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Kısmen doğru',
                      style: TextStyle(
                        color: Color(0xFF22D3EE),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: kontrolEt,
                    child: const Text('KELİMEYİ KONTROL ET'),
                  ),
                ),
              ],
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
