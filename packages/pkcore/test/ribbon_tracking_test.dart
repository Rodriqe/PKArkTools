import 'package:pkcore/pkcore.dart';
import 'package:pkcore/src/testing/synthetic.dart';
import 'package:test/test.dart';

void main() {
  test('stable key survives a simulated transfer (PK4 pid → PK6 EC, same TID/SID)', () {
    const t = SynthTrainer();
    final a = SyntheticSaves.synthPkm(PkFormat.pk4, const SynthMon(25), t, 1, GameVersion.platinum);
    final other = SyntheticSaves.synthPkm(PkFormat.pk4, const SynthMon(25), t, 2, GameVersion.platinum);
    // Transfer: PK4 → PK6 keeps PID as the encryption constant and TID/SID.
    final moved = SyntheticSaves.synthPkm(PkFormat.pk6, const SynthMon(26), t, 9, GameVersion.xy)
      ..encryptionConstant = a.pid;
    expect(RibbonTracking.keyOf(a), RibbonTracking.keyOf(moved));
    expect(RibbonTracking.keyOf(a), isNot(RibbonTracking.keyOf(other)));
    final tr = TrackedPokemon(key: RibbonTracking.keyOf(a), species: 25);
    expect(RibbonTracking.matches(tr, RibbonTracking.keyOf(moved)), isTrue);
    expect(RibbonTracking.matches(tr, RibbonTracking.keyOf(other)), isFalse);
    expect(RibbonTracking.matches(tr, null), isFalse);
  });

  test('TrackingFile round-trips and rejects newer schema', () {
    final f = TrackingFile([TrackedPokemon(key: 'a-1-2', species: 25, nickname: 'Pika')]);
    final back = TrackingFile.decode(f.encode());
    expect(back.items.single.key, 'a-1-2');
    expect(back.items.single.nickname, 'Pika');
    expect(() => TrackingFile.decode('{"schemaVersion":99,"tracked":[]}'), throwsFormatException);
  });

  test('next ribbon and progress', () {
    final r = RibbonMaster.route(25, 0)!;
    final r0 = RibbonTracking.report(r, const [], RibbonGame.rse);
    expect(r0.have, 0);
    expect(r0.possible, greaterThan(0));
    final next = r0.next!;
    expect(next.entry.counts, isTrue);
    expect(r0.statuses.any((s) => s.mark == RibbonMark.impossible), isTrue);
    expect(r0.steps.any((s) => s.here), isTrue);
    // Having the next one moves "next" on and raises progress.
    final r1 = RibbonTracking.report(r, [next.entry.key], RibbonGame.rse);
    expect(r1.have, 1);
    expect(r1.next?.entry.key, isNot(next.entry.key));
    // From the last game, earlier-only ribbons are impossible (unreachable).
    final late = RibbonTracking.report(r, const [], RibbonGame.sv);
    expect(late.possible, lessThan(r0.possible));
    expect(late.steps.any((s) => s.passed), isTrue);
  });

  test('find follows the Pokémon to another save and reports it missing when gone', () {
    SaveDexScan scan(GameVersion g, List<DexSpecimen> sp) => SaveDexScan(game: g, specimens: sp);
    const key = 'abc-1-2';
    final t = TrackedPokemon(key: key, species: 25);
    final dex1 = GlobalDex.build([
      DexSource(id: 1, game: GameVersion.platinum, trainer: 'A', scan: scan(GameVersion.platinum, [const DexSpecimen(species: 25, key: key, box: 2, slot: 3)])),
    ]);
    final r1 = RibbonTracking.find(dex1, t)!;
    expect(dex1.sources[r1.source].game, GameVersion.platinum);
    // After the transfer the Pokémon is in the newer save and the old copy is gone.
    final dex2 = GlobalDex.build([
      DexSource(id: 2, game: GameVersion.xy, trainer: 'A', scan: scan(GameVersion.xy, [const DexSpecimen(species: 26, key: key, ribbons: ['RibbonChampionKalos'])])),
    ]);
    final r2 = RibbonTracking.find(dex2, t)!;
    expect(r2.specimen.species, 26);
    expect(RibbonTracking.find(GlobalDex.build(const []), t), isNull);
    // The key survives the cache round-trip.
    final back = SaveDexScan.decode(dex2.sources.single.scan.encode())!;
    expect(back.specimens.single.key, key);
  });
}
