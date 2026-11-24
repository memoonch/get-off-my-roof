# Main menu artwork and integration

Approved reference: `remaster/design/main-menu/main-menu-concept-v1.png`.

The background, homeowner and title were generated separately with the built-in imagegen tool; complete production prompts are in `prompts.json`. Transparent source PNGs for the homeowner and title are preserved. Runtime PNGs are alpha-trimmed and proportionally resized to a maximum 900-pixel edge. The background remains a separate full-size PNG.

The build embeds these three PNGs as native SWF bitmap resources. It reuses disabled sponsor-art linkage slots (1148 background, 1193 homeowner, 1237 title), replacing their art with static one-frame sprites; the sponsor preloader remains disabled. Original input SWF is preserved. Native image decoding avoids large ActionScript Base64 loops during startup.

MainScreen composes these layers at the existing 853⅓ × 480 logical presentation, uniformly scaled to 960 × 540. Its menu panel, button plates and text are live display objects, not painted into the background. Buttons retain the original GameButton audio and existing destination handlers, with explicit normal, hover and pressed fills. The medal reuses the generated star sprite. Mute remains the persistent existing audio control. The FPS counter moves to the lower right on this menu and returns to the upper left elsewhere.

The widescreen screen-layout helper skips its legacy background extension for MainScreen and centers Options relative to the new full-width menu. Other screen artwork is outside this pass.

Rebuild: `node tools/build-remaster.cjs`. Validate artwork packaging: `node tools/check-menu-assets.cjs`.
