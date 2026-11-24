# Level complete screen

The remastered LevelPassedScreen uses a centered wood-and-cream board over a full-stage dimmer. It contains a vector medal, embedded bold text, three result rows, a primary Next Level/Continue action, and a two-column set of Replay, Level Selection, Item Shop and Main Menu buttons.

Original score tallying, click-to-finish tally, reward selection, final-day Continue handling, and navigation handlers are preserved. Existing linked timeline children remain alive but hidden. Original result text fields are reparented so BaseLevelOverScreen continues updating them directly. AScreen skips legacy widescreen offsets for this native widescreen overlay.

The RESULTS_QA=1 mode in tools/make-weapons-qa.cjs triggers completion in a separate QA movie with saving disabled. Browser verification confirmed readable result rows and returning to gameplay through the primary action. Release menu, weapon and effect checks passed.

Animation pass: staggered header, result-row and button reveals; an overshooting medal pop with a tiny resting sway; six reusable twinkles; a masked medal shine every 4.5 seconds; and a border-only primary-action pulse after tally completion. A single elapsed-time ENTER_FRAME listener drives the effects, caps background/resume deltas at 50 ms, and is removed on disposal. No particle emitters or growing display lists are used.
