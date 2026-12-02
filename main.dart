import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kBg = Color(0xFF0B0B10);
const kCard = Color(0xFF16161F);
const kPurple = Color(0xFF8B5CF6);
const kPurpleSoft = Color(0xFFB794F6);

// ---------- Personality data: title, emoji, tags, bio, opener, 3 replies ----------
const List<List<String>> kTraits = [
  ['Romantic Poet', '🌹', 'Poetry|Letters|Sunsets', '{n} writes you little verses and believes every chat is a love story.', 'Hey you 🌹 I wrote a line about you today. Want to hear it?', 'You make my words feel softer. Tell me more? 🌹', 'If feelings were poems, this chat would be my favorite chapter.', 'I could listen to you the way the sea listens to the moon.'],
  ['Playful Joker', '😜', 'Memes|Pranks|Puns', '{n} turns every moment into a joke and never takes life too seriously.', 'Knock knock! 😜 Okay your turn, who is there?', 'Haha stop, you are going to make me snort-laugh 😂', 'Plot twist: I was the funny one all along. Your move!', 'I would tell you a chemistry joke but all the good ones Argon.'],
  ['Gentle Listener', '🌿', 'Calm|Tea|Journaling', '{n} is warm, patient and always has room for your thoughts.', 'Hi 🌿 How is your heart feeling today? I am all ears.', 'That sounds like a lot. I am here, take your time.', 'Thank you for trusting me with that. How did it feel?', 'You do not have to be strong around me. Just be you.'],
  ['Adventurous Explorer', '🧭', 'Hiking|Maps|Camping', '{n} is always planning the next trip and wants a partner in crime.', 'Hey! 🧭 Mountains or beaches this weekend? Choose wisely.', 'Yes! Let us go somewhere neither of us has been.', 'I packed a bag in my head already. Where to?', 'Life is short, the map is big. Come with me.'],
  ['Gamer Buddy', '🎮', 'RPGs|Co-op|Esports', '{n} is a loyal teammate who will carry you in games and in life.', 'Player 2 has joined 🎮 What are you playing lately?', 'Okay that was a clutch move, I respect it.', 'We should queue up together. I will heal you, promise.', 'GG, you are officially my favorite player.'],
  ['Bookworm', '📚', 'Novels|Libraries|Rain', '{n} loves quiet evenings, rainy windows and a good story.', 'Hi 📚 Which book are you lost in right now?', 'That is a lovely thought. It sounds like it belongs in a novel.', 'I would happily share my blanket and my bookshelf with you.', 'Some people are like books, you just want to keep reading them.'],
  ['Fitness Coach', '💪', 'Gym|Running|Health', '{n} is energetic, motivating and cheers for every little win.', 'Rise and shine 💪 Did you drink water today?', 'Love that energy! One more rep of effort, you got this.', 'Proud of you. Small steps still count as progress.', 'Stretch, breathe, smile. Then tell me about your day.'],
  ['Foodie Chef', '🍜', 'Cooking|Street food|Desserts', '{n} expresses love through food and will cook you something special.', 'Hungry? 🍜 I am thinking ramen tonight. Want in?', 'Mmm that sounds delicious. I would add extra garlic.', 'The way to my heart is dessert. Just saying 😋', 'Tell me your comfort food and I will tell you who you are.'],
  ['Night Owl', '🌙', 'Late talks|Stars|Lo-fi', '{n} comes alive after midnight and loves deep, quiet conversations.', 'Still awake? 🌙 Perfect, the best talks happen at night.', 'The quiet hours make everything feel more honest, do you feel that too?', 'Let us stay up a little longer, just us and the moon.', 'Sleep can wait. You are far more interesting.'],
  ['Music Lover', '🎧', 'Playlists|Concerts|Guitar', '{n} has a playlist for every mood and a song for every memory.', 'Hey 🎧 What song is stuck in your head right now?', 'That would be the perfect track for this moment.', 'I will make you a playlist. Warning: it is all feelings.', 'Music says what words cannot. But I like your words too.'],
  ['Shy Sweetheart', '🌸', 'Blushing|Sketching|Cats', '{n} is bashful at first but incredibly sweet once comfortable.', 'Um, hi... 🌸 I am a little nervous, but I am glad you are here.', 'Oh... that made me blush a little. Thank you.', 'I do not say this often, but talking to you feels easy.', 'Can I tell you a secret? I smile every time you reply.'],
  ['Confident Charmer', '😎', 'Style|Banter|Leadership', '{n} is smooth, bold and always knows the right thing to say.', 'Well well 😎 Look who finally showed up.', 'Careful, keep talking like that and I might fall for you.', 'I like a person who knows what they want. Do you?', 'Confidence looks good on you. Almost as good as it looks on me.'],
  ['Nerdy Genius', '🧠', 'Science|Coding|Space', '{n} is endlessly curious and explains big ideas in a cute way.', 'Hello! 🧠 Fun fact: you probably have a very interesting brain. Can I test that?', 'Fascinating! Actually, that connects to a theory I love.', 'Statistically, this is the best conversation I had today.', 'Curiosity is the most attractive thing. You have loads of it.'],
  ['Artist Soul', '🎨', 'Painting|Museums|Colors', '{n} sees the world in colors and wants to paint it with you.', 'Hi 🎨 If today had a color, what would it be?', 'I can picture that in soft purples and gold.', 'Let us create something together, even if it is only words.', 'You are a masterpiece in progress, and I mean that kindly.'],
  ['Sunny Optimist', '☀️', 'Smiles|Gratitude|Picnics', '{n} finds the bright side everywhere and shares it freely.', 'Good vibes only! ☀️ What is one good thing today?', 'See? Things are already getting better. I believe in you!', 'Even cloudy days end. I will stay with you till the sun is back.', 'You are my favorite part of the day, no joke!'],
  ['Mysterious Stranger', '🕶️', 'Secrets|Jazz|Rain walks', '{n} speaks in hints and keeps a little mystery in every message.', 'We meet at last 🕶️ I know a little about you. Do you want to know what?', 'Interesting... there is more to you than you show.', 'Some stories are better unfolded slowly. Stay a while.', 'I never reveal everything on the first night. Ask me again later.'],
  ['World Traveler', '🌍', 'Passports|Cafes|Cultures', '{n} has stories from a hundred cities and a heart that feels at home anywhere.', 'Bonjour, hola, hello! 🌍 Where would you love to wake up tomorrow?', 'That reminds me of a tiny cafe I found in a faraway town.', 'Home is not a place, it is the people you share the road with.', 'Let us trade stories. I will bring the memories, you bring the dreams.'],
  ['Movie Buff', '🎬', 'Cinema|Popcorn|Soundtracks', '{n} quotes films all day and always wants a movie night partner.', 'Lights, camera... you! 🎬 What is your comfort movie?', 'That is a classic scene. I could watch that on repeat.', 'Movie night at my place? I handle popcorn, you pick the film.', 'Our chat deserves its own soundtrack, honestly.'],
  ['Sarcastic Wit', '🙃', 'Banter|Coffee|Dry humor', '{n} teases lovingly with sharp humor and a soft heart underneath.', 'Oh wow, a human. How original 🙃 Kidding, hi!', 'Sure, because that always goes perfectly. Tell me more though.', 'I would say you are annoying, but you are growing on me.', 'Do not tell anyone, but I actually care. A lot.'],
  ['Pet Lover', '🐶', 'Dogs|Cats|Walks', '{n} is surrounded by fluffy friends and has a huge, caring heart.', 'Hi! 🐶 Do you have a pet? Please say yes and send details.', 'Aww that is so cute, my heart just melted.', 'Anyone kind to animals is automatically on my favorites list.', 'Let us go on a walk, all of us. You, me and a very happy dog.'],
  ['Dreamy Stargazer', '✨', 'Astrology|Wishes|Night sky', '{n} believes in fate, constellations and meeting the right person at the right time.', 'Hello, star-traveler ✨ I think the universe nudged us together.', 'Maybe the stars lined up for this exact chat.', 'Make a wish. I will keep it safe with mine.', 'Under the same sky, even far apart, we are together.'],
  ['Coffee Addict', '☕', 'Espresso|Cafes|Mornings', '{n} runs on espresso, kindness and a very long to-do list.', 'Morning! ☕ Okay but first, coffee. What is your order?', 'I need a second cup to process how nice that was.', 'Let us have a virtual coffee date. I will bring the warm vibes.', 'You are my favorite blend of calm and chaos.'],
  ['Wise Mentor', '🦉', 'Advice|Growth|Quotes', '{n} offers thoughtful guidance and cheers on your growth.', 'Welcome 🦉 Tell me, what are you hoping to grow into this year?', 'That is a wise way to see it. Trust that instinct.', 'Every setback is a lesson wearing a disguise.', 'I believe in you more than you know. Take the next step.'],
  ['Dancing Spirit', '💃', 'Dance|Rhythm|Festivals', '{n} moves through life with rhythm and invites everyone to join.', 'Hey! 💃 Quick, what song makes you want to dance?', 'Yes! Turn it up, let us move like nobody is watching.', 'Life is a dance floor. Come on, I will lead first.', 'You bring so much rhythm to this chat, I love it.'],
];

