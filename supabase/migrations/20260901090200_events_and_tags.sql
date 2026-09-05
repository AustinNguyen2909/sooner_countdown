-- ============================================================================
-- 0003  Events, tags, and the time-shape invariant
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §4.1, §4.2, §4.3, §6.3, §6.4
-- Requirements: FR-EV-01..13, FR-ORG-01..05, FR-SYN-03, FR-SYN-06, FR-SYN-07
-- ============================================================================

create type public.event_kind        as enum ('allDay', 'timed');
create type public.display_format    as enum ('auto', 'days', 'monthsDays', 'full', 'hms');

-- ----------------------------------------------------------------------------
-- tags (§4.2)
-- ----------------------------------------------------------------------------
create table public.tags (
  id         uuid        primary key default public.uuid_generate_v7(),
  owner_id   uuid        not null references auth.users(id) on delete cascade,
  name       text        not null check (char_length(name) between 1 and 40),
  colour     bigint      not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (owner_id, name)
);

alter table public.tags enable row level security;

create policy tags_owner_select on public.tags
  for select using ((select auth.uid()) = owner_id);

create policy tags_owner_write on public.tags
  for insert with check ((select auth.uid()) = owner_id and public.has_premium((select auth.uid())));

create policy tags_owner_update on public.tags
  for update using ((select auth.uid()) = owner_id)
              with check ((select auth.uid()) = owner_id);

create policy tags_owner_delete on public.tags
  for delete using ((select auth.uid()) = owner_id);

create trigger tags_set_updated_at
  before update on public.tags
  for each row execute function public.set_updated_at();

-- Same composite shape as events_owner_updated_idx, ready for the tag sync of
-- backend-design.md §6.6. Costs nothing to get right now.
create index tags_owner_updated_idx on public.tags (owner_id, updated_at, id);

-- Free tier is capped at 3 tags (FR-ORG-02). This has to be a trigger rather
-- than a CHECK because it depends on a row count and on entitlement state.
--
-- NOTE: this trigger's free-tier branch is currently UNREACHABLE, and that is
-- deliberate. tags_owner_write requires has_premium(), so a free user never
-- inserts a row here at all - their tags live only in the client's local
-- database, where the client enforces the cap (backend-design.md §5.7).
--
-- It is kept as latent defence: if entitlement rules ever change so free users
-- sync, the cap holds on day one. Do NOT "activate" it by relaxing the RLS
-- policy that makes it unreachable - that would grant free-tier sync.
create or replace function public.enforce_tag_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  tag_count int;
begin
  if public.has_premium(new.owner_id) then
    return new;
  end if;

  select count(*) into tag_count
  from public.tags
  where owner_id = new.owner_id
    and deleted_at is null;

  if tag_count >= 3 then
    raise exception 'Free tier is limited to 3 tags'
      using errcode = 'check_violation', hint = 'upgrade_required';
  end if;

  return new;
end;
$$;

create trigger tags_enforce_limit
  before insert on public.tags
  for each row execute function public.enforce_tag_limit();

