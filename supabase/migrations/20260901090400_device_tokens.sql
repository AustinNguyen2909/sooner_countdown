-- ============================================================================
-- 0005  Push token registry
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §6.6
-- Requirements: FR-SHR-09
-- ============================================================================

create table public.device_tokens (
  token       text        primary key,
  user_id     uuid        not null references auth.users(id) on delete cascade,
  platform    text        not null check (platform in ('ios','android')),
  app_version text        not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.device_tokens is
  'FCM tokens. Registered only for users with sync enabled - free users have nothing to sync and are never sent a push (§6.6).';

alter table public.device_tokens enable row level security;

create policy device_tokens_owner_all on public.device_tokens
  for all using ((select auth.uid()) = user_id)
          with check ((select auth.uid()) = user_id);

create trigger device_tokens_set_updated_at
  before update on public.device_tokens
  for each row execute function public.set_updated_at();

create index device_tokens_user_idx on public.device_tokens (user_id);

-- ----------------------------------------------------------------------------
-- Push fan-out trigger.
--
-- A Database Webhook calls the API service's POST /v1/webhooks/share-changed
-- when a shared event changes (backend-design.md §12.3).
-- The function sends a CONTENT-FREE wake signal; the device then pulls the
-- actual data over an authenticated channel. Event titles and dates never
-- enter Apple's or Google's infrastructure (§6.6).
--
-- Deployed as a Supabase Database Webhook rather than an in-transaction
-- pg_net call, so a slow or failing HTTP endpoint can never block or roll back
-- a user's write.
-- ----------------------------------------------------------------------------

-- Coalescing ledger: at most one push per share per 60s, so an owner editing a
-- title character by character does not fan out fifty wake-ups (§6.6).
create table public.share_push_ledger (
  share_id     uuid        primary key references public.shares(id) on delete cascade,
  last_sent_at timestamptz not null default now()
);

alter table public.share_push_ledger enable row level security;
-- No policies: service role only.

create or replace function public.should_send_share_push(p_share_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  recent boolean;
begin
  select (last_sent_at > now() - interval '60 seconds')
    into recent
  from public.share_push_ledger
  where share_id = p_share_id;

  if coalesce(recent, false) then
    return false;
  end if;

  insert into public.share_push_ledger (share_id, last_sent_at)
  values (p_share_id, now())
  on conflict (share_id) do update set last_sent_at = now();

  return true;
end;
$$;
