import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sehir_verileri.dart';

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
            .select('id,display_name').inFilter('id', ids);
        friends = profiles.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      if (mounted) setState(() => arkadaslar = friends);
    } catch (e) {
      if (mounted) mensajeAmigoError(e);
    }

    // Match invitations are also loaded independently.
    try {
      final matches = await db.from('friend_matches')
          .select('id,created_by,section_index,total_rounds,status')
          .inFilter('status', ['pending', 'active']).order('created_at');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF16072F),
      appBar: AppBar(
        title: const Text('ARKADAŞINLA OYNA'),
        backgroundColor: const Color(0xFF291052),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'İstekleri yenile',
            onPressed: veriYukleniyor ? null : yukle,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: yukleniyor ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(onRefresh: yukle, child: ListView(padding: const EdgeInsets.all(16), children: [
          baslik('OYUNCU ARA'),
          Row(children: [
            Expanded(child: TextField(controller: arama, style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(hintText: 'Kullanıcı adını yaz', hintStyle: TextStyle(color: Colors.white54)))),
            IconButton(onPressed: ara, icon: const Icon(Icons.search, color: Color(0xFFFFD34F))),
          ]),
          ...sonuclar.map((p) => satir(p['display_name'].toString(), 'ARKADAŞ EKLE', () => istekGonder(p['id'].toString()))),
          baslik('GELEN ARKADAŞLIK İSTEKLERİ'),
          if (istekler.isEmpty) bos('Bekleyen istek yok.'),
          ...istekler.map((r) => FutureBuilder(
            future: db.from('profiles').select('display_name').eq('id', r['sender_id']).maybeSingle(),
            builder: (context, snap) => satir(snap.data?['display_name']?.toString() ?? 'Oyuncu', 'Kabul',
              () => istekCevapla(r['id'].toString(), true),
              reject: () => istekCevapla(r['id'].toString(), false)))),
          baslik('GELEN MAÇ DAVETLERİ'),
          if (davetler.isEmpty) bos('Bekleyen maç daveti yok.'),
          ...davetler.map((d) => satir(
            (d['other_name'] ?? 'Arkadaşın').toString() + ' · Karışık Sorular',
            'Maça katıl', () => davetiKabulEt(d))),
          baslik('GÖNDERDİĞİM DAVETLER'),
          if (gidenDavetler.isEmpty) bos('Bekleyen gönderilmiş davetin yok.'),
          ...gidenDavetler.map((d) => satir(
            (d['other_name'] ?? 'Arkadaşın').toString() + ' · Karışık Sorular',
            'Bekleme odası', () async {
              await Navigator.push(context, MaterialPageRoute(
                builder: (_) => ArkadasMacSayfasi(matchId: d['id'].toString())));
              await yukle();
            })),
          baslik('DEVAM EDEN MAÇLAR'),
          if (aktifMaclar.isEmpty) bos('Devam eden maçın yok.'),
          ...aktifMaclar.map((d) => satir(
            (d['other_name'] ?? 'Arkadaşın').toString() + ' · Karışık Sorular',
            'Maça dön', () async {
              await Navigator.push(context, MaterialPageRoute(
                builder: (_) => ArkadasMacSayfasi(matchId: d['id'].toString())));
              await yukle();
            })),
          baslik('ARKADAŞLARIM'),
          if (arkadaslar.isEmpty) bos('Henüz arkadaş eklemedin.'),
          ...arkadaslar.map((p) => satir(p['display_name'].toString(), 'OYNA', () => macDaveti(p))),
          const Padding(padding: EdgeInsets.only(top: 20),
            child: Text('Her soru için 30 saniye. İlk doğru cevap 1 puan kazandırır.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white70))),
        ])),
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
  final TextEditingController answer = TextEditingController();
  Timer? timer;
  Map<String, dynamic>? state;
  bool loading = true, sending = false, advancing = false;
  int seconds = 30;
  String? feedback;

  @override
  void initState() {
    super.initState();
    refreshState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }
  @override
  void dispose() { timer?.cancel(); answer.dispose(); super.dispose(); }

  Future<void> refreshState() async {
    try {
      final raw = await db.rpc('get_friend_match_state', params: {'p_match_id': widget.matchId});
      final data = Map<String, dynamic>.from(raw as Map);
      final started = DateTime.parse(data['round_started_at'].toString()).toLocal();
      final elapsed = DateTime.now().difference(started).inSeconds;
      if (!mounted) return;
      setState(() {
        state = data;
        seconds = (30 - elapsed).clamp(0, 30).toInt();
        loading = false;
      });
      if (data['status'] == 'completed') timer?.cancel();
      if (data['status'] == 'active' && (data['winner_id'] != null || seconds == 0)) advanceRound();
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  void tick() {
    if (!mounted || state == null) return;
    if (state!['status'] == 'pending') {
      refreshState();
      return;
    }
    if (state!['status'] != 'active') return;
    if (seconds > 0) setState(() => seconds--);
    if (seconds == 0 || state!['winner_id'] != null) advanceRound();
    else if (seconds % 2 == 0) refreshState();
  }

  Future<void> submitAnswer() async {
    if (sending || seconds == 0 || state?['winner_id'] != null || answer.text.trim().isEmpty) return;
    setState(() => sending = true);
    try {
      final raw = await db.rpc('submit_friend_match_answer', params: {
        'p_match_id': widget.matchId, 'p_answer': answer.text.trim(),
      });
      final result = Map<String, dynamic>.from(raw as Map);
      if (!mounted) return;
      setState(() {
        feedback = result['result'] == 'correct' ? 'Doğru! Bu sorunun puanı senin!'
          : result['result'] == 'wrong' ? 'Yanlış cevap, tekrar dene.' : 'Soru süresi doldu.';
        if (result['result'] == 'wrong') answer.clear();
      });
      await refreshState();
    } catch (e) {
      if (mounted) setState(() => feedback = 'Cevap gönderilemedi.');
    } finally { if (mounted) setState(() => sending = false); }
  }

  Future<void> advanceRound() async {
    if (advancing || state == null || state!['status'] != 'active') return;
    advancing = true;
    try {
      final raw = await db.rpc('advance_friend_match', params: {'p_match_id': widget.matchId});
      final result = Map<String, dynamic>.from(raw as Map);
      if (result['result'] == 'next' && mounted) {
        answer.clear();
        setState(() => feedback = null);
      }
      await refreshState();
    } catch (_) { await refreshState(); }
    finally { advancing = false; }
  }

  Widget scoreCard(String name, int score) => Expanded(child: Container(
    padding: const EdgeInsets.all(12), margin: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(color: const Color(0xFF32105A), borderRadius: BorderRadius.circular(14)),
    child: Column(children: [
      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
      Text(score.toString() + ' ⭐', style: const TextStyle(color: Color(0xFFFFD34F), fontSize: 22, fontWeight: FontWeight.w900)),
    ])));

  @override
  Widget build(BuildContext context) {
    final players = (state?['players'] as List?) ?? [];
    final me = players.where((p) => p['user_id'] == db.auth.currentUser?.id).toList();
    final opponent = players.where((p) => p['user_id'] != db.auth.currentUser?.id).toList();
    if (loading && state == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (state?['status'] == 'completed') {
      final sorted = [...players]..sort((a, b) =>
        ((b['score'] as num?) ?? 0).compareTo((a['score'] as num?) ?? 0));
      final myPlayer = players.where((p) => p['user_id'] == db.auth.currentUser?.id).toList();
      final rivalPlayer = players.where((p) => p['user_id'] != db.auth.currentUser?.id).toList();
      final myScore = myPlayer.isEmpty ? 0 : ((myPlayer.first['score'] as num?) ?? 0).toInt();
      final rivalScore = rivalPlayer.isEmpty ? 0 : ((rivalPlayer.first['score'] as num?) ?? 0).toInt();
      final tied = myScore == rivalScore;
      final iWon = myScore > rivalScore;
      return Scaffold(
        backgroundColor: const Color(0xFF100020),
        appBar: AppBar(
          backgroundColor: const Color(0xFF100020),
          title: const Text('MAÇ SONUCU', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD34F), size: 92),
                const SizedBox(height: 12),
                Text(
                  tied ? 'BERABERE!' : iWon ? 'TEBRİKLER, KAZANDIN!' : 'MAÇ TAMAMLANDI',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFFFD34F), fontSize: 25, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                const Text('MAÇ SKORU', style: TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 2)),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF32105A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFFD34F), width: 2),
                      boxShadow: const [BoxShadow(color: Color(0x66B000FF), blurRadius: 12)],
                    ),
                    child: Column(children: [
                      Text(myPlayer.isEmpty ? 'Sen' : myPlayer.first['display_name'].toString(),
                        textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(myScore.toString(), style: const TextStyle(color: Color(0xFFFFD34F), fontSize: 42, fontWeight: FontWeight.w900)),
                      const Text('PUAN', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      if (iWon && !tied) const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('KAZANAN', style: TextStyle(color: Color(0xFFFFD34F), fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  )),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text('-', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  ),
                  Expanded(child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF32105A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE83BFF), width: 2),
                    ),
                    child: Column(children: [
                      Text(rivalPlayer.isEmpty ? 'Arkadaşın' : rivalPlayer.first['display_name'].toString(),
                        textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(rivalScore.toString(), style: const TextStyle(color: Color(0xFFFFD34F), fontSize: 42, fontWeight: FontWeight.w900)),
                      const Text('PUAN', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      if (!iWon && !tied) const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('KAZANAN', style: TextStyle(color: Color(0xFFFFD34F), fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  )),
                ]),
                const SizedBox(height: 18),
                const Text('Maç skoru kaydedildi.', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 22),
                SizedBox(width: double.infinity, child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD34F),
                    foregroundColor: const Color(0xFF260044),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('ARKADAŞ MODUNA DÖN', style: TextStyle(fontWeight: FontWeight.w900)),
                )),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFF16072F),
      appBar: AppBar(title: const Text('ARKADAŞ MAÇI'), backgroundColor: const Color(0xFF291052), foregroundColor: Colors.white),
      body: state?['status'] == 'pending'
        ? const Center(child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Davet gönderildi. Arkadaşının maça katılması bekleniyor...',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ))
        : Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Row(children: [
          scoreCard(me.isEmpty ? 'Sen' : me.first['display_name'].toString(), me.isEmpty ? 0 : me.first['score'] as int),
          scoreCard(opponent.isEmpty ? 'Arkadaşın' : opponent.first['display_name'].toString(), opponent.isEmpty ? 0 : opponent.first['score'] as int),
        ]),
        const SizedBox(height: 24),
        Text('SORU ' + (state?['current_round'] ?? 1).toString() + ' / ' + (state?['total_rounds'] ?? 20).toString(),
          style: const TextStyle(color: Color(0xFFFFD34F), fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text(seconds.toString(), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900)),
        const SizedBox(height: 18),
        Container(width: double.infinity, padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: const Color(0xFF32105A), borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE83BFF))),
          child: Text(state?['question']?.toString() ?? 'Soru yükleniyor...',
            textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
        const SizedBox(height: 18),
        TextField(controller: answer, textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20),
          decoration: const InputDecoration(hintText: 'Cevabını yaz', hintStyle: TextStyle(color: Colors.white54))),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: sending || seconds == 0 || state?['winner_id'] != null ? null : submitAnswer,
          child: Text(sending ? 'GÖNDERİLİYOR' : 'CEVABI GÖNDER'))),
        if (feedback != null) Padding(padding: const EdgeInsets.all(10),
          child: Text(feedback!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      ])),
    );
  }
}