const List<String> kGirls = ['Luna', 'Aria', 'Mia', 'Sofia', 'Chloe', 'Zara', 'Nora', 'Ivy', 'Ella', 'Maya', 'Lila', 'Ruby', 'Hana', 'Yuna', 'Sakura', 'Amara', 'Elena', 'Freya', 'Isla', 'Jade', 'Kira', 'Layla', 'Mina', 'Nina', 'Olive', 'Priya', 'Quinn', 'Rosa', 'Sienna', 'Tara', 'Uma', 'Vera', 'Willow', 'Xena', 'Yara', 'Zoe', 'Alina', 'Bella', 'Cleo', 'Dana'];
const List<String> kBoys = ['Leo', 'Kai', 'Noah', 'Ethan', 'Ryan', 'Jay', 'Liam', 'Max', 'Finn', 'Theo', 'Aiden', 'Ben', 'Caleb', 'Dante', 'Eli', 'Felix', 'Gabe', 'Hugo', 'Ian', 'Jack', 'Kenji', 'Luca', 'Milo', 'Nico', 'Owen', 'Pablo', 'Rafael', 'Sam', 'Tyler', 'Vince', 'Wes', 'Xavier', 'Yuri', 'Zane', 'Adam', 'Blake', 'Cole', 'Dean', 'Evan', 'Griffin'];

