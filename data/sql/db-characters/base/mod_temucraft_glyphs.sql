-- mod-temucraft-glyphs: looks each account has learned, and the look each character chose per pet or form.
CREATE TABLE IF NOT EXISTS `mod_temucraft_glyph_unlock` (
  `account` int unsigned NOT NULL,
  `look` int unsigned NOT NULL,
  PRIMARY KEY (`account`, `look`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='mod-temucraft-glyphs: looks learned per account';

-- kind: 1 summon by creature entry, 2 hunter pet family, 3 shapeshift form (same as mod_temucraft_glyph_look)
CREATE TABLE IF NOT EXISTS `mod_temucraft_glyph_choice` (
  `guid` int unsigned NOT NULL,
  `kind` tinyint unsigned NOT NULL,
  `target` int unsigned NOT NULL,
  `look` int unsigned NOT NULL,
  PRIMARY KEY (`guid`, `kind`, `target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='mod-temucraft-glyphs: look chosen per character';
