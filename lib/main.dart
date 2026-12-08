import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'game/jigsaw_piece.dart';
import 'services/monetization_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await MonetizationService.instance.initialize(); } catch (e) { debugPrint('Monetization initialization skipped: $e'); }
  runApp(const MissingPiecesApp());
}

const Color ink = Color(0xFF18352D);
const Color forest = Color(0xFF315D4B);
const Color sage = Color(0xFFB8C9B2);
const Color cream = Color(0xFFF5F3EA);
const Color gold = Color(0xFFD8B77A);

class NaturePhoto {
  const NaturePhoto(this.name, this.category, this.url, this.emoji);
  final String name;
  final String category;
  final String url;
  final String emoji;
}

const List<NaturePhoto> naturePhotos = [
  NaturePhoto('Misty Mountains', 'Mountains', 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=1200&q=85', '🏔️'),
  NaturePhoto('Quiet Lake', 'Water', 'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=1200&q=85', '🏞️'),
  NaturePhoto('Ocean Escape', 'Beaches', 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200&q=85', '🌊'),
  NaturePhoto('Wildflower Meadow', 'Flowers', 'https://images.unsplash.com/photo-1490750967868-88aa4486c946?w=1200&q=85', '🌸'),
  NaturePhoto('Forest Path', 'Forests', 'https://images.unsplash.com/photo-1448375240586-882707db888b?w=1200&q=85', '🌲'),
  NaturePhoto('Golden Sunset', 'Sunsets', 'https://images.unsplash.com/photo-1472120435266-53107fd0c44a?w=1200&q=85', '🌅'),
  NaturePhoto('Waterfall Haven', 'Water', 'https://images.unsplash.com/photo-1433086966358-54859d0ed716?w=1200&q=85', '💧'),
  NaturePhoto('Alpine Valley', 'Mountains', 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=1200&q=85', '🌄'),
  NaturePhoto('Tropical Shore', 'Beaches', 'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=1200&q=85', '🏝️'),
  NaturePhoto('Green Canopy', 'Forests', 'https://images.unsplash.com/photo-1511497584788-876760111969?w=1200&q=85', '🌳'),
  NaturePhoto('Pink Blossoms', 'Flowers', 'https://images.unsplash.com/photo-1499002238440-d264edd596ec?w=1200&q=85', '🌺'),
  NaturePhoto('Desert Dunes', 'Landscapes', 'https://images.unsplash.com/photo-1509316785289-025f5b846b35?w=1200&q=85', '🏜️'),
  NaturePhoto('Snowy Peaks', 'Mountains', 'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=1200&q=85', '❄️'),
  NaturePhoto('Calm River', 'Water', 'https://images.unsplash.com/photo-1437482078695-73f5ca6c96e2?w=1200&q=85', '🛶'),
  NaturePhoto('Autumn Woods', 'Forests', 'https://images.unsplash.com/photo-1507371341162-763b5e419408?w=1200&q=85', '🍂'),
  NaturePhoto('Island Blue', 'Beaches', 'https://images.unsplash.com/photo-1510414842594-a61c69b5ae57?w=1200&q=85', '🐚'),
  NaturePhoto('Lavender Fields', 'Flowers', 'https://images.unsplash.com/photo-1494972308805-463bc619d34e?w=1200&q=85', '💜'),
  NaturePhoto('Morning Mist', 'Landscapes', 'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=1200&q=85', '🌤️'),
  NaturePhoto('Wild Coast', 'Beaches', 'https://images.unsplash.com/photo-1500375592092-40eb2168fd21?w=1200&q=85', '🐬'),
  NaturePhoto('Green Hills', 'Landscapes', 'https://images.unsplash.com/photo-1464278533981-50106e6176b1?w=1200&q=85', '🌿'),
];

class ProgressStore {
  static const _levelKey = 'highest_unlocked_level';
  static const _coinsKey = 'player_coins';
  static const _photosKey = 'custom_photo_paths';

  static Future<int> highestUnlocked() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_levelKey) ?? 1;
  }

  static Future<int> coins() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_coinsKey) ?? 0;
  }

  static Future<void> completeLevel(int level) async {
    final p = await SharedPreferences.getInstance();
    final current = p.getInt(_levelKey) ?? 1;
    if (level >= current && level < 50) {
      await p.setInt(_levelKey, level + 1);
    }
    await p.setInt(_coinsKey, (p.getInt(_coinsKey) ?? 0) + 20 + level);
  }

  static Future<bool> spendCoins(int amount) async {
    final p = await SharedPreferences.getInstance();
    final current = p.getInt(_coinsKey) ?? 0;
    if (current < amount) return false;
    await p.setInt(_coinsKey, current - amount);
    return true;
  }

  static Future<void> savePhoto(String path) async {
    final p = await SharedPreferences.getInstance();
    final photos = p.getStringList(_photosKey) ?? <String>[];
    if (!photos.contains(path)) photos.insert(0, path);
    await p.setStringList(_photosKey, photos.take(30).toList());
  }

  static Future<List<String>> photos() async {
    final p = await SharedPreferences.getInstance();
    return p.getStringList(_photosKey) ?? <String>[];
  }
}

