-- 0001_service_roles: one Postgres login role per service, none of them superuser.
--
--   fieldkey_owner   the `migrate` service: owns schema public and every table in it (DDL lives here only)
--   fieldkey_web     the `app` service: select/insert/update/delete on tables, no DDL
--   fieldkey_worker  the `worker` service: same table rights as web, no DDL
--
-- Run by the bootstrap superuser (POSTGRES_USER), before migrations, with psql variables for the passwords:
--   psql -v ON_ERROR_STOP=1 -v owner_password=... -v web_password=... -v worker_password=... -f 0001_service_roles.sql
-- The `db-roles` service in docker-compose.yml and deploy/compose.prod.yml does exactly that; CI's db job too.
-- Idempotent: safe to re-run on every deploy (it also resets the passwords to the ones passed in).
-- The superuser stays for this file, backups and break-glass only; no service connects as it.

-- Roles (create if missing), then pin their attributes every run.
select format('create role %I', r)
from unnest(array['fieldkey_owner', 'fieldkey_web', 'fieldkey_worker']) as r
where not exists (select 1 from pg_roles where rolname = r)
\gexec

alter role fieldkey_owner  with login nosuperuser nocreatedb nocreaterole noreplication nobypassrls password :'owner_password';
alter role fieldkey_web    with login nosuperuser nocreatedb nocreaterole noreplication nobypassrls password :'web_password';
alter role fieldkey_worker with login nosuperuser nocreatedb nocreaterole noreplication nobypassrls password :'worker_password';

-- Database: only these roles (and the superuser) may connect.
select format('revoke all on database %I from public', current_database())
\gexec
select format('grant connect on database %I to fieldkey_owner, fieldkey_web, fieldkey_worker', current_database())
\gexec

-- Schema: the migrate role owns it; nobody else may create in it.
alter schema public owner to fieldkey_owner;
revoke all on schema public from public;
grant usage on schema public to fieldkey_web, fieldkey_worker;

-- Objects made before this file ran (an older dev volume migrated as the superuser) move to the owner.
-- Sequences owned by a column (serial / identity) follow their table, so they're skipped.
select format('alter %s %I.%I owner to fieldkey_owner',
              case c.relkind when 'S' then 'sequence' when 'v' then 'view' when 'm' then 'materialized view' else 'table' end,
              n.nspname, c.relname)
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relkind in ('r', 'p', 'S', 'v', 'm')
  and c.relowner <> 'fieldkey_owner'::regrole
  and not (c.relkind = 'S' and exists (
      select 1 from pg_depend d where d.classid = 'pg_class'::regclass and d.objid = c.oid and d.deptype in ('a', 'i')))
\gexec

-- Table rights: data only (no truncate, references or trigger), for what exists now and what migrations add later.
grant select, insert, update, delete on all tables in schema public to fieldkey_web, fieldkey_worker;
grant usage, select on all sequences in schema public to fieldkey_web, fieldkey_worker;
alter default privileges for role fieldkey_owner in schema public
    grant select, insert, update, delete on tables to fieldkey_web, fieldkey_worker;
alter default privileges for role fieldkey_owner in schema public
    grant usage, select on sequences to fieldkey_web, fieldkey_worker;
