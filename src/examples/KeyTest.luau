-- Standalone key UI test. All keys, callbacks and provider buttons are simulated.
-- Set TEST_PROVIDER_BUTTONS to true to exercise the alternative provider layout.
local TEST_PROVIDER_BUTTONS = false
local releases = {
    {Version = "Test 1.4.0", Date = "Example release", Changes = {"Executor label", "Player information", "Version separator", "Changelog scroll", "Wrapped long release notes are included to test automatic canvas resizing."}},
    {Version = "Test 1.3.0", Changes = {"Validate callback", "Invalid-key state", "Loading progress", "Loading error"}},
    {Version = "Test 1.2.0", Changes = {"OnGetKey callback", "OnDiscord callback", "OnProvider callback", "Disabled provider"}},
    {Version = "Test 1.1.0", Changes = {"Open / Close / SetOpen", "Floating reopen button", "Blur transition", "OnCancel callback"}},
    {Version = "Test 1.0.0", Changes = {"ShowUpdateLog", "Custom colors", "Notification feedback", "Responsive compact layout"}},
}
local failLoading = false
local options = {
    Id = "GraphiteKeyTest",
    Title = "Graphite UI", Subtitle = "Key system tests",
    Heading = "Validate / Loading test",
    Description = "GRAPHITE-DEMO: success. GRAPHITE-ERROR: load error.",
    Placeholder = "Enter test key", StatusText = "Ready for validation test.",
    Accent = Color3.fromRGB(255, 160, 80),
    ShowUserInfo = true, ShowChangelog = true, ShowLauncher = true,
    ChangelogSeparators = true, Changelog = releases,
    Animations = true, AnimationSpeed = 1, BlurSize = 56, StrongBlur = true,
    ToggleKeys = {Enum.KeyCode.RightShift, Enum.KeyCode.RightControl},
    Notifications = {Position = "BottomRight", Duration = 4},
    Validate = function(key)
        task.wait(0.35)
        failLoading = key == "GRAPHITE-ERROR"
        if key == "GRAPHITE-THROW" then error("Simulated validation error") end
        return key == "GRAPHITE-DEMO" or failLoading, "Invalid demo key."
    end,
    OnLoad = function(report)
        report(0.1, "Loading test / 10%")
        task.wait(0.2)
        report(0.5, "Loading test / 50%")
        task.wait(0.2)
        if failLoading then return false, "Simulated loading failure. Try GRAPHITE-DEMO." end
        report(1, "Loading test / 100%")
        task.wait(0.2)
        return true
    end,
    OnGetKey = function() return "Test key: GRAPHITE-DEMO" end,
    OnDiscord = function() return "OnDiscord callback test" end,
    OnCancel = function() print("[Graphite Test] OnCancel") end,
    OnSuccess = function()
        print("[Graphite Test] OnSuccess")
        keySystem:ShowUpdateLog(releases)
    end,
}
if TEST_PROVIDER_BUTTONS then
    options.Providers = {
        {Id = "test1", Label = "Provider 1", Available = true},
        {Id = "test2", Label = "Provider 2", Available = true},
        {Id = "test3", Label = "Provider 3", Available = false, Reason = "Disabled provider test"},
    }
    options.OnProvider = function(provider) return "OnProvider test: " .. provider.Label end
end
local handle = keySystem:Open(options)
-- Public lifecycle tests (dot syntax): handle.Close(), handle.Open(),
-- handle.SetOpen(false), handle.SetOpen(true), handle.IsOpen(), handle.Destroy().
-- Update log accepts both release tables and plain strings.
return handle
