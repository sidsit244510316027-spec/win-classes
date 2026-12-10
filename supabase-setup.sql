-- Run this script in the Supabase SQL Editor.
-- It creates the notes schema and policies, then upserts metadata for the ten
-- chapter PDFs. It does not upload, replace, or delete Storage objects.

create table if not exists public.notes (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(btrim(title)) between 1 and 120),
  subject text not null check (char_length(btrim(subject)) between 1 and 80),
  semester text,
  file_name text not null,
  storage_path text not null,
  created_by uuid references auth.users(id) on delete set null,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.notes
  add column if not exists semester text;

do $$
begin
  if exists (
    select 1
    from public.notes
    group by storage_path
    having count(*) > 1
  ) then
    raise exception 'public.notes contains duplicate storage_path values; resolve them before running this script.';
  end if;
end
$$;

create unique index if not exists notes_storage_path_uidx
  on public.notes (storage_path);

create table if not exists public.note_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.notes enable row level security;
alter table public.note_admins enable row level security;

revoke all on table public.note_admins from public, anon, authenticated;

create or replace function public.is_note_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from public.note_admins
    where user_id = (select auth.uid())
  );
$function$;

revoke all on function public.is_note_admin() from public;
grant execute on function public.is_note_admin() to anon, authenticated;

-- Replace existing notes-table policies so older permissive rules cannot
-- expose unpublished rows or bypass the admin checks.
do $$
declare
  existing_policy record;
begin
  for existing_policy in
    select policyname
    from pg_policies
    where schemaname = 'public'
      and tablename = 'notes'
  loop
    execute format('drop policy %I on public.notes', existing_policy.policyname);
  end loop;
end
$$;

create policy "Anyone can read published notes"
  on public.notes for select
  to anon, authenticated
  using (is_published or public.is_note_admin());

create policy "Note admins can create notes"
  on public.notes for insert
  to authenticated
  with check (public.is_note_admin());

create policy "Note admins can edit notes"
  on public.notes for update
  to authenticated
  using (public.is_note_admin())
  with check (public.is_note_admin());

create policy "Note admins can delete notes"
  on public.notes for delete
  to authenticated
  using (public.is_note_admin());

revoke all on table public.notes from public, anon, authenticated;
grant select on table public.notes to anon, authenticated;
grant insert, update, delete on table public.notes to authenticated;

-- Keep the existing public-URL integration. A public bucket makes every
-- object in it publicly downloadable, so only put public study materials here.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('notes', 'notes', true, 524288000, array['application/pdf'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anyone can read published note PDFs" on storage.objects;
drop policy if exists "Note admins can upload PDFs" on storage.objects;
drop policy if exists "Note admins can update PDFs" on storage.objects;
drop policy if exists "Note admins can delete PDFs" on storage.objects;
drop policy if exists "Notes bucket is read only for inserts" on storage.objects;
drop policy if exists "Notes bucket is read only for updates" on storage.objects;
drop policy if exists "Notes bucket is read only for deletes" on storage.objects;
drop policy if exists "Public can read published note files" on storage.objects;
drop policy if exists "Only note admins can upload files" on storage.objects;
drop policy if exists "Only note admins can update files" on storage.objects;
drop policy if exists "Only note admins can delete files" on storage.objects;
drop policy if exists "Notes uploads require an admin" on storage.objects;
drop policy if exists "Notes updates require an admin" on storage.objects;
drop policy if exists "Notes deletes require an admin" on storage.objects;

create policy "Public can read published note files"
  on storage.objects for select
  to anon, authenticated
  using (
    bucket_id = 'notes'
    and (
      public.is_note_admin()
      or exists (
        select 1
        from public.notes
        where notes.storage_path = storage.objects.name
          and notes.is_published
      )
    )
  );

create policy "Only note admins can upload files"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'notes' and public.is_note_admin());

create policy "Only note admins can update files"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'notes' and public.is_note_admin())
  with check (bucket_id = 'notes' and public.is_note_admin());

create policy "Only note admins can delete files"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'notes' and public.is_note_admin());

-- Restrictive guards ensure other permissive Storage policies cannot grant
-- non-admin users write access to this bucket.
create policy "Notes uploads require an admin"
  on storage.objects as restrictive for insert
  to public
  with check (bucket_id <> 'notes' or public.is_note_admin());

create policy "Notes updates require an admin"
  on storage.objects as restrictive for update
  to public
  using (bucket_id <> 'notes' or public.is_note_admin())
  with check (bucket_id <> 'notes' or public.is_note_admin());

create policy "Notes deletes require an admin"
  on storage.objects as restrictive for delete
  to public
  using (bucket_id <> 'notes' or public.is_note_admin());

insert into public.notes
  (title, subject, semester, file_name, storage_path, is_published)
values
  ('Chapter 1: સંબંધ અને વિધેય', 'Mathematics', null, 'chapter-01.pdf', 'chapter-01.pdf', true),
  ('Chapter 2: ત્રિકોણમિતીય પ્રતિવિધેયો', 'Mathematics', null, 'chapter-02.pdf', 'chapter-02.pdf', true),
  ('Chapter 3: શ્રેણિક', 'Mathematics', null, 'chapter-03.pdf', 'chapter-03.pdf', true),
  ('Chapter 4: નિશ્ચાયક', 'Mathematics', null, 'chapter-04.pdf', 'chapter-04.pdf', true),
  ('Chapter 5: સાતત્ય અને વિકલનીયતા', 'Mathematics', null, 'chapter-05.pdf', 'chapter-05.pdf', true),
  ('Chapter 6', 'Mathematics', null, 'chapter-06.pdf', 'chapter-06.pdf', true),
  ('Chapter 7', 'Mathematics', null, 'chapter-07.pdf', 'chapter-07.pdf', true),
  ('Chapter 8', 'Mathematics', null, 'chapter-08.pdf', 'chapter-08.pdf', true),
  ('Chapter 9', 'Mathematics', null, 'chapter-09.pdf', 'chapter-09.pdf', true),
  ('Chapter 10', 'Mathematics', null, 'chapter-10.pdf', 'chapter-10.pdf', true)
on conflict (storage_path) do update
set title = excluded.title,
    subject = excluded.subject,
    semester = excluded.semester,
    file_name = excluded.file_name,
    is_published = excluded.is_published;

-- To authorize an admin, first create/confirm their Supabase Auth user, then
-- run this separately with their email. No admins are added by default:
--
-- insert into public.note_admins (user_id)
-- select id from auth.users where email = 'ADMIN_EMAIL_HERE'
-- on conflict (user_id) do nothing;
