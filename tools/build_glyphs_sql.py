#!/usr/bin/env python3
"""
mod-temucraft-glyphs: writes data/sql/db-world/base/mod_temucraft_glyphs.sql from the look list below.

    python tools/build_glyphs_sql.py "<Model Animations>/server/ModelAnimData.lua" data/sql/db-world/base/mod_temucraft_glyphs.sql

ModelAnimData.lua comes from the Model Animation Checker (Temucraft/Model Animations/server). For every look it gives
the animations its model really has (`Anim`), and what the normal model of that pet or form has (`AnimNeed`, only the
animations that matter: walk/run, attack and death for pets; also jump, fall, swim and strafe for forms). The server
hides a look whose model lacks something the normal model has (Temucraft.Glyphs.AnimCheck).

To add a look: add a row to LOOKS (the item id is ITEM_BASE + look id, so keep ids below 52 or move the quests),
then run the script and the new SQL.
"""
import re
import sys

# ---------------------------------------------------------------- ids (change here and in the conf file together)
VENDOR = 608840          # creature, npc_text
ITEM_BASE = 608840       # glyph item = ITEM_BASE + look id (608841-608891)
QUEST_BASE = 608892      # one quest per class, 608892-608898
GUID_BASE = 5100100      # vendor spawns, 5100100-5100109
GLYPH_SPELL = 18282      # "item script" spell the client casts on use (same as the other Temucraft item scripts)

# Model Animations capability bits (ModelAnimData.lua)
WALK_RUN, JUMP, FALL, SWIM, STRAFE, ATTACK, CAST, DEATH, SIT, MOUNTED = 1, 2, 4, 8, 16, 32, 64, 128, 256, 512
PET_BITS = WALK_RUN | ATTACK | DEATH
FORM_BITS = WALK_RUN | JUMP | FALL | SWIM | STRAFE | ATTACK | DEATH

# kinds
CREATURE, FAMILY, FORM = 1, 2, 3
# sources (bit mask)
VENDOR_SRC, SHOP, DROP, QUEST, INSCRIPTION = 1, 2, 4, 8, 16

# classes and races (masks)
WARRIOR, PALADIN, HUNTER, ROGUE, PRIEST, DK, SHAMAN, MAGE, WARLOCK, DRUID = 1, 2, 4, 8, 16, 32, 64, 128, 256, 1024
ORC, TAUREN, TROLL, DRAENEI = 2, 32, 128, 1024
CLASS_ID = {WARRIOR: 1, PALADIN: 2, HUNTER: 3, ROGUE: 4, PRIEST: 5, DK: 6, SHAMAN: 7, MAGE: 8, WARLOCK: 9, DRUID: 11}
# glyph item icon per class (the stock glyph item display of that class)
GLYPH_DISPLAY = {1: 58842, 2: 58832, 3: 58829, 4: 58836, 5: 58834, 6: 58825, 7: 58839, 8: 58830, 9: 58841, 11: 58828}

# normal model of each target, for AnimNeed
STOCK_CREATURE = {416: 4449, 1860: 1132, 1863: 4162, 417: 850, 17252: 14255, 89: 169, 11859: 1912, 26125: 24994,
                  24207: 26079, 27829: 7534, 510: 525, 29264: 21114, 15438: 1204, 15352: 14511, 19668: 19110, 1964: 18922}
STOCK_FORM = {1: 892, 2: 864, 3: 918, 5: 2281, 16: 4613, 22: 25277, 29: 20857, 31: 15374}
TARGET_NAME = {416: 'Imp', 1860: 'Voidwalker', 1863: 'Succubus', 417: 'Felhunter', 17252: 'Felguard', 89: 'Infernal',
               11859: 'Doomguard', 26125: 'Risen Ghoul', 24207: 'Army of the Dead', 27829: 'Ebon Gargoyle',
               510: 'Water Elemental', 29264: 'Feral Spirit', 15438: 'Greater Fire Elemental',
               15352: 'Greater Earth Elemental', 19668: 'Shadowfiend', 1964: 'Force of Nature treants'}
FAMILY_NAME = {1: 'wolves', 2: 'cats', 4: 'bears', 5: 'boars', 7: 'carrion birds', 11: 'raptors', 26: 'birds of prey',
               39: 'devilsaurs', 46: 'spirit beasts'}
