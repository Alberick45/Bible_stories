-- One row per player per chapter: their best trivia score. player_id is a random number made by the game.
create table if not exists trivia_scores (
  player_id  text        not null,
  chapter    text        not null,
  nickname   text        not null,
  score      smallint    not null check (score between 0 and 20),
  updated_at timestamptz not null default now(),
  primary key (player_id, chapter)
);
