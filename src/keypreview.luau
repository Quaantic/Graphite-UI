-- UI-only demonstration. This public test key is NOT secure authorization.
return keySystem:Open({
    Title="Graphite UI",
    Subtitle="Enter your access key to continue.",
    Validate=function(key)
        task.wait(0.35)
        return key=="GRAPHITE-DEMO","Invalid key. Try GRAPHITE-DEMO for this preview."
    end,
    OnGetKey=function() return "Preview key: GRAPHITE-DEMO" end,
    OnSuccess=function() print("[Graphite] Key UI preview accepted.") end,
})
