import 'dart:io' hide Platform;
import 'dart:io' as io show Platform;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pkarktools/app.dart';
import 'package:pkarktools/data/arca_repository.dart';
import 'package:pkarktools/data/folder/arca_folder.dart';
import 'package:pkarktools/data/folder/folder_fs.dart';
import 'package:pkarktools/data/sprites/sprite_cache.dart';
import 'package:pkarktools/data/team_store.dart';
import 'package:pkarktools/data/tracking_store.dart';
import 'package:pkarktools/data/update/app_update.dart' show MemoryUpdateStore;
import 'package:pkarktools/data/update/champions_meta.dart';
import 'package:pkarktools/l10n/app_localizations.dart';
import 'package:pkarktools/providers.dart';
import 'package:pkarktools/theme/app_theme.dart';
import 'package:pkarktools/ui/editor/pokemon_editor.dart';
import 'package:pkcore/pkcore.dart';
import 'package:pkcore/testing.dart';

import 'arca_folder_test.dart' show memoryDb;
import 'global_search_ui_test.dart' show sampleDex;

/// Frames del vídeo de presentación (offscreen, sin ventanas):
///
///   flutter test test/intro_video_test.dart --dart-define=INTRO_VIDEO=true
///
/// Escribe `.scratch/video/frames/NNNNN.png` (1920×1080, 60 fps) con datos
/// sintéticos; `tool/make_intro_video.sh` los monta con ffmpeg.
const _enabled = bool.fromEnvironment('INTRO_VIDEO');
const _fps = 60;
const _key = 'c0ffee-3039-d431';
const _view = Size(1280, 720);

