-- mod-temucraft-glyphs: its player commands (all under .temucraft) as RBAC permissions 101750-101799. Linked to the stock player
-- role 195 and the Temucraft player role 1010, so every account has them by default. To take one away, remove its
-- link here (or deny it per account with .rbac account deny <account> <id>); to give it to staff only, link it to
-- 1011-1014 instead.
DELETE FROM `rbac_linked_permissions` WHERE `linkedId` BETWEEN 101750 AND 101799;
DELETE FROM `rbac_permissions` WHERE `id` BETWEEN 101750 AND 101799;
INSERT INTO `rbac_permissions` (`id`, `name`) VALUES
(101750, 'Command: temucraft glyph'),
(101751, 'Command: temucraft glyph menu'),
(101752, 'Command: temucraft glyph list'),
(101753, 'Command: temucraft glyph apply'),
(101754, 'Command: temucraft glyph reset');
INSERT INTO `rbac_linked_permissions` (`id`, `linkedId`) VALUES
(195, 101750),
(1010, 101750),
(195, 101751),
(1010, 101751),
(195, 101752),
(1010, 101752),
(195, 101753),
(1010, 101753),
(195, 101754),
(1010, 101754);
