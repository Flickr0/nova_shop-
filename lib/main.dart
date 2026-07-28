import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

void main() {
  debugPaintBaselinesEnabled = false;
  debugPaintSizeEnabled = false;
  debugPaintPointersEnabled = false;
  debugPaintLayerBordersEnabled = false;
  debugRepaintRainbowEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarBrightness: Brightness.light,
    statusBarIconBrightness: Brightness.dark,
    statusBarColor: Colors.transparent,
  ));
  runApp(const NovaApp());
}

class NovaApp extends StatelessWidget {
  const NovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NOVA',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.light(
          primary: AppColors.accent,
          onPrimary: Colors.white,
          secondary: AppColors.lightAccent,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class AppColors {
  static const bg = Color(0xFFF4F2EE);
  static const surface = Color(0xFFECE8E1);
  static const card = Color(0xFFFFFFFF);
  static const elevatedCard = Color(0xFFFAF8F5);
  static const border = Color(0xFFE6E2DB);
  static const textPrimary = Color(0xFF1B1B1B);
  static const textSecondary = Color(0xFF8A8A8A);
  static const accent = Color(0xFFD84F2A);
  static const pressed = Color(0xFFB84022);
  static const lightAccent = Color(0xFFF07A55);
  static const success = Color(0xFF3E7A52);
  static const successBg = Color(0xFFE8F5EB);
  static const error = Color(0xFFB65E5E);
  static const stars = Color(0xFFC79A2F);
}

// ═══════════════════════════════════════════════════════════════════
// Home Screen – First state of Product Details
// ═══════════════════════════════════════════════════════════════════

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final AnimationController _orbitCtrl;
  late final AnimationController _hintCtrl;
  late final AnimationController _particleCtrl;

  final ScrollController _scrollCtrl = ScrollController();
  double _scrollProgress = 0.0;
  bool _navigated = false;
  bool _autoScrolling = false;
  int _homeColorIdx = 0;

  static const _transitionThreshold = 320.0;

