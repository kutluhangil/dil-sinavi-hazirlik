import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// The pictures for the store pages: which screen, and the line above it (none: the bare screen).
const storeCaptions = {
  '13-kart': ('Sınavda çıkmış kelimeler', 'Hangi YDS’de çıktığı kartta yazar'),
  '14-arka': ('Anlam, örnek, eş anlam', 'Kelimeyi cümle içinde öğren'),
  '03-bugun': ('Günde birkaç dakika', 'Hedefin, serin ve sınav tarihin bir arada'),
  '19-bosluk': ('Sınav tarzı sorular', 'Öğrendiğin kelimelerle prova yap'),
  '06-profil': ('Kelimelerin birikiyor', 'Öğrendikçe dökülür, sallayınca oynar'),
  '04-ozet': ('İlerlemeni gör', 'Sınavdaki yerin ve haftalık gelişimin'),
};

/// Which screens each store set gets. Google Play takes at most eight pictures of foldables in all.
final storeScreens = {
  'appstore-iphone': storeCaptions.keys.toSet(),
  'appstore-ipad': {'13-kart', '03-bugun', '06-profil', '04-ozet'},
  'appstore-duo-dis': {'13-kart', '14-arka', '03-bugun', '06-profil'},
  'appstore-duo-ic': {'13-kart', '03-bugun', '06-profil', '04-ozet'},
  'play-telefon': storeCaptions.keys.toSet(),
  'play-tablet': {'13-kart', '03-bugun', '06-profil', '04-ozet'},
  'play-katlanir-kare': {'03-bugun', '06-profil', '04-ozet'},
  'play-katlanir-4x3': {'03-bugun', '04-ozet'},
  'play-katlanir-dis': {'13-kart', '14-arka', '06-profil'},
};

const _grounds = [
  [Color(0xFFE6F0FF), Color(0xFFC5DBFF)],
  [Color(0xFFFFF1E6), Color(0xFFFFD9BF)],
  [Color(0xFFEDF7F1), Color(0xFFC9E8D6)],
  [Color(0xFFF3EEFF), Color(0xFFDACDFF)],
];

/// Puts a screen in a plain device outline under its caption. [canvas] is the exact size the store asks for.
ui.Image storeFrame(ui.Image screen, ui.Size canvas, String name, String font, {required double corner}) {
  final (title, line) = storeCaptions[name]!;
  final index = storeCaptions.keys.toList().indexOf(name);
  final w = canvas.width, h = canvas.height;
  final recorder = ui.PictureRecorder();
  final c = ui.Canvas(recorder);
  c.drawRect(
    Offset.zero & canvas,
    Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(w, h), _grounds[index % _grounds.length]),
  );

  double text(String s, double top, double size, FontWeight weight, Color color) {
    TextPainter at(double size) => TextPainter(
          text: TextSpan(text: s, style: TextStyle(fontFamily: font, fontSize: size, fontWeight: weight, color: color, height: 1.15, letterSpacing: -size * 0.015)),
          textDirection: TextDirection.ltr,
        )..layout();
    var p = at(size);
    if (p.width > w * 0.9) p = at(size * w * 0.9 / p.width); // One line on narrow pictures too.
    p.paint(c, Offset((w - p.width) / 2, top));
    return top + p.height;
  }

  final unit = h * 0.01;
  final under = text(title, unit * 5, unit * 3.7, FontWeight.w700, const Color(0xFF0B1524));
  final top = text(line, under + unit * 0.9, unit * 1.75, FontWeight.w500, const Color(0xFF43536B)) + unit * 3.2;

  final bezel = w * 0.013;
  final sh = h - top - unit * 4 - bezel * 2, sw = sh * screen.width / screen.height;
  final box = Rect.fromLTWH((w - sw) / 2, top + bezel, sw, sh);
  final r = Radius.circular(corner * sw);
  final outer = RRect.fromRectAndRadius(box.inflate(bezel), r + Radius.circular(bezel));
  c.drawRRect(outer.shift(Offset(0, unit)), Paint()..color = const Color(0x33203050)..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 1.6));
  c.drawRRect(outer, Paint()..color = const Color(0xFF0B1524));
  c.clipRRect(RRect.fromRectAndRadius(box, r));
  c.drawImageRect(screen, Offset.zero & Size(screen.width.toDouble(), screen.height.toDouble()), box, Paint()..filterQuality = FilterQuality.high);
  if (screen.height > screen.width * 1.8) {
    // The camera cut-out in the empty strip at the top.
    final cut = font == 'SF' ? Rect.fromCenter(center: Offset(w / 2, box.top + sw * 0.075), width: sw * 0.31, height: sw * 0.09) : Rect.fromCircle(center: Offset(w / 2, box.top + sw * 0.045), radius: sw * 0.018);
    c.drawRRect(RRect.fromRectAndRadius(cut, Radius.circular(cut.height)), Paint()..color = const Color(0xFF0B1524));
  }
  return recorder.endRecording().toImageSync(w.round(), h.round());
}
