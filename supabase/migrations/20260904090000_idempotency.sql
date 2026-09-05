-- ============================================================================
-- 0010  Idempotency keys
-- ----------------------------------------------------------------------------
-- Design ref: backend-design.md §14.4.1, §14.4.2, §13
--
-- The client retries indefinitely on an unreliable network and cannot tell
-- "request lost" from "response lost", so every mutating endpoint replays a
-- stored response for a repeated Idempotency-Key.
--
-- This lives in Postgres rather than in the API's memory for two reasons: an
-- in-process cache loses every key on deploy, which is exactly when clients
-- are retrying, and a second API instance would replay nothing at all.
-- ============================================================================

create table public.idempotency_keys (
  user_id     uuid        not null references auth.users(id) on delete cascade,
  key         text        not null check (char_length(key) between 8 and 255),
  endpoint    text        not null,

  -- sha256 of the canonicalised request body. A repeat of the same key with a
  -- different body is a client bug, not a retry, and must not execute (§14.4.2).
  fingerprint text        not null,

  -- Null while the original request is still in flight. A second request
  -- arriving in that window gets 409, not a duplicate execution.
  status      smallint    check (status is null or status between 100 and 599),
  response    jsonb,

  created_at  timestamptz not null default now(),

  -- Composite, and user_id comes first for a reason: a global key namespace
  -- would let one caller present another caller's key and be handed their
  -- response. That is a cross-tenant leak through the retry path.
  primary key (user_id, key)
);

comment on table public.idempotency_keys is
  'Stored responses for replayed Idempotency-Key requests (backend-design.md §14.4). Purged after 24h.';

comment on column public.idempotency_keys.status is
  'Null means in flight. 5xx responses are never stored - the row is deleted so the key stays reusable and a retry can succeed.';

alter table public.idempotency_keys enable row level security;

-- Owner-scoped, so this table is reachable on the API's ordinary RLS-subject
-- connection and needs no service-role access (§8.4.2).
create policy idempotency_owner_all on public.idempotency_keys
  for all using ((select auth.uid()) = user_id)
          with check ((select auth.uid()) = user_id);

-- Supports the 24h purge below. The primary key already covers the lookup.
create index idempotency_created_idx on public.idempotency_keys (created_at);

-- ----------------------------------------------------------------------------
-- 24h retention (§14.4.2)
--
-- The client's backoff never stretches beyond a day, and retaining keys longer
-- only widens the window in which a fingerprint mismatch can 422 a request the
-- client has long forgotten sending.
-- ----------------------------------------------------------------------------
create or replace function public.purge_idempotency_keys()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  deleted int;
begin
  delete from public.idempotency_keys
   where created_at < now() - interval '24 hours';

  get diagnostics deleted = row_count;
  raise log 'purge_idempotency_keys: deleted % rows', deleted;
  return deleted;
end;
$$;

-- Unschedule first so a local `supabase db reset` does not accumulate
-- duplicate jobs, matching the pattern in …090800_maintenance.sql.
do $$
begin
  begin
    perform cron.unschedule('purge-idempotency-keys');
  exception when others then
    null;  -- job did not exist
  end;
end;
$$;

select cron.schedule('purge-idempotency-keys', '15 3 * * *',
                     $$ select public.purge_idempotency_keys(); $$);
