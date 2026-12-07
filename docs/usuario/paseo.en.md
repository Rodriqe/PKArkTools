# PokéWalker (Walk): the Pokéwalker for HeartGold and SoulSilver

*Versión en español: [paseo.md](paseo.md).*

**PokéWalker** (walks, “Paseo” in Spanish) is the Pokéwalker inside PKArkTools. **It only works with Pokémon HeartGold and SoulSilver saves** (the screen reminds you at the top). You choose a
**HeartGold or SoulSilver** save from the Ark, a Pokémon and a route; you walk
with your phone; you spend the watts on the **Poké Radar** and on the **item
search**; and when you return, a **new copy** of the save is written with the
updated Pokémon, what you caught and the items. Routes, species, levels and
moves are those of the original Pokéwalker.


![PokéWalker: new walk, walk and summary](../screenshots/v2.4/phone_01_new_walk.png) ![](../screenshots/v2.4/phone_02_walk.png) ![](../screenshots/v2.4/phone_03_summary.png)

* **Where it is:** it is not a side-menu section. It opens from the
  **🚶 PokéWalker** button at the top right of the **Ark** header, on every
  platform (phone, tablet and desktop), and from the **PokéWalker** button in the
  tools of an HGSS save copy, which starts the walk with that copy.
* It **does not connect to a physical Pokéwalker** (it uses infrared, which
  current phones lack). It is an equivalent walk, not a link to the device.
* On **Mac, Windows and Linux** steps are not counted: there you can view,
  follow and deliver a walk (for example one started on your phone; the Ark syncs
  it). To walk, start the walk on iPhone/iPad or Android.

## How to use it

1. **New walk.** Choose the **save** (its latest copy by default; “Other copy”
   lets you pick an older one), the **Pokémon** (party or boxes) and the
   **route**. Locked routes are dimmed with what they require. Only HGSS saves
   can go for a walk; the Pokémon is taken from the Ark copy and **the original
   save and its copies are never modified**.