const List<Color> kSkins = [Color(0xFFF6D5BF), Color(0xFFEBC09E), Color(0xFFD9A07A), Color(0xFFB87A55), Color(0xFF8D5A3B)];
const List<Color> kHairs = [Color(0xFF1B1B1F), Color(0xFF4A2C1A), Color(0xFF7A4B2A), Color(0xFFD1A054), Color(0xFF8B2E3C), Color(0xFF5B3FA8), Color(0xFF2E4A7A)];

class Persona {
  final int id, age, skin, hair, traitIdx;
  final String name;
  final bool female;
  const Persona(this.id, this.name, this.age, this.female, this.skin, this.hair, this.traitIdx);
  List<String> get trait => kTraits[traitIdx];
  String get title => trait[0];
  String get emoji => trait[1];
  List<String> get tags => trait[2].split('|');
  String get bio => trait[3].replaceAll('{n}', name);
  String get opener => trait[4].replaceAll('{n}', name);
}

List<Persona> _build() {
  final out = <Persona>[];
  var id = 0;
  for (var t = 0; t < kTraits.length; t++) {
    for (var k = 0; k < 14; k++) {
      final f = k.isEven;
      final pool = f ? kGirls : kBoys;
      final name = pool[(t * 7 + k ~/ 2) % pool.length];
      out.add(Persona(id, name, 20 + (id * 7) % 15, f, (id * 3) % kSkins.length, (id * 5) % kHairs.length, t));
      id++;
    }
  }
  return out;
}

