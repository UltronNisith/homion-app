import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'calculators.dart';
import 'store.dart';
import 'docs.dart';
import 'admin.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = HomestayStore();
  await store.init();
  runApp(HomestayApp(store: store));
}

const teal = Color(0xFF0F766E);
const deepGreen = Color(0xFF14532D);
const warmAmber = Color(0xFFB45309);
const cream = Color(0xFFFAF7F2);
const terracotta = Color(0xFFC2410C);
const sunsetGold = Color(0xFFF59E0B);
const sunsetBlush = Color(0xFFFDE68A);
const duskTeal = Color(0xFF0B2E35);
const pineDark = Color(0xFF0B3B2E);

// Himalayan dawn wallpaper: layered mountain silhouettes, sun and birds.
// Drawn with CustomPaint only — no external images, no new dependencies.
class MountainWallpaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sun: warm amber disc with a soft glow.
    final sunCenter = Offset(w * 0.78, h * 0.30);
    final glow = Paint()
      ..color = sunsetGold.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(sunCenter, 52, glow);
    canvas.drawCircle(
        sunCenter, 30, Paint()..color = sunsetGold);
    canvas.drawCircle(
        sunCenter, 30, Paint()..color = Colors.white.withValues(alpha: 0.18));

    // Birds: three small arcs in the sky.
    final birdPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final b in [
      Offset(w * 0.18, h * 0.22),
      Offset(w * 0.30, h * 0.16),
      Offset(w * 0.42, h * 0.24),
    ]) {
      canvas.drawArc(Rect.fromCircle(center: b, radius: 7), 3.4, 1.2, false,
          birdPaint);
      canvas.drawArc(
          Rect.fromCircle(center: Offset(b.dx + 12, b.dy), radius: 7),
          1.8,
          1.2,
          false,
          birdPaint);
    }

    // Back range: misty teal.
    _ridge(canvas, size, 0.42, 0.58, teal.withValues(alpha: 0.55),
        [0.0, 0.18, 0.34, 0.52, 0.68, 0.86, 1.0]);
    // Mid range: deep green.
    _ridge(canvas, size, 0.58, 0.74, deepGreen.withValues(alpha: 0.85),
        [0.0, 0.12, 0.30, 0.48, 0.64, 0.82, 1.0]);
    // Front range: darkest pine, with a snow-capped peak.
    _ridge(canvas, size, 0.74, 1.0, pineDark, [0.0, 0.22, 0.38, 0.58, 0.76, 0.92, 1.0]);
    // Snow cap on the tallest front peak.
    final snow = Path()
      ..moveTo(w * 0.30, h * 0.76)
      ..lineTo(w * 0.38, h * 0.66)
      ..lineTo(w * 0.46, h * 0.76)
      ..lineTo(w * 0.42, h * 0.79)
      ..lineTo(w * 0.38, h * 0.76)
      ..lineTo(w * 0.34, h * 0.79)
      ..close();
    canvas.drawPath(
        snow, Paint()..color = Colors.white.withValues(alpha: 0.92));
    // Tea bushes: little dots along the front ridge.
    final bush = Paint()..color = Colors.white.withValues(alpha: 0.35);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
          Offset(w * (0.05 + i * 0.068), h * (0.94 + (i % 3) * 0.015)), 3, bush);
    }
  }

  void _ridge(Canvas canvas, Size size, double top, double bottom, Color color,
      List<double> xs) {
    final w = size.width;
    final h = size.height;
    final path = Path()..moveTo(0, h);
    final peaks = <double>[0.62, 0.48, 0.66, 0.44, 0.60, 0.50, 0.68];
    for (var i = 0; i < xs.length; i++) {
      path.lineTo(w * xs[i], h * (top + (peaks[i % peaks.length] - 0.5) * 0.12));
    }
    path.lineTo(w, h);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
    // The 'bottom' value is the ridge base; the path already closes at h.
    assert(bottom >= top);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget decorativeDivider() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Expanded(
              child: Divider(color: terracotta, thickness: 1.5)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.terrain, color: terracotta, size: 20),
                SizedBox(width: 6),
                Icon(Icons.eco, color: teal, size: 20),
                SizedBox(width: 6),
                Icon(Icons.terrain, color: terracotta, size: 20),
              ],
            ),
          ),
          const Expanded(
              child: Divider(color: terracotta, thickness: 1.5)),
        ],
      ),
    );

