-- ============================================================================
-- 0006  Feedback tickets and attachments
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §11.4, §14.2, §15.1
-- Requirements: FR-FBK-01..08, FR-FBK-12, FR-ADM-02..04
-- ============================================================================

create type public.feedback_category as enum (
  'bug',
  'widget_not_updating',
  'notification_missed',
  'billing',
  'feature_request',
  'other'
);

create type public.ticket_status as enum ('open', 'in_progress', 'waiting_user', 'resolved', 'wont_fix');

create table public.feedback_tickets (
  id              uuid        primary key default public.uuid_generate_v7(),
  user_id         uuid        references auth.users(id) on delete set null,
  category        public.feedback_category not null,
  message         text        not null check (char_length(message) between 1 and 4000),
  email           text        check (email is null or email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  attachment_path text,

  -- Counts, versions, permission states and error codes only. No event
  -- titles, no notes, no tag names, no advertising identifier. The exact
  -- payload is shown to the user before submission (FR-FBK-05) - if we would
  -- be uncomfortable showing it, it does not belong in here (§14.2).
  diagnostics     jsonb       not null default '{}'::jsonb,

  status          public.ticket_status not null default 'open',
  internal_note   text,
  resolved_at     timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

comment on column public.feedback_tickets.diagnostics is
  'PII-free diagnostics (§14.2). Enforced by client construction and reviewed in code review - the database cannot validate absence of PII.';

comment on column public.feedback_tickets.user_id is
  'ON DELETE SET NULL, not CASCADE: a deleted account must not erase the engineering signal from an unresolved bug report.';

alter table public.feedback_tickets enable row level security;

-- Feedback is available to every user including anonymous sessions, and is
-- never paywalled (FR-FBK-01).
create policy feedback_select_own on public.feedback_tickets
  for select using ((select auth.uid()) = user_id);

create policy feedback_insert_own on public.feedback_tickets
  for insert with check ((select auth.uid()) = user_id);

-- Users never update or delete a submitted ticket; only staff do.
create policy feedback_staff_all on public.feedback_tickets
  for all using (public.is_staff())
          with check (public.is_staff());

create trigger feedback_set_updated_at
  before update on public.feedback_tickets
  for each row execute function public.set_updated_at();

-- Admin inbox filters (§15.1)
create index feedback_status_created_idx on public.feedback_tickets (status, created_at desc);
create index feedback_category_idx       on public.feedback_tickets (category, created_at desc);
create index feedback_user_idx           on public.feedback_tickets (user_id);

-- Quality view: feedback volume by app version, which is what tells us
-- whether a release regressed widgets or notifications (FR-ADM-08).
create index feedback_app_version_idx
  on public.feedback_tickets ((diagnostics ->> 'app_version'), category);

-- ----------------------------------------------------------------------------
-- Rate limiting (FR-FBK-12)
-- ----------------------------------------------------------------------------
create or replace function public.enforce_feedback_rate_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  recent_count int;
begin
  select count(*) into recent_count
  from public.feedback_tickets
  where user_id = new.user_id
    and created_at > now() - interval '1 hour';

  if recent_count >= 5 then
    raise exception 'Too many reports submitted. Please try again later.'
      using errcode = 'check_violation', hint = 'rate_limited';
  end if;

  return new;
end;
$$;

create trigger feedback_rate_limit
  before insert on public.feedback_tickets
  for each row execute function public.enforce_feedback_rate_limit();

-- ----------------------------------------------------------------------------
-- Attachment storage (§11.4)
-- ----------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'feedback-attachments',
  'feedback-attachments',
  false,
  2097152,                                   -- 2 MB (§11.4)
  array['image/png','image/jpeg','image/webp']
)
on conflict (id) do nothing;

-- Users upload into a folder named for their own uid, and cannot read anyone
-- else's. Staff read everything through the admin console.
create policy feedback_attachment_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'feedback-attachments'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy feedback_attachment_select_own on storage.objects
  for select to authenticated
  using (
    bucket_id = 'feedback-attachments'
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or public.is_staff()
    )
  );
