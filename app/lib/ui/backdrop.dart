import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'theme.dart';

/// Hand-inked 9:16 drawings about learning words; index 0 is the procedural ice.
/// The drawings come from docs/arka-plan. The index is stored on the phone, so keep the order.
class WallpaperTheme {
  const WallpaperTheme({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    this.asset,
    required this.previewColors,
    this.darkArt = false,
  });

  final String id, nameTr, nameEn;
  final String? asset;
  final List<Color> previewColors;

  /// Drawn with light ink on dark paper.
  final bool darkArt;

  String name(bool en) => en ? nameEn : nameTr;
}

const wallpaperThemes = <WallpaperTheme>[
  WallpaperTheme(
    id: 'classic_ice',
    nameTr: 'Klasik Buzul',
    nameEn: 'Classic Ice',
    previewColors: [Color(0xFFFBFDFF), Color(0xFFC6DDF3)],
  ),
  WallpaperTheme(
    id: 'talking_book',
    nameTr: 'Konuşan Kitap',
    nameEn: 'Talking Book',
    asset: 'assets/wallpapers/wp_01_konusan_kitap.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'word_constellations',
    nameTr: 'Kelime Takımyıldızı',
    nameEn: 'Word Constellations',
    asset: 'assets/wallpapers/wp_02_kelime_takimyildizi.jpg',
    previewColors: [Color(0xFF1F1E1D), Color(0xFFD97757)],
    darkArt: true,
  ),
  WallpaperTheme(
    id: 'word_garden',
    nameTr: 'Kelime Bahçesi',
    nameEn: 'Word Garden',
    asset: 'assets/wallpapers/wp_03_kelime_bahcesi.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'paper_boats',
    nameTr: 'Kâğıt Gemi Yolu',
    nameEn: 'Paper Boat River',
    asset: 'assets/wallpapers/wp_04_kagit_gemi_yolu.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'word_line',
    nameTr: 'Kelime İpi',
    nameEn: 'Word Line',
    asset: 'assets/wallpapers/wp_05_kelime_ipi.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'balloon_fleet',
    nameTr: 'Balon Filosu',
    nameEn: 'Balloon Fleet',
    asset: 'assets/wallpapers/wp_06_balon_filosu.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'paper_moths',
    nameTr: 'Fener ve Pervaneler',
    nameEn: 'Lantern and Moths',
    asset: 'assets/wallpapers/wp_07_fener_pervaneler.jpg',
    previewColors: [Color(0xFF1F1E1D), Color(0xFFD97757)],
    darkArt: true,
  ),
  WallpaperTheme(
    id: 'memory_workshop',
    nameTr: 'Hafıza Atölyesi',
    nameEn: 'Memory Workshop',
    asset: 'assets/wallpapers/wp_08_hafiza_atolyesi.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'word_sea',
    nameTr: 'Kelime Denizi',
    nameEn: 'Sea of Words',
    asset: 'assets/wallpapers/wp_09_kelime_denizi.jpg',
    previewColors: [Color(0xFF1F1E1D), Color(0xFF8A5A44)],
    darkArt: true,
  ),
  WallpaperTheme(
    id: 'keys',
    nameTr: 'Anahtarlar',
    nameEn: 'Keys',
    asset: 'assets/wallpapers/wp_10_anahtarlar.jpg',
    previewColors: [Color(0xFF1F1E1D), Color(0xFFD97757)],
    darkArt: true,
  ),
  WallpaperTheme(
    id: 'word_train',
    nameTr: 'Kelime Treni',
    nameEn: 'Word Train',
    asset: 'assets/wallpapers/wp_11_kelime_treni.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'book_town',
    nameTr: 'Kitap Kasabası',
    nameEn: 'Book Town',
    asset: 'assets/wallpapers/wp_12_kitap_kasabasi.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'post_birds',
    nameTr: 'Posta Kuşları',
    nameEn: 'Post Birds',
    asset: 'assets/wallpapers/wp_13_posta_kuslari.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'coffee_steam',
    nameTr: 'Kahve Buharı',
    nameEn: 'Coffee Steam',
    asset: 'assets/wallpapers/wp_14_kahve_buhari.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
];

/// Swaps paper and ink but keeps every hue: ivory paper becomes charcoal, black lines become ivory,
/// terracotta stays terracotta. Works both ways, so each drawing suits the light and the dark mode.
const _negative = ColorFilter.matrix(<double>[
  0.5778, -1.4396, -0.1450, 0, 280.8,
  -0.4289, -0.4329, -0.1450, 0, 280.8,
  -0.4289, -1.4396, 0.8617, 0, 280.8,
  0, 0, 0, 1, 0,
]);

/// One drawing in the ink of the current mode. [width] limits the decoded size, for small previews.
class WallpaperArt extends StatelessWidget {
  const WallpaperArt({super.key, required this.theme, this.width, this.alignment = Alignment.center});
  final WallpaperTheme theme;
  final Alignment alignment;
  final int? width;

  @override
  Widget build(BuildContext context) {
    final file = AssetImage(theme.asset!);
    // Painted as a decoration, the filter needs no layer of its own while the picture tilts.
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: width == null ? file : ResizeImage(file, width: width),
          fit: BoxFit.cover,
          alignment: alignment,
          filterQuality: FilterQuality.medium,
          colorFilter: theme.darkArt == Ice.of(context).dark ? null : _negative,
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// Shared native motion hub backed by iOS CoreMotion / Android SensorManager
/// (`EventChannel('app.dilsinavihazirlik/motion')`): [tilt] for the wallpaper, [force] for things
/// that fall. Also supports interactive manual tilt (for Simulator previews & pointer devices).
/// The sensor runs only while someone listens and the app is in front.
class SpatialTiltHub {
  SpatialTiltHub._();
  static final instance = SpatialTiltHub._();

  static const _channel = EventChannel('app.dilsinavihazirlik/motion');
  final tilt = ValueNotifier<Offset>(Offset.zero);

  /// What a loose object on the screen feels, in g, y pointing down. Upright and still without a sensor.
  final force = ValueNotifier<Offset>(upright);
  static const upright = Offset(0, 1);

  AppLifecycleListener? _life;
  StreamSubscription<dynamic>? _sub;
  int _listeners = 0;
  bool _hasHardware = false;

  void retain() {
    _listeners++;
    if (_listeners > 1) return;
    _life = AppLifecycleListener(onHide: _stop, onShow: _start);
    _start();
  }

  void release() {
    _listeners = max(0, _listeners - 1);
    if (_listeners > 0) return;
    _life?.dispose();
    _life = null;
    _stop();
  }

  void _start() {
    if (_sub != null || kIsWeb || !(Platform.isIOS || Platform.isAndroid)) return;
    try {
      _sub = _channel.receiveBroadcastStream().listen(
        (event) {
          if (event is List && event.length >= 2) {
            final dx = (event[0] as num).toDouble().clamp(-1.0, 1.0);
            final dy = (event[1] as num).toDouble().clamp(-1.0, 1.0);
            _hasHardware = true;
            // Low-pass smoothing for silky 60Hz Apple-style parallax
            final cur = tilt.value;
            tilt.value = Offset(cur.dx * 0.82 + dx * 0.18, cur.dy * 0.82 + dy * 0.18);
            if (event.length >= 4) force.value = Offset((event[2] as num).toDouble(), (event[3] as num).toDouble());
          }
        },
        onError: (_) {},
      );
    } on MissingPluginException {
      // Desktop / widget tests: no hardware motion sensor.
    } catch (_) {}
  }

  void _stop() {
    _sub?.cancel();
    _sub = null;
    force.value = upright;
    if (!_hasHardware) tilt.value = Offset.zero;
  }

  /// Sets an interactive tilt offset (used in Simulator preview & pointer hover).
  void setInteractive(Offset offset) {
    if (_hasHardware) return;
    tilt.value = Offset(offset.dx.clamp(-1.0, 1.0), offset.dy.clamp(-1.0, 1.0));
  }
}

/// Renders the active Apple-style wallpaper with:
/// - True 3D spatial perspective tilt + depth parallax (CoreMotion / SensorManager)
/// - Adjustable Apple-style Gaussian bokeh blur + luminous out-of-focus bokeh orbs
/// - Adaptive readability scrim so frosted glass UI stays crisp in light & dark mode
class SpatialWallpaper extends StatefulWidget {
  const SpatialWallpaper({
    super.key,
    required this.wallpaperIndex,
    required this.blur,
    required this.spatial,
    this.customBytes,
    this.manualTilt,
    this.fallback,
    this.alignment = Alignment.center,
  });

  final int wallpaperIndex;
  final double blur;
  final bool spatial;
  final Uint8List? customBytes;
  final Offset? manualTilt;
  final Widget? fallback;
  final Alignment alignment;

  @override
  State<SpatialWallpaper> createState() => _SpatialWallpaperState();
}

class _SpatialWallpaperState extends State<SpatialWallpaper> {
  bool _retained = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncRetention();
  }

  @override
  void didUpdateWidget(SpatialWallpaper old) {
    super.didUpdateWidget(old);
    _syncRetention();
  }

  void _syncRetention() {
    final want = widget.spatial && widget.manualTilt == null && !calm(context);
    if (want && !_retained) {
      SpatialTiltHub.instance.retain();
      _retained = true;
    } else if (!want && _retained) {
      SpatialTiltHub.instance.release();
      _retained = false;
    }
  }

  @override
  void dispose() {
    if (_retained) SpatialTiltHub.instance.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    final theme = wallpaperThemes[widget.wallpaperIndex % wallpaperThemes.length];
    final hasImage = widget.customBytes != null || theme.asset != null;
    if (!hasImage) {
      return widget.fallback ?? const SizedBox.expand();
    }

    final isCalm = calm(context);
    final sigma = isCalm ? 0.0 : widget.blur.clamp(0.0, 1.0) * 24.0;
    final rawImage = widget.customBytes != null
        ? Image.memory(widget.customBytes!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, gaplessPlayback: true)
        : WallpaperArt(theme: theme, alignment: widget.alignment);

    final blurred = sigma > 0.4
        ? ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp),
            child: rawImage,
          )
        : rawImage;

    // Text also lies straight on the background, so the lines of a drawing step back a little.
    // A photo keeps its own colors by day and is darkened by night.
    final highContrast = MediaQuery.highContrastOf(context);
    final double baseVeil;
    final double topVeil;
    if (highContrast) {
      baseVeil = 0.64;
      topVeil = 0.72;
    } else if (widget.customBytes == null) {
      baseVeil = 0.34;
      topVeil = 0.5;
    } else {
      baseVeil = ice.dark ? 0.76 : 0.04;
      topVeil = ice.dark ? 0.84 : 0.26;
    }

    Widget buildScene(Offset tilt) {
      final activeTilt = widget.spatial && !isCalm ? tilt : Offset.zero;
      final matrix = Matrix4.identity()
        ..setEntry(3, 2, 0.0011)
        ..rotateY(activeTilt.dx * 0.07)
        ..rotateX(-activeTilt.dy * 0.07);

      return ClipRect(
        child: Stack(fit: StackFit.expand, children: [
          // Depth Layer 1: 3D tilted overscanned wallpaper + bokeh blur
          Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: Transform.translate(
              offset: Offset(activeTilt.dx * 20, activeTilt.dy * 20),
              child: Transform.scale(scale: 1.14, child: blurred),
            ),
          ),
          // Depth Layer 2: Moving specular light sheen + dreamy bokeh orbs
          if (!isCalm && (widget.blur > 0.12 || activeTilt != Offset.zero))
            IgnorePointer(
              child: CustomPaint(
                painter: _SpatialBokehSheen(
                  tilt: activeTilt,
                  bokeh: widget.blur,
                  dark: ice.dark,
                  tint: theme.previewColors.last,
                ),
              ),
            ),
          // Layer 3: Gentle top readability gradient leaving the vibrant photo clear across the screen
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.24, 1.0],
                colors: [
                  ice.bg.withValues(alpha: topVeil),
                  ice.bg.withValues(alpha: baseVeil),
                  ice.bg.withValues(alpha: baseVeil),
                ],
              ),
            ),
          ),
        ]),
      );
    }

    if (widget.manualTilt != null) {
      return RepaintBoundary(child: buildScene(widget.manualTilt!));
    }

    return RepaintBoundary(
      child: ValueListenableBuilder<Offset>(
        valueListenable: SpatialTiltHub.instance.tilt,
        builder: (_, tilt, _) => buildScene(tilt),
      ),
    );
  }
}

