-- =====================================================================
-- Sandra Poli | Banco de dados do portfólio (Supabase)
-- Cole este arquivo inteiro em: Supabase > SQL Editor > New query > Run
-- O banco nasce LIMPO: nenhum imóvel de exemplo é criado.
-- =====================================================================

-- 1) Quem pode administrar (somente a Sandra) ---------------------------
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.admins enable row level security;
drop policy if exists "admin lê a própria linha" on public.admins;
create policy "admin lê a própria linha" on public.admins
  for select to authenticated using (user_id = auth.uid());

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid())
$$;

-- 2) Imóveis ------------------------------------------------------------
create sequence if not exists public.imoveis_codigo_seq start 1;

create table if not exists public.imoveis (
  id          uuid primary key default gen_random_uuid(),
  codigo      text unique not null
              default ('SP-' || lpad(nextval('public.imoveis_codigo_seq')::text, 3, '0')),
  titulo      text not null,
  tipo        text,
  status      text not null default 'Disponível'
              check (status in ('Disponível','Reservado','Vendido')),
  cidade      text,
  bairro      text,
  condominio  text,
  preco       numeric,
  area        numeric,
  terreno     numeric,
  quartos     int,
  suites      int,
  banheiros   int,
  vagas       int,
  piscina     boolean not null default false,
  tags        text[] not null default '{}',
  descricao   text,
  fotos       text[] not null default '{}',
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists imoveis_status_idx on public.imoveis (status);

create or replace function public.set_updated_at() returns trigger
language plpgsql as $$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists imoveis_updated on public.imoveis;
create trigger imoveis_updated before update on public.imoveis
  for each row execute function public.set_updated_at();

-- 3) Segurança (RLS): público só LÊ imóveis não vendidos; só a Sandra escreve
alter table public.imoveis enable row level security;
drop policy if exists "público vê imóveis não vendidos" on public.imoveis;
drop policy if exists "admin vê tudo"   on public.imoveis;
drop policy if exists "admin insere"    on public.imoveis;
drop policy if exists "admin atualiza"  on public.imoveis;
drop policy if exists "admin exclui"    on public.imoveis;
create policy "público vê imóveis não vendidos" on public.imoveis
  for select to anon, authenticated using (status <> 'Vendido');
create policy "admin vê tudo"  on public.imoveis for select to authenticated using (public.is_admin());
create policy "admin insere"   on public.imoveis for insert to authenticated with check (public.is_admin());
create policy "admin atualiza" on public.imoveis for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy "admin exclui"   on public.imoveis for delete to authenticated using (public.is_admin());

grant usage, select on sequence public.imoveis_codigo_seq to authenticated;

-- 4) Fotos (Storage): leitura pública, escrita só da Sandra -------------
insert into storage.buckets (id, name, public) values ('imoveis', 'imoveis', true)
  on conflict (id) do nothing;
drop policy if exists "fotos: leitura pública" on storage.objects;
drop policy if exists "fotos: admin envia"     on storage.objects;
drop policy if exists "fotos: admin altera"    on storage.objects;
drop policy if exists "fotos: admin remove"    on storage.objects;
create policy "fotos: leitura pública" on storage.objects
  for select to anon, authenticated using (bucket_id = 'imoveis');
create policy "fotos: admin envia" on storage.objects
  for insert to authenticated with check (bucket_id = 'imoveis' and public.is_admin());
create policy "fotos: admin altera" on storage.objects
  for update to authenticated using (bucket_id = 'imoveis' and public.is_admin());
create policy "fotos: admin remove" on storage.objects
  for delete to authenticated using (bucket_id = 'imoveis' and public.is_admin());

-- 5) PASSO FINAL (rode depois de criar o usuário da Sandra em
--    Authentication > Users > Add user). Troque o e-mail abaixo:
-- insert into public.admins (user_id)
--   select id from auth.users where email = 'EMAIL_DA_SANDRA@exemplo.com';
