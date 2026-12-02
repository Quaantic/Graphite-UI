-- From Uiverse.io by Cybercom682 - https://uiverse.io/Cybercom682/empty-wolverine-58
-- MIT License, Copyright (c) Cybercom682
-- UI Library / Graphite V12: standalone, visual-only preview.
-- Inline single-select / multi-select dropdowns and two-column component lab.
-- Visual inspiration: https://uiverse.io/adamgiebl/wise-moth-35 (adamgiebl)
-- Native Luau styling; no CSS or third-party code downloaded.
-- Controls change only this interface and temporary example values.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")

local defaultTheme = {
    background = Color3.fromRGB(22, 22, 23),
    rail = Color3.fromRGB(17, 17, 18),
    card = Color3.fromRGB(28, 28, 30),
    control = Color3.fromRGB(38, 38, 40),
    line = Color3.fromRGB(75, 75, 78),
    text = Color3.fromRGB(244, 245, 247),
    muted = Color3.fromRGB(167, 174, 185),
    accent = Color3.fromRGB(255, 160, 80),
    accentSurface = Color3.fromRGB(45, 36, 31),
    ink = Color3.fromRGB(31, 22, 16),
}

local windowStyles = setmetatable({}, { __mode = "k" })

local function styleFor(parent: Instance)
    local gui = parent:IsA("ScreenGui") and parent or parent:FindFirstAncestorWhichIsA("ScreenGui")
    return gui and windowStyles[gui] or { theme = defaultTheme, textColors = { Primary = defaultTheme.text, Button = defaultTheme.text, Input = defaultTheme.text, Placeholder = defaultTheme.muted }, font = Enum.Font.GothamMedium, textScale = 1, cornerRadius = 12 }
end

local function bounded(value: number?, default: number, minimum: number, maximum: number): number
    if type(value) ~= "number" or value ~= value then return default end
    return math.clamp(value, minimum, maximum)
end

type Properties = { [string]: any }
type Action = () -> ()

local function create(className: string, parent: Instance, properties: Properties): any
    local object = Instance.new(className) :: any
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end

local function round(parent: Instance, radius: number)
    local style = styleFor(parent)
    local corner = create("UICorner", parent, { CornerRadius = UDim.new(0, math.round(radius * style.cornerRadius / 12)) })
    if style.corners then
        style.corners[corner] = radius
        corner.Destroying:Once(function() style.corners[corner] = nil end)
    end
    return corner
end

-- Neutral multipliers keep all gradients compatible with custom theme colors.
local function polish(parent: Instance, top: number?, bottom: number?)
    local gradient = create("UIGradient", parent, {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(top or 1, top or 1, top or 1)),
            ColorSequenceKeypoint.new(0.58, Color3.new(0.94, 0.94, 0.94)),
            ColorSequenceKeypoint.new(1, Color3.new(bottom or 0.82, bottom or 0.82, bottom or 0.82)),
        }),
    })
    return gradient
end

local function outline(parent: Instance)
    local stroke = create("UIStroke", parent, { Color = styleFor(parent).theme.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.22 })
    polish(stroke, 1, 0.48)
    return stroke
end

local function surface(parent: Instance)
    polish(parent, 1, 0.84)
    return outline(parent)
end

local uiFontNames = {"Default", "Builder Sans", "Gotham", "Source Sans", "Arial", "Nunito", "Roboto Mono"}
local uiFonts = {
    ["Builder Sans"] = {regular = Enum.Font.BuilderSans, strong = Enum.Font.BuilderSansBold},
    Gotham = {regular = Enum.Font.GothamMedium, strong = Enum.Font.GothamBold},
    ["Source Sans"] = {regular = Enum.Font.SourceSans, strong = Enum.Font.SourceSansBold},
    Arial = {regular = Enum.Font.Arial, strong = Enum.Font.ArialBold},
    Nunito = {regular = Enum.Font.Nunito, strong = Enum.Font.Nunito},
    ["Roboto Mono"] = {regular = Enum.Font.RobotoMono, strong = Enum.Font.RobotoMono},
}

local function fontForRole(style, role: string)
    local selected = uiFonts[style.fontChoice or "Default"]
    if selected then return role == "Bold" and selected.strong or selected.regular end
    if role == "Bold" then return Enum.Font.GothamBold end
    if role == "Medium" then return Enum.Font.GothamMedium end
    return style.font
end

local function text(parent: Instance, className: string, value: string, size: number, props: Properties?)
    local style = styleFor(parent)
    local properties: Properties = {
        Text = value,
        TextSize = math.round(size * style.textScale),
        Font = style.font,
        TextColor3 = style.textColors.Primary,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }
    for key, setting in pairs(props or {}) do properties[key] = setting end
    local explicit = props and props.Font
    local role
    if not explicit then
        role = "Body"
    elseif explicit == Enum.Font.GothamBold then
        role = "Bold"
    elseif explicit == Enum.Font.GothamMedium then
        role = "Medium"
    end
    if role then properties.Font = fontForRole(style, role) end
    local object = create(className, parent, properties)
    if role then object:SetAttribute("GraphiteFontRole", role) end
    return object
end

local function frame(parent: Instance, color: Color3, props: Properties?)
    local properties: Properties = { BackgroundColor3 = color, BorderSizePixel = 0 }
    for key, setting in pairs(props or {}) do properties[key] = setting end
    return create("Frame", parent, properties)
end

local function scrollingFrame(parent: Instance, properties: Properties)
    properties.ScrollBarImageColor3 = styleFor(parent).theme.line
    return create("ScrollingFrame", parent, properties)
end

