# Graphite UI

**Created and developed by `im_zenoir` & `gu1fzz`.**

[Library creators, resource credits and attributions](CREDITS.md)

A standalone, themeable Luau interface library for UI prototypes, component showcases and authorized Roblox client interfaces. Graphite includes animated controls, searchable navigation, draggable priorities and built-in appearance settings.

## Quick start

The bundled library is [dist/GraphiteLibrary.lua](dist/GraphiteLibrary.lua). It returns a library table. For an authorized client environment that supports HTTP loading and `loadstring`, use:

```lua
local library = assert(loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Quaantic/Graphite-UI/main/dist/GraphiteLibrary.lua"
)))()

local window = library:CreateWindow({
    Title = "My Interface",
    Subtitle = "Component preview",
    Id = "MyInterface",
    Mark = library.Symbols.Layers,
    OpenOnLoad = true,
    ToggleKeys = {Enum.KeyCode.RightShift},
    InitialSize = Vector2.new(850, 530),
    Animations = true,
    AnimationSpeed = 1,
})

local tab = window:AddTab("Home", library.Symbols.Overview)
local section = tab:AddSection("Examples")

section:Button("Test notification", "Show", function()
    window:Notify({
        Kind = "Success",
        Title = "Success",
        Text = "Hello from Graphite UI!",
        Duration = 4,
    })
end)

window:Select(tab)
```

Only load remote code you trust and have reviewed. The URL follows the main branch; pin a reviewed commit for reproducible builds. If your environment does not support this loader, load the bundled file locally using your environment's supported mechanism. The library requires Roblox client GUI APIs and a local PlayerGui. The built-in Themes and Settings tabs are created automatically.

To explore all components, open [MainPreview.luau](examples/MainPreview.luau) and run the complete standalone file in a compatible environment. It already includes the library and requires no external downloads. All showcase callbacks affect only temporary UI state.

## Standalone component tests

- [MainPreview.luau](examples/MainPreview.luau): complete standalone UI test. Component tabs use literal API names: Button, Toggle, Dropdown, MultiDropdown, Slider, Input, ColorPicker, Priority, Progress, Notifications, Window, Search, Configuration and Icons. Includes Get/Set, dropdown mutation, themes, window methods and isolated in-memory configuration tests. Built-in Themes and Settings remain available.
- [KeyPreview.luau](examples/KeyPreview.luau): standalone key UI tests. Use GRAPHITE-DEMO for success, GRAPHITE-ERROR for a simulated loading failure, GRAPHITE-THROW for a simulated validator exception, and any other value for invalid-key feedback. The success callback opens a structured update log. Edit TEST_PROVIDER_BUTTONS in src/examples/KeyTest.luau and rebuild to test the alternative provider layout.

Both examples already contain the necessary library; no external downloads are needed. Edit src/examples/ rather than generated examples/. Session automation options are not exercised by these tests. The old preview paths under dist/ have been removed.

## Icons

Graphite includes 67 native glyphs. Use icon names (case, spaces and hyphens are normalized), or `library.Symbols`. Existing names remain compatible. `library.IconNames` lists all canonical names.

```lua
window:AddTab("Collection", library.Symbols.Inventory)
window:AddTab("Challenges", "trophy")
window:AddTab("Explore", "map")
window:Notify({Kind="Info", Title="Icon example", Text="Ready", Icon="star"})
```

Available names: `alert`, `bolt`, `bookmark`, `box`, `calendar`, `cards`, `cart`, `chart`, `chat`, `check`, `chevron`, `clock`, `close`, `code`, `coin`, `compass`, `controls`, `crown`, `download`, `eye`, `file`, `flag`, `flame`, `folder`, `gamepad`, `gift`, `heart`, `info`, `inventory`, `key`, `layers`, `leaf`, `link`, `list`, `lock`, `mail`, `map`, `minus`, `monitor`, `notice`, `overview`, `palette`, `pause`, `phone`, `pin`, `play`, `plus`, `priority`, `resize`, `search`, `settings`, `shield`, `shop`, `sidebar`, `sort`, `sparkles`, `sprout`, `star`, `swords`, `target`, `teleport`, `terminal`, `trophy`, `upload`, `user`, `users`, `webhook`.

