-- ============================================================================
-- 0002  Profiles and subscription entitlement
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §11.1, §13.1, §15
-- Requirements: FR-MON-02, FR-MON-06, FR-ADM-01
-- ============================================================================

-- ----------------------------------------------------------------------------
-- profiles — one row per auth user, created on signup (including anonymous)
-- ----------------------------------------------------------------------------
create table public.profiles (
  id           uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  is_staff     boolean     not null default false,
  locale       text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on column public.profiles.is_staff is
  'Gates the admin console (FR-ADM-01). Never settable by the user - see policy below.';

alter table public.profiles enable row level security;

create policy profiles_select_own on public.profiles
  for select using ((select auth.uid()) = id);

create policy profiles_update_own on public.profiles
  for update using ((select auth.uid()) = id)
              with check ((select auth.uid()) = id);

-- Deliberately no INSERT policy: rows are created by the trigger below,
-- which runs as definer. A user cannot fabricate a profile row.

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Privilege escalation guard: a user may update their own profile, but
-- is_staff must not be one of the things they can change.
create or replace function public.protect_staff_flag()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- The service role (admin tooling, SQL console) must still be able to grant
  -- and revoke staff. This guard exists to stop a user escalating themselves
  -- through the authenticated API, not to lock the flag entirely.
  if coalesce((select auth.role()), '') = 'service_role' then
    return new;
  end if;

  if new.is_staff is distinct from old.is_staff then
    raise exception 'is_staff cannot be modified through the API'
      using errcode = 'insufficient_privilege';
  end if;

  return new;
end;
$$;

create trigger profiles_protect_staff_flag
  before update on public.profiles
  for each row execute function public.protect_staff_flag();

-- Auto-provision a profile for every new auth user, anonymous included (§11.1)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, new.raw_user_meta_data ->> 'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ----------------------------------------------------------------------------
-- subscriptions — mirror of RevenueCat entitlement state (§13.1)
--
-- Written ONLY by the API service's RevenueCat webhook, using the service role
-- (backend-design.md §9.2).
-- The client never writes here; it reads the RevenueCat SDK cache for UI
-- gating and this table is what the database trusts (§11.2).
-- ----------------------------------------------------------------------------
create table public.subscriptions (
  user_id           uuid primary key references auth.users(id) on delete cascade,
  entitlement       text        not null default 'premium',
  product_id        text,
  store             text        check (store in ('app_store','play_store','stripe','promotional')),
  is_active         boolean     not null default false,
  will_renew        boolean     not null default false,
  is_trial          boolean     not null default false,
  purchased_at      timestamptz,
  expires_at        timestamptz,          -- null for lifetime
  unsubscribed_at   timestamptz,
  revenuecat_app_user_id text,
  updated_at        timestamptz not null default now()
);

comment on column public.subscriptions.expires_at is
  'NULL means lifetime (FR-MON-01). has_premium() treats NULL as never-expiring.';

alter table public.subscriptions enable row level security;

-- Read-only to the owner. No insert/update/delete policies at all, so the
-- anon and authenticated roles cannot touch it; only the service role can.
create policy subscriptions_select_own on public.subscriptions
  for select using ((select auth.uid()) = user_id);

create trigger subscriptions_set_updated_at
  before update on public.subscriptions
  for each row execute function public.set_updated_at();

create index subscriptions_active_idx
  on public.subscriptions (is_active, expires_at)
  where is_active;

-- ----------------------------------------------------------------------------
-- has_premium — the single authority for server-side entitlement (§11.2)
-- ----------------------------------------------------------------------------
create or replace function public.has_premium(p_user uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.subscriptions s
    where s.user_id = p_user
      and s.is_active
      and (s.expires_at is null or s.expires_at > now())
  );
$$;

comment on function public.has_premium(uuid) is
  'Server-side entitlement check used by RLS. Client-side gating is a UI affordance only (FR-MON-06).';

grant execute on function public.has_premium(uuid) to authenticated;

-- ----------------------------------------------------------------------------
-- is_staff — admin console gate (§15)
-- ----------------------------------------------------------------------------
create or replace function public.is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select p.is_staff from public.profiles p where p.id = (select auth.uid())),
    false
  );
$$;

grant execute on function public.is_staff() to authenticated;
