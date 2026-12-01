# Graphite UI · V8

Standalone, visual-only Luau UI library and component preview. The demo changes only its own controls and temporary UI state. It does not modify gameplay, send remote events, fetch third-party scripts, or require Roblox Studio setup. Use it in an authorized, compatible Roblox client environment.

## Start here

- `dist/GraphitePreview.lua`: complete ready-to-run preview; no other file or GitHub account needed.
- `dist/GraphiteLibrary.lua`: reusable bundled library returning `Library`.
- `src/library.luau`: core widgets, drag/resize, settings, notifications, search and animation engine.
- `src/themes.luau`: palette presets and native window-local pattern implementations.
- `src/showcase.luau`: example controls only; receives a local `library` from the builder.
- `build.py`: bundles the two distributable files without any external dependencies.

## Automatic library settings

`CreateWindow()` automatically creates **Themes** and **Settings** docked at the bottom. Settings has a **UI** section: UI size (0.25–1.00), Restore size, Change bind, Animations, Animation speed, and Kill Hub (confirmation before destroying only this UI). Reusing `AddTab("Settings")` or `AddTab("Themes")` returns the built-in tab. Drag the title area with mouse or touch. The window fits the viewport, switches to one column on touch-only devices, and starts at scale 0.5 on touch-only devices with a short viewport dimension below 480 pixels; otherwise it starts at 1. Use the circular launcher to reopen on touch devices. Extreme 0.25 scaling can make text and touch targets small. The animation driver interpolates each property independently on Heartbeat, preventing unrelated effects from cancelling one another.

## Themes

Seven palettes: Graphite, Obsidian, Midnight, Amethyst, Neon Rain, Neo Tokyo and Matrix. Choose Solid, Grid, Neon Rain, Neo Tokyo or Matrix independently. Native Roblox GUI effects approximate the supplied CSS patterns (no browser backdrop-filter or CSS runtime). Background animation is capped at about 24 updates per second, pauses while the window is hidden or animations are disabled, and is disconnected when the UI is destroyed. Patterns are confined to the window. Custom accent and surface tint controls are included.

## Rebuild after editing

Install Python 3. In a terminal opened in this folder:

```sh
python build.py
python build.py --check
```

Windows users can also use `py build.py`. Edit files in `src/`, not the generated `dist/` files. Commit the sources and both rebuilt files together. The check verifies bundle freshness; it does not execute Luau or test Roblox behavior.

## GitHub setup (browser, no command line required)

1. Sign into https://github.com and open https://github.com/new.
2. Name your repository `GraphiteUI`. Start with a **private** repository. Create it without a generated README, license or gitignore.
3. Extract this ZIP. Inside the extracted `GraphiteUI` folder, upload its contents (including the `src` and `dist` directories, `build.py`, `README.md`, `CREDITS.md`, and `TESTING.md`) to your repository using the empty repository's upload link or **Add file → Upload files**. Preserve the folder structure. Commit the files. If hidden files cannot be uploaded, recreate `.gitignore` separately or omit it.
4. To test the preview, open `dist/GraphitePreview.lua`, click **Raw**, and save/copy the entire file into your compatible client environment. For a private repository, download while signed in; do not put account tokens in the script.
5. To make updates, edit `src/` locally, run the two Python commands above, upload changed sources and `dist/` files, then commit. GitHub stores version history. You can also clone the repository with GitHub Desktop, edit locally and push changes.

If you have permission to distribute the original library, you can choose to make your repository public and share the built preview using its GitHub Raw link. A raw URL typically looks like `https://raw.githubusercontent.com/YOUR_USERNAME/GraphiteUI/main/dist/GraphitePreview.lua`; replace the username and branch with your actual values. Do not publish a third-party library without checking its license. The original uploaded library's redistribution license has not been established. The included Uiverse adaptations retain their supplied credits; see CREDITS.md.

Official guidance: https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository and https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository

## Minimal library API example

The bundled library returns a table. Once it is loaded into a local variable `library` in your authorized Luau environment, create a window as follows:

```lua
local window = library:CreateWindow({Title = "My UI", Animations = true})
local tab = window:AddTab("Example", library.Symbols.Controls)
local section = tab:AddSection("Preview")
section:Button("Demo action", "Test", function()
    window:Notify({Title = "Success", Text = "UI preview only", Kind = "Success"})
end)
```

Themes and Settings are provided automatically. See `src/showcase.luau` for a complete API example.

## Validation status

Build consistency is verified. No Roblox client is available here, so actual rendering, touch behavior, input handling, animation smoothness and performance remain unverified. Use TESTING.md for a client-side checklist.
