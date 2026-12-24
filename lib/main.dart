import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'calculators.dart';
import 'store.dart';
import 'docs.dart';
import 'admin.dart';

// App / company name, chosen by Saha 2026-12-24: Homion.
// Version: keep in sync with pubspec.yaml (version: 0.2.0+1).
const _appName = 'Homion';
const _appVersion = '0.2.0';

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

// Mature typography: Playfair Display (serif) for headings, Inter
// (clean sans) for body text, via google_fonts. The theme below sets
// Inter as the app-wide body font; headings use these helpers.
TextStyle _displayStyle({double size = 32, Color color = Colors.white}) =>
    GoogleFonts.playfairDisplay(
        fontSize: size, fontWeight: FontWeight.w800, color: color, height: 1.08);
TextStyle _headingStyle({double size = 23, Color color = _pine}) =>
    GoogleFonts.playfairDisplay(
        fontSize: size, fontWeight: FontWeight.w700, color: color, height: 1.15);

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
      title: 'Homion — Darjeeling & Kalimpong Homestays',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: teal,
          surface: cream,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: AppBarTheme(
          backgroundColor: deepGreen,
          foregroundColor: Colors.white,
          titleTextStyle: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white),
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
    // Pages are built INSIDE the AnimatedBuilder: building the list once
    // outside it meant store changes (e.g. guest login) never rebuilt the
    // visible page, so the app bar kept showing the logged-out state.
    return Scaffold(
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (_, __) => [
          HomeScreen(store: widget.store),
          const StaysScreen(),
          FinanceScreen(store: widget.store),
          DocumentsScreen(store: widget.store),
          SettingsScreen(store: widget.store),
        ][_index],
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
            child: Text(text, style: _headingStyle(size: 19, color: deepGreen)),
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

// Real photos from Wikimedia Commons (Dec 2026). Every URL was checked
// with a HEAD request: HTTP 200 AND `Access-Control-Allow-Origin: *`.
// That header matters: Flutter web (CanvasKit) fetches images with XHR,
// so a photo host without it can never load in the browser — the previous
// six URLs (tripsafar, elegantjourneys, india.com, anvishaholidays,
// holidify, tripoto) returned 200 but sent no CORS header, so they all
// failed and the page fell back to the painted illustration. These
// Wikimedia URLs load for real. Each photo is shown with the dawn
// gradient + mountain drawing behind it, so even while loading (or if a
// host ever fails) the slot is never an empty box.
const _heroImage =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d6/Kanchenjunga_range_from_tea_gardens_of_darjeeling.jpg/1280px-Kanchenjunga_range_from_tea_gardens_of_darjeeling.jpg';
// Kanchenjunga range seen from the tea gardens of Darjeeling
// (Wikimedia Commons, Souviknshm, CC BY-SA).
const _darjeelingImage =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4a/Darjeeling%2C_India%2C_Tea_plantations_on_hills.jpg/1280px-Darjeeling%2C_India%2C_Tea_plantations_on_hills.jpg';
// Tea plantations on the Darjeeling hills
// (Wikimedia Commons, Vyacheslav Argenberg, CC BY-SA).
const _kalimpongImage =
    'https://upload.wikimedia.org/wikipedia/commons/5/56/Kalimpong_town%2C_view_from_Delo.jpg';
// Kalimpong town seen from Delo (Wikimedia Commons).
const _toyTrainImage =
    'https://upload.wikimedia.org/wikipedia/commons/0/0b/Darjeeling_Toy_Train_at_Batasia_Loop.jpg';
// Darjeeling Himalayan Railway Toy Train at Batasia Loop
// (Wikimedia Commons, SupernovaExplosion, CC BY-SA).
const _homeFoodImage =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/44/Thukpa.jpg/1280px-Thukpa.jpg';
// Thukpa — the hot noodle soup of the hills (Wikimedia Commons).
const _ridgesImage =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b6/View_from_Druk_Sang-Ngag_Choling_Monastery_alias_Dali_Monastery_premises%2C_Darjeeling_11.jpg/1280px-View_from_Druk_Sang-Ngag_Choling_Monastery_alias_Dali_Monastery_premises%2C_Darjeeling_11.jpg';
// View from Dali Monastery, Darjeeling — ridges and valleys
// (Wikimedia Commons).
const _tigerHillSunriseImage =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9d/Kanchenjunga_range_from_Tiger_Hill%2C_Darjeeling.jpg/1280px-Kanchenjunga_range_from_Tiger_Hill%2C_Darjeeling.jpg';
// Kanchenjunga range from Tiger Hill, Darjeeling (Wikimedia Commons).
const _cloudyKalimpongImage =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Cloudy_kalimpong.jpg/1280px-Cloudy_kalimpong.jpg';
// Cloudy Kalimpong (Wikimedia Commons).
const _sunsetDarjeelingImage =
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/Darjeeling%2C_India%2C_Darjeeling_city_after_sunset.jpg/1280px-Darjeeling%2C_India%2C_Darjeeling_city_after_sunset.jpg';
// Darjeeling city after sunset (Wikimedia Commons).

/// One slide of the hero carousel: a real photo and the grounded
/// label for what it actually shows — morning, noon, rainy/foggy,
/// or evening in the hills.
class _CarouselSlide {
  final String image;
  final String label;
  final String caption;
  const _CarouselSlide(
      {required this.image, required this.label, required this.caption});
}

const _heroSlides = [
  _CarouselSlide(
      image: _tigerHillSunriseImage,
      label: 'Morning',
      caption: 'Sunrise over Kanchenjunga from Tiger Hill'),
  _CarouselSlide(
      image: _heroImage,
      label: 'Noon',
      caption: 'Kanchenjunga in clear daylight, above the tea gardens'),
  _CarouselSlide(
      image: _cloudyKalimpongImage,
      label: 'Rainy & foggy',
      caption: 'Monsoon clouds rolling over Kalimpong'),
  _CarouselSlide(
      image: _sunsetDarjeelingImage,
      label: 'Evening',
      caption: 'Darjeeling town lights after sunset'),
];

const _pine = Color(0xFF173F2C);
const _sage = Color(0xFFEEF2EC);
const _amber = Color(0xFFD9902F);
const _gold = Color(0xFFF3D9A4);

/// A photo slot that can never render as an empty box. The dawn gradient
/// with the painted mountains is always underneath; the photo loads on top
/// of it, and if the photo ever fails the gradient stays — the slot keeps
/// its exact height either way.
Widget _photo(String url, {double? height}) {
  final h = height ?? 200;
  return SizedBox(
    height: h,
    width: double.infinity,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [duskTeal, teal, warmAmber],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: CustomPaint(painter: MountainWallpaperPainter()),
        ),
        Image.network(
          url,
          height: h,
          width: double.infinity,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
                child: CircularProgressIndicator(color: Colors.white));
          },
          errorBuilder: (context, error, stackTrace) =>
              const SizedBox.shrink(),
        ),
      ],
    ),
  );
}

