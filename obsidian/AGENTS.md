# Cinderweave repository rules

The repository's `obsidian/` directory is the dedicated Obsidian vault and project source of truth. The parent directory is the Love2D project root and must not be opened as the vault.

Current priority as of 2026-09-12 is a simple Brotato-style arena survival loop with the implemented simplified Focus/Rune vocabulary. Read `obsidian/docs/ARENA_SIMPLIFICATION.md`. The expedition redesign was an exploratory idea, not the intended game or a future implementation queue. The user delegated completion of the recommended foundation work order. Read `obsidian/docs/ARENA_FOUNDATION_IMPLEMENTATION.md` and `obsidian/docs/ARENA_SPELL_RULES_V2.md` for the selected and implemented arena baseline: 36 shared Runes, seven Foci, eight Weavers, safe basic spells and explicitly Dangerous fields. Those choices supersede proposal-only gates for this slice. `FORMULA_LANGUAGE.md` is historical v1 reference; research files retain the reasoning, not current runtime authority. Human balance and naming validation remains unrun. Preserve existing expedition Stage A code and evidence only as a historical experiment. Unrelated unanswered questions remain discussion-gated. Design authority does not imply verified runtime coverage.

Before changing code:

1. Read `obsidian/STATUS.md` from the project root.
2. Read the relevant row in `obsidian/docs/IMPLEMENTATION_MATRIX.md`.
3. Consult `obsidian/docs/CINDERWEAVE_GAME_DESIGN_SPEC.md` for intended behavior.
4. Check `obsidian/open-questions/OPEN_QUESTIONS.md`. Do not resolve or silently encode any deferred question without user discussion.
5. Before visual asset or renderer work, read `obsidian/docs/PIXEL_ART_PRODUCTION_STANDARD.md` and `obsidian/docs/ART_ASSET_PIPELINE.md`.

After changing code:

1. Update `obsidian/STATUS.md` if milestone, coverage, verification, controls, or known limitations changed.
2. Update `obsidian/docs/IMPLEMENTATION_MATRIX.md` with honest executable coverage.
3. Add a dated entry to `obsidian/CHANGELOG.md`.
4. Run `CINDERWEAVE_TEST=1` through `lovec.exe` and record the result in `obsidian/docs/TESTING.md`.
5. For visual changes, run a rendering smoke test and inspect the screenshot.

Project constraints:

- Love2D 11.5 is the runtime target.
- Runtime sprite production is authorized as of 2026-08-01. Preserve procedural fallbacks, telegraph shapes, and the canonical accessibility color language when adding or replacing assets.
- Pixel art is the required final direction for every visual asset family. Convert piece by piece, preserve the prior fallback until verification passes, and never report the accepted 640 × 360 world target as executable before its renderer is integrated and tested.
- Keep content data-driven in `src/data.lua` and its `src/foundation_data.lua` arena overlay.
- Keep formula evaluation deterministic and bounded.
- Keep enemy danger red-orange and player identity cool/teal by default.
- Never mark a GDD target complete merely because a representative prototype exists.
- Every unanswered entry in `obsidian/open-questions/OPEN_QUESTIONS.md` remains discussion-gated.