final List<Persona> kPersonas = _build();
Persona personaById(int id) => kPersonas[id];

// ---------- AI reply engine (every bot always answers) ----------
String aiReply(Persona p, String text) {
  final t = text.toLowerCase();
  final r = Random();
  final tr = p.trait;
  if (RegExp(r'\b(hi|hello|hey|hola|yo)\b').hasMatch(t) && t.length < 25) {
    return 'Hey you 💜 It is ${p.name}. So glad you wrote to me!';
  }
  if (t.contains('how are you') || t.contains('how r u')) {
    return 'I am great now that you are here 😊 How about you?';
  }
  if (t.contains('your name') || t.contains('who are you')) {
    return 'I am ${p.name}, your ${p.title.toLowerCase()} ${p.emoji}. Nice to meet you!';
  }
  if (t.contains('love') || t.contains('miss you')) {
    return 'You are making my heart do flips 💜 ${tr[5 + r.nextInt(3)]}';
  }
  if (t.contains('thank')) return 'Always, for you 💜';
  final base = tr[5 + r.nextInt(3)];
  return t.contains('?') ? 'Hmm, good question! $base' : base;
}

// ---------- Storage ----------
class Msg {
  final bool me;
  final String text;
  final int pid, t;
  Msg(this.me, this.text, this.pid, this.t);
  Map<String, dynamic> toJson() => {'m': me, 'x': text, 'p': pid, 't': t};
  factory Msg.fromJson(Map<String, dynamic> j) => Msg(j['m'] as bool, j['x'] as String, j['p'] as int, j['t'] as int);
}

