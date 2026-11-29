import 'dart:convert';

import '../dex/evolutions.dart';
import '../dex/global_dex.dart';
import '../pkm/pkm.dart';
import 'ribbon_master.dart';

// Seguimiento de cintas de tus propios Pokémon (Ribbon Hunter → Mi seguimiento).
//
// * [RibbonTracking.keyOf]: clave estable de un ejemplar entre partidas.
// * [TrackingFile]: lo que se guarda en el Arca (`RibbonHunter/Tracking/`).
// * [RibbonTracking.report]: progreso, siguiente cinta, cuadrícula y ruta.

/// Un Pokémon en seguimiento (se identifica por [key], no por su sitio).
class TrackedPokemon {
  TrackedPokemon({required this.key, required this.species, this.form = 0, this.nickname, DateTime? addedAt, this.alt = const []})
      : addedAt = addedAt ?? DateTime.now().toUtc();

  /// Clave estable (ver [RibbonTracking.keyOf]).
  final String key;
  int species;
  int form;
  String? nickname;
  final DateTime addedAt;

  /// Otras claves del mismo ejemplar (p. ej. el tracker de HOME, si se conoce).
  final List<String> alt;

  Map<String, Object?> toJson() => {
        'key': key,
        'species': species,
        'form': form,
        if (nickname != null) 'nickname': nickname,
        'addedAt': addedAt.toIso8601String(),
        if (alt.isNotEmpty) 'alt': alt,
      };

  static TrackedPokemon fromJson(Map<String, dynamic> j) => TrackedPokemon(
        key: j['key'] as String,
        species: j['species'] as int,
        form: j['form'] as int? ?? 0,
        nickname: j['nickname'] as String?,
        addedAt: DateTime.tryParse(j['addedAt'] as String? ?? ''),
        alt: [for (final a in (j['alt'] as List<dynamic>? ?? const [])) a as String],
      );
}

/// Archivo único de seguimiento.
class TrackingFile {
  TrackingFile([List<TrackedPokemon>? items]) : items = items ?? [];
  /// 2: las claves de Gen 1/2 incluyen DVs y familia evolutiva (la 1 usaba solo OT + TID).
  static const schemaVersion = 2;
  final List<TrackedPokemon> items;

  String encode() => const JsonEncoder.withIndent('  ').convert({
        'schemaVersion': schemaVersion,
        'tracked': [for (final t in items) t.toJson()],
      });

  /// Lanza si el archivo es ilegible o de una versión más nueva.
  static TrackingFile decode(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    final v = j['schemaVersion'] as int? ?? 0;
    if (v < 1 || v > schemaVersion) throw FormatException('schemaVersion $v');
    return TrackingFile([for (final t in j['tracked'] as List<dynamic>) TrackedPokemon.fromJson(t as Map<String, dynamic>)]);
  }
}

enum RibbonMark { have, missing, impossible }

enum ImpossibleReason {
  /// Solo en eventos o repartos.
  event,

  /// Dependía de un servicio en línea ya cerrado.
  closedOnline,

  /// Solo se gana en juegos a los que este ejemplar ya no puede volver (o no llega).
  unreachable,
}

/// Estado de una cinta del catálogo para un ejemplar.
class RibbonStatus {
  const RibbonStatus(this.entry, this.mark, [this.reason]);
  final RibbonGuideEntry entry;
  final RibbonMark mark;
  final ImpossibleReason? reason;
}

/// Un tramo de la ruta visto desde el ejemplar.
class RouteStepStatus {
  const RouteStepStatus({required this.step, required this.earned, required this.possible, required this.passed, required this.here, this.exit});
  final RouteStep step;

  /// Cintas de este tramo que ya tiene / que se pueden ganar aquí.
  final int earned, possible;

  /// Ya pasó por aquí y no puede volver.
  final bool passed;
  final bool here;

  /// Cómo se sigue desde este juego (null en el último).
  final TransferLink? exit;
}

