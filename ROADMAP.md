# Roadmap: Gap Audit, Beat Lists, Ship-Ready Checklist

> **Now (2026-12-31): Genesis to Revelation is playable (222 chapters) in five languages.** What is built and what is left is
> in `docs/PROGRESS.md`. Everything below is the earlier plan, kept for reference.

> The sections about the web build (`legacy/`) are history: that build has been removed and the Godot game has passed this plan.

> **Target: Genesis (1–50) complete in the Godot build by 2026-12-31.** Last updated 2026-12-11. The Godot port (`godot/`) is now the main build; sections 1–4 below are the original web-build audit and are kept for reference.

## 0. Godot port: status (2026-12-11)

**Built and passing the full playthrough (21 chapters):** creation, eden (now with the serpent, hiding from God, expulsion with cherubim), cainabel, noah, babel, abram, hagar, sodom, moriah, rebekah, esau, bethel, laban, peniel, joseph (Gen 37), **potiphar (39), cupbearer (40), pharaoh (41), famine (42), cup (43-44), israel (45-50, the end of Genesis)** — added 2026-12-12 with a shared Egypt kit (`scripts/egypt.gd`: palace, prison, pyramids, granaries).

**Done since the last update**
- Intro (opening Bible with John 1:1) and a new game-style main menu, custom cursors, credits screen, touch joystick for phones.
- Rebekah and Rachel now wait at their wells; Peniel wrestlers face each other; Eden's Tree of Knowledge no longer disappears; Adam and Eve hide from God and are driven out.
- Real models: Kenney (trees, tents, houses), Quaternius (rigged animals, books), molochdadev animals (CC-BY, credited in-game); animals are solid.
- Safety net: `tests/lint.gd` (compile, typing rules, data checks), `tests/smoke.gd` (plays every chapter to its end), `tools/check.sh`, a pre-commit hook and `CLAUDE.md` rules for AI contributors.

### Deadlines and tasks (all due before 2026-12-31)

| Due | Task | Status |
|---|---|---|
| 12-13 | Remaining model swaps: altars, wells, fences, carts (Kenney), crops for Joseph/Cain | Open |
| 12-13 | Migrate untyped `ch` parameters in chapter hooks to a `Chapter` type (278 functions have an untyped parameter) | Open |
| 12-14 | Verify on a phone: touch joystick, performance (Sodom fire, many model trees) | Open |
| 12-15 | **Gen 13–14**: Lot separates, Melchizedek | Open |
| 12-17 | **Gen 17–18**: covenant of circumcision, three visitors | Open |
| 12-18 | **Gen 23**: Sarah's death, cave of Machpelah (Gen 5 and 10 bridges as short narration cards) | Open |
| 12-20 | **Gen 34–35**: Dinah, Bethel again, Rachel's death | Open |
| 12-22 | **Gen 38**: Judah and Tamar | Open |
| 12-24 | **Gen 39–41**: Potiphar, prison, Pharaoh's dreams | **Built 12-12** (needs a playtest pass) |
| 12-26 | **Gen 42–45**: famine, silver cup, "I am Joseph" | **Built 12-12** (needs a playtest pass) |
| 12-28 | **Gen 46–50**: Israel in Egypt, blessings, deaths of Jacob and Joseph | **Built 12-12** (needs a playtest pass) |
| 12-29 | Voice generation for all new chapters (`tools/generate_voices.mjs`) | Open |
| 12-30 | Full `tools/check.sh --full` pass, balance and bug sweep, update README | Open |
| 12-31 | Windows build + share with friends (needs the ~1 GB Godot export-template download) | Open |

**Risk:** nine chapters in twenty days is about one every two days; if time runs short, Gen 13–14, 23 and 34–35 become short narrated scenes and the full interactive treatment goes to Joseph's chapters.

---
Planning only. No new scenes are written until these beat lists are approved (per `Documentation.md`).

## 1. Genesis 1–28 gap audit

