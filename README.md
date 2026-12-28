<p align="center">
  <img src="apps/pkarktools/assets/branding/logo_256.png" width="160" alt="PKArkTools logo">
</p>

<h1 align="center">PKArkTools</h1>

<p align="center">
  <b>The Ark for your game saves: versioned backups, a reader and an editor for every generation, on every device.</b>
</p>

<p align="center">
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools.apk"><img src="https://img.shields.io/badge/Android-APK-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Download for Android (APK)"></a>
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-windows-setup.exe"><img src="https://img.shields.io/badge/Windows-installer-0078D4?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (installer)"></a>
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-macos.dmg"><img src="https://img.shields.io/badge/macOS-DMG-111111?style=for-the-badge&logo=apple&logoColor=white" alt="Download for macOS (DMG)"></a>
  <a href="https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-linux-x64.tar.gz"><img src="https://img.shields.io/badge/Linux-tar.gz-FCC624?style=for-the-badge&logo=linux&logoColor=black" alt="Download for Linux (tar.gz)"></a>
  <a href="docs/usuario/instalar.md#iphone-y-ipad-con-altstore"><img src="https://img.shields.io/badge/iPhone%20%2F%20iPad-AltStore-0A84FF?style=for-the-badge&logo=apple&logoColor=white" alt="Install on iPhone / iPad with AltStore (.ipa)"></a>
</p>

<p align="center">
  <b>⬇ <a href="https://rodriqe.github.io/PKArkTools/">Download page</a></b> (detects your device) · <a href="https://github.com/Rodriqe/PKArkTools/releases">All releases</a> · <a href="docs/usuario/instalar.md#iphone-y-ipad-con-altstore">iPhone / iPad install guide</a> · <a href="#install">Install notes</a>
</p>

<p align="center">
  <a href="docs/media/pkarktools-demo.mp4"><img src="docs/media/pkarktools-demo.webp" width="600" alt="Animated preview: the Ark, boxes, Dex, Living Dex, ribbons and the Competitive tools"></a><br>
  <sub>▶ <a href="docs/media/pkarktools-demo.mp4">Watch the full demo (52 s, MP4)</a> · <a href="#demo">what it shows</a></sub>
</p>

<p align="center">
  <a href="https://github.com/Rodriqe/PKArkTools/actions/workflows/ci.yml"><img src="https://github.com/Rodriqe/PKArkTools/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-lightgrey" alt="Platforms">
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter" alt="Flutter 3.47"></a>
</p>

<p align="center">
  <b>English</b> · <a href="README.es.md">Español</a>
</p>

> [!IMPORTANT]
> **Disclaimer.** PKArkTools is an unofficial, non-commercial **fan project**.
> **PKArkTools is not affiliated with Nintendo, The Pokémon Company or Game
> Freak**, nor endorsed or sponsored by them or Creatures Inc. Pokémon and all related names are
> trademarks of their respective owners. The app and this repository include
> **no ROMs, BIOS, console keys or sprites** (icons are optionally downloaded
> on demand, see [Icons](docs/usuario/iconos.md)). Use it **only with your own
> saves**, made from games you own.

<p align="center">
  <img src="docs/screenshots/v2/mac_02_arca_colores.png" width="100%" alt="The Ark on macOS">
</p>

## What is it?

Every save you import goes into **the Ark** (*el Arca*): a folder **you**
choose, where each copy is stored **immutable and versioned**, next to a
readable `.json` with its game, trainer, date and SHA-256. The original file
is never touched. From there you can browse the history of each playthrough,
compare copies, read and edit everything inside a save, and export a verified
file back to your console or emulator.

No accounts, no servers, no telemetry: put the Ark in iCloud Drive, Google
Drive, OneDrive, Dropbox or Syncthing and all your devices share it.

## New in 2.6

