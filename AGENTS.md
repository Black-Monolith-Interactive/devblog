# AGENTS.md — Black Monolith Dev Log

- All public copy follows the `black-monolith-voice` skill (bundled in the `black-monolith` plugin: studio "we", dry/dark, British English, plain English + deep-dive boxes, candid about AI tooling).
- New posts: follow `.agents/skills/write-devlog-post/SKILL.md`. Backdate `pubDate` to when the work happened. Never invent facts — source everything from git history and the game PRDs.
- Read-only access to sibling repos (`../mandy`, `../mega_drive_studio`, `../brand-assets`). Never modify them from here.
- Keep new posts `draft: true` until the user approves the rendered webpage preview.
- Always start `npm.cmd run dev` in the background (`astro dev` renders drafts locally via `import.meta.env.DEV || !data.draft` while `astro build` still excludes them) and give the user the direct clickable `http://localhost:4321/devblog/blog/<slug>/` and `http://localhost:4321/devblog/` review URLs. Never hand over raw `.mdx` only.
- Bake the Trinitron CRT pass directly into future ares gameplay captures where needed; always pass `crt={false} pixelated={false}` on baked-CRT videos, trailers, and UI screenshots so smooth scaling prevents scanline moiré and font aliasing.
- Verify with `npm.cmd run build` before committing; push `main`, then deploy Pages with `powershell -ExecutionPolicy Bypass -File tools/publish-pages.ps1` (move `tools/github-actions-deploy.yml.example` back to `.github/workflows/deploy.yml` if `gh auth refresh -s workflow` is enabled).
- Astro docs: https://docs.astro.build — dev server in background: `npx astro dev --background`.
