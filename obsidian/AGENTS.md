# Cinderweave repository rules

The repository's `obsidian/` directory is the dedicated Obsidian vault and project source of truth. The parent directory is the Love2D project root and must not be opened as the vault.

Before changing code:

1. Read `obsidian/STATUS.md` from the project root.
2. Read the relevant row in `obsidian/docs/IMPLEMENTATION_MATRIX.md`.
3. Consult `obsidian/docs/CINDERWEAVE_GAME_DESIGN_SPEC.md` for intended behavior.
4. Check `obsidian/docs/OPEN_QUESTIONS.md`. Do not resolve or silently encode any deferred question without user discussion.

After changing code:

1. Update `obsidian/STATUS.md` if milestone, coverage, verification, controls, or known limitations changed.
2. Update `obsidian/docs/IMPLEMENTATION_MATRIX.md` with honest executable coverage.
3. Add a dated entry to `obsidian/CHANGELOG.md`.
4. Run `CINDERWEAVE_TEST=1` through `lovec.exe` and record the result in `obsidian/docs/TESTING.md`.
5. For visual changes, run a rendering smoke test and inspect the screenshot.

Project constraints:

- Love2D 11.5 is the runtime target.
- Runtime sprite production is authorized as of 2026-08-01. Preserve procedural fallbacks, telegraph shapes, and the canonical accessibility color language when adding or replacing assets.
- Keep content data-driven in `src/data.lua`.
- Keep formula evaluation deterministic and bounded.
- Keep enemy danger red-orange and player identity cool/teal by default.
- Never mark a GDD target complete merely because a representative prototype exists.
- Section 43 questions remain discussion-gated.