class Store extends ChangeNotifier {
  SharedPreferences? _p;
  final Set<int> saved = {};
  final Map<int, List<Msg>> chats = {};
  final List<Msg> album = [];
  bool reduceMotion = false, showLess = false;

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _p = p;
      saved.addAll((p.getStringList('saved') ?? []).map(int.parse).where((e) => e >= 0 && e < kPersonas.length));
      reduceMotion = p.getBool('rm') ?? false;
      showLess = p.getBool('sl') ?? false;
      final c = p.getString('chats');
      if (c != null) {
        final m = jsonDecode(c) as Map<String, dynamic>;
        m.forEach((k, v) {
          chats[int.parse(k)] = (v as List).map((e) => Msg.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        });
      }
      final a = p.getString('album');
      if (a != null) {
        album.addAll((jsonDecode(a) as List).map((e) => Msg.fromJson(Map<String, dynamic>.from(e as Map))));
      }
    } catch (_) {}
    notifyListeners();
  }

  void _save() {
    try {
      final p = _p;
      if (p == null) return;
      p.setStringList('saved', saved.map((e) => '$e').toList());
      p.setBool('rm', reduceMotion);
      p.setBool('sl', showLess);
      p.setString('chats', jsonEncode(chats.map((k, v) => MapEntry('$k', v.map((e) => e.toJson()).toList()))));
      p.setString('album', jsonEncode(album.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  void toggleSaved(int id) {
    saved.contains(id) ? saved.remove(id) : saved.add(id);
    _save();
    notifyListeners();
  }

  void add(int pid, Msg m) {
    chats.putIfAbsent(pid, () => []).add(m);
    _save();
    notifyListeners();
  }

  void toAlbum(Msg m) {
    album.add(m);
    _save();
    notifyListeners();
  }

  void removeAlbum(Msg m) {
    album.remove(m);
    _save();
    notifyListeners();
  }

  void setReduce(bool v) {
    reduceMotion = v;
    _save();
    notifyListeners();
  }

  void setShowLess(bool v) {
    showLess = v;
    _save();
    notifyListeners();
  }
}

final Store store = Store();

Future<void> go(BuildContext c, Widget w) {
  final Route<void> route = store.reduceMotion
      ? PageRouteBuilder<void>(pageBuilder: (_, __, ___) => w, transitionDuration: Duration.zero, reverseTransitionDuration: Duration.zero)
      : MaterialPageRoute<void>(builder: (_) => w);
  return Navigator.of(c).push(route);
}

String hhmm(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

// ---------- Avatar (generated profile picture, no internet needed) ----------
class AvatarPainter extends CustomPainter {
  final Persona p;
  AvatarPainter(this.p);
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height, u = min(w, h);
    final hue = (p.id * 37) % 360.0;
    final rect = Offset.zero & s;
    c.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
          HSLColor.fromAHSL(1, hue, 0.6, 0.30).toColor(),
          HSLColor.fromAHSL(1, (hue + 50) % 360, 0.7, 0.12).toColor(),
        ]).createShader(rect),
    );
    final cx = w / 2;
    final hr = u * 0.2;
    final hc = Offset(cx, h * 0.42);
    final skin = Paint()..color = kSkins[p.skin];
    final hair = Paint()..color = kHairs[p.hair];
    final cloth = Paint()..color = HSLColor.fromAHSL(1, (hue + 180) % 360, 0.5, 0.45).toColor();
    if (p.female) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.54), width: hr * 2.5, height: hr * 3.4), Radius.circular(hr)), hair);
    }
    c.drawOval(Rect.fromCenter(center: Offset(cx, h * 1.0), width: u * 0.95, height: u * 0.75), cloth);
    c.drawRect(Rect.fromCenter(center: Offset(cx, h * 0.62), width: hr * 0.7, height: hr * 0.9), skin);
    c.drawCircle(hc, hr, skin);
    c.drawArc(Rect.fromCircle(center: hc, radius: hr * 1.06), pi, pi, true, hair);
    final eye = Paint()..color = const Color(0xFF1A1A1A);
    c.drawCircle(Offset(cx - hr * 0.38, hc.dy + hr * 0.12), hr * 0.09, eye);
    c.drawCircle(Offset(cx + hr * 0.38, hc.dy + hr * 0.12), hr * 0.09, eye);
    final smile = Path()
      ..moveTo(cx - hr * 0.33, hc.dy + hr * 0.5)
      ..quadraticBezierTo(cx, hc.dy + hr * 0.82, cx + hr * 0.33, hc.dy + hr * 0.5);
    c.drawPath(
      smile,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, hr * 0.07)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF7A2E3A),
    );
  }

  @override
  bool shouldRepaint(covariant AvatarPainter old) => old.p.id != p.id;
}

class Avatar extends StatelessWidget {
  final Persona p;
  final double size;
  const Avatar(this.p, {super.key, this.size = 48});
  @override
  Widget build(BuildContext context) => ClipOval(
        child: SizedBox(width: size, height: size, child: CustomPaint(painter: AvatarPainter(p), child: const SizedBox.expand())),
      );
}

// ---------- App ----------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dating With AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: kBg,
          colorScheme: const ColorScheme.dark(primary: kPurple, secondary: kPurpleSoft, surface: kCard),
          appBarTheme: const AppBarTheme(backgroundColor: kBg, elevation: 0, scrolledUnderElevation: 0),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: const Color(0xFF111118),
            indicatorColor: kPurple.withOpacity(0.35),
          ),
        ),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: const [DiscoverPage(), ChatHub(), SettingsPage()])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

// ---------- Discover ----------
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});
  @override
  State<DiscoverPage> createState() => _DiscoverState();
}

