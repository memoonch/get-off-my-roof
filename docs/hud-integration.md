# Warm wood HUD integration

The approved direction is `remaster/design/hud/hud-warm-wood-v3.png`. The release SWF includes rounded cream counter plates, honey wood sidebar, original animated portrait, health and wetnap indicators, melee icon, six projectile wells, and matching Mute/Tutorial buttons. The original equipment unlock rules still control slot availability; unavailable wells are dimmed.

The UI plates, grain, highlights and status icons are native vector graphics, so they remain sharp at the 960 × 540 stage size. The sidebar occupies the existing right-hand UI area. The original portrait MovieClip is reparented into its panel, retaining its original animation. New transparent heart and wetnap PNGs read the original health and wetnap counts; depleted indicators are dimmed and desaturated. Legacy status clips still receive their original frame updates inside the hidden UI. Existing weapon-switch events update the selection outline and melee icon. Counter text is refreshed only when its value changes. The native layer is removed on renderer disposal.

Primary implementation: `remaster/scripts/com/getoffmyroof/rendering/PlayerUIRenderer.as`. Button skins are in `remaster/scripts/btn_tutorial.as` and `remaster/scripts/com/getoffmyroof/ui/QuickMuteButton.as`. Root retains the original FPS measurement with a matching brown counter background. Gameplay rules and world coordinates are unchanged.

Palette: wood #EDAA62–#BB6D2D; cream #FFF0D1–#F6D29A; outlines #653713; text #3C210E. UI uses device sans text and native gradients rather than a flattened concept image.

## Validation

- Release and isolated QA movies compiled successfully through FFDec.
- `HUD_QA=1 node tools/make-weapons-qa.cjs` creates a separate, saving-disabled test with two projectile types and timed health, wetnap, score, combo and selection changes. It does not alter release equipment or progress.
- Browser verification showed changing time, score 375, high combo 2, reduced health and two remaining wetnaps. Projectile 2 could throw the vinyl record. Mute toggled its label to Unmute; Tutorial opened and Skip returned to gameplay.
- Original effect artwork checks passed; all 35 weapon symbols retain their original bounds, frame counts and labels.
- This is a gameplay HUD pass. Main menu, level selection and tutorial content still use their existing presentation. Short-run browser checks do not establish long-duration performance.

Readability follow-up: counter plates enlarged to 122 × 49 logical pixels; labels 14 pt, values 22 pt, sidebar headings 15 pt. HUD text uses bold Arial plus a subtle matching edge for consistent weight in Ruffle. New status sprites and generation prompts are in remaster/assets/hud/.

The generated heart and wetnap PNGs are embedded directly in the existing PlayerUIRenderer script, decoded once per type, and shared by all indicators. This keeps them compatible with the existing SWF script import workflow. Browser QA verified four active hearts and two active wetnaps after the timed damage/heal/use sequence. The final release was also checked in Day 1 with the larger bold typography and all five hearts/three wetnaps visible.

## Small-display rendering correction

The earlier faux-bold glow filters have been removed from all HUD labels and buttons. The build now embeds 95 ASCII glyphs from actual Arial Bold outlines under the unique font name `Roof HUD`, with advanced antialiasing and pixel grid fitting. Counter values are 20 logical points rather than 22, bringing their proportions closer to the supplied reference. The reference is raster artwork, so its exact original font cannot be identified from the image alone.

`tools/EmbedHudFont.java` uses the installed FFDec library to add the font to the compiled release. `HUD_FONT_PATH` can override the default Windows Arial Bold TTF path. The original game's fonts are unchanged. A JDK supporting Java source-file execution is required in addition to FFDec.

For normal windowed rendering, the generated heart and wetnap artwork has prefiltered 24-pixel and 32-pixel variants. These reduce aliasing from aggressive runtime minification. Fullscreen uses the 128-pixel variants. Bitmap data is shared, and the variants switch without changing health or inventory logic.

## Generated HUD icon sprites

The six approved sprites in `remaster/assets/hud/icons` now replace the code-drawn wave flag, time clock, points star, combo flame, speaker and tutorial book. The build embeds both atlas sizes in PlayerUIRenderer. Its shared `makeHudSprite` helper is also used by the existing button classes, avoiding new SWF class linkage requirements. Atlas frames are decoded/cropped once, shared across instances, and selected by windowed/fullscreen mode. Per-frame checks only assign a bitmap when the selected variant changes. Existing button click handlers, text, status values and equipment rules remain intact.

Release and isolated HUD QA builds compiled successfully. Browser checks confirmed the new sprites in gameplay, changing score/wave/combo values, Mute/Unmute label toggling and Tutorial opening/Skip closing. Weapon bounds/timelines and original effect checks passed.

Projectile panel update: only slots 1 and 2 are displayed. Their two side-by-side wells now fill the former three-row area, with larger centered weapon icons and matching selection borders. Equipment and weapon input logic remain unchanged.

Sidebar spacing refinement: consistent eight-unit gaps separate the portrait, health, wetnaps and melee panels. The portrait and melee display receive more room, health and wetnaps have increased internal padding, and two compact 51-by-61 projectile wells replace the stretched wells.
