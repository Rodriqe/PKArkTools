import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:pkcore/pkcore.dart';

import 'steps/step_source.dart';
import 'walker_store.dart';

/// Una vuelta del Pokéradar: 4 matas de las que una se mueve y, si se toca a tiempo, aparece un Pokémon de la ruta.
class RadarRound {
  RadarRound({required this.active, required this.marks, required this.slotIndex});

  /// Mata que se mueve (0–3).
  final int active;

  /// Signos de exclamación sobre ella (1–3).
  final int marks;

  /// Ranura de la ruta (0–5) del Pokémon que saldrá.
  final int slotIndex;

  /// Combate, una vez tocada la mata correcta.
  RadarBattle? battle;

  /// Se tocó otra mata: el Pokémon se asustó y se fue.
  bool missed = false;

  /// Pokémon capturado (cuando termina el combate con captura).
  Pkm? caught;

  bool get over => missed || (battle != null && battle!.end != BattleEnd.none);
}

/// Una búsqueda de objetos (Dowsing Machine): 6 matas y 2 intentos.
class DowsingRound {
  DowsingRound(this.dowsing, this.item);
  final Dowsing dowsing;

  /// Objeto escondido (id de Gen 4).
  final int item;
  DowsingResult? last;
  int? lastPatch;
  final Set<int> tried = {};
}

/// Estado de un paseo en curso: pasos (leídos del teléfono), vatios, Pokéradar y radar de objetos. Cada cambio
/// importante (gastar vatios, capturar, encontrar un objeto) se guarda al momento en `Pokewalker/` del Arca; los
/// pasos se guardan como mucho cada [saveEvery].
class WalkRunner extends ChangeNotifier {
  WalkRunner({
    required this.store,
    required this.source,
    required StoredWalk stored,
    Random? random,
    DateTime Function()? clock,
    this.poll = const Duration(seconds: 30),
    this.saveEvery = const Duration(seconds: 20),
  })  : _stored = stored,
        _random = random ?? Random(),
        _clock = clock ?? DateTime.now;

  final WalkerStore store;
  final StepSource source;
  final Duration poll;
  final Duration saveEvery;
  final Random _random;
  final DateTime Function() _clock;
  StoredWalk _stored;
  Timer? _timer;
  DateTime? _lastSave;
  bool _dirty = false;
  bool _disposed = false;

  WalkSession get session => _stored.session;
  String get path => _stored.path;

  StepAccess access = StepAccess.notAsked;

  /// Último error al guardar (se muestra en la pantalla); null si todo va bien.
  Object? saveError;

  bool get readOnly => store.readOnly;
  bool get walking => session.status == WalkStatus.walking;

  /// ¿Se pueden contar pasos en este dispositivo?
  bool get counting => walking && source.canCount && access == StepAccess.granted;

  // ------------------------------------------------------------ pasos

  Future<void> init() async {
    access = await source.access();
    await refreshSteps();
  }

  /// Pide el permiso (solo al empezar el primer paseo o desde el aviso del paseo).
  Future<StepAccess> requestAccess() async {
    access = await source.request();
    notifyListeners();
    await refreshSteps();
    return access;
  }

