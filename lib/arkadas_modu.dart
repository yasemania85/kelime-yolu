import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sehir_verileri.dart';
import 'turkce_sozluk.dart';

class ArkadasModuSayfasi extends StatefulWidget {
  const ArkadasModuSayfasi({super.key});
  @override
  State<ArkadasModuSayfasi> createState() => _ArkadasModuSayfasiState();
}

class _ArkadasModuSayfasiState extends State<ArkadasModuSayfasi> {
  final db = Supabase.instance.client;
  final arama = TextEditingController();
  bool yukleniyor = true;
  List<Map<String, dynamic>> arkadaslar = [];
  List<Map<String, dynamic>> istekler = [];
  List<Map<String, dynamic>> davetler = [];
  List<Map<String, dynamic>> gidenDavetler = [];
  List<Map<String, dynamic>> aktifMaclar = [];
  List<Map<String, dynamic>> sonuclar = [];
  Timer? yenilemeTimer;
  bool veriYukleniyor = false;

  String? get uid => db.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    yukle();
    // Keep incoming friend requests and match invitations fresh while this
    // screen remains open on the recipient's device.
    yenilemeTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && !veriYukleniyor) yukle();
    });
  }
  @override
  void dispose() {
    yenilemeTimer?.cancel();
    arama.dispose();
    super.dispose();
  }

  void mesaj(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> yukle() async {
    if (veriYukleniyor) return;
    veriYukleniyor = true;
    final me = uid;
    if (me == null) {
      if (mounted) setState(() => yukleniyor = false);
      veriYukleniyor = false;
      return;
    }

    // Load incoming friend requests first so an unrelated friends/matches
    // query failure cannot hide requests addressed to this account.
    try {
      final requests = await db.from('friend_requests')
          .select('id,sender_id,receiver_id')
          .eq('receiver_id', me)
          .eq('status', 'pending');
      if (mounted) {
        setState(() {
          istekler = requests.map((e) => Map<String, dynamic>.from(e)).toList();
          yukleniyor = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => yukleniyor = false);
        mesaj('Gelen arkadaşlık istekleri yüklenemedi: ' + e.toString());
      }
    }

    // Accepted friendships are independent from incoming requests.
    try {
      final accepted = await db.from('friend_requests')
          .select('sender_id,receiver_id')
          .eq('status', 'accepted')
          .or('sender_id.eq.' + me + ',receiver_id.eq.' + me);
      final ids = <String>[];
      for (final row in accepted) {
        final other = row['sender_id'] == me ? row['receiver_id'] : row['sender_id'];
        ids.add(other.toString());
      }
      List<Map<String, dynamic>> friends = [];
      if (ids.isNotEmpty) {
        final profiles = await db.from('profiles')
            .select('id,display_name').inFilter('id', ids.toList());
        friends = profiles.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      if (mounted) setState(() => arkadaslar = friends);
    } catch (e) {
      if (mounted) mensajeAmigoError(e);
    }

    // Close expired invitations and abandoned matches before listing active games.
    try {
      await db.rpc('cleanup_inactive_friend_matches');
    } catch (_) {
      // The SQL migration must be applied once in Supabase; keep the screen usable meanwhile.
    }

    // Match invitations are also loaded independently.
    try {
      final inviteCutoff = DateTime.now().toUtc().subtract(const Duration(minutes: 2)).toIso8601String();
      final matches = await db.from('friend_matches')
          .select('id,created_by,section_index,total_rounds,status,created_at')
          .inFilter('status', ['pending', 'active'])
          .or('status.eq.active,and(status.eq.pending,created_at.gte.$inviteCutoff)')
          .order('created_at');
      final invites = <Map<String, dynamic>>[];
      final outgoing = <Map<String, dynamic>>[];
      final active = <Map<String, dynamic>>[];
      for (final match in matches) {
        final players = await db.from('friend_match_players')
            .select('user_id').eq('match_id', match['id']);
        final playerIds = players.map((p) => p['user_id'].toString()).toSet();
        if (!playerIds.contains(me)) continue;
        final otherId = playerIds.firstWhere((id) => id != me, orElse: () => me);
        final other = await db.from('profiles')
            .select('display_name').eq('id', otherId).maybeSingle();
        final item = {...Map<String, dynamic>.from(match),
          'other_name': other?['display_name'] ?? 'Arkadaşın'};
        if (match['status'] == 'active') {
          active.add(item);
        } else if (match['created_by'] == me) {
          outgoing.add(item);
        } else {
          invites.add(item);
        }
      }
      if (mounted) {
        setState(() {
          davetler = invites;
          gidenDavetler = outgoing;
          aktifMaclar = active;
        });
      }
    } catch (e) {
      if (mounted) mesaj('Maç davetleri yüklenemedi: ' + e.toString());
    } finally {
      veriYukleniyor = false;
    }
  }

  void mensajeAmigoError(Object e) {
    mensaje('Arkadaş listesi yüklenemedi: ' + e.toString());
  }

  void mensaje(String value) => mesaj(value);

  Future<void> ara() async {
    final q = arama.text.trim();
    if (q.length < 2) { mesaj('En az 2 karakter yaz.'); return; }
    try {
      final rows = await db.from('profiles').select('id,display_name')
          .ilike('display_name', '%' + q + '%').neq('id', uid ?? '').limit(15);
      if (!mounted) return;
      setState(() => sonuclar = rows.map((e) => Map<String, dynamic>.from(e)).toList());
      if (sonuclar.isEmpty) mesaj('Oyuncu bulunamadı.');
    } catch (e) { mesaj('Arama yapılamadı: ' + e.toString()); }
  }

  Future<void> istekGonder(String id) async {
    try {
      await db.from('friend_requests').insert({'sender_id': uid, 'receiver_id': id});
      setState(() => sonuclar.removeWhere((e) => e['id'] == id));
      mesaj('Arkadaşlık isteği gönderildi.');
    } catch (_) { mesaj('İstek gönderilemedi. Daha önce istek gönderilmiş olabilir.'); }
  }

  Future<void> istekCevapla(String id, bool kabul) async {
    try {
      await db.from('friend_requests').update({'status': kabul ? 'accepted' : 'rejected'}).eq('id', id);
      await yukle();
    } catch (e) { mesaj('İstek güncellenemedi: ' + e.toString()); }
  }

  Future<void> macDaveti(Map<String, dynamic> friend) async {
    // Build a mixed 20-question set from every available city/section.
    final questions = <Map<String, String>>[];
    for (final section in sehirBolumleri) {
      final count = math.min(section.sorular.length, section.kelimeler.length);
      for (var i = 0; i < count; i++) {
        questions.add({
          'question': section.sorular[i],
          'answer': section.kelimeler[i],
        });
      }
    }
    if (questions.isEmpty) {
      mesaj('Maç soruları henüz hazır değil.');
      return;
    }
    questions.shuffle(math.Random());
    final mixedQuestions = questions.take(math.min(20, questions.length)).toList();

    try {
      final matchId = await db.rpc('create_friend_match', params: {
        'p_friend_id': friend['id'],
        // 0 is retained for compatibility with the existing database schema;
        // the actual round questions are mixed across all sections.
        'p_section_index': 0,
        'p_questions': mixedQuestions,
      });
      if (!mounted) return;
      mesaj('Karışık sorulu maç daveti gönderildi. Arkadaşının katılması bekleniyor.');
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => ArkadasMacSayfasi(matchId: matchId.toString()),
      ));
      await yukle();
    } catch (e) {
      mesaj('Davet gönderilemedi: ' + e.toString());
    }
  }

  String kalanDavetSuresi(Map<String, dynamic> invite) {
    final created = DateTime.tryParse(invite['created_at']?.toString() ?? '');
    if (created == null) return '02:00';
    final left = 120 - DateTime.now().difference(created.toLocal()).inSeconds;
    final safe = left.clamp(0, 120);
    return (safe ~/ 60).toString().padLeft(2, '0') + ':' +
        (safe % 60).toString().padLeft(2, '0');
  }

  Future<void> davetiKabulEt(Map<String, dynamic> invite) async {
    try {
      await db.rpc('accept_friend_match', params: {'p_match_id': invite['id']});
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => ArkadasMacSayfasi(matchId: invite['id'].toString())));
      await yukle();
    } catch (e) { mesaj('Maç açılamadı: ' + e.toString()); }
  }

  Widget baslik(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: const TextStyle(color: Color(0xFFFFD34F), fontWeight: FontWeight.w900)),
  );

  Widget bos(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(text, style: const TextStyle(color: Colors.white54)));

  Widget satir(String name, String action, VoidCallback tap, {VoidCallback? reject}) => Card(
    color: const Color(0xFF32105A),
    child: ListTile(
      leading: const Icon(Icons.person, color: Color(0xFFE83BFF)),
      title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      trailing: reject == null
        ? ElevatedButton(
            onPressed: tap,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD34F),
              foregroundColor: const Color(0xFF210B3D),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
            child: Text(action),
          )
        : Row(mainAxisSize: MainAxisSize.min, children: [
            ElevatedButton(
              onPressed: tap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD34F),
                foregroundColor: const Color(0xFF210B3D),
              ),
              child: const Text('KABUL'),
            ),
            IconButton(onPressed: reject, icon: const Icon(Icons.close, color: Colors.redAccent)),
          ]),
    ));

  Widget _panel({required Widget child, EdgeInsets padding = const EdgeInsets.all(12)}) =>
      Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3B075E), Color(0xFF210038), Color(0xFF31004B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE83BFF), width: 1.4),
          boxShadow: const [BoxShadow(color: Color(0x554F00A8), blurRadius: 12)],
        ),
        child: child,
      );

  Widget _sectionTitle(IconData icon, String title, int count) => Row(
        children: [
          Icon(icon, color: const Color(0xFFFFD34F), size: 23),
          const SizedBox(width: 9),
          Expanded(child: Text(title, style: const TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900))),
          if (count > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: const BoxDecoration(
                color: Color(0xFFE91E63), shape: BoxShape.circle),
              child: Text('$count', style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w900)),
            ),
        ],
      );

  Widget _inviteTile(Map<String, dynamic> item, {required bool incoming}) {
    final name = (item['other_name'] ?? 'Arkadaşın').toString();
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF3B1260),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFB52BFF)),
      ),
      child: Row(children: [
        const CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFF7823A7),
          child: Icon(Icons.person, color: Colors.white)),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          Text('2’li maç daveti', style: const TextStyle(color: Colors.white70, fontSize: 11)),
          Text(kalanDavetSuresi(item) + ' · süre', style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ])),
        if (incoming) ...[
          ElevatedButton(
            onPressed: () => davetiKabulEt(item),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF13B85A), foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
            child: const Text('Kabul Et', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
          const SizedBox(width: 5),
          IconButton(
            tooltip: 'Reddet',
            onPressed: () async {
              try {
                await db.from('friend_matches').update({'status': 'rejected'}).eq('id', item['id']);
                await yukle();
              } catch (e) { mesaj('Davet reddedilemedi: $e'); }
            },
            icon: const Icon(Icons.close, color: Colors.redAccent)),
        ] else
          const Text('Yanıt bekleniyor', style: TextStyle(
            color: Color(0xFFFFD34F), fontSize: 10, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _modeCard({
    required IconData icon,
    required String title,
    required String description,
    required String button,
    required VoidCallback onTap,
  }) => Container(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF4A0875), Color(0xFF23003C)]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFD34F), width: 1.5),
          boxShadow: const [BoxShadow(color: Color(0x66D000FF), blurRadius: 13)],
        ),
        child: Column(children: [
          Icon(icon, color: const Color(0xFFFFD34F), size: 48),
          const SizedBox(height: 7),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(
            color: Color(0xFFFFE69A), fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(
            color: Colors.white, fontSize: 12, height: 1.35)),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC928),
              foregroundColor: const Color(0xFF321052),
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
            child: Text(button, textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
          )),
        ]),
      );

  Future<void> _dortluTurnuvaBilgi() async {
    mesaj('4’lü turnuva ekranı tasarımda hazır. Çok oyunculu turnuva altyapısı tamamlandığında davetler burada açılacak.');
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.width < 680;
    return Scaffold(
      backgroundColor: const Color(0xFF16002B),
      appBar: AppBar(
        title: const Text('ARKADAŞLARINLA OYNA',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        backgroundColor: const Color(0xFF3B075E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: veriYukleniyor ? null : yukle,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: yukleniyor
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFD34F)))
          : RefreshIndicator(
              onRefresh: yukle,
              color: const Color(0xFFFFD34F),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4B0875), Color(0xFF210038)]),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE83BFF), width: 1.5),
                        ),
                        child: Column(children: [
                          const Icon(Icons.groups_rounded, color: Color(0xFFFFD34F), size: 54),
                          const SizedBox(height: 5),
                          const Text('Arkadaşlarınla Oyna',
                            style: TextStyle(color: Color(0xFFFFDF79), fontSize: 25, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 6),
                          const Text('Arkadaşlarını davet et, gelen davetleri kabul et ve 2’li maçta ya da 4’lü turnuvada birlikte yarış!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.35)),
                        ]),
                      ),
                      const SizedBox(height: 14),
                      if (compact)
                        Column(children: [
                          _modeCard(
                            icon: Icons.bolt_rounded,
                            title: '2’Lİ MAÇ',
                            description: 'Bir arkadaşını davet et, karşılıklı bilgi yarışına başla!',
                            button: '2’Lİ MAÇ BAŞLAT',
                            onTap: () {
                              if (arama.text.trim().isEmpty) {
                                mesaj('Maç yapmak istediğin arkadaşının kullanıcı adını aşağıya yaz.');
                              } else {
                                ara();
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          _modeCard(
                            icon: Icons.emoji_events_rounded,
                            title: '4’LÜ TURNUVA',
                            description: '4 arkadaşın katılımıyla eleme usulü mini turnuva.',
                            button: '4’LÜ TURNUVA BAŞLAT',
                            onTap: _dortluTurnuvaBilgi,
                          ),
                        ])
                      else
                        Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Expanded(child: _modeCard(
                            icon: Icons.bolt_rounded,
                            title: '2’Lİ MAÇ',
                            description: 'Bir arkadaşını davet et, karşılıklı bilgi yarışına başla!',
                            button: '2’Lİ MAÇ BAŞLAT',
                            onTap: () {
                              if (arama.text.trim().isEmpty) {
                                mesaj('Maç yapmak istediğin arkadaşının kullanıcı adını aşağıya yaz.');
                              } else {
                                ara();
                              }
                            },
                          )),
                          const SizedBox(width: 14),
                          Expanded(child: _modeCard(
                            icon: Icons.emoji_events_rounded,
                            title: '4’LÜ TURNUVA',
                            description: '4 arkadaşın katılımıyla eleme usulü mini turnuva.',
                            button: '4’LÜ TURNUVA BAŞLAT',
                            onTap: _dortluTurnuvaBilgi,
                          )),
                        ]),
                      const SizedBox(height: 14),
                      if (compact)
                        Column(children: [
                          _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _sectionTitle(Icons.mail_rounded, 'GELEN MAÇ DAVETLERİ', davetler.length),
                            if (davetler.isEmpty) bos('Bekleyen maç daveti yok.')
                            else ...davetler.map((d) => _inviteTile(d, incoming: true)),
                          ])),
                          const SizedBox(height: 10),
                          _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _sectionTitle(Icons.send_rounded, 'GÖNDERDİĞİN MAÇ DAVETLERİ', gidenDavetler.length),
                            if (gidenDavetler.isEmpty) bos('Bekleyen gönderilmiş davetin yok.')
                            else ...gidenDavetler.map((d) => _inviteTile(d, incoming: false)),
                          ])),
                        ])
                      else
                        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(child: _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _sectionTitle(Icons.mail_rounded, 'GELEN MAÇ DAVETLERİ', davetler.length),
                            if (davetler.isEmpty) bos('Bekleyen maç daveti yok.')
                            else ...davetler.map((d) => _inviteTile(d, incoming: true)),
                          ]))),
                          const SizedBox(width: 12),
                          Expanded(child: _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _sectionTitle(Icons.send_rounded, 'GÖNDERDİĞİN MAÇ DAVETLERİ', gidenDavetler.length),
                            if (gidenDavetler.isEmpty) bos('Bekleyen gönderilmiş davetin yok.')
                            else ...gidenDavetler.map((d) => _inviteTile(d, incoming: false)),
                          ]))),
                        ]),
                      const SizedBox(height: 14),
                      _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _sectionTitle(Icons.person_add_alt_1_rounded, 'ARKADAŞINI DAVET ET', 0),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(child: TextField(
                            controller: arama,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Kullanıcı adını yaz...',
                              hintStyle: const TextStyle(color: Colors.white60),
                              prefixIcon: const Icon(Icons.person, color: Color(0xFFE83BFF)),
                              filled: true,
                              fillColor: const Color(0xFF260039),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(13),
                                borderSide: const BorderSide(color: Color(0xFFE83BFF))),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(13),
                                borderSide: const BorderSide(color: Color(0xFFFFD34F), width: 1.5)),
                            ),
                            onSubmitted: (_) => ara(),
                          )),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: ara,
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: Text(compact ? 'Davet' : 'Davet Gönder'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFC928),
                              foregroundColor: const Color(0xFF321052),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15)),
                          ),
                        ]),
                        if (sonuclar.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...sonuclar.map((p) => satir(
                            p['display_name'].toString(), '2’Lİ MAÇ DAVET ET',
                            () => macDaveti(p))),
                        ],
                      ])),
                      const SizedBox(height: 12),
                      _panel(child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 14,
                        runSpacing: 10,
                        children: const [
                          Text('ⓘ  NASIL OYNANIR?',
                            style: TextStyle(color: Color(0xFFFFD34F), fontWeight: FontWeight.w900, fontSize: 14)),
                          Text('👥  2’li Maç: Seçtiğin arkadaşınla aynı anda soruları yanıtlayarak yarış.',
                            style: TextStyle(color: Colors.white, fontSize: 12)),
                          Text('🏆  4’lü Turnuva: Dört oyunculu eleme usulü turnuva.',
                            style: TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      )),
                      const SizedBox(height: 10),
                      ...aktifMaclar.map((d) => _panel(child: ListTile(
                        title: Text((d['other_name'] ?? 'Arkadaşın').toString(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: const Text('Devam eden maç', style: TextStyle(color: Colors.white70)),
                        trailing: TextButton(
                          onPressed: () async {
                            await Navigator.push(context, MaterialPageRoute(
                              builder: (_) => ArkadasMacSayfasi(matchId: d['id'].toString())));
                            await yukle();
                          },
                          child: const Text('MAÇA DÖN', style: TextStyle(color: Color(0xFFFFD34F))),
                        ),
                      ))),
                    ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class ArkadaslarimSayfasi extends StatefulWidget {
  const ArkadaslarimSayfasi({super.key});
  @override
  State<ArkadaslarimSayfasi> createState() => _ArkadaslarimSayfasiState();
}

class _ArkadaslarimSayfasiState extends State<ArkadaslarimSayfasi> {
  final db = Supabase.instance.client;
  final arama = TextEditingController();
  List<Map<String, dynamic>> friends = [];
  List<Map<String, dynamic>> requests = [];
  List<Map<String, dynamic>> results = [];
  bool loading = true, searching = false;
  Timer? refreshTimer;
  String? get uid => db.auth.currentUser?.id;
  static const gold = Color(0xFFFFD34F);
  static const neon = Color(0xFFE83BFF);
  static const deep = Color(0xFF16072F);

  @override
  void initState() {
    super.initState();
    loadFriends();
    refreshTimer = Timer.periodic(const Duration(seconds: 12), (_) => loadFriends());
  }
  @override
  void dispose() {
    refreshTimer?.cancel();
    arama.dispose();
    super.dispose();
  }

  Future<void> loadFriends() async {
    final me = uid;
    if (me == null) {
      if (mounted) setState(() => loading = false);
      return;
    }
    try {
      final accepted = await db.from('friend_requests')
          .select('id,sender_id,receiver_id')
          .eq('status', 'accepted')
          .or('sender_id.eq.$me,receiver_id.eq.$me');
      final ids = <String>{};
      final relationIds = <String, String>{};
      for (final row in accepted) {
        final other = row['sender_id'] == me ? row['receiver_id'] : row['sender_id'];
        ids.add(other.toString());
        relationIds[other.toString()] = row['id'].toString();
      }
      final profileRows = ids.isEmpty ? <dynamic>[] :
        await db.from('profiles').select('id,display_name,avatar_url').inFilter('id', ids.toList());
      final incoming = await db.from('friend_requests').select('id,sender_id')
          .eq('receiver_id', me).eq('status', 'pending');
      final requestIds = incoming.map((e) => e['sender_id'].toString()).toList();
      final requestProfiles = requestIds.isEmpty ? <dynamic>[] :
        await db.from('profiles').select('id,display_name').inFilter('id', requestIds);
      final names = {for (final p in requestProfiles) p['id'].toString(): p['display_name'].toString()};
      if (!mounted) return;
      setState(() {
        friends = profileRows.map((e) {
          final p = Map<String,dynamic>.from(e);
          p['friendship_id'] = relationIds[p['id'].toString()];
          return p;
        }).toList()..sort((a,b) => a['display_name'].toString().toLowerCase().compareTo(b['display_name'].toString().toLowerCase()));
        requests = incoming.map((e) => {...Map<String,dynamic>.from(e), 'display_name': names[e['sender_id'].toString()] ?? 'Oyuncu'}).toList();
        loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Arkadaş listesi yüklenemedi: $e')));
      }
    }
  }

  Future<void> searchPlayers() async {
    final q = arama.text.trim();
    if (q.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('En az 2 karakter yaz.')));
      return;
    }
    setState(() => searching = true);
    try {
      final rows = await db.from('profiles').select('id,display_name')
          .ilike('display_name', '%$q%').neq('id', uid ?? '').limit(15);
      if (!mounted) return;
      final known = {...friends.map((e) => e['id'].toString()), ...requests.map((e) => e['sender_id'].toString())};
      setState(() => results = rows.map((e) => Map<String,dynamic>.from(e))
          .where((e) => !known.contains(e['id'].toString())).toList());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Arama yapılamadı: $e')));
    } finally { if (mounted) setState(() => searching = false); }
  }

  Future<void> sendRequest(String id) async {
    try {
      await db.from('friend_requests').insert({'sender_id': uid, 'receiver_id': id});
      if (!mounted) return;
      setState(() => results.removeWhere((e) => e['id'].toString() == id));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Arkadaşlık isteği gönderildi.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İstek gönderilemedi; daha önce gönderilmiş olabilir.')));
    }
  }

  Future<void> answerRequest(String id, bool accept) async {
    try {
      await db.from('friend_requests').update({'status': accept ? 'accepted' : 'rejected'}).eq('id', id);
      await loadFriends();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('İstek güncellenemedi: $e')));
    }
  }

  Future<void> removeFriend(Map<String,dynamic> person) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF291052),
      title: const Text('Arkadaşı kaldır', style: TextStyle(color: Colors.white)),
      content: Text('${person['display_name']} arkadaş listesinden kaldırılsın mı?', style: const TextStyle(color: Colors.white70)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('VAZGEÇ')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('KALDIR', style: TextStyle(color: gold))),
      ],
    ));
    if (ok != true) return;
    try {
      await db.from('friend_requests').delete().eq('id', person['friendship_id']);
      await loadFriends();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Arkadaş kaldırılamadı: $e')));
    }
  }

  Future<void> startFriendMatch(Map<String,dynamic> friend) async {
    final questions = <Map<String, String>>[];
    for (final section in sehirBolumleri) {
      final count = math.min(section.sorular.length, section.kelimeler.length);
      for (var i = 0; i < count; i++) {
        questions.add({
          'question': section.sorular[i],
          'answer': section.kelimeler[i],
        });
      }
    }
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maç soruları henüz hazır değil.')),
      );
      return;
    }
    questions.shuffle(math.Random());
    final mixedQuestions = questions.take(math.min(20, questions.length)).toList();
    try {
      final matchId = await db.rpc('create_friend_match', params: {
        'p_friend_id': friend['id'].toString(),
        'p_section_index': 0,
        'p_questions': mixedQuestions,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${friend['display_name']} kişisine maç daveti gönderildi.')),
      );
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => ArkadasMacSayfasi(matchId: matchId.toString()),
      ));
      await loadFriends();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Maç daveti gönderilemedi: $e')),
        );
      }
    }
  }

  Future<void> showAddFriend() async {
    arama.clear();
    results = [];
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, refreshDialog) => AlertDialog(
      backgroundColor: const Color(0xFF291052),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: neon, width: 1.5)),
      title: const Text('ARKADAŞ EKLE', style: TextStyle(color: gold, fontWeight: FontWeight.w900)),
      content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: arama, style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(hintText: 'Oyuncu nickname ara', hintStyle: const TextStyle(color: Colors.white54),
            suffixIcon: IconButton(icon: const Icon(Icons.search, color: gold), onPressed: () async { await searchPlayers(); refreshDialog(() {}); }),
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: neon)))),
        const SizedBox(height: 10),
        if (searching) const CircularProgressIndicator(color: gold),
        ...results.map((p) => ListTile(
          dense: true,
          leading: const CircleAvatar(backgroundColor: Color(0xFF6820A0), child: Icon(Icons.person, color: Colors.white)),
          title: Text(p['display_name'].toString(), style: const TextStyle(color: Colors.white)),
          trailing: IconButton(icon: const Icon(Icons.person_add_alt_1, color: gold), onPressed: () async { await sendRequest(p['id'].toString()); refreshDialog(() {}); }),
        )),
        if (!searching && results.isEmpty) const Text('Oyuncu aramak için nickname yaz.', style: TextStyle(color: Colors.white54)),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('KAPAT', style: TextStyle(color: gold)))],
    )));
  }

  Widget friendTile(Map<String,dynamic> person, int index) {
    final name = person['display_name']?.toString() ?? 'Oyuncu';
    final avatarUrl = person['avatar_url']?.toString();
    return Container(
      height: 62,
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF35004F), Color(0xFF19002F), Color(0xFF31004A)]),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFB52BFF), width: 1.25),
        boxShadow: const [BoxShadow(color: Color(0x665E00A8), blurRadius: 8, spreadRadius: 1)],
      ),
      child: Row(children: [
        Container(
          width: 43, height: 43,
          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF6820A0),
            border: Border.all(color: const Color(0xFFE88BFF), width: 1.5)),
          child: ClipOval(child: avatarUrl != null && avatarUrl.isNotEmpty
            ? Image.network(avatarUrl, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.person, color: Colors.white, size: 29))
            : Icon(index == 0 ? Icons.person : Icons.person, color: Colors.white, size: 29)),
        ),
        const SizedBox(width: 15),
        Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16))),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 48, height: 35,
            decoration: BoxDecoration(color: const Color(0xFF4B1267), borderRadius: BorderRadius.circular(14),
              border: Border.all(color: gold, width: 1.4)),
            child: IconButton(
              padding: EdgeInsets.zero,
              tooltip: 'Maç Yap',
              onPressed: () => startFriendMatch(person),
              icon: const Icon(Icons.sports_esports_rounded, color: gold, size: 21),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 42, height: 35,
            decoration: BoxDecoration(color: const Color(0xFF260039), borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD94BFF), width: 1.4)),
            child: IconButton(
              padding: EdgeInsets.zero,
              tooltip: 'Arkadaşı kaldır',
              onPressed: () => removeFriend(person),
              icon: const Icon(Icons.person_remove_alt_1, color: Colors.white, size: 20),
            ),
          ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deep,
      body: SafeArea(child: loading ? const Center(child: CircularProgressIndicator(color: gold)) :
        RefreshIndicator(color: gold, onRefresh: loadFriends,
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              height: MediaQuery.of(context).size.height * 0.88,
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF31004E), Color(0xFF170024), Color(0xFF2B0047)]),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFFF65F2), width: 2),
                boxShadow: const [BoxShadow(color: Color(0xCCB000E8), blurRadius: 20, spreadRadius: 2)],
              ),
              child: Column(children: [
                Row(children: [
                  const Icon(Icons.groups_rounded, color: Colors.white, size: 37),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Arkadaşlarım', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900))),
                  OutlinedButton.icon(
                    onPressed: showAddFriend,
                    icon: const Icon(Icons.person_add_alt_1, size: 17),
                    label: const Text('Arkadaş Ekle'),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: gold, width: 1.5),
                      backgroundColor: const Color(0xFF4B1267), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 5),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: Colors.white, size: 27)),
                ]),
                const SizedBox(height: 12),
                Expanded(child: friends.isEmpty && requests.isEmpty
                  ? const Center(child: Text('Henüz arkadaş eklemedin.\nArkadaş Ekle ile oyuncu arayabilirsin.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)))
                  : ListView(children: [
                      ...friends.asMap().entries.map((e) => friendTile(e.value, e.key)),
                      if (requests.isNotEmpty) ...[
                        const Padding(padding: EdgeInsets.only(top: 12, bottom: 8),
                          child: Text('GELEN ARKADAŞLIK İSTEKLERİ', style: TextStyle(color: gold, fontWeight: FontWeight.w900))),
                        ...requests.map((r) => Container(
                          margin: const EdgeInsets.only(bottom: 7),
                          decoration: BoxDecoration(color: const Color(0xFF300047), borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: neon)),
                          child: ListTile(
                            dense: true,
                            leading: const Icon(Icons.person, color: Colors.white),
                            title: Text(r['display_name'].toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            trailing: Wrap(children: [
                              IconButton(onPressed: () => answerRequest(r['id'].toString(), true), icon: const Icon(Icons.check_circle, color: Colors.greenAccent)),
                              IconButton(onPressed: () => answerRequest(r['id'].toString(), false), icon: const Icon(Icons.close, color: Colors.redAccent)),
                            ]),
                          ),
                        )),
                      ],
                    ]),
                ),
              ]),
            ),
          )),
        ),
      ),
    );
  }
}

