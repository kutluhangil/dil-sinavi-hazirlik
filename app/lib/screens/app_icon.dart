import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../ui/l10n.dart';
import '../ui/parts.dart';
import '../ui/theme.dart';

class AppIconChoice {
  const AppIconChoice({
    required this.id,
    required this.badge,
    required this.asset,
    required this.nameTr,
    required this.nameEn,
    required this.tagTr,
    required this.tagEn,
    required this.accent,
  });

  final String id;
  final String badge;
  final String asset;
  final String nameTr;
  final String nameEn;
  final String tagTr;
  final String tagEn;
  final Color accent;

  String name(bool en) => en ? nameEn : nameTr;
  String tag(bool en) => en ? tagEn : tagTr;
}

const appIconChoices = <AppIconChoice>[
  AppIconChoice(
    id: 'v1',
    badge: 'V1',
    asset: 'assets/icons/icon_v1.png',
    nameTr: 'Güneş Turuncusu',
    nameEn: 'Sun Tangerine',
    tagTr: 'Varsayılan · Stüdyo 3D',
    tagEn: 'Default · Studio 3D',
    accent: Color(0xFFFF941A),
  ),
  AppIconChoice(
    id: 'v2',
    badge: 'V2',
    asset: 'assets/icons/icon_v2.png',
    nameTr: 'Gözlüklü Bilge',
    nameEn: 'Wise Glasses',
    tagTr: 'Akademik · YDS Ruhu',
    tagEn: 'Academic · Scholar',
    accent: Color(0xFFD96B27),
  ),
  AppIconChoice(
    id: 'v3',
    badge: 'V3',
    asset: 'assets/icons/icon_v3.png',
    nameTr: 'Gökyüzü Mavisi',
    nameEn: 'Sky Blue',
    tagTr: 'Parlak · Canlı',
    tagEn: 'Bright · Playful',
    accent: Color(0xFF2B9BFF),
  ),
  AppIconChoice(
    id: 'v4',
    badge: 'V4',
    asset: 'assets/icons/icon_v4.png',
    nameTr: 'Kil & Fildişi',
    nameEn: 'Clay & Ivory',
    tagTr: 'Editoryal · Zamansız',
    tagEn: 'Editorial · Timeless',
    accent: Color(0xFFD97757),
  ),
  AppIconChoice(
    id: 'v5',
    badge: 'V5',
    asset: 'assets/icons/icon_v5.png',
    nameTr: 'Kep Takan Kitap',
    nameEn: 'Grad Cap Buddy',
    tagTr: 'Sınav & Mezuniyet',
    tagEn: 'Exam & Graduation',
    accent: Color(0xFFEB7312),
  ),
  AppIconChoice(
    id: 'v6',
    badge: 'V6',
    asset: 'assets/icons/icon_v6.png',
    nameTr: 'Açık Kanatlı',
    nameEn: 'Open Wings',
    tagTr: 'Akıcı · Dinamik',
    tagEn: 'Fluid · Dynamic',
    accent: Color(0xFFE56013),
  ),
  AppIconChoice(
    id: 'v7',
    badge: 'V7',
    asset: 'assets/icons/icon_v7.png',
    nameTr: 'Zümrüt Yeşili',
    nameEn: 'Emerald Mint',
    tagTr: 'Taze · Ferah',
    tagEn: 'Fresh · Crisp',
    accent: Color(0xFF10B981),
  ),
  AppIconChoice(
    id: 'v8',
    badge: 'V8',
    asset: 'assets/icons/icon_v8.png',
    nameTr: 'Gece Kömürü',
    nameEn: 'Midnight Gold',
    tagTr: 'Koyu Tema · Lüks',
    tagEn: 'Dark Mode · Premium',
    accent: Color(0xFFF59E26),
  ),
  AppIconChoice(
    id: 'v9',
    badge: 'V9',
    asset: 'assets/icons/icon_v9.png',
    nameTr: '3/4 İzometrik',
    nameEn: '3/4 Isometric',
    tagTr: '3D Derinlik · Yıldız',
    tagEn: '3D Depth · Star',
    accent: Color(0xFFEE5E24),
  ),
  AppIconChoice(
    id: 'v10',
    badge: 'V10',
    asset: 'assets/icons/icon_v10.png',
    nameTr: 'Lavanta & Mercan',
    nameEn: 'Lavender & Coral',
    tagTr: 'Modern Pastel',
    tagEn: 'Modern Pastel',
    accent: Color(0xFF7B61FF),
  ),
];

AppIconChoice appIconById(String id) =>
    appIconChoices.firstWhere((c) => c.id == id, orElse: () => appIconChoices.first);

class AppIconPage extends StatefulWidget {
  const AppIconPage({super.key});

  @override
  State<AppIconPage> createState() => _AppIconPageState();
}

