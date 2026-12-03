-- Script para rodar no SQL Editor do Supabase (uma vez só)

create table autores (
  id bigint primary key,
  nome text not null,
  data_nascimento date,
  cidade_nascimento text,
  pais_nascimento text
);

create table categorias (
  id bigint primary key,
  nome text not null
);

create table editoras (
  id bigint primary key,
  nome text not null,
  pais text
);

create table livros (
  id bigint primary key,
  titulo text not null,
  ano integer,
  autor_id bigint not null references autores (id),
  categoria_id bigint not null references categorias (id),
  editora_id bigint not null references editoras (id),
  foto_capa text
);

-- Como a primeira versão não tem login, libera o acesso pela chave "anon".
-- (qualquer pessoa com a chave consegue ler/escrever, então é só pra o trabalho)
alter table autores enable row level security;
alter table categorias enable row level security;
alter table editoras enable row level security;
alter table livros enable row level security;

-- Além das políticas de RLS, a API precisa de privilégios nas tabelas.
grant usage on schema public to anon;
grant select, insert, update, delete on public.autores, public.categorias,
  public.editoras, public.livros to anon;

create policy "acesso autores" on autores
  for all to anon using (true) with check (true);
create policy "acesso categorias" on categorias
  for all to anon using (true) with check (true);
create policy "acesso editoras" on editoras
  for all to anon using (true) with check (true);
create policy "acesso livros" on livros
  for all to anon using (true) with check (true);

-- Bucket para as fotos das capas
insert into storage.buckets (id, name, public)
values ('capas', 'capas', true);

create policy "acesso capas" on storage.objects
  for all to anon
  using (bucket_id = 'capas')
  with check (bucket_id = 'capas');
