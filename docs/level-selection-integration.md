# Level-selection remaster

The approved wood-and-cream reference is implemented as native UI with the original 25 level definitions, ordering, saved rewards, unlock progression and level click handlers. The existing pigeon portrait MovieClips provide the actual per-day imagery. Mockup demonstration birds and locked states are not used as game data.

GameLevelButton keeps its original initialization and getters, then replaces the old presentation with a rounded gradient card, embedded bold day text, proportionally fitted portrait, medal and lock. Bronze, silver, gold and gold-star states are driven by the original LevelRewards constants. Locked cards retain isEnabled=false and the original click guard. Their portraits and labels now remain fully opaque; the padlock alone indicates the locked state. The legacy locked timeline frame and black color transform are skipped so the chosen per-day portrait is not replaced or reset. Native hover and pressed fills avoid restoring old timeline art.

LevelSelectScreen composes a separate background, wood board, title plate, masked five-column grid, Main Menu button and draggable/wheel scrollbar. Three rows fit in the viewport; five rows contain all 25 days. Scrolling is clamped, uses the content overflow, and wheel input is limited to the card viewport. Stage listeners and active dragging are cleaned up on disposal. The widescreen framework skips its legacy extension for this full-width screen.

The build, native menu artwork, weapon registration and original effect checks passed. Live inspection confirmed saved medals and locks and scrolling between the first and last rows. No progression rules, level XML or saved reward data were edited.

Sources: `remaster/scripts/com/getoffmyroof/screens/LevelSelectScreen.as`, `remaster/scripts/com/getoffmyroof/ui/GameLevelButton.as`, and the screen-layout exception in AScreen. The concept remains in `remaster/design/level-selection/`.

Final browser verification: the grid displays all three visible rows without clipped borders, scrolling reaches Day 25, clicking locked Day 15 stays on selection, and Main Menu / Play round-trip works. Screenshot: level-selection-installed.jpg.

Portrait stability follow-up: nested portrait MovieClips are stopped recursively, selecting IdleAnimationStart when available, so embedded animation parts remain in a complete idle pose. Locked portraits retain full opacity and their existing lock badges.

Approved locked-state treatment: locked portraits now use a solid #4A2B18 color transform at full opacity, with gold padlocks. Unlocked portraits retain their original colors. Idle-pose freezing and all existing unlock guards remain in place.

Next-day guidance: the first unlocked day without a completed LevelRewards entry receives an inset gold border and a slow border-only pulse. Selection uses the same original unlock flag and saved completion data. The viewport centers that row where possible on entry. Scrolling remains user-controlled afterward. If all days are completed, no highlight is shown. The PLAY NEXT ribbon was removed at user request, restoring the portrait to its normal size.

Garden presentation pass: replaced the full wooden board and house backdrop with a native vector yard matching the gameplay sky, shrubs, garden wall and lawn. Level cards remain opaque and readable over a light shade, while the existing header and navigation retain the cream/wood theme. Five reusable clouds drift slowly and 38 grass tufts sway using the existing screen update, with capped deltas and no added listeners or particle allocations. Unlocks, rewards, card positions and scrolling are unchanged.

Final garden verification: all 15 visible cards render correctly, including the highlighted Day 14 and locked silhouettes. Level cards opt out of hover shadows to avoid filter/mask rendering issues; shared enlargement and color feedback remain enabled. Screenshot: level-selection-garden.jpg.

User reverted the garden presentation. Restored the previous full wooden board and main-menu scenery backdrop; removed cloud/grass animation. The card rendering fixes (stopped legacy timeline and no hover shadow inside the scroll mask) remain.

Card transparency root-cause fix: shared hover feedback captured the alpha component of the color transform during the staggered entrance fade. Its overwrite tween could also cancel that fade, preserving zero/partial opacity. GameButton now completes interrupted entrance visibility (kills the prior tween and sets alpha=1) before saving normal colors. HOVER_QA=1 dispatches rollover/rollout on every card immediately after creation and checks opacity after two seconds. Browser result: 25/25 fully opaque. Screenshot: card-opacity-regression.jpg. Release build and asset checks passed.
