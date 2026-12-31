# What has been built (to 31 December 2026)

## Story
222 chapters, Genesis to Revelation, each with King James narration, tasks to do and a trivia quiz. Books are written in
`tools/books/`; `tools/export_story.mjs` turns them into the game's data and chapter scripts. All 66 books appear, most with
several stories; short letters and prophets have one.

## Playing
- Family profiles with an age group (0–3 to 13+) that decides which mini-games appear and how often (`docs/AGES.md`).
- Action moments the player performs: sling, bow, strike, push, wrestle, roll, haul, raise, smite, build, hammer, draw, lower,
  dip, basket.
- Trivia between chapters and from the menu, with sounds for right and wrong, and a world leaderboard (13 and over).
- Five graphics levels, weather, day and night, a Bible calendar, map, minimap, touch controls.
- English, French, Spanish, Portuguese and Asante Twi (`docs/LANGUAGES.md`).

## World
- People built from MakeHuman, rigged animals, angels, crowds.
- Homes with flat roofs, walled towns and cities, gatehouses, Solomon's temple with its pillars, altar and sea, kings'
  palaces, Egypt's buildings, mountains you can climb, pits, ships, the ark, the tabernacle.
- The garden of Eden and heaven are planted as gardens (`scripts/paradise.gd`): blossom and fruit trees, flowering bushes
  and meadows; in heaven, trees of life all over the land, kept clear of the street, buildings and paths.
- The throne of Revelation, the holy city with its gates and foundations, the street of gold, the river and trees of life.
- Camel, hare and birds built in code (`scripts/creatures.gd`).

## Online
Leaderboard on a Neon Function (nickname, random id, scores; nothing else). Team site in `site/`.

## Still to do
- **Translation review** by native speakers; Twi headings and buttons; goals, trivia and title cards in every language;
  voices for other languages.
- **Play it by hand.** The automated test plays every chapter to its end, but it cannot judge whether a scene looks right,
  and many scenes have not been looked at.
- Phone testing (speed, touch) and a lighter build: the Windows download is large, mostly voices.
- Release checklist in `THIRD_PARTY_NOTICES.md` (Mixamo files in the repository, licence files, privacy notice, project
  licence, the game's name).
- Older technical tasks in `ROADMAP.md`: typed chapter hooks, a few model swaps.
