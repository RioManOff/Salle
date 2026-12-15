-- ============================================================
--  Carnet de salle : comptes et sauvegarde en ligne
--
--  À coller dans Supabase > SQL Editor > New query, puis « Run ».
--  Tu peux le relancer sans risque : rien n'est supprimé.
--  Ça ne touche pas à la table des vinyles/CD (items).
-- ============================================================

-- 1) Table des séries (une ligne = une série)
create table if not exists public.salle_sets (
  user_id    uuid    not null default auth.uid() references auth.users(id) on delete cascade,
  id         bigint  not null,
  date       date    not null,
  machine    text    not null check (char_length(machine) between 1 and 100),
  weight     numeric not null check (weight >= 0 and weight < 10000),
  reps       integer not null check (reps > 0 and reps < 10000),
  created_at timestamptz not null default now(),
  primary key (user_id, id)
);

grant select, insert, update, delete on public.salle_sets to authenticated;

-- 2) Sécurité : chaque compte ne voit et ne modifie QUE ses propres séries
alter table public.salle_sets enable row level security;

drop policy if exists "salle_select" on public.salle_sets;
create policy "salle_select" on public.salle_sets
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "salle_insert" on public.salle_sets;
create policy "salle_insert" on public.salle_sets
  for insert to authenticated with check (user_id = (select auth.uid()));

drop policy if exists "salle_update" on public.salle_sets;
create policy "salle_update" on public.salle_sets
  for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "salle_delete" on public.salle_sets;
create policy "salle_delete" on public.salle_sets
  for delete to authenticated using (user_id = (select auth.uid()));
