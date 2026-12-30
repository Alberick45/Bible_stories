# Age-based play: plan and rules

One story for everyone; the games change with the player's age.

## Family profiles (`scripts/profiles.gd`)

After the opening, and each time the game starts, **Who is playing?** shows one round picture per person, with their name and
age group, and a dashed **+** circle ("Add new profile"). With nobody yet, only the empty circle shows.

- **Add:** choose the age, then an optional name (else "Unknown 1", "Unknown 2"...) and a picture, then Start.
- **Manage profiles:** tap a circle to rename it, change its picture or age, or delete it (asks first; scores and finished
  chapters on this computer are removed). A score already sent to the worldwide board stays there.
- **Saved per profile:** finished chapters (so Resume continues where that person left off) and best quiz scores.
- The current player's picture sits at the top right of the menu; tap it to switch.
- Pictures are the game's own animals. The layout follows the common TV pattern (for example Netflix's profile screen);
  nothing of theirs is copied.
- Profile names, ages and progress stay on the computer; the worldwide board (13+) uses a separate nickname asked for after
  a quiz, so a child's real name is never uploaded.

## Right and wrong answers (`scripts/feedback.gd`)

| | Sound | On screen |
|---|---|---|
| Right | a bright run of notes | green tick pops in, confetti, the button hops |
| Wrong | "pa-du-dump" drum | red cross shakes, the button shakes its head |

Every game and the quiz use it. A new game must call `Feedback.mark()` and `Feedback.react()`.

## The bands (`godot/scripts/ages.gd` is the source of truth)

| Band | Ages | What they can do | Games at breaks | End of chapter | Break every | Online board |
|---|---|---|---|---|---|---|
| Little Lambs | 0–3 | Point, tap, name things with a grown-up. No reading | Spot the animal (2 cards) | Spot the animal | 4 narrated lines | No |
| Sprouts | 4–5 | Recognise, count small numbers, remember a few pictures | Spot, Count | Find the pairs (3 pairs) | 5 lines | No |
| Explorers | 6–8 | Early reading and spelling | Spell the word (up to 6 letters), Missing word, Pairs (6) | 3 easy questions | 7 lines | No |
| Adventurers | 9–12 | Read verses, remember who and when | Who said it, Story order, Spell, Missing word | Scored trivia quiz | 9 lines | No |
| Teens and grown-ups | 13+ | Harder recall across books | Who said it, Which book, Missing word, Story order (4) | Scored trivia quiz | 12 lines | Yes |

## Principles

- **Same story, same Scripture** at every age. Only games and their frequency differ.
- **No timers, no lives lost in games.** A wrong answer makes a soft sound and the player tries again. Every game has Skip.
- **Spoken prompts** (the computer's own voice) for ages 0–8, so a child who cannot read can still play.
- **Youngest players:** big cards, two choices, and a grown-up alongside. Paediatric guidance discourages screens under 2
  except with an adult (and about an hour a day at most for ages 2–5); the menu says so.
- **Privacy:** under-13s neither send to nor fetch from the worldwide leaderboard and are not asked for a nickname.
  Laws such as COPPA restrict collecting children's data without parental consent. This is a cautious default, not legal advice:
  have someone qualified check before publishing to an app store.
- **Original games.** The ideas (spot, pairs, spelling, who said it) are common; we do not copy another product's name, art,
  questions or show format.

## How the games are made (nothing to write per chapter)

`godot/scripts/minigames.gd` builds every round from what the chapter already has:

| Game | Made from |
|---|---|
| Spot, Count, Pairs | Animals in the chapter's scene (`SCENE.beasts`), topped up from a common set; pictures are the game's own models |
| Spell, Missing word | A word list (`WORDS`) filtered to words that appear in the chapter's narration |
| Who said it | Narration beats with a named speaker |
| Story order | Narration beats in order |
| Which book | The chapter's reference |
| Questions, quiz | `data/trivia.json` |

**Adding a chapter:** give beats their real speaker, add four trivia questions, and put animals in the scene if the story has
them. It then works for every age. Run `godot --headless --path godot -s res://tests/games.gd`.

**Adding a game:** add a `kind` to `make()`, show it in `_show()`, teach `solve()` to play it, list it in a band in `ages.gd`,
and add it to the kind list in `tests/games.gd`.

## What we looked at (December 2026)

- Bible game sites with trivia, word scramble, who said it, complete the verse, name that book, true or false, hangman,
  crosswords and jeopardy-style boards.
- [Bible App for Kids](https://apps.apple.com/US/app/id668692393): short stories, then matching and drag-and-drop mini-games.
- [Superbook Kids Bible](https://apps.apple.com/us/app/id606378030?mt=8): trivia, word and action games with points.
- [Screen time for infants (AAP)](https://www.aap.org/en/patient-care/media-and-children/center-of-excellence-on-social-media-and-youth-mental-health/qa-portal/qa-portal-library/qa-portal-library-questions/screen-time-for-infants/)
- [Designing educational games for preschoolers (Harvard Reach Every Reader)](https://reacheveryreader.gse.harvard.edu/applying-a-developmental-lens-to-educational-game-designs-for-preschoolers)
- [COPPA FAQ (FTC)](https://ftc.gov/tips-advice/business-center/guidance/complying-coppa-frequently-asked-questions)

The band boundaries are our own judgement informed by the above; no single source defines them. We read web pages and search
results only, not gameplay videos. **The bands still need trying with real children of each age.**

## Next

1. Watch one child in each band play and adjust numbers in `ages.gd`.
2. Fewer items in "gather" tasks for ages 0–5 (needs the task text's count to follow).
3. True-or-false and drag-and-drop matching (verse to picture).
4. A grown-up lock on Manage profiles, so a small child cannot delete one or change an age.
5. Simpler on-screen story text for ages 0–5 (the KJV narration is hard for them).