/// Siguiente cinta a conseguir y dónde.
class NextRibbon {
  const NextRibbon(this.entry, this.game);
  final RibbonGuideEntry entry;
  final RibbonGame game;
}

class TrackingReport {
  TrackingReport({
    required this.route,
    required this.have,
    required this.possible,
    required this.next,
    required this.statuses,
    required this.steps,
  });
  final RibbonRoute route;

  /// Cintas que tiene (de las que cuentan) y las posibles para él.
  final int have, possible;
  final NextRibbon? next;
  final List<RibbonStatus> statuses;
  final List<RouteStepStatus> steps;

  double get fraction => possible == 0 ? 0 : have / possible;
  int get percent => (fraction * 100).floor();
  bool get complete => possible > 0 && have >= possible;
}

abstract final class RibbonTracking {
  /// Clave estable de un ejemplar: constante de cifrado (o PID) + TID + SID. Se
  /// conserva al pasar de partida en partida (Parque Compi, Pokétransfer, Banco, HOME).
  /// Gen 1/2 no tienen constante ni SID: OT + TID + DVs + familia evolutiva (la
  /// raíz, para que sobreviva a evolucionar). Gemelos idénticos en una misma
  /// partida se desempatan al escanear ([uniquify]). Límite: la transferencia
  /// por Virtual Console (Banco) genera un PID/EC nuevo, así que ese ejemplar
  /// pasa a otra clave y no se reconoce como el mismo.
  static String keyOf(Pkm pk) {
    if (pk.format.isGameBoy) {
      final iv = pk.ivs; // [PS, Atq, Def, Esp, Esp, Vel]
      final dv = '${iv[1].toRadixString(16)}${iv[2].toRadixString(16)}${iv[5].toRadixString(16)}${iv[3].toRadixString(16)}';
      final root = Evolutions.root(pk.species, 0).$1;
      return 'gb-${pk.tid.toRadixString(16)}-${pk.otName}-$dv-$root';
    }
    return '${pk.encryptionConstant.toRadixString(16)}-${pk.tid.toRadixString(16)}-${pk.sid.toRadixString(16)}';
  }

  /// Claves repetidas dentro de una partida (gemelos de Gen 1/2): la primera
  /// queda tal cual y las siguientes llevan `~2`, `~3`… Devuelve la lista de claves.
  static List<String?> uniquify(List<String?> keys) {
    final seen = <String, int>{};
    return [
      for (final k in keys)
        if (k == null) null else (seen[k] = (seen[k] ?? 0) + 1) == 1 ? k : '$k~${seen[k]}'
    ];
  }

  /// ¿Es una clave de Gen 1/2 del esquema 1 (`gb-TID-OT`, sin DVs)?
  static bool isLegacyGbKey(String key) => key.startsWith('gb-') && !RegExp(r'-[0-9a-f]{4}-\d+(~\d+)?$').hasMatch(key);

  /// Recalcula las claves antiguas de Gen 1/2 con los ejemplares de [dex]: solo si
  /// hay un único candidato de la misma familia. Devuelve cuántas migró.
  static int migrate(GlobalDex dex, TrackingFile file) {
    var n = 0;
    for (var i = 0; i < file.items.length; i++) {
      final t = file.items[i];
      if (!isLegacyGbKey(t.key)) continue;
      final root = Evolutions.root(t.species, 0).$1;
      final cands = <String>{};
      for (final e in dex.entries) {
        for (final r in e.specimens) {
          final k = r.specimen.key;
          if (k != null && k.startsWith('${t.key}-') && k.endsWith('-$root') && !k.contains('~')) cands.add(k);
        }
      }
      if (cands.length != 1) continue;
      file.items[i] = TrackedPokemon(key: cands.single, species: t.species, form: t.form, nickname: t.nickname, addedAt: t.addedAt, alt: t.alt);
      n++;
    }
    return n;
  }

  /// ¿Es [candidate] el mismo ejemplar que [t]?
  static bool matches(TrackedPokemon t, String? candidate) => candidate != null && (candidate == t.key || t.alt.contains(candidate));