FORM_NAME = {1: 'Cat Form', 2: 'Tree of Life', 3: 'Travel Form', 5: 'Bear and Dire Bear Form', 16: 'Ghost Wolf',
             22: 'Metamorphosis', 29: 'Flight Form and Swift Flight Form', 31: 'Moonkin Form'}

# id, name, kind, target, display, scale, raceMask, classMask, sources
LOOKS = [
    # Warlock
    (1,  'Jade Imp',               CREATURE, 416,   7552,  1.0,  0, WARLOCK, VENDOR_SRC | QUEST | INSCRIPTION),
    (2,  'Fel Imp',                CREATURE, 416,   16890, 0.6,  0, WARLOCK, VENDOR_SRC | QUEST),
    (3,  'Voidcaller',             CREATURE, 1860,  17704, 0.8,  0, WARLOCK, VENDOR_SRC | QUEST),
    (4,  'Void Lord',              CREATURE, 1860,  26214, 0.35, 0, WARLOCK, SHOP),
    (5,  'Azure Succubus',         CREATURE, 1863,  2737,  1.0,  0, WARLOCK, VENDOR_SRC | QUEST | INSCRIPTION),
    (6,  'Crimson Succubus',       CREATURE, 1863,  22671, 1.0,  0, WARLOCK, VENDOR_SRC | QUEST),
    (7,  'Felhound',               CREATURE, 417,   1913,  0.6,  0, WARLOCK, DROP),
    (8,  'Felguard Destroyer',     CREATURE, 17252, 18251, 0.5,  0, WARLOCK, VENDOR_SRC | QUEST),
    (9,  'Wrathguard',             CREATURE, 17252, 20045, 0.75, 0, WARLOCK, DROP),
    (10, 'Abyssal',                CREATURE, 89,    18139, 0.4,  0, WARLOCK, DROP),
    (11, 'Outland Doomguard',      CREATURE, 11859, 18169, 0.6,  0, WARLOCK, SHOP),
    (12, 'Eredar',                 FORM,     22,    19949, 0.4,  0, WARLOCK, SHOP),
    # Death Knight
    (13, 'Ravenous Ghoul',         CREATURE, 26125, 30647, 0.8,  0, DK, VENDOR_SRC | QUEST),
    (14, 'Geist',                  CREATURE, 26125, 26577, 0.35, 0, DK, SHOP),
    (15, 'Pale Ghouls',            CREATURE, 24207, 1065,  1.0,  0, DK, VENDOR_SRC | QUEST | INSCRIPTION),
    (16, 'Ivory Gargoyle',         CREATURE, 27829, 26800, 0.7,  0, DK, DROP),
    (17, 'Stone Gargoyle',         CREATURE, 27829, 26803, 0.7,  0, DK, VENDOR_SRC | QUEST | INSCRIPTION),
    # Mage (510 also covers the Glyph of Eternal Water elemental, Temucraft.Glyphs.EntryAliases)
    (18, 'Sea Elemental',          CREATURE, 510,   5450,  0.65, 0, MAGE, DROP),
    (19, 'Crimson Water Elemental', CREATURE, 510,  17045, 0.85, 0, MAGE, VENDOR_SRC | QUEST | INSCRIPTION),
    (20, 'Ice Elemental',          CREATURE, 510,   21910, 1.1,  0, MAGE, DROP),
    # Shaman
    (21, 'Shadow Wolves',          CREATURE, 29264, 782,   1.0,  0, SHAMAN, VENDOR_SRC | QUEST),
    (22, 'Frost Wolves',           CREATURE, 29264, 10278, 0.9,  0, SHAMAN, VENDOR_SRC | QUEST),
    (23, 'Verdant Flame',          CREATURE, 15438, 9449,  1.4,  0, SHAMAN, VENDOR_SRC | QUEST | INSCRIPTION),
    (24, 'Obsidian Elemental',     CREATURE, 15352, 2075,  1.4,  0, SHAMAN, VENDOR_SRC | QUEST),
    (25, 'Spectral Wolf',          FORM,     16,    21114, 0.7,  0, SHAMAN, SHOP),
    (26, 'Frostwolf',              FORM,     16,    10278, 0.8,  ORC | TAUREN | TROLL, SHAMAN, VENDOR_SRC | QUEST),
    (27, 'Black Wolf',             FORM,     16,    782,   0.9,  DRAENEI, SHAMAN, VENDOR_SRC | QUEST),
    # Priest
    (28, 'Albino Shadowfiend',     CREATURE, 19668, 18082, 1.0,  0, PRIEST, VENDOR_SRC | QUEST | INSCRIPTION),
    (29, 'Shade',                  CREATURE, 19668, 4629,  1.0,  0, PRIEST, DROP),
    # Druid
    (30, 'Ancient Treants',        CREATURE, 1964,  2077,  0.7,  0, DRUID, VENDOR_SRC | QUEST | INSCRIPTION),
    (31, 'Withered Treants',       CREATURE, 1964,  8824,  0.4,  0, DRUID, VENDOR_SRC | QUEST),
    (32, 'Shadow Panther',         FORM,     1,     633,   0.8,  0, DRUID, DROP),
    (33, 'Snow Leopard',           FORM,     1,     4472,  0.9,  0, DRUID, VENDOR_SRC | QUEST),
    (34, 'Arctic Grizzly',         FORM,     5,     10618, 0.5,  0, DRUID, SHOP | DROP),
    (35, 'Plagued Bear',           FORM,     5,     1082,  0.7,  0, DRUID, DROP),
    (36, 'Winter Wolf',            FORM,     3,     10278, 0.65, 0, DRUID, VENDOR_SRC | QUEST),
    (37, 'Raven Lord',             FORM,     31,    21473, 0.4,  0, DRUID, VENDOR_SRC | INSCRIPTION),
    (38, 'Withered Ancient',       FORM,     2,     8824,  0.4,  0, DRUID, INSCRIPTION),
    (39, 'Eagle',                  FORM,     29,    25008, 0.7,  0, DRUID, SHOP),
    (40, 'Elder Ancient',          FORM,     2,     2077,  0.7,  0, DRUID, VENDOR_SRC),
    # Hunter (by pet family)
    (41, 'Black Worg',             FAMILY,   1,     11421, 1.0,  0, HUNTER, VENDOR_SRC | QUEST),
    (42, 'Plagued Wolf',           FAMILY,   1,     9280,  0.8,  0, HUNTER, VENDOR_SRC | QUEST),
    (43, 'Frostsaber',             FAMILY,   2,     9953,  0.8,  0, HUNTER, DROP),
    (44, 'White Lion',             FAMILY,   2,     10114, 0.6,  0, HUNTER, DROP),
    (45, 'Ice Claw',               FAMILY,   4,     8840,  1.0,  0, HUNTER, DROP),
    (46, 'Undead Boar',            FAMILY,   5,     6121,  1.0,  0, HUNTER, VENDOR_SRC | QUEST | DROP),
    (47, 'Obsidian Raptor',        FAMILY,   11,    5291,  0.6,  0, HUNTER, DROP),
    (48, 'Outland Vulture',        FAMILY,   7,     17089, 0.9,  0, HUNTER, DROP),
    (49, 'Black Devilsaur',        FAMILY,   39,    5238,  1.0,  0, HUNTER, DROP),
    (50, 'Snow Owl',               FAMILY,   26,    10833, 0.7,  0, HUNTER, VENDOR_SRC | QUEST | DROP),
    (51, 'Ghost Saber',            FAMILY,   46,    4472,  1.0,  0, HUNTER, SHOP),
]

