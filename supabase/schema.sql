-- Run once in SQL Editor of a fresh Supabase project.
create table public.members (id uuid primary key references auth.users(id) on delete cascade, name text not null check(length(name) between 1 and 100));
create table public.props (id uuid primary key default gen_random_uuid(), name text not null check(length(trim(name)) > 0), priority text not null default 'Keine' check(priority in ('Keine','Unbedingt','Wichtig','Vielleicht','Optional','So bald wie möglich')), status text not null default 'Offen' check(status in ('Offen','In Arbeit','Fertig','Fehlt')), context text not null default '', first_scene text not null default '', other_scenes text not null default '', notes text not null default '', photo_path text, links jsonb not null default '[]'::jsonb check(jsonb_typeof(links)='array'), revision bigint not null default 0);
create table public.assignments (prop_id uuid references public.props(id) on delete cascade, member_id uuid references public.members(id) on delete cascade, primary key(prop_id,member_id));
create function public.is_member() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.members where id=auth.uid()) $$;
revoke all on function public.is_member() from public; grant execute on function public.is_member() to authenticated;
alter table public.members enable row level security;
alter table public.props enable row level security;
alter table public.assignments enable row level security;
create policy members_read on public.members for select to authenticated using(public.is_member());
create policy props_access on public.props for all to authenticated using(public.is_member()) with check(public.is_member());
create policy assignments_access on public.assignments for all to authenticated using(public.is_member()) with check(public.is_member());
-- Save details and assignments atomically, rejecting stale edits.
create function public.save_prop(p jsonb, assignees uuid[], expected_revision bigint) returns uuid language plpgsql security invoker set search_path='' as $$
declare pid uuid; begin
if not public.is_member() then raise exception 'Keine Berechtigung'; end if;
if p->>'id' is null then
insert into public.props(name,priority,status,context,first_scene,other_scenes,notes,photo_path,links) values(p->>'name',p->>'priority',p->>'status',p->>'context',p->>'first_scene',p->>'other_scenes',p->>'notes',p->>'photo_path',p->'links') returning id into pid;
else
update public.props set name=p->>'name',priority=p->>'priority',status=p->>'status',context=p->>'context',first_scene=p->>'first_scene',other_scenes=p->>'other_scenes',notes=p->>'notes',photo_path=p->>'photo_path',links=p->'links',revision=revision+1 where id=(p->>'id')::uuid and revision=expected_revision returning id into pid;
if pid is null then raise exception 'Requisite wurde inzwischen geändert. Bitte neu laden und erneut bearbeiten.'; end if;
end if;
delete from public.assignments where prop_id=pid;
insert into public.assignments(prop_id,member_id) select pid, unnest(assignees);
return pid; end $$;
revoke all on function public.save_prop(jsonb,uuid[],bigint) from public; grant execute on function public.save_prop(jsonb,uuid[],bigint) to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('prop-photos','prop-photos',false,2097152,array['image/jpeg','image/png','image/webp']);
create policy photos_read on storage.objects for select to authenticated using(bucket_id='prop-photos' and public.is_member());
create policy photos_insert on storage.objects for insert to authenticated with check(bucket_id='prop-photos' and public.is_member());
create policy photos_delete on storage.objects for delete to authenticated using(bucket_id='prop-photos' and public.is_member());
alter publication supabase_realtime add table public.props, public.assignments, public.members;
