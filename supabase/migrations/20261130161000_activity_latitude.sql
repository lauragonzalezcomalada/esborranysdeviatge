do $$
begin
  if exists (
    select 1
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'activities'
      and column_name = 'altitude'
  ) then
    alter table public.activities rename column altitude to latitude;
  end if;
end $$;
