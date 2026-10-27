-- ============================================================================
-- 0004  Shared countdowns
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §12.1, §12.3, §12.4
-- Requirements: FR-SHR-01..10
-- ============================================================================

create table public.shares (
  id         uuid        primary key default public.uuid_generate_v7(),
  event_id   uuid        not null references public.events(id) on delete cascade,
  owner_id   uuid        not null references auth.users(id)    on delete cascade,
  -- 31-symbol alphabet: no 0/O, no 1/I/L. Note the class spells out J, K, M, N
  -- individually rather than using J-N, which would admit L (backend-design.md
  -- §10.2.1 — the looser range was the original bug).
  join_code  text        not null unique check (join_code ~ '^[A-HJKMNP-Z2-9]{6}$'),
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);

comment on column public.shares.join_code is
  'Six chars from a 31-symbol unambiguous alphabet (~887M combinations). Minted by the API with a CSPRNG (backend-design.md §10.2.2); enumeration is blocked by rate limiting on the join endpoint, not by entropy alone.';

alter table public.shares enable row level security;

create policy shares_owner_all on public.shares
  for all using ((select auth.uid()) = owner_id)
          with check ((select auth.uid()) = owner_id and public.has_premium((select auth.uid())));

-- NOTE: shares_member_select is defined after share_members exists (below).

create index shares_event_idx on public.shares (event_id);
create index shares_active_idx on public.shares (join_code) where revoked_at is null;

-- ----------------------------------------------------------------------------
-- share_members
-- ----------------------------------------------------------------------------
create table public.share_members (
  share_id     uuid        not null references public.shares(id) on delete cascade,
  user_id      uuid        not null references auth.users(id)    on delete cascade,
  display_name text,
  reaction     text        check (char_length(reaction) <= 8),
  joined_at    timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  primary key (share_id, user_id)
);

alter table public.share_members enable row level security;

-- A member sees every other member of a share they belong to (FR-SHR-06,
-- "see who else is counting").
create policy share_members_select on public.share_members
  for select using (
    user_id = (select auth.uid())
    or exists (
      select 1 from public.share_members me
      where me.share_id = share_members.share_id
        and me.user_id  = (select auth.uid())
    )
    or exists (
      select 1 from public.shares s
      where s.id = share_members.share_id
        and s.owner_id = (select auth.uid())
    )
  );

-- Members may only ever modify their own row - their display name and their
-- reaction. Joining itself goes through the API's POST /v1/shares/join so it can
-- be rate limited (backend-design.md §10.2.2); there is no INSERT policy here.
create policy share_members_update_own on public.share_members
  for update using (user_id = (select auth.uid()))
              with check (user_id = (select auth.uid()));

create policy share_members_leave on public.share_members
  for delete using (
    user_id = (select auth.uid())
    or exists (
      select 1 from public.shares s
      where s.id = share_members.share_id
        and s.owner_id = (select auth.uid())
    )
  );

create trigger share_members_set_updated_at
  before update on public.share_members
  for each row execute function public.set_updated_at();

create index share_members_user_idx on public.share_members (user_id);

-- Members may see the share row for a share they belong to, so the client can
-- detect revocation (§12.4). Defined here, not with the other shares policies,
-- because it references share_members and policy bodies are resolved at
-- creation time.
create policy shares_member_select on public.shares
  for select using (
    exists (
      select 1 from public.share_members m
      where m.share_id = shares.id
        and m.user_id  = (select auth.uid())
    )
  );

-- ----------------------------------------------------------------------------
-- Member read access to the shared event itself.
--
-- Note this is SELECT only, and there is no corresponding write policy.
-- Sharing is strictly owner-to-member replication in v1 (§12.3, FR-SHR-05):
-- members view and react, they never edit. That is what keeps this path free
-- of any merge problem across untrusted parties.
-- ----------------------------------------------------------------------------
create policy events_shared_select on public.events
  for select using (
    share_id is not null
    and exists (
      select 1
      from public.share_members m
      join public.shares s on s.id = m.share_id
      where m.share_id = events.share_id
        and m.user_id  = (select auth.uid())
        and s.revoked_at is null
    )
  );

-- ----------------------------------------------------------------------------
-- Realtime publication.
--
-- Publications are per-table, not per-row, so `events` is published whole.
-- Scoping to shared events happens at the subscription (the client subscribes
-- with a share_id filter) and is enforced by RLS, which Realtime respects.
--
-- Personal sync deliberately does NOT subscribe (§6.5) - holding a websocket
-- open for a workload that changes a few times a day is not worth the cost.
-- Publishing the table does not by itself create any subscription.
-- ----------------------------------------------------------------------------
alter publication supabase_realtime add table public.events;
alter publication supabase_realtime add table public.share_members;
