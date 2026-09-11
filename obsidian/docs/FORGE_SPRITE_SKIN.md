# Forge nine-slice sprite skin

Implemented 2026-09-10 at the user's request for actual UI sprites rather than procedural boxes. This supersedes the flat-surface presentation in [[PIXEL_UI_AND_RENDER_AUDIT]] while preserving the interactions in [[FORGE_WORKBENCH]].

## Asset and rendering

`game_assets/ui/forge-nine-slice-v1.png` is the generated 1254 x 1254 atlas: brass/iron panel, brass-edged button, recessed copper/steel socket and teal-selected socket. The exact prompt and generation provenance are stored alongside it in `forge-nine-slice-v1.prompt.txt`. Created with the built-in image_gen tool; the original generation remains in the Codex generated_images directory and the game references only the project copy.

`src/ui_nine_slice.lua` defines measured normalized crop regions for the four sprites (the generated grid was not exactly equal). Each region is divided into nine quads with a 20% source border. Fixed destination corners and independently scaled edges/centers preserve the frame at different sizes. The image uses nearest sampling and destination origins are integer-aligned. Panels use an 18-unit border; compact controls/sockets use smaller borders, and payload cards use four units to protect their text. No resampled image copy is required.

`UI.setSkin` loads the atlas once during game initialization. Shared panels/buttons/Rune icon wells and the Forge's socket, payload and shop surfaces consume it. Existing procedural surfaces remain a fallback when the asset is absent. Generic flat corner fittings are suppressed when the sprite skin is present. Category accents, tiers, merge highlights, hit targets and native-resolution text remain intact. This is sprite integration, not a change to gameplay, saves or merging rules.

## Verification

**50 named native cases pass**: 14 integrity + 10 expedition + 26 foundation, plus built-in assertions. The new renderer case draws every style at small/control/panel dimensions, checks the missing-atlas fallback, and compares corner pixels across two widths to verify that resizing does not distort corners. Output: `forge-sprite-skin-tests.txt` (local validation output; removed during cleanup).

Inspected `forge-sprite-skin.png` (local validation output; removed during cleanup) at 1280 x 720 and `forge-sprite-skin-1080.png` (local validation output; removed during cleanup) at 1920 x 1080. Initial payload-card borders crowded cost text; compact borders and text offsets were adjusted before final captures. The 1080p capture includes the unchanged Tier-II to Tier-III placement preview. Formal user evaluation of the new artwork remains pending.
