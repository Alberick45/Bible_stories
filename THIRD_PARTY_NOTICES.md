# Third-party notices and release checklist

Audit date: 2026-12-12. This is a engineering review of what is in the repository, **not legal advice**. Before a public release, have someone qualified confirm the items marked "Action".

## 1. What is in the game

| Content | Source | Licence | Attribution needed? | Status |
|---|---|---|---|---|
| Scripture text | King James Version | Public domain in the United States. In the United Kingdom the KJV is under a perpetual Crown letters patent (right to print is held by the Crown's patentee). | No (we credit it anyway) | OK for a US/worldwide download. **Action:** if you target the UK, ask the Crown patentee or note the restriction. Do not mix in NIV/ESV/NKJV/NLT or other modern versions, they are copyrighted. |
| Story beats, goals and interludes | Written for this project | Ours | No | OK. Beats quote the KJV verbatim. |
| Kenney Nature Kit, Fantasy Town Kit | kenney.nl | CC0 | No (credited) | OK. Licence files kept in the asset folders. |
| Quaternius: Stylized Nature MegaKit, Medieval Village MegaKit (Standard/free versions), Animated Animals, Book, Open Book, Universal Base Characters, crops, food, items | quaternius.com | CC0 | No (credited) | OK. **Action:** keep each pack's original licence file in its folder (only some currently have one). Make sure no PRO/paid file was copied in by mistake: the free packs say "Standard" in their licence. |
| Animals by molochdadev (animals2: lion, zebra, sheep, goat, giraffe, serpent...) | Poly Pizza | **CC BY 3.0** | **Yes** | Credited in the in-game Credits. **Action:** add the licence link (creativecommons.org/licenses/by/3.0/) and a "modified" note (done in the credits text), and confirm on each Poly Pizza page that the author is really molochdadev and the licence is CC-BY, not a different author or a non-commercial licence. Poly Pizza hosts models by many authors. |
| Characters and animations (adam, eve, elder, builder, youth, cain, abel, isaac, nimrod; walk, run, pray...) | Mixamo (Adobe) | Adobe Mixamo terms: free to use in personal, commercial and non-profit projects such as games. **You may not redistribute the Mixamo files themselves as a standalone asset pack.** | No, but credited | **Risk, Action:** the raw `.fbx` files are in the git repository. If the GitHub repository is public, that is redistribution of the raw files. Make the repository private, or keep these files out of the public repository (build the game privately and publish only the compiled game). Check you are signed in with an Adobe ID that has accepted the terms. |
| Narration audio | Kokoro-82M text-to-speech, generated locally by `tools/generate_voices.mjs` | Apache 2.0 | Credit (done) | OK. Voices are synthetic. Do not describe them as a real person. |
| Game engine | Godot 4 | MIT | The MIT notice must ship with the game | **Action:** add Godot's licence text to the Credits screen or a bundled `LICENSES.txt` (Godot exposes it as `Engine.get_license_text()` and `Engine.get_license_info()`). |
| Cursors, sounds, icons, sky, water, Egypt buildings | Drawn or synthesised in code | Ours | No | OK. |
| Legacy web game (`legacy/`) | Three.js (MIT), GSAP (GreenSock standard licence), Kokoro-js (Apache 2.0), Piper TTS web (voice models have their own licences) | Mixed | MIT/Apache notices if redistributed | The public site no longer serves this game. **Action:** if the old web game is ever published again, check each Piper voice model's licence (some are non-commercial). |

## 2. Other things to check before release
1. **Project licence.** There is no `LICENSE` file for our own code and story. Choose one (or "all rights reserved") so contributors know where they stand.
2. **Trademark.** Search for existing apps or games named "The Bible Game" before you commit to the name and store listings.
3. **App store rules.** Religious content is allowed everywhere; none of the stores need special permission. Age ratings must be answered honestly (the game has Cain and Abel, the Flood, Sodom, the death of the firstborn, the plagues: mild fantasy violence).
4. **Contributors.** Anyone who adds text, art or code should confirm it is their own work or under a licence in this table. The site's request form asks for KJV or own wording only.
5. **Privacy.** The game has no network code, accounts or analytics (rule in `CLAUDE.md`), so no privacy policy is needed unless that changes. The team site stores nothing: requests go to GitHub issues, which fall under GitHub's own terms.
6. **Repository size.** The git history is about 1 GB of assets. GitHub warns above 1 GB and blocks single files over 100 MB; consider Git LFS or release-only asset downloads.

## 3. How to keep this true
- Any new model, sound, font or image: add a row here and to the in-game Credits **before** merging.
- Register new models in `assets/models/index.json` and keep the pack's licence file next to it.

## Extra character models (downloaded, not in git)

`tools/fetch_characters.mjs` downloads five women (kate, louise, jody, suzie, martha) from the project's own Hugging Face repo (alby365/bible-game-assets) into `godot/assets/characters_online/`, which is git-ignored. The repo is tagged "openrail", but these look like Mixamo-style characters (their meshes are named Ch21, Ch07 ...), so Mixamo's terms may also apply: confirm where each came from before shipping. The game falls back to the built-in woman when they are not installed.
