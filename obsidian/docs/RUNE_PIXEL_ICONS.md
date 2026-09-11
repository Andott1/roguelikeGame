# Rune pixel icons

## Production contract

Requested by the owner: pixel-art Rune icons below 64 x 64 pixels each. The export size is **48 x 48**, transparent PNG, with no baked-in names, tiers or frames. The native UI continues to draw those labels and tier indicators separately.

All 36 gameplay Runes have separate generation prompts. The free End Group editor boundary retains its exact procedural symbol. Stable runtime IDs name the PNGs; user-facing names remain unchanged.

## Files and reproduction

- `game_assets/ui/runes-v1/`: runtime 48px PNGs.
- `game_assets/ui/runes-v1/sources/`: original generated masters, which may be larger than the runtime exports.
- `game_assets/ui/runes-v1/generation.json`: exact prompt set, Rune names/IDs and original generation paths.
- `game_assets/ui/runes-v1/contact-sheet.png`: labelled enlarged review sheet; its sheet dimensions are not the dimensions of individual icons.

The one-off PowerShell exporter and validation JSON were removed at the owner's request after export. The runtime uses only the final PNGs. Native tests reproduce dimension, transparency and rendering checks without that script.

Generation uses the built-in image-generation tool, one icon per prompt. Export preserves each generated composition and resamples it onto the requested 48px canvas without smoothing. The prompt calls for a 48px logical grid, dark navy edge, restrained three-tone shading, transparent padding and readable silhouette.

`src/rune_icons.lua` loads valid 48px images lazily with nearest filtering. `UI.runeGlyph` and `UI.iconRune` use them while retaining the previous filled/procedural symbols when an image is unavailable. This covers the Forge satchel, sockets, inspector, offers, Focus management and shared Rune cards. It does not change combat effects or Rune behavior.

## Visual language

Attacks use projectile, shockwave, bomb, crescent, beam and helper silhouettes. Elements use familiar flame, ice crystal, lightning, water, stone, gust and corrosive-drop imagery. Modifiers use paths and directional shapes. Triggers use an event motif and output cue; support Runes use shields, force waves, magnets, clearing arcs and oil.

Color supports shape rather than replacing it. Owner review at normal play size remains necessary, especially for modifier/trigger distinctions. Generation is not a claim of completed human recognition testing.

## Verification

All 36 gameplay icons exported and the labelled contact sheet visually inspected. Every runtime PNG is 48 x 48 with both visible artwork and transparent pixels. **70 native named cases pass** (14 integrity + 10 preserved expedition + 46 foundation): `rune-pixel-icons-tests.txt` (local validation output; removed during cleanup). The new case verifies every Rune's dimensions, alpha, nearest filtering and both native icon rendering paths, plus the structural-symbol fallback. Native 720p Forge capture inspected: `rune-pixel-icons-forge.png` (local validation output; removed during cleanup).

The Dangerous generation initially reached the image service usage limit; retry after the owner resumed succeeded. No CLI/API fallback was used. All original masters and exact prompts are saved in the project. Owner visual acceptance and recognition testing remain pending.
