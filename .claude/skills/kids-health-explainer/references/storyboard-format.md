# Storyboard format for 2D/3D animated kids' health episodes

Read this when turning a locked script into boards, a shot list, or an
animatic, and when briefing character or environment design. The board is
the last cheap place to fix pacing and clarity. Every panel that is wrong
here costs minutes; every shot that is wrong in animation costs hours, and
with AI-assisted generation it costs re-rolls that quietly drift the
character off-model.

## 1. Deliverables, in order

1. **Beat board** (6–10 panels): one panel per script beat, with the one
   thing written under the recap panel. Used to sanity-check the episode
   with the fact reviewer before any shot work.
2. **Shot list** (table, see `assets/storyboard-template.md`): every shot
   with duration, staging, camera, dialogue, sound and asset notes.
3. **Storyboard panels**: 16:9 frames, 2–4 panels per shot where there is
   movement or a reveal. Rough is fine; clear staging is not optional.
4. **Animatic**: panels cut to scratch VO at the script's marked pauses,
   with the music cue and key SFX. Watch it with a child if you can. Fix
   pace here.
5. **Design lock**: character model sheets, expression sheets, prop and
   environment sheets, palette. Nothing goes to animation or AI generation
   before this.

## 2. Shot list columns

| Column | What goes in it |
|---|---|
| Shot | S01E03-014 (episode-shot) |
| Dur | Seconds. Preschool shots hold 3 s or longer; 5–8 average 4–6 s; 9–12 can cut to 2 s for gags |
| Frame | Panel thumbnail or a one-line frame description |
| Staging | Who is where, what they are doing, what changes during the shot |
| Camera | Size (WS/MS/CU/ECU), angle (eye-level is the default for kids), move (hold / slow push / pan / none) |
| Audio | VO or dialogue line, SFX, music cue, and the `(beat)` / `(wait 2s)` marks from the script |
| Text | Any on-screen word, number or label, and where it sits (keep inside the 9:16 centre-safe zone if the shot will be reused in a Short) |
| Asset | 2D rig / 3D asset / AI-generated background / library prop; note the model sheet version |
| Fact | FACT-ID for any visual that makes a health claim (a food plate, a clock showing sleep hours, a handwashing timer) |
| Notes | Acting intent, continuity, accessibility (colour contrast, no flashing) |

## 3. Staging and camera grammar for young viewers

- **Eye-level and simple.** Children track faces and hands. Put the
  important thing in the centre third, in front of a calm background.
- **One action per shot.** If two things happen, it is two shots or a hold
  with a second beat.
- **Hold on key poses.** A child needs about 1.5 s to read a new pose or
  expression; preschoolers need 2–3 s.
- **Cut on action, keep the line.** Keep the 180° line so characters don't
  appear to swap sides; young viewers lose who-is-talking-to-whom fast.
- **Silhouette test.** Every character pose should read as a black
  silhouette. This is also what keeps AI-generated frames on-model: strong,
  simple silhouettes regenerate consistently; subtle poses drift.
- **Reveal, don't cut to.** Health explanations rely on reveals (open the
  door to the stomach, zoom into the skin). Board the anticipation pose,
  the reveal, and the reaction as three panels.
- **Visual metaphors must not lie.** Germs can be cartoon blobs but should
  be shown as tiny and everywhere-ish, not as monsters that chase. Sleep
  can be a "tidy-up crew" in the brain but should not claim the brain
  switches off. The board carries the FACT-ID for every metaphor.
- **Scale honesty.** When showing body parts, food serves, or time, the
  board notes the real relationship (a fist-sized heart, a palm-sized
  serve of meat, a clock that actually shows 10 hours).
- **Diversity by default.** Cast, skin tones, family shapes, homes, foods
  and abilities vary across episodes without comment.
- **Nothing imitable and dangerous.** No climbing to reach medicine, no
  hot stove close-ups, no medication shown as lollies. If a safety rule is
  the point of the shot, show the safe version being done, not the unsafe
  version being attempted.
- **Sensory safety.** No strobing, no flashes above 3 per second, no
  sudden loud stingers. Keep saturation high but contrast between
  character and background clear (this also helps colour-blind viewers
  and small phone screens).

## 4. Shorts-safe composition

Long-form shots that will be reused in a 9:16 Short must keep faces, key
props and on-screen text inside the centre 9:16 crop. Mark those shots in
the shot list with `[S]`. If a shot can't be centre-safe, plan a separate
vertical board for the Short rather than cropping badly.

## 5. Character and environment design sheets

Every recurring character gets a model sheet before episode 1:

- Turnaround: front, three-quarter, side, back. Same height line.
- Expression sheet: neutral, happy, curious, worried, surprised, sleepy,
  proud, embarrassed (the health episodes lean on worried→relieved arcs).
- Hands sheet: point, hold cup, wash, thumbs up, open palm, hug.
- Mouth chart: the viseme set the lip-sync tool uses (typically 8–12
  shapes). Name them the same way in 2D and 3D so VO can drive either.
- Palette: 4–6 hex colours per character, with the one accent colour that
  identifies them at thumbnail size.
- Line and shading rule: line weight, whether there is a rim light, how
  shadows are drawn. Write it as a sentence; this sentence becomes the
  style prompt for any AI generation.
- Proportions written as ratios (head = 1/3 of height, eyes = 1/4 of
  head). Ratios are what keep a character recognisable across 2D, 3D,
  merchandise and an AI-generated background plate.

Environments: 3–5 recurring sets (kitchen, bedroom, playground,
"inside-the-body lab", classroom) with a day and night variant. Recurring
sets cut cost, help continuity, and let children predict where they are,
which lowers cognitive load so the health idea gets the attention.

## 6. 2D versus 3D staging notes

- 2D rig characters read best in flat, frontal or three-quarter staging
  with limited perspective. Board rotations rarely; use a cut instead.
- 3D characters allow camera moves and inside-the-body flythroughs. Keep
  moves slow (a push-in over 4–6 s) and finish on a hold.
- Mixing: 3D "inside the body" sets with a 2D host works well if the
  transition is a designed reveal (a magnifying glass, a door, a splash),
  not a hard cut between styles.
- Lighting is part of the health story: bedroom scenes go warm and dim at
  bedtime; kitchen scenes bright. A child reads mood from light before
  words.

## 7. Timing sheet basics

For the animatic and for hand-keyed or rigged animation:

- Work at 24 fps (or 25 fps for Australian broadcast delivery); animate on
  twos for 2D dialogue scenes, on ones for fast action and any 3D.
- Anticipation 4–8 frames, action 6–12 frames, settle 6–10 frames for a
  gesture. Expressions: hold the new expression at least 12 frames before
  the next change.
- Lip-sync: mouth shape leads the sound by 1–2 frames.
- Leave 12 frames of silence before and after each `(wait 2s)` interactive
  pause so the edit doesn't eat the pause.

## 8. Board review checklist

- [ ] Every script beat has a panel, and the one thing is on the recap panel.
- [ ] Each shot has one action, a duration, and a camera decision.
- [ ] Faces and text are centre-safe on any shot tagged `[S]`.
- [ ] Every visual that makes a health claim has a FACT-ID.
- [ ] No fear imagery, no dangerous imitable action, no flashing.
- [ ] Silhouette test passes for every key pose.
- [ ] Animatic runs within 10% of target length, with pauses intact.
- [ ] Design sheets are locked and versioned before generation or animation.
