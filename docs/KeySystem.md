# Graphite Key System

The key module controls presentation, not licensing. Use dist/GraphiteKeySystem.lua as a local ModuleScript called GraphiteKeySystem and require it from a LocalScript. For a UI-only demonstration, run the complete examples/KeyPreview.luau on a Roblox client.

## Configuration

```lua
local KeySystem = require(script.Parent.GraphiteKeySystem)
local releases = {
    {Version = "1.3.0", Date = "2026-12-02", Changes = {"New Player panel", "Version separators"}},
    {Version = "1.2.0", Changes = {"Improved animation", "New loading card"}},
}
local handle = KeySystem:Open({
    Id = "MyAccess",
    Title = "Graphite UI",
    Subtitle = "Key system preview",
    Description = "Use GRAPHITE-DEMO to test.",
    Accent = Color3.fromRGB(255, 160, 80),
    ShowUserInfo = true,
    ShowChangelog = true,
    ChangelogSeparators = true,
    Changelog = releases,
    Validate = function(key)
        return key == "GRAPHITE-DEMO", "Invalid demonstration key."
    end,
    OnGetKey = function() return "Preview key: GRAPHITE-DEMO" end,
    OnDiscord = function() return "Discord preview" end,
    OnLoad = function(report)
        report(0.5, "Preparing...")
        task.wait(0.2)
        report(1, "Ready")
    end,
    OnSuccess = function() print("Accepted") end,
    OnCancel = function() print("Closed") end,
})
-- handle.SetOpen(false)
-- handle.Open()
-- handle.Destroy()
-- KeySystem:ShowUpdateLog(releases)
```

## Options

| Option | Meaning |
| --- | --- |
| Title, Subtitle, Heading, Description, Placeholder, StatusText | Text customization |
| Logo, LogoShape, LogoCornerRadius, LauncherImage | Optional images and logo geometry |
| Theme, Accent, TextColors, Font, CornerRadius | Appearance |
| Animations, AnimationSpeed, BlurSize, StrongBlur | Animation and blur |
| ShowUserInfo, ShowChangelog, ShowLauncher | Panel visibility |
| Executor | Optional informational runtime name override |
| Changelog | Ordered releases, newest first if supplied in that order |
| ChangelogSeparators | Default true; set false to hide release dividers |
| ToggleKeys | Keyboard reopen/close keys |
| Validate(key) | Required callback returning boolean and optional message |
| OnLoad(report) | Optional loading callback; report(progress 0–1, message) |
| OnSuccess(), OnCancel() | Completion / cancellation |
| OnGetKey(), OnDiscord() | Optional UI actions returning status text |
| Providers, OnProvider(provider) | Optional provider button configuration |
| Notifications | Notification appearance and position |

The Player panel detects the runtime label locally if supported; it never collects or transmits that label. Narrow screens use the existing compact layout, which hides side cards. ShowUpdateLog also accepts the legacy string format or the structured releases array. The UI preview accepts GRAPHITE-DEMO solely for testing presentation. Real licenses must be validated and enforced by an application server.

## Maintenance

Edit src/key/components/PlayerAndChangelog.luau for player/changelog rendering, src/key/KeySystem.luau for the key modal, and src/examples/KeyTest.luau for the demonstration. Run python build.py and python build.py --check.

`ShowUpdateLog(releases, options)` and `ShowUpdating(options)` support the same `Logo`, `Theme`, `Accent`, `CornerRadius` and `Animations` presentation settings. Both return a cleanup function; no validation or authorization behavior is changed.
