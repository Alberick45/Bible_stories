# Bible Game — Godot 4 port

## Quick start
1. Install Godot 4.4+ (`winget install GodotEngine.GodotEngine`; tested on 4.8).
2. Open Godot > **Import** > select `godot/project.godot` > press **F5** to play.
   Or from the repo root: `godot --path godot`
3. The first launch imports the FBX models (about a minute). Later launches are instant.

## Controls
| Input | Action |
|---|---|
| W A S D / arrows | Move |
| Shift | Run |
| Right-mouse drag | Orbit camera |
| Mouse wheel, or `-` / `+` buttons | Zoom |
| Space / left click / **Next** button | Advance narration (first press finishes the typing effect) |
| T / P / J / K / R (or the action bar) | Talk / Pray / Jump / Kick / Angry |
| Esc | Close popups |

Top bar (same as the website): **Timeline Hub** (jump to any chapter), zoom, **Speed** (1x / 1.5x / 2x text + voice),
**Scripture** (KJV text of the current chapter), **Skip Intro** (jump to the next interactive goal).

## Realistic voices (neural, offline)
Narration is pre-generated with the same Kokoro voices as the web version (per-character voices: narrator, God, Adam, Eve...).
```
node tools/export_story.mjs      # writes godot/data/story.json (+ voice file names)
node tools/generate_voices.mjs   # first run downloads the ~90 MB model, then writes godot/assets/voice/*.wav (skips existing)
```
Then reopen Godot once (it imports the WAVs). If a line has no recording the game falls back to the optional system voice.
**Voice auto** (left stack) advances the story when each line finishes, like an audiobook; the Speed button speeds speech up
without raising the pitch.

## Weather and time
Left stack: **Weather** (Auto / clear / cloudy / rain / storm / mist) and **Time** (Auto / morning / noon / evening / night).
Auto runs a full day every 10 minutes with dawn and dusk colour, a moving sun and moon, and weather that changes by chapter
(rain makes the ground and grass wet, storms add lightning and thunder). The story also drives it: Eden turns to evening for
"the cool of the day", Cain's anger brings cloud and rain, Noah's flood is a storm that clears at the rainbow.
Abram and Bethel stay night.

## World life
- **10 tree species**, far bigger than before: oak, apple (red fruit), fig (purple), pomegranate, olive (black/green olives), date palm (golden dates), cedar, cypress, acacia and weeping willow. Each chapter grows its own mix.
- **18 animal species** (about 40 animals in Eden): lion, lamb, ox, stag, horse, zebra, giraffe, elephant, camel, goat, hare, fox, bear, wolf, ostrich, plus dove, eagle and raven overhead.
- **Naming quests accept any animal**: click any creature (or walk up to it) and it counts; small gold diamonds mark the ones still unnamed. A compass arrow at the top of the screen points to the nearest goal.
- **Eden**: Adam falls into a deep sleep at night, a rib of light lifts from his side, and Eve is formed. Adam wakes at dawn and Eve follows you from then on (and into Cain and Abel).

## Water, breath and lives
Wade in shallows, swim in deep water (Shift to swim faster, hold **C** or **Ctrl** to dive). The water tints and fogs when your head is under, and a **breath bar** appears.
Treading water in the deep tires you out and you start to sink. When your breath runs out you drown, lose a heart (you have 3) and wake on the last shore you stood on. Lose all three and they are restored with a "swept away" message.

## Between chapters
Each chapter opens on a title card with a narrated bridge line (Space/click skips), fades in, and the camera glides down
to the player. Chapters end with a fade. Edit the bridge text in `tools/export_story.mjs` (`interludes`).

## What you will see
- **Creation** starts in total darkness over the waters, with no human until Day Six, when Adam is formed from the dust in a pillar of light. Fish leap in the lakes and doves wheel overhead from Day Five.
- (Day-by-day detail:) Day One brings light, Day Two the sky, Day Three the land rises
  with grass, flowers and trees growing, Day Four sun/moon/stars, Day Five birds, Day Six the animals. Day labels fade in.
- **Quests**: find/name 5 creatures (walk close or click them; beacon above each, gold name tag and chime), or walk into the
  glowing beam of an altar / tree / ladder / ruins.