# look id -> creatures that drop its glyph (by their loot id)
DROPS = {
    7: [6010], 9: [18975], 10: [19973], 16: [32769], 18: [5461], 20: [23919], 29: [6133], 32: [684],
    34: [26482], 35: [1815], 43: [7431, 7433], 44: [10741], 45: [1196], 46: [16117], 47: [6508],
    48: [16973], 49: [6499], 50: [7456],
}

# Inscription (done at the glyph vendor, skill 773): look id -> (skill needed, skill where it turns grey, reagents)
LIGHT_PARCHMENT, RESILIENT_PARCHMENT = 39354, 39502
MOONGLOW_INK, MIDNIGHT_INK, LIONS_INK, JADEFIRE_INK, CELESTIAL_INK, SHIMMERING_INK, ETHEREAL_INK, INK_OF_THE_SEA, SNOWFALL_INK = \
    39469, 39774, 43116, 43118, 43120, 43122, 43124, 43126, 43127
RECIPES = {
    1:  (75,  150, [(MIDNIGHT_INK, 1), (LIGHT_PARCHMENT, 1)]),
    5:  (125, 200, [(LIONS_INK, 1), (LIGHT_PARCHMENT, 1)]),
    28: (125, 200, [(LIONS_INK, 1), (LIGHT_PARCHMENT, 1)]),
    37: (175, 250, [(JADEFIRE_INK, 1), (LIGHT_PARCHMENT, 1)]),
    23: (200, 275, [(CELESTIAL_INK, 1), (LIGHT_PARCHMENT, 1)]),
    30: (200, 275, [(CELESTIAL_INK, 1), (LIGHT_PARCHMENT, 1)]),
    19: (250, 325, [(SHIMMERING_INK, 1), (RESILIENT_PARCHMENT, 1)]),
    38: (300, 375, [(ETHEREAL_INK, 1), (RESILIENT_PARCHMENT, 1)]),
    15: (375, 450, [(INK_OF_THE_SEA, 2), (RESILIENT_PARCHMENT, 1)]),
    17: (400, 450, [(SNOWFALL_INK, 1), (INK_OF_THE_SEA, 2), (RESILIENT_PARCHMENT, 1)]),
}

