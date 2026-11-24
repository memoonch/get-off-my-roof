# Game over and shared button feedback

LevelFailedScreen now presents a centered wood-and-cream board, a roof-overrun emblem, clear score/combo/time rows, a primary Try Again action and secondary Level Selection, Item Shop and Main Menu actions. Header, emblem, rows and buttons reveal in sequence. Existing BaseLevelOverScreen score tally and retry/navigation handlers remain intact. The legacy children remain hidden and linked. All reveal tweens are killed on disposal.

GameButton now provides independent shared mouse feedback, including subclasses that override the original rollover methods: 103.5% centered hover enlargement, warmer color, raised shadow, and 98% pressed scale. It restores the original transform, color and filters on removal. Disabled buttons remain inactive. GameUIButton's old additive bounce is removed to prevent conflicting animations. Pause buttons keep their dedicated matching feedback and opt out of the shared version. This covers main menu, level selection, result screens, inherited shop/options/dialog buttons, mute and tutorial controls.

RESULTS_QA=failure creates an isolated failure preview with saving disabled. The release contains no QA trigger.

Browser verification: game over appeared correctly with score rows and all actions, Main Menu returned to the remastered menu, shared hover enlargement/color appeared on Options, and the Options open/close round-trip worked. Screenshot: game-over-installed.jpg. Release build and menu/weapon/effect checks passed.