- **Graphics**: procedural sky (clouds, stars, moon), rolling terrain with a custom ground shader, 50k+ wind-swaying grass blades,
  flowers, layered trees, animated water, shadows (4-split), SSAO, glow, ACES tonemapping, fog. Night chapters (Abram, Bethel) are moonlit.

## Bible trivia
Five questions per chapter in `data/trivia.json`, offered when a chapter ends and listed under **Bible Trivia** on the main menu.
`scripts/quiz.gd` draws it; `scripts/scores.gd` keeps each player's best scores on this computer (`user://trivia.cfg`). 
`scripts/online.gd` shares them with the worldwide leaderboard once a player picks a nickname: a Neon Function
(`server/leaderboard.ts`, table in `tools/neon/schema.sql`), deployed with `neon deploy --env .env.local`.

## People
The people in `assets/characters_real/` are built from MakeHuman (CC0) assets by `tools/make_characters.py` (usage at the top of the file). Code names a person `res://assets/characters/<name>.fbx` and `Rig.resolve` loads the built model of that name.

## How it is built
- `data/story.json`: narration, quests and KJV text, generated from the web version with `node tools/export_story.mjs` (repo root).
- `scripts/game_state.gd` (autoload): story data, chapter order, progress.
- `scripts/chapter.gd`: runs any chapter: themed world (see `THEMES`), player, HUD, goals, quests, next chapter.
- `scripts/chapters/<id>.gd`: optional per-chapter script (`build(ch)` / `on_beat(ch, i, beat)`); `creation.gd` is the day-by-day sequencer.
- `scripts/terrain.gd`, `fauna.gd` + `animal.gd` (procedural lion/lamb/ox/stag/dove), `sfx.gd` (generated chime + wind), `player.gd`, `hud.gd`.
- `shaders/`: `sky`, `ground`, `grass`, `water` (all procedural, no textures).

## Map
A minimap sits under the left stack; press **M** (or the *Map* button) for the full map. Up is the way you first faced.
Pins: gold diamond = goal, square = place (altar, Ark, tower, camp, gate), pale dot = an animal still to name, blue dot = a person.

## Chapter set pieces
You play each chapter's hero: Cain, Noah, Abram, Abraham and Jacob get their own models (see PLAYER_ROLE in scripts/chapter.gd);
clothing is recoloured with Rig.dress so one modern model can look period.
Each chapter has a staging script in `scripts/chapters/`, using shared builders in `scripts/props.gd` and characters from `npc.gd`:
- **Cain & Abel** (east of Eden, dry land - not the garden): Cain's wheat field, Abel's fenced pasture, a stone altar, and Eden's gate
  with a flaming sword. **You play Cain**, a young man in a linen tunic (not Adam); Abel is the shepherd in a straw hat. You carry a basket of the fruit of the ground\n  to the altar, the flame honours Abel's lamb, your offering greys, and the murder is staged with rain, Abel's blood spreading on the ground,\n  the wheat withering under the curse, and the mark glowing over you. You are then taken to the land of Nod, where people multiply (families,\n  huts), turn violent, and a lone figure (Noah) is lit from above.
- **Noah**: you play Noah. The pre-flood earth is dotted with villages that the water then covers (the map floods and drains with it).
  Animal pairs walk up the Ark's ramp as you find them, the flood lifts the Ark, and it comes to rest on a ledge of snow-capped
  **Mount Ararat** (a real mountain, visible from the start). A large white dove circles, flies out, and returns with an olive leaf.
  You come down to the plain, the animals walk out, Noah builds an altar and a rainbow appears.
- **Babel**: a stepped brick tower inside a mud-brick town, with a solid ramp you can walk up. Builders suddenly speak unknown tongues
  (speech bubbles) and scatter; the tower's top tiers then collapse into **ruins** (rubble you can climb over and explore).
- **Abram** (night): you play Abram, a wealthy chief: nine tents round four fires and a great chief tent, servants at work, a fenced corral of
  sheep, goats, cattle and camels, Lot's own camp, an altar, and stars that multiply at the promise. About a dozen Canaanite
  villages (Sichem, Hebron, Sodom, Gomorrah...) fill the map, so the earth visibly teems with people. Moriah and Bethel are populated too.
