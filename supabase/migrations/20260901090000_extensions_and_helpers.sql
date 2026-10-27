-- ============================================================================
-- 0001  Extensions and shared helpers
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §4.1, §6.4
--
-- Conventions used by every later migration in this project:
--   * RLS is enabled on every table in `public`. No exceptions.
--   * Every SECURITY DEFINER function sets `search_path = ''` and fully
--     qualifies its object references. Without this a caller can shadow an
--     unqualified name and execute code as the definer.
--   * `updated_at` is always written by a server trigger, never by the client
--     (§6.4 — clock skew between offline devices makes client timestamps
--     unusable for conflict resolution once a row reaches the server).
-- ============================================================================

create extension if not exists pgcrypto with schema extensions;

-- ----------------------------------------------------------------------------
-- UUIDv7 — time-ordered ids, for index locality on sync (§4.1)
--
-- Clients generate their own v7 ids. backend-design.md §5.2.1 drops this
-- default from events.id and tags.id, so a missing id fails loudly.
--
-- NOTE FOR REVIEW: this is the widely-circulated community implementation.
-- Verify the emitted version/variant nibbles against an RFC 9562 validator
-- before relying on it for anything beyond ordering.
-- ----------------------------------------------------------------------------
create or replace function public.uuid_generate_v7()
returns uuid
language plpgsql
volatile
set search_path = ''
as $$
begin
  return encode(
    set_bit(
      set_bit(
        overlay(
          uuid_send(pg_catalog.gen_random_uuid())
          placing substring(
            int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint)
            from 3
          )
          from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex'
  )::uuid;
end;
$$;

comment on function public.uuid_generate_v7() is
  'Time-ordered UUID (v7). Clients usually supply their own; see technical-design.md §4.1.';

-- ----------------------------------------------------------------------------
-- Server-authoritative updated_at (§6.4)
-- ----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

comment on function public.set_updated_at() is
  'Overwrites any client-supplied updated_at with server time. Conflict resolution depends on this.';

-- ----------------------------------------------------------------------------
-- Share join codes are minted by the API, not here.
--
-- There was a generate_join_code() in this file. It is deliberately gone:
-- it used random(), which is not a CSPRNG, and share codes are the only
-- credential in this system that a stranger can guess. Generation now lives in
-- the API with crypto.randomInt over a 31-symbol alphabet
-- (backend-design.md §10.2.2); the shape is still enforced by the check
-- constraint on shares.join_code.
--
-- Do not reintroduce a SQL-side generator for convenience. A guessable-code
-- generator sitting in the schema is worse than no generator at all, because
-- the next caller has no reason to suspect it.
-- ----------------------------------------------------------------------------
