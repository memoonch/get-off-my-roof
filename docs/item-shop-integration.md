# Item shop remaster

ItemShopScreen now uses a tool-shed board with three category tabs, nine weapon cards per page, points balance and selected weapon preview. All catalog items are visible, including owned/equipped labels. Selection uses a gold outline; owned items use green borders. Shared GameButton hover and press feedback applies to new controls. The preview fades in on selection.

Unowned items call the original ShopEvent handler, preserving original affordability checks, confirmation, point deductions, inventory addition and local saving. Owned items route to PlayerSetupScreen for the existing equipment workflow. No new equipment or unlock rules are introduced. Native widescreen layout bypasses the legacy offset.

Release compilation and asset checks are required; in-game visual and purchase interaction verification remains pending.

Final readability pass: larger card icon wells, a check inside the gold Equipped badge, double gold selected-card outline, separate stat chips and clearer Equip in Player Setup action text.
