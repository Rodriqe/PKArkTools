import '../data/game_data.dart' show DataLanguage;
import '../data/species.dart';
import '../legal/legality.dart';
import '../legal/ribbons.dart';
import '../model/game.dart';
import '../pkm/pk_format.dart';
import '../pkm/pkm.dart';

/// Estadísticas de concurso (Gen 3–7): Carisma, Belleza, Dulzura, Ingenio, Dureza y Brillo.
extension ContestStats on Pkm {
  int? get _contestOfs => switch (format) {
        PkFormat.pk3 => 0x3E,
        PkFormat.pk4 || PkFormat.pk5 => 0x1E,
        PkFormat.pk6 || PkFormat.pk7 => 0x24,
        _ => null,
      };

  /// El formato guarda estadísticas de concurso.
  bool get hasContestStats => _contestOfs != null;

  /// Carisma, Belleza, Dulzura, Ingenio, Dureza y Brillo (todo 0 si el formato no las guarda).
  List<int> get contestStats {
    final o = _contestOfs;
    return o == null ? const [0, 0, 0, 0, 0, 0] : [for (var i = 0; i < 6; i++) data[o + i]];
  }

  void setContestStat(int i, int v) {
    final o = _contestOfs;
    if (o != null && i >= 0 && i < 6) data[o + i] = v.clamp(0, 255);
  }
}

/// Qué se pasa de una versión a otra.
enum VariantField { level, evs, ribbons, contest }

/// Una versión del mismo Pokémon: dónde está (`ref` es opaco para quien llama) y los datos.
class VariantMember {
  VariantMember({required this.ref, required this.pk, required this.game, required this.label});
  final Object ref;
  final Pkm pk;
  final GameVersion game;

  /// Texto para mostrar («HeartGold · ETHAN», «Banco · Favoritos»).
  final String label;
}

/// Un Pokémon que está en varias partidas (o en el Banco) con las mismas señas.
class VariantGroup {
  VariantGroup(this.key, this.members);
  final String key;
  final List<VariantMember> members;
}

/// Un cambio concreto que recibe una versión.
class VariantChange {
  const VariantChange(this.field, this.before, this.after, {this.detail});
  final VariantField field;
  final String before;
  final String after;
  final String? detail;
  @override
  String toString() => '$field: $before → $after';
}

/// Lo que se quiso pasar a una versión y no se pudo (y por qué).
class VariantSkip {
  const VariantSkip(this.field, this.reason);
  final VariantField field;

  /// `format` (el formato no lo guarda), `legality` (lo dejaría ilegal) o `none` (nada que pasar).
  final String reason;
  @override
  String toString() => '$field ($reason)';
}

/// El resultado para una versión: el Pokémon ya actualizado (null si no cambia nada) y la lista de cambios.
class VariantUpdate {
  VariantUpdate(this.member, this.updated, this.changes, this.skipped);
  final VariantMember member;
  final Pkm? updated;
  final List<VariantChange> changes;
  final List<VariantSkip> skipped;
  bool get changed => updated != null && changes.isNotEmpty;
}

/// Plan de «Actualizar las demás versiones» de un grupo.
class VariantPlan {
  VariantPlan(this.group, this.updates);
  final VariantGroup group;
  final List<VariantUpdate> updates;
  List<VariantUpdate> get changes => [for (final u in updates) if (u.changed) u];
  bool get isEmpty => changes.isEmpty;
}

/// Pokémon vinculados: el mismo Pokémon (mismo EC/PID y mismo entrenador original) en varias partidas o en el Banco.
///
/// Gen 1 y 2 no tienen PID ni EC: no se vinculan.
abstract final class Variants {
  /// Señas del Pokémon (null si no se puede identificar: Gen 1/2, huevos y Pokémon de GameCube).
  static String? keyOf(Pkm pk) {
    if (pk.format.isGameBoy || pk.isEgg || pk.gc != null) return null;
    final ec = pk.format.hasEncryptionConstant ? pk.encryptionConstant : pk.pid;
    if (ec == 0) return null;
    final ot = pk.otName.trim().toLowerCase();
    return '${ec.toRadixString(16)}|$ot|${pk.tid}|${pk.sid}';
  }

