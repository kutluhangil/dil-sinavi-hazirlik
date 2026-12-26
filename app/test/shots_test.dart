@Tags(['shots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:dilsinavihazirlik/logic/questions.dart';
import 'package:dilsinavihazirlik/main.dart';
import 'package:dilsinavihazirlik/screens/question.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';
import 'store_frame.dart';

/// Writes pictures of every screen to SHOTS_DIR. Skipped unless that is set.
final dir = Platform.environment['SHOTS_DIR'];

/// SHOTS_SERVER=1 also draws the parts that wait for the server: league, account and Premium.
final server = Platform.environment['SHOTS_SERVER'] != null;

/// SHOTS_STORE=1 draws only the pictures for the store pages, in the sizes the stores ask for (store/ekran-al.sh).
final store = Platform.environment['SHOTS_STORE'] != null;

typedef Device = ({String name, Size size, double ratio, TargetPlatform platform, bool dark, EdgeInsets pad, Size? framed, double corner});

Device _device(String name, Size size, TargetPlatform platform, EdgeInsets pad, {bool dark = false, double ratio = 2, Size? framed, double corner = 0}) =>
    (name: name, size: size, ratio: ratio, platform: platform, dark: dark, pad: pad, framed: framed, corner: corner);

final devices = store
    ? [
        _device('appstore-iphone', const Size(402, 874), TargetPlatform.iOS, const EdgeInsets.fromLTRB(0, 62, 0, 34), ratio: 3, framed: const Size(1206, 2622), corner: 0.13),
        _device('appstore-ipad', const Size(1376, 1032), TargetPlatform.iOS, const EdgeInsets.fromLTRB(0, 24, 0, 20), framed: const Size(2752, 2064), corner: 0.03),
        _device('appstore-duo-dis', const Size(466, 678), TargetPlatform.iOS, const EdgeInsets.fromLTRB(0, 24, 0, 20), ratio: 3),
        _device('appstore-duo-ic', const Size(669, 951), TargetPlatform.iOS, const EdgeInsets.fromLTRB(0, 24, 0, 20), ratio: 3),
        _device('play-telefon', const Size(412, 892), TargetPlatform.android, const EdgeInsets.fromLTRB(0, 32, 0, 24), ratio: 3, framed: const Size(1080, 1920), corner: 0.09),
        _device('play-katlanir-kare', const Size(840, 840), TargetPlatform.android, const EdgeInsets.fromLTRB(0, 24, 0, 24)),
        _device('play-katlanir-4x3', const Size(960, 720), TargetPlatform.android, const EdgeInsets.fromLTRB(0, 24, 0, 24)),
        _device('play-katlanir-dis', const Size(480, 768), TargetPlatform.android, const EdgeInsets.fromLTRB(0, 32, 0, 24), ratio: 3),
        _device('play-tablet', const Size(1280, 720), TargetPlatform.android, const EdgeInsets.fromLTRB(0, 24, 0, 24)),
      ]
    : [
        _device('ios', const Size(393, 852), TargetPlatform.iOS, const EdgeInsets.fromLTRB(0, 59, 0, 34)),
        _device('ios-dark', const Size(393, 852), TargetPlatform.iOS, const EdgeInsets.fromLTRB(0, 59, 0, 34), dark: true),
        _device('android', const Size(412, 915), TargetPlatform.android, const EdgeInsets.fromLTRB(0, 40, 0, 24)),
        _device('yatay', const Size(874, 402), TargetPlatform.iOS, const EdgeInsets.fromLTRB(62, 0, 62, 21)),
        _device('duo', const Size(890, 626), TargetPlatform.iOS, const EdgeInsets.fromLTRB(0, 24, 0, 20)),
        _device('fold', const Size(984, 1092), TargetPlatform.android, const EdgeInsets.fromLTRB(0, 32, 0, 24), dark: true),
      ];

Future<void> loadFonts() async {
  Future<void> font(String family, String path) async =>
      (FontLoader(family)..addFont(File(path).readAsBytes().then((b) => ByteData.sublistView(b)))).load();
  for (final family in const ['SF', '.SF Pro Text', 'CupertinoSystemText', 'CupertinoSystemDisplay']) {
    await font(family, Platform.environment['SHOTS_FONT'] ?? '/System/Library/Fonts/SFNS.ttf');
  }
  final roboto = FontLoader('Roboto');
  final bundled = '${File(Platform.resolvedExecutable).parent.path.split('/artifacts/').first}/artifacts/material_fonts';
  for (final weight in const ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(File('$bundled/Roboto-$weight.ttf').readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await roboto.load();
  final home = Platform.environment['HOME'], cache = '$home/.pub-cache/hosted/pub.dev';
  final icons = Directory(cache).listSync().whereType<Directory>().firstWhere((d) => d.path.contains('cupertino_icons-'));
  await font('packages/cupertino_icons/CupertinoIcons', '${icons.path}/assets/CupertinoIcons.ttf');
  await font('InstrumentSerif', 'assets/fonts/InstrumentSerif-Regular.ttf');
  await font('MaterialIcons', 'build/unit_test_assets/fonts/MaterialIcons-Regular.otf');
}

void main() {
  final key = GlobalKey();
  late Device device;
  Future<void> shot(WidgetTester t, String name) async {
    final screen = name.replaceFirst('${device.name}-', '');
    if (store && !storeScreens[device.name]!.contains(screen)) return;
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pump();
    await t.runAsync(() async {
      var img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: device.ratio);
      if (device.framed case final size?) {
        img = storeFrame(img, size, screen, device.platform == TargetPlatform.android ? 'Roboto' : 'SF', corner: device.corner);
      }
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f.first);
    await t.tap(f.first);
    await settle(t);
  }

  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await settle(t);
  }

  for (final d in devices) {
    final (:name, :size, :ratio, :platform, :dark, :pad, framed: _, corner: _) = d;
    final font = platform == TargetPlatform.android ? 'Roboto' : 'SF'; // Roboto lacks phonetic letters; Android too takes them from another font.
    testWidgets('pictures: $name', skip: dir == null, (t) async {
      device = d;
      debugDefaultTargetPlatformOverride = platform;
      debugDisableShadows = false;
      try {
        await t.runAsync(loadFonts);
        t.view.physicalSize = size * ratio;
        t.view.devicePixelRatio = ratio;
        t.view.padding = t.view.viewPadding = FakeViewPadding(left: pad.left * ratio, top: pad.top * ratio, right: pad.right * ratio, bottom: pad.bottom * ratio);
        t.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
        final f = server ? Fixture(shop: FakeShop(available: true), cloud: FakeCloud()) : Fixture(cloud: FakeCloud(available: false));
        f.store.setGoal(30);
        f.shop.premium = server;
        await t.pumpWidget(RepaintBoundary(key: key, child: App(store: f.store, fontFamily: font, fontFallback: const ['SF'])));
        await t.runAsync(() => precacheImage(const AssetImage('assets/intro/books_stack.png'), key.currentContext!));
        await t.pump(const Duration(milliseconds: 900));
        await shot(t, '$name-00-dokulme');
        await settle(t);
        await settle(t); // The words come to rest.
        await shot(t, '$name-00-acilis');
        await tap(t, find.text('Başla'));
        if (server) {
          await shot(t, '$name-00b-giris');
          await tap(t, find.text('Google ile Giriş Yap'));
        }
        await shot(t, '$name-01-basla');
        await tap(t, find.text('Devam Et'));
        await shot(t, '$name-02-hedef');
        await tap(t, find.text('Uygulamayı Keşfet'));
        await shot(t, '$name-02b-tur');
        await t.pumpWidget(const SizedBox());

        // Two weeks of study.
        for (var d = 0; d < 12; d++) {
          f.time = DateTime(2026, 11, 2 + d, 19);
          if (d != 5) f.study(d == 9 ? 34 : 30, missEvery: 5);
        }
        f.time = DateTime(2026, 11, 14, 19);
        f.store
          ..setExamDate(DateTime(2027, 3, 7))
          ..setProfile('Deniz', 0)
          ..finishOnboarding();
        f.study(18, missEvery: 7);
        f.cloud.table = [
          for (final (i, r) in const [('Hızlı Martı 47', 2840), ('Sakin Vaşak 12', 2615), ('Neşeli Yunus 83', 2380), ('Cesur Kartal 20', 2110), ('Bilge Turna 64', 1985), ('Parlak Tilki 31', 1720), ('Usta Kunduz 78', 1540)].indexed)
            (place: i + 1, nickname: r.$1, xp: r.$2, isMe: i == 3, tier: 2)
        ];
        await t.pumpWidget(RepaintBoundary(key: key, child: App(store: f.store, fontFamily: font, fontFallback: const ['SF'])));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600))); // Pictures finish loading.
        await settle(t);
        await shot(t, '$name-03-bugun');
        if (name == 'ios') {
          // The middle of a move, frame by frame.
          await t.tap(find.bySemanticsLabel('Özet'));
          await t.pump();
          for (var i = 1; i <= 4; i++) {
            await t.pump(const Duration(milliseconds: 75));
            await shot(t, 'gecis-$i');
          }
          await settle(t);
          await tap(t, find.bySemanticsLabel('Bugün'));
        }
        for (final (n, tab) in const [('04-ozet', 'Özet'), ('05-lig', 'Lig'), ('06-profil', 'Profil')]) {
          if (tab == 'Lig' && !server) continue;
          await tap(t, find.bySemanticsLabel(tab));
          if (tab == 'Profil') await settle(t); // The words come to rest.
          await shot(t, '$name-$n');
        }
        await tap(t, find.text('Kelimelerim'));
        await shot(t, '$name-07-kelimeler');
        await tap(t, find.text((f.store.order.map((id) => f.store.book.words[id]!.lemma).toList()..sort()).first));
        await shot(t, '$name-08-kelime');
        await back(t);
        await back(t);
        await tap(t, find.text(server ? 'Hesap' : 'Verilerim'));
        await shot(t, '$name-09-hesap');
        await tap(t, find.text(server ? 'Hesabımı sil' : 'Verilerimi sil'));
        await shot(t, '$name-10-sil');
        await tap(t, find.text('Vazgeç'));
        await back(t);
        if (server) {
          await tap(t, find.text('Ayarlar'));
          await shot(t, '$name-09b-ayarlar');
          await back(t);
          f.shop.grant(false);
          await settle(t);
          await tap(t, find.text('Premium'));
          await shot(t, '$name-11-premium');
          await back(t);
        }
        await tap(t, find.text('Sınavım'));
        await shot(t, '$name-12-sinav');
        await back(t);
        if (server) f.shop.grant(true);
        await settle(t);

        await tap(t, find.text('Deniz'));
        await shot(t, '$name-18-duzenle');
        await tap(t, find.text('Kaydet'));
        await tap(t, find.text('Başarımlar'));
        await shot(t, '$name-22-basarimlar');
        await tap(t, find.text('Başarım animasyonunu dene'));
        await shot(t, '$name-23-basarim-kutlama');
        await tap(t, find.text('BAŞARIM AÇILDI'));
        await back(t);
        await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -700));
        await settle(t);
        await tap(t, find.text('Ayarlar'));
        await tap(t, find.text('Arka Plan & Tema'));
        await shot(t, '$name-24-arkaplan');
        await back(t);
        await back(t);
        await tap(t, find.bySemanticsLabel('Bugün'));
        await tap(t, find.text('Sınav soruları'));
        Question q() => t.widget<OptionList>(find.byType(OptionList)).question;
        for (var i = 0; i < 10; i++) {
          if (i == 0) await shot(t, '$name-19-bosluk');
          await tap(t, find.text(q().options[(q().right + (i == 1 ? 1 : 0)) % 3]).last);
          if (i < 2) await shot(t, '$name-20-yanit-$i');
          await tap(t, find.text('Devam Et'));
        }
        await shot(t, '$name-21-prova');
        await tap(t, find.text('Bitti'));

        await tap(t, find.bySemanticsLabel('Kartlar'));
        await shot(t, '$name-13-kart');
        await tap(t, find.text('Anlamını Göster'));
        await shot(t, '$name-14-arka');
        final card = t.getCenter(find.text(f.store.book.words[f.store.queue().first]!.en));
        final g = await t.startGesture(card);
        await g.moveBy(const Offset(40, 0));
        await g.moveBy(const Offset(70, 6));
        await t.pump(const Duration(milliseconds: 50));
        await shot(t, '$name-15-kaydir');
        await g.moveBy(const Offset(-110, -6));
        await t.pump(const Duration(milliseconds: 500));
        await g.up();
        await settle(t);
        while (find.byType(OptionList).evaluate().isEmpty) {
          if (find.text('Anlamını Göster').evaluate().isNotEmpty) await tap(t, find.text('Anlamını Göster'));
          await tap(t, find.text('Biliyorum'));
        }
        await shot(t, '$name-16-kontrol');
        await tap(t, find.text(q().options[q().right]).last);
        while (find.text('Bitti').evaluate().isEmpty) {
          await tap(t, find.text('Anlamını Göster'));
          await tap(t, find.text('Bilmiyorum'));
        }
        if (name == 'ios' || name == 'ios-dark') await shot(t, '$name-17-kutlama');
        await settle(t);
        await shot(t, '$name-17-bitti');
        await t.pump(const Duration(seconds: 6));
      } finally {
        debugDefaultTargetPlatformOverride = null;
        debugDisableShadows = true;
        t.view.reset();
        t.platformDispatcher.clearAllTestValues();
      }
    });
  }
}
