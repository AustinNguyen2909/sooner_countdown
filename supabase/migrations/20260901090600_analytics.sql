-- ============================================================================
-- 0007  Analytics
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §15.2
-- Requirements: FR-ADM-05..07, FR-ADM-09
--
-- Deliberately the simple option, with an agreed ceiling. Migration triggers
-- are in §15.2 and surfaced by the view at the bottom of this file (FR-ADM-09)
-- so we move off this by plan rather than under duress.
-- ============================================================================

create table public.analytics_events (
  id         bigint      generated always as identity primary key,
  user_id    uuid        references auth.users(id) on delete set null,
  name       text        not null check (char_length(name) <= 64),
  properties jsonb       not null default '{}'::jsonb,
  app_version text,
  platform   text        check (platform in ('ios','android','web')),
  locale     text,
  created_at timestamptz not null default now()
);

alter table public.analytics_events enable row level security;

-- Clients may write their own events and read nothing back. Analytics is
-- write-only from the device's point of view.
create policy analytics_insert_own on public.analytics_events
  for insert with check ((select auth.uid()) = user_id);

create policy analytics_staff_select on public.analytics_events
  for select using (public.is_staff());

create index analytics_name_created_idx on public.analytics_events (name, created_at desc);
create index analytics_user_created_idx on public.analytics_events (user_id, created_at desc);
create index analytics_created_idx      on public.analytics_events (created_at desc);

-- ----------------------------------------------------------------------------
-- Daily active users
-- ----------------------------------------------------------------------------
create materialized view public.mv_daily_active_users as
select
  date_trunc('day', created_at)::date as day,
  platform,
  count(distinct user_id) as dau
from public.analytics_events
where user_id is not null
group by 1, 2;

create unique index mv_dau_pk on public.mv_daily_active_users (day, platform);

-- ----------------------------------------------------------------------------
-- Activation funnel (FR-ADM-05)
-- install -> first countdown -> widget installed -> paywall view -> trial -> paid
-- ----------------------------------------------------------------------------
create materialized view public.mv_activation_funnel as
with first_seen as (
  select user_id, min(created_at) as installed_at
  from public.analytics_events
  where user_id is not null
  group by user_id
),
milestones as (
  select
    f.user_id,
    date_trunc('week', f.installed_at)::date as cohort_week,
    bool_or(e.name = 'event_created')   as created_event,
    bool_or(e.name = 'widget_installed') as installed_widget,
    bool_or(e.name = 'paywall_viewed')  as viewed_paywall,
    bool_or(e.name = 'trial_started')   as started_trial,
    bool_or(e.name = 'purchase_completed') as purchased
  from first_seen f
  left join public.analytics_events e on e.user_id = f.user_id
  group by f.user_id, 2
)
select
  cohort_week,
  count(*)                                    as installs,
  count(*) filter (where created_event)       as created_event,
  count(*) filter (where installed_widget)    as installed_widget,
  count(*) filter (where viewed_paywall)      as viewed_paywall,
  count(*) filter (where started_trial)       as started_trial,
  count(*) filter (where purchased)           as purchased
from milestones
group by cohort_week;

create unique index mv_activation_funnel_pk on public.mv_activation_funnel (cohort_week);

-- ----------------------------------------------------------------------------
-- Retention cohorts, D1/D7/D30 by install week (FR-ADM-06)
-- ----------------------------------------------------------------------------
create materialized view public.mv_retention_cohorts as
with first_seen as (
  select user_id, min(created_at)::date as install_date
  from public.analytics_events
  where user_id is not null
  group by user_id
),
activity as (
  select distinct user_id, created_at::date as active_date
  from public.analytics_events
  where user_id is not null
)
select
  date_trunc('week', f.install_date)::date as cohort_week,
  count(*)              as cohort_size,
  count(a1.user_id)     as d1,
  count(a7.user_id)     as d7,
  count(a30.user_id)    as d30
from first_seen f
left join activity a1  on a1.user_id  = f.user_id and a1.active_date  = f.install_date + 1
left join activity a7  on a7.user_id  = f.user_id and a7.active_date  = f.install_date + 7
left join activity a30 on a30.user_id = f.user_id and a30.active_date = f.install_date + 30
group by 1;

create unique index mv_retention_cohorts_pk on public.mv_retention_cohorts (cohort_week);

-- ----------------------------------------------------------------------------
-- Hourly refresh (§15.2). CONCURRENTLY requires the unique indexes above.
-- ----------------------------------------------------------------------------
create or replace function public.refresh_analytics_views()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  refresh materialized view concurrently public.mv_daily_active_users;
  refresh materialized view concurrently public.mv_activation_funnel;
  refresh materialized view concurrently public.mv_retention_cohorts;
end;
$$;

-- ----------------------------------------------------------------------------
-- Migration trigger monitor (FR-ADM-09, §15.2)
--
-- Surfaces the four agreed thresholds so the admin console can show how close
-- we are. The point of agreeing these in advance is to migrate on a plan
-- rather than after the dashboards have already become slow.
-- ----------------------------------------------------------------------------
create or replace view public.v_analytics_capacity as
select
  (select count(*) from public.analytics_events
    where created_at > now() - interval '30 days')            as events_last_30d,
  5000000                                                     as events_threshold,
  pg_total_relation_size('public.analytics_events')           as table_bytes,
  21474836480                                                 as bytes_threshold,  -- 20 GB
  (select count(*) from public.analytics_events)              as events_total;

comment on view public.v_analytics_capacity is
  'Migration triggers from technical-design.md §15.2. Breaching any one means moving to a dedicated pipeline.';

grant select on public.v_analytics_capacity to authenticated;
