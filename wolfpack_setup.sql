-- WOLF PACK x MaBine_Pazed : run this whole file ONCE in Supabase SQL Editor

-- Only users listed here can manage the site
create table public.admins (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.admins where user_id = (select auth.uid())) $$;

create table public.artist_profile (
  id int primary key default 1 check (id = 1),
  brand text, name text, tagline text, hero_text text, bio text,
  genres text[], profile_pic text, whatsapp text, telegram text
);

create table public.social_links (
  id bigint generated always as identity primary key,
  owner text not null, platform text not null,
  url text not null default '', sort int not null default 0,
  unique (owner, platform)
);

create table public.stories (
  id bigint generated always as identity primary key,
  title text not null, chapter int not null default 1 check (chapter between 1 and 3),
  cover_url text, story_date date not null default current_date,
  body text not null, author text not null default '@plug_pazed_niMK',
  likes int not null default 0, created_at timestamptz not null default now()
);

create table public.songs (
  id bigint generated always as identity primary key,
  title text not null, genre text not null, audio_url text not null, cover_url text,
  likes int not null default 0, created_at timestamptz not null default now()
);

create table public.videos (
  id bigint generated always as identity primary key,
  title text not null, video_url text, embed_url text, thumb_url text,
  likes int not null default 0, created_at timestamptz not null default now()
);

create table public.gallery (
  id bigint generated always as identity primary key,
  image_url text not null, caption text, created_at timestamptz not null default now()
);

create table public.events (
  id bigint generated always as identity primary key,
  title text not null, event_date date not null, venue text not null, ticket_url text
);

create table public.comments (
  id bigint generated always as identity primary key,
  target_type text not null check (target_type in ('story','song','video')),
  target_id bigint not null,
  name text not null check (char_length(name) between 1 and 60),
  body text not null check (char_length(body) between 1 and 1000),
  reply text, created_at timestamptz not null default now()
);

create table public.messages (
  id bigint generated always as identity primary key,
  kind text not null default 'message' check (kind in ('message','booking')),
  name text not null check (char_length(name) between 1 and 80),
  contact text not null check (char_length(contact) between 3 and 120),
  body text not null check (char_length(body) between 1 and 3000),
  replied boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.subscribers (
  id bigint generated always as identity primary key,
  name text check (char_length(name) <= 80),
  contact text not null unique check (char_length(contact) between 3 and 120),
  created_at timestamptz not null default now()
);

-- Seed data
insert into public.artist_profile (id, brand, name, tagline, hero_text, bio, genres, whatsapp, telegram) values (
  1, 'Wolf Pack 🐺 x MaBine_Pazed', 'We are Wolfpack. Zambia Kuchalo',
  'LSK the Genesis. KTK / Pa-Ndola / Chilanga been in story. Now Revelation, It''s Zambia 🇿🇲 Ku-Chalo 🇿🇲',
  'We are Wolfpack. Zambia Kuchalo',
  'Torry and Xswae. Developer and story-teller: @plug_pazed_niMK. Shout out @bastoner_pandola.',
  array['Hip-Hop','Trap','R&B','Electronic','Blues','Afro','Modern Day Kalindula'],
  '0979276543', '@plug_pazed_niMK'
);

insert into public.social_links (owner, platform, sort) values
 ('Torry','Instagram',1), ('Torry','Facebook',2), ('Torry','Spotify',3), ('Xswae','Spotify',4);
insert into public.social_links (owner, platform, sort)
select 'Wolfpack', p, 10 + n from unnest(array['Spotify','Apple Music','YouTube','TikTok',
  'Instagram','Facebook','X','Audiomack','Boomplay']) with ordinality as t(p, n);
insert into public.social_links (owner, platform, url, sort) values
 ('Wolfpack','Telegram','https://t.me/plug_pazed_niMK',30),
 ('Wolfpack','WhatsApp','https://wa.me/260979276543',31);

-- Security: admin can do everything
do $$
declare t text;
begin
  foreach t in array array['artist_profile','social_links','stories','songs','videos',
    'gallery','events','comments','messages','subscribers'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy admin_all on public.%I for all to authenticated
      using (public.is_admin()) with check (public.is_admin())', t);
  end loop;
  -- public can read site content
  foreach t in array array['artist_profile','social_links','stories','songs','videos',
    'gallery','events','comments'] loop
    execute format('create policy public_read on public.%I for select using (true)', t);
  end loop;
  -- fans can send
  foreach t in array array['comments','messages','subscribers'] loop
    execute format('create policy fan_insert on public.%I for insert to anon, authenticated with check (true)', t);
  end loop;
end $$;

-- API permissions
grant usage on schema public to anon, authenticated;
revoke all on public.artist_profile, public.social_links, public.stories, public.songs, public.videos,
  public.gallery, public.events, public.comments, public.messages, public.subscribers from anon, authenticated;
grant select on public.artist_profile, public.social_links, public.stories, public.songs,
  public.videos, public.gallery, public.events, public.comments to anon, authenticated;
-- fans can only fill these columns (they cannot fake an artist reply)
grant insert (target_type, target_id, name, body) on public.comments to anon, authenticated;
grant insert (kind, name, contact, body) on public.messages to anon, authenticated;
grant insert (name, contact) on public.subscribers to anon, authenticated;
grant select on public.messages, public.subscribers to authenticated;
grant insert, update, delete on public.artist_profile, public.social_links, public.stories,
  public.songs, public.videos, public.gallery, public.events to authenticated;
grant update, delete on public.comments, public.messages, public.subscribers to authenticated;
grant all on all tables in schema public to service_role;
grant execute on function public.is_admin() to anon, authenticated;

-- Likes
create or replace function public.like_item(kind text, item bigint) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if kind = 'story' then update public.stories set likes = likes + 1 where id = item;
  elsif kind = 'song' then update public.songs set likes = likes + 1 where id = item;
  elsif kind = 'video' then update public.videos set likes = likes + 1 where id = item;
  end if;
end $$;
grant execute on function public.like_item(text, bigint) to anon, authenticated;

-- Storage (public files, only admin can upload/change)
insert into storage.buckets (id, name, public) values
 ('audio','audio',true), ('videos','videos',true), ('images','images',true);

create policy wolf_admin_files on storage.objects for all to authenticated
  using (bucket_id in ('audio','videos','images') and public.is_admin())
  with check (bucket_id in ('audio','videos','images') and public.is_admin());
