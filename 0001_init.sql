-- =========================================================
-- ЦЭЦЭРЛЭГИЙН ХҮҮХДИЙН ХӨГЖИЛ ХЯНАХ СИСТЕМ
-- Supabase (PostgreSQL) schema
-- =========================================================

-- ---------- 1. ХЭРЭГЛЭГЧ (БАГШ) ХҮСНЭГТ ----------
-- auth.users -> teachers 1:1 (Supabase Auth-той холбогдоно)
create table public.teachers (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  created_at timestamptz not null default now()
);

alter table public.teachers enable row level security;

create policy "Teachers can view own profile"
  on public.teachers for select
  using (auth.uid() = id);

create policy "Teachers can update own profile"
  on public.teachers for update
  using (auth.uid() = id);

create policy "Teachers can insert own profile"
  on public.teachers for insert
  with check (auth.uid() = id);


-- ---------- 2. БҮЛЭГ ХҮСНЭГТ ----------
create table public.groups (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.teachers(id) on delete cascade,
  name text not null,                    -- жишээ: "Наран бүлэг"
  age_group text,                        -- жишээ: "5 нас"
  school_year text not null default to_char(now(), 'YYYY') || '-' || to_char(now() + interval '1 year', 'YYYY'),
  created_at timestamptz not null default now()
);

alter table public.groups enable row level security;

create policy "Teachers manage own groups"
  on public.groups for all
  using (auth.uid() = teacher_id)
  with check (auth.uid() = teacher_id);


