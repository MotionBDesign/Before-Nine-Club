# AI-assisted animation, voice and music pipeline

Read this when planning production, briefing animators or generation
tools, or checking a finished episode. The goal is a hybrid pipeline:
human-designed characters and boards, human-performed or human-directed
voice, and AI used where it removes labour without removing authorship.
That split matters commercially as well as creatively: YouTube's
"inauthentic content" policy (July 2025) demonetises mass-produced,
templated video, and its kids' quality principles push repetitive
low-effort kids content down in recommendations. Episodes that are
visibly written, boarded and performed are what survive both.

## 1. Pipeline overview

```
Script lock → Fact review sign-off → Beat board → Shot list + boards
→ Scratch VO → Animatic (pace lock) → Design lock (model sheets)
→ Asset build (rigs / 3D / AI plates) → Final VO → Animation
→ Lip-sync → Backgrounds & FX → Edit → Music & SFX → Mix (-14 LUFS)
→ Captions → QC (accuracy, safety, accessibility) → Long-form master
→ Shorts cutdowns → Packaging (see youtube-packaging.md)
```

Do not start animation or generation before design lock and the fact
sign-off. Re-animating a corrected fact is the single most expensive
mistake in this genre.

## 2. Where AI helps and where it hurts

Use AI for:
- Background and environment plates from the locked environment sheets
  (image generation with a style reference), then hand-fix scale and
  continuity.
- Secondary motion and in-betweens on 2D shots (rig-assisted or
  frame-interpolation tools).
- Image-to-video for short, non-dialogue inserts: a steaming bowl, a
  blooming plant, clouds, "inside the body" ambience. Keep each generated
  clip under 5 s and cut on a hold.
- Scratch voice-over for animatics, and pronunciation checks.
- Draft sound design beds and music sketches that a human then arranges.
- Caption drafts (always human-corrected; health terms get mis-heard).

Keep human control of:
- Character acting on dialogue shots. Generated character performance
  drifts off-model and produces uncanny mouths and hands, and children
  notice hands and faces first.
- The host's final voice. A consistent, warm human voice is the channel's
  most recognisable asset and the thing parents trust. If a synthetic
  voice is used for minor characters, disclose it in the description.
- Every frame that carries a health claim (plates, clocks, body diagrams).
  Generate the style, draw the fact.
- The edit. Pace for children is a craft decision; see storyboard-format.md.

## 3. Keeping characters on-model with generation tools

- Build a **consistency kit** per character: the model sheet, the palette
  hex codes, the style sentence, and 8–12 approved reference renders
  (front, three-quarter, expressions). Feed the same kit to every
  generation, every time.
- Prompt with ratios and the style sentence, not adjectives ("head one
  third of body height, round eyes one quarter of head, flat colour, 3 px
  dark-brown outline, no gradients") and lock a seed where the tool allows.
- Generate poses that pass the silhouette test; subtle poses drift.
- Reject any output where eye spacing, hand digit count, outline weight or
  accent colour differs from the sheet. Keep a rejects folder; it becomes
  the negative-prompt list.
- For 3D: model once, rig once, and use generation only for textures,
  plates and look-dev. A real rig is cheaper than re-rolling a character
  a hundred times.
- Tools change quarterly. Record which tool and version made each asset
  in the shot list's Asset column so a shot can be rebuilt.

## 4. Voice-over

- Cast one host voice and keep it for years. Write the host as an older
  cousin, not a presenter.
- Record final VO to the animatic timing, with the `(beat)` and
  `(wait 2s)` marks honoured. Record three takes of every line: neutral,
  warmer, more energy.
- Child voices for child characters where budget allows; a real child's
  rhythm is what makes 5–8 year-olds feel spoken with, not at. Follow
  local child-performer rules and always have a parent or guardian present.
- Pronounce health terms the way the reviewer specifies (write phonetics
  into the script: "fluoride: FLOR-ide").
- Loudness: dialogue peaks around -6 dBFS, final mix -14 LUFS integrated
  (YouTube's normalisation target) so quiet bedtime episodes aren't
  quieter than the ad before them.

## 5. Music and sound

- One theme, one recap chorus melody, and a small library of cues (curious,
  worried, relieved, calm-bedtime, playground-energy). Reuse them; children
  learn what the cue means.
- No sudden stingers louder than dialogue. Bedtime and feelings episodes
  end on a slow, quiet cue; the video is often the last thing before sleep.
- Use library music you hold a licence for on YouTube and in schools, or
  commission originals. Music claims on made-for-kids uploads still take a
  revenue share, and Shorts revenue is reduced further when a licensed
  track is used, so original or cleared music protects the little revenue
  there is.
- Sound effects should be soft and cartoon-y for body processes (a tummy
  rumble is funny, not gross) and never realistic for anything medical.

## 6. Disclosure and policy hygiene

- Keep a production log per episode: script author, reviewer, board
  artist, VO actor, which shots used generation and with what tool. This
  is the evidence that the channel is authored, if YouTube ever reviews it.
- Tick YouTube's "altered or synthetic content" disclosure when a
  realistic-looking person, place or event was generated. Stylised
  animation generally does not require it, but stating "made with a mix
  of hand animation and AI-generated backgrounds" in the description costs
  nothing and reads as honest to parents.
- Never bulk-generate episode variants (same script, swapped nouns). That
  is the pattern the inauthentic-content policy targets, and it is also
  the pattern that gets a channel pushed out of YouTube Kids.
- Label every upload made for kids unless the whole channel is deliberately
  aimed at 13+ (see youtube-packaging.md for how the label works and what
  it disables).

## 7. QC checklist before export

- [ ] Fact review sign-off is attached and every FACT-ID visual matches it.
- [ ] Characters on-model in every shot (eyes, hands, outline, accent colour).
- [ ] No flashing over 3 Hz; no scary imagery; no dangerous imitable act.
- [ ] Captions present, human-corrected, and inside the safe area.
- [ ] Mix at -14 LUFS, dialogue intelligible on a phone speaker.
- [ ] Runtime within 10% of target; interactive pauses intact.
- [ ] Shorts cutdowns are centre-safe and have their own hook line.
- [ ] Production log filled in (who wrote, who reviewed, what was generated).
- [ ] Description carries the source list, the helpline line where relevant,
      and the generation disclosure.
