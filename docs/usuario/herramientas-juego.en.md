# Game tools: eggs, RNG, QR, Nuzlocke and events

Five tools that work on an open save. Unless stated otherwise they **write nothing
until you save**: they go through the save's draft (undoable) and are saved as a
**new copy in the Ark**; the original is never touched. Every Pokémon they create
or change is checked with the legality validator (and, in the tests, with PKHeX:
0 invalid).

<p>
  <img src="../screenshots/en/v28-1-guarderia.png" width="180" alt="Day Care and eggs">
  <img src="../screenshots/en/v28-2-rng.png" width="180" alt="RNG: nature and PID">
  <img src="../screenshots/en/v28-3-qr.png" width="180" alt="Share a team by QR">
  <img src="../screenshots/en/v28-4-nuzlocke.png" width="180" alt="Nuzlocke">
  <img src="../screenshots/en/v28-5-eventos.png" width="180" alt="World events">
</p>

## Day Care and eggs

*Save tools → Day Care and eggs* (Gen 3 to 9, except Let's Go, Legends: Arceus and
Z-A).

1. Pick **two Pokémon from the save** as parents. The app tells you whether they can
   breed (same egg group, male and female or a Ditto, no *Undiscovered* group) and,
   if not, why.
2. **Make an egg** builds the baby with that game's inheritance rules: the
   **nature** from an Everstone, **3 inherited IVs** (5 with the Destiny Knot from
   Gen 4, and one fixed stat with Power items), the mother's **Ball** (Gen 6+), the
   mother's **ability** (Gen 5+) and **one egg move** (from the male in Gen 3–5; from
   either parent from Gen 6). The egg comes from a **real egg encounter** of the
   game, so it is legal.
3. **Put the egg in the party** (or the first free box slot) leaves it unhatched;
   **Hatch now** gives the hatched Pokémon.

Limits: incense babies (Azurill, Munchlax, Happiny…) need a parent holding their
incense (Gen 3–7); Phione/Manaphy are not generated; and only **one** egg move is
inherited (with more, PKHeX requires a breeding chain that cannot be checked). Parents
are picked from the save: the save's day care is not read.

## RNG: nature and PID

*Editor of a Gen 3 or 4 Pokémon → RNG.* Shows the **PID**, the generator's
**method** (1, 2 or 4), the **seed** it came from, and the IVs. To **change the nature
keeping shininess** it searches for another **real PID of the same method** with the
same shininess, gender and ability. Natures that are not possible are struck out,
with the reason.

- A Pokémon that **hatched from an egg** follows no method: the PID is free and the IVs
  **do not change**.
- With a method (Gen 3 wild and static; Gen 4 static and gifts), the IVs come from the
  frames after the PID, so they **change** (the seed with the most similar IVs is
  chosen). The screen shows before and after.
- **Gen 4 wild** Pokémon are left out: PKHeX checks that the frame fits the encounter's
  slot and level, which cannot be reproduced.

## Teams by QR

In *Competitive → My teams*, a team's menu has **Share as QR** and the app bar has
**Scan a QR**. The QR carries the team's **Showdown text** (long ones are compressed
with the `PKARK1:` prefix).

- **Android and iOS**: scan with the camera (the permission is asked only when you open
  the scanner).
- **Desktop**: there is no camera; pick an **image** with the code.
- A scanned team is saved to **My teams**; and *Create from a set* has a **QR** tab that
  feeds it straight into the set builder.

## Nuzlocke and where to catch

*Save tools → Nuzlocke and where to catch.*

- **Encounters**: reads the save (Gen 3 to 7) and shows the **first Pokémon caught at
  each place** from its met location, and the places **with no encounter yet**. You
  choose a **fainted box**: whatever is in it counts as fainted. That choice is saved in
  `Nuzlocke/` in the Ark (one small file per save, no personal data in the name). The
  save is not modified.
- **Where to catch**: search a species to see routes, encounter type (wild, static,
  gift, trade, raid) and levels in that game, from the same tables the legalizer uses.
  If the species does not appear by itself it says which pre-evolution to catch. Finer
  detail (grass, surf, rods) is not in the tables yet.

## World events

*Save tools → World events.* Each action changes flags and constants with the name
PKHeX gives them; if the save does not have them under that name, the action is not
offered. None of this creates Pokémon.

- **Internal clock** (Ruby/Sapphire/Emerald): if the cartridge battery ran dry, it
  enables the game's own clock reset (the "Reset RTC" flag and constant); then, in the
  game, hold Up + Select + B on the title screen.
- **Roaming legendaries** (Gen 4: Diamond/Pearl, Platinum, HeartGold/SoulSilver): species,
  level, HP, PID and whether it already roams. Read-only; the map shows as a number.
- **Fixed encounters you can repeat** (Emerald and FireRed/LeafGreen): they appear on the
  map again (Kyogre, Groudon, Rayquaza, Regirock, Lugia, Ho-Oh, the legendary birds,
  Mewtwo, the Snorlax…) by clearing the "don't spawn" flag.
- **Official events**: Eon Ticket (Ruby/Sapphire/Emerald), Aurora and Mystic Ticket
  (Emerald, FireRed/LeafGreen) and GS Ball (Crystal): the item goes to Key Items and the
  game counts it as received.

Not offered (no reliable source for the format): Gen 3 roamers, Gen 4 and Ruby/Sapphire
fixed encounters, and the Old Sea Map.