The showcase's **Icons** tab previews any glyph in a notification. No external icon service is required.

## Components

Create tabs with `window:AddTab(name, icon, options)` and sections with `tab:AddSection(title, options)`. The optional tab configuration supports `Columns = 1` or `2`; section options include `Collapsible` and `Collapsed`.

```lua
local controls = window:AddTab("Controls", library.Symbols.Controls)
local section = controls:AddSection("Preferences")

section:Label("Change the example values below.")

section:Toggle("Show hints", true, function(enabled)
    print(enabled)
end)

section:Dropdown("Profile", {"Balanced", "Compact", "Detailed"},
    "Balanced", function(value)
        print(value)
    end)

local selection = section:MultiDropdown("Components",
    {"Interface", "Animations", "Appearance"},
    {"Interface"}, function(values)
        print(table.concat(values, ", "))
    end)

section:Slider("Intensity", 0, 100, 1, 50, function(value)
    print(value)
end)

section:Input("Display name", "", function(value)
    print(value)
end)

section:ColorPicker("Accent", Color3.fromRGB(255, 167, 94), function(color)
    window:SetAccentColor(color)
end)

local progress = section:Progress("Completion", 40)
section:Button("Update progress", "Test", function()
    progress:Set(75)
end)

local priority = section:Priority("Order",
    {"Interface", "Animations", "Appearance"}, function(order)
        print(table.concat(order, " > "))
    end)

section:Button("Reset order", "Reset", function()
    priority.Reset()
end)
```

| Component | Signature |
| --- | --- |
| Label | `Label(text, options?)` |
| Button | `Button(title, caption, callback, options?)` |
| Toggle | `Toggle(title, initial, callback, options?)` |
| Dropdown | `Dropdown(title, values, initial, callback, options?)` |
| MultiDropdown | `MultiDropdown(title, values, initialValues, callback, options?)` |
| Slider | `Slider(title, min, max, step, initial, callback, options?)` |
| Input | `Input(title, initial, callback, options?)` |
| ColorPicker | `ColorPicker(title, initialColor, callback, options?)` |
| Priority | `Priority(title, items, callback)` |
| Progress | `Progress(title, initialPercent)` |

Use colon syntax for section and window methods. The priority handle exposes `priority.Get()` and `priority.Reset()`; the progress handle uses `progress:Set(percent)`. Most interactive controls accept an optional `{Description = "Help text"}` table. See [the editable component test source](src/examples/MainTest.luau) for additional working examples.

## Themes and automatic settings

Every window includes docked **Themes** and **Settings** tabs. Adding a tab named Themes or Settings returns the existing built-in tab.

- Background patterns: Solid, Aurora, Starfield, Prism, Tidal, Ember, Dunes, Pulse Grid, Neon Rain, Neo Tokyo, Matrix, Grid, Dot Grid and Carbon. Use SetPattern to choose a background while preserving the selected theme colors.
- Adjustable glass strength reveals patterns through cards and controls. Solid stays opaque.
- Custom accent and surface colors live in Settings / Appearance. Background motion can be disabled independently.
- Matching color palettes remain available through `SetPalette(name)` (Graphite, Obsidian, Midnight, Amethyst, Neon Rain, Neo Tokyo, Matrix).
- Settings / UI: normalized size slider from 0 to 1 (actual scale 0.25 to 0.95), default actual scale 0.90, restore size, change toggle bind, animation speed, animation toggle, and confirmed unload (Kill Hub).
- Mouse and touch dragging, responsive navigation, and a circular reopen launcher. Small touch-only devices start at 0.5 scale when needed; extreme scaling may reduce readability and touch target size.

```lua
window:SetTheme("Aurora") -- theme preset (colors and matching background)
window:SetGlassStrength(0.85)
window:SetPalette("Midnight") -- optional independent palette
window:SetPattern("Grid")
window:SetAccentColor(Color3.fromRGB(125, 180, 255))
window:SetUIScale(0.85)
window:SetAnimations(true)
window:SetAnimationSpeed(1.25)
window:SetToggleKey(Enum.KeyCode.RightShift)
```