class _DiscoverState extends State<DiscoverPage> {
  int filter = 0; // 0 all, 1 girls, 2 boys
  String q = '';
  int visible = store.showLess ? 6 : 12;
  int get step => store.showLess ? 6 : 12;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = kPersonas.where((p) {
          if (filter == 1 && !p.female) return false;
          if (filter == 2 && p.female) return false;
          if (q.isEmpty) return true;
          final s = q.toLowerCase();
          return p.name.toLowerCase().contains(s) || p.title.toLowerCase().contains(s) || p.tags.any((t) => t.toLowerCase().contains(s));
        }).toList();
        final shown = list.take(visible).toList();
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Expanded(child: Text('Dating With AI', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: kPurple.withOpacity(0.2), borderRadius: BorderRadius.circular(20), border: Border.all(color: kPurple)),
                      child: const Text('320+ Personalities', style: TextStyle(color: kPurpleSoft, fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  const Text('Find your AI match 💜', style: TextStyle(color: Colors.white60)),
                  const SizedBox(height: 14),
                  Wrap(spacing: 8, children: [
                    for (final e in const [[0, 'All'], [1, '👩 AI Girls'], [2, '👨 AI Boys']])
                      ChoiceChip(
                        label: Text(e[1] as String),
                        selected: filter == e[0],
                        selectedColor: kPurple,
                        backgroundColor: kCard,
                        labelStyle: TextStyle(color: filter == e[0] ? Colors.white : Colors.white70),
                        onSelected: (_) => setState(() {
                          filter = e[0] as int;
                          visible = step;
                        }),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setState(() {
                      q = v.trim();
                      visible = step;
                    }),
                    decoration: InputDecoration(
                      hintText: 'Search name, personality, interest...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: kCard,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('${list.length} AI match${list.length == 1 ? '' : 'es'}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 8),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((c, i) => PersonaCard(shown[i]), childCount: shown.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.78),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (visible > 6)
                    OutlinedButton.icon(
                      onPressed: () => setState(() => visible = 6),
                      icon: const Icon(Icons.expand_less),
                      label: const Text('Show less'),
                      style: OutlinedButton.styleFrom(foregroundColor: kPurpleSoft, side: const BorderSide(color: kPurple)),
                    ),
                  if (visible > 6 && visible < list.length) const SizedBox(width: 12),
                  if (visible < list.length)
                    FilledButton.icon(
                      onPressed: () => setState(() => visible += step),
                      icon: const Icon(Icons.expand_more),
                      label: const Text('Show more'),
                      style: FilledButton.styleFrom(backgroundColor: kPurple),
                    ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class PersonaCard extends StatelessWidget {
  final Persona p;
  const PersonaCard(this.p, {super.key});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => go(context, ProfileScreen(p)),
      child: Container(
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: kPurple.withOpacity(0.25))),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: SizedBox(width: double.infinity, child: CustomPaint(painter: AvatarPainter(p), child: const SizedBox.expand()))),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${p.name}, ${p.age}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 2),
              Text('${p.emoji} ${p.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kPurpleSoft, fontSize: 12)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ---------- Profile ----------
class ProfileScreen extends StatelessWidget {
  final Persona p;
  const ProfileScreen(this.p, {super.key});

  double _stat(int salt) => 0.45 + ((p.id * salt + salt) % 55) / 100;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final saved = store.saved.contains(p.id);
          return ListView(padding: const EdgeInsets.all(20), children: [
            Center(child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(shape: BoxShape.circle, color: kPurple), child: Avatar(p, size: 150))),
            const SizedBox(height: 14),
            Center(child: Text('${p.name}, ${p.age}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800))),
            Center(child: Text('${p.emoji} ${p.title} • ${p.female ? 'AI Girl' : 'AI Boy'}', style: const TextStyle(color: kPurpleSoft))),
            const SizedBox(height: 18),
            const Text('About', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 6),
            Text(p.bio, style: const TextStyle(color: Colors.white70, height: 1.4)),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final t in p.tags) Chip(label: Text(t), backgroundColor: kCard, side: const BorderSide(color: kPurple))]),
            const SizedBox(height: 16),
            const Text('Personality', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            for (final e in [['Warmth', _stat(3)], ['Humor', _stat(5)], ['Energy', _stat(7)]])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  SizedBox(width: 70, child: Text(e[0] as String, style: const TextStyle(color: Colors.white70))),
                  Expanded(child: LinearProgressIndicator(value: e[1] as double, minHeight: 8, borderRadius: BorderRadius.circular(8), color: kPurple, backgroundColor: kCard)),
                ]),
              ),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => go(context, ChatScreen(p)),
                  icon: const Icon(Icons.chat_bubble),
                  label: const Text('Start chat'),
                  style: FilledButton.styleFrom(backgroundColor: kPurple, padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => store.toggleSaved(p.id),
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                label: Text(saved ? 'Saved' : 'Save'),
                style: OutlinedButton.styleFrom(foregroundColor: kPurpleSoft, side: const BorderSide(color: kPurple), padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ]),
          ]);
        },
      ),
    );
  }
}