-- ---------- 3. ХҮҮХЭД ХҮСНЭГТ ----------
create table public.children (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  teacher_id uuid not null references public.teachers(id) on delete cascade,

  -- Хүүхдийн хувийн мэдээлэл
  full_name text not null,
  gender text check (gender in ('эр', 'эм')),
  birth_date date not null,
  register_number text,                  -- регистрийн дугаар (сонголттой)
  home_address text,
  photo_url text,                        -- профайл зураг (Storage-д хадгална)

  -- Эцэг (аав)
  father_name text,
  father_phone text,
  father_workplace text,

  -- Эх (ээж)
  mother_name text,
  mother_phone text,
  mother_workplace text,

  -- Асран хамгаалагч (эцэг эх биш бол)
  guardian_name text,
  guardian_phone text,
  guardian_relation text,

  notes text,                            -- нэмэлт тэмдэглэл (харшил, эрүүл мэнд гэх мэт)
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.children enable row level security;

create policy "Teachers manage own children"
  on public.children for all
  using (auth.uid() = teacher_id)
  with check (auth.uid() = teacher_id);

create index idx_children_group on public.children(group_id);
create index idx_children_teacher on public.children(teacher_id);


-- ---------- 4. СУРАЛЦАХУЙН 7 ЧИГЛЭЛ (lookup table) ----------
create table public.learning_areas (
  id smallint primary key,
  name text not null,
  name_short text not null
);

insert into public.learning_areas (id, name, name_short) values
  (1, 'Эх хэл, харилцаа', 'Эх хэл'),
  (2, 'Математик', 'Математик'),
  (3, 'Шинжлэх ухаан, цахим технологи', 'Шинжлэх ухаан'),
  (4, 'Бие бялдар', 'Бие бялдар'),
  (5, 'Нийгэмшил, сэтгэл хөдлөл', 'Нийгэмшил'),
  (6, 'Урлаг, бүтээлч байдал', 'Урлаг'),
  (7, 'Хөдөлмөр, аюулгүй байдал', 'Хөдөлмөр');

alter table public.learning_areas enable row level security;

create policy "Anyone authenticated can read learning areas"
  on public.learning_areas for select
  to authenticated
  using (true);


-- ---------- 5. АЖИГЛАЛТ / ТЭМДЭГЛЭЛ ХҮСНЭГТ ----------
create table public.observations (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.children(id) on delete cascade,
  teacher_id uuid not null references public.teachers(id) on delete cascade,
  learning_area_id smallint not null references public.learning_areas(id),

  observed_date date not null default current_date,
  description text not null,             -- юу хийж, хэлснийг ажигласан тэмдэглэл
  score smallint check (score between 1 and 4),  -- 1-4 шаталсан түвшин (сонголттой)
  conclusion text,                       -- багшийн дүгнэлт

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.observations enable row level security;

create policy "Teachers manage own observations"
  on public.observations for all
  using (auth.uid() = teacher_id)
  with check (auth.uid() = teacher_id);

create index idx_observations_child on public.observations(child_id);
create index idx_observations_date on public.observations(observed_date);
create index idx_observations_area on public.observations(learning_area_id);


-- ---------- 6. АЖИГЛАЛТЫН ЗУРАГ (олон зураг нэг ажиглалтад) ----------
create table public.observation_photos (
  id uuid primary key default gen_random_uuid(),
  observation_id uuid not null references public.observations(id) on delete cascade,
  photo_url text not null,               -- Supabase Storage public URL
  created_at timestamptz not null default now()
);

alter table public.observation_photos enable row level security;

create policy "Teachers manage own observation photos"
  on public.observation_photos for all
  using (
    exists (
      select 1 from public.observations o
      where o.id = observation_id and o.teacher_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.observations o
      where o.id = observation_id and o.teacher_id = auth.uid()
    )
  );


-- ---------- 7. AUTO updated_at trigger ----------
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger trg_children_updated_at
  before update on public.children
  for each row execute function public.set_updated_at();

create trigger trg_observations_updated_at
  before update on public.observations
  for each row execute function public.set_updated_at();


-- ---------- 8. VIEW: сар/улирлын дундаж оноо (аналитик) ----------
create or replace view public.monthly_area_scores as
select
  o.teacher_id,
  o.child_id,
  o.learning_area_id,
  la.name as area_name,
  date_trunc('month', o.observed_date)::date as month,
  avg(o.score)::numeric(3,1) as avg_score,
  count(*) as observation_count
from public.observations o
join public.learning_areas la on la.id = o.learning_area_id
where o.score is not null
group by o.teacher_id, o.child_id, o.learning_area_id, la.name, date_trunc('month', o.observed_date);

create or replace view public.quarterly_area_scores as
select
  o.teacher_id,
  o.child_id,
  o.learning_area_id,
  la.name as area_name,
  ('Q' || extract(quarter from o.observed_date) || ' ' || extract(year from o.observed_date))::text as quarter,
  extract(year from o.observed_date)::int as year,
  extract(quarter from o.observed_date)::int as quarter_num,
  avg(o.score)::numeric(3,1) as avg_score,
  count(*) as observation_count
from public.observations o
join public.learning_areas la on la.id = o.learning_area_id
where o.score is not null
group by o.teacher_id, o.child_id, o.learning_area_id, la.name,
  extract(year from o.observed_date), extract(quarter from o.observed_date);

-- Views inherit RLS from underlying tables via security_invoker (PG15+)
alter view public.monthly_area_scores set (security_invoker = true);
alter view public.quarterly_area_scores set (security_invoker = true);


-- ---------- 9. STORAGE BUCKETS ----------
insert into storage.buckets (id, name, public)
values ('child-photos', 'child-photos', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('observation-photos', 'observation-photos', true)
on conflict (id) do nothing;

-- Storage policies: teacher can upload/read/delete own files (path prefix = teacher_id)
create policy "Teachers upload own child photos"
  on storage.objects for insert
  with check (bucket_id = 'child-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Teachers read own child photos"
  on storage.objects for select
  using (bucket_id = 'child-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Teachers delete own child photos"
  on storage.objects for delete
  using (bucket_id = 'child-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Teachers upload own observation photos"
  on storage.objects for insert
  with check (bucket_id = 'observation-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Teachers read own observation photos"
  on storage.objects for select
  using (bucket_id = 'observation-photos' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Teachers delete own observation photos"
  on storage.objects for delete
  using (bucket_id = 'observation-photos' and (storage.foldername(name))[1] = auth.uid()::text);