The native GUI patterns approximate the supplied CSS effects without a browser runtime. Animated backgrounds disconnect their Heartbeat driver while the window is hidden, disabled, outside the viewport, unfocused, or background motion/animations are disabled. They keep the last rendered frame and resume when visible and enabled again. Decorative background updates are capped at roughly 30 FPS; control animation speed is unchanged. Static patterns have no Heartbeat driver.

`window:SetUIScale(value)` still accepts actual scale, now clamped to 0.25–0.95. The Settings slider maps 0–1 linearly to that interval (default 0.90 actual ≈ 0.93 on the slider). Restore size uses the initial desktop scale 0.90 or the existing small-mobile fallback 0.50. Saved actual scales are preserved within the new bounds; values above 0.95 are clamped.

## Notifications and navigation

```lua
window:Notify({
    Kind = "Info", -- Success, Info, Warning, Error
    Title = "Preview",
    Text = "This is a sample notification.",
    Duration = 4, -- 0 for a persistent alert
})

window:SetNotificationPosition("BottomRight")
window:Search() -- also available with Ctrl + K
window:SetOpen(false) -- minimize; launcher reopens the UI
```

Identical alerts group into a counter. Drag the title area to move the window, drag the circular launcher to reposition it, and use the resize grip to resize the window.

## Optional key screen

The separate [GraphiteKeySystem.lua](dist/GraphiteKeySystem.lua) returns an optional UI module. It includes its own compatible styling, icons and animation engine from the updated KeyLib source. The fixed centered modal includes a full-screen dimmer, an owned 3D-world blur effect, animated border and focus glow, touch-friendly scaling, key input and validation feedback. Roblox blur does not blur other ScreenGui interfaces. Close hides the key modal and may show its reopen launcher; use the returned handle's Destroy() for full cleanup. Closing during validation ignores the pending result. The main interface should be created only in the success callback.

```lua
local KeySystem = assert(loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Quaantic/Graphite-UI/main/dist/GraphiteKeySystem.lua"
)))()

KeySystem:Open({
    Title = "Graphite Access",
    Validate = function(key)
        -- UI-only demonstration; never use this as real access control.
        return key == "GRAPHITE-DEMO", "Invalid demo key."
    end,
    OnGetKey = function()
        return "Demo key: GRAPHITE-DEMO"
    end,
    OnDiscord = function()
        return "Configure your Discord action here."
    end,
    OnSuccess = function()
        print("Preview accepted")
        -- Create your authorized application UI here.
    end,
})
```

The standalone [KeyPreview.luau](examples/KeyPreview.luau) uses the public test key `GRAPHITE-DEMO`. The Get Key and Discord buttons invoke optional callbacks `OnGetKey` and `OnDiscord`; no provider or invite is hardcoded. The default access accent is Graphite orange; override `Accent = Color3.fromRGB(...)` if desired. For a production application, supply your own server-backed validator and enforce authorization on the server for protected operations. The client UI is not a security boundary. No credentials or private keys belong in public client code.

## Repository layout

```text
src/
  main/
    core/         Primitives, types, motion
    assets/       Native glyphs
    appearance/   Themes, backgrounds, appearance setters
    config/       Settings storage
    window/       Constructor, lifecycle, session, navigation
    components/   Controls, selectors, notifications and tooltips
    Library.luau  Public API and automatic settings tabs
  key/
    core/         Key UI primitives and animation
    assets/       Icons, access-specific glyphs
    components/   Styling, notifications, player and changelog
    KeySystem.luau
    UpdateLog.luau
  examples/       Editable MainTest and KeyTest sources
  manifest.json   Ordered build inputs
examples/         Two generated standalone component tests
dist/             Two reusable standalone libraries
docs/             Key system configuration guide
build.py          Dependency-free build and freshness check
```

Each source fragment is assembled in manifest order into one lexical scope. Fragments are not independently loadable Roblox ModuleScripts; use the files in dist/ for standalone execution or local ModuleScript installation. The two bundles deliberately retain their separate primitive implementations from the supplied sources, avoiding a styling regression caused by forcing them into a shared implementation.