class MissingPiecesApp extends StatelessWidget {
  const MissingPiecesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Missing Pieces',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: forest, brightness: Brightness.light),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(backgroundColor: cream, foregroundColor: ink, elevation: 0),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int unlocked = 1;
  int coins = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final values = await Future.wait<Object>([
      ProgressStore.highestUnlocked(),
      ProgressStore.coins(),
      ProgressStore.photos(),
    ]);
    if (!mounted) return;
    setState(() {
      unlocked = values[0] as int;
      coins = values[1] as int;
    });
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 92);
      if (file == null || !mounted) return;
      await ProgressStore.savePhoto(file.path);
      await _refresh();
      _openPuzzle(1, FileImage(File(file.path)), 'Your Photo', isCustom: true);
    } catch (e) {
      _message('Could not open photo picker. Please try again.');
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openPuzzle(int level, ImageProvider image, String title, {bool isCustom = false}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PuzzleScreen(level: level, image: image, imageTitle: title, isCustom: isCustom),
    )).then((_) => _refresh());
  }

  void _showLevels() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * .78,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: sage, borderRadius: BorderRadius.circular(8)))),
            const SizedBox(height: 22),
            const Text('Your journey', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: ink)),
            const SizedBox(height: 5),
            Text('$unlocked of 50 levels unlocked', style: const TextStyle(color: forest)),
            const SizedBox(height: 18),
            Expanded(child: GridView.builder(
              itemCount: 50,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, mainAxisSpacing: 10, crossAxisSpacing: 10),
              itemBuilder: (ctx, i) {
                final level = i + 1;
                final open = level <= unlocked;
                return InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: open ? () {
                    Navigator.pop(ctx);
                    final photo = naturePhotos[(level - 1) % naturePhotos.length];
                    _openPuzzle(level, NetworkImage(photo.url), photo.name);
                  } : () => _message('Complete the previous level to unlock this one.'),
                  child: Container(
                    decoration: BoxDecoration(color: open ? forest : const Color(0xFFE4E6DD), borderRadius: BorderRadius.circular(15)),
                    child: Center(child: open
                      ? Text('$level', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))
                      : const Icon(Icons.lock_rounded, size: 18, color: Color(0xFF9AA69A))),
                  ),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }

  void _openDaily() {
    final day = DateTime.now().day;
    final photo = naturePhotos[(day * 7) % naturePhotos.length];
    _openPuzzle(12, NetworkImage(photo.url), 'Daily • ${photo.name}');
  }

  @override
  Widget build(BuildContext context) {
    final photo = naturePhotos[(unlocked - 1) % naturePhotos.length];
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
            children: [
              Row(children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.extension_rounded, color: Colors.white, size: 25)),
                const SizedBox(width: 11),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('MISSING PIECES', style: TextStyle(fontSize: 16, letterSpacing: 2.1, fontWeight: FontWeight.w900, color: ink)),
                  Text('Every Piece Finds Its Place.', style: TextStyle(fontSize: 11, color: forest, letterSpacing: .3)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)), child: Row(children: [const Icon(Icons.monetization_on_rounded, color: gold, size: 18), const SizedBox(width: 5), Text('$coins', style: const TextStyle(fontWeight: FontWeight.w800, color: ink))])),
              ]),
              const SizedBox(height: 28),
              ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: Stack(alignment: Alignment.bottomLeft, children: [
                  Image.network(photo.url, height: 245, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(height: 245, color: sage, child: const Icon(Icons.landscape, size: 65, color: forest))),
                  Container(height: 245, decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xCC102A22)]))),
                  Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('FIND YOUR MOMENT OF CALM', style: TextStyle(color: Color(0xFFE4D5B5), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 7),
                    const Text('A little peace,\none piece at a time.', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.1, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 15),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF4F0E5), foregroundColor: ink, padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 12)),
                      onPressed: _showLevels,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Continue journey', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ])),
                ]),
              ),
              const SizedBox(height: 25),
              const Text('A new moment awaits', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 5),
              const Text('Take a quiet break with today’s picture.', style: TextStyle(color: Color(0xFF718078))),
              const SizedBox(height: 13),
              Row(children: [
                Expanded(child: _ActionCard(icon: Icons.wb_sunny_outlined, title: 'Daily puzzle', subtitle: 'A fresh challenge', onTap: _openDaily)),
                const SizedBox(width: 12),
                Expanded(child: _ActionCard(icon: Icons.photo_library_outlined, title: 'Your photos', subtitle: 'Make it personal', onTap: _pickPhoto)),
              ]),
              const SizedBox(height: 25),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Explore nature', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
                TextButton(onPressed: _showLevels, child: const Text('All levels')),
              ]),
              SizedBox(
                height: 154,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: naturePhotos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final p = naturePhotos[i];
                    return InkWell(
                      onTap: () => _openPuzzle(unlocked, NetworkImage(p.url), p.name),
                      borderRadius: BorderRadius.circular(19),
                      child: SizedBox(width: 145, child: ClipRRect(
                        borderRadius: BorderRadius.circular(19),
                        child: Stack(fit: StackFit.expand, children: [
                          Image.network(p.url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: sage, child: const Icon(Icons.image_not_supported))),
                          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xB0000000)]))),
                          Positioned(left: 12, bottom: 12, child: Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                        ]),
                      )),
                    );
                  },
                ),
              ),
              const SizedBox(height: 25),
              Container(padding: const EdgeInsets.all(18), decoration: const BoxDecoration(color: Color(0xFFE8EDE4), borderRadius: BorderRadius.all(Radius.circular(20))), child: const Row(children: [
                Icon(Icons.spa_outlined, color: forest, size: 28),
                SizedBox(width: 12),
                Expanded(child: Text('Slow down. Breathe. Let every piece find its place.', style: TextStyle(color: ink, fontWeight: FontWeight.w600, height: 1.35))),
              ])),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: forest, size: 24),
      const SizedBox(height: 17),
      Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: Color(0xFF7D8980), fontSize: 11)),
    ])),
  );
}

