# Manual client checklist

- Open preview, switch tabs quickly, collapse and expand sections, minimize/reopen during transitions.
- Search: icon alignment, query, arrows, Enter, Escape, selected-result scrolling.
- Toggle via title, empty row area and thumb. Test the separate help button.
- Repeat the same alert three times and verify x3 and refreshed expiration.
- Drag window by top title, resize, drag near viewport edges.
- Settings: change normalized size to 0, 0.5 and 1 (actual 0.25, 0.60, 0.95); restore (desktop actual 0.90); capture a new keyboard bind, then cancel a capture with Escape.
- On portrait and landscape mobile test viewport fitting, horizontal tab scrolling, vertical page scrolling, touch slider, dropdown and priority drag, and reopening using the round icon.
- Priority: drag the right grip; verify rank and order update on drop without an Apply button.
- Apply every theme and pattern, change accent and tint, toggle background motion, hide and reopen; look for lag or stale colors.
- Toggle animations off and back on, then adjust speed. Test hover, press, dropdown, tabs, search and priority transitions.
- Kill Hub: cancel once, then confirm; only the UI should be destroyed.

These are manual checks, not assertions that they have passed.

## Updated source refactor and key UI

- Run python build.py --check; two libraries and two standalone examples must match the source.
- Run the main preview and exercise all controls, Themes, Settings, saved configurations and notifications.
- Run the key preview on desktop; check that four Player rows fit without clipping, and that unknown runtime displays a fallback.
- Pass Executor = "Preview runtime" and check the display override. No new network calls should occur for this field.
- Add ten long changelog releases and verify scroll wheel, touch scrolling, last release visibility, text wrapping and dividers. Test ChangelogSeparators = false and ShowChangelog = false.
- Check ShowUpdateLog with both a plain string and release tables; check close and reopen behavior.
- Test invalid key, GRAPHITE-DEMO, loading callbacks, closing during validation, repeated opening, and Destroy cleanup.
- Test small/mobile viewports. Side cards are intentionally hidden by the original compact mode.

The source split preserves the uploaded MainLib code exactly apart from generated header/newline normalization. Luau compilation and live GUI rendering require a Roblox/Luau environment; freshness alone is not a runtime test.

## Theme idle and scale regression checks

- Select Neon Rain, Matrix, Aurora and Pulse Grid. Inspect window.patternConnection: it must be nil while minimized, ScreenGui.Enabled=false, fully offscreen, unfocused, background intensity zero, animations off or pattern motion off; it should reconnect on reopening/reenabling with focus. Verify static Grid/Dot Grid/Carbon/Solid never subscribe. Test rapid switching, resize, and destroy while hidden.
- In MainPreview use Window / Pattern pause / resume and check the callback output. Profile idle CPU in the Roblox client; no measured savings are claimed until tested.
- New desktop window: actual scale 0.90. Small touch-only screen: retain 0.50 fallback. Settings slider endpoints 0/1 map to actual 0.25/0.95; restore uses the initial scale. SetUIScale(0) and SetUIScale(1) clamp. Existing stored scale 1 clamps to 0.95; valid stored scales are unchanged. Confirm normal resize, maximize, drag and reopen.

## Media components

- Test valid, missing and inaccessible artwork, replace image, filter gallery, pagination, single/multiple selection, selected-only filtering, SetItems and narrow layout.
- Confirm gallery card count remains bounded by PageSize, with no heartbeat allocated by Media.
- Test Viewport.Set/Clear with a local primitive/model and confirm no source instance is reparented.
- Verify the optional VBL visual preview exits before requiring GraphiteLibrary when PlaceId differs from 73956553001240. It is a UI-only example, not a game integration.
