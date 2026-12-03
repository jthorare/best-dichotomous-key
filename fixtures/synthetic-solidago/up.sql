-- synthetic-solidago: synthetic, CC0, not for identification (SOURCE.md).
begin;
delete from key_couplet where key_id = 'synthetic-solidago';

insert into key_couplet (id, key_id, title) values
    ('solidago-1', 'synthetic-solidago', 'Inflorescence shape'),
    ('solidago-2', 'synthetic-solidago', 'Leaf shape'),
    ('solidago-3', 'synthetic-solidago', 'Stem surface');

insert into key_lead (couplet_id, label, position, text, next_couplet_id, taxon_name) values
    ('solidago-1', '1a', 1, 'Flower heads in a flat-topped cluster, about as wide as tall.', 'solidago-2', null),
    ('solidago-1', '1b', 2, 'Flower heads in a plume or wand, clearly longer than wide.', 'solidago-3', null),
    ('solidago-2', '2a', 1, 'Leaves broad and rough to the touch, the lower ones long-stalked.', null, 'Solidago rigida'),
    ('solidago-2', '2b', 2, 'Leaves narrow and smooth, without stalks.', null, 'Solidago ptarmicoides'),
    ('solidago-3', '3a', 1, 'Stem smooth, often with a whitish bloom that rubs off.', null, 'Solidago gigantea'),
    ('solidago-3', '3b', 2, 'Stem covered in short hairs, at least above the middle.', null, 'Solidago canadensis');
commit;
