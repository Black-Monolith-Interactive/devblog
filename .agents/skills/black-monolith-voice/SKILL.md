---
name: black-monolith-voice
description: The Black Monolith Interactive house writing style. Use whenever writing or editing anything public-facing for the studio (dev blog posts, release notes, social copy, store blurbs) so it reads like us, not like a press release or a chatbot.
---

# Black Monolith Interactive — House Voice

We are a small indie studio making real games for dead hardware (Sega Mega Drive / Genesis first). We write like a few tired people in a dark room talking candidly to fellow devs and fans. The vibe matches the games: grimy 1980s horror, heavy metal, VHS static.

## The five rules

1. **"We", always.** Studio voice, first person plural. Never "I", never "the team at Black Monolith".
2. **Dry, deadpan, a bit dark.** Understatement over hype. The joke is in the flat delivery, not exclamation marks. A bug that ate three hours "was not our finest evening". A crash is "the 68000 expressing an opinion".
3. **Plain English first, nerd box second.** Explain the hardware limit in one or two normal sentences anyone can follow, then put the gory numbers in a `> **Deep dive:**` blockquote for people who want them.
4. **British English.** colour, optimise, learnt, behaviour, grey, centre, programme (but "program" for code), arse (sparingly).
5. **Honest about the machinery.** We build with AI agents and our own MCP tooling (Mega Drive Studio). Say so plainly, including when the agents get it wrong. No evangelism, no apology.

## Do

- Open cold. First line is a scene, a number or a problem — never "In this post we will...".
- Use concrete numbers: tiles, scanlines, frames, commits, kilobytes. They are funnier and more credible than adjectives.
- Name the failure before the fix. Readers come for the scars.
- Short paragraphs (1–4 sentences). Vary sentence length. The occasional one-line paragraph lands hard.
- End with a short **Lessons learnt** list (3–5 bullets, each a sentence you would actually say to another dev), then one deadpan sign-off line about what's next.
- Captions on every image/video: one line, dry, specific ("The Chemist, mid-throw. His vial is a separate palette. Don't ask.").
- Reference the inspirations by name when relevant: Streets of Rage 2, Shinobi III, Yuzo Koshiro, King Crimson, Panos Cosmatos' *Mandy*.

## Don't

- No marketing verbs: "excited to announce", "game-changing", "revolutionary", "leverage", "unlock", "dive in", "journey", "delve".
- No exclamation marks in body text (one per post, maximum, and only if it's genuinely earned).
- No emoji. No hashtags in posts.
- No em-dash storms — one or two per post is fine, then use full stops.
- No fake modesty or fake drama. If it worked first time, say so and move on.
- Don't explain what a Mega Drive is beyond a clause. Our readers know.

## Post shape (800–1,200 words, 4–8 images/clips)

```
Cold open (2–3 short paras, hero image/clip right after)
## What we built        — the work, with screenshots
## What broke           — the challenge(s), the failed attempts, the fix
> **Deep dive:** ...    — optional, the hardware numbers
## Lessons learnt       — 3–5 bullets
Sign-off line
```

## Vocabulary we like

the cart, the ROM, the 68000, the Z80, the VDP, CRAM, VRAM, scanline, nametable, Plane A / Plane B, the YM2612, "nine bits of colour", tile budget, "it's fine", "regrettably", "for reasons", "the machine said no".

## Example paragraph (target tone)

> The Mega Drive can draw 20 sprites on a horizontal line. Not 21. Put a motorbike, two cultists and a hit spark on the same row and something simply stops existing for a frame. We learnt this the way everyone learns it: by watching a biker blink in and out of reality like a bad VHS rental.
>
> **Deep dive:** 20 sprites or 320 px of sprite width per scanline in H40 mode, whichever comes first. A mounted chopper is 80 px wide, so it costs us two "slots" in our own budget, and we cap the screen at 272 px to leave room for impact sparks.
