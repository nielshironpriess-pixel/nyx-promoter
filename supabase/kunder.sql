-- Find kunder: din offentlige booking-side og henvendelser fra den.
-- Kør hele filen i Supabase → SQL Editor → New query → Run (projektet "goon").
-- Kunder uden login kan KUN sende en henvendelse via funktionen nyx_book_request
-- og læse navn/WhatsApp/Instagram på siden. Alt andet kan kun ejeren se.

create table if not exists public.nyx_book_pages (
  owner uuid primary key references auth.users on delete cascade default auth.uid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]{2,30}$'),
  name text check (char_length(name) <= 60),
  whatsapp text check (char_length(whatsapp) <= 30),
  ig text check (char_length(ig) <= 40),
  created_at timestamptz not null default now()
);
alter table public.nyx_book_pages enable row level security;
drop policy if exists "egen side" on public.nyx_book_pages;
create policy "egen side" on public.nyx_book_pages for all to authenticated
  using (owner = auth.uid()) with check (owner = auth.uid());

create table if not exists public.nyx_requests (
  id uuid primary key default gen_random_uuid(),
  owner uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now(),
  status text not null default 'ny' check (status in ('ny', 'booket', 'arkiv')),
  data jsonb not null
);
create index if not exists nyx_requests_owner on public.nyx_requests (owner, created_at desc);
alter table public.nyx_requests enable row level security;
drop policy if exists "egne henvendelser" on public.nyx_requests;
create policy "egne henvendelser" on public.nyx_requests for all to authenticated
  using (owner = auth.uid()) with check (owner = auth.uid());

-- offentlig: det booking-siden viser om dig
create or replace function public.nyx_book_info(p_slug text)
returns json language sql stable security definer set search_path = public as $$
  select json_build_object('name', name, 'whatsapp', whatsapp, 'ig', ig)
  from nyx_book_pages where slug = lower(p_slug)
$$;

-- offentlig: send en henvendelse (højst 30 i timen pr. side, så den ikke kan spammes)
create or replace function public.nyx_book_request(p_slug text, p_data jsonb)
returns boolean language plpgsql security definer set search_path = public as $$
declare o uuid;
begin
  select owner into o from nyx_book_pages where slug = lower(p_slug);
  if o is null then raise exception 'Siden findes ikke'; end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object' or octet_length(p_data::text) > 4000 then raise exception 'For lang besked'; end if;
  if coalesce(trim(p_data->>'name'), '') = '' or (coalesce(trim(p_data->>'phone'), '') = '' and coalesce(trim(p_data->>'email'), '') = '') then
    raise exception 'Mangler navn og telefon eller mail';
  end if;
  if (select count(*) from nyx_requests where owner = o and created_at > now() - interval '1 hour') >= 30 then
    raise exception 'For mange henvendelser lige nu. Prøv igen senere.';
  end if;
  insert into nyx_requests (owner, data) values (o, p_data);
  return true;
end $$;

revoke all on function public.nyx_book_info(text) from public;
revoke all on function public.nyx_book_request(text, jsonb) from public;
grant execute on function public.nyx_book_info(text) to anon, authenticated;
grant execute on function public.nyx_book_request(text, jsonb) to anon, authenticated;
