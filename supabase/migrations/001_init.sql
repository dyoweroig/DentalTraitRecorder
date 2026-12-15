-- Dental Trait Recorder: team server schema, version 1.
-- Paste into Supabase > SQL Editor > Run, once, on a new project.

-- ───────────────────────── Tables ─────────────────────────

create table public.projects (
  id            uuid primary key,
  name          text not null,
  labels        jsonb not null default '[]',
  active_traits jsonb not null default '[]',
  version       int  not null default 1,
  created_by    uuid default auth.uid(),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create table public.members (
  project_id uuid not null references public.projects(id) on delete cascade,
  email      text not null check (email = lower(email)),
  user_id    uuid,
  role       text not null check (role in ('owner', 'editor', 'viewer')),
  primary key (project_id, email)
);

-- An individual or an isolated tooth. Its code is unique among the project's live units.
create table public.units (
  id          uuid primary key,
  project_id  uuid not null references public.projects(id) on delete cascade,
  kind        text not null check (kind in ('individual', 'isolated')),
  code        text not null,
  labels      jsonb not null default '{}',
  scores      jsonb not null default '{}',
  absent      jsonb not null default '[]',
  created_by  text not null default '',
  created_at  timestamptz not null default now(),
  modified_at timestamptz not null default now(),
  version     int  not null default 1,
  deleted     boolean not null default false,
  updated_at  timestamptz not null default now()
);
create unique index units_live_code on public.units (project_id, lower(btrim(code))) where not deleted;
create index units_project_updated on public.units (project_id, updated_at);

create table public.teeth (
  id           uuid primary key,
  project_id   uuid not null references public.projects(id) on delete cascade,
  unit_id      uuid not null references public.units(id) on delete cascade,
  dentition    text not null,
  jaw          text not null,
  side         text not null,
  type         text not null,
  inventory_no text,
  labels       jsonb not null default '{}',
  scores       jsonb not null default '{}',
  created_by   text not null default '',
  created_at   timestamptz not null default now(),
  modified_at  timestamptz not null default now(),
  version      int  not null default 1,
  deleted      boolean not null default false,
  updated_at   timestamptz not null default now()
);
create index teeth_project_updated on public.teeth (project_id, updated_at);

-- ───────────────────────── Helpers ─────────────────────────

-- The caller's role in a project (matched by user id or, for invitations, by email).
create or replace function public.my_role(p uuid) returns text
language sql stable security definer set search_path = public as $$
  select role from public.members
  where project_id = p
    and (user_id = auth.uid() or email = lower(coalesce(auth.jwt() ->> 'email', '')))
  order by case role when 'owner' then 0 when 'editor' then 1 else 2 end
  limit 1
$$;

create or replace function public._require(p uuid, allowed text[]) returns text
language plpgsql stable security definer set search_path = public as $$
declare r text := public.my_role(p);
begin
  if r is null or not (r = any (allowed)) then
    raise exception 'You do not have permission for this project' using errcode = '42501';
  end if;
  return r;
end $$;

-- A project must always keep at least one owner.
create or replace function public._keep_an_owner() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if exists (select 1 from public.projects where id = old.project_id)
     and not exists (select 1 from public.members where project_id = old.project_id and role = 'owner') then
    raise exception 'A project needs at least one owner' using errcode = '23514';
  end if;
  return null;
end $$;
create trigger members_keep_an_owner after update or delete on public.members
  for each row execute function public._keep_an_owner();

-- The live unit holding a code, as json (null when the code is free).
create or replace function public._unit_with_code(p uuid, c text, except_id uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select to_jsonb(u) from public.units u
  where u.project_id = p and not u.deleted and lower(btrim(u.code)) = lower(btrim(c)) and u.id <> except_id
  limit 1
$$;

-- ───────────────────────── Row Level Security ─────────────────────────

alter table public.projects enable row level security;
alter table public.members  enable row level security;
alter table public.units    enable row level security;
alter table public.teeth    enable row level security;

create policy projects_read on public.projects for select to authenticated
  using (public.my_role(id) is not null);
create policy units_read on public.units for select to authenticated
  using (public.my_role(project_id) is not null);
create policy teeth_read on public.teeth for select to authenticated
  using (public.my_role(project_id) is not null);

create policy members_read on public.members for select to authenticated
  using (public.my_role(project_id) is not null);
create policy members_insert on public.members for insert to authenticated
  with check (public.my_role(project_id) = 'owner');
create policy members_update on public.members for update to authenticated
  using (public.my_role(project_id) = 'owner') with check (public.my_role(project_id) = 'owner');
create policy members_delete on public.members for delete to authenticated
  using (public.my_role(project_id) = 'owner');

-- projects, units and teeth are written only through the functions below.
grant select on public.projects, public.units, public.teeth, public.members to authenticated;
grant insert, update, delete on public.members to authenticated;

-- ───────────────────────── Functions (RPC) ─────────────────────────

-- New team project, or upload of a local one in chunks. Safe to repeat for its owner.
create or replace function public.create_project(def jsonb, units jsonb default '[]', teeth jsonb default '[]')
returns void language plpgsql security definer set search_path = public as $$
declare
  p    uuid := (def ->> 'id')::uuid;
  mail text := lower(coalesce(auth.jwt() ->> 'email', ''));
begin
  if auth.uid() is null then
    raise exception 'Sign in required' using errcode = '42501';
  end if;
  if exists (select 1 from public.projects where id = p) then
    perform public._require(p, array['owner']);
  else
    insert into public.projects (id, name, labels, active_traits, created_by)
    values (p, def ->> 'name', coalesce(def -> 'labels', '[]'), coalesce(def -> 'active_traits', '[]'), auth.uid());
    insert into public.members (project_id, email, user_id, role) values (p, mail, auth.uid(), 'owner');
  end if;

  -- Row ids are global: a copy of another project's rows (a restored backup) must not vanish silently.
  if exists (select 1 from jsonb_to_recordset(units) as r(id uuid) join public.units x on x.id = r.id
             where x.project_id <> p)
     or exists (select 1 from jsonb_to_recordset(teeth) as r(id uuid) join public.teeth x on x.id = r.id
                where x.project_id <> p) then
    raise exception 'A unit or tooth in this upload belongs to another project' using errcode = '22023';
  end if;

  insert into public.units (id, project_id, kind, code, labels, scores, absent, created_by, created_at,
                            modified_at, deleted)
  select r.id, p, r.kind, r.code, coalesce(r.labels, '{}'), coalesce(r.scores, '{}'), coalesce(r.absent, '[]'),
         coalesce(r.created_by, ''), r.created_at, r.modified_at, coalesce(r.deleted, false)
  from jsonb_to_recordset(units) as r(id uuid, kind text, code text, labels jsonb, scores jsonb, absent jsonb,
       created_by text, created_at timestamptz, modified_at timestamptz, deleted boolean)
  on conflict (id) do nothing;

  insert into public.teeth (id, project_id, unit_id, dentition, jaw, side, type, inventory_no, labels, scores,
                            created_by, created_at, modified_at, deleted)
  select r.id, p, r.unit_id, r.dentition, r.jaw, r.side, r.type, r.inventory_no, coalesce(r.labels, '{}'),
         coalesce(r.scores, '{}'), coalesce(r.created_by, ''), r.created_at, r.modified_at, coalesce(r.deleted, false)
  from jsonb_to_recordset(teeth) as r(id uuid, unit_id uuid, dentition text, jaw text, side text, type text,
       inventory_no text, labels jsonb, scores jsonb, created_by text, created_at timestamptz,
       modified_at timestamptz, deleted boolean)
  on conflict (id) do nothing;
end $$;

-- Name, labels and active traits (owner). Accepted only if nobody changed them since base_version.
create or replace function public.update_project(p uuid, def jsonb, base_version int)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  cur public.projects;
begin
  perform public._require(p, array['owner']);
  select * into cur from public.projects where id = p for update;
  if cur.version <> base_version then
    return jsonb_build_object('status', 'conflict', 'row', to_jsonb(cur));
  end if;
  update public.projects
  set name = def ->> 'name', labels = coalesce(def -> 'labels', '[]'),
      active_traits = coalesce(def -> 'active_traits', '[]'), version = cur.version + 1, updated_at = now()
  where id = p;
  return jsonb_build_object('status', 'ok', 'version', cur.version + 1);
end $$;

-- A unit from a device. base_version 0 = created on that device (it matches the server's first version,
-- for a create whose answer was lost). A clash with another live unit's code answers code_taken.
create or replace function public.push_unit(p uuid, u jsonb, base_version int)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  uid  uuid := (u ->> 'id')::uuid;
  cur  public.units;
  gone boolean := coalesce((u ->> 'deleted')::boolean, false);
  v    int;
begin
  perform public._require(p, array['owner', 'editor']);
  select * into cur from public.units where id = uid and project_id = p for update;

  if not found then
    if exists (select 1 from public.units where id = uid) then
      raise exception 'This unit belongs to another project' using errcode = '22023';
    end if;
    if not gone and public._unit_with_code(p, u ->> 'code', uid) is not null then
      return jsonb_build_object('status', 'code_taken', 'row', public._unit_with_code(p, u ->> 'code', uid));
    end if;
    insert into public.units (id, project_id, kind, code, labels, scores, absent, created_by, created_at,
                              modified_at, version, deleted)
    values (uid, p, u ->> 'kind', u ->> 'code', coalesce(u -> 'labels', '{}'), coalesce(u -> 'scores', '{}'),
            coalesce(u -> 'absent', '[]'), coalesce(u ->> 'created_by', ''), (u ->> 'created_at')::timestamptz,
            (u ->> 'modified_at')::timestamptz, 1, gone);
    return jsonb_build_object('status', 'ok', 'version', 1);
  end if;

  if base_version = 0 then
    base_version := 1;
  end if;
  if cur.version <> base_version then
    if cur.kind = u ->> 'kind' and cur.code = u ->> 'code' and cur.labels = coalesce(u -> 'labels', '{}')
       and cur.scores = coalesce(u -> 'scores', '{}') and cur.absent = coalesce(u -> 'absent', '[]')
       and cur.deleted = gone then
      return jsonb_build_object('status', 'ok', 'version', cur.version);
    end if;
    return jsonb_build_object('status', 'conflict', 'row', to_jsonb(cur));
  end if;

  if not gone and public._unit_with_code(p, u ->> 'code', uid) is not null then
    return jsonb_build_object('status', 'code_taken', 'row', public._unit_with_code(p, u ->> 'code', uid));
  end if;
  -- Deleting a unit that still has live teeth here (added on another device): the deleting device asks.
  if gone and not cur.deleted
     and exists (select 1 from public.teeth where unit_id = uid and project_id = p and not deleted) then
    return jsonb_build_object('status', 'has_teeth', 'row', to_jsonb(cur));
  end if;
  update public.units
  set kind = u ->> 'kind', code = u ->> 'code', labels = coalesce(u -> 'labels', '{}'),
      scores = coalesce(u -> 'scores', '{}'), absent = coalesce(u -> 'absent', '[]'),
      modified_at = (u ->> 'modified_at')::timestamptz, deleted = gone, version = cur.version + 1,
      updated_at = now()
  where id = uid
  returning version into v;
  return jsonb_build_object('status', 'ok', 'version', v);
end $$;

-- A tooth from a device. Same version rules as push_unit. unit_missing while its unit is not here yet, or
-- when a live tooth is sent to a deleted unit: the device then asks its user instead of hiding the tooth.
create or replace function public.push_tooth(p uuid, t jsonb, base_version int)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  tid  uuid := (t ->> 'id')::uuid;
  unit uuid := (t ->> 'unit_id')::uuid;
  cur  public.teeth;
  gone boolean := coalesce((t ->> 'deleted')::boolean, false);
  v    int;
begin
  perform public._require(p, array['owner', 'editor']);
  if not exists (select 1 from public.units where id = unit and project_id = p and (not deleted or gone)) then
    return jsonb_build_object('status', 'unit_missing');
  end if;
  select * into cur from public.teeth where id = tid and project_id = p for update;

  if not found then
    if exists (select 1 from public.teeth where id = tid) then
      raise exception 'This tooth belongs to another project' using errcode = '22023';
    end if;
    insert into public.teeth (id, project_id, unit_id, dentition, jaw, side, type, inventory_no, labels, scores,
                              created_by, created_at, modified_at, version, deleted)
    values (tid, p, unit, t ->> 'dentition', t ->> 'jaw', t ->> 'side', t ->> 'type', t ->> 'inventory_no',
            coalesce(t -> 'labels', '{}'), coalesce(t -> 'scores', '{}'), coalesce(t ->> 'created_by', ''),
            (t ->> 'created_at')::timestamptz, (t ->> 'modified_at')::timestamptz, 1, gone);
    return jsonb_build_object('status', 'ok', 'version', 1);
  end if;

  if base_version = 0 then
    base_version := 1;
  end if;
  if cur.version <> base_version then
    if cur.unit_id = unit and cur.dentition = t ->> 'dentition' and cur.jaw = t ->> 'jaw'
       and cur.side = t ->> 'side' and cur.type = t ->> 'type'
       and cur.inventory_no is not distinct from t ->> 'inventory_no'
       and cur.labels = coalesce(t -> 'labels', '{}') and cur.scores = coalesce(t -> 'scores', '{}')
       and cur.deleted = gone then
      return jsonb_build_object('status', 'ok', 'version', cur.version);
    end if;
    return jsonb_build_object('status', 'conflict', 'row', to_jsonb(cur));
  end if;

  update public.teeth
  set unit_id = unit, dentition = t ->> 'dentition', jaw = t ->> 'jaw', side = t ->> 'side', type = t ->> 'type',
      inventory_no = t ->> 'inventory_no', labels = coalesce(t -> 'labels', '{}'),
      scores = coalesce(t -> 'scores', '{}'), modified_at = (t ->> 'modified_at')::timestamptz, deleted = gone,
      version = cur.version + 1, updated_at = now()
  where id = tid
  returning version into v;
  return jsonb_build_object('status', 'ok', 'version', v);
end $$;

-- Lets the app check which setup a server has, without signing in.
create or replace function public.app_schema_version() returns int
language sql immutable as $$ select 1 $$;

-- Only signed-in users may call the functions (app_schema_version: anyone).
revoke execute on function public.create_project(jsonb, jsonb, jsonb), public.update_project(uuid, jsonb, int),
  public.push_unit(uuid, jsonb, int), public.push_tooth(uuid, jsonb, int), public.my_role(uuid) from public, anon;
grant execute on function public.create_project(jsonb, jsonb, jsonb), public.update_project(uuid, jsonb, int),
  public.push_unit(uuid, jsonb, int), public.push_tooth(uuid, jsonb, int), public.my_role(uuid) to authenticated;
-- Supabase grants execute on new functions to authenticated too, so the helpers are revoked from it
-- explicitly: _unit_with_code skips RLS and must never be called from outside.
revoke execute on function public._require(uuid, text[]), public._unit_with_code(uuid, text, uuid) from public, anon, authenticated;
grant execute on function public.app_schema_version() to anon, authenticated;

-- ───────────────────────── Realtime ─────────────────────────

alter publication supabase_realtime add table public.projects, public.units, public.teeth;
