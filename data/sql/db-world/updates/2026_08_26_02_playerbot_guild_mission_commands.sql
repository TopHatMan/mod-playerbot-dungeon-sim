DELETE FROM `command` WHERE `name` IN
    ('dngsim mission', 'dngsim mission roster', 'dngsim mission dungeons',
     'dngsim mission send', 'dngsim mission status');

INSERT INTO `command` (`name`, `security`, `help`) VALUES
('dngsim mission', 0, 'Syntax: .dngsim mission roster|dungeons|send|status'),
('dngsim mission roster', 0, 'List online prefixed-account support bots in your guild.'),
('dngsim mission dungeons', 0, 'List available endgame dungeon missions.'),
('dngsim mission send', 0, 'Syntax: .dngsim mission send <dungeonTemplateId>'),
('dngsim mission status', 0, 'List active missions for your guild.');
