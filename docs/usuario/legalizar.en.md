# Legalize in one tap and create from a set

Two tools that share one engine: **Legalize** fixes a Pokémon that has legality
warnings, and **Create from a Showdown set** builds a legal Pokémon from
Showdown text or from a member of *Competitive → Teams*. Both look for **real
encounters of the save's game** (wild, static, gift, egg and, as a last resort,
Mystery Gift events) and change only what is needed. Nothing is saved until you
accept, and the original save is never touched: everything goes to a new copy in
the Ark.

<p>
  <img src="../screenshots/en/v26-1-editor.png" width="220" alt="Editor with warnings and the Legalize button">
  <img src="../screenshots/en/v26-2-antes-despues.png" width="220" alt="Before and after">
  <img src="../screenshots/en/v26-3-alternativas.png" width="220" alt="When it cannot be done">
  <img src="../screenshots/en/v26-4-set.png" width="220" alt="Create from a set">
</p>

## Legalize

1. Open a Pokémon in the editor. If it has serious legality warnings, **Legalize**
   (and **See details**) shows under the legality summary. Without warnings the
   button is hidden.
2. The app finds a real encounter of that game and rebuilds the Pokémon from it,
   changing the minimum: met place and level, ball, origin game, PID / encryption
   constant / IVs when the encounter's method requires it, dates and relearn moves.
3. Before saving you see **Kept** (species/form, shininess, nature, moves, held
   item, EVs, nickname, ability) and **Changes** (old struck through, new in
   green), plus the validator result. The new PID keeps shininess and nature
   according to each generation's method.
4. **Apply and save a copy** puts the legalized Pokémon in its slot and saves a
   new copy in the Ark with a note of what changed.

### When it cannot

If legality needs a change to something you chose (a move, shininess, ability,
nature, gender or item) it **never changes it silently**. It explains why in plain
words and offers two or three alternatives, all pre-checked as legal: replace a
move with another of the same type, drop shininess, change the nature… Pick one,
see the before/after and apply it, or tap **Leave it as it is**.

## Create from a Showdown set

From the Pokémon tools (**Create from a Showdown set**) or from an empty slot:
paste one or more Showdown sets, or pick a member of a Competitive team. A legal
Pokémon for the save's game is built (set level, the save's trainer) from a real
encounter, shown with its origin and a legal check, and placed in the **first free
box slot**. If the set is impossible in that game, it says why and offers the
closest legal option. QR import comes later (2.8).

## Limits

Main-series Gen 1–9 games only (Colosseum, XD and the box-only games are left
out). Not reproduced: Max Lair (Sword/Shield), in-game trades, Gen 3 / Gen 6 /
Let's Go events and Honey Tree Munchlax/Snorlax in Diamond/Pearl/Platinum. No
alternatives are offered for the Wurmple line or baby Pokémon. Logic follows the
Auto Legality Mod idea (MIT, see [Licenses](../licencias.md)); results are checked
with the app's validator and, in tests, with PKHeX.
