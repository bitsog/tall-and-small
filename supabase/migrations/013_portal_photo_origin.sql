alter table public.work_projects add column if not exists created_via text not null default 'sms';
alter table public.work_projects drop constraint if exists work_projects_created_via_check;
alter table public.work_projects add constraint work_projects_created_via_check check (created_via in ('sms','portal'));
create index if not exists work_projects_source_status_idx on public.work_projects(created_via,status,updated_at desc);