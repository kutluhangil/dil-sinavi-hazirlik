import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'theme.dart';

/// Curated Apple-style atmospheric wallpaper themes.
/// Index 0 is the original procedural Ice facets; 1..10 are high-res 9:16 themes.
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
    id: 'library_etching',
    nameTr: 'Kütüphane Gravürü',
    nameEn: 'Library Etching',
    asset: 'assets/wallpapers/wp_01_kutuphane_gravur.jpg',
    previewColors: [Color(0xFFF9F9F7), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'night_observatory',
    nameTr: 'Gece Gözlemevi',
    nameEn: 'Night Observatory',
    asset: 'assets/wallpapers/wp_02_gece_gozlemevi.jpg',
    previewColors: [Color(0xFF1F1E1D), Color(0xFFD97757)],
    darkArt: true,
  ),
  WallpaperTheme(
    id: 'botanical_folio',
    nameTr: 'Botanik Defter',
    nameEn: 'Botanical Folio',
    asset: 'assets/wallpapers/wp_03_botanik_defter.jpg',
    previewColors: [Color(0xFFF9F8F3), Color(0xFF8E9A84)],
  ),
  WallpaperTheme(
    id: 'explorer_compass',
    nameTr: 'Kâşif Pusulası',
    nameEn: 'Explorer Compass',
    asset: 'assets/wallpapers/wp_04_kasif_pusulasi.jpg',
    previewColors: [Color(0xFFF8F6F0), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'terracotta_arches',
    nameTr: 'Akdeniz Kemerleri',
    nameEn: 'Terracotta Arches',
    asset: 'assets/wallpapers/wp_05_akdeniz_kemerleri.jpg',
    previewColors: [Color(0xFFF8F5EF), Color(0xFFEBC9B7)],
  ),
  WallpaperTheme(
    id: 'paper_swallows',
    nameTr: 'Kâğıt Kuşlar',
    nameEn: 'Paper Swallows',
    asset: 'assets/wallpapers/wp_06_kagit_kuslar.jpg',
    previewColors: [Color(0xFFF9F8F5), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'midnight_study',
    nameTr: 'Gece Okuması',
    nameEn: 'Midnight Study',
    asset: 'assets/wallpapers/wp_07_gece_okumasi.jpg',
    previewColors: [Color(0xFF1B1A19), Color(0xFFD97757)],
    darkArt: true,
  ),
  WallpaperTheme(
    id: 'horology_sketch',
    nameTr: 'Zaman Atölyesi',
    nameEn: 'Horology Sketch',
    asset: 'assets/wallpapers/wp_08_zaman_atolyesi.jpg',
    previewColors: [Color(0xFFF6F2E8), Color(0xFFD97757)],
  ),
  WallpaperTheme(
    id: 'indigo_waves',
    nameTr: 'Mürekkep Dalgalar',
    nameEn: 'Indigo Ink Waves',
    asset: 'assets/wallpapers/wp_09_murekkep_dalgalar.jpg',
    previewColors: [Color(0xFF171E2B), Color(0xFFD97757)],
    darkArt: true,
  ),
  WallpaperTheme(
    id: 'celestial_atlas',
    nameTr: 'Yıldız Atlası',
    nameEn: 'Celestial Atlas',
    asset: 'assets/wallpapers/wp_10_yildiz_atlasi.jpg',
    previewColors: [Color(0xFF1E1B1A), Color(0xFFC79B82)],
    darkArt: true,
  ),
];

/// Shared native tilt hub backed by iOS CoreMotion / Android SensorManager
/// (`EventChannel('app.dilsinavihazirlik/motion')`). Also supports interactive
/// manual tilt (for Simulator previews & pointer devices).
class SpatialTiltHub {
  SpatialTiltHub._();
  static final instance = SpatialTiltHub._();

  static const _channel = EventChannel('app.dilsinavihazirlik/motion');
  final tilt = ValueNotifier<Offset>(Offset.zero);
  StreamSubscription<dynamic>? _sub;
  int _listeners = 0;
  bool _hasHardware = false;

  void retain() {
    _listeners++;
    if (_listeners == 1) _start();
  }

  void release() {
    _listeners = max(0, _listeners - 1);
    if (_listeners == 0) _stop();
  }

  void _start() {
    if (kIsWeb || !(Platform.isIOS || Platform.isAndroid)) return;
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
  });

  final int wallpaperIndex;
  final double blur;
  final bool spatial;
  final Uint8List? customBytes;
  final Offset? manualTilt;
  final Widget? fallback;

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
        : Image.asset(theme.asset!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, gaplessPlayback: true);

    final blurred = sigma > 0.4
        ? ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp),
            child: rawImage,
          )
        : rawImage;

    // Keep the real iPhone wallpaper crisp & vivid; only add a light top header mist where needed.
    final highContrast = MediaQuery.highContrastOf(context);
    final double baseVeil;
    final double topVeil;
    if (highContrast) {
      baseVeil = 0.64;
      topVeil = 0.72;
    } else if (ice.dark) {
      baseVeil = theme.darkArt ? 0.14 : 0.36;
      topVeil = theme.darkArt ? 0.24 : 0.50;
    } else {
      baseVeil = theme.darkArt ? 0.16 : 0.04;
      topVeil = theme.darkArt ? 0.56 : 0.26;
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
          // Depth Layer 2: Moving Apple Spatial specular light sheen + dreamy bokeh orbs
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