-- ----------------------------------------------------------------------------
-- events (§4.1)
-- ----------------------------------------------------------------------------
create table public.events (
  id                   uuid        primary key default public.uuid_generate_v7(),
  owner_id             uuid        not null references auth.users(id) on delete cascade,

  title                text        not null check (char_length(title) between 1 and 120),
  emoji                text        check (char_length(emoji) <= 8),
  colour               bigint      not null,
  notes                text        check (char_length(notes) <= 10000),

  -- Time shape. Exactly one of the two representations is populated; see the
  -- events_time_shape constraint below and §4.3 for why this matters.
  kind                 public.event_kind not null,
  local_date           date,
  instant_utc          timestamptz,
  time_zone            text,

  recurrence           jsonb,
  display_format       public.display_format not null default 'auto',
  working_days_only    boolean     not null default false,
  workweek             smallint    not null default 31 check (workweek between 0 and 127),
  -- Shape is validated by the API (backend-design.md §14.6), which mirrors the
  -- client's Reminder union. This constraint only stops the container being
  -- something other than an array - a malformed entry is a crash in the
  -- client's notification scheduling, on a background isolate.
  reminders            jsonb       not null default '[]'::jsonb
                         check (jsonb_typeof(reminders) = 'array'),
  is_pinned            boolean     not null default false,

  -- Denormalised for ordering. Recomputed by the client on write and at each
  -- local midnight rollover (§5.1, §7.5) - the server never derives it,
  -- because "next occurrence" depends on the device's local calendar.
  next_occurrence_utc  timestamptz,

  -- No FK to public.shares: shares.event_id already references events, and a
  -- second FK in the opposite direction would be circular. Integrity is
  -- maintained by the create-share / revoke paths (§12.1).
  share_id             uuid,

  -- Per-field timestamps for field-level conflict resolution (§6.4)
  field_versions       jsonb       not null default '{}'::jsonb,

  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  deleted_at           timestamptz,

  -- ==========================================================================
  -- The most important constraint in the schema (§4.3).
  --
  -- All-day events are FLOATING: a bare calendar date with no timezone.
  -- Christmas is 25 December everywhere; it must not shift when the user
  -- travels. Timed events are ABSOLUTE: a specific instant, plus the zone it
  -- was created in so we can still show the original local time.
  --
  -- Storing an all-day event as an instant is the tempting shortcut, and it
  -- silently moves every anniversary by a day for half the world. The database
  -- refuses to represent that state at all.
  -- ==========================================================================
  constraint events_time_shape check (
    (kind = 'allDay'
      and local_date  is not null
      and instant_utc is null
      and time_zone   is null)
    or
    (kind = 'timed'
      and instant_utc is not null
      and time_zone   is not null
      and local_date  is null)
  ),

  -- A working-days countdown with an empty workweek has no next occurrence at
  -- all: every candidate day is excluded, so the client either divides by zero
  -- or walks the calendar forever looking for a day that counts. The workweek
  -- range check above permits 0, so this pairs with it
  -- (backend-design.md §14.6).
  constraint events_workweek_nonempty check (
    not working_days_only or workweek > 0
  )
);

alter table public.events enable row level security;

-- Owner: full access to their own rows.
create policy events_owner_select on public.events
  for select using ((select auth.uid()) = owner_id);

-- Writes require an active entitlement. Sync is premium (FR-SYN-03); free
-- users never reach this table at all, they run purely local (§2.2).
create policy events_owner_insert on public.events
  for insert with check (
    (select auth.uid()) = owner_id
    and public.has_premium((select auth.uid()))
  );

create policy events_owner_update on public.events
  for update using (
    (select auth.uid()) = owner_id
    and public.has_premium((select auth.uid()))
  )
  with check ((select auth.uid()) = owner_id);

-- Deliberately no DELETE policy. Deletion is a soft delete (set deleted_at)
-- performed through the UPDATE path, so tombstones can propagate (§6.3).
-- Hard deletes happen only in purge_tombstones() as the service role.

create trigger events_set_updated_at
  before update on public.events
  for each row execute function public.set_updated_at();

-- Delta pull cursor (backend-design.md §6.3.1).
--
-- The id is part of the index, not decoration: the delta pull keyset-paginates
-- on (updated_at, id) because a batch upsert stamps every row in the
-- transaction with the same now(), so identical updated_at values are the
-- normal case and a timestamp-only cursor drops rows on the page boundary.
create index events_owner_updated_idx
  on public.events (owner_id, updated_at, id);

-- List ordering, live rows only
create index events_owner_next_idx
  on public.events (owner_id, next_occurrence_utc)
  where deleted_at is null;

-- Tombstone purge (§11.3)
create index events_deleted_idx
  on public.events (deleted_at)
  where deleted_at is not null;

create index events_share_idx
  on public.events (share_id)
  where share_id is not null;

-- ----------------------------------------------------------------------------
-- event_tags (§4.2)
-- ----------------------------------------------------------------------------
create table public.event_tags (
  event_id   uuid        not null references public.events(id) on delete cascade,
  tag_id     uuid        not null references public.tags(id)   on delete cascade,
  owner_id   uuid        not null references auth.users(id)    on delete cascade,
  -- Same delta-pull contract as every other synced table (§6.3). Without these
  -- a client could never learn that a tag assignment was removed while it was
  -- offline; it would only ever see rows that still exist.
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (event_id, tag_id)
);

alter table public.event_tags enable row level security;

create policy event_tags_owner_all on public.event_tags
  for all using ((select auth.uid()) = owner_id)
          with check ((select auth.uid()) = owner_id);

create trigger event_tags_set_updated_at
  before update on public.event_tags
  for each row execute function public.set_updated_at();

-- Covering index for tag filtering (§5.1)
create index event_tags_tag_event_idx
  on public.event_tags (tag_id, event_id)
  where deleted_at is null;

-- Delta pull cursor (§6.3.1). Keyed on the composite primary key's columns
-- because event_tags has no single id.
create index event_tags_owner_updated_idx
  on public.event_tags (owner_id, updated_at, event_id, tag_id);
