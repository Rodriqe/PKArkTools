# Your collection: Bank, linked variants, Living Dex and Hall of Fame

*Your collection* is a HOME of your own inside the Ark. Open it with the **Your
collection** button in the Ark header. In all four tools, **saves only change as a
new copy in the Ark** (the original stays in the history) and nothing is written
outside the Ark folder.

<p>
  <img src="../screenshots/en/v27-1-banco.png" width="200" alt="Bank with its named boxes">
  <img src="../screenshots/en/v27-2-variantes.png" width="200" alt="Linked variants of the same Pokémon">
  <img src="../screenshots/en/v27-3-livingdex.png" width="200" alt="Living Dex with what you have">
  <img src="../screenshots/en/v27-4-salon.png" width="200" alt="Hall of Fame">
</p>

## Pokémon Bank

- **Unlimited, named boxes** (30 slots each) stored in `Ark/Bank/<id>.json`: one
  file per box (about 10 KB). With cloud sync, two devices touching different boxes
  never conflict.
- Each Pokémon is stored **as it was in its game** (`.pk4`, `.pk7`, `.pk9`…); the
  Bank converts nothing on the way in.
- **Bring from a save**: pick the save, the Pokémon (or arrive from a box's
  *multi-select* with **Bank**), the Bank box, and **move** or **copy**. Moving
  makes a new copy of the save without those Pokémon; copying leaves it as it was.
- **Send to a save**: same [transfer](transferir.md) rules and legality validator as batch
  transfer. The preview tells you, Pokémon by Pokémon, where it will go or why it
  cannot (illegal, item that would be lost, no room, not in that game…).
- What **adds** is written first and what **removes** after: if something fails
  halfway a Pokémon ends up duplicated, never lost. A deleted box is moved to
  `_cuarentena/eliminados/`. On a network folder the Bank is read-only.

## Linked variants

The same Pokémon (same PID or encryption constant + original trainer + TID/SID)
present in several saves and in the Bank is shown **once, with its versions**.
**Update the other versions** copies what the most advanced one gained: level and
experience, EVs, ribbons and contest stats (Gen 3/4), with a preview. It only
applies when the result stays legal and **never toward an older generation** if it
would make it illegal. Gen 1 and 2 have no PID and are not linked.

## Living Dex with what you have

Pick a target save and a starting box: the app proposes a plan that **moves only
your real Pokémon** (from the Bank and other saves) into the target boxes in
Pokédex order, uses 2.5's **trade evolution** where needed and **lists the missing
ones** (or those that do not fit). It creates nothing and writes nothing until you
tap **Review and apply** and confirm; then new copies of the target and of every
source that changes are made.

## Hall of Fame

A **read-only** timeline of the champion teams of all your saves, with sprites,
date and trainer. Read from Gen 3 (Ruby/Sapphire/Emerald and FireRed/LeafGreen: no
date) and Gen 6 (X/Y and Omega Ruby/Alpha Sapphire: date and trainer). Gen 4, 5, 7,
8 and 9 are not read: there is no reliable source for their format.
