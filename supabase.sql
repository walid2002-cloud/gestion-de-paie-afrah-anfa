-- =====================================================================
--  Gestion de paie — base de données Supabase
--  À exécuter UNE SEULE FOIS dans Supabase : SQL Editor > New query > Run
--  Le même projet Supabase peut servir aux deux entreprises :
--    'AA' = Afrah Anfa, 'BP' = BP Restauration
-- =====================================================================

-- 1. Qui a le droit d'utiliser quelle application
create table if not exists public.membres (
  user_id uuid not null references auth.users(id) on delete cascade,
  app     text not null check (app in ('AA','BP')),
  role    text not null check (role in ('owner','editor')),
  primary key (user_id, app)
);

-- 2. Les données de paie (employés, saisies mensuelles, paramètres, clôtures)
create table if not exists public.docs (
  app        text not null check (app in ('AA','BP')),
  path       text not null,
  coll       text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid(),
  primary key (app, path)
);
create index if not exists docs_app_coll on public.docs (app, coll);

-- 3. Historique de toutes les modifications (rien ne se perd)
create table if not exists public.historique (
  id      bigserial primary key,
  app     text not null,
  path    text not null,
  action  text not null,
  ancien  jsonb,
  nouveau jsonb,
  par     uuid,
  le      timestamptz not null default now()
);

-- Rôle de l'utilisateur connecté pour une application (null = aucun accès)
create or replace function public.role_de(a text) returns text
language sql stable security definer set search_path = public as $$
  select role from public.membres where user_id = auth.uid() and app = a
$$;

-- Date et auteur de chaque modification, posés par la base (non falsifiables)
create or replace function public.docs_auteur() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  new.updated_by := auth.uid();
  return new;
end $$;
drop trigger if exists docs_auteur on public.docs;
create trigger docs_auteur before insert or update on public.docs
  for each row execute function public.docs_auteur();

create or replace function public.docs_historique() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'DELETE' then
    insert into public.historique(app, path, action, ancien, par) values (old.app, old.path, 'suppression', old.data, auth.uid());
    return old;
  elsif tg_op = 'UPDATE' then
    if new.data is distinct from old.data then
      insert into public.historique(app, path, action, ancien, nouveau, par) values (new.app, new.path, 'modification', old.data, new.data, auth.uid());
    end if;
    return new;
  else
    insert into public.historique(app, path, action, nouveau, par) values (new.app, new.path, 'creation', new.data, auth.uid());
    return new;
  end if;
end $$;
drop trigger if exists docs_historique on public.docs;
create trigger docs_historique after insert or update or delete on public.docs
  for each row execute function public.docs_historique();

-- 4. Sécurité : personne ne voit ni ne modifie rien sans autorisation
alter table public.membres    enable row level security;
alter table public.docs       enable row level security;
alter table public.historique enable row level security;

drop policy if exists membres_lire on public.membres;
create policy membres_lire on public.membres for select to authenticated
  using (user_id = auth.uid());

drop policy if exists docs_lire on public.docs;
create policy docs_lire on public.docs for select to authenticated
  using (public.role_de(app) is not null);

-- Employés et saisies : responsable + secrétaire.
-- Paramètres légaux et clôtures : responsable (owner) uniquement.
drop policy if exists docs_creer on public.docs;
create policy docs_creer on public.docs for insert to authenticated
  with check (public.role_de(app) = 'owner'
    or (public.role_de(app) = 'editor' and coll not in ('config','clotures')));

drop policy if exists docs_modifier on public.docs;
create policy docs_modifier on public.docs for update to authenticated
  using (public.role_de(app) = 'owner'
    or (public.role_de(app) = 'editor' and coll not in ('config','clotures')))
  with check (public.role_de(app) = 'owner'
    or (public.role_de(app) = 'editor' and coll not in ('config','clotures')));

drop policy if exists docs_supprimer on public.docs;
create policy docs_supprimer on public.docs for delete to authenticated
  using (public.role_de(app) = 'owner'
    or (public.role_de(app) = 'editor' and coll not in ('config','clotures')));

drop policy if exists historique_lire on public.historique;
create policy historique_lire on public.historique for select to authenticated
  using (public.role_de(app) = 'owner');

-- 5. Mise à jour en temps réel entre les ordinateurs
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

-- =====================================================================
--  ÉTAPE SUIVANTE : donner les accès (à refaire pour chaque personne)
--  1) Authentication > Users > Add user > Create new user
--     (e-mail + mot de passe, cocher « Auto Confirm User »)
--  2) Puis exécuter, en remplaçant les e-mails :
--
--  insert into public.membres (user_id, app, role)
--  select id, 'AA', 'owner'  from auth.users where email = 'responsable@exemple.ma';
--  insert into public.membres (user_id, app, role)
--  select id, 'AA', 'editor' from auth.users where email = 'secretaire@exemple.ma';
--
--  ('AA' = Afrah Anfa, 'BP' = BP Restauration ; 'owner' = responsable,
--   'editor' = secrétaire)
-- =====================================================================
