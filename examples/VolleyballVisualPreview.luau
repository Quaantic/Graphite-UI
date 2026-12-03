-- UI-only Volleyball Legends catalog preview; strict place gate before initialization.
if game.PlaceId ~= 73956553001240 then
    return
end

-- Install the published GraphiteLibrary as a local ModuleScript next to this LocalScript.
local library = require(script.Parent:WaitForChild("GraphiteLibrary"))
local window = library:CreateWindow({
    Title = "Quantium Hub", Subtitle = "Volleyball Legends | Visual preview",
    Id = "QuantiumVBLVisualPreview", Mark = library.Symbols.Layers,
    OpenOnLoad = true, InitialSize = Vector2.new(850, 530), SaveSettings = false,
    AutoExecuteOnTeleport = false, AutoRejoin = false,
})
local tab = window:AddTab("Visuals", library.Symbols.Layers, {Columns = 1})
local catalog = {
    {"Score FX", {
        {Id="supernova", Title="Supernova", Image="rbxassetid://126214477203907"},
        {Id="aurora", Title="Aurora", Image="rbxassetid://135232516173269"},
        {Id="blackhole", Title="Black Hole", Image="rbxassetid://135478978344528"},
        {Id="rainbow", Title="Rainbow", Image="rbxassetid://70732743793238"},
    }},
    {"Balls", {
        {Id="diamond", Title="Diamond", Image="rbxassetid://72671424188595"},
        {Id="galaxy", Title="Galaxy"},
        {Id="golden", Title="Golden", Image="rbxassetid://111460556839737"},
        {Id="phoenix", Title="Phoenix", Image="rbxassetid://92686123202297"},
    }},
    {"Cards", {
        {Id="aurora", Title="Aurora", Image="rbxassetid://128849320988549"},
        {Id="ocean", Title="Ocean", Image="rbxassetid://120384989396088"},
        {Id="rainbow", Title="Rainbow", Image="rbxassetid://116247134625012"},
        {Id="moonlight", Title="Moonlight", Image="rbxassetid://87528399416732"},
    }},
    {"Jerseys", {
        {Id="classic", Title="Classic"},
        {Id="pirate", Title="Pirate"},
        {Id="rainbow", Title="Rainbow"},
    }},
}
for _, category in ipairs(catalog) do
    local section = tab:AddSection(category[1])
    local preview = section:Image("Selected artwork", "", {Height = 110})
    local byId = {}
    for _, item in ipairs(category[2]) do byId[item.Id] = item end
    section:ImageGrid("Select preview", category[2], function(id)
        local item = id and byId[id]
        preview.Set(item and item.Image or "")
        if item then window:Notify({Title = "Preview selected", Text = item.Title}) end
    end, {Columns = 3, PageSize = 6})
end
window:Select(tab)
return window
