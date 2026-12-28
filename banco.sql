create table public.posts(id bigint generated always as identity primary key, body text not null check(char_length(body) between 1 and 5000), image_url text, image_path text, created_at timestamptz not null default now());
create table public.admins(user_id uuid primary key references auth.users on delete cascade);
alter table public.posts enable row level security;
alter table public.admins enable row level security;
create function public.is_admin() returns boolean language sql security definer set search_path='' as $$ select exists(select 1 from public.admins where user_id=auth.uid()) $$;
grant select on public.posts to anon, authenticated;
grant insert, delete on public.posts to authenticated;
create policy ler on public.posts for select using(true);
create policy criar on public.posts for insert to authenticated with check(public.is_admin());
create policy apagar on public.posts for delete to authenticated using(public.is_admin());
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('posts','posts',true,3000000,array['image/jpeg']);
create policy img_criar on storage.objects for insert to authenticated with check(bucket_id='posts' and public.is_admin());
create policy img_ver on storage.objects for select to authenticated using(bucket_id='posts' and public.is_admin());
create policy img_apagar on storage.objects for delete to authenticated using(bucket_id='posts' and public.is_admin());
-- Rode DEPOIS de criar o usuário da Fábia em Authentication:
-- insert into public.admins select id from auth.users where email='montenegroneuropsicologia@gmail.com';
