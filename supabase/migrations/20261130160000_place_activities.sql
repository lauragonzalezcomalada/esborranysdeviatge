-- places.id is not a uuid. place_id uses the same type as public.places.id.
do $$
declare
  id_type regtype;
begin
  select a.atttypid::regtype
    into id_type
  from pg_attribute a
  join pg_class c on c.oid = a.attrelid
  join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relname = 'places'
    and a.attname = 'id'
    and not a.attisdropped;

  if id_type is null then
    raise exception 'public.places.id was not found';
  end if;

  if to_regclass('public.activities') is null then
    execute format($sql$
      create table public.activities (
        id uuid primary key default gen_random_uuid(),
        created_at timestamptz not null default now(),
        name text not null,
        description text,
        order_weight integer not null default 0,
        place_id %s not null references public.places (id) on delete cascade,
        longitude double precision,
        latitude double precision
      )
    $sql$, id_type);
  end if;
end $$;

create index if not exists activities_place_id_idx
  on public.activities (place_id, order_weight);

alter table public.activities enable row level security;

drop policy if exists "public activities" on public.activities;
create policy "public activities"
  on public.activities
  for all
  to anon, authenticated
  using (true)
  with check (true);

grant select, insert, update, delete on public.activities to anon, authenticated;
