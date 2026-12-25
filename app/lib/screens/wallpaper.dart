import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoSlider;
import 'package:flutter/widgets.dart';

import '../logic/store.dart';
import '../services/services.dart';
import '../ui/backdrop.dart';
import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';
import 'profile.dart' show SwitchRow;
import 'words.dart' show note;

/// Apple-style Wallpaper & Spatial Depth studio page inside Settings.
/// Lets users switch between the drawn wallpapers (+ Classic Ice + custom photo), light or dark,
/// adjust Gaussian Bokeh blur live, and test/toggle 3D spatial tilt parallax.
class WallpaperPage extends StatefulWidget {
  const WallpaperPage({super.key});
  @override
  State<WallpaperPage> createState() => _WallpaperPageState();
}

class _WallpaperPageState extends State<WallpaperPage> {
  Offset _previewTilt = Offset.zero;
  bool _dragging = false;

  Future<void> _pickCustom() async {
    try {
      final bytes = await Scope.read(context).files.pickImage();
      if (bytes != null && mounted) {
        Scope.read(context).setCustomWallpaper(bytes);
      }
    } on AppError catch (e) {
      if (mounted) await note(context, L.error(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), en = L.en(context);
    final blurPct = (s.wallpaperBlur * 100).round();

    return SubPage(
      title: L.t(context, 'Arka Plan & Tema', 'Wallpaper & Theme'),
      children: [
        // Interactive 3D Spatial Live Preview Card
        Frost(
          radius: 30,
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
            GestureDetector(
              onPanStart: (_) => setState(() => _dragging = true),
              onPanUpdate: (d) {
                final next = Offset(
                  (_previewTilt.dx + d.delta.dx / 110).clamp(-1.0, 1.0),
                  (_previewTilt.dy + d.delta.dy / 110).clamp(-1.0, 1.0),
                );
                setState(() => _previewTilt = next);
                SpatialTiltHub.instance.setInteractive(next);
              },
              onPanEnd: (_) {
                setState(() {
                  _dragging = false;
                  _previewTilt = Offset.zero;
                });
                SpatialTiltHub.instance.setInteractive(Offset.zero);
              },
              onPanCancel: () {
                setState(() {
                  _dragging = false;
                  _previewTilt = Offset.zero;
                });
                SpatialTiltHub.instance.setInteractive(Offset.zero);
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 224,
                  child: Stack(fit: StackFit.expand, children: [
                    SpatialWallpaper(
                      wallpaperIndex: s.wallpaperIndex,
                      blur: s.wallpaperBlur,
                      spatial: s.spatialMotion,
                      customBytes: s.wallpaperBytes,
                      manualTilt: _dragging ? _previewTilt : null,
                      fallback: ColoredBox(color: ice.bg, child: const ClassicIceBackground()),
                    ),
                    // Floating mini frosted card preview (shifts gently opposite tilt for true 3D depth!)
                    Center(
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: _dragging ? 0 : 280),
                        curve: Curves.easeOutCubic,
                        transform: Matrix4.identity()
                          ..translateByDouble(-_previewTilt.dx * 10, -_previewTilt.dy * 10, 0, 1),
                        child: Frost(
                          radius: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          child: Column(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
                            Text(
                              s.wallpaperBytes != null
                                  ? L.t(context, 'Özel Fotoğraf', 'Custom Photo')
                                  : wallpaperThemes[s.wallpaperIndex % wallpaperThemes.length].name(en),
                              style: T.headline.on(ice.ink),
                            ),
                            Text(
                              L.t(
                                context,
                                '${blurPct == 0 ? 'Orijinal' : 'Bokeh %$blurPct'} · ${s.spatialMotion ? '3D Açık' : '3D Kapalı'}',
                                '${blurPct == 0 ? 'Original' : 'Bokeh $blurPct%'} · ${s.spatialMotion ? '3D On' : '3D Off'}',
                              ),
                              style: T.note.on(ice.ink2),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    // Hint pill at bottom of preview
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0x990B1524),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, spacing: 5, children: [
                            const Icon(CupertinoIcons.cube, size: 13, color: Color(0xFFFFFFFF)),
                            Flexible(
                              child: Text(
                                L.t(context, '3D için sürükle veya telefonu eğ', 'Drag or tilt phone for 3D'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFFFFFFF)),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
            // Apple-style Original vs Bokeh Buğulu mode switcher + fine blur slider
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
              Row(spacing: 8, children: [
                for (final (label, icon, isBokeh) in [
                  (L.t(context, 'Orijinal', 'Original'), CupertinoIcons.photo_fill, false),
                  (L.t(context, 'Bokeh Buğulu', 'Bokeh Blur'), CupertinoIcons.drop_fill, true),
                ])
                  Expanded(
                    child: Tap(
                      onTap: () {
                        buzz(s);
                        s.setWallpaperBlur(isBokeh ? (s.wallpaperBlur < 0.2 ? 0.55 : s.wallpaperBlur) : 0.0);
                      },
                      selected: isBokeh ? s.wallpaperBlur > 0.02 : s.wallpaperBlur <= 0.02,
                      radius: 18,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 46),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: (isBokeh ? s.wallpaperBlur > 0.02 : s.wallpaperBlur <= 0.02) ? Ice.button : ice.fill,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 6, children: [
                          Icon(icon, size: 15, color: (isBokeh ? s.wallpaperBlur > 0.02 : s.wallpaperBlur <= 0.02) ? const Color(0xFFFFFFFF) : ice.ink),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.sub.bold.on((isBokeh ? s.wallpaperBlur > 0.02 : s.wallpaperBlur <= 0.02) ? const Color(0xFFFFFFFF) : ice.ink),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(children: [
                  Expanded(child: Text(L.t(context, 'Bokeh yoğunluğu', 'Bokeh intensity'), style: T.sub.bold.on(ice.ink2))),
                  Text('%$blurPct', style: T.sub.bold.on(ice.tint)),
                ]),
              ),
              CupertinoSlider(
                value: s.wallpaperBlur,
                activeColor: Ice.button,
                onChanged: (v) => s.setWallpaperBlur(v),
              ),
              _Choices(
                options: [
                  (L.t(context, 'Net', 'Sharp'), 0.0),
                  (L.t(context, 'Hafif', 'Soft'), 0.25),
                  (L.t(context, 'Orta', 'Medium'), 0.55),
                  (L.t(context, 'Bokeh', 'Bokeh'), 0.90),
                ],
                selected: (v) => (s.wallpaperBlur - v).abs() < 0.08,
                onSelect: s.setWallpaperBlur,
              ),
            ]),
          ]),
        ),
        // 3D Spatial Motion switch + custom photo picker
        Frost(
          child: Column(children: [
            SwitchRow(
              title: L.t(context, '3D Uzamsal Hareket', '3D Spatial Depth'),
              subtitle: L.t(context, 'Telefonu elinde eğdikçe arka plan derinlikle hareket eder.', 'Background shifts in 3D perspective as you tilt your phone.'),
              value: s.spatialMotion,
              onChanged: s.setSpatialMotion,
            ),
            ListRow(
              leading: const IconTile(CupertinoIcons.photo_on_rectangle, Color(0xFF4A5BC0)),
              title: L.t(context, 'Galeriden arka plan seç', 'Choose photo from device'),
              subtitle: s.wallpaperBytes != null ? L.t(context, 'Özel fotoğraf aktif', 'Custom photo active') : null,
              last: true,
              onTap: _pickCustom,
            ),
          ]),
        ),
        // The drawings follow this choice: ivory paper in light, charcoal in dark.
        Frost(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
            Text(L.t(context, 'Görünüm', 'Appearance'), style: T.headline.on(ice.ink)),
            Text(
              L.t(context, 'Açık seçersen arka planlar kemik rengi, koyu seçersen kömür rengi olur.', 'Light turns the backgrounds ivory, dark turns them charcoal.'),
              style: T.note.on(ice.ink2),
            ),
            _Choices(
              options: [
                (L.t(context, 'Telefon gibi', 'Like phone'), Look.auto),
                (L.t(context, 'Açık', 'Light'), Look.light),
                (L.t(context, 'Koyu', 'Dark'), Look.dark),
              ],
              selected: (v) => s.look == v,
              onSelect: s.setLook,
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(L.t(context, 'Temalar (${wallpaperThemes.length})', 'Themes (${wallpaperThemes.length})'), style: T.headline.on(ice.ink)),
        ),
        LayoutBuilder(builder: (_, box) {
          final cols = box.maxWidth >= 520 ? 3 : 2;
          final rows = <Widget>[];
          for (var i = 0; i < wallpaperThemes.length; i += cols) {
            rows.add(
              Row(
                spacing: 12,
                children: [
                  for (var j = 0; j < cols; j++)
                    Expanded(
                      child: i + j < wallpaperThemes.length
                          ? _ThemeCard(
                              index: i + j,
                              theme: wallpaperThemes[i + j],
                              selected: s.wallpaperBytes == null && s.wallpaperIndex == i + j,
                              en: en,
                              onTap: () {
                                buzz(s);
                                s.setWallpaper(i + j);
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            );
          }
          return Column(spacing: 12, children: rows);
        }),
      ],
    );
  }
}

/// Equal buttons in a row, one of them chosen.
class _Choices<V> extends StatelessWidget {
  const _Choices({required this.options, required this.selected, required this.onSelect});
  final List<(String, V)> options;
  final bool Function(V) selected;
  final ValueChanged<V> onSelect;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return Row(spacing: 8, children: [
      for (final (label, value) in options)
        Expanded(
          child: Tap(
            onTap: () {
              buzz(Scope.read(context));
              onSelect(value);
            },
            selected: selected(value),
            radius: 14,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(color: selected(value) ? Ice.button : ice.fill, borderRadius: BorderRadius.circular(14)),
              child: Text(label, textAlign: TextAlign.center, style: T.note.bold.on(selected(value) ? const Color(0xFFFFFFFF) : ice.ink)),
            ),
          ),
        ),
    ]);
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({required this.index, required this.theme, required this.selected, required this.en, required this.onTap});
  final int index;
  final WallpaperTheme theme;
  final bool selected, en;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ice = Ice.of(context);
    return Tap(
      onTap: onTap,
      selected: selected,
      label: theme.name(en),
      radius: 22,
      child: Container(
        height: 164,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? Ice.button : ice.edge, width: selected ? 3 : 1),
          boxShadow: const [BoxShadow(color: Color(0x1F0B1524), blurRadius: 12, offset: Offset(0, 5))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(fit: StackFit.expand, children: [
            if (theme.asset != null)
              WallpaperArt(theme: theme, width: 540)
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: theme.previewColors),
                ),
              ),
            // Soft bottom label scrim
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x000B1524), Color(0xB80B1524)],
                  ),
                ),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      theme.name(en),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFFFFFFFF)),
                    ),
                  ),
                  if (selected) const Icon(CupertinoIcons.checkmark_circle_fill, size: 18, color: Color(0xFF60B5FF)),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
