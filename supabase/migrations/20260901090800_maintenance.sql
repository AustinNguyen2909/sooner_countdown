-- ============================================================================
-- 0009  Scheduled maintenance
-- ----------------------------------------------------------------------------
-- Design ref: technical-design.md §11.3, §11.4, §15.2
-- ============================================================================

-- pg_cron defines its own `cron` schema and is not relocatable, so it is
-- installed without a schema override. On Supabase it must also be enabled for
-- the project (Dashboard > Database > Extensions) before this runs.
create extension if not exists pg_cron;

-- ----------------------------------------------------------------------------
-- Tombstone purge (§6.3, §11.3)
--
-- 90 days is comfortably longer than any realistic offline window. Purging
-- sooner would let a long-offline device resurrect a deleted event on its next
-- sync, because the delta pull would carry no evidence the row ever existed.
-- ----------------------------------------------------------------------------
-- purge_tombstones was a function in an earlier revision of this file. Postgres
-- will not let `create or replace procedure` change a routine's kind, so drop
-- the old signature first for the benefit of any database where the earlier
-- version was applied. Harmless on a fresh `db reset`.
drop function if exists public.purge_tombstones();

-- Chunked and idempotent, per backend-design.md §13: a single unbounded DELETE
-- across a large table holds row locks for its whole duration and produces one
-- enormous WAL record. This deletes in bounded batches and commits between
-- them, so a long purge never blocks a user's write.
--
-- A procedure rather than a function, because only procedures may COMMIT. It is
-- therefore invoked with `call`, not `select` - see the schedule at the foot of
-- this file.
create or replace procedure public.purge_tombstones(
  p_batch_size  int default 5000,
  p_max_batches int default 500
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  -- Captured once, before the first commit, so every batch uses the same
  -- cutoff even as the purge runs past midnight.
  cutoff       timestamptz := now() - interval '90 days';
  deleted      int;
  total_events int := 0;
  total_tags   int := 0;
  i            int;
begin
  for i in 1..p_max_batches loop
    with doomed as (
      select id
        from public.events
       where deleted_at is not null
         and deleted_at < cutoff
       order by deleted_at
       limit p_batch_size
      for update skip locked
    )
    delete from public.events e
     using doomed d
     where e.id = d.id;

    get diagnostics deleted = row_count;
    total_events := total_events + deleted;
    commit;
    exit when deleted < p_batch_size;
  end loop;

  for i in 1..p_max_batches loop
    with doomed as (
      select id
        from public.tags
       where deleted_at is not null
         and deleted_at < cutoff
       order by deleted_at
       limit p_batch_size
      for update skip locked
    )
    delete from public.tags t
     using doomed d
     where t.id = d.id;

    get diagnostics deleted = row_count;
    total_tags := total_tags + deleted;
    commit;
    exit when deleted < p_batch_size;
  end loop;

  -- Logged because a purge that silently deletes nothing, or suddenly deletes
  -- far more than usual, is the first sign of a tombstone bug (§16).
  raise log 'purge_tombstones: deleted % events, % tags (cutoff %)',
    total_events, total_tags, cutoff;
end;
$$;

-- ----------------------------------------------------------------------------
-- Stale push token pruning (§6.6)
-- ----------------------------------------------------------------------------
create or replace function public.purge_stale_device_tokens()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.device_tokens
   where updated_at < now() - interval '180 days';
end;
$$;

-- ----------------------------------------------------------------------------
-- Feedback attachment retention (§11.4): 180 days after resolution
-- ----------------------------------------------------------------------------
create or replace function public.purge_resolved_attachments()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from storage.objects
   where bucket_id = 'feedback-attachments'
     and name in (
       select attachment_path
       from public.feedback_tickets
       where attachment_path is not null
         and resolved_at is not null
         and resolved_at < now() - interval '180 days'
     );

  update public.feedback_tickets
     set attachment_path = null
   where attachment_path is not null
     and resolved_at is not null
     and resolved_at < now() - interval '180 days';
end;
$$;

-- ----------------------------------------------------------------------------
-- Schedules
-- ----------------------------------------------------------------------------
-- Unschedule first so a local `supabase db reset` does not accumulate
-- duplicate jobs on re-run.
do $$
declare
  job text;
begin
  foreach job in array array[
    'purge-tombstones',
    'purge-stale-tokens',
    'purge-resolved-attachments',
    'refresh-analytics'
  ]
  loop
    begin
      perform cron.unschedule(job);
    exception when others then
      null;  -- job did not exist
    end;
  end loop;
end;
$$;

-- `call`, not `select`: purge_tombstones is a procedure so it can commit
-- between batches. Verify on the first `supabase db reset` that pg_cron runs a
-- transaction-controlling procedure cleanly on this Postgres version — if it
-- refuses, wrap it in a function that loops without committing and accept the
-- longer-held locks.
select cron.schedule('purge-tombstones',           '0 3 * * *',  $$ call public.purge_tombstones(); $$);
select cron.schedule('purge-stale-tokens',         '30 3 * * 0', $$ select public.purge_stale_device_tokens(); $$);
select cron.schedule('purge-resolved-attachments', '0 4 * * 0',  $$ select public.purge_resolved_attachments(); $$);
select cron.schedule('refresh-analytics',          '5 * * * *',  $$ select public.refresh_analytics_views(); $$);
