-- 0002_couplet: the smallest key shape the GetCouplet example slice and the synthetic fixture need.
-- FOUNDATION PLACEHOLDER: the key-graph migration from the design packet (docs/packet/tdd.html) replaces this file
-- before anything is deployed. Until a database outside dev has run it, replacing it in place is safe.

create table key_couplet (
    id     text primary key check (id ~ '^[a-z0-9-]{1,64}$'),
    key_id text not null,
    title  text not null
);

create table key_lead (
    couplet_id  text not null references key_couplet (id) on delete cascade,
    label       text not null,               -- "1a", "1b"
    position    smallint not null check (position in (1, 2)),
    text        text not null,               -- original key wording
    next_couplet_id text references key_couplet (id),
    taxon_name  text,                        -- set when the lead ends at a name
    primary key (couplet_id, position),
    check ((next_couplet_id is null) <> (taxon_name is null))
);

create index key_couplet_key_id on key_couplet (key_id);
