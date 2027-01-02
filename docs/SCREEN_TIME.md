# Healthy play: time limits, breaks and missions

## What the guidance says
- WHO, under 5s: no screen time under 1; at most 1 hour a day for ages 2 to 4, less is better.
- AAP policy "Digital Ecosystems, Children, and Adolescents" (February 2026): under 1 hour a day for toddlers and
  preschoolers, 1 to 2 hours or more of entertainment for school age and teens, as starting points that vary by family.
  Keep the hour before bed and the bedroom free of screens.
- AAP also advises no screens under 18 months apart from video calls.
- UK Age Appropriate Design Code (ICO): nudges towards breaks and saving progress are encouraged; do not push children to stay.
- The 20-20-20 eye habit (look 20 feet away for 20 seconds every 20 minutes) is widely quoted; not checked against a primary source here.

Sources:
- https://publications.aap.org/pediatrics/article/157/2/e2025075320/206129/Digital-Ecosystems-Children-and-Adolescents-Policy
- https://www.healthychildren.org/English/family-life/Media/Pages/helping-kids-thrive-in-a-digital-world-AAP-policy-explained.aspx
- https://ico.org.uk/for-organisations/advice-and-services/audits/data-protection-audit-framework/toolkits/age-appropriate-design/nudge-techniques/
- https://www.screenworth.co/blog/screen-time-recommendations-by-age (summary of the WHO figures)

## Our defaults (minutes). They are stricter than the guidance because this is one game among a child's screens.
| Band | A day | One sitting | Rest |
|---|---|---|---|
| Little Lambs 0–3 (with a grown-up) | 15 | 5 | 15 |
| Sprouts 4–5 | 30 | 10 | 10 |
| Explorers 6–8 | 45 | 15 | 10 |
| Adventurers 9–12 | 60 | 20 | 10 |
| Teens and grown-ups 13+ | 120 | 30 | 5 |

No session lengths are set by the guidance above; those are our own judgement. A parent can change every number.

## How it behaves
- Counts only while the game is in front. Each family profile has its own clock. No age chosen means no limit.
- A warning two minutes ahead, then the game pauses where it is; nothing is lost.
- The break shows one real-world mission for the age band (`godot/data/missions.json`) and a countdown. "I did it!" earns a star.
- Closing the game does not skip a break; staying away as long as the break counts as the break.
- "Grown-ups" needs a PIN, or a multiplication sum until a PIN is set.
- Optional "no play after" hour, off by default.

## Known limits
- A child who makes a new player, or changes the computer's clock, gets a fresh start. Use the device's own parental
  controls for a hard lock.
- The screens and missions are translated into French, Spanish and Portuguese (`godot/data/lang/ui.json`), not yet Twi,
  and have not been proofread by native speakers.
