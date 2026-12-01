# Graphite UI

A standalone, themeable Luau interface library for UI prototypes, component showcases and authorized Roblox client interfaces. Graphite V8 includes animated controls, searchable navigation, draggable priorities and built-in appearance settings.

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

To explore all components, open [GraphitePreview.lua](dist/GraphitePreview.lua) and run the complete standalone file in a compatible environment. It already includes the library and requires no external downloads. All showcase callbacks affect only temporary UI state.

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

Use colon syntax for section and window methods. The priority handle exposes `priority.Get()` and `priority.Reset()`; the progress handle uses `progress:Set(percent)`. Most interactive controls accept an optional `{Description = "Help text"}` table. See [the showcase source](src/showcase.luau) for additional working examples.

## Themes and automatic settings

Every window includes docked **Themes** and **Settings** tabs. Adding a tab named Themes or Settings returns the existing built-in tab.

- Themes: Graphite, Obsidian, Midnight, Amethyst, Neon Rain, Neo Tokyo, Matrix.
- Background patterns: Solid, Grid, Neon Rain, Neo Tokyo, Matrix.
- Custom accent and surface colors; background animation can be disabled independently.
- Settings / UI: scale from 0.25 to 1, restore size, change toggle bind, animation speed, animation toggle, and confirmed unload (Kill Hub).
- Mouse and touch dragging, responsive navigation, and a circular reopen launcher. Small touch-only devices start at 0.5 scale when needed; extreme scaling may reduce readability and touch target size.

```lua
window:SetTheme("Midnight")
window:SetPattern("Grid")
window:SetAccentColor(Color3.fromRGB(125, 180, 255))
window:SetUIScale(0.85)
window:SetAnimations(true)
window:SetAnimationSpeed(1.25)
window:SetToggleKey(Enum.KeyCode.RightShift)
```

The native GUI patterns approximate the supplied CSS effects without a browser runtime. Their animation pauses while the window is hidden or animations are disabled.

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

Identical alerts group into a counter. Drag the title area to move the window and use the resize grip to resize it.

## Repository layout

| File | Purpose |
| --- | --- |
| [src/library.luau](src/library.luau) | Window, widgets, animation engine, search and UI settings |
| [src/themes.luau](src/themes.luau) | Palettes and procedural background patterns |
| [src/showcase.luau](src/showcase.luau) | Demonstration of the component API |
| [dist/GraphiteLibrary.lua](dist/GraphiteLibrary.lua) | Bundled reusable library |
| [dist/GraphitePreview.lua](dist/GraphitePreview.lua) | Bundled standalone showcase |
| [build.py](build.py) | Dependency-free Python bundler |

## Development

Edit the files in `src/`, then rebuild the distributions from the repository root with Python 3:

```sh
python build.py
python build.py --check
```

On Windows, `py build.py` is another option. Commit the source changes and regenerated distribution files together; do not edit generated files by hand.

The build check verifies bundle freshness, not live client behavior. See [TESTING.md](TESTING.md) for runtime verification.

## Credits and usage

See [CREDITS.md](CREDITS.md) for the original library attribution and supplied Uiverse pattern and component credits. The original library's redistribution license has not been established; verify permission before redistributing this derivative. The showcase is UI-only and does not modify gameplay or send gameplay-related remote events. Use the library in authorized environments.