class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({super.key, required this.level, required this.image, required this.imageTitle, this.isCustom = false});
  final int level;
  final ImageProvider image;
  final String imageTitle;
  final bool isCustom;
  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  late int rows;
  late List<int> tray;
  late Map<int, int> placed;
  late List<int> rotations;
  Timer? timer;
  int seconds = 0;
  int hints = 3;
  bool completed = false;
  bool preview = false;

  @override
  void initState() {
    super.initState();
    rows = gridForLevel(widget.level);
    tray = List<int>.generate(rows * rows, (i) => i)..shuffle(math.Random(widget.level * 97 + DateTime.now().millisecond));
    placed = <int, int>{};
    rotations = List<int>.filled(rows * rows, 0);
    if (widget.level >= 36) {
      for (var i = 0; i < rotations.length; i++) {
        rotations[i] = math.Random(widget.level * 13 + i).nextInt(4);
      }
    }
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !completed) setState(() => seconds++);
    });
  }

  static int gridForLevel(int level) {
    if (level <= 5) return 2;
    if (level <= 10) return 3;
    if (level <= 15) return 4;
    if (level <= 20) return 5;
    if (level <= 25) return 6;
    if (level <= 30) return 7;
    if (level <= 35) return 8;
    if (level <= 40) return 9;
    if (level <= 45) return 10;
    return 14;
  }

  String get timeLabel {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _drop(int piece, int slot) {
    if (completed || placed.containsKey(piece)) return;
    if (piece == slot && rotations[piece] % 4 == 0) {
      HapticFeedback.lightImpact();
      SystemSound.play(SystemSoundType.click);
      setState(() {
        placed[piece] = slot;
        tray.remove(piece);
      });
      if (placed.length == rows * rows) { HapticFeedback.mediumImpact(); _finish(); }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not quite — try another spot.'), duration: Duration(milliseconds: 650)));
    }
  }

  void _rotate(int piece) {
    if (widget.level < 36 || placed.containsKey(piece)) return;
    setState(() => rotations[piece] = (rotations[piece] + 1) % 4);
  }

  Future<void> _useHint() async {
    if (hints <= 0) {
      final rewarded = await MonetizationService.instance.showTestRewarded(onReward: () {});
      if (!rewarded) {
        final ok = await ProgressStore.spendCoins(30);
        if (!ok) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Watch a rewarded ad or earn 30 coins for another hint.')));
          return;
        }
      }
    }
    final next = List<int>.generate(rows * rows, (i) => i).firstWhere((i) => !placed.containsKey(i));
    setState(() {
      hints = hints > 0 ? hints - 1 : 0;
      // Hints must also solve the rotation requirement on advanced levels.
      rotations[next] = 0;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    // A hint briefly identifies the correct piece and target by moving it into place.
    _drop(next, next);
  }

  Future<void> _finish() async {
    timer?.cancel();
    setState(() => completed = true);
    if (!widget.isCustom) await ProgressStore.completeLevel(widget.level);
    if (!mounted) return;
    final reward = 20 + widget.level;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.celebration_rounded, color: gold, size: 55),
          const SizedBox(height: 12),
          const Text('Beautifully done!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 7),
          Text(widget.imageTitle, style: const TextStyle(color: forest)),
          const SizedBox(height: 16),
          Text('Completed in $timeLabel', style: const TextStyle(color: ink)),
          const SizedBox(height: 8),
          Text(widget.isCustom ? 'Photo puzzle complete' : '+$reward coins earned', style: const TextStyle(color: forest, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          TextButton(onPressed: () { Navigator.pop(ctx); Navigator.pop(context); }, child: const Text('Back home')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: forest),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = rows * rows;
    final width = math.min(MediaQuery.of(context).size.width - 36, 420.0).toDouble();
    final tile = width / rows;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
        title: Text(widget.isCustom ? 'Your photo' : 'Level ${widget.level}', style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
        centerTitle: true,
        actions: [IconButton(tooltip: 'Preview image', onPressed: () => setState(() => preview = !preview), icon: const Icon(Icons.visibility_outlined))],
      ),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: Row(children: [
          _StatPill(icon: Icons.grid_view_rounded, value: '$count pieces'),
          const Spacer(),
          _StatPill(icon: Icons.timer_outlined, value: timeLabel),
          const Spacer(),
          _StatPill(icon: Icons.lightbulb_outline, value: '$hints hints'),
        ])),
        if (preview) Padding(padding: const EdgeInsets.only(bottom: 10), child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image(image: widget.image, width: 120, height: 80, fit: BoxFit.cover))),
        Expanded(
          child: Center(child: SingleChildScrollView(
            child: Column(children: [
              Container(
                width: width,
                height: width,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: const Color(0xFFDCE4D8), borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 16, offset: Offset(0, 6))]),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: count,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: rows, crossAxisSpacing: 2, mainAxisSpacing: 2),
                  itemBuilder: (_, slot) {
                    final matchingPieces = placed.entries.where((e) => e.value == slot).map((e) => e.key).toList();
                    final piece = matchingPieces.isEmpty ? null : matchingPieces.first;
                    return DragTarget<int>(
                      onWillAcceptWithDetails: (d) => !placed.containsKey(d.data),
                      onAcceptWithDetails: (d) => _drop(d.data, slot),
                      builder: (ctx, candidates, rejected) => AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(color: candidates.isNotEmpty ? const Color(0xFFB7D2B5) : const Color(0xFFE9EDE5), borderRadius: BorderRadius.circular(3)),
                        child: piece == null
                          ? Center(child: Text('·', style: TextStyle(color: forest.withValues(alpha: .25), fontSize: 24)))
                          : ClipRRect(borderRadius: BorderRadius.circular(3), child: Transform.rotate(angle: rotations[piece] * math.pi / 2, child: JigsawPiece(image: widget.image, index: piece, rows: rows))),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 13),
              Text(widget.level >= 36 ? 'Tap a piece to rotate it, then place it.' : 'Drag each piece to its matching space.', style: const TextStyle(color: Color(0xFF77847A), fontSize: 12)),
            ]),
          )),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          decoration: const BoxDecoration(color: Color(0xFFF0EFE6), borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('PUZZLE PIECES', style: TextStyle(fontSize: 11, letterSpacing: 1.5, color: forest, fontWeight: FontWeight.w900)),
              Text('${placed.length}/$count placed', style: const TextStyle(fontSize: 11, color: forest, fontWeight: FontWeight.bold)),
              TextButton.icon(onPressed: _useHint, icon: const Icon(Icons.lightbulb_outline, size: 16), label: const Text('Hint')),
            ]),
            SizedBox(
              height: math.min(142.0, tile * 1.5 + 14).toDouble(),
              child: tray.isEmpty ? const Center(child: Text('All pieces placed!', style: TextStyle(color: forest, fontWeight: FontWeight.bold))) : GridView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: tray.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: math.max(1, (math.min(142.0, tile * 1.5 + 14) / (tile * .75)).floor()).toInt(), mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1),
                itemBuilder: (_, i) {
                  final piece = tray[i];
                  final pieceSize = math.min(tile * .85, 76.0).toDouble();
                  final tileArt = SizedBox(width: pieceSize, height: pieceSize, child: Transform.rotate(angle: rotations[piece] * math.pi / 2, child: JigsawPiece(image: widget.image, index: piece, rows: rows)));
                  return GestureDetector(
                    onTap: () => _rotate(piece),
                    child: Draggable<int>(
                      data: piece,
                      feedback: Material(color: Colors.transparent, child: Opacity(opacity: .9, child: SizedBox(width: pieceSize, height: pieceSize, child: tileArt))),
                      childWhenDragging: Opacity(opacity: .18, child: tileArt),
                      child: Container(padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9), boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 5)]), child: tileArt),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
      ])),
    );
  }
}