  static const _colorDefs = [
    _ColorDef(Color(0xFF4C8C4A), 'Forest', 'assets/hoodie_green.png'),
    _ColorDef(Color(0xFF1A1A1A), 'Obsidian', 'assets/hoodie_black.png'),
    _ColorDef(Color(0xFFF5F0E8), 'Cream', 'assets/hoodie_cream.png'),
    _ColorDef(Color(0xFF3B6CB4), 'Pacific', 'assets/hoodie_blue.png'),
  ];

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4000))
      ..repeat(reverse: true);
    _orbitCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 30000))
      ..repeat();
    _hintCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);
    _particleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 12000))
      ..repeat();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final c in _colorDefs) {
      precacheImage(AssetImage(c.asset), context);
    }
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _orbitCtrl.dispose();
    _hintCtrl.dispose();
    _particleCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final offset = _scrollCtrl.offset;
    setState(() {
      _scrollProgress = (offset / _transitionThreshold).clamp(0.0, 1.0);
    });
    if (_scrollProgress >= 0.88 && !_navigated) {
      _navigated = true;
      final selectedColor = _homeColorIdx;
      Navigator.of(context).push(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        reverseTransitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => ProductScreen(initialColorIdx: selectedColor),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut), child: child),
      ));
    }
  }

  void _onHintTap() {
    if (_autoScrolling) return;
    _autoScrolling = true;
    _scrollCtrl
        .animateTo(
      _transitionThreshold * 0.92,
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOutCubic,
    )
        .then((_) {
      _autoScrolling = false;
    });
  }

  void _onUserScrollStart() {
    if (_autoScrolling) {
      _scrollCtrl.jumpTo(_scrollCtrl.offset);
      _autoScrolling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final p = _scrollProgress;

    final hoodieScale = 1.0 + p * 0.35;
    final hoodieTranslateY = p * -80.0;
    final collectionOpacity = (1.0 - p * 3.0).clamp(0.0, 1.0);
    final collectionTranslateY = p * -30.0;
    final titleOpacity = (1.0 - p * 2.5).clamp(0.0, 1.0);
    final titleTranslateY = p * -40.0;
    final hintOpacity = (1.0 - p * 5.0).clamp(0.0, 1.0);
    final bgScale = 1.0 + p * 0.03;
    final topBarOpacity = (1.0 - p * 0.8).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Listener(
        onPointerDown: (_) => _onUserScrollStart(),
        child: Stack(
          children: [
            Transform.scale(
              scale: bgScale,
              child: Container(color: AppColors.bg),
            ),
            SingleChildScrollView(
              controller: _scrollCtrl,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(top: top + 60, bottom: 400),
              child: SizedBox(
                height: MediaQuery.of(context).size.height + 200,
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.translate(
                            offset: Offset(0, collectionTranslateY),
                            child: Opacity(
                              opacity: collectionOpacity,
                              child: Text(
                                'FW 2026 COLLECTION',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 70),
                          Transform.translate(
                            offset: Offset(0, hoodieTranslateY),
                            child: Transform.scale(
                              scale: hoodieScale,
                              child: _buildHoodieArea(p),
                            ),
                          ),
                          const SizedBox(height: 36),
                          Transform.translate(
                            offset: Offset(0, titleTranslateY),
                            child: Opacity(
                              opacity: titleOpacity,
                              child: Column(
                                children: [
                                  Text(
                                    'Nova Oversized Hoodie',
                                    style: GoogleFonts.poppins(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                      height: 1.1,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'Designed for movement.\nBuilt for everyday performance.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textSecondary,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: top + 8,
              left: 28,
              right: 28,
              child: Opacity(
                opacity: topBarOpacity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'NOVA',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: 2,
                      ),
                    ),
                    _TapScale(
                      onTap: () {},
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(CupertinoIcons.bag,
                            size: 20, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Opacity(
                  opacity: hintOpacity,
                  child: GestureDetector(
                    onTap: _onHintTap,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedBuilder(
                      animation: _hintCtrl,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(0, math.sin(_hintCtrl.value * math.pi) * 4),
                        child: child,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.chevron_up,
                            size: 18,
                            color: AppColors.textSecondary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Scroll up to discover',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHoodieArea(double p) {
    final haloOpacity = (1.0 - p * 0.5).clamp(0.0, 1.0);
    final haloScale = 1.0 + p * 0.5;
    final particleOpacity = (1.0 - p * 1.8).clamp(0.0, 1.0);

    return SizedBox(
      height: 480,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Opacity(
            opacity: (1.0 - p * 1.5).clamp(0.0, 1.0),
            child: AnimatedBuilder(
              animation: _orbitCtrl,
              builder: (_, __) => CustomPaint(
                painter: _OrbitPainter(_orbitCtrl.value),
                size: const Size(double.infinity, 480),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _orbitCtrl,
            builder: (_, __) => CustomPaint(
              painter: _SpotlightPainter(),
              size: const Size(double.infinity, 480),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Opacity(
                opacity: haloOpacity,
                child: Transform.scale(
                  scale: haloScale,
                  child: Container(
                    width: 260,
                    height: 240,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0x20D8D2C8), Color(0x00D8D2C8)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 38,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: _floatCtrl,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, math.sin(_floatCtrl.value * math.pi) * 6),
                  child: child,
                ),
                child: Container(
                  width: 180,
                  height: 14,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0x18000000), Color(0x00000000)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: _floatCtrl,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, math.sin(_floatCtrl.value * math.pi) * 12),
                  child: child,
                ),
                child: Hero(
                  tag: 'product-hoodie',
                  child: Image.asset(
                    _colorDefs[_homeColorIdx].asset,
                    height: 380,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      height: 380,
                      width: 280,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: const Icon(Icons.checkroom_rounded,
                          size: 80, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Opacity(
            opacity: particleOpacity,
            child: AnimatedBuilder(
              animation: _particleCtrl,
              builder: (_, __) => CustomPaint(
                painter: _ParticlePainter(_particleCtrl.value),
                size: const Size(double.infinity, 480),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Particle Painter (Home Screen)
// ═══════════════════════════════════════════════════════════════════

class _ParticlePainter extends CustomPainter {
  final double t;
  _ParticlePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()..style = PaintingStyle.fill;

    final particles = [
      (x: 0.35, y: 0.3, r: 2.5, speed: 1.0, phase: 0.0),
      (x: 0.65, y: 0.35, r: 2.0, speed: 0.7, phase: 1.5),
      (x: 0.42, y: 0.65, r: 1.8, speed: 1.2, phase: 3.0),
      (x: 0.58, y: 0.7, r: 2.2, speed: 0.5, phase: 4.5),
    ];

    for (final p in particles) {
      final px = cx + (p.x - 0.5) * size.width * 0.8 +
          math.sin(t * 2 * math.pi * p.speed + p.phase) * 20;
      final py = cy + (p.y - 0.5) * size.height * 0.6 +
          math.cos(t * 2 * math.pi * p.speed * 0.8 + p.phase) * 15;
      final opacity = (0.3 + math.sin(t * 2 * math.pi * p.speed + p.phase) * 0.2).clamp(0.0, 1.0);

      paint.color = Color.fromRGBO(0xD8, 0xD2, 0xC8, opacity * 0.5);
      canvas.drawCircle(Offset(px, py), p.r, paint);

      paint.color = Color.fromRGBO(0xD8, 0xD2, 0xC8, opacity * 0.15);
      canvas.drawCircle(Offset(px, py), p.r + 4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => old.t != t;
}

class ProductScreen extends StatefulWidget {
  final int initialColorIdx;
  const ProductScreen({super.key, this.initialColorIdx = 0});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final AnimationController _fadeCtrl;
  late final AnimationController _orbitCtrl;
  late final AnimationController _favCtrl;
  late final AnimationController _cartBounceCtrl;
  late final AnimationController _badgeCtrl;
  late final AnimationController _toastCtrl;
  late final AnimationController _flyCtrl;
  late final AnimationController _entranceCtrl;
  late final Animation<double> _entranceValue;
  bool _didPrecache = false;

  final ScrollController _scrollCtrl = ScrollController();
  final ValueNotifier<double> _morphProgress = ValueNotifier(0.0);

  final GlobalKey _cartKey = GlobalKey();
  final GlobalKey _addToCartKey = GlobalKey();
  OverlayEntry? _flyOverlay;
  OverlayEntry? _toastOverlay;
  int _cartCount = 0;
  final List<_CartItem> _cartItems = [];
  OverlayEntry? _cartSheetOverlay;
  OverlayEntry? _checkoutOverlay;
  AnimationController? _sheetCtrl;
  Animation<Offset>? _sheetSlide;
  Animation<double>? _sheetFade;

  int _sizeIdx = 2;
  int _colorIdx = 0;
  int _qty = 1;
  bool _fav = false;
  bool _heroTransitionDone = false;

  static const _colorDefs = [
    _ColorDef(Color(0xFF4C8C4A), 'Forest', 'assets/hoodie_green.png'),
    _ColorDef(Color(0xFF1A1A1A), 'Obsidian', 'assets/hoodie_black.png'),
    _ColorDef(Color(0xFFF5F0E8), 'Cream', 'assets/hoodie_cream.png'),
    _ColorDef(Color(0xFF3B6CB4), 'Pacific', 'assets/hoodie_blue.png'),
  ];
  static const _sizeLabels = ['XS', 'S', 'M', 'L', 'XL'];

  @override
  void initState() {
    super.initState();
    _colorIdx = widget.initialColorIdx;
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4000))
      ..repeat(reverse: true);
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
    _orbitCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 30000))
      ..repeat();
    _favCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400), value: 0.0);
    _cartBounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _badgeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350), value: 0.0);
    _toastCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _flyCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _entranceValue = CurvedAnimation(
        parent: _entranceCtrl, curve: Curves.easeOutCubic);
    _entranceCtrl.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _heroTransitionDone = true);
      });
    });
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPrecache) {
      _didPrecache = true;
      for (final c in _colorDefs) {
        precacheImage(AssetImage(c.asset), context);
      }
    }
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _fadeCtrl.dispose();
    _orbitCtrl.dispose();
    _favCtrl.dispose();
    _cartBounceCtrl.dispose();
    _badgeCtrl.dispose();
    _toastCtrl.dispose();
    _flyCtrl.dispose();
    _entranceCtrl.dispose();
    _morphProgress.dispose();
    _sheetCtrl?.dispose();
    _checkoutOverlay?.remove();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final maxScroll = _scrollCtrl.position.maxScrollExtent;
    if (maxScroll <= 0) return;
    _morphProgress.value =
        (_scrollCtrl.offset / maxScroll).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final bot = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          FadeTransition(
            opacity: CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut),
            child: SingleChildScrollView(
              controller: _scrollCtrl,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 100 + bot),
              child: AnimatedBuilder(
                animation: _entranceCtrl,
                builder: (_, child) {
                  final e = _entranceValue.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: top),
                      _hero(),
                      const SizedBox(height: 40),
                      Transform.translate(
                        offset: Offset(0, (1.0 - e) * 30),
                        child: Opacity(opacity: e, child: _info()),
                      ),
                      const SizedBox(height: 40),
                      Transform.translate(
                        offset: Offset(0, (1.0 - e) * 30),
                        child: Opacity(opacity: e, child: _sizePicker()),
                      ),
                      const SizedBox(height: 32),
                      Transform.translate(
                        offset: Offset(0, (1.0 - e) * 30),
                        child: Opacity(opacity: e, child: _qtyPicker()),
                      ),
                      const SizedBox(height: 40),
                      Transform.translate(
                        offset: Offset(0, (1.0 - e) * 30),
                        child: Opacity(opacity: e, child: _featureCarousel()),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
            ),
          ),
          _topBar(top),
          _bottomBar(bot),
        ],
      ),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────
  Widget _hero() {
    return SizedBox(
      height: 500,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _SpotlightPainter())),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _orbitCtrl,
              builder: (_, __) =>
                  CustomPaint(painter: _OrbitPainter(_orbitCtrl.value)),
            ),
          ),

          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 200,
                height: 18,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x15000000), Color(0x00000000)],
                  ),
                ),
              ),
            ),
          ),

          AnimatedBuilder(
            animation: _floatCtrl,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, math.sin(_floatCtrl.value * math.pi) * 12),
              child: child,
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Hero(
                tag: 'product-hoodie',
                child: _heroTransitionDone
                    ? AnimatedSwitcher(
                        duration: const Duration(milliseconds: 380),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, anim) {
                          final curved = CurvedAnimation(
                            parent: anim,
                            curve: Curves.easeOutCubic,
                          );
                          return FadeTransition(
                            opacity: curved,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.03),
                                end: Offset.zero,
                              ).animate(curved),
                              child: ScaleTransition(
                                scale: Tween<double>(begin: 0.96, end: 1.0)
                                    .animate(curved),
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Image.asset(
                          _colorDefs[_colorIdx].asset,
                          key: ValueKey(_colorIdx),
                          height: 380,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            height: 380,
                            width: 280,
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(32),
                            ),
                            child: const Icon(Icons.checkroom_rounded,
                                size: 80, color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    : Image.asset(
                        _colorDefs[_colorIdx].asset,
                        height: 380,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          height: 380,
                          width: 280,
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: const Icon(Icons.checkroom_rounded,
                              size: 80, color: AppColors.textSecondary),
                        ),
                      ),
              ),
            ),
          ),

          Positioned(right: 18, bottom: 30, child: _thumbnails()),
        ],
      ),
    );
  }

  // ── Thumbnails (sole color selector) ──────────────────────────
  Widget _thumbnails() {
    return Column(
      children: List.generate(4, (i) {
        final sel = _colorIdx == i;
        return _TapScale(
          onTap: _heroTransitionDone ? () => setState(() => _colorIdx = i) : () {},
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.only(bottom: 12),
            width: sel ? 46 : 36,
            height: sel ? 46 : 36,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: sel ? AppColors.accent : AppColors.border,
                width: sel ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Image.asset(
                _colorDefs[i].asset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: _colorDefs[i].color.withValues(alpha: 0.15),
                  child: Icon(Icons.checkroom_rounded,
                      size: 14, color: _colorDefs[i].color),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ── Product Info ───────────────────────────────────────────────
  Widget _info() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nova Oversized Hoodie',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.1,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ...List.generate(
                5,
                (i) => Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Icon(
                    i < 4
                        ? CupertinoIcons.star_fill
                        : CupertinoIcons.star,
                    size: 14,
                    color: AppColors.stars,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('4.8',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary)),
              const SizedBox(width: 6),
              Text('·',
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(width: 6),
              Text('2,847 reviews',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$189',
                style: GoogleFonts.poppins(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 14),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Container(
                  height: 24,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.checkmark_seal_fill,
                        size: 12,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'In Stock',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Feature Carousel ─────────────────────────────────────────
  Widget _featureCarousel() {
    return _FeatureCarousel();
  }

  // ── Size Picker ────────────────────────────────────────────────
  Widget _sizePicker() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Size',
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8)),
          const SizedBox(height: 16),
          Container(
            height: 56,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  alignment: _sizeToAlignment(_sizeIdx),
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 66 - 10) / 5,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(_sizeLabels.length, (i) {
                    final sel = _sizeIdx == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _sizeIdx = i),
                        behavior: HitTestBehavior.opaque,
                        child: Center(
                          child: Text(
                            _sizeLabels[i],
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight:
                                  sel ? FontWeight.w700 : FontWeight.w400,
                              color: sel
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Alignment _sizeToAlignment(int index) {
    const alignments = [
      Alignment.centerLeft,
      Alignment(-0.5, 0),
      Alignment.center,
      Alignment(0.5, 0),
      Alignment.centerRight,
    ];
    return alignments[index];
  }

  // ── Quantity Picker ────────────────────────────────────────────
  Widget _qtyPicker() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quantity',
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8)),
          const SizedBox(height: 16),
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                _qtyBtn(CupertinoIcons.minus, () {
                  if (_qty > 1) setState(() => _qty--);
                }),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      '$_qty',
                      key: ValueKey(_qty),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                  ),
                ),
                _qtyBtn(CupertinoIcons.plus, () {
                  if (_qty < 10) setState(() => _qty++);
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return _TapScale(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 16, color: AppColors.textSecondary),
      ),
    );
  }

  // ── Top Bar ────────────────────────────────────────────────────
  Widget _topBar(double top) {
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _circleBtn(CupertinoIcons.back, () => Navigator.maybePop(context)),
            Row(
              children: [
                _favBtn(),
                const SizedBox(width: 10),
                _cartBtn(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) {
    return _TapScale(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.card,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _favBtn() {
    return _TapScale(
      onTap: () {
        setState(() => _fav = !_fav);
        if (_fav) {
          _favCtrl.forward();
        } else {
          _favCtrl.reverse();
        }
      },
      child: AnimatedBuilder(
        animation: _favCtrl,
        builder: (_, child) => Transform.scale(
          scale: 1.0 + _favCtrl.value * 0.15,
          child: child,
        ),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _fav ? AppColors.accent.withValues(alpha: 0.1) : AppColors.card,
            shape: BoxShape.circle,
            border: Border.all(
              color: _fav ? AppColors.accent : AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            _fav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
            size: 20,
            color: _fav ? AppColors.accent : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _cartBtn() {
    return _TapScale(
      onTap: _openCartSheet,
      child: Container(
        key: _cartKey,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.card,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _cartBounceCtrl,
          builder: (_, child) => Transform.scale(
            scale: 1.0 + _cartBounceCtrl.value * 0.2,
            child: child,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned.fill(
                child: Center(
                  child: Icon(CupertinoIcons.bag, size: 20, color: AppColors.textPrimary),
                ),
              ),
              if (_cartCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: AnimatedBuilder(
                    animation: _badgeCtrl,
                    builder: (_, child) => Transform.scale(
                      scale: 0.5 + _badgeCtrl.value * 0.5,
                      child: child,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '$_cartCount',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1,
                        ),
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

  // ── Bottom Bar ─────────────────────────────────────────────────
  Widget _bottomBar(double bot) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: Listenable.merge([_entranceCtrl, _morphProgress]),
        builder: (_, __) {
          final m = _morphProgress.value;
          final e = _entranceValue.value;

          final bottomMargin = ui.lerpDouble(20, 0, m)!;
          final blurSigma = ui.lerpDouble(30, 0, m)!;
          final bgAlpha = ui.lerpDouble(0.04, 0.0, m)!;
          final borderAlpha = ui.lerpDouble(0.18, 0.0, m)!;
          final shadowBlur = ui.lerpDouble(28, 0, m)!;
          final shadowY = ui.lerpDouble(10, 0, m)!;
          final shadowAlpha = ui.lerpDouble(0.10, 0.0, m)!;

          final priceColor = AppColors.textPrimary;
          final shipColor = AppColors.textSecondary;

          final entranceSlide = ui.lerpDouble(24, 0, e)!;
          final entranceScale = ui.lerpDouble(0.97, 1.0, e)!;

          return Transform.translate(
            offset: Offset(0, entranceSlide),
            child: Transform.scale(
              scale: entranceScale,
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  bottom: bottomMargin + bot,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: blurSigma,
                      sigmaY: blurSigma,
                    ),
                    child: Container(
                      height: 74,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: bgAlpha),
                        borderRadius: BorderRadius.circular(34),
                        border: borderAlpha > 0.01
                            ? Border.all(
                                color: Colors.white
                                    .withValues(alpha: borderAlpha),
                                width: 0.5,
                              )
                            : null,
                        boxShadow: [
                          if (shadowAlpha > 0.005)
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: shadowAlpha),
                              blurRadius: shadowBlur,
                              offset: Offset(0, shadowY),
                            ),
                        ],
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 100,
                            child: _GlassPriceTag(
                              qty: _qty,
                              priceColor: priceColor,
                              shipColor: shipColor,
                            ),
                          ),
                          const Spacer(),
                          _AddToCartButton(
                            addToCartKey: _addToCartKey,
                            cartKey: _cartKey,
                            onAddToCart: _addToCartAnimation,
                            qty: _qty,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _addToCartAnimation() {
    HapticFeedback.lightImpact();

    final btnBox = _addToCartKey.currentContext?.findRenderObject() as RenderBox?;
    final cartBox = _cartKey.currentContext?.findRenderObject() as RenderBox?;
    if (btnBox == null || cartBox == null) return;

    final btnPos = btnBox.localToGlobal(Offset.zero);
    final btnSize = btnBox.size;
    final cartPos = cartBox.localToGlobal(Offset.zero);
    final cartSize = cartBox.size;

    final startX = btnPos.dx + btnSize.width / 2 - 60;
    final startY = btnPos.dy - 60;
    final endX = cartPos.dx + cartSize.width / 2;
    final endY = cartPos.dy + cartSize.height / 2;

    final imageAsset = _colorDefs[_colorIdx].asset;
    final colorName = _colorDefs[_colorIdx].name;
    final sizeName = _sizeLabels[_sizeIdx];

    _flyOverlay = OverlayEntry(
      builder: (_) => _FlyingImageAnimation(
        imageAsset: imageAsset,
        startX: startX,
        startY: startY,
        endX: endX,
        endY: endY,
        animation: CurvedAnimation(
          parent: _flyCtrl,
          curve: Curves.easeInOutCubic,
        ),
        onComplete: () {
          _flyOverlay?.remove();
          _flyOverlay = null;

          setState(() {
            _cartCount += _qty;
            final existingIdx = _cartItems.indexWhere(
              (item) => item.size == sizeName && item.color == colorName,
            );
            if (existingIdx >= 0) {
              final existing = _cartItems[existingIdx];
              _cartItems[existingIdx] = _CartItem(
                name: existing.name,
                size: existing.size,
                color: existing.color,
                asset: existing.asset,
                price: existing.price,
                qty: existing.qty + _qty,
              );
            } else {
              _cartItems.add(_CartItem(
                name: 'Nova Sport Hoodie',
                size: sizeName,
                color: colorName,
                asset: imageAsset,
                price: 189,
                qty: _qty,
              ));
            }
          });

          _badgeCtrl.forward(from: 0.0);
          _cartBounceCtrl.forward(from: 0.0).then((_) {
            _cartBounceCtrl.reverse();
          });

          _showToast();
        },
      ),
    );

    Overlay.of(context).insert(_flyOverlay!);
    _flyCtrl.forward(from: 0.0);
  }

  void _showToast() {
    _toastOverlay?.remove();
    final imageAsset = _colorDefs[_colorIdx].asset;

    _toastOverlay = OverlayEntry(
      builder: (_) => _CartToastWidget(
        animation: CurvedAnimation(
          parent: _toastCtrl,
          curve: Curves.easeOutCubic,
        ),
        imageAsset: imageAsset,
      ),
    );

    Overlay.of(context).insert(_toastOverlay!);
    _toastCtrl.forward(from: 0.0);
    Future.delayed(const Duration(milliseconds: 2200), () {
      _toastCtrl.reverse().then((_) {
        _toastOverlay?.remove();
        _toastOverlay = null;
      });
    });
  }

  void _openCartSheet() {
    if (_cartSheetOverlay != null) return;

    _sheetCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _sheetSlide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _sheetCtrl!,
      curve: Curves.easeOutCubic,
    ));
    _sheetFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sheetCtrl!, curve: const Interval(0.0, 0.5, curve: Curves.easeOut)),
    );

    _cartSheetOverlay = OverlayEntry(
      builder: (_) => _FloatingCartSheet(
        sheetCtrl: _sheetCtrl!,
        sheetSlide: _sheetSlide!,
        sheetFade: _sheetFade!,
        cartItems: _cartItems,
        onClose: _closeCartSheet,
        onRemoveItem: (index) {
          setState(() {
            _cartItems.removeAt(index);
            _cartCount = _cartItems.fold(0, (sum, item) => sum + item.qty);
          });
          if (_cartItems.isEmpty) {
            _closeCartSheet();
          } else {
            _cartSheetOverlay?.markNeedsBuild();
          }
        },
        onUpdateQty: (index, delta) {
          setState(() {
            final item = _cartItems[index];
            final newQty = item.qty + delta;
            if (newQty <= 0) {
              _cartItems.removeAt(index);
              _cartCount = _cartItems.fold(0, (sum, item) => sum + item.qty);
              if (_cartItems.isEmpty) _closeCartSheet();
            } else {
              _cartItems[index] = _CartItem(
                name: item.name,
                size: item.size,
                color: item.color,
                asset: item.asset,
                price: item.price,
                qty: newQty,
              );
              _cartCount = _cartItems.fold(0, (sum, item) => sum + item.qty);
            }
          });
          _cartSheetOverlay?.markNeedsBuild();
        },
        onCheckout: _launchCheckout,
      ),
    );

    Overlay.of(context).insert(_cartSheetOverlay!);
    _sheetCtrl!.forward();
  }

  void _closeCartSheet() {
    _sheetCtrl?.reverse().then((_) {
      _cartSheetOverlay?.remove();
      _cartSheetOverlay = null;
      _sheetCtrl?.dispose();
      _sheetCtrl = null;
    });
  }

  void _launchCheckout() {
    if (_checkoutOverlay != null) return;
    HapticFeedback.mediumImpact();

    _cartSheetOverlay?.remove();
    _cartSheetOverlay = null;
    _sheetCtrl?.dispose();
    _sheetCtrl = null;

    final imageAsset = _colorDefs[_colorIdx].asset;
    final colorDef = _colorDefs[_colorIdx];
    final sizeLabel = _sizeLabels[_sizeIdx];

    _checkoutOverlay = OverlayEntry(
      builder: (_) => _CheckoutSuccessOverlay(
        imageAsset: imageAsset,
        colorDef: colorDef,
        sizeLabel: sizeLabel,
        allColorDefs: _colorDefs,
        onDismiss: () {
          _checkoutOverlay?.remove();
          _checkoutOverlay = null;
          setState(() {
            _cartItems.clear();
            _cartCount = 0;
          });
        },
      ),
    );

    Overlay.of(context).insert(_checkoutOverlay!);
  }
}

// ═══════════════════════════════════════════════════════════════════
// Data
// ═══════════════════════════════════════════════════════════════════
// Data
// ═══════════════════════════════════════════════════════════════════

class _ColorDef {
  final Color color;
  final String name;
  final String asset;
  const _ColorDef(this.color, this.name, this.asset);
}

class _CartItem {
  final String name;
  final String size;
  final String color;
  final String asset;
  final int price;
  final int qty;
  const _CartItem({
    required this.name,
    required this.size,
    required this.color,
    required this.asset,
    required this.price,
    this.qty = 1,
  });
}

// ═══════════════════════════════════════════════════════════════════
// Feature Carousel – Premium centered horizontal carousel
// ═══════════════════════════════════════════════════════════════════

class _FeatureCarousel extends StatefulWidget {
  @override
  State<_FeatureCarousel> createState() => _FeatureCarouselState();
}

class _FeatureCarouselState extends State<_FeatureCarousel> {
  static const _vpf = 0.84;
  static const _cardH = 380.0;
  late final PageController _pc;
  double _page = 0;

  static const _cards = [
    _CarouselCard(
      icon: CupertinoIcons.cube_box_fill,
      title: 'Product Details',
      items: [
        _FeatureItem(CupertinoIcons.wind, 'Wind Resistant', 'Performance shell blocks cold windchill'),
        _FeatureItem(CupertinoIcons.cloud, 'Ultra Light', '280gsm premium fleece construction'),
        _FeatureItem(CupertinoIcons.arrow_up_circle, 'Breathable', 'Engineered ventilation zones'),
      ],
    ),
    _CarouselCard(
      icon: Icons.local_shipping_outlined,
      title: 'Shipping & Returns',
      items: [
        _FeatureItem(CupertinoIcons.money_dollar_circle, 'Free Express Shipping', 'Complimentary on all orders'),
        _FeatureItem(CupertinoIcons.clock, '2–4 Business Days', 'Fast tracked delivery worldwide'),
        _FeatureItem(CupertinoIcons.refresh, '30-Day Returns', 'Hassle-free exchanges & refunds'),
      ],
    ),
    _CarouselCard(
      icon: Icons.eco_outlined,
      title: 'Care Instructions',
      items: [
        _FeatureItem(CupertinoIcons.tag, '80% Cotton, 20% Polyester', 'Premium blend for lasting comfort'),
        _FeatureItem(CupertinoIcons.layers, '280gsm French Terry', 'Heavyweight built to hold its shape'),
        _FeatureItem(CupertinoIcons.drop, 'Machine Wash Cold', 'Tumble dry low, wash inside out'),
      ],
    ),
    _CarouselCard(
      icon: Icons.straighten,
      title: 'Size Guide',
      isTable: true,
      items: [
        _FeatureItem(CupertinoIcons.person, 'Oversized Fit', 'Size down for a regular fit'),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pc = PageController(viewportFraction: _vpf)..addListener(_onScroll);
  }

  void _onScroll() {
    final p = _pc.page;
    if (p != null && p != _page) setState(() => _page = p);
  }

  @override
  void dispose() {
    _pc.removeListener(_onScroll);
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: _cardH,
          child: AnimatedBuilder(
            animation: _pc,
            builder: (context, _) {
              return PageView.builder(
                controller: _pc,
                itemCount: _cards.length,
                clipBehavior: Clip.none,
                itemBuilder: (_, i) {
                  final dist = (i - _page).abs().clamp(0.0, 1.0);
                  final scale = ui.lerpDouble(1.0, 0.92, dist)!;
                  final opacity = ui.lerpDouble(1.0, 0.55, dist)!;
                  final ty = ui.lerpDouble(0.0, 6.0, dist)!;
                  final elev = ui.lerpDouble(14.0, 5.0, dist)!;
                  final blur = ui.lerpDouble(40.0, 16.0, dist)!;

                  return AnimatedScale(
                    scale: scale,
                    duration: const Duration(milliseconds: 440),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.center,
                    child: AnimatedOpacity(
                      opacity: opacity,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOut,
                      child: Transform.translate(
                        offset: Offset(0, ty),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(34),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: elev > 10 ? 0.07 : 0.03),
                                blurRadius: blur,
                                offset: Offset(0, elev * 0.5),
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: elev > 10 ? 0.03 : 0.01),
                                blurRadius: blur * 1.6,
                                offset: Offset(0, elev),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(34),
                            child: _cards[i].isTable
                                ? _buildTableCard(_cards[i])
                                : _buildFeatureCard(_cards[i]),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        _buildDots(),
      ],
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_cards.length, (i) {
        final active = i == _page.round();
        return AnimatedContainer(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 24 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : AppColors.border,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  // ── Feature Card ──────────────────────────────────────────────
  Widget _buildFeatureCard(_CarouselCard card) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(card.icon, size: 17, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  card.title,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 2,
            width: 32,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 16),
          ...card.items.asMap().entries.map((entry) {
            final item = entry.value;
            final isLast = entry.key == card.items.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F6F3),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(item.icon, size: 14, color: AppColors.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.sub,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Table Card ────────────────────────────────────────────────
  Widget _buildTableCard(_CarouselCard card) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(card.icon, size: 17, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  card.title,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 2,
            width: 32,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F6F3),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _tableHeader(['Size', 'Chest', 'Length', 'Fit']),
                const SizedBox(height: 8),
                _tableRow(['XS', '86 cm', '68 cm', 'Slim']),
                const SizedBox(height: 6),
                _tableRow(['S', '91 cm', '71 cm', 'Slim']),
                const SizedBox(height: 6),
                _tableRow(['M', '96 cm', '74 cm', 'Regular']),
                const SizedBox(height: 6),
                _tableRow(['L', '101 cm', '77 cm', 'Regular']),
                const SizedBox(height: 6),
                _tableRow(['XL', '106 cm', '80 cm', 'Relaxed']),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ...card.items.map((item) => Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F6F3),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(item.icon, size: 14, color: AppColors.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.sub,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _tableHeader(List<String> cols) {
    return Row(
      children: cols
          .map((c) => Expanded(
                child: Text(
                  c,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _tableRow(List<String> cols) {
    return Row(
      children: cols
          .map((c) => Expanded(
                child: Text(
                  c,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class _CarouselCard {
  final IconData icon;
  final String title;
  final bool isTable;
  final List<_FeatureItem> items;

  const _CarouselCard({
    required this.icon,
    required this.title,
    this.isTable = false,
    required this.items,
  });
}

class _FeatureItem {
  final IconData icon;
  final String label;
  final String sub;

  const _FeatureItem(this.icon, this.label, this.sub);
}

// ═══════════════════════════════════════════════════════════════════
// Tap Scale Widget
// ═══════════════════════════════════════════════════════════════════

class _TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TapScale({required this.child, required this.onTap});

  @override
  State<_TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<_TapScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _anim = Tween<double>(begin: 1.0, end: 0.97).animate(CurvedAnimation(
      parent: _ctrl,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, child) =>
            Transform.scale(scale: _anim.value, child: child),
        child: widget.child,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Custom Painters
// ═══════════════════════════════════════════════════════════════════

class _SpotlightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x08000000), Color(0x00000000)],
      ).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.38),
          radius: 180));
    canvas.drawCircle(
        Offset(size.width * 0.5, size.height * 0.38), 180, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OrbitPainter extends CustomPainter {
  final double t;
  _OrbitPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final orbitW = 290.0;
    final orbitH = 210.0;
    final orbitRect = Rect.fromCenter(center: c, width: orbitW, height: orbitH);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0)
      ..color = const Color(0x0DD8D2C8);
    canvas.drawOval(orbitRect, glowPaint);

    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    orbitPaint.shader = ui.Gradient.sweep(
      c,
      [
        const Color(0x00D8D2C8),
        const Color(0x55D8D2C8),
        const Color(0x7AD8D2C8),
        const Color(0x55D8D2C8),
        const Color(0x00D8D2C8),
        const Color(0x44D8D2C8),
        const Color(0x66D8D2C8),
        const Color(0x44D8D2C8),
        const Color(0x00D8D2C8),
      ],
      [0.0, 0.12, 0.25, 0.38, 0.5, 0.62, 0.75, 0.88, 1.0],
    );
    canvas.drawOval(orbitRect, orbitPaint);

    const nodeData = [
      (radiusX: 145.0, radiusY: 105.0, speed: 1.0, size: 2.8, opacity: 0.7),
      (radiusX: 140.0, radiusY: 100.0, speed: -0.7, size: 2.2, opacity: 0.5),
      (radiusX: 148.0, radiusY: 108.0, speed: 1.3, size: 2.5, opacity: 0.6),
      (radiusX: 135.0, radiusY: 95.0, speed: -0.5, size: 2.0, opacity: 0.45),
    ];

    for (final node in nodeData) {
      final angle = t * 2 * math.pi * node.speed;
      final nx = c.dx + node.radiusX * math.cos(angle);
      final ny = c.dy + node.radiusY * math.sin(angle);
      final nodePos = Offset(nx, ny);

      final nodeGlow = Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
        ..color = Color.fromARGB((node.opacity * 255 * 0.4).round(), 0xD8, 0xD2, 0xC8);
      canvas.drawCircle(nodePos, node.size + 3, nodeGlow);

      final nodePaint = Paint()
        ..color = Color.fromARGB((node.opacity * 255).round(), 0xD8, 0xD2, 0xC8);
      canvas.drawCircle(nodePos, node.size, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) => old.t != t;
}

// ═══════════════════════════════════════════════════════════════════
// Glass Price Tag
// ═══════════════════════════════════════════════════════════════════

class _GlassPriceTag extends StatelessWidget {
  final int qty;
  final Color priceColor;
  final Color shipColor;
  const _GlassPriceTag({
    required this.qty,
    required this.priceColor,
    required this.shipColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            '\$${189 * qty}',
            key: ValueKey(qty),
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: priceColor,
              height: 1.0,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Free shipping',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: shipColor,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Add to Cart Button
// ═══════════════════════════════════════════════════════════════════

class _AddToCartButton extends StatefulWidget {
  final GlobalKey addToCartKey;
  final GlobalKey cartKey;
  final VoidCallback onAddToCart;
  final int qty;

  const _AddToCartButton({
    required this.addToCartKey,
    required this.cartKey,
    required this.onAddToCart,
    required this.qty,
  });

  @override
  State<_AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<_AddToCartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double> _pressAnim;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _pressAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onAddToCart();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: AnimatedBuilder(
        animation: _pressAnim,
        builder: (_, child) => Transform.scale(
          scale: _pressAnim.value,
          child: child,
        ),
        child: Container(
          key: widget.addToCartKey,
          height: 58,
          width: 170,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(29),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(CupertinoIcons.bag, size: 18, color: Colors.white),
              const SizedBox(width: 10),
              Text('Add to Cart',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Flying Image Animation
// ═══════════════════════════════════════════════════════════════════

class _FlyingImageAnimation extends StatelessWidget {
  final String imageAsset;
  final double startX;
  final double startY;
  final double endX;
  final double endY;
  final Animation<double> animation;
  final VoidCallback onComplete;

  const _FlyingImageAnimation({
    required this.imageAsset,
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
    required this.animation,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        final t = animation.value;
        if (t == 1.0) {
          WidgetsBinding.instance.addPostFrameCallback((_) => onComplete());
        }

        final midX = (startX + endX) / 2;
        final midY = (startY + endY) / 2 - 120;

        final path = Path()
          ..moveTo(startX, startY)
          ..quadraticBezierTo(midX, midY, endX, endY);

        final metrics = path.computeMetrics().first;
        final tangent = metrics.getTangentForOffset(t * metrics.length)!;
        final position = tangent.position;

        final scale = 1.0 - t * 0.65;
        final opacity = 1.0 - t * 0.3;
        final rotation = t * (6 * math.pi / 180);

        return Positioned(
          left: position.dx - 60,
          top: position.dy - 60,
          child: Transform.rotate(
            angle: rotation,
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.card,
                        child: const Icon(Icons.checkroom_rounded,
                            size: 40, color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Cart Toast Widget
// ═══════════════════════════════════════════════════════════════════

class _CartToastWidget extends StatelessWidget {
  final Animation<double> animation;
  final String imageAsset;

  const _CartToastWidget({
    required this.animation,
    required this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) {
        final slideOffset = (1.0 - animation.value) * 40;
        return Positioned(
          bottom: bottomPadding + 100 + slideOffset,
          left: 28,
          right: 28,
          child: Opacity(
            opacity: animation.value,
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 40,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  imageAsset,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 44,
                    height: 44,
                    color: AppColors.surface,
                    child: const Icon(Icons.checkroom_rounded,
                        size: 20, color: AppColors.textSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Added to Cart',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Product has been added successfully.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.checkmark,
                  size: 16,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Floating Cart Sheet
// ═══════════════════════════════════════════════════════════════════

class _FloatingCartSheet extends StatefulWidget {
  final AnimationController sheetCtrl;
  final Animation<Offset> sheetSlide;
  final Animation<double> sheetFade;
  final List<_CartItem> cartItems;
  final VoidCallback onClose;
  final void Function(int index) onRemoveItem;
  final void Function(int index, int delta) onUpdateQty;
  final VoidCallback onCheckout;

  const _FloatingCartSheet({
    required this.sheetCtrl,
    required this.sheetSlide,
    required this.sheetFade,
    required this.cartItems,
    required this.onClose,
    required this.onRemoveItem,
    required this.onUpdateQty,
    required this.onCheckout,
  });

  @override
  State<_FloatingCartSheet> createState() => _FloatingCartSheetState();
}

class _FloatingCartSheetState extends State<_FloatingCartSheet> {
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return AnimatedBuilder(
      animation: widget.sheetCtrl,
      builder: (_, __) {
        final fadeVal = widget.sheetFade.value;
        final slideVal = widget.sheetSlide.value;

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.25 * fadeVal),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              top: topPadding + 80,
              child: Transform.translate(
                offset: Offset(0, slideVal.dy * (MediaQuery.of(context).size.height * 0.6)),
                child: Opacity(
                  opacity: fadeVal,
                  child: GestureDetector(
                    onVerticalDragEnd: (details) {
                      if (details.primaryVelocity != null && details.primaryVelocity! > 300) {
                        widget.onClose();
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(34),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 40,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 80,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildDragIndicator(),
                          _buildHeader(),
                          Expanded(
                            child: widget.cartItems.isEmpty
                                ? _buildEmptyState()
                                : _buildCartList(),
                          ),
                          if (widget.cartItems.isNotEmpty) _buildSummary(),
                          if (widget.cartItems.isNotEmpty) _buildCheckoutButton(bottomPadding),
                          SizedBox(height: bottomPadding > 0 ? 8 : 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDragIndicator() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shopping Cart',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.cartItems.length} item${widget.cartItems.length != 1 ? 's' : ''}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _TapScale(
            onTap: widget.onClose,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                CupertinoIcons.xmark,
                size: 16,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: widget.cartItems.length,
      itemBuilder: (context, index) {
        final item = widget.cartItems[index];
        return _CartItemCard(
          item: item,
          index: index,
          delayMs: index * 80,
          onRemove: () => widget.onRemoveItem(index),
          onUpdateQty: (delta) => widget.onUpdateQty(index, delta),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.bag,
                size: 32,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Your cart is empty',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Looks like you haven\'t added anything yet.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            _TapScale(
              onTap: widget.onClose,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Text(
                  'Continue Shopping',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    final subtotal = widget.cartItems.fold<int>(0, (sum, item) => sum + item.price * item.qty);
    const shipping = 0;
    const discount = 0;
    final tax = (subtotal * 0.08).round();
    final total = subtotal + shipping + discount + tax;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', '\$$subtotal'),
          const SizedBox(height: 8),
          _summaryRow('Shipping', shipping == 0 ? 'Free' : '\$$shipping'),
          const SizedBox(height: 8),
          _summaryRow('Discount', discount == 0 ? '-' : '-\$$discount'),
          const SizedBox(height: 8),
          _summaryRow('Estimated Tax', '\$$tax'),
          const SizedBox(height: 12),
          Container(height: 0.5, color: AppColors.border),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '\$$total',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutButton(double bottomPadding) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPadding > 0 ? 8 : 16),
      child: _TapScale(
        onTap: widget.onCheckout,
        child: Container(
          height: 60,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'Checkout',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Cart Item Card
// ═══════════════════════════════════════════════════════════════════

class _CartItemCard extends StatefulWidget {
  final _CartItem item;
  final int index;
  final int delayMs;
  final VoidCallback onRemove;
  final void Function(int delta) onUpdateQty;

  const _CartItemCard({
    required this.item,
    required this.index,
    required this.delayMs,
    required this.onRemove,
    required this.onUpdateQty,
  });

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _enterAnim;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _enterAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic),
    );
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _enterCtrl.forward();
    });
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _enterAnim,
      builder: (_, child) {
        final slideY = (1.0 - _enterAnim.value) * 20;
        return Transform.translate(
          offset: Offset(0, slideY),
          child: Opacity(
            opacity: _enterAnim.value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 96,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 0.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                widget.item.asset,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 72,
                  height: 72,
                  color: AppColors.surface,
                  child: const Icon(Icons.checkroom_rounded,
                      size: 28, color: AppColors.textSecondary),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.name,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.item.color}  ·  ${widget.item.size}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _QuantityStepper(
                    qty: widget.item.qty,
                    onUpdate: widget.onUpdateQty,
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _TapScale(
                  onTap: widget.onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      CupertinoIcons.xmark,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14, bottom: 10),
                  child: Text(
                    '\$${widget.item.price * widget.item.qty}',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Quantity Stepper
// ═══════════════════════════════════════════════════════════════════

class _QuantityStepper extends StatefulWidget {
  final int qty;
  final void Function(int delta) onUpdate;

  const _QuantityStepper({required this.qty, required this.onUpdate});

  @override
  State<_QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<_QuantityStepper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void didUpdateWidget(covariant _QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.qty != widget.qty) {
      _bounceCtrl.forward(from: 0.0).then((_) => _bounceCtrl.reverse());
    }
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepperBtn(
            icon: CupertinoIcons.minus,
            onTap: () => widget.onUpdate(-1),
          ),
          AnimatedBuilder(
            animation: _bounceCtrl,
            builder: (_, child) => Transform.scale(
              scale: 1.0 + _bounceCtrl.value * 0.15,
              child: child,
            ),
            child: SizedBox(
              width: 32,
              child: Text(
                '${widget.qty}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          _stepperBtn(
            icon: CupertinoIcons.plus,
            onTap: () => widget.onUpdate(1),
          ),
        ],
      ),
    );
  }

  Widget _stepperBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Icon(icon, size: 14, color: AppColors.textSecondary),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Checkout Success Overlay
// ═══════════════════════════════════════════════════════════════════

class _CheckoutSuccessOverlay extends StatefulWidget {
  final String imageAsset;
  final _ColorDef colorDef;
  final String sizeLabel;
  final List<_ColorDef> allColorDefs;
  final VoidCallback onDismiss;

  const _CheckoutSuccessOverlay({
    required this.imageAsset,
    required this.colorDef,
    required this.sizeLabel,
    required this.allColorDefs,
    required this.onDismiss,
  });

  @override
  State<_CheckoutSuccessOverlay> createState() =>
      _CheckoutSuccessOverlayState();
}

class _CheckoutSuccessOverlayState extends State<_CheckoutSuccessOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final AnimationController _dismissCtrl;
  bool _dismissing = false;

  // Sub-animations driven by one master timeline (3400ms)
  late final Animation<double> _bgDim;
  late final Animation<double> _blur;
  late final Animation<double> _hoodieMove;
  late final Animation<double> _hoodieRotate;
  late final Animation<double> _highlightSweep;
  late final Animation<double> _chipOrbit;
  late final Animation<double> _sizeFly;
  late final Animation<double> _cardFade;
  late final Animation<double> _cardSlide;

  // Dismiss animations (300ms)
  late final Animation<double> _dismissDim;
  late final Animation<double> _dismissBlur;
  late final Animation<double> _dismissCardOpacity;
  late final Animation<double> _dismissCardScale;
  late final Animation<double> _dismissCardSlide;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );

    // ── Step 2: background dim + blur ──
    _bgDim = Tween<double>(begin: 0.0, end: 0.60).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.02, 0.22, curve: Curves.easeOut),
      ),
    );
    _blur = Tween<double>(begin: 0.0, end: 22.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.02, 0.28, curve: Curves.easeOut),
      ),
    );

    // ── Step 3: hoodie scale + move ──
    _hoodieMove = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.06, 0.48, curve: Curves.easeOutCubic),
      ),
    );

    // ── Step 4: subtle3D rotation ──
    _hoodieRotate = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.18, 0.72, curve: Curves.easeInOut),
      ),
    );

    // ── Step 5: fabric highlight sweep ──
    _highlightSweep = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.22, 0.68, curve: Curves.easeInOut),
      ),
    );

    // ── Step 6: chip orbit ──
    _chipOrbit = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.28, 0.82, curve: Curves.linear),
      ),
    );

    // ── Step 7: size chip fly-in ──
    _sizeFly = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.40, 0.66, curve: Curves.easeOutBack),
      ),
    );

    // ── Step 9: confirmation card ──
    _cardFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.62, 0.84, curve: Curves.easeOut),
      ),
    );
    _cardSlide = Tween<double>(begin: 28.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.62, 0.84, curve: Curves.easeOutCubic),
      ),
    );

    _dismissCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _dismissDim = Tween<double>(begin: 0.60, end: 0.0).animate(
      CurvedAnimation(parent: _dismissCtrl, curve: Curves.easeOutCubic),
    );
    _dismissBlur = Tween<double>(begin: 22.0, end: 0.0).animate(
      CurvedAnimation(parent: _dismissCtrl, curve: Curves.easeOutCubic),
    );
    _dismissCardOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _dismissCtrl, curve: Curves.easeOutCubic),
    );
    _dismissCardScale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _dismissCtrl, curve: Curves.easeOutCubic),
    );
    _dismissCardSlide = Tween<double>(begin: 0.0, end: 16.0).animate(
      CurvedAnimation(parent: _dismissCtrl, curve: Curves.easeOutCubic),
    );

    _dismissCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onDismiss();
      }
    });

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _dismissCtrl.dispose();
    super.dispose();
  }

  void _startDismiss() {
    if (_dismissing) return;
    _dismissing = true;
    _dismissCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final topPad = MediaQuery.of(context).padding.top;
    final cx = screen.width / 2;
    final screenH = screen.height;

    // Adaptive sizing for small screens
    final isSmall = screenH < 700;
    final hoodScale = isSmall ? 1.2 : 1.7;
    final hoodCenterY = isSmall ? screenH * 0.26 : screenH * 0.32;
    final hoodStartY = topPad + 230;

    return AnimatedBuilder(
      animation: Listenable.merge([_ctrl, _dismissCtrl]),
      builder: (_, __) {
        // Hoodie position (animates from hero to center)
        final scale = ui.lerpDouble(1.0, hoodScale, _hoodieMove.value)!;
        final curY = ui.lerpDouble(hoodStartY, hoodCenterY, _hoodieMove.value)!;
        final imgW = 244.0 * scale;
        final imgH = 330.0 * scale;
        final imgLeft = cx - imgW / 2;
        final imgTop = curY - imgH / 2;
        final hoodBottom = curY + imgH / 2;

        // Dismiss values (override entrance values when dismissing)
        final bgAlpha = _dismissing ? _dismissDim.value : _bgDim.value;
        final blurVal = _dismissing ? _dismissBlur.value : _blur.value;
        final cardOp = _dismissing ? _dismissCardOpacity.value : _cardFade.value;
        final cardSl = _dismissing ? _dismissCardSlide.value : _cardSlide.value;
        final cardSc = _dismissing ? _dismissCardScale.value : 1.0;

        return GestureDetector(
          onTap: _startDismiss,
          child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              // ── Step 2: dim overlay ──
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: bgAlpha),
                ),
              ),

              // ── Step 2: blur ──
              if (blurVal > 0.2)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: blurVal,
                      sigmaY: blurVal,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),

              // ── Step 3 + 4: hoodie with 3D rotation ──
              Positioned(
                left: imgLeft,
                top: imgTop,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(
                      math.sin(_hoodieRotate.value * math.pi * 2) *
                          8 *
                          (math.pi / 180),
                    ),
                  child: Image.asset(
                    widget.imageAsset,
                    width: imgW,
                    height: imgH,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // ── Step 5: fabric highlight ──
              if (_highlightSweep.value > -1.4 &&
                  _highlightSweep.value < 1.4)
                Positioned(
                  left: imgLeft,
                  top: imgTop,
                  child: SizedBox(
                    width: imgW,
                    height: imgH,
                    child: Align(
                      alignment: Alignment(_highlightSweep.value, 0),
                      child: Container(
                        width: 55 * scale,
                        height: imgH,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(alpha: 0.13),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // ── Step 6: orbiting color chips ──
              ..._buildOrbitChips(cx, hoodCenterY),

              // ── Step 7: size chip ──
              if (_sizeFly.value > 0.01)
                Positioned(
                  left: ui.lerpDouble(
                      cx + 80, cx - 24, _sizeFly.value.clamp(0.0, 1.0))!,
                  top: ui.lerpDouble(hoodBottom + 36, hoodBottom + 14,
                      _sizeFly.value.clamp(0.0, 1.0))!,
                  child: Transform.scale(
                    scale: ui.lerpDouble(
                        0.4, 1.0, _sizeFly.value.clamp(0.0, 1.0))!,
                    child: Opacity(
                      opacity: _sizeFly.value.clamp(0.0, 1.0),
                      child: Container(
                        height: 30,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.07),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            widget.sizeLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // ── Step 9: confirmation card ──
              if (cardOp > 0.01)
                Positioned(
                  left: 28,
                  right: 28,
                  top: hoodBottom + 64 + cardSl,
                  child: Transform.scale(
                    scale: cardSc,
                    child: Opacity(
                      opacity: cardOp.clamp(0.0, 1.0),
                      child: GestureDetector(
                        onTap: () {},
                        child: _buildCard(),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        );
      },
    );
  }

  // ── Orbiting color chips ──────────────────────────────────────
  List<Widget> _buildOrbitChips(double cx, double cy) {
    final t = _chipOrbit.value;
    final chips = <Widget>[];

    // Each chip has unique orbit parameters for organic feel
    const orbits = [
      (rx: 145.0, ry: 88.0, speed: 1.0, phase: 0.0),
      (rx: 118.0, ry: 108.0, speed: 0.72, phase: 1.5708),
      (rx: 155.0, ry: 82.0, speed: 1.18, phase: 3.1416),
      (rx: 128.0, ry: 98.0, speed: 0.85, phase: 4.7124),
    ];

    for (var i = 0; i < 4; i++) {
      final o = orbits[i];
      final angle = t * math.pi * 2 * o.speed + o.phase;
      final x = cx + math.cos(angle) * o.rx - 18;
      final y = cy + math.sin(angle) * o.ry - 18;

      // Smooth fade in/out
      final opacity = (t < 0.08
              ? t / 0.08
              : t > 0.72
                  ? (1.0 - t) / 0.28
                  : 1.0)
          .clamp(0.0, 1.0);

      final s = 0.88 + math.sin(angle * 1.3) * 0.12;

      chips.add(
        Positioned(
          left: x,
          top: y,
          child: Opacity(
            opacity: opacity,
            child: Transform.scale(
              scale: s,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color:
                        widget.allColorDefs[i].color.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.09),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Image.asset(
                    widget.allColorDefs[i].asset,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return chips;
  }

  // ── Confirmation card ─────────────────────────────────────────
  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.successBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.check_mark,
                  size: 14,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Order Confirmed',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Your hoodie is now being prepared.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          Container(height: 0.5, color: AppColors.border),
          const SizedBox(height: 14),
          _detailRow('Estimated delivery', 'July 15 – July 17'),
          const SizedBox(height: 10),
          _detailRow('Order', '#NS-20481'),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}