  /// Dónde está ahora [t] en las partidas del Arca (null si ya no está en ninguna).
  /// Si hay varias copias (el mismo ejemplar en dos partidas), la que tiene más
  /// cintas y, a igualdad, la del juego más nuevo de la ruta.
  static DexSpecimenRef? find(GlobalDex dex, TrackedPokemon t) {
    DexSpecimenRef? best;
    int score(DexSpecimenRef r) {
      final g = RibbonGame.fromGameVersion(dex.sources[r.source].game);
      return r.specimen.ribbons.where((k) => !k.startsWith('RibbonMark')).length * 100 + (g == null ? 0 : _idx(g));
    }

    for (final e in dex.entries) {
      for (final r in e.specimens) {
        if (r.specimen.egg || !matches(t, r.specimen.key)) continue;
        if (best == null || score(r) > score(best)) best = r;
      }
    }
    return best;
  }

  /// Cintas que cuentan (sin marcas) de la lista de un ejemplar.
  static Set<String> _owned(Iterable<String> ribbons) => {for (final k in ribbons) if (!k.startsWith('RibbonMark')) k};

  static int _idx(RibbonGame g) => RibbonGraph.order.indexOf(g);

  /// Siguiente cinta: la primera pendiente del juego más antiguo al que aún puede ir.
  static NextRibbon? next(RibbonRoute route, Iterable<String> ribbons, RibbonGame current) {
    final have = _owned(ribbons);
    final reach = RibbonGraph.reachable(current);
    for (final s in route.steps) {
      if (!reach.contains(s.game)) continue;
      for (final e in s.ribbons) {
        if (e.counts && !have.contains(e.key)) return NextRibbon(e, s.game);
      }
    }
    return null;
  }

  /// Informe completo de un ejemplar con [ribbons] que está en [current].
  static TrackingReport report(RibbonRoute route, Iterable<String> ribbons, RibbonGame current) {
    final have = _owned(ribbons);
    final reach = RibbonGraph.reachable(current);
    final seen = <String>{};
    final statuses = <RibbonStatus>[];
    var haveCount = 0, possible = 0;

    void add(RibbonGuideEntry e, {bool unavailable = false}) {
      if (!seen.add(e.key)) return;
      final owned = have.contains(e.key);
      if (owned) {
        statuses.add(RibbonStatus(e, RibbonMark.have));
        if (e.counts) {
          haveCount++;
          possible++;
        }
        return;
      }
      if (unavailable || !e.counts) {
        statuses.add(RibbonStatus(
            e,
            RibbonMark.impossible,
            e.availability == RibbonAvailability.event
                ? ImpossibleReason.event
                : e.availability == RibbonAvailability.closedOnline
                    ? ImpossibleReason.closedOnline
                    : ImpossibleReason.event));
        return;
      }
      final here = route.steps.any((s) => reach.contains(s.game) && (s.ribbons.contains(e) || s.alsoHere.contains(e)));
      if (here) {
        statuses.add(RibbonStatus(e, RibbonMark.missing));
        possible++;
      } else {
        statuses.add(RibbonStatus(e, RibbonMark.impossible, ImpossibleReason.unreachable));
      }
    }

    for (final s in route.steps) {
      for (final e in s.ribbons) {
        add(e);
      }
    }
    for (final e in route.unavailable) {
      add(e, unavailable: true);
    }

    final cur = _idx(current);
    final steps = <RouteStepStatus>[];
    for (final (i, s) in route.steps.indexed) {
      final can = reach.contains(s.game);
      final earned = s.ribbons.where((e) => e.counts && have.contains(e.key)).length;
      steps.add(RouteStepStatus(
        step: s,
        earned: earned,
        possible: s.count,
        passed: !can && _idx(s.game) < cur,
        here: s.game == current,
        exit: i == route.steps.length - 1 ? null : RibbonGraph.exitLink(s.game),
      ));
    }

    return TrackingReport(
      route: route,
      have: haveCount,
      possible: possible,
      next: next(route, ribbons, current),
      statuses: statuses,
      steps: steps,
    );
  }
}
