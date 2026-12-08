import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pkcore/pkcore.dart';
import 'package:qr/qr.dart';

import '../../data/qr_codec.dart';
import '../../providers.dart';
import '../../theme/app_theme.dart';
import '../collection/collection_common.dart';
import '../common/format.dart';

/// Los tests ponen esto a `false`: no hay cámara en `flutter test`.
bool qrUseCamera = true;

/// El QR de [data] dibujado con módulos negros sobre blanco (con margen de 4 módulos, como pide el estándar).
class QrView extends StatelessWidget {
  const QrView({super.key, required this.data, this.size = 220});
  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final qr = QrCodec.image(data);
    return Semantics(
      label: 'QR',
      image: true,
      child: Container(
        width: size,
        height: size,
        color: Colors.white,
        child: CustomPaint(painter: _QrPainter(qr), size: Size.square(size)),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.qr);
  final QrImage qr;

  @override
  void paint(Canvas canvas, Size size) {
    const quiet = 4;
    final n = qr.moduleCount;
    final cell = size.width / (n + quiet * 2);
    final paint = Paint()..color = Colors.black;
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (qr.isDark(r, c)) {
          canvas.drawRect(Rect.fromLTWH((c + quiet) * cell, (r + quiet) * cell, cell + 0.4, cell + 0.4), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qr != qr;
}

/// Compartir un equipo por QR (2.8): el QR lleva el texto de Showdown del equipo.
class QrShareScreen extends StatelessWidget {
  const QrShareScreen({super.key, required this.name, required this.showdown, required this.count});
  final String name;
  final String showdown;
  final int count;

  static Future<void> open(BuildContext context, {required String name, required String showdown, required int count}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => QrShareScreen(name: name, showdown: showdown, count: count)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = QrTeamCodec.encode(showdown);
    final fits = QrTeamCodec.fits(text);
    return ColPage(
      title: l10n.qrShareTitle,
      children: [
        Center(
          child: fits
              ? ClipRRect(borderRadius: BorderRadius.circular(14), child: QrView(key: const ValueKey('qr-view'), data: text, size: 260))
              : ColNote(l10n.qrTooBig, icon: Icons.block_rounded, error: true),
        ),
        const SizedBox(height: 16),
        ColCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: context.text.titleMedium),
            Text(l10n.qrTeamLine(count), style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
          ]),
        ),
        ColNote(l10n.qrFoot),
      ],
    );
  }
}

/// Escanear un QR con un equipo (2.8): cámara en Android e iOS; en escritorio, una imagen con el código.
/// Devuelve el texto de Showdown del equipo o null si se cierra sin elegir.
class QrScanScreen extends ConsumerStatefulWidget {
  const QrScanScreen({super.key});

  static Future<String?> open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push<String>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const QrScanScreen()));

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen> {
  String? _error;
  bool _done = false;
  MobileScannerController? _camera;

  bool get _cameraHere => qrUseCamera && !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    if (_cameraHere) _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  void _accept(String raw) {
    if (_done) return;
    final team = QrTeamCodec.decode(raw);
    if (team == null) {
      setState(() => _error = context.l10n.qrNotTeam);
      return;
    }
    _done = true;
    Navigator.of(context).pop(team);
  }

  Future<void> _fromImage() async {
    final bytes = await ref.read(fileSourcesProvider).pickImage();
    if (bytes == null || !mounted) return;
    final Uint8List data = bytes;
    final text = await QrCodec.decodeImageAsync(data);
    if (!mounted) return;
    if (text == null) {
      setState(() => _error = context.l10n.qrNoCode);
      return;
    }
    _accept(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.qrScanTitle)),
      body: SafeArea(
        child: Column(children: [
          if (_camera != null)
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: MobileScanner(
                  key: const ValueKey('qr-camera'),
                  controller: _camera,
                  onDetect: (capture) {
                    for (final b in capture.barcodes) {
                      final v = b.rawValue;
                      if (v != null) _accept(v);
                    }
                  },
                  errorBuilder: (context, error) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.qrNoCamera, textAlign: TextAlign.center))),
                ),
              ),
            )
          else
            Expanded(child: Center(child: Padding(padding: const EdgeInsets.all(24), child: ColNote(l10n.qrNoCamera, icon: Icons.no_photography_outlined)))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: ColNote(_error!, icon: Icons.error_outline_rounded, error: true)),
              if (_camera != null) Text(l10n.qrScanHint, textAlign: TextAlign.center, style: context.text.bodySmall!.copyWith(color: context.tokens.muted)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('qr-from-image'),
                onPressed: _fromImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(l10n.qrFromImage),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
