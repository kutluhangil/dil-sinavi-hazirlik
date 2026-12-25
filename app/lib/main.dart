import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations, Material, MaterialApp, MaterialType, ThemeData, ThemeMode;
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:path_provider/path_provider.dart';

import 'data/db.dart';
import 'data/words.dart';
import 'logic/store.dart';
import 'screens/achievements.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'services/device.dart';
import 'services/store_shop.dart';
import 'services/firebase_cloud.dart';
import 'ui/parts.dart';
import 'ui/quality.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final (dir, book, cloud, shop) = await (getApplicationSupportDirectory(), WordBook.load(), FirebaseCloud.start(), StoreShop.start()).wait;
  final store = Store(
    db: Db.open('${dir.path}/progress.db'),
    book: book,
    cloud: cloud,
    shop: shop,
    reminders: DeviceReminders(),
    speech: DeviceSpeech(),
    files: DeviceFiles(),
    homeWidget: DeviceHomeWidget(),
    appIconSwitcher: DeviceAppIconSwitcher(),
  );
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const ['Instrument Serif'], await rootBundle.loadString('assets/fonts/InstrumentSerif-OFL.txt'));
  });
  runApp(App(store: store));
  store.refreshWidget();
  SlowPhoneWatch(store).start();
}

class App extends StatefulWidget {
  const App({super.key, required this.store, this.fontFamily, this.fontFallback});
  final Store store;
  final String? fontFamily;
  final List<String>? fontFallback;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late String _lang = widget.store.lang.code;
  late Look _look = widget.store.look;

  @override
  void initState() {
    super.initState();
    widget.store.addListener(_onStore);
  }

  @override
  void didUpdateWidget(App old) {
    super.didUpdateWidget(old);
    if (old.store != widget.store) {
      old.store.removeListener(_onStore);
      widget.store.addListener(_onStore);
      _lang = widget.store.lang.code;
      _look = widget.store.look;
    }
  }

  @override
  void dispose() {
    widget.store.removeListener(_onStore);
    super.dispose();
  }

  void _onStore() {
    final lang = widget.store.lang.code, look = widget.store.look;
    if (lang != _lang || look != _look) {
      setState(() {
        _lang = lang;
        _look = look;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scope(
        store: widget.store,
        child: MaterialApp(
          title: 'Hafızamda',
          debugShowCheckedModeBanner: false,
          locale: Locale(_lang),
          supportedLocales: const [Locale('tr'), Locale('en')],
          localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
          theme: ThemeData(brightness: Brightness.light, fontFamily: widget.fontFamily, fontFamilyFallback: widget.fontFallback, colorSchemeSeed: Ice.button),
          darkTheme: ThemeData(brightness: Brightness.dark, fontFamily: widget.fontFamily, fontFamilyFallback: widget.fontFallback, colorSchemeSeed: Ice.button),
          themeMode: switch (_look) { Look.auto => ThemeMode.system, Look.light => ThemeMode.light, Look.dark => ThemeMode.dark },
          builder: (context, child) => _LookScope(look: _look, child: Builder(builder: (context) => AnnotatedRegion(
            value: SystemUiOverlayStyle(
              statusBarBrightness: Ice.of(context).dark ? Brightness.dark : Brightness.light,
              statusBarIconBrightness: Ice.of(context).dark ? Brightness.light : Brightness.dark,
              systemNavigationBarIconBrightness: Ice.of(context).dark ? Brightness.light : Brightness.dark,
              statusBarColor: const Color(0x00000000),
              systemNavigationBarColor: const Color(0x00000000),
              systemNavigationBarContrastEnforced: false,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Stack(children: [
                if (child != null) Positioned.fill(child: child),
                const AchievementUnlockOverlay(),
              ]),
            ),
          ))),
          home: const _HomeGate(),
        ),
      );
}

/// Every color reads the brightness from here, so the choice in the app wins over the phone's.
class _LookScope extends StatelessWidget {
  const _LookScope({required this.look, required this.child});
  final Look look;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        platformBrightness: switch (look) { Look.auto => media.platformBrightness, Look.light => Brightness.light, Look.dark => Brightness.dark },
      ),
      child: child,
    );
  }
}

/// Every start begins on the welcome page, also for people who already use the app.
class _HomeGate extends StatelessWidget {
  const _HomeGate();
  @override
  Widget build(BuildContext context) => Scope.of(context).entered ? const Shell() : const Onboarding();
}
