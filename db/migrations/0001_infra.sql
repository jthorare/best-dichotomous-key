-- 0001_infra: shared infrastructure tables.
-- Applied by `Fieldkey.Worker migrate` (Fieldkey.Kernel.Data.MigrationRunner), one transaction per file, recorded in
-- schema_migration with its SHA-256. Never edit a migration that has run anywhere: add the next number instead.

-- Feature flags (the plan names it feature_flag so it never collides with the review `flag` table).
create table feature_flag (
    key         text primary key check (key ~ '^[a-z0-9][a-z0-9_.-]{0,63}$'),
    enabled     boolean not null default false,
    description text not null,
    owner       text not null,
    created_at  timestamptz not null default now()
);