| Chapters | Status | Covered by |
|---|---|---|
| Gen 1:1–2:7 | Built | `creation` |
| Gen 2:8–3:24 | Built | `eden` |
| Gen 4 | Built | `cainabel` |
| Gen 5 (Adam→Noah genealogy, Enoch) | **Gap** | Suggest a short narrative bridge: Enoch "walked with God", Methuselah |
| Gen 6–9 | Built | `noah` |
| Gen 10 (Table of Nations) | **Gap** | Bridge into Babel: map of nations spreading |
| Gen 11:1–9 | Built | `babel` |
| Gen 11:10–32 (Shem→Terah) | **Gap** | Folded into start of `abram` |
| Gen 12, 15 | Built | `abram` |
| Gen 13–14 (Lot separates, Melchizedek) | **Gap** | New chapter, small |
| Gen 16–18 (Hagar, covenant of circumcision, three visitors) | **Gap** | New chapter |
| Gen 19 (Sodom) | **Gap** | New chapter, large |
| Gen 20–21 (Isaac born, Hagar sent away) | **Gap** | New chapter |
| Gen 22 | Built | `moriah` |
| Gen 23–24 (Sarah's death, Rebekah at the well) | **Gap** | New chapter |
| Gen 25–27 (Esau/Jacob birthright, stolen blessing) | **Gap** | New chapter, needed before `bethel` makes sense |
| Gen 28 | Built | `bethel` |

Priority gaps: Gen 25–27 (explains why Jacob is at Bethel), Gen 18–19, Gen 24.

## 2. Beat lists: Genesis 29–50 (proposed chapters)

1. **Jacob & Rachel (29–30)**: well at Haran, seven years for Rachel, Leah substituted, sons born. *Interactive: water the flocks.*
2. **Jacob Returns (31–33)**: Laban's pursuit, wrestling at Peniel, reconciliation with Esau. *Interactive: wrestle (timed input).*
3. **Dinah & Bethel Again (34–35)**: brief narrative, Rachel's death, Israel named.
4. **Joseph's Dreams & the Pit (37)**: coat, dreams, pit, sale to Midianites. *Interactive: dream sequence in the field.*
5. **Joseph in Egypt (39–41)**: Potiphar, prison, Pharaoh's dreams, elevation. *Interactive: interpret dreams.*
6. **The Famine & Brothers (42–45)**: grain journeys, silver cup, "I am Joseph".
7. **Israel in Egypt (46–50)**: move to Goshen, blessings, Jacob's and Joseph's deaths.

## 3. Beat lists: Exodus 1–40 (proposed chapters)

1. **Bondage & Moses' Birth (1–2)**: midwives, basket on the Nile, flight to Midian.
2. **The Burning Bush (3–4)**: Horeb, the Name, signs. *Interactive: approach the bush.*
3. **Plagues (5–10)**: Pharaoh refused, plagues in succession. *Interactive: choose a plague to witness.*
4. **Passover & Exodus (11–13)**: lamb, doorposts, midnight, departure.
5. **Red Sea (14–15)**: pursuit, parting, song of Moses.
6. **Wilderness (16–17)**: manna, water from the rock, Amalek.
7. **Sinai (19–20, 24)**: the mountain, Ten Commandments.
8. **Golden Calf (32–34)**: Aaron, broken tablets, renewal.
9. **Tabernacle (25–31, 35–40)**: pattern, construction, glory fills the tent. *Interactive: assemble the furnishings.*

Each Exodus chapter populates `legacy/src/scenes/data/exodus.js` (currently empty) and registers a loader in `SCENE_LOADERS` in `legacy/src/main.js`.

## 4. Ship-Ready checklist

| Item | Status |
|---|---|
| Lazy-load chapter scenes | Done (`17f7405`) |
| Split vendor chunks (three, gsap) | Done: entry 816 kB → 122 kB |
| `TTSWorker` bundle (2.6 MB) | Open: load only when TTS first needed |
| Real loading progress (not fixed timeout) | Open |
| Adaptive quality (pixel ratio, shadows, grass density by device) | Open |
| Collision + quest placement on Creation, Eden, Noah | Done |
| Collision on Cain/Abel, Babel, Abram, Moriah, Bethel | Done (Abram: tent/fire/altar/palms; Bethel: rocks/pillar; Moriah: altar; Cain/Babel pre-existing) |
| Tree of Knowledge visual upgrade | Open |
| Angels (ladder + Moriah) | Done |
| Gather quests at Bethel and Moriah | Done |
| Cain & Abel offering quest (gather fruit baskets before the altar) | Done |
| Bethel and Babel polish pass | Open |
| Gen 5/10/13–21/23–27 gap chapters | Awaiting approval |
| Exodus 1–40: story, KJV text and goals for 9 chapters | **Done 2026-12-12** (see `EXODUS.md`) |
| Exodus 3D scenes (9 chapter scripts) | Open, target 2027-02-28 |
| Before/after performance measurements | Open: needs a browser run |


## Releasing chapters and the team site
- **What players can open** is `godot/data/release.json`. A chapter in `released` is playable; anything else in the story shows as *Coming soon*. After the last released chapter the game shows a *More chapters coming soon* message. To ship Exodus chapters, finish their scenes, then add their ids to `released`.
- **Team site** (`site/`, deployed by `.github/workflows/pages.yml` to GitHub Pages): live chapter viewer generated from the game data (`node tools/build_site.mjs`), a download section (`site/data/downloads.json`) and a request form that opens a pre-filled GitHub issue (`.github/ISSUE_TEMPLATE/chapter-request.yml`). One-time setup: GitHub repo Settings > Pages > Source: GitHub Actions.
- **Copyright checklist:** `THIRD_PARTY_NOTICES.md`. Open actions before release: private repo or remove raw Mixamo files, confirm Poly Pizza author/licences, add Godot licence text, choose a project licence.


## Exodus scenes (2026-12-12)
All 9 Exodus chapter scenes are built (bondage, bush, plagues, passover, redsea, wilderness, sinai, calf, tabernacle). Still open: hand-play and polish each, generate voices (node tools/generate_voices.mjs), then add the ids to godot/data/release.json.

## Calendar (2026-12-12)
Bible calendar in data/calendar.json + scripts/biblecal.gd: Abib-first lunar months, dates per chapter, Scripture-dated marks (Flood, Passover, tabernacle), day counter and moon phase on the HUD, season-based weather, rest between tasks (next morning), Next day button, Calendar page [L], day length 5/10/20 min. Years are Ussher approximations.