- **Hagar & Ishmael** (Gen 16, 21): you play Hagar. You flee Abram's camp to the fountain on the way to Shur and meet the angel; years later you are
  sent into the wilderness of Beersheba with bread and a bottle, the water runs out, and God opens your eyes to a well (Ishmael grows to be an archer).
- **Sodom & Gomorrah** (Gen 18-19): you play Lot. Abraham pleads from the hill, two angels come to the city gate, the mob surrounds your house and is struck blind,
  you flee at dawn with your wife and daughters while fire and brimstone fall on the burning city, and your wife looks back and becomes a **pillar of salt**.
- **Moriah** (Gen 22): you play Abraham; Isaac carries the wood and you carry the fire up the mountain, Isaac is bound on the altar, the angel calls, the ram is provided.
- **A Wife for Isaac** (Gen 24): you play Abraham's eldest servant with ten camels; at the well of Nahor Rebekah draws water for all of them, Laban welcomes you,
  and you bring her home across the land to Isaac in the field at eventide.
- **Jacob & Esau** (Gen 25, 27): you play Jacob; stir the red pottage for hungry Esau (the birthright), then, in goatskins, carry savoury meat to blind Isaac for the blessing.
- **Bethel** (Gen 28): see below.
- **Jacob, Laban, Leah & Rachel** (Gen 29-30): roll the stone from the well for Rachel, serve seven years, the wedding night with Leah, seven more for Rachel,
  children are born and the flocks multiply.
- **The Return & Peniel** (Gen 31-33): you play old Jacob; angels at Mahanaim, the ford of the Jabbok by night, the wrestling until dawn (Israel), and the meeting with Esau and his four hundred.
- **Joseph's Dream** (Gen 37): you play Joseph in the coat of many colours; the sheaves bow, the sun, moon and eleven stars bow, you are stripped of your coat at Dothan, cast into a pit and sold to the Ishmeelites.
  The game now runs from Creation to Genesis 37.
- **Bethel** (night, Gen 28): Jacob sleeps on a stone, a glowing ladder with angels, the Lord above it, and the stone raised as a pillar.

Text note: the source scripture prints "GOD" and "LORD" in capitals; the export normalises these to "God" and "Lord" so they read
(and are spoken) naturally. Re-run `node tools/export_story.mjs` then `node tools/generate_voices.mjs` after changing story text.
The Genesis 16-37 chapters are authored in `tools/extra_chapters.mjs` (KJV text, goals, interludes, voices) and merged by the exporter; their scenes are
in `scripts/chapters/<id>.gd`, built from the shared pieces in `scripts/kit.gd` (wells, camps, sheaves, pit, pillar of salt, falling fire, crowds).

## Status / next
All 8 Genesis chapters play end to end with their set pieces. Not yet ported: touch joystick, book-cover intro,
storm/rain audio. Settlement growth is done by `scripts/world.gd` (`World.villages`).

## 3D models
Real models (all CC0: Kenney Nature Kit and Fantasy Town Kit, Quaternius Stylized Nature, Medieval Village, animals, books) live in
ssets/models/; ssets/models/index.json maps a model's short name to its file. scripts/models.gd loads them by name
(Models.spawn(parent, "tree_oak", pos, height)) and re-tones the kits' pastel palettes. Trees (oak, cedar, cypress, acacia, willow, palm),
tents, campfire stones, houses, the cow/deer/horse/fox/wolf and the intro Bible use them; anything missing falls back to the old
hand-built version. The opening, menu, cursors and touch joystick are in scripts/intro.gd, main_menu.gd, cursors.gd, 	ouch_controls.gd.

## Terrain3D (optional, experimental)
`scripts/terrain3d_bridge.gd` can draw the ground with the Terrain3D addon instead of the built-in mesh. Heights are baked from `Terrain.height()`,
so nothing placed on the ground moves, and the existing collider is kept. Off by default; enable with `game/use_terrain3d=true` under `[game]` in `project.godot`.
Known issue (2026-12-14): on the Intel UHD GPU used for development Terrain3D crashes Godot 4.8 in Forward+ (its own demo scenes too), but works in Compatibility.
Not usable for the web build.

## Sharing a build with friends
Windows: install export templates once (editor: Project > Export > Manage Export Templates), then run `powershell -File tools/export_windows.ps1`.
It writes `build/BibleGame-windows.zip` (preset in `export_presets.cfg`).