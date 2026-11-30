-- Run once in the Supabase SQL Editor for the existing database.
-- RLS policies and permissions are unchanged.
begin;
alter table public.props drop constraint if exists props_priority_check;
alter table public.props add constraint props_priority_check
  check (priority in ('Keine','Unbedingt','Wichtig','Vielleicht','Optional','So bald wie möglich'));
update public.props set priority='So bald wie möglich', revision=revision+1
  where lower(trim(name))='urne' and priority<>'So bald wie möglich';
commit;
