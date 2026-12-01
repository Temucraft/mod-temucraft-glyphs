-- mod-temucraft-glyphs: glyphs of look (written by tools/build_glyphs_sql.py; change the script, not this file). Re-runnable.
SET @VENDOR := 608840; SET @ITEM := 608840; SET @QUEST := 608892; SET @GUID := 5100100; SET @TEXT := 608840;
SET @SPELL := 18282;      -- the spell the client casts when the glyph is used (the module script does the work)
SET @PRICE := 50000;      -- vendor price in copper (5 gold); the shop price is set in the conf file
SET @DROP := 1.5;         -- drop chance in percent from the creatures that carry a glyph
SET @QUEST_LEVEL := 20;   -- level of the class quests

-- looks. Kind: 1 summon by creature entry, 2 hunter pet family, 3 shapeshift form. RaceMask/ClassMask 0 = all.
-- Anim: animations the model has; AnimNeed: what the normal model of that pet or form has (Model Animation Checker bits:
-- 1 walk/run, 2 jump, 4 fall, 8 swim, 16 strafe, 32 attack, 64 cast, 128 death, 256 sit, 512 mounted).
-- Source: 1 glyph vendor, 2 shop, 4 drop, 8 class quest, 16 Inscription.
CREATE TABLE IF NOT EXISTS `mod_temucraft_glyph_look` (
  `ID` int unsigned NOT NULL, `Name` varchar(64) NOT NULL DEFAULT '', `Kind` tinyint unsigned NOT NULL, `Target` int unsigned NOT NULL,
  `Display` int unsigned NOT NULL, `Scale` float NOT NULL DEFAULT 1, `RaceMask` int unsigned NOT NULL DEFAULT 0,
  `ClassMask` int unsigned NOT NULL DEFAULT 0, `Anim` int unsigned NOT NULL DEFAULT 0, `AnimNeed` int unsigned NOT NULL DEFAULT 0,
  `Item` int unsigned NOT NULL DEFAULT 0, `Source` tinyint unsigned NOT NULL DEFAULT 0, `Comment` varchar(128) NOT NULL DEFAULT '',
  PRIMARY KEY (`ID`), KEY `Item` (`Item`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='mod-temucraft-glyphs: looks';
DELETE FROM `mod_temucraft_glyph_look`;
INSERT INTO `mod_temucraft_glyph_look` (`ID`, `Name`, `Kind`, `Target`, `Display`, `Scale`, `RaceMask`, `ClassMask`, `Anim`, `AnimNeed`, `Item`, `Source`, `Comment`) VALUES
(1, 'Glyph of the Jade Imp', 1, 416, 7552, 1.0, 0, 256, 233, 161, @ITEM+1, 25, 'Imp'),
(2, 'Glyph of the Fel Imp', 1, 416, 16890, 0.6, 0, 256, 233, 161, @ITEM+2, 9, 'Imp'),
(3, 'Glyph of the Voidcaller', 1, 1860, 17704, 0.8, 0, 256, 233, 161, @ITEM+3, 9, 'Voidwalker'),
(4, 'Glyph of the Void Lord', 1, 1860, 26214, 0.35, 0, 256, 233, 161, @ITEM+4, 2, 'Voidwalker'),
(5, 'Glyph of the Azure Succubus', 1, 1863, 2737, 1.0, 0, 256, 233, 161, @ITEM+5, 25, 'Succubus'),
(6, 'Glyph of the Crimson Succubus', 1, 1863, 22671, 1.0, 0, 256, 233, 161, @ITEM+6, 9, 'Succubus'),
(7, 'Glyph of the Felhound', 1, 417, 1913, 0.6, 0, 256, 233, 161, @ITEM+7, 4, 'Felhunter'),
(8, 'Glyph of the Felguard Destroyer', 1, 17252, 18251, 0.5, 0, 256, 239, 161, @ITEM+8, 9, 'Felguard'),
(9, 'Glyph of the Wrathguard', 1, 17252, 20045, 0.75, 0, 256, 225, 161, @ITEM+9, 4, 'Felguard'),
(10, 'Glyph of the Abyssal', 1, 89, 18139, 0.4, 0, 256, 233, 161, @ITEM+10, 4, 'Infernal'),
(11, 'Glyph of the Outland Doomguard', 1, 11859, 18169, 0.6, 0, 256, 239, 161, @ITEM+11, 2, 'Doomguard'),
(12, 'Glyph of the Eredar', 3, 22, 19949, 0.4, 0, 256, 1023, 191, @ITEM+12, 2, 'Metamorphosis'),
(13, 'Glyph of the Ravenous Ghoul', 1, 26125, 30647, 0.8, 0, 32, 767, 161, @ITEM+13, 9, 'Risen Ghoul'),
(14, 'Glyph of the Geist', 1, 26125, 26577, 0.35, 0, 32, 239, 161, @ITEM+14, 2, 'Risen Ghoul'),
(15, 'Glyph of the Pale Ghouls', 1, 24207, 1065, 1.0, 0, 32, 767, 161, @ITEM+15, 25, 'Army of the Dead'),
(16, 'Glyph of the Ivory Gargoyle', 1, 27829, 26800, 0.7, 0, 32, 225, 161, @ITEM+16, 4, 'Ebon Gargoyle'),
(17, 'Glyph of the Stone Gargoyle', 1, 27829, 26803, 0.7, 0, 32, 225, 161, @ITEM+17, 25, 'Ebon Gargoyle'),
(18, 'Glyph of the Sea Elemental', 1, 510, 5450, 0.65, 0, 128, 233, 161, @ITEM+18, 4, 'Water Elemental'),
(19, 'Glyph of the Crimson Water Elemental', 1, 510, 17045, 0.85, 0, 128, 233, 161, @ITEM+19, 25, 'Water Elemental'),
(20, 'Glyph of the Ice Elemental', 1, 510, 21910, 1.1, 0, 128, 225, 161, @ITEM+20, 4, 'Water Elemental'),
(21, 'Glyph of the Shadow Wolves', 1, 29264, 782, 1.0, 0, 64, 511, 161, @ITEM+21, 9, 'Feral Spirit'),
(22, 'Glyph of the Frost Wolves', 1, 29264, 10278, 0.9, 0, 64, 255, 161, @ITEM+22, 9, 'Feral Spirit'),
(23, 'Glyph of the Verdant Flame', 1, 15438, 9449, 1.4, 0, 64, 225, 161, @ITEM+23, 25, 'Greater Fire Elemental'),
(24, 'Glyph of the Obsidian Elemental', 1, 15352, 2075, 1.4, 0, 64, 225, 161, @ITEM+24, 9, 'Greater Earth Elemental'),
(25, 'Glyph of the Spectral Wolf', 3, 16, 21114, 0.7, 0, 64, 511, 191, @ITEM+25, 2, 'Ghost Wolf'),
(26, 'Glyph of the Frostwolf', 3, 16, 10278, 0.8, 162, 64, 255, 191, @ITEM+26, 9, 'Ghost Wolf'),
(27, 'Glyph of the Black Wolf', 3, 16, 782, 0.9, 1024, 64, 511, 191, @ITEM+27, 9, 'Ghost Wolf'),
(28, 'Glyph of the Albino Shadowfiend', 1, 19668, 18082, 1.0, 0, 16, 233, 161, @ITEM+28, 25, 'Shadowfiend'),
(29, 'Glyph of the Shade', 1, 19668, 4629, 1.0, 0, 16, 225, 161, @ITEM+29, 4, 'Shadowfiend'),
(30, 'Glyph of the Ancient Treants', 1, 1964, 2077, 0.7, 0, 1024, 511, 161, @ITEM+30, 25, 'Force of Nature treants'),
(31, 'Glyph of the Withered Treants', 1, 1964, 8824, 0.4, 0, 1024, 511, 161, @ITEM+31, 9, 'Force of Nature treants'),
(32, 'Glyph of the Shadow Panther', 3, 1, 633, 0.8, 0, 1024, 511, 191, @ITEM+32, 4, 'Cat Form'),
(33, 'Glyph of the Snow Leopard', 3, 1, 4472, 0.9, 0, 1024, 511, 191, @ITEM+33, 9, 'Cat Form'),
(34, 'Glyph of the Arctic Grizzly', 3, 5, 10618, 0.5, 0, 1024, 511, 191, @ITEM+34, 6, 'Bear and Dire Bear Form'),
(35, 'Glyph of the Plagued Bear', 3, 5, 1082, 0.7, 0, 1024, 511, 191, @ITEM+35, 4, 'Bear and Dire Bear Form'),
(36, 'Glyph of the Winter Wolf', 3, 3, 10278, 0.65, 0, 1024, 255, 191, @ITEM+36, 9, 'Travel Form'),
(37, 'Glyph of the Raven Lord', 3, 31, 21473, 0.4, 0, 1024, 255, 189, @ITEM+37, 17, 'Moonkin Form'),
(38, 'Glyph of the Withered Ancient', 3, 2, 8824, 0.4, 0, 1024, 511, 191, @ITEM+38, 16, 'Tree of Life'),
(39, 'Glyph of the Eagle', 3, 29, 25008, 0.7, 0, 1024, 489, 169, @ITEM+39, 2, 'Flight Form and Swift Flight Form'),
(40, 'Glyph of the Elder Ancient', 3, 2, 2077, 0.7, 0, 1024, 511, 191, @ITEM+40, 1, 'Tree of Life'),
(41, 'Glyph of the Black Worg', 2, 1, 11421, 1.0, 0, 4, 255, 161, @ITEM+41, 9, 'hunter pets: wolves'),
(42, 'Glyph of the Plagued Wolf', 2, 1, 9280, 0.8, 0, 4, 511, 161, @ITEM+42, 9, 'hunter pets: wolves'),
(43, 'Glyph of the Frostsaber', 2, 2, 9953, 0.8, 0, 4, 511, 161, @ITEM+43, 4, 'hunter pets: cats'),
(44, 'Glyph of the White Lion', 2, 2, 10114, 0.6, 0, 4, 511, 161, @ITEM+44, 4, 'hunter pets: cats'),
(45, 'Glyph of the Ice Claw', 2, 4, 8840, 1.0, 0, 4, 511, 161, @ITEM+45, 4, 'hunter pets: bears'),
(46, 'Glyph of the Undead Boar', 2, 5, 6121, 1.0, 0, 4, 235, 161, @ITEM+46, 13, 'hunter pets: boars'),
(47, 'Glyph of the Obsidian Raptor', 2, 11, 5291, 0.6, 0, 4, 255, 161, @ITEM+47, 4, 'hunter pets: raptors'),
(48, 'Glyph of the Outland Vulture', 2, 7, 17089, 0.9, 0, 4, 233, 161, @ITEM+48, 4, 'hunter pets: carrion birds'),
(49, 'Glyph of the Black Devilsaur', 2, 39, 5238, 1.0, 0, 4, 233, 161, @ITEM+49, 4, 'hunter pets: devilsaurs'),
(50, 'Glyph of the Snow Owl', 2, 26, 10833, 0.7, 0, 4, 233, 161, @ITEM+50, 13, 'hunter pets: birds of prey'),
(51, 'Glyph of the Ghost Saber', 2, 46, 4472, 1.0, 0, 4, 511, 161, @ITEM+51, 2, 'hunter pets: spirit beasts');

-- the glyph items: using one teaches the look to the whole account (item script item_temucraft_glyph)
DELETE FROM `item_template` WHERE `entry` BETWEEN @ITEM+1 AND @ITEM+51;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellcooldown_1`, `spellcategorycooldown_1`, `bonding`, `description`, `Material`, `ScriptName`, `VerifiedBuild`) VALUES
(@ITEM+1, 16, 9, -1, 'Glyph of the Jade Imp', 58841, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Imp (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+2, 16, 9, -1, 'Glyph of the Fel Imp', 58841, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Imp (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+3, 16, 9, -1, 'Glyph of the Voidcaller', 58841, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Voidwalker (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+4, 16, 9, -1, 'Glyph of the Void Lord', 58841, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Voidwalker (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+5, 16, 9, -1, 'Glyph of the Azure Succubus', 58841, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Succubus (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+6, 16, 9, -1, 'Glyph of the Crimson Succubus', 58841, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Succubus (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+7, 16, 9, -1, 'Glyph of the Felhound', 58841, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Felhunter (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+8, 16, 9, -1, 'Glyph of the Felguard Destroyer', 58841, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Felguard (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+9, 16, 9, -1, 'Glyph of the Wrathguard', 58841, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Felguard (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+10, 16, 9, -1, 'Glyph of the Abyssal', 58841, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Infernal (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+11, 16, 9, -1, 'Glyph of the Outland Doomguard', 58841, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Doomguard (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+12, 16, 9, -1, 'Glyph of the Eredar', 58841, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Metamorphosis (Warlock). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+13, 16, 6, -1, 'Glyph of the Ravenous Ghoul', 58825, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Risen Ghoul (Death Knight). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+14, 16, 6, -1, 'Glyph of the Geist', 58825, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Risen Ghoul (Death Knight). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+15, 16, 6, -1, 'Glyph of the Pale Ghouls', 58825, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Army of the Dead (Death Knight). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+16, 16, 6, -1, 'Glyph of the Ivory Gargoyle', 58825, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Ebon Gargoyle (Death Knight). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+17, 16, 6, -1, 'Glyph of the Stone Gargoyle', 58825, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Ebon Gargoyle (Death Knight). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+18, 16, 8, -1, 'Glyph of the Sea Elemental', 58830, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Water Elemental (Mage). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+19, 16, 8, -1, 'Glyph of the Crimson Water Elemental', 58830, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Water Elemental (Mage). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+20, 16, 8, -1, 'Glyph of the Ice Elemental', 58830, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Water Elemental (Mage). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+21, 16, 7, -1, 'Glyph of the Shadow Wolves', 58839, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Feral Spirit (Shaman). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+22, 16, 7, -1, 'Glyph of the Frost Wolves', 58839, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Feral Spirit (Shaman). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+23, 16, 7, -1, 'Glyph of the Verdant Flame', 58839, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Greater Fire Elemental (Shaman). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+24, 16, 7, -1, 'Glyph of the Obsidian Elemental', 58839, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Greater Earth Elemental (Shaman). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+25, 16, 7, -1, 'Glyph of the Spectral Wolf', 58839, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Ghost Wolf (Shaman). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+26, 16, 7, -1, 'Glyph of the Frostwolf', 58839, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Ghost Wolf (Shaman). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+27, 16, 7, -1, 'Glyph of the Black Wolf', 58839, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Ghost Wolf (Shaman). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+28, 16, 5, -1, 'Glyph of the Albino Shadowfiend', 58834, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Shadowfiend (Priest). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+29, 16, 5, -1, 'Glyph of the Shade', 58834, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Shadowfiend (Priest). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+30, 16, 11, -1, 'Glyph of the Ancient Treants', 58828, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Force of Nature treants (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+31, 16, 11, -1, 'Glyph of the Withered Treants', 58828, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Force of Nature treants (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+32, 16, 11, -1, 'Glyph of the Shadow Panther', 58828, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Cat Form (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+33, 16, 11, -1, 'Glyph of the Snow Leopard', 58828, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Cat Form (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+34, 16, 11, -1, 'Glyph of the Arctic Grizzly', 58828, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Bear and Dire Bear Form (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+35, 16, 11, -1, 'Glyph of the Plagued Bear', 58828, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Bear and Dire Bear Form (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+36, 16, 11, -1, 'Glyph of the Winter Wolf', 58828, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Travel Form (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+37, 16, 11, -1, 'Glyph of the Raven Lord', 58828, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Moonkin Form (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+38, 16, 11, -1, 'Glyph of the Withered Ancient', 58828, 1, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Tree of Life (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+39, 16, 11, -1, 'Glyph of the Eagle', 58828, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Flight Form and Swift Flight Form (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+40, 16, 11, -1, 'Glyph of the Elder Ancient', 58828, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your Tree of Life (Druid). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+41, 16, 3, -1, 'Glyph of the Black Worg', 58829, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your wolves (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+42, 16, 3, -1, 'Glyph of the Plagued Wolf', 58829, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your wolves (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+43, 16, 3, -1, 'Glyph of the Frostsaber', 58829, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your cats (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+44, 16, 3, -1, 'Glyph of the White Lion', 58829, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your cats (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+45, 16, 3, -1, 'Glyph of the Ice Claw', 58829, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your bears (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+46, 16, 3, -1, 'Glyph of the Undead Boar', 58829, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your boars (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+47, 16, 3, -1, 'Glyph of the Obsidian Raptor', 58829, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your raptors (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+48, 16, 3, -1, 'Glyph of the Outland Vulture', 58829, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your carrion birds (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+49, 16, 3, -1, 'Glyph of the Black Devilsaur', 58829, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your devilsaurs (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+50, 16, 3, -1, 'Glyph of the Snow Owl', 58829, 1, 0, 1, @PRICE, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your birds of prey (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0),
(@ITEM+51, 16, 3, -1, 'Glyph of the Ghost Saber', 58829, 3, 0, 1, 0, 0, 0, -1, -1, 20, 0, 0, 20, @SPELL, 0, -1, -1, -1, 2, 'Teaches your account a new look for your spirit beasts (Hunter). Choose it with .temucraft glyph.', -1, 'item_temucraft_glyph', 0);

-- the glyph vendor (gossip: buy, choose looks, inscribe), one beside the innkeeper of each capital
DELETE FROM `creature_template` WHERE `entry` = @VENDOR;
DELETE FROM `creature_template_model` WHERE `CreatureID` = @VENDOR;
INSERT INTO `creature_template` (`entry`, `name`, `subname`, `IconName`, `minlevel`, `maxlevel`, `faction`, `npcflag`, `speed_walk`, `speed_run`, `unit_class`, `unit_flags`, `type`, `type_flags`, `flags_extra`, `ScriptName`, `VerifiedBuild`) VALUES
(@VENDOR, 'Lysandra Inkwell', 'Glyphs of Look', 'Buy', 80, 80, 35, 131, 1, 1.14286, 1, 2, 7, 0, 2, 'npc_temucraft_glyph_vendor', 0);
INSERT INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) VALUES (@VENDOR, 0, 27261, 1, 1, 0);
DELETE FROM `npc_text` WHERE `ID` = @TEXT;
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `Probability0`) VALUES (@TEXT, 'A demon in a new skin, a wolf of frost instead of spirit, a bear white as snow. A glyph of look changes how your companions and forms appear, and once learned it is yours on every character of your account.', 'A demon in a new skin, a wolf of frost instead of spirit, a bear white as snow. A glyph of look changes how your companions and forms appear, and once learned it is yours on every character of your account.', 1);
-- each class sees only its own glyphs
DELETE FROM `npc_vendor` WHERE `entry` = @VENDOR;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = @VENDOR;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`, `VerifiedBuild`) VALUES
(@VENDOR, 0, @ITEM+1, 0, 0, 0, 0),
(@VENDOR, 1, @ITEM+2, 0, 0, 0, 0),
(@VENDOR, 2, @ITEM+3, 0, 0, 0, 0),
(@VENDOR, 3, @ITEM+5, 0, 0, 0, 0),
(@VENDOR, 4, @ITEM+6, 0, 0, 0, 0),
(@VENDOR, 5, @ITEM+8, 0, 0, 0, 0),
(@VENDOR, 6, @ITEM+13, 0, 0, 0, 0),
(@VENDOR, 7, @ITEM+15, 0, 0, 0, 0),
(@VENDOR, 8, @ITEM+17, 0, 0, 0, 0),
(@VENDOR, 9, @ITEM+19, 0, 0, 0, 0),
(@VENDOR, 10, @ITEM+21, 0, 0, 0, 0),
(@VENDOR, 11, @ITEM+22, 0, 0, 0, 0),
(@VENDOR, 12, @ITEM+23, 0, 0, 0, 0),
(@VENDOR, 13, @ITEM+24, 0, 0, 0, 0),
(@VENDOR, 14, @ITEM+26, 0, 0, 0, 0),
(@VENDOR, 15, @ITEM+27, 0, 0, 0, 0),
(@VENDOR, 16, @ITEM+28, 0, 0, 0, 0),
(@VENDOR, 17, @ITEM+30, 0, 0, 0, 0),
(@VENDOR, 18, @ITEM+31, 0, 0, 0, 0),
(@VENDOR, 19, @ITEM+33, 0, 0, 0, 0),
(@VENDOR, 20, @ITEM+36, 0, 0, 0, 0),
(@VENDOR, 21, @ITEM+37, 0, 0, 0, 0),
(@VENDOR, 22, @ITEM+40, 0, 0, 0, 0),
(@VENDOR, 23, @ITEM+41, 0, 0, 0, 0),
(@VENDOR, 24, @ITEM+42, 0, 0, 0, 0),
(@VENDOR, 25, @ITEM+46, 0, 0, 0, 0),
(@VENDOR, 26, @ITEM+50, 0, 0, 0, 0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, @VENDOR, @ITEM+1, 0, 0, 15, 0, 256, 0, 0, 0, 0, 0, '', 'Glyph vendor: Warlock only'),
(23, @VENDOR, @ITEM+2, 0, 0, 15, 0, 256, 0, 0, 0, 0, 0, '', 'Glyph vendor: Warlock only'),
(23, @VENDOR, @ITEM+3, 0, 0, 15, 0, 256, 0, 0, 0, 0, 0, '', 'Glyph vendor: Warlock only'),
(23, @VENDOR, @ITEM+5, 0, 0, 15, 0, 256, 0, 0, 0, 0, 0, '', 'Glyph vendor: Warlock only'),
(23, @VENDOR, @ITEM+6, 0, 0, 15, 0, 256, 0, 0, 0, 0, 0, '', 'Glyph vendor: Warlock only'),
(23, @VENDOR, @ITEM+8, 0, 0, 15, 0, 256, 0, 0, 0, 0, 0, '', 'Glyph vendor: Warlock only'),
(23, @VENDOR, @ITEM+13, 0, 0, 15, 0, 32, 0, 0, 0, 0, 0, '', 'Glyph vendor: Death Knight only'),
(23, @VENDOR, @ITEM+15, 0, 0, 15, 0, 32, 0, 0, 0, 0, 0, '', 'Glyph vendor: Death Knight only'),
(23, @VENDOR, @ITEM+17, 0, 0, 15, 0, 32, 0, 0, 0, 0, 0, '', 'Glyph vendor: Death Knight only'),
(23, @VENDOR, @ITEM+19, 0, 0, 15, 0, 128, 0, 0, 0, 0, 0, '', 'Glyph vendor: Mage only'),
(23, @VENDOR, @ITEM+21, 0, 0, 15, 0, 64, 0, 0, 0, 0, 0, '', 'Glyph vendor: Shaman only'),
(23, @VENDOR, @ITEM+22, 0, 0, 15, 0, 64, 0, 0, 0, 0, 0, '', 'Glyph vendor: Shaman only'),
(23, @VENDOR, @ITEM+23, 0, 0, 15, 0, 64, 0, 0, 0, 0, 0, '', 'Glyph vendor: Shaman only'),
(23, @VENDOR, @ITEM+24, 0, 0, 15, 0, 64, 0, 0, 0, 0, 0, '', 'Glyph vendor: Shaman only'),
(23, @VENDOR, @ITEM+26, 0, 0, 15, 0, 64, 0, 0, 0, 0, 0, '', 'Glyph vendor: Shaman only'),
(23, @VENDOR, @ITEM+27, 0, 0, 15, 0, 64, 0, 0, 0, 0, 0, '', 'Glyph vendor: Shaman only'),
(23, @VENDOR, @ITEM+28, 0, 0, 15, 0, 16, 0, 0, 0, 0, 0, '', 'Glyph vendor: Priest only'),
(23, @VENDOR, @ITEM+30, 0, 0, 15, 0, 1024, 0, 0, 0, 0, 0, '', 'Glyph vendor: Druid only'),
(23, @VENDOR, @ITEM+31, 0, 0, 15, 0, 1024, 0, 0, 0, 0, 0, '', 'Glyph vendor: Druid only'),
(23, @VENDOR, @ITEM+33, 0, 0, 15, 0, 1024, 0, 0, 0, 0, 0, '', 'Glyph vendor: Druid only'),
(23, @VENDOR, @ITEM+36, 0, 0, 15, 0, 1024, 0, 0, 0, 0, 0, '', 'Glyph vendor: Druid only'),
(23, @VENDOR, @ITEM+37, 0, 0, 15, 0, 1024, 0, 0, 0, 0, 0, '', 'Glyph vendor: Druid only'),
(23, @VENDOR, @ITEM+40, 0, 0, 15, 0, 1024, 0, 0, 0, 0, 0, '', 'Glyph vendor: Druid only'),
(23, @VENDOR, @ITEM+41, 0, 0, 15, 0, 4, 0, 0, 0, 0, 0, '', 'Glyph vendor: Hunter only'),
(23, @VENDOR, @ITEM+42, 0, 0, 15, 0, 4, 0, 0, 0, 0, 0, '', 'Glyph vendor: Hunter only'),
(23, @VENDOR, @ITEM+46, 0, 0, 15, 0, 4, 0, 0, 0, 0, 0, '', 'Glyph vendor: Hunter only'),
(23, @VENDOR, @ITEM+50, 0, 0, 15, 0, 4, 0, 0, 0, 0, 0, '', 'Glyph vendor: Hunter only');
DELETE FROM `creature` WHERE `guid` BETWEEN @GUID AND @GUID+9;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+0, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Stormwind' FROM `creature` WHERE `id` = 6740 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+1, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Orgrimmar' FROM `creature` WHERE `id` = 6929 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+2, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Ironforge' FROM `creature` WHERE `id` = 5111 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+3, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Undercity' FROM `creature` WHERE `id` = 6741 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+4, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Darnassus' FROM `creature` WHERE `id` = 6735 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+5, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Thunder Bluff' FROM `creature` WHERE `id` = 6746 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+6, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Exodar' FROM `creature` WHERE `id` = 16739 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+7, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Silvermoon' FROM `creature` WHERE `id` = 16618 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+8, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Dalaran' FROM `creature` WHERE `id` = 28687 ORDER BY `guid` LIMIT 1;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `Comment`) SELECT @GUID+9, @VENDOR, `map`, `zoneId`, `areaId`, 1, 1, `position_x`+2.5*COS(`orientation`+PI()/2), `position_y`+2.5*SIN(`orientation`+PI()/2), `position_z`, `orientation`, 300, 'Glyph vendor, Shattrath' FROM `creature` WHERE `id` = 19046 ORDER BY `guid` LIMIT 1;

-- Inscription: glyphs a scribe can write at the glyph vendor. SkillGrey: no more skill points from it at this skill.
CREATE TABLE IF NOT EXISTS `mod_temucraft_glyph_recipe` (
  `Item` int unsigned NOT NULL, `Skill` smallint unsigned NOT NULL DEFAULT 1, `SkillGrey` smallint unsigned NOT NULL DEFAULT 0,
  `Reagent1` int unsigned NOT NULL DEFAULT 0, `Count1` tinyint unsigned NOT NULL DEFAULT 0, `Reagent2` int unsigned NOT NULL DEFAULT 0,
  `Count2` tinyint unsigned NOT NULL DEFAULT 0, `Reagent3` int unsigned NOT NULL DEFAULT 0, `Count3` tinyint unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`Item`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='mod-temucraft-glyphs: Inscription';
DELETE FROM `mod_temucraft_glyph_recipe`;
INSERT INTO `mod_temucraft_glyph_recipe` (`Item`, `Skill`, `SkillGrey`, `Reagent1`, `Count1`, `Reagent2`, `Count2`, `Reagent3`, `Count3`) VALUES
(@ITEM+1, 75, 150, 39774, 1, 39354, 1, 0, 0),
(@ITEM+5, 125, 200, 43116, 1, 39354, 1, 0, 0),
(@ITEM+28, 125, 200, 43116, 1, 39354, 1, 0, 0),
(@ITEM+37, 175, 250, 43118, 1, 39354, 1, 0, 0),
(@ITEM+23, 200, 275, 43120, 1, 39354, 1, 0, 0),
(@ITEM+30, 200, 275, 43120, 1, 39354, 1, 0, 0),
(@ITEM+19, 250, 325, 43122, 1, 39502, 1, 0, 0),
(@ITEM+38, 300, 375, 43124, 1, 39502, 1, 0, 0),
(@ITEM+15, 375, 450, 43126, 2, 39502, 1, 0, 0),
(@ITEM+17, 400, 450, 43127, 1, 43126, 2, 39502, 1);

-- drops
DELETE FROM `creature_loot_template` WHERE `Item` BETWEEN @ITEM+1 AND @ITEM+51;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+7, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Felhound' FROM `creature_template` WHERE `entry` = 6010 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+9, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Wrathguard' FROM `creature_template` WHERE `entry` = 18975 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+10, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Abyssal' FROM `creature_template` WHERE `entry` = 19973 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+16, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Ivory Gargoyle' FROM `creature_template` WHERE `entry` = 32769 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+18, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Sea Elemental' FROM `creature_template` WHERE `entry` = 5461 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+20, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Ice Elemental' FROM `creature_template` WHERE `entry` = 23919 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+29, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Shade' FROM `creature_template` WHERE `entry` = 6133 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+32, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Shadow Panther' FROM `creature_template` WHERE `entry` = 684 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+34, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Arctic Grizzly' FROM `creature_template` WHERE `entry` = 26482 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+35, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Plagued Bear' FROM `creature_template` WHERE `entry` = 1815 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+43, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Frostsaber' FROM `creature_template` WHERE `entry` = 7431 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+43, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Frostsaber' FROM `creature_template` WHERE `entry` = 7433 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+44, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the White Lion' FROM `creature_template` WHERE `entry` = 10741 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+45, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Ice Claw' FROM `creature_template` WHERE `entry` = 1196 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+46, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Undead Boar' FROM `creature_template` WHERE `entry` = 16117 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+47, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Obsidian Raptor' FROM `creature_template` WHERE `entry` = 6508 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+48, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Outland Vulture' FROM `creature_template` WHERE `entry` = 16973 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+49, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Black Devilsaur' FROM `creature_template` WHERE `entry` = 6499 AND `lootid` > 0;
INSERT INTO `creature_loot_template` (`Entry`, `Item`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) SELECT `lootid`, @ITEM+50, 0, @DROP, 0, 1, 0, 1, 1, 'Glyph of the Snow Owl' FROM `creature_template` WHERE `entry` = 7456 AND `lootid` > 0;

-- class quests at the glyph vendor: bring parchment and ink, choose a glyph
DELETE FROM `quest_template` WHERE `ID` BETWEEN @QUEST AND @QUEST+6;
DELETE FROM `quest_template_addon` WHERE `ID` BETWEEN @QUEST AND @QUEST+6;
DELETE FROM `quest_offer_reward` WHERE `ID` BETWEEN @QUEST AND @QUEST+6;
DELETE FROM `quest_request_items` WHERE `ID` BETWEEN @QUEST AND @QUEST+6;
DELETE FROM `creature_queststarter` WHERE `id` = @VENDOR;
DELETE FROM `creature_questender` WHERE `id` = @VENDOR;
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestInfoID`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `VerifiedBuild`) VALUES (@QUEST+0, 2, @QUEST_LEVEL, @QUEST_LEVEL, 0, 1, 0, 0, @ITEM+1, 1, @ITEM+2, 1, @ITEM+3, 1, @ITEM+5, 1, @ITEM+6, 1, @ITEM+8, 1, 'A New Look', 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.', 'Every warlock I meet wants the same thing: to look like nobody else. Bring me light parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will teach every character of your account.', 'Return to Lysandra Inkwell.', 39354, 5, 39469, 1, 0);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+0, 256);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+0, 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.');
INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+0, 'Do you have the parchment and the ink?');
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+0);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+0);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestInfoID`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `VerifiedBuild`) VALUES (@QUEST+1, 2, @QUEST_LEVEL, @QUEST_LEVEL, 0, 1, 0, 0, @ITEM+13, 1, @ITEM+15, 1, @ITEM+17, 1, 0, 0, 0, 0, 0, 0, 'A New Look', 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.', 'Every death knight I meet wants the same thing: to look like nobody else. Bring me light parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will teach every character of your account.', 'Return to Lysandra Inkwell.', 39354, 5, 39469, 1, 0);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+1, 32);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+1, 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.');
INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+1, 'Do you have the parchment and the ink?');
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+1);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+1);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestInfoID`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `VerifiedBuild`) VALUES (@QUEST+2, 2, @QUEST_LEVEL, @QUEST_LEVEL, 0, 1, 0, 0, @ITEM+19, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'A New Look', 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.', 'Every mage I meet wants the same thing: to look like nobody else. Bring me light parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will teach every character of your account.', 'Return to Lysandra Inkwell.', 39354, 5, 39469, 1, 0);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+2, 128);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+2, 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.');
INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+2, 'Do you have the parchment and the ink?');
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+2);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+2);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestInfoID`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `VerifiedBuild`) VALUES (@QUEST+3, 2, @QUEST_LEVEL, @QUEST_LEVEL, 0, 1, 0, 0, @ITEM+21, 1, @ITEM+22, 1, @ITEM+23, 1, @ITEM+24, 1, 0, 0, 0, 0, 'A New Look', 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.', 'Every shaman I meet wants the same thing: to look like nobody else. Bring me light parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will teach every character of your account.', 'Return to Lysandra Inkwell.', 39354, 5, 39469, 1, 0);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+3, 64);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+3, 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.');
INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+3, 'Do you have the parchment and the ink?');
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+3);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+3);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestInfoID`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `VerifiedBuild`) VALUES (@QUEST+4, 2, @QUEST_LEVEL, @QUEST_LEVEL, 0, 1, 0, 0, @ITEM+28, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'A New Look', 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.', 'Every priest I meet wants the same thing: to look like nobody else. Bring me light parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will teach every character of your account.', 'Return to Lysandra Inkwell.', 39354, 5, 39469, 1, 0);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+4, 16);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+4, 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.');
INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+4, 'Do you have the parchment and the ink?');
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+4);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+4);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestInfoID`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `VerifiedBuild`) VALUES (@QUEST+5, 2, @QUEST_LEVEL, @QUEST_LEVEL, 0, 1, 0, 0, @ITEM+30, 1, @ITEM+31, 1, @ITEM+33, 1, @ITEM+36, 1, 0, 0, 0, 0, 'A New Look', 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.', 'Every druid I meet wants the same thing: to look like nobody else. Bring me light parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will teach every character of your account.', 'Return to Lysandra Inkwell.', 39354, 5, 39469, 1, 0);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+5, 1024);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+5, 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.');
INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+5, 'Do you have the parchment and the ink?');
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+5);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+5);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestInfoID`, `RewardXPDifficulty`, `RewardMoney`, `Flags`, `RewardChoiceItemID1`, `RewardChoiceItemQuantity1`, `RewardChoiceItemID2`, `RewardChoiceItemQuantity2`, `RewardChoiceItemID3`, `RewardChoiceItemQuantity3`, `RewardChoiceItemID4`, `RewardChoiceItemQuantity4`, `RewardChoiceItemID5`, `RewardChoiceItemQuantity5`, `RewardChoiceItemID6`, `RewardChoiceItemQuantity6`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `RequiredItemId2`, `RequiredItemCount2`, `VerifiedBuild`) VALUES (@QUEST+6, 2, @QUEST_LEVEL, @QUEST_LEVEL, 0, 1, 0, 0, @ITEM+41, 1, @ITEM+42, 1, @ITEM+46, 1, @ITEM+50, 1, 0, 0, 0, 0, 'A New Look', 'Bring 5 Light Parchment and 1 Moonglow Ink to Lysandra Inkwell.', 'Every hunter I meet wants the same thing: to look like nobody else. Bring me light parchment and a little moonglow ink, and I will write you a glyph of look. Choose well; the glyph will teach every character of your account.', 'Return to Lysandra Inkwell.', 39354, 5, 39469, 1, 0);
INSERT INTO `quest_template_addon` (`ID`, `AllowableClasses`) VALUES (@QUEST+6, 4);
INSERT INTO `quest_offer_reward` (`ID`, `RewardText`) VALUES (@QUEST+6, 'There. Read it once and the look is yours. Speak to me, or use .temucraft glyph, to choose it.');
INSERT INTO `quest_request_items` (`ID`, `CompletionText`) VALUES (@QUEST+6, 'Do you have the parchment and the ink?');
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (@VENDOR, @QUEST+6);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (@VENDOR, @QUEST+6);

-- Quest log header: each class quest under its class header (QuestSort.dbc) instead of 0 ("Missing header!")
UPDATE `quest_template` SET `QuestSortID` = CASE `ID` WHEN @QUEST+0 THEN -61 WHEN @QUEST+1 THEN -372 WHEN @QUEST+2 THEN -161
    WHEN @QUEST+3 THEN -82 WHEN @QUEST+4 THEN -262 WHEN @QUEST+5 THEN -263 WHEN @QUEST+6 THEN -261 END
WHERE `ID` BETWEEN @QUEST AND @QUEST+6;