class ArkadasMacSayfasi extends StatefulWidget {
  const ArkadasMacSayfasi({super.key, required this.matchId});
  final String matchId;
  @override
  State<ArkadasMacSayfasi> createState() => _ArkadasMacSayfasiState();
}

class _ArkadasMacSayfasiState extends State<ArkadasMacSayfasi> {
  final db = Supabase.instance.client;
  Timer? timer;
  Map<String, dynamic>? state;
  bool loading = true, sending = false, advancing = false, refreshing = false;
  int seconds = 60;
  String? feedback;
  List<String> letters = [];
  List<int?> slots = [];
  final Set<String> bonusWords = {};
  static const gold = Color(0xFFFFD34F);
  static const neon = Color(0xFFE83BFF);
  static const deep = Color(0xFF100020);

  List<dynamic> get players => (state?['players'] as List?) ?? [];
  Map<String, dynamic>? get mine => players.cast<Map>().where((p) => p['user_id'] == db.auth.currentUser?.id).isEmpty
      ? null : Map<String, dynamic>.from(players.cast<Map>().firstWhere((p) => p['user_id'] == db.auth.currentUser?.id));
  Map<String, dynamic>? get rival => players.cast<Map>().where((p) => p['user_id'] != db.auth.currentUser?.id).isEmpty
      ? null : Map<String, dynamic>.from(players.cast<Map>().firstWhere((p) => p['user_id'] != db.auth.currentUser?.id));
  int get answerLength => (state?['answer_length'] as num?)?.toInt() ?? letters.length;
  int get stars => (mine?['hint_stars'] as num?)?.toInt() ?? 0;
  List<int> get chosen => slots.whereType<int>().toList();
  String get answer => slots.map((i) => i == null ? '' : letters[i]).join();
  String get selectedWord => chosen.map((i) => letters[i]).join();