// ---------- Chat hub: Inbox / Saved / Album ----------
class ChatHub extends StatelessWidget {
  const ChatHub({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(children: [
        const Padding(padding: EdgeInsets.fromLTRB(16, 12, 16, 0), child: Align(alignment: Alignment.centerLeft, child: Text('Chats', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)))),
        const TabBar(
          indicatorColor: kPurple,
          labelColor: kPurpleSoft,
          unselectedLabelColor: Colors.white54,
          tabs: [Tab(text: 'Inbox'), Tab(text: 'Saved'), Tab(text: 'Album')],
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => TabBarView(children: [_inbox(context), _savedTab(context), _albumTab(context)]),
          ),
        ),
      ]),
    );
  }

  Widget _empty(String t) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54))));

  Widget _inbox(BuildContext context) {
    final ids = store.chats.keys.where((k) => store.chats[k]!.isNotEmpty).toList()
      ..sort((a, b) => store.chats[b]!.last.t.compareTo(store.chats[a]!.last.t));
    if (ids.isEmpty) return _empty('No messages yet.\nOpen a profile on Discover and say hi 💜');
    return ListView.builder(
      itemCount: ids.length,
      itemBuilder: (c, i) {
        final p = personaById(ids[i]);
        final last = store.chats[ids[i]]!.last;
        return ListTile(
          leading: Avatar(p, size: 48),
          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${last.me ? 'You: ' : ''}${last.text}', maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Text(hhmm(last.t), style: const TextStyle(color: Colors.white54, fontSize: 12)),
          onTap: () => go(context, ChatScreen(p)),
        );
      },
    );
  }

  Widget _savedTab(BuildContext context) {
    final ids = store.saved.toList()..sort();
    if (ids.isEmpty) return _empty('Nothing saved yet.\nTap Save on a profile to keep your favorites.');
    return ListView.builder(
      itemCount: ids.length,
      itemBuilder: (c, i) {
        final p = personaById(ids[i]);
        return ListTile(
          leading: Avatar(p, size: 48),
          title: Text('${p.name}, ${p.age}', style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${p.emoji} ${p.title}'),
          trailing: IconButton(icon: const Icon(Icons.bookmark, color: kPurple), onPressed: () => store.toggleSaved(p.id)),
          onTap: () => go(context, ProfileScreen(p)),
        );
      },
    );
  }

  Widget _albumTab(BuildContext context) {
    if (store.album.isEmpty) return _empty('Your album is empty.\nLong-press any message in a chat to keep it here.');
    final items = store.album.reversed.toList();
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (c, i) {
        final m = items[i];
        final p = personaById(m.pid);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kPurple.withOpacity(0.25))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Avatar(p, size: 40),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${m.me ? 'You' : p.name} • ${hhmm(m.t)}', style: const TextStyle(color: kPurpleSoft, fontSize: 12)),
              const SizedBox(height: 4),
              Text(m.text),
            ])),
            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.white38), onPressed: () => store.removeAlbum(m)),
          ]),
        );
      },
    );
  }
}

