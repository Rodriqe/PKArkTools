import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers.dart';
import 'bank_store.dart';

/// El Banco en `Bank/` del Arca (null si aún no hay carpeta).
final bankStoreProvider = Provider<BankStore?>((ref) {
  final repo = ref.watch(arcaRepositoryProvider);
  return repo.hasFolder ? BankStore(repo.folder) : null;
});

/// Cajas del Banco. Se recarga con `ref.invalidate(bankProvider)` tras guardar.
final bankProvider = FutureProvider<BankState?>((ref) async {
  final store = ref.watch(bankStoreProvider);
  return store?.load();
});
