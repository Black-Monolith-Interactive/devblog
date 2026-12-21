# Black Monolith Interactive — Dev Log

Dispatches from a small studio making real games for dead hardware. What we built, what broke, and what we learnt.

Live: https://black-monolith-interactive.github.io/devblog/

## Stack

- [Astro](https://astro.build) static site (MDX posts, RSS, sitemap)
- Deployed to GitHub Pages via the `gh-pages` branch using `tools/publish-pages.ps1` (optional GitHub Actions template kept at `tools/github-actions-deploy.yml.example` if your `gh` token has the `workflow` scope)

## Writing a post

Posts live in `src/content/blog/<yyyy-mm-dd>-<slug>/index.mdx` with their images alongside. Videos go in `public/media/<yyyy-mm-dd>/`.

Agents: use the `write-devlog-post` skill (`.agents/skills/write-devlog-post/`) and the house style in `.agents/skills/black-monolith-voice/`.

```powershell
npm.cmd install
npm.cmd run dev       # http://localhost:4321/devblog/
npm.cmd run build
powershell -ExecutionPolicy Bypass -File tools/publish-pages.ps1
```

Gameplay capture helper: `tools/capture-ares.ps1` (Windows, needs ares + ffmpeg).
