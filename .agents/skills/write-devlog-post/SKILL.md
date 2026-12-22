---
name: write-devlog-post
description: Draft a new Black Monolith Interactive dev-log post from recent git history across the studio repos, capture screenshots/video from the ROM in ares, and add it to this Astro site. Use when asked to "write a dev log", "do this week's post", or "blog about <feature>".
---

# Write a Dev-Log Post

Always load and follow the global `black-monolith-voice` skill (`~/.gemini/config/skills/black-monolith-voice/SKILL.md`) for tone. This skill covers the mechanics.

## 1. Gather the work (read-only)

Studio repos live next to this one in `../`:

| Repo | What it is |
| :--- | :--- |
| `../mandy` | MANDY: 1983 Shadow Mountains (game data, sprites, PRD, generated SGDK C) |
| `../mega_drive_studio` | Mega Drive Studio (generic editor, SGDK exporter, MCP server, example games, VGM tools) |
| `../brand-assets` | Logos, promos, YouTube stings, Blender scenes, ASCII art |
| `../mandy-ps1-ps2-3d` | PS1/PS2 low-poly 3D Blender experiments and Trinitron renders |

- Every post is a **Black Monolith Interactive studio dispatch**, not just a single-game changelog. Survey ALL sibling repos/folders modified that day and include an **Elsewhere in the studio** section when non-flagship work happened (tool updates, demos, promos, 3D experiments, audio covers, skills).

```powershell
git -C ../mandy log --since="<start>" --until="<end>" --reverse --pretty="%ad|%s" --date=format:"%Y-%m-%d %H:%M"
git -C ../mandy log --since="<start>" --pretty="%ad" --date=short | Group-Object | Select Name,Count
```

- Pick **one theme per post** (a day or a feature arc). Find 2–4 "what broke" stories: look for `fix`, `QA pass`, `eliminate`, `prevent`, repeated rebuilds of the same thing.
- Pull exact numbers from commit bodies, `MANDY_PRD.md` lessons (search for the date, never read the whole file) and `.agents/skills/megadrive-prd/SKILL.md`.
- Never invent incidents, quotes or numbers. If a detail isn't in git/PRD, leave it out.

## 2. Media (4–8 per post)

- **Live captures:** `tools/capture-ares.ps1` launches ares with the ROM, records the window with ffmpeg (`gdigrab -draw_mouse 0 hwnd`, no cursor), and supports non-blocking overlapping keys and button chords via `+` (e.g. `Z+X` for Overdrive, `X+C` for back-attack, overlapping `D` + `C` + `X` for flying jump-kicks, double-tap `D` + `Z` for sprint into lunge). Showcase the full combat moveset instead of just basic punches. Pass `-Ares` pointing at a dedicated capture copy of ares with raw-pixel `settings.bml` overrides: `Shader: None`, `Output: Center`, `FixedScale: 2`, `Overscan: false`, `InterframeBlending: false`. Crop and upscale with `-vf "crop=640:448:80:56,scale=320:224:flags=neighbor,scale=1280:896:flags=neighbor"` so every screenshot and video is a razor-sharp 4× nearest-neighbour `1280×896` frame (verify with `ffmpeg -vf cropdetect` if window dimensions change). Encode web clips as H.264 `yuv420p`, `-crf 22`, `-preset slow`, `-movflags +faststart`, ≤ 15 s, ≤ 3 MB, `-an` (no audio unless the post is about audio).
- **Existing art:** `../mandy/assets/qa/*.png` (QA previews), `../mandy/concept/*.png`, `../mandy/assets/raw/*.png` (sprite strips). Upscale pixel art with `scale=iw*2:ih*2:flags=neighbor`.
- **Captions** on everything, one dry line each.
- Note the exact end-of-day commit SHA in the post. For backdated posts, compile that day's ROM from `git archive <sha> sgdk-build` into a scratch folder and pass `-Rom <path>\out\rom.bin` to `tools/capture-ares.ps1` so every screenshot and video shows the authentic build from that day.

## 3. Write the post

- Folder: `src/content/blog/<yyyy-mm-dd>-<slug>/index.mdx`, images next to it, videos in `public/media/<yyyy-mm-dd>/`.
- Frontmatter: `title`, `description`, `pubDate` (ISO, backdate to when the work happened), `heroImage`, `heroAlt`, `tags`, optional `project`, `draft: true` until approved.
- Components: `<Figure src={img} alt caption />` and `<Video src="media/..." poster caption />` from `src/components/`. Both apply the Trinitron CRT overlay by default; pass `crt={false}` for sprite sheets, palette comparisons, or raw asset strips.
- 800–1,200 words. Follow the shape in the voice skill.

## 4. Verify and publish

```powershell
npm.cmd run build          # must pass
npm.cmd run preview        # eyeball at http://localhost:4321/devblog/
```

Show the user the rendered post and get explicit approval, then flip `draft: false`, commit (`post: <title>`) and `git push origin main`. GitHub Actions deploys to Pages.
