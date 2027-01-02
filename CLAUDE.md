# Working rules for AI agents and contributors

The game is the Godot 4 project in `godot/`. (The first Three.js web version was removed; it is in the git history.)
Read `godot/README.md` for the architecture and `ROADMAP.md` for status and deadlines.

## Before you change anything in `godot/`
1. `git config core.hooksPath .githooks` (once per clone). The pre-commit hook blocks scripts that do not compile.
2. Run `tools/check.sh` (seconds) after every edit and `tools/check.sh --full` (minutes, plays all chapters to their endings) before pushing.
   If either fails, your change is not done; do not weaken the tests to make them pass.

## Rules that protect finished chapters
- **Static typing is required.** `tests/lint.gd` fails on any untyped `var`/`const` and any `func` without `-> Type`. Type new parameters too (`func f(a: int) -> void`); the older chapter hooks still take an untyped `ch` and are being migrated, so type any you touch. Use `: Variant` only where a value truly is one (`load`, `JSON.parse_string`) and narrow it right away. Never silence a warning with `@warning_ignore`.
- **One chapter, one file.** A chapter's behaviour lives only in `scripts/chapters/<id>.gd`. Do not edit another chapter's file, and do not add `if chapter == "x"` branches to shared scripts (`chapter.gd`, `player.gd`, `props.gd`...). Add a hook or a parameter with a default instead, so every existing caller keeps working.
- **Keep public signatures stable.** The chapter hooks (`build`, `on_beat`, `on_marker`, `map_pins`, `process`) and helpers in `kit.gd`, `props.gd`, `trees.gd`, `fauna.gd`, `models.gd`, `npc.gd` are called by many chapters. Add optional parameters at the end; never rename, reorder or remove.
- **Story data is the source of truth.** `data/story.json` is generated (`tools/export_story.mjs`, `tools/extra_chapters.mjs`) and voice files are keyed by a hash of each line's text. Editing a line's text orphans its audio: regenerate with `tools/generate_voices.mjs`.
- **Models go through `models.gd`** (`Models.spawn(...)` returns `null` if a model is missing, always keep the procedural fallback). Register new files in `assets/models/index.json` and in the credits screen (`main_menu.gd`) if their licence requires attribution.
- **No network, shell or file-system access from game code**, with three narrow exceptions: `scripts/voicepacks.gd` may download a narration pack from our GitHub release at the one address written there, only after the grown-up check, sending nothing about the player, keeping it only if its SHA-256 matches `data/voicepacks.json`, and reading it as audio data in `user://voices/` (never as game resources); `scripts/online.gd` may call our leaderboard at the one address written there, sending only a nickname, a random id and trivia scores, and `scripts/scores.gd` may keep family profiles (name, age band, picture, finished chapters, scores) in `user://`. Profile names are never sent anywhere. Otherwise only `https://` links we wrote ourselves may be opened (`main_menu.gd`). Never commit keys, tokens or `.env` files.
- **Do not delete or rewrite** `tests/`, `.githooks/` or `tools/check.sh` to get a green run.
- **Every chapter serves every age band** (0–3, 4–5, 6–8, 9–12, 13+). The story is the same; the games differ. Read `docs/AGES.md` before adding a chapter or a game: give beats their real speaker, add four trivia questions, and run `tests/games.gd`.
- **Under-13s stay off the online leaderboard** (`Ages.online_allowed()`); do not loosen this without the owner asking.
- Commit small, one concern per commit.
