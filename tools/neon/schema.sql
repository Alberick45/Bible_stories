-- One row per player per chapter: their best trivia score. player_id is a random number made by the game.
create table if not exists trivia_scores (
  player_id  text        not null,
  chapter    text        not null,
  nickname   text        not null,
  score      smallint    not null check (score between 0 and 20),
  updated_at timestamptz not null default now(),
  primary key (player_id, chapter)
);

-- What testers send from the website. Read it with tools/neon/reports.mjs.
create table if not exists tester_reports (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  tester     text not null,
  chapter    text not null default '',
  kind       text not null,
  scripture  text not null default '',
  details    text not null
);