  /// Agrupa [all] por señas y se queda con los grupos de dos o más versiones en sitios distintos.
  static List<VariantGroup> group(Iterable<VariantMember> all) {
    final by = <String, List<VariantMember>>{};
    for (final m in all) {
      final k = keyOf(m.pk);
      if (k != null) by.putIfAbsent(k, () => []).add(m);
    }
    return [
      for (final e in by.entries)
        if (e.value.length > 1) VariantGroup(e.key, e.value),
    ]..sort((a, b) => a.members.first.pk.species.compareTo(b.members.first.pk.species));
  }

  /// Calcula qué gana cada versión de lo que otra tiene de más (nivel, EVs, cintas, concursos) y lo deja
  /// listo para escribir. Cada ganancia se prueba por separado con el validador de legalidad: si dejaría
  /// ilegal esa versión, no se pasa (y se explica).
  static VariantPlan plan(VariantGroup g, {DataLanguage lang = DataLanguage.es}) {
    final updates = <VariantUpdate>[];
    final pks = [for (final m in g.members) m.pk];
    for (final m in g.members) {
      final base = m.pk;
      final others = [for (final p in pks) if (!identical(p, base)) p];
      var cur = base.clone()..dataGame = m.game;
      final baseline = _warnings(cur, m.game, lang);
      final changes = <VariantChange>[];
      final skipped = <VariantSkip>[];

      void tryGain(VariantField f, void Function(Pkm) apply, VariantChange? Function(Pkm before, Pkm after) describe) {
        final trial = cur.clone()..dataGame = m.game;
        apply(trial);
        final change = describe(cur, trial);
        if (change == null) return;
        trial.refreshChecksum();
        final fresh = _warnings(trial, m.game, lang).difference(baseline);
        if (fresh.isNotEmpty) {
          skipped.add(VariantSkip(f, 'legality'));
          return;
        }
        cur = trial;
        changes.add(change);
      }

      // Nivel / experiencia.
      final maxLevel = others.fold<int>(0, (n, p) => p.level > n ? p.level : n);
      if (maxLevel > base.level) {
        tryGain(VariantField.level, (p) {
          p.exp = Species.expForLevel(p.species, maxLevel);
        }, (a, b) => b.level > a.level ? VariantChange(VariantField.level, '${a.level}', '${b.level}') : null);
      } else if (others.any((p) => p.species == base.species && p.exp > base.exp) && base.level < 100) {
        final maxExp = others.where((p) => p.species == base.species).fold<int>(0, (n, p) => p.exp > n ? p.exp : n);
        tryGain(VariantField.level, (p) {
          p.exp = maxExp;
        }, (a, b) => b.exp > a.exp ? VariantChange(VariantField.level, '${a.exp}', '${b.exp}', detail: 'exp') : null);
      }

      // EVs (el máximo de cada estadística, sin pasar de los topes del formato).
      if (!base.format.isGameBoy) {
        final maxEv = base.format.maxEv;
        final cap = base.format.maxEvTotal;
        final want = [for (var s = 0; s < 6; s++) others.fold<int>(base.evs[s], (n, p) => p.evs[s] > n ? p.evs[s] : n)];
        tryGain(VariantField.evs, (p) {
          final ev = [...p.evs];
          var total = ev.fold<int>(0, (a, b) => a + b);
          for (var s = 0; s < 6; s++) {
            final add = (want[s].clamp(0, maxEv) - ev[s]).clamp(0, cap - total);
            if (add > 0) {
              ev[s] += add;
              total += add;
            }
          }
          p.setEvs(ev);
        }, (a, b) => a.evs.join('/') == b.evs.join('/') ? null : VariantChange(VariantField.evs, a.evs.join('/'), b.evs.join('/')));
      }

      // Cintas: las que otra versión tiene y este formato guarda.
      if (Ribbons.supports(base.format)) {
        final mine = {for (final r in Ribbons.forFormat(base.format)) r.key};
        var anyUnsupported = false;
        for (final p in others) {
          if (!Ribbons.supports(p.format)) continue;
          for (final r in Ribbons.forFormat(p.format)) {
            if (Ribbons.get(p, r.key) > 0 && !mine.contains(r.key)) anyUnsupported = true;
          }
        }
        final gains = <String>[];
        for (final key in mine) {
          final have = Ribbons.get(cur, key);
          final best = others.fold<int>(have, (n, p) => Ribbons.get(p, key) > n ? Ribbons.get(p, key) : n);
          if (best > have) gains.add(key);
        }
        if (gains.isNotEmpty) {
          // Una a una: si una cinta deja ilegal esa versión, solo esa se salta.
          for (final key in gains) {
            tryGain(VariantField.ribbons, (p) {
              final best = others.fold<int>(0, (n, o) => Ribbons.get(o, key) > n ? Ribbons.get(o, key) : n);
              Ribbons.set(p, key, best);
            }, (a, b) => Ribbons.get(b, key) > Ribbons.get(a, key)
                ? VariantChange(VariantField.ribbons, '', key, detail: Ribbons.info(key)?.name(lang))
                : null);
          }
        }
        if (anyUnsupported) skipped.add(const VariantSkip(VariantField.ribbons, 'format'));
      }

      // Estadísticas de concurso: solo Pokémon de origen Gen 3/4 (en otros orígenes PKHeX no admite estadísticas
      // de concurso), y se copian los seis valores juntos de la versión que tiene más en cada una (así el
      // «brillo» sigue siendo coherente con las estadísticas). A una versión de Gen 3–5 no se le pasa lo de una de Gen 6+
      // (allí el brillo tiene más margen).
      if (base.hasContestStats && _contestOrigin(base)) {
        final cs = [
          for (final p in others)
            if (p.hasContestStats && _contestOrigin(p) && (base.format.generation >= 6 || p.format.generation < 6)) p,
        ];
        Pkm? best;
        for (final o in cs) {
          if (_dominates(o.contestStats, cur.contestStats) && (best == null || _dominates(o.contestStats, best.contestStats))) best = o;
        }
        if (best != null) {
          final want = best.contestStats;
          tryGain(VariantField.contest, (p) {
            for (var i = 0; i < 6; i++) {
              p.setContestStat(i, want[i]);
            }
          }, (a, b) => a.contestStats.join('/') == b.contestStats.join('/')
              ? null
              : VariantChange(VariantField.contest, a.contestStats.join('/'), b.contestStats.join('/')));
        }
      }

      updates.add(VariantUpdate(m, changes.isEmpty ? null : _finish(cur, base), changes, skipped));
    }
    return VariantPlan(g, updates);
  }

  static bool _contestOrigin(Pkm p) {
    final g = OriginGames.generation(p.version);
    return g == 3 || g == 4;
  }

  /// [a] tiene al menos lo de [b] en todas las estadísticas y más en alguna.
  static bool _dominates(List<int> a, List<int> b) {
    var more = false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] < b[i]) return false;
      if (a[i] > b[i]) more = true;
    }
    return more;
  }

  static Pkm _finish(Pkm p, Pkm base) {
    // El nivel/EVs cambian las estadísticas guardadas del formato de equipo.
    if (p.format.generation >= 3) p.refreshPartyStats();
    p.refreshChecksum();
    return p;
  }

  static Set<String> _warnings(Pkm p, GameVersion game, DataLanguage lang) => {
        for (final i in Legality.check(p, game, lang: lang))
          if (i.severity == LegalitySeverity.warning) '${i.code.name}:${i.field}',
      };
}
