# 21. Sample layouts, light and dark themes, and device pairing

Status: Accepted

## Context

The playground (`adr/0020-sample-playground.md`) was laid out for a 1280×800 desktop window and scaled to fit, so on a phone everything shrank to about a third of its size. It had one light theme. Player 2 could only be another window on the same machine, found through files in `user://`, which Android and iOS cannot start.

## Decision

- **Size by points, not a fixed canvas.** `Main.gd` sets the window's `content_scale_size` to the window size divided by a UI scale: the screen scale on macOS, iOS and Wayland, DPI / 96 on Windows, DPI / 160 on Android, or `--ui-scale=<n>`. HiDPI is on, the window opens at its project size in points rather than pixels, and the scale is recomputed when the window moves to a screen with another DPI. Text keeps its real size and the layout reflows. The P2P match switches back to a fixed 1152×648 canvas while it runs. On phones the shell stays inside the display's safe area.
- **Three layouts from the same components.** `ui/shell.gd` picks one from the window width in points:
  - Wide (1100 or more): sidebar, page and Activity column.
  - Medium (720 to 1100): the Activity panel moves into a `BottomSheet`.
  - Compact (under 720): the sidebar moves into a `Drawer`, the mission page uses tighter margins and a foldable code panel, and the current step's main action moves into a dock at the bottom of the page.

  Nodes are reparented, not duplicated, so their state survives a resize.
- **Light and dark themes from one palette.** `ui/theme/palette.gd` holds both colour sets. `build_theme.gd` writes `playground_light.tres` and `playground_dark.tres`. The `Appearance` autoload swaps the root window's theme (System, Light or Dark, saved in `user://`, `--theme=light|dark` for screenshots), and components that draw with palette colours join the `themed` group to redraw. `build_theme.gd` also saves every SVG in `ui/icons/` as a `DPITexture` `.tres`, which rasterizes at the screen's scale instead of being stretched; scenes and themes use those (`.import` files are not committed, so the importer setting cannot carry this). Button icons are white SVGs tinted by the theme's icon colours. The few theme icons that cannot be tinted (check boxes, arrows) have dark copies in `ui/icons/dark/`.
- **Pair devices through EOS.** The `Pairing` autoload opens a two-member lobby in its own bucket with a random 6-digit code as a searchable attribute. The other device searches for the code and joins. Each side then learns the other's product user id, display name and current mission from member attributes, and the joining device becomes Player 2. Same-machine windows still use the file link, and pairing works between any two devices that sign in to the same product.

## Consequences

- One set of component scenes serves desktop, tablet and phone.
- The pairing lobby counts towards the player's lobbies while it is open, and the Activity panel shows its calls. Activity is not shared between paired devices, only between windows on one machine.
- Every component that draws with palette colours must join the `themed` group, or it keeps the old theme's colours until it redraws.
- There is no project theme (`gui/theme/custom`): Godot loads it before a fresh checkout's fonts are imported, which fails. Controls under a `CanvasLayer` do not inherit the window's theme, so their top control calls `Appearance.follow_theme()`.
- Real-device checks (touch, the on-screen keyboard, safe areas, DPI) need an Android or iOS build. The verification harness covers the layouts with a phone-sized virtual display.
