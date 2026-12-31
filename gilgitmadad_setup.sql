-- GilgitMadad: Supabase SQL Editor mein poora paste karke aik dafa Run karein.

create table admins (user_id uuid primary key references auth.users);
create table bans (mobile text primary key);
create table trusted (mobile text primary key);

create table posts (
  id bigint generated always as identity primary key,
  board text not null check (board in ('road','news','blood','lost')),
  place text not null check (char_length(place) between 2 and 120),
  route text, status text, kind text, blood_group text, name text,
  body text check (char_length(body) <= 1000),
  body_ur text, body_en text, source text, photo_url text,
  contact text check (contact ~ '^03[0-9]{9}$'),   -- sab ko nazar aata hai (blood, lost)
  mobile text check (mobile ~ '^03[0-9]{9}$'),     -- chhupa hua, sirf admin
  verified boolean not null default false,
  trusted boolean not null default false,
  created_at timestamptz not null default now()
);

create table confirmations (
  post_id bigint references posts on delete cascade,
  mobile text check (mobile ~ '^03[0-9]{9}$'),
  primary key (post_id, mobile)
);

create function is_admin() returns boolean language sql security definer set search_path = public as
$$ select exists (select 1 from admins where user_id = auth.uid()) $$;

create function is_banned(m text) returns boolean language sql security definer set search_path = public as
$$ select exists (select 1 from bans where mobile = m) $$;

create function set_trusted() returns trigger language plpgsql security definer set search_path = public as
$$ begin new.trusted := exists (select 1 from trusted where mobile = new.mobile); return new; end $$;
create trigger posts_trusted before insert on posts for each row execute function set_trusted();

create function confirm_post(p_id bigint, p_mobile text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if is_banned(p_mobile) then raise exception 'banned'; end if;
  if not exists (select 1 from posts where id = p_id and board = 'road'
      and mobile is distinct from p_mobile and created_at > now() - interval '3 hours')
    then raise exception 'not allowed'; end if;
  insert into confirmations values (p_id, p_mobile);
  update posts set verified = true where id = p_id
    and (select count(*) from confirmations where post_id = p_id) >= 2;
end $$;

-- Security
alter table admins enable row level security;
alter table bans enable row level security;
alter table trusted enable row level security;
alter table posts enable row level security;
alter table confirmations enable row level security;

revoke all on admins, bans, trusted, posts, confirmations from anon, authenticated;
grant select (id, board, place, route, status, kind, blood_group, name, body, body_ur, body_en,
  source, photo_url, contact, verified, trusted, created_at) on posts to anon;
grant insert (board, place, route, status, kind, blood_group, name, body, source, photo_url,
  contact, mobile) on posts to anon;
grant select, insert, update, delete on posts, bans, trusted to authenticated;

create policy public_read on posts for select to anon using (true);
create policy public_post on posts for insert to anon with check (
  board in ('road','blood','lost')
  and mobile is not null and not is_banned(mobile)
  and (contact is null or (board in ('blood','lost') and contact = mobile))
  and (board <> 'road' or (photo_url is not null and source is not null))
);
create policy admin_posts on posts for all to authenticated using (is_admin()) with check (is_admin());
create policy admin_bans on bans for all to authenticated using (is_admin()) with check (is_admin());
create policy admin_trusted on trusted for all to authenticated using (is_admin()) with check (is_admin());

-- Photos (2 MB tak)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 2097152, array['image/jpeg','image/png','image/webp']);
create policy photo_upload on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'photos');
