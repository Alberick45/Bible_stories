# Roadmap: Gap Audit, Beat Lists, Ship-Ready Checklist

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

Each Exodus chapter populates `src/scenes/data/exodus.js` (currently empty) and registers a loader in `SCENE_LOADERS` in `src/main.js`.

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
| Gen 29–50 and Exodus chapters | Awaiting beat-list approval |
| Before/after performance measurements | Open: needs a browser run |