class HomestayApp extends StatelessWidget {
  final HomestayStore store;
  const HomestayApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Darjeeling & Kalimpong Homestay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: teal,
          surface: cream,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: deepGreen,
          foregroundColor: Colors.white,
        ),
      ),
      home: RootScreen(store: store),
    );
  }
}

class RootScreen extends StatefulWidget {
  final HomestayStore store;
  const RootScreen({super.key, required this.store});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(store: widget.store),
      const StaysScreen(),
      FinanceScreen(store: widget.store),
      DocumentsScreen(store: widget.store),
      SettingsScreen(store: widget.store),
    ];
    return Scaffold(
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (_, __) => pages[_index],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.landscape), label: 'Stays'),
          NavigationDestination(
              icon: Icon(Icons.calculate), label: 'Finance'),
          NavigationDestination(
              icon: Icon(Icons.description), label: 'Documents'),
          NavigationDestination(
              icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

// ---------- shared widgets ----------

Widget sectionTitle(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 22,
            decoration: BoxDecoration(
              color: terracotta,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: deepGreen)),
          ),
        ],
      ),
    );

Widget infoCard({required String title, required String body, IconData? icon}) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 10, top: 2),
              child: Icon(icon, color: teal),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(body),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget comingSoonBanner() => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warmAmber.withValues(alpha: 0.15),
        border: Border.all(color: warmAmber),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'COMING SOON — not yet bookable. We are setting up our first '
        'homestay in the hills. Register your interest below and we will '
        'write to you when bookings open.',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );

Widget legalGateCard() => Card(
      color: const Color(0xFFFEF3C7),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('⚠ Legal gate — read before any lease',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 6),
            Text(
              'West Bengal homestay registration (2022 Homestay Tourism '
              'Policy) is owner-resident based: the owner or the owner’s '
              'family must live in the house, with proof of ownership, '
              'for 1–6 rooms. A lessee-only route is not clearly stated, '
              'so do NOT sign a lease before written clarity from the '
              'District Magistrate’s office (Darjeeling / Kalimpong). '
              'Recommended default: owner-partner — the owner registers '
              'and lives on site, and the homestay is run under a written '
              'management / revenue-share agreement. '
              'This is planning guidance, not legal advice.',
            ),
          ],
        ),
      ),
    );

void showSummaryDialog(BuildContext context, String title, String text) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: SelectableText(text)),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: text));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Copied — paste it anywhere.')),
            );
          },
          child: const Text('Copy'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Widget numField(String label, TextEditingController c,
    {String suffix = ''}) {
  return TextField(
    controller: c,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: label,
      suffixText: suffix,
      border: const OutlineInputBorder(),
    ),
  );
}

double _d(TextEditingController c, [double fallback = 0]) =>
    double.tryParse(c.text.trim()) ?? fallback;
int _i(TextEditingController c, [int fallback = 0]) =>
    int.tryParse(c.text.trim()) ?? fallback;

// ---------- Home (guest) ----------