class MissingPiecesBannerAd extends StatefulWidget {
  const MissingPiecesBannerAd({super.key});
  @override
  State<MissingPiecesBannerAd> createState() => _MissingPiecesBannerAdState();
}
class _MissingPiecesBannerAdState extends State<MissingPiecesBannerAd> {
  BannerAd? _ad;
  bool _loaded = false;
  @override
  void initState() {
    super.initState();
    _ad = MonetizationService.instance.createTestBanner(
      onLoaded: (_) { if (mounted) setState(() => _loaded = true); },
      onFailed: (ad, error) { ad.dispose(); },
    );
  }
  @override
  void dispose() { _ad?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: MonetizationService.instance.adsRemoved,
      builder: (context, removed, _) {
        if (removed || !_loaded || _ad == null) return const SizedBox.shrink();
        return SizedBox(width: _ad!.size.width.toDouble(), height: _ad!.size.height.toDouble(), child: AdWidget(ad: _ad!));
      },
    );
  }
}

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final service = MonetizationService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('The nature collection')),
      body: ValueListenableBuilder<List<ProductDetails>>(
        valueListenable: service.products,
        builder: (context, products, _) => ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(24)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.spa_rounded, color: gold, size: 34),
              SizedBox(height: 12),
              Text('Make room for wonder.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
              SizedBox(height: 6),
              Text('Unlock a quieter, uninterrupted puzzle experience.', style: TextStyle(color: Colors.white70)),
            ])),
            const SizedBox(height: 20),
            ValueListenableBuilder<bool>(valueListenable: service.adsRemoved, builder: (_, owned, __) => _StoreProduct(
              title: 'Remove Ads', subtitle: owned ? 'Already unlocked on this account' : 'Enjoy the game without banner or rewarded ads.', owned: owned,
              product: (products.where((p) => p.id == MonetizationService.removeAdsId).isEmpty ? null : products.firstWhere((p) => p.id == MonetizationService.removeAdsId)),
            )),
            const SizedBox(height: 12),
            ValueListenableBuilder<bool>(valueListenable: service.premiumPackOwned, builder: (_, owned, __) => _StoreProduct(
              title: 'Premium Nature Pack', subtitle: owned ? 'Collection unlocked' : 'A premium collection of peaceful landscapes.', owned: owned,
              product: (products.where((p) => p.id == MonetizationService.premiumNaturePackId).isEmpty ? null : products.firstWhere((p) => p.id == MonetizationService.premiumNaturePackId)),
            )),
            const SizedBox(height: 18),
            OutlinedButton.icon(onPressed: service.restorePurchases, icon: const Icon(Icons.restore), label: const Text('Restore purchases')),
            const SizedBox(height: 12),
            const Text('Purchases become available after the products are created and activated in Google Play Console. Store prices are supplied by Google Play.', style: TextStyle(color: Color(0xFF718078), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _StoreProduct extends StatelessWidget {
  const _StoreProduct({required this.title, required this.subtitle, required this.owned, required this.product});
  final String title, subtitle;
  final bool owned;
  final ProductDetails? product;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
    child: Row(children: [
      const Icon(Icons.auto_awesome, color: gold, size: 28),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Color(0xFF718078), fontSize: 12)),
      ])),
      const SizedBox(width: 8),
      if (owned) const Icon(Icons.check_circle, color: forest)
      else FilledButton(
        onPressed: product == null ? null : () => MonetizationService.instance.buy(product!),
        style: FilledButton.styleFrom(backgroundColor: forest),
        child: Text(product?.price ?? 'Soon'),
      ),
    ]),
  );
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.value});
  final IconData icon;
  final String value;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)), child: Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: forest),
    const SizedBox(width: 5),
    Text(value, style: const TextStyle(fontSize: 11, color: ink, fontWeight: FontWeight.bold)),
  ]));
}
