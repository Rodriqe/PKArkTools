import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'steps/step_source.dart';
import 'walker_store.dart';

/// Paseos del Pokéwalker en `Pokewalker/` del Arca (null si aún no hay carpeta).
final walkerStoreProvider = Provider<WalkerStore?>((ref) {
  final repo = ref.watch(arcaRepositoryProvider);
  return repo.hasFolder ? WalkerStore(repo.folder) : null;
});

/// De dónde salen los pasos (los tests lo sustituyen).
final stepSourceProvider = Provider<StepSource>((ref) => StepSource.forPlatform());

/// Lista de paseos. Se recarga con `ref.invalidate(walksProvider)` tras guardar uno.
final walksProvider = FutureProvider<({List<StoredWalk> walks, List<String> unreadable})>((ref) async {
  final store = ref.watch(walkerStoreProvider);
  if (store == null) return (walks: <StoredWalk>[], unreadable: <String>[]);
  return store.list();
});

/// Azar del Pokéradar y del radar de objetos (los tests lo fijan).
final walkRandomProvider = Provider<Random>((ref) => Random());

/// Reloj del paseo (los tests lo fijan).
final walkClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
