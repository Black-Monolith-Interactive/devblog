# AGENTS.md — Black Monolith Dev Log

- All public copy follows the global `black-monolith-voice` skill (`~/.gemini/config/skills/black-monolith-voice/SKILL.md`: studio "we", dry/dark, British English, plain English + deep-dive boxes, candid about AI tooling).
- New posts: follow `.agents/skills/write-devlog-post/SKILL.md`. Backdate `pubDate` to when the work happened. Never invent facts — source everything from git history and the game PRDs.
- Read-only access to sibling repos (`../mandy`, `../mega_drive_studio`, `../brand-assets`). Never modify them from here.
- Keep new posts `draft: true` until the user approves the rendered preview.
- Verify with `npm.cmd run build` before committing; push `main`, then deploy Pages with `powershell -ExecutionPolicy Bypass -File tools/publish-pages.ps1` (move `tools/github-actions-deploy.yml.example` back to `.github/workflows/deploy.yml` if `gh auth refresh -s workflow` is enabled).
- Astro docs: https://docs.astro.build — dev server in background: `npx astro dev --background`.