class _SpatialBokehSheen extends CustomPainter {
  const _SpatialBokehSheen({required this.tilt, required this.bokeh, required this.dark, required this.tint});
  final Offset tilt;
  final double bokeh;
  final bool dark;
  final Color tint;

  static const _orbs = <(double, double, double, double)>[
    (0.18, 0.22, 0.16, 1.4),
    (0.82, 0.28, 0.20, 1.8),
    (0.26, 0.72, 0.22, 1.6),
    (0.76, 0.78, 0.14, 1.3),
    (0.52, 0.48, 0.18, 1.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Specular glass highlight moving across the scene as the phone tilts
    final sheenCenter = Offset(size.width * (0.5 - tilt.dx * 0.35), size.height * (0.35 - tilt.dy * 0.35));
    final sheenRadius = max(size.width, size.height) * 0.65;
    final sheenColor = dark ? const Color(0xFFFFFFFF) : tint;
    canvas.drawCircle(
      sheenCenter,
      sheenRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          sheenCenter,
          sheenRadius,
          [sheenColor.withValues(alpha: dark ? 0.12 : 0.16), sheenColor.withValues(alpha: 0)],
        ),
    );

    if (bokeh <= 0.12) return;
    final strength = ((bokeh - 0.12) / 0.88).clamp(0.0, 1.0);
    for (final (nx, ny, nr, depth) in _orbs) {
      final center = Offset(
        size.width * nx + tilt.dx * 28 * depth,
        size.height * ny + tilt.dy * 28 * depth,
      );
      final r = size.shortestSide * nr * (0.75 + strength * 0.45);
      final c = dark ? tint : const Color(0xFFFFFFFF);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            r,
            [c.withValues(alpha: 0.22 * strength), c.withValues(alpha: 0.0)],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_SpatialBokehSheen o) => o.tilt != tilt || o.bokeh != bokeh || o.dark != dark || o.tint != tint;
}
