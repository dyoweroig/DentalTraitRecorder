-- Dental Trait Recorder: permission checks for a team server.
-- 1. Create two users in Authentication > Users > Add user (any emails you own).
-- 2. Put their emails in the two lines marked EDIT below.
-- 3. Run in SQL Editor. The result table should show only PASS rows.
-- The editor and the outsider are members by email only; they need no account.
-- The check project it creates is deleted at the end.

create temp table if not exists check_results (n serial, result text);
truncate check_results;

do $$
declare
  owner_email    text := 'owner-test@example.com';   -- EDIT
  viewer_email   text := 'viewer-test@example.com';  -- EDIT
  editor_email   text := 'editor-' || gen_random_uuid() || '@example.com';
  outsider_email text := 'nobody-' || gen_random_uuid() || '@example.com';
  o    uuid;
  v    uuid;
  p    uuid := gen_random_uuid();
  u1   uuid := gen_random_uuid();
  u2   uuid := gen_random_uuid();
  t1   uuid := gen_random_uuid();
  n    int;
  r    jsonb;
  log  text[] := '{}';
  unit jsonb;
begin
  select id into o from auth.users where email = owner_email;
  select id into v from auth.users where email = viewer_email;
  if o is null or v is null then
    raise exception 'Create both test users first and put their emails in this script';
  end if;

  -- Owner: creates the project, invites, adds a unit and a tooth, changes the settings.
  perform set_config('request.jwt.claims',
    json_build_object('sub', o, 'email', owner_email, 'role', 'authenticated')::text, true);
  set local role authenticated;
  perform public.create_project(jsonb_build_object('id', p, 'name', 'Permission check'));
  insert into public.members (project_id, email, role) values (p, lower(viewer_email), 'viewer');
  insert into public.members (project_id, email, role) values (p, editor_email, 'editor');
  unit := jsonb_build_object('id', u1, 'kind', 'individual', 'code', 'UE-1',
    'created_at', now(), 'modified_at', now());
  r := public.push_unit(p, unit, 0);
  log := log || case when r ->> 'status' = 'ok' then 'PASS owner adds a unit' else 'FAIL owner unit: ' || r::text end;
  r := public.push_tooth(p, jsonb_build_object('id', t1, 'unit_id', u1, 'dentition', 'permanent', 'jaw', 'upper',
    'side', 'right', 'type', 'M1', 'created_at', now(), 'modified_at', now()), 0);
  log := log || case when r ->> 'status' = 'ok' then 'PASS owner adds a tooth' else 'FAIL owner tooth: ' || r::text end;

  -- The same unit pushed again (a lost answer) is accepted, not duplicated.
  r := public.push_unit(p, unit, 0);
  log := log || case when r ->> 'status' = 'ok' then 'PASS a repeated push is accepted' else 'FAIL repeat: ' || r::text end;

  -- Another unit with the same code, written differently, is refused with the existing unit.
  r := public.push_unit(p, jsonb_build_object('id', u2, 'kind', 'individual', 'code', ' ue-1 ',
    'created_at', now(), 'modified_at', now()), 0);
  log := log || case when r ->> 'status' = 'code_taken' and (r -> 'row' ->> 'id')::uuid = u1
                     then 'PASS a taken code answers code_taken' else 'FAIL taken code: ' || r::text end;

  -- A tooth whose unit is not on the server yet.
  r := public.push_tooth(p, jsonb_build_object('id', gen_random_uuid(), 'unit_id', gen_random_uuid(),
    'dentition', 'permanent', 'jaw', 'lower', 'side', 'left', 'type', 'M1',
    'created_at', now(), 'modified_at', now()), 0);
  log := log || case when r ->> 'status' = 'unit_missing' then 'PASS tooth before its unit: unit_missing'
                     else 'FAIL missing unit: ' || r::text end;

  -- A live tooth sent to a deleted unit is refused as unit_missing.
  r := public.push_unit(p, jsonb_build_object('id', u2, 'kind', 'individual', 'code', 'UE-2',
    'created_at', now(), 'modified_at', now()), 0);
  r := public.push_unit(p, jsonb_build_object('id', u2, 'kind', 'individual', 'code', 'UE-2', 'deleted', true,
    'created_at', now(), 'modified_at', now()), 1);
  r := public.push_tooth(p, jsonb_build_object('id', gen_random_uuid(), 'unit_id', u2, 'dentition', 'permanent',
    'jaw', 'lower', 'side', 'left', 'type', 'M2', 'created_at', now(), 'modified_at', now()), 0);
  log := log || case when r ->> 'status' = 'unit_missing' then 'PASS a tooth for a deleted unit: unit_missing'
                     else 'FAIL tooth for a deleted unit: ' || r::text end;

  -- Two edits based on the same version: the first is accepted, the second is a conflict.
  select version into n from public.units where id = u1;
  r := public.push_unit(p, unit || jsonb_build_object('labels', jsonb_build_object('site', 'A')), n);
  log := log || case when r ->> 'status' = 'ok' then 'PASS an edit on the current version is accepted'
                     else 'FAIL current edit: ' || r::text end;
  r := public.push_unit(p, unit || jsonb_build_object('labels', jsonb_build_object('site', 'B')), n);
  log := log || case when r ->> 'status' = 'conflict' then 'PASS a stale edit is a conflict'
                     else 'FAIL stale edit: ' || r::text end;

  r := public.update_project(p, jsonb_build_object('name', 'Permission check 2'), 1);
  log := log || case when r ->> 'status' = 'ok' then 'PASS owner changes the settings' else 'FAIL settings: ' || r::text end;
  r := public.update_project(p, jsonb_build_object('name', 'Permission check 3'), 1);
  log := log || case when r ->> 'status' = 'conflict' then 'PASS stale settings are a conflict'
                     else 'FAIL stale settings: ' || r::text end;

  begin
    delete from public.members where project_id = p and role = 'owner';
    log := log || 'FAIL the last owner could be removed'::text;
  exception when check_violation then
    log := log || 'PASS the last owner cannot be removed'::text;
  end;
  reset role;

  -- Viewer: reads, but cannot write units, teeth, settings or members.
  perform set_config('request.jwt.claims',
    json_build_object('sub', v, 'email', viewer_email, 'role', 'authenticated')::text, true);
  set local role authenticated;
  select count(*) into n from public.units where project_id = p and not deleted;
  log := log || case when n = 1 then 'PASS viewer can read units' else 'FAIL viewer read ' || n || ' units' end;
  begin
    perform public.push_tooth(p, jsonb_build_object('id', t1, 'unit_id', u1, 'dentition', 'permanent',
      'jaw', 'upper', 'side', 'right', 'type', 'M2', 'created_at', now(), 'modified_at', now()), 1);
    log := log || 'FAIL viewer could change a tooth'::text;
  exception when insufficient_privilege then
    log := log || 'PASS viewer cannot change teeth'::text;
  end;
  begin
    perform public.update_project(p, jsonb_build_object('name', 'Viewer'), 2);
    log := log || 'FAIL viewer could change the settings'::text;
  exception when insufficient_privilege then
    log := log || 'PASS viewer cannot change the settings'::text;
  end;
  begin
    insert into public.members (project_id, email, role) values (p, outsider_email, 'owner');
    log := log || 'FAIL viewer could add a member'::text;
  exception when insufficient_privilege then
    log := log || 'PASS viewer cannot add members'::text;
  end;
  reset role;

  -- Owner again.
  perform set_config('request.jwt.claims',
    json_build_object('sub', o, 'email', owner_email, 'role', 'authenticated')::text, true);
  set local role authenticated;
  -- Deleting a unit whose tooth is still live answers has_teeth.
  select version into n from public.units where id = u1;
  r := public.push_unit(p, unit || jsonb_build_object('deleted', true), n);
  log := log || case when r ->> 'status' = 'has_teeth' then 'PASS deleting a unit with live teeth: has_teeth'
                     else 'FAIL unit with live teeth: ' || r::text end;
  -- An upload that reuses another project's row ids is refused.
  begin
    perform public.create_project(jsonb_build_object('id', gen_random_uuid(), 'name', 'Copy'),
      jsonb_build_array(unit));
    log := log || 'FAIL an upload took over another project''s unit'::text;
  exception when invalid_parameter_value then
    log := log || 'PASS an upload cannot take over another project''s rows'::text;
  end;
  reset role;

  -- Non-member: sees nothing and cannot push.
  perform set_config('request.jwt.claims',
    json_build_object('sub', gen_random_uuid(), 'email', outsider_email, 'role', 'authenticated')::text, true);
  set local role authenticated;
  select count(*) into n from public.units where project_id = p;
  log := log || case when n = 0 then 'PASS non-member sees no units' else 'FAIL non-member sees units' end;
  begin
    perform public.push_unit(p, jsonb_build_object('id', gen_random_uuid(), 'kind', 'individual', 'code', 'X',
      'created_at', now(), 'modified_at', now()), 0);
    log := log || 'FAIL non-member could add a unit'::text;
  exception when insufficient_privilege then
    log := log || 'PASS non-member cannot add units'::text;
  end;
  begin
    perform public._unit_with_code(p, 'UE-1', gen_random_uuid());
    log := log || 'FAIL a signed-in user could call an internal helper'::text;
  exception when insufficient_privilege then
    log := log || 'PASS internal helpers cannot be called'::text;
  end;
  reset role;

  delete from public.projects where id = p;
  insert into check_results (result) select unnest(log);
end $$;

select result from check_results order by n;