# one quest per class at the vendor: bring parchment and ink, choose one of up to six glyphs
QUEST_CLASSES = [WARLOCK, DK, MAGE, SHAMAN, PRIEST, DRUID, HUNTER]
CLASS_TITLE = {WARLOCK: 'Warlock', DK: 'Death Knight', MAGE: 'Mage', SHAMAN: 'Shaman', PRIEST: 'Priest',
               DRUID: 'Druid', HUNTER: 'Hunter'}

# capitals: innkeeper entry next to whom a vendor stands (2.5 yards to the innkeeper's left; the shop curator stands on the right)
CAPITALS = [(6740, 'Stormwind'), (6929, 'Orgrimmar'), (5111, 'Ironforge'), (6741, 'Undercity'), (6735, 'Darnassus'),
            (6746, 'Thunder Bluff'), (16739, 'Exodar'), (16618, 'Silvermoon'), (28687, 'Dalaran'), (19046, 'Shattrath')]


def load_caps(path):
    src = open(path, encoding='utf-8').read()
    models = [int(x) for x in re.findall(r'^\s*(\d+), --', src.split('MA.models = {')[1].split('}')[0], re.M)]
    displays = {int(a): int(b) for a, b in re.findall(r'\[(\d+)\]\s*=\s*(\d+)', src.split('MA.displays = {')[1].split('\n}')[0])}
    return lambda d: models[displays[d] - 1] if d in displays else None


