# mod-temucraft-glyphs

**Glyphs of look**: new looks for pets, summons and shapeshift forms. Purely cosmetic. A glyph teaches its look to
the whole account; each character then picks one look per pet or form.

| Class | What can change |
|---|---|
| Warlock | Imp, Voidwalker, Succubus, Felhunter, Felguard, Infernal, Doomguard, Metamorphosis |
| Death Knight | Risen Ghoul, Army of the Dead ghouls, Ebon Gargoyle |
| Mage | Water Elemental (also the Glyph of Eternal Water one) |
| Shaman | Feral Spirit wolves, Greater Fire and Earth Elementals, Ghost Wolf |
| Priest | Shadowfiend |
| Druid | Force of Nature treants, Cat, Bear and Dire Bear, Travel, Moonkin, Tree of Life, Flight forms |
| Hunter | pets by family: wolves, cats, bears, boars, carrion birds, raptors, birds of prey, devilsaurs, spirit beasts |

51 looks to start with. Each look has a race mask and a class mask (for example the Frostwolf Ghost Wolf is for
orc, tauren and troll shamans, the Black Wolf for draenei).

## Animation check

Every look was checked with the Model Animation Checker (`Temucraft/Model Animations`, `server/ModelAnimData.lua`).
`Anim` is what the look's model has, `AnimNeed` is what the normal model of that pet or form has, counting only
what matters: walk/run, attack and death for pets, and also jump, fall, swim and strafe for forms. A look whose model
lacks something the normal model has is hidden and logged at startup (`Temucraft.Glyphs.AnimCheck`). The moonkin
owlbeast models, for example, have no fall animation, so they are not used.

## Getting glyphs

- **Glyph vendor**: Lysandra Inkwell (creature 608840) stands beside the innkeeper of each capital (Stormwind,
  Orgrimmar, Ironforge, Undercity, Darnassus, Thunder Bluff, Exodar, Silvermoon, Dalaran, Shattrath), on the other
  side from the shop curator. Each class sees only its own glyphs (`conditions`), 5 gold each.
- **Shop**: the premium looks (Void Lord, Outland Doomguard, Eredar, Geist, Spectral Wolf, Arctic Grizzly, Eagle,
  Ghost Saber) are added at startup to the Glyphs list of the Temucraft Curator
  ([mod-temucraft-shop](https://github.com/Temucraft/mod-temucraft-shop)) for 75 tokens
  (`Temucraft.Glyphs.Shop.Vendor`, `Temucraft.Glyphs.Shop.ExtendedCost`). Added from the module, so the shop's own SQL
  can be run again without losing them. After `.reload npc_vendor`, run `.temucraft glyph reload` to add them again.
- **Drops**: 18 glyphs drop (1.5%) from creatures that wear that look, for example Sian-Rotam (White Lion), Ironhide
  Devilsaur (Black Devilsaur), Shadowmaw Panther (Shadow Panther), Wrathguard, Abyssal Flamebringer, Sea Elemental,
  Gargoyle Ambusher.
- **Class quests**: "A New Look" at the vendor, one per class (level 20): bring 5 Light Parchment and 1 Moonglow Ink,
  choose one of up to six glyphs.
- **Inscription**: a scribe can write 10 of the glyphs at the vendor ("I am a scribe. Let me write a glyph."), from
  skill 75 to 400, with inks and parchment, and gains skill from it until the recipe turns grey
  (`mod_temucraft_glyph_recipe`). Done in gossip, so no client patch is needed.

Using a glyph (right-click) teaches the look to the account and uses the glyph up. If the look is for another class,
the account still learns it for the characters that can use it. With `Temucraft.Glyphs.AutoApply` a new look is put
on at once when nothing is chosen yet for that pet or form.

## Choosing looks

- `.temucraft glyph` opens the look menu (or the addon window): one line per pet or form you have looks for, then Default or
  one of your looks. The vendor's "Change how my companions and forms look." opens the same menu.
- `.temucraft glyph list` lists every look for your class and race with its id: in use, known or not known.
- `.temucraft glyph apply <id>` uses a look, `.temucraft glyph reset <id>` puts that pet or form back to default, `.temucraft glyph reset` all of them.
- **Addon** (optional): `client/AddOns/TemucraftGlyphs` adds a small window (`/glyphs`, or `.temucraft glyph` when the addon is
  on) with arrows to step through the looks of each pet and form.

How it works: when a pet or summon appears, its look is put on (by creature entry first, then by hunter pet family).
When a form starts, the form's model is replaced. When the game puts the normal model back (a transform ends, a pet is
called again), the look comes back. Hunter pets keep their own model in the database, so `.temucraft glyph reset` always brings
the real model back. A costume (mod-temucraft-costumes) still wins over a form look. A look chosen here wins over a
shop form glyph (`Temucraft.Glyphs.Shop.BeatFormGlyphs`).

## GM commands (RBAC)

- `.temucraft glyph unlock <id>` teaches a look to the selected player's account, `.temucraft glyph unlock 0` every look (101701).
- `.temucraft glyph reload` reloads the looks and recipes and adds the shop glyphs again (101702).
- `Temucraft.Glyphs.UnlockAll = 1` opens every look to everyone, for testing.

## Ids

| What | Ids |
|---|---|
| Vendor creature and npc_text | 608840 |
| Glyph items | 608841-608891 (item = 608840 + look id) |
| Class quests | 608892-608898 |
| Vendor spawns (creature guid) | 5100100-5100109 |
| RBAC permissions | 101701-101702 |
| Addon prefix | TGL |

## Tables

- World: `mod_temucraft_glyph_look` (the looks), `mod_temucraft_glyph_recipe` (Inscription).
- Characters: `mod_temucraft_account_collection` kind 9 (looks per account), `mod_temucraft_glyph_choice` (look per character and
  pet or form).

`Kind` is 1 for a summon by creature entry, 2 for a hunter pet family, 3 for a shapeshift form. `Source` is a mask:
1 vendor, 2 shop, 4 drop, 8 class quest, 16 Inscription. `Scale` multiplies the creature's normal size (some models
are much bigger than the pet they replace; the values are a first guess, tune them in game).

The world SQL is written by `tools/build_glyphs_sql.py`: change the look list there and run it again with the path
of `ModelAnimData.lua`, so `Anim` and `AnimNeed` stay right:

```
python tools/build_glyphs_sql.py "<Temucraft>/Model Animations/server/ModelAnimData.lua" data/sql/db-world/base/mod_temucraft_glyphs.sql
```

Ids, prices, drop chance and quest level are SQL variables at the top of that file (and constants at the top of the
script).

## Installing

- SQL: `data/sql/db-world/base`, `data/sql/db-characters/base`, `data/sql/db-auth/base`.
- Settings: `conf/mod-temucraft-glyphs.conf.dist`.
- No client patch. The addon is optional.

## Texts and translations

The 30 player-facing texts (chat messages, gossip options) are in the `module_string` table under the module name
`mod-temucraft-glyphs`, so they can be changed without rebuilding. Translations go in `module_string_locale` with the
same module and id plus the locale (`deDE`, `esES`, `frFR`, ...). If a row is missing the English text in the code is
used. Look names come from `mod_temucraft_glyph_look`.

Part of the Temucraft modules for AzerothCore 3.3.5a.