class HomeScreen extends StatefulWidget {
  final HomestayStore store;
  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _guests = TextEditingController(text: '4');
  final _dates = TextEditingController();
  String _property = 'Darjeeling';
  final _homesKey = GlobalKey();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _guests.dispose();
    _dates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.store.settings['homestayName'] as String? ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero — portal style: short headline, one paragraph, two CTAs.
          // Keeps the dawn mountain wallpaper; the words are the portal's.
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 360,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [duskTeal, teal, warmAmber, sunsetGold],
                  stops: [0.0, 0.45, 0.82, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: MountainWallpaperPainter()),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5)),
                          ),
                          child: const Text(
                            'DARJEELING · KALIMPONG · WEST BENGAL HILLS',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                            'Wake up above the clouds, in a home — not a hotel.',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                                shadows: [
                                  Shadow(
                                      color: Colors.black38,
                                      blurRadius: 6,
                                      offset: Offset(0, 2))
                                ])),
                        const SizedBox(height: 8),
                        const Text('A small home in the hills',
                            style: TextStyle(
                                color: sunsetBlush,
                                fontSize: 17,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text(
                          'Two small homestays being prepared in the North '
                          'Bengal hills — coming soon, not yet bookable. '
                          'Just 2–3 rooms each, home-cooked food, and '
                          'never more than 4–6 guests at a time.',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: _showEnquiryDialog,
                              style: FilledButton.styleFrom(
                                backgroundColor: warmAmber,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.mail_outline, size: 18),
                              label: const Text('Register interest'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                final ctx = _homesKey.currentContext;
                                if (ctx != null) {
                                  Scrollable.ensureVisible(ctx,
                                      duration:
                                          const Duration(milliseconds: 400));
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white),
                              ),
                              icon: const Icon(Icons.landscape, size: 18),
                              label: const Text('See the two homes'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'COMING SOON — not yet bookable',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Four facts, portal style — one line each.
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.4,
            children: const [
              _FactCard(icon: Icons.bed, label: '2–3 rooms per home'),
              _FactCard(icon: Icons.groups, label: '4–6 guests max'),
              _FactCard(icon: Icons.terrain, label: '2 hill towns'),
              _FactCard(
                  icon: Icons.receipt_long, label: 'Transparent bill first'),
            ],
          ),
          // Two homes, two moods of the hills.
          Column(
            key: _homesKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('Two homes, two moods of the hills'),
              const Text(
                'One pilot first — prove the standard, then open the second.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 8),
              _placeCard(
                'Darjeeling — pilot first',
                'Tea gardens, the Toy Train, and Kanchenjunga on a clear '
                    'morning. For first-time hill travellers and families.',
                const [
                  'Sunrise & tea-garden walks',
                  'Home breakfast & dinner',
                  'Quiet hours',
                ],
                'Planned pilot — coming soon',
                [teal, deepGreen],
                Icons.terrain,
              ),
              const SizedBox(height: 10),
              _placeCard(
                'Kalimpong — second',
                'Slower, greener, less rushed. Monasteries, orchids, '
                    'river valleys and ridge walks.',
                const [
                  'Longer stays welcome',
                  'Work-from-hills friendly',
                  'Day trips around the weather',
                ],
                'Planned second — coming soon',
                [warmAmber, terracotta],
                Icons.park,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // One short strip: when we open. Details live in Stays.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: sunsetBlush.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: sunsetGold.withValues(alpha: 0.5)),
            ),
            child: const Row(
              children: [
                Icon(Icons.schedule, color: terracotta),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'When we open: enquiry → written confirmation → '
                    'advance → receipt. Details in Stays.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Made with care in the hills · Darjeeling & Kalimpong, '
              'West Bengal',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _showEnquiryDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Register your interest'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Bookings are not open yet. Leave your details and we '
                'will contact you first when the pilot home opens.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone / WhatsApp',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _property,
                decoration: const InputDecoration(
                  labelText: 'Interested in',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Darjeeling', child: Text('Darjeeling')),
                  DropdownMenuItem(
                      value: 'Kalimpong', child: Text('Kalimpong')),
                  DropdownMenuItem(value: 'Either', child: Text('Either')),
                ],
                onChanged: (v) =>
                    setState(() => _property = v ?? 'Darjeeling'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _dates,
                decoration: const InputDecoration(
                  labelText: 'Preferred dates (e.g. 12–15 Apr 2027)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _guests,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Guests (max 6)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Saved locally on this device only. No account, no '
                'payment is taken here.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final guests = _i(_guests, 0);
              if (_name.text.trim().isEmpty || guests < 1 || guests > 6) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        'Please add your name and 1–6 guests (max 6).')));
                return;
              }
              await widget.store.addEnquiry({
                'name': _name.text.trim(),
                'phone': _phone.text.trim(),
                'property': _property,
                'dates': _dates.text.trim(),
                'guests': guests,
                'when': DateTime.now().toIso8601String(),
              });
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'Thank you — your interest is saved on this device.')));
              _name.clear();
              _phone.clear();
              _dates.clear();
            },
            child: const Text('Save my interest'),
          ),
        ],
      ),
    );
  }

  Widget _placeCard(String title, String mood, List<String> bullets,
      String badge, List<Color> headerColors, IconData icon) {
    return Card(
      elevation: 4,
      shadowColor: terracotta.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: headerColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(badge,
                      style: const TextStyle(
                          color: terracotta,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mood),
                const SizedBox(height: 8),
                for (final b in bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check,
                            size: 16, color: teal),
                        const SizedBox(width: 6),
                        Expanded(child: Text(b)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FactCard({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: teal),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}


// ---------- Stays ----------

class StaysScreen extends StatelessWidget {
  const StaysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stays & rooms')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          comingSoonBanner(),
          sectionTitle('Rooms'),
          infoCard(
            title: '2 rooms — max 4 guests',
            body: 'One family or two couples. Lowest rent and staff load. '
                'One empty room = half the income gone.',
            icon: Icons.bed,
          ),
          infoCard(
            title: '3 rooms — max 6 guests',
            body: 'Two families or a group of 6. Better rent coverage. '
                'More laundry, food and bathroom pressure.',
            icon: Icons.bedroom_parent,
          ),
          const Text(
            'Rule: sell by the room, but prefer whole-place bookings by '
            'one group. A 7th guest is refused — it breaks the promise, '
            'the bathroom ratio and often the registration. An extra bed '
            'is only within the 6-guest cap, priced in advance.',
          ),
          sectionTitle('Darjeeling vs Kalimpong'),
          infoCard(
            title: 'Darjeeling side',
            body: 'Bigger demand and competition. Watch for water '
                'scarcity and steep access in town; parking is hard. '
                'Choose it if you find a house with view + water + '
                'access below the rent ceiling.',
            icon: Icons.terrain,
          ),
          infoCard(
            title: 'Kalimpong side',
            body: 'Quieter and growing, with the village circuit. '
                'Generally easier access and supplies — still check '
                'water and the last-mile road.',
            icon: Icons.park,
          ),
          sectionTitle('Price formats (pick one primary)'),
          const Text(
            '• Per room + meals extra — clear and comparable.\n'
            '• Per person with meals — the hill village norm.\n'
            '• Whole place for the group — all 2–3 rooms, max 6, one '
            'group only; the best experience.\n\n'
            'Season bands: peak (spring, Oct–Nov / Durga Puja, '
            'Christmas–New Year), shoulder, and monsoon / off-season. '
            'Three rates, published honestly, no surprise charges.',
          ),
          sectionTitle('Room-ready standard'),
          const Text(
            'Bed made hotel-tight, linen freshly washed, room aired, no '
            'damp smell; floors and bathroom disinfected. Hot water '
            'tested, lights / heater / Wi-Fi tested, kettle and glasses '
            'clean, dustbin lined. Welcome card: Wi-Fi password, meal '
            'timings, host’s phone, quiet hours, checkout time. '
            'If hot water, water supply or a bathroom fails and cannot '
            'be fixed the same day, that room stops being sold.',
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------- Finance ----------

class FinanceScreen extends StatefulWidget {
  final HomestayStore store;
  const FinanceScreen({super.key, required this.store});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final _qRooms = TextEditingController(text: '2');
  final _qNights = TextEditingController(text: '2');
  final _qRate = TextEditingController(text: '3000');
  final _qMeals = TextEditingController(text: '600');
  final _qGuests = TextEditingController(text: '4');
  final _qExtra = TextEditingController(text: '0');
  final _qTaxi = TextEditingController(text: '0');
  final _qTax = TextEditingController(text: '0');
  String _quoteResult = '';
  final _setupTotal = TextEditingController(text: '300000');
  final _rent = TextEditingController(text: '20000');
  final _salary = TextEditingController(text: '15000');
  final _otherFixed = TextEditingController(text: '5000');
  final _varPerNight = TextEditingController(text: '800');
  final _price = TextEditingController(text: '3000');
  String _beResult = '';

  @override
  void dispose() {
    for (final c in [
      _qRooms, _qNights, _qRate, _qMeals, _qGuests, _qExtra, _qTaxi, _qTax,
      _setupTotal, _rent, _salary, _otherFixed, _varPerNight, _price,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final advancePct = widget.store.advancePercent;
    final setup = setupBudgetByShare(_d(_setupTotal));
    return Scaffold(
      appBar: AppBar(title: const Text('Finance — cost generation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'All figures are placeholders until real local quotes arrive. '
            'Nothing here is a final price.',
            style: TextStyle(color: Colors.grey),
          ),
          sectionTitle('Guest stay quote'),
          Row(children: [
            Expanded(child: numField('Rooms', _qRooms)),
            const SizedBox(width: 8),
            Expanded(child: numField('Nights', _qNights)),
            const SizedBox(width: 8),
            Expanded(child: numField('Guests (max 6)', _qGuests)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: numField('Rate / room / night ₹', _qRate)),
            const SizedBox(width: 8),
            Expanded(child: numField('Meals / person / day ₹', _qMeals)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: numField('Extra bed total ₹', _qExtra)),
            const SizedBox(width: 8),
            Expanded(child: numField('Taxi total ₹', _qTaxi)),
            const SizedBox(width: 8),
            Expanded(child: numField('Tax %', _qTax)),
          ]),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () {
              final rooms = _i(_qRooms, 0);
              final nights = _i(_qNights, 0);
              final guests = _i(_qGuests, 0);
              if (guests > 6) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Maximum 6 guests per place.')));
                return;
              }
              final total = quoteTotal(
                rooms: rooms,
                nights: nights,
                ratePerRoomNight: _d(_qRate),
                mealsPerPersonPerDay: _d(_qMeals),
                guests: guests,
                extraBedTotal: _d(_qExtra),
                taxiTotal: _d(_qTaxi),
                taxPercent: _d(_qTax),
              );
              final adv = advanceAmount(total, advancePct);
              setState(() {
                _quoteResult =
                    'Total payable: ${inr(total)} (${amountInWords(total.round())} rupees)\n'
                    'Advance (${advancePct.toStringAsFixed(0)}%): ${inr(adv)}\n'
                    'Balance at check-in: ${inr(balanceAmount(total, advancePct))}';
              });
            },
            child: const Text('Calculate quote'),
          ),
          if (_quoteResult.isNotEmpty) ...[
            const SizedBox(height: 10),
            SelectableText(_quoteResult,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
          sectionTitle('Setup budget estimator'),
          const Text(
            'Roadmap shares (Ch. 11): rooms & bathrooms 40%, kitchen & '
            'dining 20%, safety / water / power 15%, linen & listing 10%, '
            'contingency 15%. Get three local quotes per big item.',
          ),
          const SizedBox(height: 8),
          numField('Total setup budget ₹', _setupTotal),
          const SizedBox(height: 8),
          ...setup.entries.map((e) => ListTile(
                dense: true,
                title: Text(e.key),
                trailing: Text(inr(e.value),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              )),
          sectionTitle('Break-even & rent ceiling (illustrative)'),
          const Text(
            'Break-even room-nights = fixed costs ÷ (price − variable '
            'cost). Roadmap example: fixed ₹45,000, price ₹3,000, '
            'variable ₹800 → about 21 room-nights a month. Replace every '
            'number with your lease and local quotes.',
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: numField('Rent / month ₹', _rent)),
            const SizedBox(width: 8),
            Expanded(child: numField('Host salary ₹', _salary)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: numField('Other fixed ₹', _otherFixed)),
            const SizedBox(width: 8),
            Expanded(
                child: numField('Variable / room-night ₹', _varPerNight)),
            const SizedBox(width: 8),
            Expanded(child: numField('Price / room-night ₹', _price)),
          ]),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () {
              final fixed = _d(_rent) + _d(_salary) + _d(_otherFixed);
              final be = breakEvenRoomNights(
                fixedMonthly: fixed,
                pricePerRoomNight: _d(_price),
                variablePerRoomNight: _d(_varPerNight),
              );
              final ceiling = rentCeiling(
                expectedRoomNights: 21,
                pricePerRoomNight: _d(_price),
                variablePerRoomNight: _d(_varPerNight),
                otherFixedMonthly: _d(_salary) + _d(_otherFixed),
              );
              setState(() {
                _beResult = be == null
                    ? 'Break-even cannot be calculated: price must be above '
                        'the variable cost per room-night.'
                    : 'Monthly fixed costs: ${inr(fixed)}\n'
                        'Break-even: ${be.toStringAsFixed(1)} room-nights/month '
                        '(about ${(be / 3).toStringAsFixed(1)} nights per room in a 3-room home)\n'
                        'Rent ceiling at 21 expected room-nights: ${inr(ceiling)}/month — '
                        'a house above this rent is a no, however good the view.';
              });
            },
            child: const Text('Calculate break-even'),
          ),
          if (_beResult.isNotEmpty) ...[
            const SizedBox(height: 10),
            SelectableText(_beResult,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------- Settings ----------

class SettingsScreen extends StatelessWidget {
  final HomestayStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          sectionTitle('House details — set once, used on every document'),
          _settingTile(context, store, 'homestayName', 'Homestay name'),
          _settingTile(context, store, 'phone', 'Phone / WhatsApp'),
          _settingTile(context, store, 'email', 'Email'),
          _settingTile(context, store, 'address', 'Address'),
          _settingTile(context, store, 'checkIn', 'Check-in time'),
          _settingTile(context, store, 'checkOut', 'Check-out time'),
          _settingTile(context, store, 'quietHours', 'Quiet hours'),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('Advance to confirm (%)'),
            trailing: Text(
                '${(store.settings['advancePercent'] as num?)?.toStringAsFixed(0) ?? '50'}%'),
            onTap: () => _askNumber(
                context, store, 'advancePercent', 'Advance to confirm (%)', 50),
          ),
          const Divider(),
          sectionTitle('Staff login (hidden admin)'),
          const Text(
            'The admin / manager area is NOT in the guest navigation. '
            'It opens only from here, with a PIN. Demo PIN: 1234. '
            'Replace with real auth before production.',
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => AdminLoginScreen(store: store)),
            ),
            icon: const Icon(Icons.lock),
            label: const Text('Staff login'),
          ),
          sectionTitle('About this app'),
          const Text(
            'Darjeeling & Kalimpong Homestay, version 0.1.0. '
            'Local-only storage: enquiries, bookings, staff, guests and '
            'documents are saved on this device only. No backend, no '
            'real payments, no real auth server.\n\n'
            'Both homes are COMING SOON and not yet bookable. '
            'Homestay name, rates, times, advance % and cancellation '
            'slabs are placeholders until real local figures are set.',
          ),
          const SizedBox(height: 8),
          legalGateCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _settingTile(BuildContext context, HomestayStore store, String key,
      String label) {
    return ListTile(
      title: Text(label),
      subtitle: Text('${store.settings[key] ?? ''}'),
      trailing: const Icon(Icons.edit),
      onTap: () => _askText(context, store, key, label),
    );
  }

  Future<void> _askText(BuildContext context, HomestayStore store,
      String key, String label) async {
    final c = TextEditingController(text: '${store.settings[key] ?? ''}');
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(c.text),
              child: const Text('Save')),
        ],
      ),
    );
    if (value != null) await store.updateSetting(key, value);
  }

  Future<void> _askNumber(BuildContext context, HomestayStore store,
      String key, String label, double fallback) async {
    final c = TextEditingController(
        text: '${(store.settings[key] as num?)?.toStringAsFixed(0) ?? ''}');
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(c.text),
              child: const Text('Save')),
        ],
      ),
    );
    if (value != null) {
      await store.updateSetting(key, double.tryParse(value) ?? fallback);
    }
  }
}
