-- mod-temucraft-glyphs: its commands (all under .temucraft) as RBAC permissions 101750-101799. Every command is admin only by
-- default: linked to the administrator roles 192 and 1014. To give one to players, link it to 195 and 1010 here (or
-- grant it per account with .rbac account grant <account> <id>). "Temucraft: use ..." permissions are not
-- commands: they stay linked to the player roles so the items keep working.
DELETE FROM `rbac_linked_permissions` WHERE `linkedId` BETWEEN 101750 AND 101799;
DELETE FROM `rbac_permissions` WHERE `id` BETWEEN 101750 AND 101799;
INSERT INTO `rbac_permissions` (`id`, `name`) VALUES
(101750, 'Command: temucraft glyph'),
(101751, 'Command: temucraft glyph menu'),
(101752, 'Command: temucraft glyph list'),
(101753, 'Command: temucraft glyph apply'),
(101754, 'Command: temucraft glyph reset');
INSERT INTO `rbac_linked_permissions` (`id`, `linkedId`) VALUES
(192, 101750),
(1014, 101750),
(192, 101751),
(1014, 101751),
(192, 101752),
(1014, 101752),
(192, 101753),
(1014, 101753),
(192, 101754),
(1014, 101754);
