-- mod-temucraft-glyphs: its game master commands as RBAC permissions (101701-101702). Linked to the stock
-- game master / administrator roles and the Temucraft Entertainer / Administrator tiers. Grant or deny them per
-- account with .rbac account grant / deny, or link them to other roles.
DELETE FROM `rbac_linked_permissions` WHERE `linkedId` BETWEEN 101701 AND 101749;
DELETE FROM `rbac_permissions` WHERE `id` BETWEEN 101701 AND 101749;
INSERT INTO `rbac_permissions` (`id`, `name`) VALUES
(101701, 'Command: temucraft glyph unlock'),
(101702, 'Command: temucraft glyph reload');
INSERT INTO `rbac_linked_permissions` (`id`, `linkedId`) VALUES
(192, 101701),
(1014, 101701),
(192, 101702),
(1014, 101702);
