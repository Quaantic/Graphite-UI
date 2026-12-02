-- UI-only demonstration. GRAPHITE-DEMO is not real authorization.
return keySystem:Open({
    Title = "Graphite UI",
    Subtitle = "Key system preview",
    Description = "Use GRAPHITE-DEMO to try the success state.",
    Changelog = {
        {Version = "1.3.0", Date = "Example release", Changes = {"Executor label in Player", "Separated release history", "Automatic vertical scrolling"}},
        {Version = "1.2.0", Changes = {"Three-panel interface", "Custom header image", "Centered controls", "Compact loading card", "Animated accent border", "Floating reopen button"}},
        {Version = "1.1.0", Changes = {"Input focus effects", "Notification stacking", "Responsive layout"}},
    },
    Validate = function(key)
        task.wait(0.35)
        return key == "GRAPHITE-DEMO", "Invalid key. Try GRAPHITE-DEMO."
    end,
    OnGetKey = function() return "Preview key: GRAPHITE-DEMO" end,
    OnDiscord = function() return "Discord action preview." end,
    OnLoad = function(report)
        report(0.5, "Preparing preview...")
        task.wait(0.2)
        report(1, "Ready")
    end,
    OnSuccess = function() print("[Graphite] Key UI preview accepted.") end,
})
