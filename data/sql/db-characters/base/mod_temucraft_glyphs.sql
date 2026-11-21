-- mod-temucraft-glyphs: looks each account has learned, and the look each character chose per pet or form.
-- kind 9 of the shared account collection
CREATE TABLE IF NOT EXISTS `mod_temucraft_account_collection` (
  `account` int unsigned NOT NULL, `kind` tinyint unsigned NOT NULL, `id` int unsigned NOT NULL,
  PRIMARY KEY (`account`, `kind`, `id`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Temucraft: account collections (kinds in mod-temucraft-account-wide)';
-- rows from the old `mod_temucraft_glyph_unlock` table, if this server still has it, then it goes
SET @old := (SELECT COUNT(*) FROM information_schema.TABLES WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = 'mod_temucraft_glyph_unlock');
SET @sql := IF(@old > 0, 'INSERT IGNORE INTO `mod_temucraft_account_collection` (`account`, `kind`, `id`) SELECT `account`, 9, `look` FROM `mod_temucraft_glyph_unlock`', 'DO 0');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
DROP TABLE IF EXISTS `mod_temucraft_glyph_unlock`;

-- kind: 1 summon by creature entry, 2 hunter pet family, 3 shapeshift form (same as mod_temucraft_glyph_look)
CREATE TABLE IF NOT EXISTS `mod_temucraft_glyph_choice` (
  `guid` int unsigned NOT NULL,
  `kind` tinyint unsigned NOT NULL,
  `target` int unsigned NOT NULL,
  `look` int unsigned NOT NULL,
  PRIMARY KEY (`guid`, `kind`, `target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='mod-temucraft-glyphs: look chosen per character';