class _AppIconPageState extends State<AppIconPage> {
  String? _status;
  bool _busy = false;

  Future<void> _select(AppIconChoice choice) async {
    if (_busy) return;
    final s = Scope.of(context);
    final en = L.en(context);
    buzz(s);
    setState(() {
      _busy = true;
      _status = null;
    });
    final switched = await s.setAppIcon(choice.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = switched
          ? (en
              ? '${choice.nameEn} is now active on your Home Screen.'
              : '${choice.nameTr} ana ekran ikonu olarak ayarlandı.')
          : (en
              ? '${choice.nameEn} saved. Native icon switch runs on iOS/Android devices.'
              : '${choice.nameTr} kaydedildi. İkon değişimi gerçek iOS ve Android cihazlarda uygulanır.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Scope.of(context), ice = Ice.of(context), en = L.en(context);
    final active = appIconById(s.appIcon);

    return SubPage(
      title: L.t(context, 'Uygulama İkonu', 'App Icon'),
      children: [
        // Live studio preview card
        Frost(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Row(
                spacing: 18,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _SquircleIcon(asset: active.asset, size: 96, radius: 22, shadowColor: active.accent),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: active.accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${active.badge} · ${L.t(context, 'Aktif İkon', 'Active Icon')}',
                            style: T.note.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: ice.dark ? const Color(0xFFFFFFFF) : active.accent),
                          ),
                        ),
                        Text(active.name(en), style: T.title.on(ice.ink)),
                        Text(active.tag(en), style: T.note.on(ice.ink2)),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: ice.ink.withValues(alpha: ice.dark ? 0.08 : 0.045),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  spacing: 14,
                  children: [
                    Column(
                      spacing: 4,
                      children: [
                        _SquircleIcon(asset: active.asset, size: 52, radius: 13, shadowColor: active.accent, lightShadow: true),
                        Text(L.t(context, 'Dil Sınavı', 'Exam Vocab'), style: T.note.copyWith(fontSize: 11, fontWeight: FontWeight.w600).on(ice.ink2)),
                      ],
                    ),
                    Expanded(
                      child: Text(
                        L.t(
                          context,
                          'Ana ekranda böyle görünür. 10 Stüdyo 3D varyasyondan dilediğini seçebilirsin.',
                          'Home Screen preview. Pick any of the 10 Studio 3D variations anytime.',
                        ),
                        style: T.note.on(ice.ink2),
                      ),
                    ),
                  ],
                ),
              ),
              if (_status != null)
                Row(
                  spacing: 8,
                  children: [
                    const Icon(CupertinoIcons.checkmark_circle_fill, size: 17, color: Color(0xFF1F8F5A)),
                    Expanded(child: Text(_status!, style: T.note.copyWith(fontSize: 13, fontWeight: FontWeight.w600).on(ice.ink))),
                  ],
                ),
            ],
          ),
        ),

        // 2-column grid of all 10 Studio 3D icons
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            L.t(context, '10 Stüdyo 3D İkon', '10 Studio 3D Icons'),
            style: T.headline.on(ice.ink),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: appIconChoices.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.94,
          ),
          itemBuilder: (context, i) {
            final item = appIconChoices[i];
            final selected = item.id == active.id;
            return Tap(
              onTap: () => _select(item),
              selected: selected,
              radius: 24,
              child: Frost(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                child: Container(
                  decoration: selected
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Ice.button, width: 2),
                        )
                      : null,
                  padding: selected ? const EdgeInsets.all(6) : EdgeInsets.zero,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 10,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _SquircleIcon(asset: item.asset, size: 74, radius: 18, shadowColor: item.accent, lightShadow: true),
                          Positioned(
                            top: -4,
                            left: -6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF171717),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(item.badge, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFFFFFFF))),
                            ),
                          ),
                          if (selected)
                            Positioned(
                              right: -5,
                              bottom: -5,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(color: Ice.button, shape: BoxShape.circle),
                                child: const Icon(CupertinoIcons.checkmark, size: 14, color: Color(0xFFFFFFFF)),
                              ),
                            ),
                        ],
                      ),
                      Column(
                        spacing: 2,
                        children: [
                          Text(
                            item.name(en),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: T.body.copyWith(fontWeight: FontWeight.w700, fontSize: 14.5).on(ice.ink),
                          ),
                          Text(
                            item.tag(en),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: T.note.copyWith(fontSize: 11.5).on(ice.ink2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SquircleIcon extends StatelessWidget {
  const _SquircleIcon({
    required this.asset,
    required this.size,
    required this.radius,
    required this.shadowColor,
    this.lightShadow = false,
  });

  final String asset;
  final double size;
  final double radius;
  final Color shadowColor;
  final bool lightShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: lightShadow ? 0.18 : 0.28),
            blurRadius: lightShadow ? 12 : 22,
            offset: Offset(0, lightShadow ? 5 : 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