  @override
  void initState() {
    super.initState();
    refreshState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  Future<void> refreshState() async {
    if (refreshing) return;
    refreshing = true;
    try {
      final raw = await db.rpc('get_friend_match_state', params: {'p_match_id': widget.matchId});
      final data = Map<String, dynamic>.from(raw as Map);
      var remain = 60;
      if (data['status'] == 'active' && data['round_started_at'] != null) {
        final began = DateTime.parse(data['round_started_at'].toString()).toLocal();
        remain = (60 - DateTime.now().difference(began).inSeconds).clamp(0, 60).toInt();
      }
      if (data['status'] == 'active' && (state?['current_round'] != data['current_round'] || letters.isEmpty)) {
        final bank = data['letter_bank'];
        if (bank is List && bank.isNotEmpty) {
          letters = bank.map((e) => e.toString()).toList();
        } else {
          // Compatibility fallback for databases that still expose the separate letter-bank RPC.
          final fallback = await db.rpc('get_friend_match_letter_bank', params: {'p_match_id': widget.matchId});
          letters = (fallback as List).map((e) => e.toString()).toList();
        }
        slots = List<int?>.filled((data['answer_length'] as num?)?.toInt() ?? letters.length, null);
        bonusWords.clear();
        feedback = letters.isEmpty ? 'Bu sorunun harfleri yüklenemedi. Supabase SQL güncellemesini kontrol edin.' : null;
      }
      if (!mounted) return;
      setState(() { state = data; seconds = remain; loading = false; });
      if (data['status'] == 'completed') timer?.cancel();
      if (data['status'] == 'active' && (data['winner_id'] != null || remain == 0)) advanceRound();
    } catch (e) {
      if (mounted) setState(() { loading = false; feedback = 'Maç bilgisi alınamadı: ' + e.toString(); });
    } finally { refreshing = false; }
  }

  void tick() {
    if (!mounted || state == null) return;
    if (state!['status'] == 'pending') { refreshState(); return; }
    if (state!['status'] != 'active') return;
    if (seconds > 0) setState(() => seconds--);
    if (seconds == 0 || state!['winner_id'] != null) advanceRound();
    else if (seconds % 2 == 0) refreshState();
  }

  void selectLetter(int index) {
    if (sending || seconds <= 0 || state?['winner_id'] != null || chosen.contains(index)) return;
    final slot = slots.indexWhere((v) => v == null);
    if (slot < 0) return;
    setState(() { slots[slot] = index; feedback = null; });
    if (slots.every((v) => v != null)) submitAnswer();
  }

  void removeLetter(int slot) {
    if (sending || slot < 0 || slot >= slots.length) return;
    setState(() { slots[slot] = null; feedback = null; });
  }

  Future<void> submitAnswer() async {
    if (sending || slots.any((v) => v == null) || seconds <= 0 || state?['winner_id'] != null) return;
    setState(() => sending = true);
    try {
      final raw = await db.rpc('submit_friend_match_answer', params: {'p_match_id': widget.matchId, 'p_answer': answer});
      final result = Map<String, dynamic>.from(raw as Map);
      if (!mounted) return;
      setState(() {
        feedback = result['result'] == 'correct' ? 'Tebrikler! Doğru cevap! 🎉'
          : result['result'] == 'wrong' ? 'Yanlış cevap, tekrar dene.' : 'Bu soru cevaplandı veya süresi doldu.';
        if (result['result'] != 'correct') slots = List<int?>.filled(answerLength, null);
      });
      if (result['result'] == 'correct') {
        // A correct answer ends the shared round immediately for both players.
        await advanceRound();
      } else {
        await refreshState();
      }
    } catch (e) {
      if (mounted) setState(() => feedback = 'Cevap gönderilemedi: ' + e.toString());
    } finally { if (mounted) setState(() => sending = false); }
  }

  Future<void> checkBonus() async {
    final word = selectedWord;
    if (sending || word.length < 3 || word.length >= answerLength) {
      setState(() => feedback = 'Bonus kelime en az 3 harfli olmalı.'); return;
    }
    if (!TurkceSozluk.gecerliMi(word)) {
      setState(() => feedback = 'Bu kelime bonus sözlüğünde bulunamadı.'); return;
    }
    if (bonusWords.contains(word)) {
      setState(() => feedback = 'Bu bonus kelimeyi bu soruda zaten buldun.'); return;
    }
    setState(() => sending = true);
    try {
      final raw = await db.rpc('award_friend_match_bonus', params: {'p_match_id': widget.matchId, 'p_word': word});
      final result = Map<String, dynamic>.from(raw as Map);
      if (!mounted) return;
      setState(() {
        if (result['result'] == 'bonus') {
          bonusWords.add(word);
          feedback = 'Harika! ' + word + ' kelimesiyle 1 yıldız kazandın! ⭐';
        } else {
          feedback = result['result'] == 'duplicate' ? 'Bu kelime daha önce kullanılmış.' : 'Bu kelime cevap harflerinden oluşturulamıyor.';
        }
        slots = List<int?>.filled(answerLength, null);
      });
      await refreshState();
    } catch (e) {
      if (mounted) setState(() => feedback = 'Bonus kontrol edilemedi: ' + e.toString());
    } finally { if (mounted) setState(() => sending = false); }
  }

  Future<void> useHint() async {
    if (sending || stars < 1 || slots.every((v) => v != null)) {
      setState(() => feedback = stars < 1 ? 'Yıldızın yok. Ekstra kelime bulup yıldız kazan!' : 'Tüm harfler açılmış.'); return;
    }
    final position = slots.indexWhere((v) => v == null);
    setState(() => sending = true);
    try {
      final raw = await db.rpc('use_friend_match_hint', params: {'p_match_id': widget.matchId, 'p_position': position});
      final result = Map<String, dynamic>.from(raw as Map);
      if (result['result'] == 'hint') {
        final letter = result['letter'].toString();
        var index = -1;
        for (var i = 0; i < letters.length; i++) {
          if (letters[i] == letter && !chosen.contains(i)) { index = i; break; }
        }
        if (index >= 0 && mounted) {
          setState(() { slots[position] = index; feedback = 'İpucuyla bir harf açıldı! ⭐'; });
          await refreshState();
          if (slots.every((v) => v != null)) await submitAnswer();
        }
      } else if (mounted) {
        setState(() => feedback = 'İpucu kullanılamadı.');
      }
    } catch (e) {
      if (mounted) setState(() => feedback = 'İpucu kullanılamadı: ' + e.toString());
    } finally { if (mounted) setState(() => sending = false); }
  }

  Future<void> advanceRound() async {
    if (advancing || state == null || state!['status'] != 'active') return;
    advancing = true;
    try {
      await db.rpc('advance_friend_match', params: {'p_match_id': widget.matchId});
      await refreshState();
    } catch (_) { await refreshState(); }
    finally { advancing = false; }
  }

  void showBonus() {
    showModalBottomSheet(
      context: context, backgroundColor: const Color(0xFF260044),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('EKSTRA KELİME / BONUS', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text('Yıldızların: ⭐ ' + stars.toString(), style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 10),
          Text(bonusWords.isEmpty ? 'Henüz bonus kelime bulmadın.' : bonusWords.join('  ·  '),
            style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          const Text('Dairedeki harflerle ana cevaptan farklı yeni kelimeler oluştur. Her geçerli kelime 1 yıldız kazandırır.',
            style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: deep),
            child: const Text('OYUNA DÖN'))),
        ]),
      )),
    );
  }

  Widget scoreCard(Map<String, dynamic>? player, bool own) {
    final name = player?['display_name']?.toString() ?? (own ? 'Sen' : 'Arkadaşın');
    final score = (player?['score'] as num?)?.toInt() ?? 0;
    final count = (player?['hint_stars'] as num?)?.toInt() ?? 0;
    return Expanded(child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0xFF260044), borderRadius: BorderRadius.circular(13),
        border: Border.all(color: own ? gold : neon, width: 1.5)),
      child: Column(children: [
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        Text(score.toString() + ' DOĞRU', style: const TextStyle(color: gold, fontWeight: FontWeight.w900, fontSize: 16)),
        Text('⭐ ' + count.toString(), style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]),
    ));
  }

  Widget circleLetters(bool compact) {
    final diameter = (MediaQuery.of(context).size.width * .66).clamp(190.0, 300.0);
    final tile = (diameter * .205).clamp(38.0, 62.0);
    return Center(child: Container(
      width: diameter, height: diameter, padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF21003D),
        border: Border.all(color: neon, width: 2.5),
        boxShadow: const [BoxShadow(color: Color(0xFFB000FF), blurRadius: 18, spreadRadius: 2)]),
      child: Center(child: Wrap(
        alignment: WrapAlignment.center, spacing: compact ? 4 : 8, runSpacing: compact ? 4 : 8,
        children: List.generate(letters.length, (i) {
          final used = chosen.contains(i);
          return GestureDetector(
            onTap: used ? null : () => selectLetter(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 130), width: tile, height: tile, alignment: Alignment.center,
              decoration: BoxDecoration(color: used ? const Color(0xFF8A6B9C) : gold, shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFE77A), width: 2)),
              child: Text(letters[i], style: TextStyle(color: used ? Colors.white70 : const Color(0xFF260044),
                fontSize: compact ? 19 : 24, fontWeight: FontWeight.w900)),
            ),
          );
        }),
      )),
    ));
  }

  Widget sideButton(IconData icon, String title, String sub, VoidCallback? action) {
    return SizedBox(width: 60, child: InkWell(
      onTap: action,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(color: const Color(0xFF3B087A), borderRadius: BorderRadius.circular(12),
          border: Border.all(color: neon, width: 1.5), boxShadow: const [BoxShadow(color: Color(0x66B000FF), blurRadius: 8)]),
        child: Column(children: [
          Icon(icon, color: gold, size: 21),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.bold)),
        ]),
      ),
    ));
  }

  Widget finalScoreCard(String name, int score, Color border) => Container(
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
    decoration: BoxDecoration(color: const Color(0xFF32105A), borderRadius: BorderRadius.circular(18),
      border: Border.all(color: border, width: 2)),
    child: Column(children: [
      Text(name, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(score.toString(), style: const TextStyle(color: gold, fontSize: 40, fontWeight: FontWeight.w900)),
      const Text('PUAN', style: TextStyle(color: Colors.white70, fontSize: 12)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    if (loading && state == null) return const Scaffold(backgroundColor: deep, body: Center(child: CircularProgressIndicator()));
    if (state?['status'] == 'completed') {
      final myScore = (mine?['score'] as num?)?.toInt() ?? 0;
      final rivalScore = (rival?['score'] as num?)?.toInt() ?? 0;
      final draw = myScore == rivalScore;
      return Scaffold(
        backgroundColor: deep,
        appBar: AppBar(backgroundColor: deep, title: const Text('MAÇ SONUCU'), automaticallyImplyLeading: false),
        body: Center(child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.emoji_events_rounded, color: gold, size: 86),
            Text(draw ? 'BERABERE!' : myScore > rivalScore ? 'KAZANDIN!' : 'MAÇ TAMAMLANDI',
              style: const TextStyle(color: gold, fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: finalScoreCard(mine?['display_name']?.toString() ?? 'Sen', myScore, gold)),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('-', style: TextStyle(color: Colors.white, fontSize: 25))),
              Expanded(child: finalScoreCard(rival?['display_name']?.toString() ?? 'Arkadaşın', rivalScore, neon)),
            ]),
            const SizedBox(height: 16),
            const Text('Maç skoru kaydedildi.', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: gold, foregroundColor: deep),
              child: const Text('ARKADAŞ MODUNA DÖN')),
          ]),
        )),
      );
    }
    final compact = MediaQuery.of(context).size.width < 600;
    if (state?['status'] == 'pending') {
      return Scaffold(backgroundColor: deep, body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircularProgressIndicator(color: gold),
        const SizedBox(height: 16),
        const Text('Arkadaşının maça katılması bekleniyor...', style: TextStyle(color: Colors.white, fontSize: 18)),
        if (feedback != null) Text(feedback!, style: const TextStyle(color: Colors.orangeAccent)),
      ])));
    }
    return Scaffold(
      backgroundColor: deep,
      appBar: AppBar(backgroundColor: deep, title: const Text('ARKADAŞ MAÇI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        iconTheme: const IconThemeData(color: gold)),
      body: SafeArea(child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.all(compact ? 10 : 18),
        child: Column(children: [
          const SizedBox(height: 4),
          const Text('✨  Arkadaşınla Oyna  ✨',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, shadows: [Shadow(color: neon, blurRadius: 12)])),
          const SizedBox(height: 2),
          const Text('✦ CANLI MAÇ ✦',
            style: TextStyle(color: gold, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: scoreCard(mine, true)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF260044),
                shape: BoxShape.circle,
                border: Border.all(color: gold, width: 2),
                boxShadow: const [BoxShadow(color: Color(0xFFB000FF), blurRadius: 14)],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('SORU ' + (state?['current_round'] ?? 1).toString() + '/' + (state?['total_rounds'] ?? 20).toString(),
                  style: const TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.w900)),
                Text('⏱ ' + seconds.toString().padLeft(2, '0') + ':00',
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
              ]),
            ),
            Expanded(child: scoreCard(rival, false)),
          ]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('⭐ İPUCU: ' + stars.toString(), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 12)),
            Text(seconds.toString() + ' SN KALDI', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
          ]),
          const SizedBox(height: 7),
          LinearProgressIndicator(value: seconds / 30, minHeight: 7, backgroundColor: const Color(0xFF32105A), color: gold),
          const SizedBox(height: 17),
          Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF3B087A), Color(0xFF190038)]),
              borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFCE65FF), width: 2),
              boxShadow: const [BoxShadow(color: Color(0x55B52CFF), blurRadius: 14)]),
            child: Text(state?['question']?.toString() ?? 'Soru yükleniyor...', textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFFFD36F), fontSize: 16, fontWeight: FontWeight.bold))),
          const SizedBox(height: 17),
          Wrap(alignment: WrapAlignment.center, spacing: 5, runSpacing: 5,
            children: List.generate(answerLength, (i) => GestureDetector(
              onTap: () => removeLetter(i),
              child: Container(
                width: compact ? (constraints.maxWidth / (answerLength > 8 ? 9 : answerLength + 1)).clamp(29.0, 48.0) : 52,
                height: compact ? 47 : 55, alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFF536DFE), width: 2)),
                child: Text(slots[i] == null ? '?' : letters[slots[i]!],
                  style: const TextStyle(color: Color(0xFF260044), fontSize: 21, fontWeight: FontWeight.w900)),
              ),
            )),
          ),
          const SizedBox(height: 16),
          const SizedBox(height: 8),
          Text('HARFLERİ SEÇEREK CEVABI OLUŞTUR',
            style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 8),
          circleLetters(compact),
          const SizedBox(height: 14),
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            sideButton(Icons.lightbulb, 'İpucu', '⭐ ' + stars.toString(), stars > 0 && !sending ? useHint : null),
            sideButton(Icons.text_fields, 'Harf Aç', '⭐ 1', stars > 0 && !sending ? useHint : null),
            sideButton(Icons.shuffle, 'Karıştır', '', letters.isEmpty ? null : () => setState(() => letters.shuffle())),
            sideButton(Icons.star, 'Ekstra', 'Kelime', showBonus),
          ]),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: sending || chosen.length < 3 ? null : checkBonus,
            icon: const Icon(Icons.stars, color: gold),
            label: const Text('BONUS KELİMEYİ KONTROL ET', style: TextStyle(color: gold, fontSize: 11)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: neon))),
          if (sending) const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(color: gold)),
          if (feedback != null) Padding(padding: const EdgeInsets.all(8),
            child: Text(feedback!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        ]),
      ))),
    );
  }
}
