# Generated HUD icon sprites

Six matching transparent sprites generated with the built-in imagegen tool: wave flag, time clock, points star, combo flame, mute speaker, tutorial book. Full prompts are saved in `prompts.json`.

Each icon includes its original source PNG, a prepared 128 × 128 PNG, and a prefiltered 32 × 32 PNG. Preparation trims transparent margins and fits the visible artwork proportionally, preserving alpha and small safety padding.

- `hud-icons-128-v1.png`: transparent 384 × 256 atlas, three columns and two rows.
- `hud-icons-32-v1.png`: transparent 96 × 64 atlas in the same order.
- `sprites.json`: names and frame coordinates for the 128-pixel atlas; divide coordinates and frame sizes by four for the small atlas.
- `hud-icons-preview-v1.png`: overview on the HUD cream background, including actual 32-pixel samples.

Regenerate prepared sizes and atlases using `tools/prepare-hud-sprites.ps1`. These sprites are now embedded in the release HUD: four top counter icons plus the Mute speaker and Tutorial book. The runtime shares decoded atlas frames and uses the small atlas in windowed mode, switching to the larger atlas in fullscreen. Existing button actions and gameplay counters are unchanged. The existing health/wetnap sprites remain separate in the parent folder.
