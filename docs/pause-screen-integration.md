# Pause screen integration

PauseScreen now uses a centered wood-and-cream panel with a full-stage dimmer, bold embedded text, a prominent Resume action, a balanced secondary button grid and a P-to-resume hint. The panel slides in and buttons reveal in sequence. Hover and pressed colors provide immediate feedback. All transition tweens are killed on disposal.

The original pause/resume event, keyboard P handling, Options screen, and restart/exit confirmation handlers are preserved. The linked legacy controls remain alive and hidden. AScreen skips its legacy widescreen adjustment for this overlay.

Browser verification: P opened the new overlay; timer and a flying vinyl record stayed fixed across observations; Resume closed the overlay and gameplay/timer advanced again. Screenshot: pause-screen-installed.jpg. Release build and menu, weapon and effect checks passed.

Button feedback refinement: all six buttons animate to 104% scale around their centers with a brighter gold fill and a soft raised shadow on hover. Pressed state scales to 98% with a darker fill and slight downward movement. Roll-out restores the normal size, color and position. Transitions take 140 ms; hovering during entrance cancels that button's reveal tween cleanly.