/// A photo carousel that covers its images properly (BoxFit.cover,
/// fixed height, no distortion, no empty boxes). Auto-advances every
/// 5 seconds on the web, with dots and arrows to swipe manually.
/// The dawn gradient + painted mountains are always underneath, so a
/// slot is never blank while a photo loads or if one ever fails.
/// Auto-advance runs only on the web (kIsWeb): in widget tests a
/// periodic timer would keep pumpAndSettle waiting forever.
class _PhotoCarousel extends StatefulWidget {
  final List<_CarouselSlide> slides;
  final double height;
  final bool showCaption;
  final bool showArrows;
  const _PhotoCarousel(
      {required this.slides,
      required this.height,
      this.showCaption = true,
      this.showArrows = false});

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  final _controller = PageController();
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (kIsWeb && widget.slides.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!mounted) return;
        _goTo((_index + 1) % widget.slides.length);
      });
    }
  }

  void _goTo(int i) {
    _controller.animateToPage(i,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = widget.slides[_index];
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [duskTeal, teal, warmAmber],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: CustomPaint(painter: MountainWallpaperPainter()),
          ),
          PageView.builder(
            controller: _controller,
            itemCount: widget.slides.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final s = widget.slides[i];
              return Image.network(
                s.image,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                      child: CircularProgressIndicator(color: Colors.white));
                },
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              );
            },
          ),
          if (widget.showCaption && slide.label.isNotEmpty)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${slide.label} — ${slide.caption}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          if (widget.showArrows && widget.slides.length > 1) ...[
            Positioned(
              left: 8,
              top: widget.height / 2 - 20,
              child: _carouselArrow(Icons.chevron_left,
                  () => _goTo((_index - 1 + widget.slides.length) % widget.slides.length)),
            ),
            Positioned(
              right: 8,
              top: widget.height / 2 - 20,
              child: _carouselArrow(Icons.chevron_right,
                  () => _goTo((_index + 1) % widget.slides.length)),
            ),
          ],
          if (widget.slides.length > 1)
            Positioned(
              bottom: 10,
              right: 14,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.slides.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: InkWell(
                        onTap: () => _goTo(i),
                        child: Container(
                          width: i == _index ? 16 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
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

Widget _carouselArrow(IconData icon, VoidCallback onTap) => Material(
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
      ),
    );

Widget _homeSection(String title, String intro) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _headingStyle()),
          if (intro.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(intro,
                style: const TextStyle(fontSize: 15, color: Colors.black87)),
          ],
        ],
      ),
    );

