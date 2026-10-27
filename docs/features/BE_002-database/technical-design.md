# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 11. Backend (Supabase + the thin API service)

### 11.2 Schema and RLS

> **RLS is the authorization boundary** (`backend-design.md` §8.3–8.4). The
> client reads and writes through PostgREST under these policies, so a policy
> bug is a cross-tenant leak: every policy needs a test (`backend-design.md`
> §18). The client never holds service-role access.

Every table has row-level security enabled. There are no exceptions and no service-role access from the client.

Abridged from `supabase/migrations/…090200_events_and_tags.sql` and `…090300_shares.sql`:

```sql
-- Owner reads. Note the (select …) wrapper: it makes the planner treat this as
-- a stable initplan rather than re-evaluating per row.
create policy events_owner_select on public.events
  for select using ((select auth.uid()) = owner_id);

-- Sync is premium: writes require an active entitlement.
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

-- Deliberately NO delete policy. Deletion is a soft delete through the update
-- path so tombstones can propagate (§6.3); hard deletes happen only in
-- purge_tombstones().

-- Shared events: members may read, never write.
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
```

That last `revoked_at is null` is load-bearing in a way worth flagging: it is
what makes a revoked event disappear from the member's delta, and therefore why
revocation has to be communicated explicitly rather than inferred (§12.4).

`has_premium(uuid)` is a `security definer` function reading the `subscriptions` table (§13.1).

**Entitlement is enforced server-side, never in the client**, and this policy is
the gate: `has_premium()` in the `events` insert and update policies is what
stops a free user syncing. The API service calls the same function for share
creation rather than re-implementing it. Four operations the policies
deliberately do not permit — inserting a `share_members` row on join, writing
`subscriptions` from the billing webhook, reading member tokens and writing the
push ledger, and deleting an account — run on the API's elevated connection with
explicit ownership checks in application code. `backend-design.md` §8.4.2
enumerates them, and that list is meant to stay short.

Client-side gating controls what the UI offers, and works offline. It is not a
security boundary.
