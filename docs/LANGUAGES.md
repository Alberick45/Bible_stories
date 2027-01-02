# Languages

English, French, Spanish, Portuguese and Asante Twi. The game asks on its first start (`scripts/language_screen.gd`), each
language named in its own words and no flags, and the main menu's **Language** button changes it at any time. The choice is
kept with the other settings in `user://`. All languages share one leaderboard: scores belong to chapters, not to wording.

## What is translated

| Part | French, Spanish, Portuguese | Asante Twi |
|---|---|---|
| Scripture: narration and the Scripture panel | published Bible | published Bible |
| Chapter references and book names | from that Bible | from that Bible |
| Chapter headings ("The Fiery Furnace") | ours, `tools/data/titles.txt` | **English** |
| Main menu, profiles, in-game buttons | ours, `godot/data/lang/ui.json` | **English** |
| Goals, trivia, title-card lines, age groups, action hints, credits | **English** | **English** |
| Recorded voices | English only. In other languages the recordings stay silent and the optional system voice reads, if the computer has one (there is usually none for Twi). | |

Our own translations (headings and buttons) were not written by a native speaker. **Have one check them before release.**
Twi headings and buttons wait for a Twi speaker.

## The Bibles

| Code | Translation | Licence | From |
|---|---|---|---|
| fr | Louis Segond 1910 | public domain | ebible.org `fraLSG` |
| es | Reina-Valera 1909 | public domain | ebible.org `spaRV1909` |
| pt | Bíblia Portuguesa Mundial | public domain | ebible.org `porbrbsl` |
| tw | Biblica® Wɔnhia ɛho kwamma nwoma Asante Twi Nkwa Asɛm™, © 1996, 2020 Biblica, Inc. | **CC BY-SA 4.0** | ebible.org `twiasante` |

The Twi text must stay unaltered and credited (the Credits screen does this), and `godot/data/lang/tw.json` is shared under
the same licence.

Each English line is matched to its King James verses and the same verses are copied from the other Bible, allowing for
different numbering (psalm titles, moved chapter breaks). A line that quotes only part of a verse shows the whole verse.
A few lines that are not scripture stay in English.

## Rebuilding after the story changes

Download the `_vpl.zip` and `_usfm.zip` files of the four Bibles into a folder outside the project, then:

```
py -I tools/build_languages.py <folder>     # godot/data/lang/fr.json es.json pt.json tw.json
py -I tools/build_titles.py <folder>        # godot/data/lang/titles.json
```

A new chapter needs one line in `tools/data/titles.txt`.

## Adding a language

Add its code and own name to `CODES`/`NAMES` in `scripts/lang.gd`, its Bible to both build scripts, and a column to
`titles.txt` and `ui.json`. Check that the licence allows redistribution, and that the font shows every letter.

## Downloadable voices (French, Spanish, Brazilian Portuguese)

The game ships with English narration only. On the language screen a grown-up can download another voice, which then plays
offline (`godot/scripts/voicepacks.gd`). Packs are made with `tools/voice_packs.py` (Kokoro-82M: one French voice, a
woman and a man for Spanish and Portuguese) and attached to the GitHub release `voices-v1`. `godot/data/voicepacks.json`
holds each pack’s size and SHA-256; a language with no entry shows no download button. Chapter introductions are not
translated yet, so they stay in English.