def q(s):
    return "'" + s.replace("'", "''") + "'"


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    caps = load_caps(sys.argv[1])
    out = []
    w = out.append
    w('-- mod-temucraft-glyphs: glyphs of look (written by tools/build_glyphs_sql.py; change the script, not this file). Re-runnable.')
    w(f'SET @VENDOR := {VENDOR}; SET @ITEM := {ITEM_BASE}; SET @QUEST := {QUEST_BASE}; SET @GUID := {GUID_BASE}; SET @TEXT := {VENDOR};')
    w(f'SET @SPELL := {GLYPH_SPELL};      -- the spell the client casts when the glyph is used (the module script does the work)')
    w('SET @PRICE := 50000;      -- vendor price in copper (5 gold); the shop price is set in the conf file')
    w('SET @DROP := 1.5;         -- drop chance in percent from the creatures that carry a glyph')
    w('SET @QUEST_LEVEL := 20;   -- level of the class quests')
    w('')
    w('-- looks. Kind: 1 summon by creature entry, 2 hunter pet family, 3 shapeshift form. RaceMask/ClassMask 0 = all.')
    w('-- Anim: animations the model has; AnimNeed: what the normal model of that pet or form has (Model Animation Checker bits:')
    w('-- 1 walk/run, 2 jump, 4 fall, 8 swim, 16 strafe, 32 attack, 64 cast, 128 death, 256 sit, 512 mounted).')
    w('-- Source: 1 glyph vendor, 2 shop, 4 drop, 8 class quest, 16 Inscription.')
    w('CREATE TABLE IF NOT EXISTS `mod_temucraft_glyph_look` (')
    w('  `ID` int unsigned NOT NULL, `Name` varchar(64) NOT NULL DEFAULT \'\', `Kind` tinyint unsigned NOT NULL, `Target` int unsigned NOT NULL,')
    w('  `Display` int unsigned NOT NULL, `Scale` float NOT NULL DEFAULT 1, `RaceMask` int unsigned NOT NULL DEFAULT 0,')
    w('  `ClassMask` int unsigned NOT NULL DEFAULT 0, `Anim` int unsigned NOT NULL DEFAULT 0, `AnimNeed` int unsigned NOT NULL DEFAULT 0,')
    w('  `Item` int unsigned NOT NULL DEFAULT 0, `Source` tinyint unsigned NOT NULL DEFAULT 0, `Comment` varchar(128) NOT NULL DEFAULT \'\',')
    w('  PRIMARY KEY (`ID`), KEY `Item` (`Item`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT=\'mod-temucraft-glyphs: looks\';')
    w('DELETE FROM `mod_temucraft_glyph_look`;')
    rows = []
    fails = []
    for (lid, name, kind, target, display, scale, race, cls, src) in LOOKS:
        anim = caps(display)
        if kind == CREATURE:
            need = PET_BITS & (caps(STOCK_CREATURE[target]) or PET_BITS)
            what = TARGET_NAME[target]
        elif kind == FAMILY:
            need = PET_BITS
            what = 'hunter pets: ' + FAMILY_NAME[target]
        else:
            need = FORM_BITS & (caps(STOCK_FORM[target]) or FORM_BITS)
            what = FORM_NAME[target]
        if anim is None or (anim & need) != need:
            fails.append((lid, name, anim, need))
        rows.append(f'({lid}, {q("Glyph of the " + name)}, {kind}, {target}, {display}, {scale}, {race}, {cls}, {anim or 0}, {need}, @ITEM+{lid}, {src}, {q(what)})')
    w('INSERT INTO `mod_temucraft_glyph_look` (`ID`, `Name`, `Kind`, `Target`, `Display`, `Scale`, `RaceMask`, `ClassMask`, `Anim`, `AnimNeed`, `Item`, `Source`, `Comment`) VALUES')
    w(',\n'.join(rows) + ';')
    w('')

    # items
    w('-- the glyph items: using one teaches the look to the whole account (item script item_temucraft_glyph)')
    w(f'DELETE FROM `item_template` WHERE `entry` BETWEEN @ITEM+1 AND @ITEM+{len(LOOKS)};')
    w('INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellcooldown_1`, `spellcategorycooldown_1`, `bonding`, `description`, `Material`, `ScriptName`, `VerifiedBuild`) VALUES')
    rows = []
    for (lid, name, kind, target, display, scale, race, cls, src) in LOOKS:
        cid = CLASS_ID[cls]
        if kind == CREATURE:
            what = 'your ' + TARGET_NAME[target]
        elif kind == FAMILY:
            what = 'your ' + FAMILY_NAME[target]
        else:
            what = 'your ' + FORM_NAME[target]
        quality = 3 if src & (SHOP | DROP) and not src & VENDOR_SRC else 1
        desc = f'Teaches your account a new look for {what} ({CLASS_TITLE.get(cls, "")}). Choose it with .temucraft glyph.'
        price = '@PRICE' if src & VENDOR_SRC else '0'   # shop glyphs cost tokens only
        rows.append(f'(@ITEM+{lid}, 16, {cid}, -1, {q("Glyph of the " + name)}, {GLYPH_DISPLAY[cid]}, {quality}, 0, 1, {price}, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, {q(desc)}, -1, \'item_temucraft_glyph\', 0)')
    w(',\n'.join(rows) + ';')
    w('')

    # vendor
    w('-- the glyph vendor (gossip: buy, choose looks, inscribe), one beside the innkeeper of each capital')
    w('DELETE FROM `creature_template` WHERE `entry` = @VENDOR;')
    w('DELETE FROM `creature_template_model` WHERE `CreatureID` = @VENDOR;')
    w('INSERT INTO `creature_template` (`entry`, `name`, `subname`, `IconName`, `minlevel`, `maxlevel`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `unit_class`, `unit_flags`, `type`, `type_flags`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES')
    w("(@VENDOR, 'Lysandra Inkwell', 'Glyphs of Look', 'Buy', 80, 80, 35, 131, 1, 1.14286, 1, 2, 7, 0, 2, 'npc_temucraft_glyph_vendor', 0);")
    w('INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (@VENDOR, 0, 27261, 1, 1, 0);')
    w('DELETE FROM `npc_text` WHERE `ID` = @TEXT;')
    text = ('A demon in a new skin, a wolf of frost instead of spirit, a bear white as snow. A glyph of look changes how your '
            'companions and forms appear, and once learned it is yours on every character of your account.')
    w(f'INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `Probability0`) VALUES (@TEXT, {q(text)}, {q(text)}, 1);')
    w('-- each class sees only its own glyphs')
    w('DELETE FROM `npc_vendor` WHERE `entry` = @VENDOR;')
    w('DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = @VENDOR;')
    vrows, crows = [], []
    slot = 0
    for (lid, name, kind, target, display, scale, race, cls, src) in LOOKS:
        if src & VENDOR_SRC:
            vrows.append(f'(@VENDOR, {slot}, @ITEM+{lid}, 0, 0, 0, 0)')
            crows.append(f'(23, @VENDOR, @ITEM+{lid}, 0, 0, 15, 0, {cls}, 0, 0, 0, 0, 0, \'\', \'Glyph vendor: {CLASS_TITLE[cls]} only\')')
            slot += 1
    w('INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) VALUES')
    w(',\n'.join(vrows) + ';')
    w('INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES')
    w(',\n'.join(crows) + ';')
    w(f'DELETE FROM `creature` WHERE `guid` BETWEEN @GUID AND @GUID+{len(CAPITALS) - 1};')
    for i, (inn, city) in enumerate(CAPITALS):
        w(f'INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) '
          f'SELECT @GUID+{i}, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, '
          f'{q("Glyph vendor, " + city)} FROM `creature` WHERE `id` = {inn} ORDER BY `guid` LIMIT 1;')
    w('')

    # inscription
    w('-- Inscription: glyphs a scribe can write at the glyph vendor. SkillGrey: no more skill points from it at this skill.')
    w('CREATE TABLE IF NOT EXISTS `mod_temucraft_glyph_recipe` (')
    w('  `Item` int unsigned NOT NULL, `Skill` smallint unsigned NOT NULL DEFAULT 1, `SkillGrey` smallint unsigned NOT NULL DEFAULT 0,')
    w('  `Reagent1` int unsigned NOT NULL DEFAULT 0, `Count1` tinyint unsigned NOT NULL DEFAULT 0, `Reagent2` int unsigned NOT NULL DEFAULT 0,')
    w('  `Count2` tinyint unsigned NOT NULL DEFAULT 0, `Reagent3` int unsigned NOT NULL DEFAULT 0, `Count3` tinyint unsigned NOT NULL DEFAULT 0,')
    w('  PRIMARY KEY (`Item`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT=\'mod-temucraft-glyphs: Inscription\';')
    w('DELETE FROM `mod_temucraft_glyph_recipe`;')
    rows = []
    for lid, (skill, grey, reag) in sorted(RECIPES.items(), key=lambda kv: kv[1][0]):
        r = reag + [(0, 0)] * (3 - len(reag))
        rows.append(f'(@ITEM+{lid}, {skill}, {grey}, {r[0][0]}, {r[0][1]}, {r[1][0]}, {r[1][1]}, {r[2][0]}, {r[2][1]})')
    w('INSERT INTO `mod_temucraft_glyph_recipe` (`Item`, `Skill`, `SkillGrey`, `Reagent1`, `Count1`, `Reagent2`, `Count2`, `Reagent3`, `Count3`) VALUES')
    w(',\n'.join(rows) + ';')
    w('')

    # drops
    w('-- drops')
    w(f'DELETE FROM `creature_loot_template` WHERE `Item` BETWEEN @ITEM+1 AND @ITEM+{len(LOOKS)};')
    for lid, creatures in DROPS.items():
        for c in creatures:
            w(f'INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) '
              f'SELECT `lootid`, @ITEM+{lid}, 0, @DROP, 0, 1, 0, 1, 1, {q("Glyph of the " + LOOKS[lid - 1][1])} FROM `creature_template` WHERE `entry` = {c} AND `lootid` > 0;')
    w('')

    # quests
    w('-- class quests at the glyph vendor: bring parchment and ink, choose a glyph')
    w(f'DELETE FROM `quest_template` WHERE `ID` BETWEEN @QUEST AND @QUEST+{len(QUEST_CLASSES) - 1};')
    w(f'DELETE FROM `quest_template_addon` WHERE `ID` BETWEEN @QUEST AND @QUEST+{len(QUEST_CLASSES) - 1};')
    w(f'DELETE FROM `quest_offer_reward` WHERE `ID` BETWEEN @QUEST AND @QUEST+{len(QUEST_CLASSES) - 1};')
    w(f'DELETE FROM `quest_request_items` WHERE `ID` BETWEEN @QUEST AND @QUEST+{len(QUEST_CLASSES) - 1};')
    w('DELETE FROM `creature_queststarter` WHERE `id` = @VENDOR;')
    w('DELETE FROM `creature_questender` WHERE `id` = @VENDOR;')
    for i, cls in enumerate(QUEST_CLASSES):
        choices = [lid for (lid, name, kind, target, display, scale, race, c, src) in LOOKS if c == cls and src & QUEST and race == 0][:6]
        ch = choices + [0] * (6 - len(choices))
        title = 'A New Look'
        desc = (f'Every {CLASS_TITLE[cls].lower()} I meet wants the same thing: to look like nobody else. Bring me light '
                'parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will '
                'teach every character of your account.')
        log = 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.'
        reward = 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.'
        cols = ['ID', 'QuestType', 'QuestLevel', 'MinLevel', 'QuestInfoID', 'RewardXPDifficulty', 'RewardMoney', 'Flags',
                'RewardChoiceItemID1', 'RewardChoiceItemQuantity1', 'RewardChoiceItemID2', 'RewardChoiceItemQuantity2',
                'RewardChoiceItemID3', 'RewardChoiceItemQuantity3', 'RewardChoiceItemID4', 'RewardChoiceItemQuantity4',
                'RewardChoiceItemID5', 'RewardChoiceItemQuantity5', 'RewardChoiceItemID6', 'RewardChoiceItemQuantity6',
                'LogTitle', 'LogDescription', 'QuestDescription', 'QuestCompletionLog',
                'RequiredItemId1', 'RequiredItemCount1', 'RequiredItemId2', 'RequiredItemCount2', 'VerifiedBuild']
        vals = [f'@QUEST+{i}', '2', '@QUEST_LEVEL', '@QUEST_LEVEL', '0', '1', '0', '0']
        for lid in ch:
            vals += [f'@ITEM+{lid}' if lid else '0', '1' if lid else '0']
        vals += [q(title), q(log), q(desc), q('Return to Lysandra Inkwell.'), str(LIGHT_PARCHMENT), '5', str(MOONGLOW_INK), '1', '0']
        w('INSERT INTO `quest_template` (' + ', '.join(f'`{c}`' for c in cols) + ') VALUES (' + ', '.join(vals) + ');')
        w(f'INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+{i}, {cls});')
        w(f'INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+{i}, {q(reward)});')
        w(f'INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+{i}, {q("Do you have the parchment and the ink?")});')
        w(f'INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+{i});')
        w(f'INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+{i});')
    out.append('')
    open(sys.argv[2], 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
    for f in fails:
        print('animation check fails (look is hidden while Temucraft.Glyphs.AnimCheck = 1):', f)
    print(f'{len(LOOKS)} looks written to {sys.argv[2]}')


if __name__ == '__main__':
    main()