## Development

Edit the files in `src/`, then rebuild the distributions from the repository root with Python 3:

```sh
python build.py
python build.py --check
```

On Windows, `py build.py` is another option. Commit the source changes and regenerated libraries/examples together; do not edit generated files by hand.

The build check verifies bundle freshness, not live client behavior. See [TESTING.md](TESTING.md) for runtime verification.

## Credits and usage

See [CREDITS.md](CREDITS.md) for the original library attribution and supplied Uiverse pattern and component credits. The original library's redistribution license has not been established; verify permission before redistributing this derivative. The showcase is UI-only and does not modify gameplay or send gameplay-related remote events. Use the library in authorized environments.


## Provider buttons in the key screen

Pass `Providers` and `OnProvider` to `KeySystem:Open` to replace the optional Get Key/Discord row with up to three Graphite-native provider buttons:

```lua
Providers = {
    {Id="workink", Label="Work.ink", Available=true},
    {Id="lootlabs", Label="LootLabs", Available=false, Reason="Not configured"},
    {Id="linkvertise", Label="Linkvertise", Available=false, Reason="Not configured"},
},
OnProvider = function(provider)
    -- Supply your application's action; this UI does not hold provider credentials.
    return provider.Label
end,
```

Existing callers that omit `Providers` keep their existing Get Key/Discord callbacks. Availability is presentation only; validate completion and license issuance on the application server.

## Updated player panel and changelog

The Player card includes user ID, input device, executor/runtime label and opening time. The label is optional (`Executor = "Preview runtime"`); otherwise the UI tries locally available name getters and falls back to Unknown or Roblox Studio. It is informational only, not stored, transmitted, or used for authorization.

Changelog accepts an ordered array of releases, each with Version, optional Date and Changes. A divider appears between versions by default; set ChangelogSeparators = false to hide dividers. Entries wrap and the vertical canvas grows automatically. See [the Key System guide](docs/KeySystem.md) for a full example, callbacks and lifecycle.

### Optional appearance workspace

Set `AppearanceInThemes = true`, `CustomThemes = true` and optionally `DefaultTheme = "Amethyst"` in `CreateWindow`. Named themes use their own per-account/shared catalog and only load appearance fields; session settings, saved component values and gameplay callbacks are not loaded by a custom theme. All built-in presets and background choices remain available.


## Media components

Native Graphite image controls support Roblox asset IDs and Roblox thumbnail URLs. No external HTTP image fetcher is included.

```lua
local picture = section:Image("Image", "rbxthumb://type=AvatarHeadShot&id=1&w=150&h=150", {Height = 130})
picture.Set("rbxassetid://123") -- substitute an accessible image asset ID
local gallery = section:ImageGrid("Gallery", {
    {Id = "a", Title = "Image A", Image = "rbxthumb://type=AvatarHeadShot&id=1&w=150&h=150"},
    {Id = "b", Title = "Image B", Subtitle = "Example"},
}, function(ids) print(table.concat(ids, ", ")) end, {Multiple = true, PageSize = 6, Columns = 3})
gallery.Set({"a"})
gallery.SetSearch("Image")
gallery.SetSelectedOnly(false)
gallery.Clear()
```

ImageGrid uses reusable cards and pagination (3–24 entries per page), search, responsive columns, optional multiple selection and selected-only filtering. Its Get/Set use a single ID or nil in single mode, and an array of IDs in multiple mode. SetItems preserves matching selections; SetPage clamps to available pages. Selection does not equip anything or contact a server. Images that are empty or inaccessible show a text fallback. Viewport accepts a caller-supplied Model or BasePart and clones it into a static WorldModel; no per-frame loop is required.

The standard MainPreview includes a Media tab. The optional examples/VolleyballVisualPreview.luau is a UI-only catalog demonstration based on a subset of supplied artwork identifiers; install GraphiteLibrary as a sibling ModuleScript. Its PlaceId guard runs before requiring the library, so it exits outside 73956553001240. It does not install a game hook, change equipment, modify flags, share player data or integrate a licensing loader. Asset availability is not guaranteed.
