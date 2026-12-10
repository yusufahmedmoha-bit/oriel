-- Oriel sync database (Supabase project "oriel", run in the SQL editor).
-- Sign-in is Clerk (app "Oriel"); Supabase trusts Clerk's session tokens through its Clerk third-party auth.
-- Only reading data lives here: place, bookmarks, highlights, words, settings. Never book files.
-- Every row belongs to one signed-in reader (their Clerk user ID), and only that reader can read or change it.

drop function if exists public.delete_my_account();   -- from the first, Supabase-sign-in version
drop table if exists public.reading_state;             -- empty when this ran; rebuilt for Clerk IDs

create table public.reading_state (
  user_id    text   not null default (auth.jwt() ->> 'sub') check (char_length(user_id) between 1 and 64),
  book_id    text   not null check (char_length(book_id) between 1 and 64),   -- content fingerprint, or '_settings'
  title      text            check (char_length(title) <= 200),
  data       jsonb  not null check (pg_column_size(data) <= 262144),           -- 256 KB per book is far more than notes need
  updated_at bigint not null,                                                  -- milliseconds, set by the device that made the change
  primary key (user_id, book_id)
);

alter table public.reading_state enable row level security;

create policy "own rows: read"   on public.reading_state for select to authenticated using ((select auth.jwt() ->> 'sub') = user_id);
create policy "own rows: add"    on public.reading_state for insert to authenticated with check ((select auth.jwt() ->> 'sub') = user_id);
create policy "own rows: change" on public.reading_state for update to authenticated using ((select auth.jwt() ->> 'sub') = user_id) with check ((select auth.jwt() ->> 'sub') = user_id);
create policy "own rows: remove" on public.reading_state for delete to authenticated using ((select auth.jwt() ->> 'sub') = user_id);

-- Signed-in readers only; visitors who are not signed in get nothing.
revoke all on public.reading_state from anon, authenticated;
grant select, insert, update, delete on public.reading_state to authenticated;

-- Keep any one reader to a sane number of books so the free plan cannot be filled by one account.
create or replace function public.reading_state_limit() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.reading_state where user_id = new.user_id) >= 5000 then
    raise exception 'Oriel keeps up to 5000 books per reader.';
  end if;
  return new;
end $$;
create trigger reading_state_limit before insert on public.reading_state for each row execute function public.reading_state_limit();
revoke all on function public.reading_state_limit() from public, anon, authenticated;

-- "Delete my account" lives in the app: it deletes the reader's own rows here (allowed by "own rows: remove"),
-- then asks Clerk to delete the account itself.
