# Exodus: chapter plan

Status (2026-12-12): **story, scripture and goals are done for all nine chapters and play through the headless smoke test with the generic engine. The bespoke 3D scenes are not built yet** (see "Scene work" below).

## Sources and how the text is made
- All text is verbatim KJV, extracted from `KJV-Bible.pdf` by `tools/extract_kjv_exodus.mjs` into `tools/data/kjv_exodus.json` (all 1,213 verses, checked for gaps).
- `tools/exodus_chapters.mjs` picks verses per beat with `N("3:1-2")` (skipped verses are joined with ` ... `) and defines goals with `G(instruction, target, count)`.
- `tools/export_story.mjs` imports it, so `node tools/export_story.mjs` regenerates `godot/data/story.json` (30 chapters, 9 of them Exodus). Genesis chapters are byte-identical, so no existing voice is orphaned.
- Voices: `node tools/generate_voices.mjs` (new voices for Moses, Aaron, Miriam and the people were added).

## Chapters
| id | Passage | You play | Goals (interactive beats) |
|---|---|---|---|
| `bondage` | Ex 1-2 | Moses (baby, then prince) | hide the ark in the flags; flee to Midian and rest at the well |
| `bush` | Ex 3-4 | Moses the shepherd | climb Horeb to the burning bush; meet Aaron |
| `plagues` | Ex 5-10 | Moses | gather stubble for bricks; river turned to blood; call down hail, locusts, darkness |
| `passover` | Ex 11-13 | an Israelite | mark three doorposts; follow the pillar of cloud and fire |
| `redsea` | Ex 14-15 | Moses | raise the rod; cross between the walls of water |
| `wilderness` | Ex 15-17 | Moses | gather manna; strike the rock; hold up the rod on the hill (Amalek) |
| `sinai` | Ex 19-20, 24 | Moses | climb Sinai; receive the tables (the Ten Commandments in full) |
| `calf` | Ex 32-34 | Moses | destroy the golden calf; hew new tables and climb again |
| `tabernacle` | Ex 25-40 | Bezaleel / the builders | bring offerings; assemble ark, table, lampstand, altar; the glory fills the tent |

Not covered (law codes and repeated instruction text): Ex 21-23 (judgments), 26-30 (detailed furnishings and priests), 35-39 (construction repeats 25-31). They are summarised through the `tabernacle` chapter and can be added as optional reading panels later.

## Scene work (phase 2): all 9 chapter scenes are built (godot/scripts/chapters/<id>.gd, shared props in scripts/exodus.gd). They have been smoke-tested and screenshotted, not hand-played; expect polish passes.

## Original scene plan
Each chapter needs `godot/scripts/chapters/<id>.gd` plus table entries (`PLAYER_ROLE`, `TREE_MIX`, `FAUNA_MIX`, `EXTRA_THEMES`, `START_HOUR`) in `chapter.gd`. Egypt pieces already exist in `scripts/egypt.gd`.

1. (DONE, scene built in `bondage.gd`) `bondage`: Nile with reeds, brick pits and taskmasters (reuse the `Egypt` mudhouses and a new brick yard), the ark basket on the river, Pharaoh's daughter and maidens, a Midian well with seven daughters and a flock.
2. `bush`: mountain terrain, a bush with a flame that does not burn it (fire + light, no damage), a rod that becomes a serpent, hand turning white.
3. `plagues`: red Nile, frogs, hail, locust swarm (particles), darkness (sky/fog), Pharaoh on the palace throne.
4. `passover`: Goshen houses with lamb and blood on the doorposts, midnight sky, a "destroyer" light passing over, the people leaving in a column behind a cloud/fire pillar.
5. `redsea`: sea parting with two water walls, Egyptian chariots (Models.spawn), closing waters, Miriam with a timbrel.
6. `wilderness`: desert with manna flakes, Horeb rock with water, Amalek battle on a hill with Aaron and Hur holding up Moses' arms.
7. `sinai`: a mountain with cloud, lightning and a trumpet sound, a boundary around the base, the tablets.
8. `calf`: camp revelry, a gold calf, broken tablets, the tent of meeting outside the camp, the cleft of the rock.
9. `tabernacle`: tabernacle court with furnishings (acacia wood, gold overlay), cloud over the tent.

Rules in `CLAUDE.md` apply: one chapter per file, typed GDScript, no `if chapter ==` in shared scripts, keep the helper signatures stable, and run `tools/check.sh` then `tools/check.sh --full`.

## Deadlines
Genesis is due 2026-12-31. Exodus phase 2 scenes: target 2027-02-28 (one chapter about every week). Voices for Exodus lines still need generating after the final text is frozen.