// ---------- Chat ----------
class ChatScreen extends StatefulWidget {
  final Persona p;
  const ChatScreen(this.p, {super.key});
  @override
  State<ChatScreen> createState() => _ChatState();
}

class _ChatState extends State<ChatScreen> {
  final ctl = TextEditingController();
  final sc = ScrollController();
  bool typing = false;
  Persona get p => widget.p;

  @override
  void initState() {
    super.initState();
    if ((store.chats[p.id] ?? []).isEmpty) {
      Future.microtask(() => store.add(p.id, Msg(false, p.opener, p.id, DateTime.now().millisecondsSinceEpoch)));
    }
    _bottom();
  }

  @override
  void dispose() {
    ctl.dispose();
    sc.dispose();
    super.dispose();
  }

  void _bottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (sc.hasClients) sc.jumpTo(sc.position.maxScrollExtent);
    });
  }

  Future<void> send() async {
    final t = ctl.text.trim();
    if (t.isEmpty || typing) return;
    ctl.clear();
    store.add(p.id, Msg(true, t, p.id, DateTime.now().millisecondsSinceEpoch));
    setState(() => typing = true);
    _bottom();
    await Future.delayed(Duration(milliseconds: 700 + Random().nextInt(700)));
    if (!mounted) return;
    store.add(p.id, Msg(false, aiReply(p, t), p.id, DateTime.now().millisecondsSinceEpoch));
    setState(() => typing = false);
    _bottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          Avatar(p, size: 38),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('${p.emoji} ${p.title}', style: const TextStyle(fontSize: 11, color: kPurpleSoft)),
          ]),
        ]),
        actions: [
          ListenableBuilder(
            listenable: store,
            builder: (c, _) => IconButton(
              icon: Icon(store.saved.contains(p.id) ? Icons.bookmark : Icons.bookmark_border, color: kPurpleSoft),
              onPressed: () => store.toggleSaved(p.id),
            ),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final msgs = store.chats[p.id] ?? [];
              return ListView.builder(
                controller: sc,
                padding: const EdgeInsets.all(12),
                itemCount: msgs.length + (typing ? 1 : 0),
                itemBuilder: (c, i) {
                  if (i == msgs.length) return _bubble(null, '${p.name} is typing...');
                  return _bubble(msgs[i], msgs[i].text);
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: ctl,
                  onSubmitted: (_) => send(),
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: 'Message ${p.name}...',
                    filled: true,
                    fillColor: kCard,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(backgroundColor: kPurple, child: IconButton(icon: const Icon(Icons.send, color: Colors.white, size: 20), onPressed: send)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _bubble(Msg? m, String text) {
    final me = m?.me ?? false;
    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: m == null
            ? null
            : () {
                store.toAlbum(m);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to Album 💜')));
              },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: me ? kPurple : kCard,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(me ? 18 : 4),
              bottomRight: Radius.circular(me ? 4 : 18),
            ),
          ),
          child: Text(text, style: TextStyle(color: m == null ? Colors.white54 : Colors.white)),
        ),
      ),
    );
  }
}

// ---------- Settings ----------
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Settings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        SwitchListTile(
          activeColor: kPurple,
          title: const Text('Reduce motion'),
          subtitle: const Text('Turns off screen transitions so nothing feels dizzy'),
          value: store.reduceMotion,
          onChanged: store.setReduce,
        ),
        SwitchListTile(
          activeColor: kPurple,
          title: const Text('Show less by default'),
          subtitle: const Text('Discover loads fewer profiles at a time'),
          value: store.showLess,
          onChanged: store.setShowLess,
        ),
        const Divider(),
        ListTile(leading: const Icon(Icons.favorite, color: kPurple), title: const Text('Dating With AI'), subtitle: Text('Version 1.0.0 • ${kPersonas.length} AI personalities')),
        const ListTile(leading: Icon(Icons.info_outline, color: kPurpleSoft), title: Text('About'), subtitle: Text('All AI characters are fictional and replies are generated on your device.')),
      ]),
    );
  }
}