- **Combat › TCG**: Combat now has a **Champions / TCG** switch (Champions is Combat as it always was). **TCG** shows the Pokémon Trading Card Game in the current Standard format: the **Top** most played decks of the recent tournaments with their win rate and usage, the **Winners** of each tournament, the full list of every deck with its cards, any card in large size with its attacks, text and real energy symbols, and **Copy list** to import the list into Pokémon TCG Live. Refreshed daily from Limitless and TCGdex. [Guide (Spanish)](docs/usuario/competitivo.md#tcg-jcc-pokémon) · [data and sources](docs/datos-tcg.md).

| Top decks | Deck list |
|---|---|
| <img src="docs/screenshots/en/v29-1-tcg-top.png" alt="Combat › TCG: the most played decks with their win rate and usage"> | <img src="docs/screenshots/en/v29-2-tcg-mazo.png" alt="A deck list: Pokémon, Trainer and Energy cards with their copies"> |

## New in 2.5

- **Everyday editing**: select several Pokémon at once (long-press, or Shift/Cmd/Ctrl + click) to move, duplicate, send to another save, export to Showdown, sort, release or evolve them; trade evolutions, bag presets and gym badges. [Guide](docs/usuario/editor.md).
- **Legalize in one tap**: fixes a Pokémon with a real encounter of the save's game, shows *before / after* and saves a new copy; **Create from a Showdown set** builds a legal Pokémon from pasted text. [Guide](docs/usuario/legalizar.en.md).
- **Your collection**: a Pokémon Bank with unlimited named boxes, linked variants, a Living Dex with what you have and the Hall of Fame, from the **Collection** button in the Ark header. [Guide](docs/usuario/coleccion.en.md).
- **Game tools**: Day Care and eggs, RNG, teams by QR, Nuzlocke and *Where to catch*, and world events. [Guide](docs/usuario/herramientas-juego.en.md).
- A smoother app: launch animation, fade and slide navigation and no empty screens.

<p align="center"><img src="docs/screenshots/en/v25-arca-header.png" width="100%" alt="The Ark with the new header: Collection, PokéWalker and Import"></p>

| Batch editing | Legalize (before / after) | Create from a set |
|---|---|---|
| <img src="docs/screenshots/en/v25-1-seleccion.png" alt="Batch editing: four Pokémon selected, with the action bar"> | <img src="docs/screenshots/en/v26-2-antes-despues.png" alt="Legalize: what is kept and what changes, before saving"> | <img src="docs/screenshots/en/v26-4-set.png" alt="Create from a Showdown set, with a legal check"> |

| Bank | Day Care and eggs | Nuzlocke |
|---|---|---|
| <img src="docs/screenshots/en/v27-1-banco.png" alt="Bank: named boxes inside the Ark"> | <img src="docs/screenshots/en/v28-1-guarderia.png" alt="Day Care: a legal egg from two parents"> | <img src="docs/screenshots/en/v28-4-nuzlocke.png" alt="Nuzlocke: encounters and the fainted box"> |

## New in 2.4

- **PokéWalker (HeartGold / SoulSilver)**: the Pokéwalker on your phone. Pick a HGSS save from the Ark, a Pokémon and a route, walk, spend the watts on the Poké Radar and the item search, and when you return a **new copy** of the save is written with the updated Pokémon, captures and items. Opens from the **PokéWalker** button in the Ark header. [Guide](docs/usuario/paseo.en.md).

<p align="center"><img src="docs/screenshots/v2.4/01_arca_header_pokewalker.png" width="100%" alt="The Ark with the PokéWalker button in the header"></p>

| New walk (HGSS only) | Walk in progress | Walk summary |
|---|---|---|
| <img src="docs/screenshots/v2.4/phone_01_new_walk.png" alt="New walk with the HeartGold/SoulSilver notice"> | <img src="docs/screenshots/v2.4/phone_02_walk.png" alt="Walk screen with steps, watts and captures"> | <img src="docs/screenshots/v2.4/phone_03_summary.png" alt="Walk summary: Pokémon, captures and items"> |

## New in 2.3

- **Competitive › Top**: the 50 most used Pokémon and 20 Top 8 teams of the current regulation (Smogon usage stats, Limitless VGC), refreshed daily; send any of them to the damage calc, the stat calc or *My teams*.
- **Stat calculator**: 0–32 sliders per stat (haptic notches on phones), editable point numbers, and spread targets (outspeed, survive, KO).
- **Origin symbol chips** in the editor, **Living Dex in Colosseum and XD**, and clearer event / Shadow / shiny badges on box slots.
- **2.3.1–2.3.5**: team rows show item, ability, nature and typed move chips; the member editor adds the item description, the *Points 66/66 · 0 left* cap note and **Suggested sets** role buttons (from tournament or Smogon usage); item pickers and damage-calc cards show item descriptions; the Top uses tournament usage (Limitless) early in a new regulation; Greninja's Battle Bond form has its icon in the Dex.
- **2.3.6–2.3.7**: correct icons for regional and special forms (Hisuian, Alolan, Megas…), mega stone icons in item pickers, and the Mega ability shown as *Base → Mega (Mega)* in the team list and editor.

| Top | Stat sliders and targets | Team coverage |
|---|---|---|
| <img src="docs/screenshots/v2.3/01_top.png" alt="Top"> | <img src="docs/screenshots/v2.3/02_stats_sliders_targets.png" alt="Stat calculator"> | <img src="docs/screenshots/v2.3/04_team_coverage.png" alt="Coverage"> |
| **Speed order** | **Ribbon tracking** | **Global search** |
| <img src="docs/screenshots/v2.3/05_speed_order.png" alt="Speed order"> | <img src="docs/screenshots/v2.3/06_ribbon_tracking.png" alt="Ribbon tracking"> | <img src="docs/screenshots/v2.3/08_global_search.png" alt="Global search"> |
| **Route** | **Combined Dex** | **Editor origin chips** |
| <img src="docs/screenshots/v2.3/07_ribbon_route.png" alt="Route"> | <img src="docs/screenshots/v2.3/09_dex_all_saves.png" alt="Combined Dex"> | <img src="docs/screenshots/v2.3/12_editor_origin_chips.png" alt="Origin chips"> |
| **Box marks** | **Living Dex in Colosseum** | **On a phone** |
| <img src="docs/screenshots/v2.3/10_box_marks_shiny.png" alt="Box marks"> | <img src="docs/screenshots/v2.3/13_living_dex_colosseum.png" alt="Living Dex Colosseum"> | <img src="docs/screenshots/v2.3/phone_02_stats_sliders.png" alt="Phone stats"> <img src="docs/screenshots/v2.3/phone_01_top.png" alt="Phone top"> |


| Team list | Member editor | Damage calc with items |
|---|---|---|
| <img src="docs/screenshots/v2.3.5/01_team_list.png" alt="Team list with items and typed moves"> | <img src="docs/screenshots/v2.3.5/02_member_editor.png" alt="Member editor: item description, points cap and suggested sets"> | <img src="docs/screenshots/v2.3.5/04_damage_calculator.png" alt="Damage calculator with item names and descriptions"> |
| **Top from tournaments** | **Greninja Battle Bond** | **Phone: team, editor, item picker** |
| <img src="docs/screenshots/v2.3.5/05_top_tournaments.png" alt="Top: usage in M-D tournaments (Limitless)"> | <img src="docs/screenshots/v2.3.5/06_dex_greninja_bond.png" alt="Dex: Greninja with its Battle Bond form"> | <img src="docs/screenshots/v2.3.5/phone_01_team_list.png" width="32%" alt="Phone team list"> <img src="docs/screenshots/v2.3.5/phone_02_member_editor.png" width="32%" alt="Phone member editor"> <img src="docs/screenshots/v2.3.5/phone_03_item_picker.png" width="32%" alt="Phone item picker"> |

## New in 2.2

- **Ribbon tracking**: Ribbon Hunter → *My tracking* follows your own Pokémon across saves and transfers, with a ribbon grid, a route through the games and the next ribbon to get.
- **Competitive**: team coverage and weaknesses, and a speed order (level 50, Scarf, Tailwind, Trick Room).
- **Ark**: global search across every save (species, shiny, level, item, ribbon, game, event, Shadow) and an "All my saves" combined Pokédex.
- **Event Pokémon** are marked in green when a real distribution matches; the Shadow mark is now a black flame; ability descriptions in Spanish.

## New in 2.1: Competitive (Pokémon Champions)

<p align="center">
  <img src="docs/screenshots/v2.1/04_damage_calculator.png" width="100%" alt="Damage calculator: Garchomp's Draco Meteor against Incineroar, with the 16 rolls and the KO chance">
</p>

**A Competitive tab for Pokémon Champions**, always on the regulation in
force (it updates itself; no selector). The **damage calculator** gives the
damage range, the 16 rolls, the **KO chance** and the usual one-line text,
for doubles or singles with weather, terrain, screens, crits, spread moves,
Helping Hand, stat stages and status; it is ported from Pokémon Showdown's
Champions mod and matches it **roll for roll** in 317 reference cases. The
**stat calculator** uses Champions' rules (level 50, Stat Points, Megas) and
can load a Pokémon from your saves or a Showdown set. **My teams** keeps your
teams in your Ark under `Competitive/Teams/`, checked against the format's
rules, with Showdown and `.json` export. The **Official format** screen lives
here too. [Competitive guide (Spanish)](docs/usuario/competitivo.md).

| Competitive | Champions stats | My teams |
|---|---|---|
| <img src="docs/screenshots/v2.1/01_competitive.png" alt="Competitive tab"> | <img src="docs/screenshots/v2.1/03_champions_stats.png" alt="Champions stat calculator with Stat Points"> | <img src="docs/screenshots/v2.1/05_my_teams.png" alt="My teams stored in the Ark"> |

Also in 2.1: **Shadow Pokémon** in Colosseum and XD saves show a purple mark
in the party and boxes ([screenshot](docs/screenshots/v2.1/06_shadow_mark.png)),
every release ships an **`.ipa` for AltStore**, the Champions data comes from
the game's **official sources**, and the classic stat calculator left the
editor. On phones, **Activity** moved to a button in the Ark header.

## New in 2.0

<p align="center">
  <img src="docs/screenshots/v2.0/07_transfer.png" width="100%" alt="Transfer Pokémon from Ultra Sun to Scarlet, with the HOME notice and the Take it to Alola option">
</p>

**Transfer Pokémon between saves.** A "local HOME": move (default) or copy
Pokémon from one save in the Ark to another, even across generations,
following the real rules of the Time Capsule, Pal Park, Poké Transfer, Poké
Transporter, Pokémon Bank and Pokémon HOME, with a preview of what changes and
the legality at the destination (every hop is validated against PKHeX). The
app can only guarantee continuity **up to Alola** (Gen 7): beyond that, the
HOME tracker is generated locally by the app, not by HOME's servers, so we
recommend not uploading those Pokémon to HOME. The recommended route to
Switch: transfer with the app to Sun/Moon or Ultra Sun/Ultra Moon (**Take it
to Alola and continue with Bank/HOME**), then use the official Pokémon Bank →
Pokémon HOME. A **HOME clone detector** (Settings) finds Pokémon that share a
tracker. [Transfer guide (Spanish)](docs/usuario/transferir.md).

| Events | Create from an event | Living Dex |
|---|---|---|
| <img src="docs/screenshots/v2.0/01_events_explorer.png" alt="Mystery Gift event explorer"> | <img src="docs/screenshots/v2.0/02_create_from_event.png" alt="Create Zeraora from its HOME gift"> | <img src="docs/screenshots/v2.0/06_living_dex_summary.png" alt="Living Dex summary: what was not generated and why"> |

**Mystery Gift events and the Living Dex.** PKHeX's whole event database
(2922 gifts, Gen 3 to 9) with filters by game, generation, year, region,
language, shiny and distribution; create any event Pokémon in a compatible
save with your trainer data (0 invalid out of 5830 in PKHeX) and receive
WC6/WC7 cards in the game's tray. **Generate a Living Dex in this save**:
normal or shiny, one legal Pokémon of every species and form from a real
encounter of that version, with your OT/ID, a warning before overwriting the
boxes and a summary of the forms left out and why (0 invalid out of 16938 in
PKHeX). Event and Living Dex Pokémon survive transfers.
[Events](docs/usuario/eventos.md) · [Living Dex](docs/usuario/living-dex.md).

| Official format | Share card |
|---|---|
| <img src="docs/screenshots/v2.0/08_official_format.png" alt="Official format: Pokémon Champions regulation"> | <img src="docs/screenshots/v2.0/11_share_card.png" alt="Share card"> |

**Tools.** Import and export **Pokémon Showdown** text, **sort boxes** (Dex, type, generation, living
dex, level, shiny) with a preview and one undo and a **share card** image.
[Tools guide](docs/usuario/herramientas.md).

**Shadow Pokémon** in Colosseum and XD: create them as the game would snag
them (PID/IV from the GameCube RNG respecting team locks), change the heart
gauge, purify or revert them. **macOS** builds are signed with Developer ID
and notarized by Apple.

## New in 1.1: Ribbon Hunter

<p align="center">
  <img src="docs/screenshots/ribbons/03_guide_bulbasaur.png" width="100%" alt="Ribbon Hunter: Bulbasaur's route from FireRed/LeafGreen to Scarlet/Violet">
</p>

A **ribbon guide for every species**: pick any Pokémon (species and form) and
see **every ribbon a single specimen can earn**, game by game, from its oldest
possible origin (Pokémon XD and Colosseum included) to Scarlet/Violet (the
route to make it a **Ribbon Master**): how to
get each one in a line, its requirement, when to transfer (Pal Park, Bank and
HOME are one-way), when a regional form appears, what isn't available today
(events, closed online services) and which marks it can carry. A **ranking by
tiers** groups the species by the most ribbons they can earn (open a tier to
see them all),
your own specimens show what they're still missing, and the guide can be
copied as text for forums or saved as an image. Every species/form's route is
checked against PKHeX's ribbon verifier: **0 contradictions** across 1333
species and forms. [Ribbon Hunter guide](docs/usuario/ribbon-hunter.md).

## New in 1.1: GameCube, Nintendo 64 and Wii games

<p align="center">
  <img src="docs/screenshots/gamecube/03_xd_shadow_pokemon.png" width="100%" alt="Pokémon XD: a Shadow Pokémon with its shadow ID and heart gauge">
</p>

**Pokémon Colosseum** and **Pokémon XD: Gale of Darkness** (`.gci` from
Dolphin or whole Memory Card images) are read and written with their Shadow
Pokémon (shadow ID, heart gauge, *Mark as purified* with the National
Ribbon), Strategy Memo and bag. The storage games join them: **Pokémon
Stadium** and **Stadium 2** (N64), **Pokémon Box: Ruby & Sapphire**
(GameCube), **Pokémon Battle Revolution** and **My Pokémon Ranch** (Wii).
Every specimen in them shows up in the Dex and in Ribbon Hunter's "Your
specimens": a purified Pokémon already counts its National Ribbon. How to
export each save: [import guide](docs/usuario/importar.md); known limits:
[formats](docs/formatos.md#limitaciones-conocidas).

## New in 1.0: the Dex

<p align="center">
  <img src="docs/screenshots/dex/02_species_charizard.png" width="100%" alt="Dex: Charizard with its Mega Evolutions and Gigantamax unlocked">
</p>

A **global Pokédex of all your saves**: the 1025 species fill in with
everything registered or caught in any game of the Ark (silhouette, seen,
caught, ✦ shiny). Each species has an objective data sheet (types, base
stats, abilities, gender ratio, evolution methods, forms, games), where you
have seen or caught it, and **every specimen you own**, one tap away from its
box. **Mega Evolutions, Gigantamax, Primal Reversion and Ultra Necrozma**
unlock — normal and shiny separately — only with a specimen that enables them
in a game where they exist (a shiny Charizard with the Gigantamax Factor in
Sword unlocks shiny Gigantamax Charizard). Progress by generation, region and
game, filters, search and an optional **living dex**. Indexed in the
background and cached, it opens instantly. [Dex guide](docs/usuario/dex.md).

## Features

**Ark and versioned backups**
* One folder per playthrough with the **latest version on top**, named the way
  the game expects (`main`, `SaveData.bin`, `Emerald.sav`…) and ready to copy
  back, plus a `historial/` of immutable copies (`date_time_hash.sav`),
  deduplicated by SHA-256 and verified on every read.
* Optional **game folders** that double as an inbox: drop a save in
  `PKArkTools/<Game>/` and it is filed under its trainer automatically.
* History per playthrough with origin (file, folder, editor, demo), notes and
  a "latest" marker; restore or export any copy; activity log.
* **Compare copies**: what changed between two snapshots — trainer, Pokémon
  added, removed, changed (field by field) or moved, inventory and Pokédex.
* Export / restore the whole Ark as a **zip** with a manifest.

**Your own folder, multi-device**
* The Ark lives in a folder you pick (or the app's local folder), with
  persistent access on every platform (security-scoped bookmarks on
  Apple, Storage Access Framework on Android).
* Several devices can write to the same synced folder: unique file names,
  conflict copies and cloud placeholders are detected, the index is rebuilt
  from the folder at any time (*Reindex*), and loose saves you copy in by hand
  are offered for adoption.

**Import from anywhere**
* Single files or whole folders (bulk import with a summary first): GB/GBA/DS
  emulators (raw `.sav`/`.srm`, DeSmuME `.dsv`, RTC footers), Switch emulators
  (Yuzu/Eden/Sudachi/Citron, Ryujinx) and their Android ports, Dolphin
  (`.gci` and Memory Card images for Colosseum/XD), cartridge dumps
  and **Checkpoint / JKSM** backups ([import guide](docs/usuario/importar.md)).
* Detection by content (size, structure, checksums), never by extension;
  ROMs, keys and other files are ignored without being opened.

**Reading — all generations**
* Every main-series game from Red/Blue to Legends: Z-A: trainer, party, boxes,
  play time, money, badges, checksum status.
* GameCube, N64 and Wii: Colosseum and XD (Shadow Pokémon, Strategy Memo),
  Stadium 1/2, Box: Ruby & Sapphire, Battle Revolution and My Pokémon Ranch.

**Editor**
* Draft with undo/redo; nothing is written until you **Save to the Ark**
  (a new copy) or **export** (re-read and verified before writing).
* **Pokémon**: species and form, nickname, level/EXP, nature (and mint), ability,
  held item, moves and PP, IVs/EVs (AVs, GVs) with presets, shiny (PID/EC
  regenerated), gender, friendship, Ball, OT/TID/SID, language, tera type;
  live stats.
* **Boxes** with drag & drop, **trainer**, **inventory**, **Pokédex** (seen /
  caught / gender / shiny / forms), **events** with names, **ribbons and
  marks**, **origin** (game, location, date, OT).
* Loose Pokémon files `.pk1` … `.pk9`, `.pb7`, `.pb8`, `.pa8`, `.pa9`.
* **Everyday editing and legalizing**: multi-select in the boxes (move, duplicate, send to another save, release, evolve), **Legalize** with a before/after screen and **Create from a Showdown set**.

**Events, Living Dex and transfers**
* Mystery Gift event explorer and **create from an event**; import and
  export cards; receive WC6/WC7 cards in the game's tray.
* **Living Dex** in the current save (normal or shiny).
* **Transfer Pokémon** between saves of any generation (move or copy),
  with a legality preview and a HOME clone detector.

**Tools**
* Pokémon Showdown import/export, box sorting and share card.
* **Competitive** tab for Pokémon Champions: Official format, stat calculator
  with Stat Points, damage calculator (exact against Showdown) and teams saved
  in the Ark.
* **Combat › TCG**: the Pokémon Trading Card Game in the current Standard
  format: top decks and tournament winners, every deck list with its cards,
  large card details and **Copy list** for Pokémon TCG Live.
* Shadow Pokémon for Colosseum and XD.
* **Your collection**: a Pokémon Bank, linked variants, a Living Dex with what you have and the Hall of Fame; **Game tools**: Day Care and eggs, RNG, teams by QR, Nuzlocke and world events.

**Legality**
* Warnings ported from PKHeX.Core's rules and encounter tables (moves, stats,
  abilities, Balls, shiny locks, encounter location and level), with
  explanations and "try to fix".

**Damaged saves**
* Checksum diagnosis per block and **repair checksums** on export
  ([guide](docs/usuario/reparar-checksums.md)).

**Look and feel**
* Species, item, Ball and ribbon **icons downloaded on demand** (optional,
  cached, resumable) — the only network access the app makes.
* Cards coloured **per game version** (pairs shown on a diagonal), light and
  dark themes, Spanish and English.

## Supported games

| Games | Platform | Read | Write | Extras |
|---|---|:-:|:-:|---|
| Red / Blue / Yellow (intl. & JP) | Game Boy | ✅ | ✅ | Pokédex, inventory + PC, raw events, `.pk1` |
| Gold / Silver / Crystal (intl., JP, KR) | Game Boy Color | ✅ | ✅ | Pokédex, named events, `.pk2` |
| Ruby / Sapphire, Emerald, FireRed / LeafGreen | GBA | ✅ | ✅ | Pokédex, events, ribbons, wild encounters, `.pk3` |
| Colosseum, XD: Gale of Darkness | GameCube | ✅ | ✅ | Shadow Pokémon, Strategy Memo, bag, encounters, `.gci` / Memory Card, `.ck3`/`.xk3` |
| Stadium, Stadium 2 | Nintendo 64 | ✅ | ✅ | boxes, registered teams (read-only), `.pk1`/`.sk2` |
| Box: Ruby & Sapphire | GameCube | ✅ | ✅ | 1500 storage slots, `.gci` / Memory Card |
| Battle Revolution, My Pokémon Ranch | Wii | ✅ | ✅ | party and boxes (BR), ranch boxes, `.bk4`/`.rk4` |
| Diamond / Pearl, Platinum, HeartGold / SoulSilver | DS | ✅ | ✅ | Pokédex + gender, events, ribbons, full encounter legality, `.pk4` |
| Black / White, Black 2 / White 2 | DS | ✅ | ✅ | Pokédex + gender/shiny, events, ribbons, encounters, `.pk5` |
| X / Y, Omega Ruby / Alpha Sapphire | 3DS | ✅ | ✅ | Pokédex with forms, events, ribbons, encounters, `.pk6` |
| Sun / Moon, Ultra Sun / Ultra Moon | 3DS | ✅ | ✅ + MemeCrypto | Pokédex, events, ribbons, encounters, `.pk7` |
| Let's Go, Pikachu! / Eevee! | Switch | ✅ | ✅ + AVs | Pokédex, events, `.pb7` |
| Sword / Shield | Switch | ✅ | ✅ | Galar + DLC Pokédex, named blocks, ribbons & marks, `.pk8` |
| Brilliant Diamond / Shining Pearl | Switch | ✅ | ✅ | Pokédex with forms, events, ribbons, `.pb8` |
| Legends: Arceus | Switch | ✅ | ✅ + GVs | Hisui Pokédex by form, named blocks, `.pa8` |
| Scarlet / Violet | Switch | ✅ | ✅ + tera type | Paldea, Kitakami, Blueberry Pokédex, `.pk9` |
| Legends: Z-A | Switch | ✅ | ✅ | Lumiose & Hyperspace Pokédex, `.pa9` |

New in 2.0, per game: **Living Dex** in every main-series game from Red/Blue
to Legends: Z-A; **create from an event** in Gen 3–9 (Let's Go, Legends:
Arceus and Z-A included); **transfer** between all of them along the real
routes (Colosseum/XD only send purified Pokémon; Z-A only receives); **Shadow
Pokémon** creation in Colosseum and XD.

Details, containers and known limits: [docs/formatos.md](docs/formatos.md).

## Demo

[**Watch the demo video**](docs/media/pkarktools-demo.mp4) (52 s, 1080p, no
audio), rendered offscreen with synthetic saves: the Ark with a colour for
every version and an open save, boxes with shiny, event and Shadow marks, the
editor with origin chips, global search and the combined Dex, the Living Dex
(Colosseum/XD included), ribbon tracking with its route, the Competitive tools
(Top 50, team cards, stat calculator, damage calculator, My teams with
coverage) and the end card. The animated preview above is the whole video,
sped up (15 fps).

The video is generated with `test/intro_video_test.dart` and
`tool/make_intro_video.sh` (see [Development](docs/desarrollo.md#vídeo-de-demostración)).

## Screenshots

| Desktop | | |
|---|---|---|
| <img src="docs/screenshots/ribbons/02_ranking.png" alt="Ribbon Hunter ranking by tiers"> | <img src="docs/screenshots/ribbons/04_guide_alolan_raichu.png" alt="Ribbon Hunter: Alolan Raichu"> | <img src="docs/screenshots/ribbons/06_guide_shadow_origin.png" alt="Ribbon Hunter: Shadow Pokémon origin"> |
| <img src="docs/screenshots/gamecube/02_xd_save.png" alt="Pokémon XD save"> | <img src="docs/screenshots/gamecube/06_ribbon_hunter_purified.png" alt="Ribbon Hunter: purified Colosseum specimen with the National Ribbon"> | <img src="docs/screenshots/storage/06_battle_revolution.png" alt="Pokémon Battle Revolution"> |
| <img src="docs/screenshots/dex/01_grid.png" alt="Dex grid"> | <img src="docs/screenshots/dex/03_locked_forms.png" alt="Dex: locked special forms"> | <img src="docs/screenshots/dex/05_progress.png" alt="Dex progress"> |
| <img src="docs/screenshots/v2/mac_03_arca_colores_pareja.png" alt="Ark with version colours"> | <img src="docs/screenshots/v2/mac_04_cajas_iconos.png" alt="Boxes"> | <img src="docs/screenshots/v2/mac_05_ficha_iconos.png" alt="Pokémon editor"> |
| <img src="docs/screenshots/v2/mac_07_cintas.png" alt="Ribbons"> | <img src="docs/screenshots/20_legalidad_detallada.png" alt="Legality"> | <img src="docs/screenshots/22_comparar_copias.png" alt="Compare copies"> |
| <img src="docs/screenshots/24_pokedex_switch.png" alt="Pokédex"> | <img src="docs/screenshots/21_importacion_masiva.png" alt="Bulk import"> | <img src="docs/screenshots/v2/mac_01_onboarding_logo.png" alt="Choose your folder"> |
| <img src="docs/screenshots/v2/mac_09_arca_filtros.png" alt="Ark filters"> | <img src="docs/screenshots/android/v2_09_filtros_hoja.png" alt="Android: filters sheet"> | <img src="docs/screenshots/ios/v2_pro_10_arca_filtrada.png" alt="iPhone: filtered Ark"> |

| iPhone | | | Android | | |
|---|---|---|---|---|---|
| <img src="docs/screenshots/ios/v2_pro_02_arca_colores.png" alt="iPhone: Ark"> | <img src="docs/screenshots/ios/v2_pro_05_ficha_iconos.png" alt="iPhone: Pokémon"> | <img src="docs/screenshots/ios/v2_pro_06_origen.png" alt="iPhone: origin"> | <img src="docs/screenshots/android/v2_02_arca_colores.png" alt="Android: Ark"> | <img src="docs/screenshots/android/v2_04_cajas_iconos.png" alt="Android: boxes"> | <img src="docs/screenshots/android/v2_07_cintas.png" alt="Android: ribbons"> |

| Android 2.0 | | | | | |
|---|---|---|---|---|---|
| <img src="docs/screenshots/android/v2.0_03_living_dex_button.png" alt="Android: living dex button"> | <img src="docs/screenshots/android/v2.0_06_living_dex_summary.png" alt="Android: living dex summary"> | <img src="docs/screenshots/android/v2.0_07_transfer.png" alt="Android: transfer"> | <img src="docs/screenshots/android/v2.0_02_create_from_event.png" alt="Android: create from event"> | <img src="docs/screenshots/android/v2.0_09_stat_calculator.png" alt="Android: stat calculator"> | <img src="docs/screenshots/android/v2.0_11_share_card.png" alt="Android: share card"> |

| App icon | |
|---|---|
| <img src="docs/screenshots/v2/mac_00_icono.png" width="160" alt="macOS icon"> | <img src="docs/screenshots/android/v2_09_lanzador.png" width="160" alt="Android launcher"> |

All screenshots use synthetic saves.

## Install

Quickest: the [download page](https://rodriqe.github.io/PKArkTools/) picks the
right file for your device. Or use the direct links below; they always point to
the [latest release](https://github.com/Rodriqe/PKArkTools/releases/latest)
([all releases](https://github.com/Rodriqe/PKArkTools/releases),
[changelog](CHANGELOG.md)).

| Platform | Download | How |
|---|---|---|
| Android | [`PKArkTools.apk`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools.apk) | Open it on the phone and allow installing from that source when Android asks. |
| macOS | [`PKArkTools-macos.dmg`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-macos.dmg) | Open it and drag PKArkTools to Applications. It is signed and notarized by Apple, so it opens with a double-click (if a build ever ships without notarization, the release notes say so: then **right-click → Open** the first time). The in-app updater uses [`PKArkTools-macos.zip`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-macos.zip). |
| iPhone / iPad | [`PKArkTools-ios.ipa`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-ios.ipa) | Installed with AltStore and your own Apple ID (it signs it; refresh every 7 days with a free Apple ID). Step by step: [docs/usuario/instalar.md](docs/usuario/instalar.md#iphone-y-ipad-con-altstore) (Spanish). Developers can also build it from source with Xcode (below). |
| Windows | [`PKArkTools-windows-setup.exe`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-windows-setup.exe) (installer) or [`PKArkTools-windows-x64.zip`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-windows-x64.zip) (portable) | Unzip the portable one and run `PKArkTools.exe`. It is not signed: if SmartScreen warns, click **More info → Run anyway**. |
| Linux | [`PKArkTools-linux-x64.tar.gz`](https://github.com/Rodriqe/PKArkTools/releases/latest/download/PKArkTools-linux-x64.tar.gz) | Extract it and run `PKArkTools/pkarktools` (GTK 3; the folder picker needs `zenity` or `kdialog`). |

Every release also keeps the versioned files (`PKArkTools-vX.Y.Z.apk`, …); the links above are
stable copies that never go stale.

Once installed, the app checks for new versions itself (**Settings › About**) and on
Android installs them after checking the APK signature.

> The Windows and Linux builds are produced and checked by CI only: nobody has
> tested them on a real PC yet. Reports are welcome in
> [Issues](https://github.com/Rodriqe/PKArkTools/issues).

## Build from source

Requires Flutter stable (3.47+). Then:

```bash
git clone https://github.com/Rodriqe/PKArkTools.git
cd PKArkTools
flutter pub get
tool/ci.sh                          # analysis, tests, doc links
cd apps/pkarktools
flutter run                         # or: flutter build apk | macos | ios | windows | linux
```

The repo is a Dart workspace: `packages/pkcore` (pure Dart core: detection,
reading, writing, legality) and `apps/pkarktools` (Flutter app). See
[Architecture](docs/arquitectura.md) and [Development](docs/desarrollo.md).

## Your data

Saves never leave your device or your folder; the original file is never
modified; every copy and export is verified by SHA-256 / re-reading; nothing
is ever overwritten. The app only makes plain downloads, never uploads: icons,
the update check against GitHub Releases, the Official format, Top, TCG and event
data published in this repository, and the card images when you open a card. No accounts, no telemetry.
Read [Data safety and privacy](docs/seguridad-datos.md).

## Code signing policy

Free code signing on Windows provided by [SignPath.io](https://about.signpath.io),
certificate by [SignPath Foundation](https://signpath.org) (once the project is
approved; until then Windows builds are unsigned).

- Committers and reviewers: [Rodriqe](https://github.com/Rodriqe)
- Approvers: [Rodriqe](https://github.com/Rodriqe)

Only binaries built by GitHub Actions from a tagged commit of this repository
are signed. The macOS app is signed with an Apple Developer ID and notarized
by Apple; the Android APK is signed with the project's release key.

Privacy: this program does not transfer any information to other networked
systems unless specifically requested by the user or the person installing or
operating it. It only downloads data (icons, update checks, Official format and
event data from raw.githubusercontent.com and GitHub Releases); see
[Data safety and privacy](docs/seguridad-datos.md#privacidad).

## Documentation

Full documentation (in Spanish) lives in [`docs/`](docs/README.md):
[user guide](docs/usuario/README.md) ·
[Dex](docs/usuario/dex.md) ·
[Transfer](docs/usuario/transferir.md) ·
[Ribbon Hunter](docs/usuario/ribbon-hunter.md) ·
[Competitive and TCG](docs/usuario/competitivo.md) ·
[supported formats](docs/formatos.md) ·
[data safety](docs/seguridad-datos.md) ·
[architecture](docs/arquitectura.md) ·
[development](docs/desarrollo.md) ·
[store publishing](docs/publicacion.md) ·
[licenses](docs/licencias.md) ·
[changelog](CHANGELOG.md).

## Contributing

Issues and pull requests are welcome. Please read
[CONTRIBUTING.md](CONTRIBUTING.md), the [Code of Conduct](CODE_OF_CONDUCT.md)
and, for vulnerabilities, [SECURITY.md](SECURITY.md). Never attach ROMs, keys
or other people's saves.

## Credits

* [**PKHeX**](https://github.com/kwsch/PKHeX) by Kaphotics and contributors
  (GPL-3.0): save formats, encryption, checksums, legality rules and game data
  are ported from PKHeX.Core; the optional icons are downloaded from the
  PKHeX repository.
* [**PokeAPI**](https://github.com/PokeAPI/pokeapi) (BSD-3-Clause): species
  names, types, experience tables and evolution chains.
* Fonts **Manrope** and **Bricolage Grotesque** (SIL OFL 1.1).
* Full list in [`NOTICE`](NOTICE) and [docs/licencias.md](docs/licencias.md).

## License

[GPL-3.0](LICENSE). Pokémon © Nintendo, Creatures Inc., GAME FREAK inc.;
this project is not affiliated with them.