class HomeScreen extends StatefulWidget {
  final HomestayStore store;
  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _guests = TextEditingController(text: '2');
  final _checkIn = TextEditingController();
  final _checkOut = TextEditingController();
  final _rooms = TextEditingController(text: '1');
  final _notes = TextEditingController();
  String _property = 'Darjeeling';
  String _meals = 'Breakfast + dinner';
  final _homesKey = GlobalKey();
  final _registerKey = GlobalKey();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _guests.dispose();
    _checkIn.dispose();
    _checkOut.dispose();
    _rooms.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 500));
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.store.settings['homestayName'] as String? ?? '';
    // The old placeholder '[Homestay Name]' (from pre-Homion installs)
    // must never be shown — fall back to Homion for it too.
    final displayName =
        (name.isEmpty || name == '[Homestay Name]') ? _appName : name;
    final guest = widget.store.guestSession;
    return Scaffold(
      backgroundColor: _sage,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(displayName),
            const Text('Darjeeling & Kalimpong Homestays',
                style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          if (guest == null)
            TextButton.icon(
              onPressed: _showGuestLoginDialog,
              icon: const Icon(Icons.person_outline,
                  color: Colors.white, size: 18),
              label: const Text('Guest login',
                  style: TextStyle(color: Colors.white)),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                label: Text('Hi, ${guest['name'] ?? 'guest'}'),
                backgroundColor: _gold,
              ),
            ),
            IconButton(
              tooltip: 'Log out',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await widget.store.logoutGuest();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Logged out (guest demo).')));
              },
            ),
          ],
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Hero — the portal's, with a real background photo.
          SizedBox(
            height: 560,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _PhotoCarousel(
                    slides: _heroSlides, height: 560, showArrows: true),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xCC0B3B2E),
                        Color(0x660B3B2E),
                        Color(0x330B3B2E),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _appName,
                        style: _displayStyle(size: 44).copyWith(shadows: const [
                          Shadow(
                              color: Colors.black45,
                              blurRadius: 8,
                              offset: Offset(0, 2))
                        ]),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'DARJEELING · KALIMPONG · WEST BENGAL HILLS',
                        style: TextStyle(
                            color: _gold,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.4),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Wake up above the clouds, in a home — not a hotel.',
                        style: _displayStyle(size: 34).copyWith(shadows: const [
                          Shadow(
                              color: Colors.black45,
                              blurRadius: 8,
                              offset: Offset(0, 2))
                        ]),
                      ),
                      const SizedBox(height: 12),
                      const Text('A small home in the hills',
                          style: TextStyle(
                              color: _gold,
                              fontSize: 17,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      const Text(
                        'Two small homestays being prepared in the North '
                        'Bengal hills — coming soon, not yet bookable. '
                        'Just 2–3 rooms at each place, home-cooked food, '
                        'and never more than 4–6 guests at a time, so the '
                        'hills stay quiet, and so does your stay.',
                        style: TextStyle(
                            color: Colors.white, fontSize: 15, height: 1.45),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _scrollTo(_registerKey),
                            style: FilledButton.styleFrom(
                              backgroundColor: _amber,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 14),
                            ),
                            icon:
                                const Icon(Icons.mail_outline, size: 18),
                            label: const Text('Register interest →'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _scrollTo(_homesKey),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side:
                                  const BorderSide(color: Colors.white),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 14),
                            ),
                            icon:
                                const Icon(Icons.landscape, size: 18),
                            label: const Text('See the two homes'),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'COMING SOON — not yet bookable',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Quick facts — the portal's four, one line each. Fixed-size
          // cards in a Wrap (not a GridView): on a wide screen a grid
          // cell's height grows with its width, which rendered these as
          // very tall, almost empty boxes. Each card is 168×96, always.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: const Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _FactCard(
                    value: '2–3',
                    label: 'rooms per home — small by design'),
                _FactCard(
                    value: '4–6',
                    label: 'guests maximum at a time'),
                _FactCard(
                    value: '2',
                    label: 'hill towns — Darjeeling & Kalimpong'),
                _FactCard(
                    value: '100%',
                    label: 'transparent bill before you pay'),
              ],
            ),
          ),
          // Two homes, two moods of the hills.
          Column(
            key: _homesKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _homeSection('Two homes, two moods of the hills',
                  'Start with one pilot home, prove the standard, then open '
                  'the second. Both follow the same house standard — and '
                  'the same promise: small, calm, and honest.'),
              const SizedBox(height: 12),
              _homeCard(
                images: [_darjeelingImage, _tigerHillSunriseImage],
                title: 'Darjeeling',
                badge: 'Planned pilot — coming soon',
                mood: 'Tea gardens, the heritage Toy Train, and '
                    'Kanchenjunga on a clear morning. For first-time hill '
                    'travellers and families.',
                bullets: const [
                  'Sunrise & tea-garden walks — arranged with local guides',
                  'Home breakfast & dinner — veg and non-veg, told in advance',
                  'Quiet hours — so early risers and children sleep well',
                ],
              ),
              const SizedBox(height: 14),
              _homeCard(
                images: [_kalimpongImage, _cloudyKalimpongImage],
                title: 'Kalimpong',
                badge: 'Planned second — coming soon',
                mood: 'Slower, greener, less rushed. Monasteries, orchid '
                    'nurseries, river valleys and ridge walks. For couples '
                    'and slow travellers.',
                bullets: const [
                  'Longer stays welcome — work-from-hills friendly',
                  'Local food, local people — resident host planned',
                  'Day trips — planned around weather, not a fixed package',
                ],
              ),
            ],
          ),
          // A day in the hills.
          _homeSection('A day in the hills',
              'No packed itinerary. One good plan a day, hot food at home, '
              'and time left over for the view.'),
          const SizedBox(height: 12),
          _dayCard(
            image: _toyTrainImage,
            title: 'The Toy Train & old town',
            body: 'Ride the Darjeeling Himalayan Railway, walk the Mall, '
                'and come home to tea as the mist rolls in.',
          ),
          const SizedBox(height: 12),
          _dayCard(
            image: _homeFoodImage,
            title: 'Home food, hill style',
            body: 'Thukpa on a cold evening, momos, dal-bhat and '
                'home-grown vegetables. Simple, fresh, home-cooked meals — '
                'tell us allergies and spice level when you book, we cook '
                'for you, not for a buffet.',
          ),
          const SizedBox(height: 12),
          _dayCard(
            image: _ridgesImage,
            title: 'Ridges, monasteries, silence',
            body: 'Kalimpong\u2019s monasteries and viewpoints, village '
                'paths, and evenings with nothing scheduled at all.',
          ),
          // Good to know — grounded facts about the hills, not slogans.
          _homeSection('Good to know — the hills, in facts',
              'The places your stay is built around, as they really are.'),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FactRow(
                      title: 'Kanchenjunga — 8,586 m',
                      body: 'The world’s third-highest mountain. On a '
                          'clear morning it stands over Darjeeling — '
                          'and, very rarely, Everest shows far off.',
                    ),
                    SizedBox(height: 10),
                    _FactRow(
                      title: 'The Toy Train — running since 1881',
                      body: 'The Darjeeling Himalayan Railway is a '
                          'UNESCO World Heritage railway. Ghum, at '
                          '2,258 m, is India’s highest railway station, '
                          'and the Batasia Loop was built in 1919.',
                    ),
                    SizedBox(height: 10),
                    _FactRow(
                      title: 'Tea — the “Champagne of teas”',
                      body: 'Happy Valley Tea Estate, founded in 1854, '
                          'is one of Darjeeling’s oldest gardens. '
                          'Darjeeling tea is called the Champagne of '
                          'teas — light, floral, and grown nowhere else.',
                    ),
                    SizedBox(height: 10),
                    _FactRow(
                      title: 'Kalimpong — Tagore’s hill town',
                      body: 'Rabindranath Tagore’s cottage Chitra Bhanu '
                          'stands in Kalimpong, and the town’s '
                          'monasteries and orchid nurseries are a '
                          'slower counterpoint to Darjeeling.',
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Photos on this page: Wikimedia Commons — '
                      'Kanchenjunga from the tea gardens, Darjeeling '
                      'tea plantations, Kalimpong from Delo, the Toy '
                      'Train at Batasia Loop, thukpa, and the view from '
                      'Dali Monastery.',
                      style:
                          TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // The house standard.
          _homeSection('The house standard — every stay, every time',
              'International-standard habits, homestay warmth. This is the '
              'checklist your host works to before you arrive.'),
          const SizedBox(height: 12),
          _standardCard(
            icon: Icons.cleaning_services,
            title: 'Clean & ready',
            bullets: const [
              'Fresh linen & towels, checked room',
              'Bathroom cleaned, hot water tested',
              'Safe drinking water in the room',
            ],
          ),
          const SizedBox(height: 12),
          _standardCard(
            icon: Icons.receipt_long,
            title: 'Clear & honest',
            bullets: const [
              'Full price breakup before advance',
              'Written confirmation receipt',
              'Cancellation terms shared before you pay',
            ],
          ),
          const SizedBox(height: 12),
          _standardCard(
            icon: Icons.favorite,
            title: 'Cared for',
            bullets: const [
              'Resident host planned, reachable on phone',
              'Pickup & local travel help',
              'Feedback asked — and actually read',
            ],
          ),
          // Register your interest.
          Column(
            key: _registerKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _homeSection('Register your interest',
                  'The homes are being prepared and are not yet bookable — '
                  'no advance is being taken. Fill this in to preview the '
                  'enquiry guests will send once bookings open.'),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tell us about your trip — name, phone, which '
                          'home, guests (max 6), dates, rooms (1–3) and '
                          'meals.',
                          style: TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _showEnquiryDialog,
                          style: FilledButton.styleFrom(
                            backgroundColor: _amber,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.mail_outline, size: 18),
                          label: const Text('Register interest'),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Rates are quoted per enquiry with a full '
                          'breakup — room, meals, extra bed, taxes if any '
                          '— so there are no surprises.',
                          style: TextStyle(
                              color: Colors.black54, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Footer — dark pine, with the UltronNisith credit.
          // Staff login is a discreet link here: guests see it, the
          // admin area itself stays hidden behind the login screen.
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: _pine,
              border: Border(top: BorderSide(color: _amber, width: 3)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_appName,
                    style: _headingStyle(size: 20, color: Colors.white)),
                const SizedBox(height: 2),
                const Text('Darjeeling & Kalimpong Homestays',
                    style: TextStyle(color: _gold, fontSize: 13)),
                const SizedBox(height: 4),
                const Text(
                  'A small home in the hills — not a hotel.',
                  style: TextStyle(
                      color: _gold, fontSize: 13, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: Colors.white24),
                const SizedBox(height: 14),
                const Text(
                  '2–3 rooms · max 4–6 guests · coming soon — not yet '
                  'bookable',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Booking confirmed only with written confirmation receipt.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                    children: [
                      TextSpan(text: 'A homestay project by '),
                      TextSpan(
                        text: 'UltronNisith',
                        style: TextStyle(
                            color: _gold, fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: ' · github.com/UltronNisith/homion-app'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                // Version, unmissable: Homion · v0.2.0 (from pubspec.yaml).
                Text(
                  '$_appName · v$_appVersion',
                  style: const TextStyle(
                      color: _gold,
                      fontSize: 14,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Made with care in the North Bengal hills',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) =>
                            AdminLoginScreen(store: widget.store)),
                  ),
                  icon: const Icon(Icons.lock_outline,
                      color: _gold, size: 16),
                  label: const Text('Staff login',
                      style: TextStyle(color: _gold, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showGuestLoginDialog() async {
    final nameC = TextEditingController(
        text: '${widget.store.guestSession?['name'] ?? ''}');
    final contactC = TextEditingController(
        text: '${widget.store.guestSession?['contact'] ?? ''}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Guest login (demo)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Demo login for now — saved only on this device. '
                'No password, no account server yet. Logging in '
                'greets you by name and pre-fills your enquiry form.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameC,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: contactC,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone / WhatsApp or email',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameC.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Please add your name.')));
                return;
              }
              await widget.store.loginGuest(
                  name: nameC.text.trim(),
                  contact: contactC.text.trim());
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop(true);
            },
            child: const Text('Log in as guest'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Welcome, ${widget.store.guestSession?['name'] ?? 'guest'} '
              '(guest demo).')));
    }
  }

  Future<void> _showEnquiryDialog() async {
    // Pre-fill from the guest login, if the guest is logged in.
    final gs = widget.store.guestSession;
    if (gs != null) {
      if (_name.text.isEmpty) _name.text = gs['name'] as String? ?? '';
      if (_phone.text.isEmpty) _phone.text = gs['contact'] as String? ?? '';
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Register your interest'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'The homes are being prepared and are not yet bookable — '
                'no advance is being taken.',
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
                  labelText: 'Which home?',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Darjeeling', child: Text('Darjeeling')),
                  DropdownMenuItem(
                      value: 'Kalimpong', child: Text('Kalimpong')),
                  DropdownMenuItem(
                      value: 'Both — help me choose',
                      child: Text('Both — help me choose')),
                ],
                onChanged: (v) =>
                    setState(() => _property = v ?? 'Darjeeling'),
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _checkIn,
                      decoration: const InputDecoration(
                        labelText: 'Check-in',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _checkOut,
                      decoration: const InputDecoration(
                        labelText: 'Check-out',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _rooms,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Rooms needed (1–3)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _meals,
                decoration: const InputDecoration(
                  labelText: 'Meals',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Breakfast + dinner',
                      child: Text('Breakfast + dinner')),
                  DropdownMenuItem(
                      value: 'Breakfast only',
                      child: Text('Breakfast only')),
                  DropdownMenuItem(
                      value: 'All meals', child: Text('All meals')),
                  DropdownMenuItem(
                      value: 'Room only', child: Text('Room only')),
                ],
                onChanged: (v) =>
                    setState(() => _meals = v ?? 'Breakfast + dinner'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText:
                      'Anything we should know? (children, elders, allergies, pickup…)',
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
              final rooms = _i(_rooms, 0);
              if (_name.text.trim().isEmpty || guests < 1 || guests > 6) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        'Please add your name and 1–6 guests (max 6).')));
                return;
              }
              if (rooms < 1 || rooms > 3) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Rooms needed: 1–3.')));
                return;
              }
              final messenger = ScaffoldMessenger.of(context);
              await widget.store.addEnquiry({
                'name': _name.text.trim(),
                'phone': _phone.text.trim(),
                'property': _property,
                'dates':
                    '${_checkIn.text.trim()} – ${_checkOut.text.trim()}',
                'checkIn': _checkIn.text.trim(),
                'checkOut': _checkOut.text.trim(),
                'rooms': rooms,
                'meals': _meals,
                'notes': _notes.text.trim(),
                'guests': guests,
                'when': DateTime.now().toIso8601String(),
              });
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              messenger.showSnackBar(const SnackBar(
                  content: Text(
                      'Thank you — your interest is saved on this device.')));
              _name.clear();
              _phone.clear();
              _checkIn.clear();
              _checkOut.clear();
              _notes.clear();
            },
            child: const Text('Save my interest'),
          ),
        ],
      ),
    );
  }

  Widget _homeCard({
    required List<String> images,
    required String title,
    required String badge,
    required String mood,
    required List<String> bullets,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 4,
        shadowColor: _pine.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _PhotoCarousel(
                  slides: [
                    for (final u in images)
                      _CarouselSlide(image: u, label: '', caption: ''),
                  ],
                  height: 190,
                  showCaption: false,
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(badge,
                        style: const TextStyle(
                            color: terracotta,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(title, style: _headingStyle(size: 20)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _sage,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('2–3 rooms',
                            style: TextStyle(
                                color: _pine,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _pine,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('Max 6 guests',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(mood, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 10),
                  for (final b in bullets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check, size: 16, color: teal),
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
      ),
    );
  }

  Widget _dayCard({
    required String image,
    required String title,
    required String body,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _photo(image, height: 170),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _headingStyle(size: 17)),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _standardCard({
    required IconData icon,
    required String title,
    required List<String> bullets,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: _amber, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(title, style: _headingStyle(size: 17)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final b in bullets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check, size: 16, color: teal),
                      const SizedBox(width: 6),
                      Expanded(child: Text(b)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One grounded fact: a bold title and a short body, with a check mark.
class _FactRow extends StatelessWidget {
  final String title;
  final String body;
  const _FactRow({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle, size: 18, color: teal),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _headingStyle(size: 15)),
              const SizedBox(height: 2),
              Text(body, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}

class _FactCard extends StatelessWidget {
  final String value;
  final String label;
  const _FactCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    // Fixed compact size — the card is never taller than its content.
    return SizedBox(
      width: 168,
      height: 96,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value,
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _pine)),
              const SizedBox(height: 2),
              Text(label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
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
            'It opens only from here — or from the discreet link in '
            'the home-page footer — with a demo account + PIN 1234. '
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
            'Homion — Darjeeling & Kalimpong Homestays, version 0.2.0. '
            'Local-only storage: enquiries, bookings, staff, guests and '
            'documents are saved on this device only. No backend, no '
            'real payments, no real auth server — guest and staff '
            'logins are demos for now. A containerised microservices '
            'draft (API + Postgres) lives in services/ in the repo; '
            'it is not deployed.\n\n'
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
