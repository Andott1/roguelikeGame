# Health and armor pixel HUD

Owner specification and implementation, 2026-09-12.

- Sources: `game_assets/sprites/UI/HealthArmorFrame.png` (160 × 64), `HealthBar.png` and `ArmorBar.png` (13 × 12 each). No source image edits.
- Frame origin: (16,16), measured in the internal 640 × 360 viewport. It is screen-fixed and uses the same centered integer scaling/letterboxing as the world canvas.
- Nine-slice cuts: columns 6/1/6, rows 4/4/4. Caps remain intact. Each center-column repetition contributes exactly one pixel across all three rows.
- Frame-local health rectangle: x=40..151, y=16..27. Armor: x=40..151, y=36..47. Coordinates are inclusive, yielding 112 × 12 at full capacity.
- Percentage is clamped to 0..100, rounded up for fractional positive values. At zero no slices draw. At 1% width is 13px (6+1+6); at 100% width is 112px (6+100+6). Both bars grow rightward from their fixed left edge.
- Layering: draw health and armor fills first, then the unscaled frame over them. Nearest filtering and integer positions preserve source pixels.
- Data: health = `hp/maxHp`; armor artwork = `ward/maxWard`, the existing rechargeable shield resource. The separate Armor mitigation stat remains unchanged.
- `src/health_armor_hud.lua` loads/caches source images and quads and renders them. `Game:drawWorldPass` invokes it after world rendering and before integer presentation. Native `Combat:drawHUD` retains correctly mapped tooltips and relocates the help hint below the frame. Missing or invalid art uses the preceding procedural HUD.

## Native numeric overlay

Current values render separately in the native UI pass, using PixelCode normal with a dark one-screen-pixel shadow. They show the current integer value (rounded up for fractional health/shield), not percentages. Labels follow the center of the actual filled width, including the 12 pixels of end caps. At zero, the label stays centered over the minimum 13px fill position while the sprite fill remains empty. Position conversion accounts for integer canvas scaling, letterbox offsets and the native virtual-layout scale; origins snap to screen pixels. The sprite canvas and gameplay resources are unchanged.

74 native cases pass after this addition. Alignment is tested across four output sizes and six values, with inspected half/full/nearly-empty captures recorded in [[TESTING]].

## Original sprite verification

73 native named cases pass. Pixel comparisons cover both source bars at 0%, 1%, 2%, 50%, 99% and 100%, plus opaque frame pixels over a full fill. Native captures `smoke-health-armor-full.png` (720p) and `smoke-health-armor-one-1080.png` (1080p) are ignored local outputs; visually inspected and checked for exact 2× and 3× pixel blocks across the HUD.

Reproduce with `CINDERWEAVE_SMOKE=1`; optionally set `CINDERWEAVE_SMOKE_WIDTH=1920` and `CINDERWEAVE_SMOKE_HEALTH=1`. Select an output using `CINDERWEAVE_SMOKE_OUTPUT`. Health fixture freezes shield recovery and prevents incidental combat damage during capture. This validates rendering, not new gameplay balancing.
