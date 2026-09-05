-- ============================================================================
-- 0008  Calendar auto-import  (v1.1)
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §22
-- Requirements: FR-CAL-01..09
--
-- Shipped in the v1.1 release. The schema lands early so the events table does
-- not need a second migration against production data later.
-- ============================================================================

create table public.calendar_import_rules (
  id           uuid        primary key default public.uuid_generate_v7(),
  owner_id     uuid        not null references auth.users(id) on delete cascade,
  calendar_id  text        not null,
  calendar_name text,
  title_filter text        check (title_filter is null or char_length(title_filter) <= 200),
  tag_id       uuid        references public.tags(id) on delete set null,
  enabled      boolean     not null default true,
  last_run_at  timestamptz,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (owner_id, calendar_id)
);

alter table public.calendar_import_rules enable row level security;

create policy calendar_rules_owner_all on public.calendar_import_rules
  for all using ((select auth.uid()) = owner_id)
          with check ((select auth.uid()) = owner_id and public.has_premium((select auth.uid())));

create trigger calendar_rules_set_updated_at
  before update on public.calendar_import_rules
  for each row execute function public.set_updated_at();

-- ----------------------------------------------------------------------------
-- Source linkage on events (§22.3, §22.5)
-- ----------------------------------------------------------------------------
alter table public.events
  add column source_calendar_id text,
  add column source_event_id    text,
  add column source_orphaned_at timestamptz,
  add column title_locally_edited boolean not null default false;

comment on column public.events.source_orphaned_at is
  'Set when the source calendar event disappears. The countdown is RETAINED, not deleted (FR-CAL-08) - calendar sync glitches, revoked access and a temporarily unavailable calendar are indistinguishable from a real deletion, and auto-deleting would destroy countdowns a user may have kept for months.';

comment on column public.events.title_locally_edited is
  'Once true, ongoing import stops overwriting the title (FR-CAL-07). Local edits win.';

-- Idempotency: what makes "automatic and ongoing" safe to run repeatedly
-- (FR-CAL-05, §22.3).
create unique index events_calendar_source_uniq
  on public.events (owner_id, source_calendar_id, source_event_id)
  where source_event_id is not null;

create index events_orphaned_idx
  on public.events (owner_id)
  where source_orphaned_at is not null;