2. **Step permission.** Only the first time you start a walk, and only to
   *read* your steps (see [Permissions](#permissions-and-privacy)). If you deny
   it, no walk is created, you see a clear message on how to grant it and you can
   retry; the rest of the app stays exactly as it was.
3. **Walk.** The walk screen shows an LCD with the Pokémon, the **steps**, the
   **watts** (1 W per 20 steps), the steps to the next watt, the **EXP** earned
   (1 per step, up to the next level), the captures (max. 3) and items (max. 3).
   The app does not need to be open: when you come back it adds the steps your
   phone counted.
4. **Poké Radar (10 W).** Four patches of grass appear and one rustles (with 1–3
   “!”). Tap it: a Pokémon from the route appears. The battle is the Pokéwalker's:
   4 HP each and three actions —**Attack**, **Evade** and **Throw Poké Ball**—.
   Tapping another patch scares the Pokémon away (the watts are already spent).
5. **Find items (3 W).** 6 patches, one hidden item and 2 tries; after the first
   miss you get a “near / far” hint.
6. **Return to the save.** The summary shows the Pokémon's level, EXP and
   friendship, **where the captures will go (Box n)**, which pocket each item
   goes to, the watts added and the legality of each capture. **Save a new copy
   in the Ark** writes the copy through the Ark's normal path (history; the
   previous one stays). Then export it to your console or emulator as usual.

If something does not fit, **nothing is written** and the reason is explained: no
free slots in the PC boxes for the captures, no room in an item's pocket, the
Pokémon is no longer in the copy, the copy belongs to another trainer or is
damaged. Make room with the [editor](editor.md) and try again.

## Pokéwalker rules reproduced

| Rule | Value |
|---|---|
| Watts | 1 W per 20 steps (max. 99,999 in the save) |
| Poké Radar / item search | 10 W / 3 W |
| EXP | 1 per step up to the next level (the excess is lost: at most one level per walk); no moves learned, no evolution |
| Friendship | +1 with 5,000 steps or more, plus the Gen 4 level-up gain (+5 / +3 / +2) if it levels up |
| Limits per walk | 3 captures and 3 items |
| Which Pokémon | From each group A/B/C (2 species each) the game picks 1 at the start. With the Radar, group A appears if you have enough steps and `rand < weight`; else B with the same condition; else C (always) |
| Which items | Of the route's 10, from most to fewest steps, with a fresh `rand` per item (weight); the last one always |
| Advantageous type | If the walking Pokémon has one of the route's 3 advantageous types, Pokémon need 25 % fewer steps (items do not) |
| Radar battle | 4 HP each; the wild Pokémon attacks/evades/flees by mood (Start 45/35/20 %, Hit 40/30/30, Critical 50/40/10, Counter 60/30/10, Staredown 20/30/50) |
| Catching | Three shake checks in a row at 56 % (4 HP), 66 % (3), 79 % (2), 97 % (1): ≈17.6 %, 28.8 %, 49.3 % and 91.3 % |
| Route unlocks | By watts (0, 0, 50, 200, 500, 1,000, 2,000, 3,000 and, with the National Pokédex, 5,000 … 100,000 W) or by event; routes already unlocked in the save are honoured |

**Event** routes (Beyond the Sea, Night Sky's Edge, Yellow Forest, Rally,
Sightseeing, Winner's Path and Amity Meadow) can only be used if the save already
has them unlocked. Watts are compared **accumulated**: the larger of the save's
watts and what its total steps add up to (one route needs 100,000 W and the save
caps at 99,999).

### What it does not do (what is left)

* No random walking events from the physical device (items and Pokémon that
  “appear on their own”): items and Pokémon only come from the Poké Radar and the
  item search.
* It does not link to a real Pokéwalker or do “joint adventures” between two.
* Optional **notifications** when there are watts or the walk ends: **left for a
  later release**; no notification is sent.
* French, Italian, German and Korean saves get what is caught in English (species
  names exist only in Spanish, English and Japanese); the Pokéwalker does not tie
  captures to the save's language.

## What is stored and where

* Each walk is a readable JSON in the Ark's **`Pokewalker/`** folder (not a save:
  the Ark does not index it as one). It holds the save's identity, the Pokémon
  (its full bytes), the route, the start time, steps, watts spent, captures and
  items. It syncs with the Ark like `Competitive/` and `RibbonHunter/`, so you can
  follow and deliver a walk from another device.
* Walks are **never deleted**: a delivered one stays as history. Writes are atomic
  and verified by reading them back.
* If the Ark is on a **network folder**, Walk is read-only (like the whole Ark): a
  walk cannot be started or saved.
* The save receives: the walking Pokémon updated in its slot, captures in the
  first free box slots, items in their pocket, **watts and total steps** (the
  fields the game uses), unlocked routes, and the captured Pokémon are registered
  in the Pokédex.

## What you catch is legal

Captured Pokémon are created the way the game creates them on receiving them from
the Pokéwalker: **Poké Ball**, met location **Pokéwalker**, the route's level and
moves (including the special ones), base friendship, the save's **OT, TID and
SID**, the route's fixed gender, a **PID that is never shiny**
(`PokewalkerRNG.GetPID`) and IVs from two `rand()` of a time seed (no “Stroll”).
The walking Pokémon keeps everything, with EXP/level/friendship updated. The tests
(`packages/pkcore/test/pokewalker_oracle_test.dart`,
`tool/check_pokewalker_pkhex.sh`) run **every** Pokémon through the PKHeX oracle:
27 routes × 6 slots × 3 trainers and 56 walks with 84 captures, **0 invalid**.

## Permissions and privacy

Only steps are **read**. Nothing is ever written to Health, no other permission is
requested and nothing is sent anywhere. The permission is requested only when you
start the first walk (with an explanation before the system prompt), never when
the app opens.

| Platform | How steps are counted | Permission |
|---|---|---|
| iPhone / iPad | **HealthKit**, reading `stepCount` since the walk started (iPhone and Apple Watch without double counting) | “Health” → Steps (read-only). `NSHealthShareUsageDescription` in Spanish and English and the HealthKit capability. iOS does not say if you denied a read: if steps do not go up, check Health → Sharing → Apps → PKArkTools |
| Android | The phone's **step counter** (`TYPE_STEP_COUNTER`), which counts while the app is closed; on return the increase is added (if the phone reboots mid-walk, only the steps between the last read and the reboot are lost) | “Physical activity” (`ACTIVITY_RECOGNITION`, Android 10+) |
| Mac / Windows / Linux | Do not count steps | None |

**Why the step counter rather than Health Connect on Android**: it needs no extra
app (on Android 13 and earlier Health Connect is a separate app), no account and no
store health declarations; it is a single permission, works offline and is the same
data any pedometer sees. Downsides: a phone without a pedometer cannot count steps
(the app says so) and steps from before the walk started cannot be recovered.

## Data sources

* **PKHeX.Core** (GPL-3.0): species, levels, gender and moves of every slot of
  every route (`encounter_walker4.pkl`, the same resource PKHeX uses to validate
  captures), route names, base friendship, and the PID, seeds and save fields
  (`PokewalkerRNG`, `EncounterStatic4Pokewalker`, `SAV4HGSS`).
* **“Pokéwalker Information” by Altissimo1** (GPL-3.0, repository
  `Altissimo1/altissimo1.github.io`, commit 2203b855): watts to unlock each route,
  advantageous types, and steps and weights of every Pokémon and item.
* **“Pokéwalker Battle Mechanics” by The Cave of Dragonflies** (Poké Radar battle
  and catch odds) and **Bulbapedia** (watts, EXP, friendship and limits), as
  documentation of the rules (no code or text copied).

Tables are generated by `tool/gen_pokewalker_data.py` (header lists the sources)
into `packages/pkcore/lib/src/data/generated/pokewalker_data.dart`. See also
[Licences](../licencias.md).
