-- UI-only demonstration. This public test key is NOT secure authorization.
return keySystem:Open({
    Title="Graphite UI",
    Subtitle="ACCESS CONTROL  /  KEY SYSTEM",
    Validate=function(key)
        task.wait(0.35)
        return key=="GRAPHITE-DEMO","Invalid key. Try GRAPHITE-DEMO for this preview."
    end,
    OnGetKey=function() return "Preview key: GRAPHITE-DEMO" end,
    OnDiscord=function() return "Discord action preview — no invite configured." end,
    OnSuccess=function() print("[Graphite] Key UI preview accepted.") end,
})