Future<void> _loadFonts() async {
  final flutterRoot = io.Platform.environment['FLUTTER_ROOT'];
  for (final (family, file) in [
    ('Manrope', 'assets/fonts/Manrope.ttf'),
    ('Bricolage', 'assets/fonts/BricolageGrotesque.ttf'),
    ('NotoSansSymbols', 'assets/fonts/NotoSansSymbols-Subset.ttf'),
    ('NotoSansSymbols2', 'assets/fonts/NotoSansSymbols2-Subset.ttf'),
    ('NotoEmoji', 'assets/fonts/NotoEmoji-Subset.ttf'),
    if (flutterRoot != null)
      ('MaterialIcons', '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
  ]) {
    final f = File(file);
    if (f.existsSync()) {
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  }
}

ChampionsBuild _set(String text) => ChampionsBuild.fromShowdown(Showdown.parse(text).single)!.build;

GlobalDex _trackedDex() {
  final route = RibbonMaster.route(25, 0)!;
  final first = route.steps.firstWhere((s) => s.ribbons.any((r) => r.counts)).ribbons.firstWhere((r) => r.counts).key;
  final sp = DexSpecimen(species: 25, level: 30, box: 1, slot: 4, nickname: 'Sparky', key: _key, ribbons: [first]);
  const game = GameVersion.emerald;
  return GlobalDex.build([
    DexSource(id: 1, game: game, trainer: 'MAY', scan: SaveDexScan(game: game, specimens: [sp])),
  ]);
}

void main() {
  testWidgets('intro video frames', skip: !_enabled, timeout: const Timeout(Duration(minutes: 40)), (tester) async {
    await _loadFonts();
    HttpOverrides.global = null;
    final cacheDir = Directory('../../.scratch/sprite-cache')..createSync(recursive: true);
    SpriteCache.instance = SpriteCache(directory: () async => cacheDir);
    addTearDown(tester.view.reset);
    final tmp = Directory('../../.scratch/tmp/intro-video')..createSync(recursive: true);
    tmp.deleteSync(recursive: true);
    tmp.createSync(recursive: true);
    final out = Directory('../../.scratch/video/frames');
    if (out.existsSync()) out.deleteSync(recursive: true);
    out.createSync(recursive: true);

    final repo = ArcaRepository(memoryDb(), ArcaFolder(IoFolderFs(tmp)));
    Future<int> add(Uint8List bytes, String name) async {
      final r = await tester.runAsync(() => repo.importBytes(bytes, fileName: name, origin: ImportOrigin.demo));
      return (await tester.runAsync(() => repo.snapshot((r! as ImportAdded).snapshotId)))!.slotId;
    }

    for (final e in {
      ...SyntheticSaves.demoSet(),
      'Gold.sav': SyntheticSaves.gen2(
        trainer: const SynthTrainer(name: 'ETHAN', tid: 4242),
        party: const [SynthMon(155, level: 30), SynthMon(25, level: 22)],
      ),
      'Ruby.sav': SyntheticSaves.gen3(
        game: GameVersion.rubySapphire,
        trainer: const SynthTrainer(name: 'BRENDAN', tid: 2024, sid: 77),
        party: const [SynthMon(258, level: 34), SynthMon(282, level: 30)],
      ),
    }.entries) {
      await add(e.value, e.key);
    }
    final xdSlot = await add(
      SyntheticSaves.xd(
        party: const [
          SynthGcMon(133, level: 25, nickname: 'EON'),
          SynthGcMon(37, level: 20, shadow: 1),
          SynthGcMon(216, level: 15, shadow: 2),
          SynthGcMon(363, level: 18, shadow: 1, gauge: 300),
        ],
        boxes: const {
          0: [SynthGcMon(27, level: 23), SynthGcMon(179, level: 18, shadow: 1), SynthGcMon(296, level: 18, shadow: 2)],
        },
      ),
      'xd.gci',
    );
    final coloSlot = await add(
      SyntheticSaves.colosseum(trainer: const SynthTrainer(name: 'WES', tid: 4321, sid: 8765)),
      'colosseum.gci',
    );
    final swshSlot = await add(
      SyntheticSaves.swordShield(
        party: const [SynthMon(25, level: 30, shiny: true), SynthMon(6, level: 50, shiny: true), SynthMon(133, level: 12)],
        boxNames: [for (var i = 1; i <= 32; i++) 'Box $i'],
        boxes: const {
          0: [SynthMon(448, level: 40, shiny: true), SynthMon(94, level: 35), SynthMon(445, level: 48, shiny: true)],
        },
      ),
      'swsh.bin',
    );
    final store = TeamStore(repo.folder);
    await tester.runAsync(
      () => store.save(
        ChampionsTeam(
          name: 'Rain',
          members: [
            _set('Pelipper @ Damp Rock\nAbility: Drizzle\nEVs: 32 HP / 32 SpA / 2 SpD\nModest Nature\n- Hurricane\n- Weather Ball'),
            _set('Archaludon @ Life Orb\nAbility: Stamina\nEVs: 32 SpA / 32 Spe / 2 HP\nModest Nature\n- Electro Shot\n- Flash Cannon'),
            _set('Garchomp @ Choice Scarf\nAbility: Rough Skin\nEVs: 2 HP / 32 Atk / 32 Spe\nJolly Nature\n- Earthquake\n- Dragon Claw'),
            _set('Incineroar @ Sitrus Berry\nAbility: Intimidate\nEVs: 32 HP / 32 SpD / 2 Spe\nCareful Nature\n- Fake Out\n- Flare Blitz'),
          ],
        ),
      ),
    );
    await tester.runAsync(() => TrackingStore(repo.folder).save(TrackingFile([TrackedPokemon(key: _key, species: 25, nickname: 'Sparky')])));
    final metaStore = MemoryUpdateStore()
      ..values[ChampionsMetaUpdater.keyJson] = File('../../data/champions/meta.json').readAsStringSync()
      ..values[ChampionsMetaUpdater.keyCheckedAt] = DateTime.now().toUtc().toIso8601String();
    final logo = (await tester.runAsync(() => File('assets/branding/logo.png').readAsBytes()))!;
    final logoImage = MemoryImage(logo);
    await tester.runAsync(() async {
      final c = ui.instantiateImageCodec(logo);
      await c;
    });

    final capText = ValueNotifier<String>('');
    final capOn = ValueNotifier<bool>(false);
    final zoom = ValueNotifier<double>(1);
    final ripple = ValueNotifier<(Offset, double)?>(null);
    final boundary = GlobalKey();
    tester.view.physicalSize = _view;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = [const Locale('en', 'US')];

    Future<void> settle([int frames = 25]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    var frame = 0;
    Future<ui.Image> grab() async {
      final ro = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() => ro.toImage(pixelRatio: 1.5)))!;
    }

    Future<void> emit(ui.Image img) async {
      final png = await tester.runAsync(() => img.toByteData(format: ui.ImageByteFormat.png));
      File('${out.path}/${(++frame).toString().padLeft(5, '0')}.png').writeAsBytesSync(png!.buffer.asUint8List());
    }

    final blackRec = ui.PictureRecorder();
    Canvas(blackRec).drawRect(const Rect.fromLTWH(0, 0, 1920, 1080), Paint()..color = const Color(0xFF0C0E17));
    ui.Image last = (await tester.runAsync(() => blackRec.endRecording().toImage(1920, 1080)))!;

    // One video frame: advance the app clock 1/60 s and capture it.
    Future<void> tick([int n = 1]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
        zoom.value = (zoom.value + 0.008 / _fps).clamp(1.0, 1.05); // slow drift: never frozen
        await tester.pump(const Duration(microseconds: 16667));
        final img = await grab();
        await emit(img);
        last = img;
      }
    }

    double smooth(double t) => t * t * (3 - 2 * t);

    // Standing still; [tick] adds the slow zoom (Ken Burns, up to 5%).
    Future<void> hold(double seconds, {bool zoomIn = false}) async {
      final n = (seconds * _fps).round();
      await tick(n);
    }

    // Crossfade from the last captured image to the (already built) new scene.
    Future<void> crossfade([double seconds = 0.45]) async {
      final prev = last;
      final n = (seconds * _fps).round();
      for (var i = 1; i <= n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
        await tester.pump(const Duration(microseconds: 16667));
        final next = await grab();
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        c.drawImage(next, Offset.zero, Paint());
        c.drawImage(prev, Offset.zero, Paint()..color = Color.fromRGBO(255, 255, 255, 1 - smooth(i / n)));
        final img = (await tester.runAsync(() => rec.endRecording().toImage(prev.width, prev.height)))!;
        await emit(img);
        last = img;
        if (i == 2) capOn.value = true;
      }
      last = await grab();
    }

    // Eased drag (a scroll with a gesture), one captured frame per step.
    Future<void> drag(Offset from, Offset delta, double seconds) async {
      final n = (seconds * _fps).round();
      final g = await tester.startGesture(from);
      var prev = Offset.zero;
      for (var i = 1; i <= n; i++) {
        final p = delta * smooth(i / n);
        await g.moveBy(p - prev);
        prev = p;
        await tick();
      }
      await g.up();
      await tick(4);
    }

    Future<void> scrollPage(double dy, [double seconds = 0.9]) => drag(const Offset(800, 420), Offset(0, dy), seconds);

    // A tap with a visible ripple; the tap lands on frame 5.
    Future<void> tapAt(Finder f) async {
      final pos = tester.getCenter(f);
      for (var i = 0; i < 26; i++) {
        ripple.value = (pos, i / 25);
        if (i == 5) await tester.tap(f, warnIfMissed: false);
        await tick();
      }
      ripple.value = null;
    }

    Future<void> tapKey(String k) async {
      final f = find.byKey(ValueKey(k));
      await tester.ensureVisible(f);
      await tester.pump();
      await tapAt(f);
    }

    Widget framed(Widget child) => RepaintBoundary(
          key: boundary,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ValueListenableBuilder<double>(
                    valueListenable: zoom,
                    builder: (_, z, c) => Transform.scale(scale: z, child: c),
                    child: child,
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ValueListenableBuilder<(Offset, double)?>(
                      valueListenable: ripple,
                      builder: (_, r, __) => CustomPaint(painter: _RipplePainter(r)),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 8,
                  child: IgnorePointer(
                    child: Center(
                      child: ValueListenableBuilder<String>(
                        valueListenable: capText,
                        builder: (_, text, __) => ValueListenableBuilder<bool>(
                          valueListenable: capOn,
                          builder: (_, on, __) => AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: on && text.isNotEmpty ? 1 : 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
                              decoration: BoxDecoration(
                                color: const Color(0xE60C0E17),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: const Color(0xFFF2C14E), width: 1.5),
                              ),
                              child: Text(
                                text,
                                style: const TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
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

    // Builds a new scene (not captured) and crossfades into it.
    Future<void> scene(Widget w, String text) async {
      capOn.value = false;
      zoom.value = 1;
      ripple.value = null;
      capText.value = text;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(framed(w));
      await settle();
      capOn.value = false;
      await tester.pump(const Duration(milliseconds: 20));
      await crossfade();
    }

    Future<void> open(String at, String text, {bool tracked = false}) => scene(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              arcaRepositoryProvider.overrideWithValue(repo),
              globalDexProvider.overrideWith((ref) async => tracked ? _trackedDex() : sampleDex()),
              championsMetaUpdaterProvider.overrideWithValue(
                ChampionsMetaUpdater(store: metaStore, fetch: (_) async => throw const SocketException('x')),
              ),
            ],
            child: PKArkToolsApp(initialLocation: at),
          ),
          text,
        );

    // 1. The Ark with a colour per version; tap a save to open it.
    await open('/arca', 'Every save in one Ark, coloured by game version');
    await hold(1.6);
    await tapAt(find.text('Gloria').first);
    await hold(0.8);
    await scrollPage(-420, 1);
    await hold(0.8, zoomIn: true);
    // 2. Boxes with marks, and the editor with origin chips.
    await open('/arca/save/$swshSlot', 'Boxes with shiny, event and Shadow marks');
    await hold(0.5);
    await scrollPage(-760, 1);
    await hold(1.2, zoomIn: true);
    await open('/arca/save/$xdSlot', 'Boxes with shiny, event and Shadow marks');
    await hold(0.4);
    await scrollPage(-760, 1);
    await hold(1.2, zoomIn: true);
    final pk = Pkm.fromDecrypted(PkFormat.pk8, Uint8List(PkFormat.pk8.partySize))
      ..species = 25
      ..version = 34
      ..otName = 'ASH'
      ..tid = 12345
      ..sid = 54321
      ..pid = 0x1234ABCD
      ..gender = 0;
    pk.exp = Species.expForLevel(25, 30);
    await scene(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark(),
          locale: const Locale('en', 'US'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PokemonEditorScreen(game: GameVersion.swordShield, initial: pk, slotLabel: 'Party, slot 1'),
        ),
      ),
      'The editor shows where each Pokémon comes from',
    );
    await hold(2.2, zoomIn: true);
    // 3. Global search and the combined Dex.
    await open('/arca/buscar', 'Search every save at once');
    await hold(0.4);
    final field = find.byType(TextField);
    if (field.evaluate().isNotEmpty) {
      await tapAt(field.first);
      for (final t in ['p', 'pi', 'pik', 'pika']) {
        await tester.enterText(field.first, t);
        await tick(7);
      }
    }
    await hold(1.2, zoomIn: true);
    await open('/dex', 'One combined Dex across all your saves');
    await hold(0.4);
    await scrollPage(-380, 1);
    await hold(0.8, zoomIn: true);
    // 4. Living Dex (Colosseum/XD included).
    await open('/arca/save/$coloSlot', 'Living Dex, now with Colosseum and XD');
    await hold(0.6);
    await scrollPage(-300, 0.7);
    await tapKey('livingDexButton');
    await hold(0.3);
    await tapKey('livingDexNormal');
    await hold(0.3);
    final go = find.text('Generate and save');
    if (go.evaluate().isNotEmpty) await tapAt(go);
    // Wait for the generator; dismiss its summary dialog without filming it.
    for (var i = 0; i < 80 && find.text('OK').evaluate().isEmpty; i++) {
      if (i < 12) {
        await tick();
      } else {
        await settle(2);
      }
    }
    if (find.text('OK').evaluate().isNotEmpty) {
      await tester.tap(find.text('OK').last);
      await settle(10);
    }
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first)).clearSnackBars();
    await settle(6);
    await tick(3);
    await scrollPage(-760, 1.1);
    await hold(1.3, zoomIn: true);
    // 5. Ribbon tracking with its route.
    await open('/cintas/seguimiento', 'Track ribbons for each Pokémon', tracked: true);
    await hold(0.6);
    await tapAt(find.textContaining('Sparky').first);
    await hold(0.5);
    await tapKey('rt-tab-route');
    await hold(0.4);
    await scrollPage(-300, 1);
    await hold(1, zoomIn: true);
    // 6. Competitive.
    await open('/competitivo/top', 'Top 50 Pokémon by usage, from Smogon stats');
    await hold(0.4);
    await tapKey('top-usage-1');
    await hold(0.4);
    await scrollPage(-640, 1.1);
    await hold(0.3);
    await open('/competitivo/top', 'Winning team cards, one tap to import');
    await hold(0.2);
    await tapKey('top-tab-teams');
    await hold(0.4);
    await scrollPage(-300, 0.9);
    await hold(0.8, zoomIn: true);
    await open('/competitivo/estadisticas', 'Stat calculator: slide to hit a target');
    final slider = find.byKey(const ValueKey('stats-slider-5'));
    for (var i = 0; i < 8 && (slider.evaluate().isEmpty || tester.getCenter(slider).dy > 560); i++) {
      await scrollPage(-240, 0.5);
    }
    await hold(0.3);
    await drag(tester.getCenter(slider), const Offset(300, 0), 1.1);
    await hold(0.2);
    await tapKey('stats-add-target');
    await hold(0.8, zoomIn: true);
    await open('/competitivo/danio', 'Damage calculator');
    await hold(1.8, zoomIn: true);
    await open('/competitivo/equipos', 'My teams, with type coverage');
    await hold(0.3);
    await tapKey('team-Rain');
    await hold(0.3);
    await tapKey('team-coverage');
    await hold(1.4, zoomIn: true);
    // 7. End card.
    await precacheImageSafe(tester, logoImage);
    await scene(
      Material(
        color: const Color(0xFF0C0E17),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image(image: logoImage, width: 220),
              const SizedBox(height: 28),
              const Text('PKArkTools', style: TextStyle(fontFamily: 'Bricolage', fontSize: 64, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 14),
              const Text(
                'Free & open source · Android · iOS · macOS · Windows · Linux',
                style: TextStyle(fontFamily: 'Manrope', fontSize: 26, fontWeight: FontWeight.w600, color: Color(0xFF9AA1BD)),
              ),
              const SizedBox(height: 18),
              const Text(
                'github.com/Rodriqe/PKArkTools',
                style: TextStyle(fontFamily: 'Manrope', fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFFF2C14E)),
              ),
            ],
          ),
        ),
      ),
      '',
    );
    await hold(3.2, zoomIn: true);
    // Fade out to black at the end.
    final endPrev = last;
    for (var i = 1; i <= 24; i++) {
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      c.drawRect(const Rect.fromLTWH(0, 0, 1920, 1080), Paint()..color = const Color(0xFF0C0E17));
      c.drawImage(endPrev, Offset.zero, Paint()..color = Color.fromRGBO(255, 255, 255, 1 - i / 24));
      await emit((await tester.runAsync(() => rec.endRecording().toImage(1920, 1080)))!);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    // ignore: avoid_print
    print('INTRO_FRAMES $frame (${(frame / _fps).toStringAsFixed(1)} s)');
  });
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.r);
  final (Offset, double)? r;

  @override
  void paint(Canvas canvas, Size size) {
    final v = r;
    if (v == null) return;
    final (pos, p) = v;
    final e = Curves.easeOut.transform(p);
    canvas.drawCircle(pos, 10 + 34 * e, Paint()..color = Color.fromRGBO(255, 255, 255, 0.35 * (1 - p)));
    canvas.drawCircle(
      pos,
      10 + 34 * e,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Color.fromRGBO(242, 193, 78, 0.9 * (1 - p)),
    );
    if (p < 0.5) canvas.drawCircle(pos, 7, Paint()..color = Color.fromRGBO(255, 255, 255, 0.8 * (1 - p * 2)));
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.r != r;
}

Future<void> precacheImageSafe(WidgetTester tester, ImageProvider p) async {
  await tester.runAsync(() async {
    final stream = p.resolve(ImageConfiguration.empty);
    final done = Future<void>.delayed(const Duration(milliseconds: 500));
    stream.addListener(ImageStreamListener((_, __) {}, onError: (_, __) {}));
    await done;
  });
}