  /// Empieza a leer pasos cada [poll] mientras la pantalla está abierta.
  void startPolling() {
    _timer?.cancel();
    if (!walking) return;
    _timer = Timer.periodic(poll, (_) => refreshSteps());
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  /// Lee los pasos del teléfono y suma los nuevos. [force] guarda aunque no haya pasado [saveEvery].
  Future<void> refreshSteps({bool force = false}) async {
    if (_disposed || !walking) return;
    if (source.canCount && access != StepAccess.denied && access != StepAccess.unsupported) {
      final r = await source.read(session.startedAt);
      if (_disposed) return;
      if (r != null) {
        final now = _clock();
        final before = session.steps;
        if (r.total != null) session.applyTotal(r.total!, now);
        if (r.raw != null) session.applyCounter(r.raw!, now);
        if (session.steps != before || r.raw != null) _dirty = true;
        if (access == StepAccess.notAsked) access = StepAccess.granted;
      }
    }
    final last = _lastSave;
    if (_dirty && (force || last == null || _clock().difference(last) >= saveEvery)) await _persist();
    if (!_disposed) notifyListeners();
  }

  Future<void> _persist() async {
    if (store.readOnly) {
      _dirty = false;
      return;
    }
    try {
      _stored = await store.save(session, path: path);
      saveError = null;
      _dirty = false;
      _lastSave = _clock();
    } catch (e) {
      saveError = e;
    }
  }

  /// Guarda ya lo pendiente (al salir de la pantalla).
  Future<void> flush() async {
    if (_dirty) await _persist();
  }

  // ------------------------------------------------------------ Pokéradar

  bool get canRadar => walking && !readOnly && session.canCapture && session.wattsLeft >= WalkerRules.radarCost;
  bool get canDowse => walking && !readOnly && session.canFindItem && session.wattsLeft >= WalkerRules.dowsingCost;

  bool get _advantage {
    final w = session.walker;
    final p = GameDataTable.forGame(GameVersion.heartGoldSoulSilver).entry(w.species, 0);
    return p != null && WalkerRules.hasAdvantage(session.course, p.type1, p.type2);
  }

  /// Gasta 10 vatios y prepara la vuelta. Los vatios se descuentan (y se guardan) ya: cerrar la app no los devuelve.
  Future<RadarRound?> startRadar() async {
    if (!canRadar) return null;
    session.radarUses++;
    _dirty = true;
    final slot = WalkerRules.pickEncounter(session.course, session.picks, session.steps,
        advantage: _advantage, rand: _random.nextInt(100));
    final round = RadarRound(
      active: _random.nextInt(WalkerRules.radarPatches),
      marks: 1 + _random.nextInt(3),
      slotIndex: slot,
    );
    await _persist();
    notifyListeners();
    return round;
  }

  /// Toca la mata [patch]. Si no es la que se mueve, el Pokémon huye.
  void tapPatch(RadarRound r, int patch) {
    if (r.battle != null || r.missed) return;
    if (patch == r.active) {
      r.battle = RadarBattle();
    } else {
      r.missed = true;
    }
    notifyListeners();
  }

  /// Un turno del combate. Si se captura, el Pokémon se crea (como los del Pokéwalker) y se guarda.
  Future<void> act(RadarRound r, WalkerAction action) async {
    final b = r.battle;
    if (b == null || r.over) return;
    b.turn(action, rand: _random.nextInt(100), shakes: () => _random.nextInt(100));
    if (b.end == BattleEnd.caught) {
      final slot = session.course.slots[r.slotIndex];
      final now = _clock();
      final pk = WalkerCapture.create(slot, session.trainer, now: now, random: _random);
      session.captures.add(WalkCapture(pk, now, r.slotIndex));
      session.updatedAt = now;
      r.caught = pk;
      _dirty = true;
      await _persist();
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ radar de objetos

  /// Gasta 3 vatios y esconde un objeto (elegido con los pasos de ahora) en una de 6 matas.
  Future<DowsingRound?> startDowsing() async {
    if (!canDowse) return null;
    session.dowsingUses++;
    _dirty = true;
    final item = WalkerRules.pickItem(session.course, session.steps, () => _random.nextInt(100)).item;
    final round = DowsingRound(Dowsing(Dowsing.randomPatch(_random)), item);
    await _persist();
    notifyListeners();
    return round;
  }

  /// Prueba la mata [patch]; si es la buena, el objeto pasa a la lista del paseo.
  Future<void> dig(DowsingRound r, int patch) async {
    if (r.dowsing.finished || r.tried.contains(patch)) return;
    r.tried.add(patch);
    r.lastPatch = patch;
    r.last = r.dowsing.guess(patch);
    if (r.last == DowsingResult.found) {
      session.items.add(r.item);
      session.updatedAt = _clock();
      _dirty = true;
      await _persist();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
