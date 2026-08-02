# Cinderweave runtime art manifest

These files are loaded by `src/assets.lua`. Character atlases use one static cutout per identity with a bottom-center anchor. The runtime deforms cutouts on independent X/Y axes for locomotion and hit response. Backgrounds and UI surfaces use linear filtering; the UI surface repeats through cached quads.

| Atlas | Grid | Reading order |
|---|---:|---|
| `sprites/weavers.png` | 4 × 2 | Mara, Ivo, Sen, Orra, Pell, Vey, Kest, Nera |
| `sprites/enemies.png` | 4 × 3 | Ashling, Brass Mite, Wickrunner, Silt Bearer, Rivet Guard, Bell Husk, Acid Scribe, Rime Crawler, Dust Moth, Steam Wraith, Glass Hound, Ledger Thief |
| `sprites/foci.png` | 5 × 2 | Surveyor Lens, Crucible Coil, Pilgrim Bell, Needle Engine, Mortar Reliquary, Mirror Spindle, Graven Shield, Maw Lantern, Volatile Orrery, Rooted Choir |
| `sprites/specialists-bosses.png` | 4 × 2 | Grounded Bailiff, Cinder Leech, Thaw Priest, Null Beetle, Vapor Judge, Kilnheart, Tidemaw, The Glass Choir |
| `vfx/effects.png` | 4 × 2 | Needle, Ember, Frost, Storm, Acid, Brine, Overload, Aether |
| `vfx/impacts.png` | 4 × 2 | Cast flash, impact, Ward break, steam/rime, acid pop, Force shockwave, danger impact, Masterwork halo |
| `vfx/combat-feedback.png` | 4 × 2 | Enemy bolt, charge trail, boss slam, boss beam, Focus charge, hit spark, elite aura, boss-phase eruption |
| `vfx/material-fields.png` | 4 × 2 | Water, Brine, Acid, neutral liquid sheen, Fire, Ice, Steam/rime, Metal dust |
| `vfx/field-status.png` | 4 × 2 | Player sigil, elite sigil, Wet, Frozen, Acid, hostile hazard, neutral warning, cast target |

Environment and UI images:

- `environment/crucible-foundry.png`, `environment/drowned-archive.png`, and `environment/glass-garden.png` are illustrated arena plates with quiet tactical centers.
- `ui/workshop-backdrop.png` is the shared out-of-combat backdrop.
- `ui/iron-texture.png` is the repeatable hammered-iron panel/button surface.

`source/` retains generated chroma-key and black-background originals, including `material-fields-black.png` and `field-status-black.png`. Files prefixed `v1-painterly-` preserve the superseded first art pass and its runtime atlases. Runtime character atlases have alpha; all five VFX sheets use black-background additive blending. Missing or invalid files fall back to the procedural shape renderer.

The canonical generation, normalization, and verification record is in `obsidian/docs/ART_ASSET_PIPELINE.md`.
