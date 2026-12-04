type NotificationPosition = "TopLeft" | "TopCenter" | "TopRight" | "BottomLeft" | "BottomCenter" | "BottomRight"

type NotificationSettings = {
    Position: NotificationPosition?,
    Offset: Vector2?,
    Width: number?,
    Gap: number?,
    MaxVisible: number?,
    Duration: number?,
    Icon: string?,
    Dismissible: boolean?,
}

type WindowOptions = {
    Parent: PlayerGui?,
    Title: string?,
    Subtitle: string?,
    Mark: string?,
    Logo: string?,
    LogoShape: ("Circle" | "Rounded")?,
    LogoCornerRadius: number?,
    Id: string?,
    OpenOnLoad: boolean?,
    ToggleKeys: {Enum.KeyCode}?,
    Theme: {[string]: Color3}?,
    DefaultTheme: string?,
    AppearanceInThemes: boolean?,
    CustomThemes: boolean?,
    ConfigurationControls: boolean?,
    DisplayControls: boolean?,
    TextColors: {
        Primary: Color3?, Muted: Color3?, Heading: Color3?, Section: Color3?,
        Navigation: Color3?, NavigationActive: Color3?, Button: Color3?,
        Input: Color3?, Placeholder: Color3?, NotificationTitle: Color3?, NotificationBody: Color3?,
    }?,
    Font: Enum.Font?,
    TextScale: number?,
    CornerRadius: number?,
    InitialSize: Vector2?,
    MinSize: Vector2?,
    MaxSize: Vector2?,
    Resizable: boolean?,
    WindowPosition: UDim2?,
    DisplayOrder: number?,
    LauncherText: string?,
    LauncherImage: string?,
    LauncherShape: ("Circle" | "Rounded")?,
    LauncherCornerRadius: number?,
    Animations: boolean?,
    AnimationSpeed: number?,
    Notifications: NotificationSettings?,
    SaveSettings: boolean?,
    SettingsFolder: string?,
    SettingsId: string?,
    SettingsStorage: {Read: (string) -> string?, Write: (string, string) -> boolean?}?,
    ShowLauncher: boolean?,
    AutoHide: boolean?,
    CompactText: boolean?,
    AutoExecuteOnTeleport: boolean?,
    AutoRejoin: boolean?,
    TeleportScript: string?,
}

type NotificationOptions = {
    Kind: string?,
    Title: string?,
    Text: string,
    Duration: number?,
    Icon: string?,
    Accent: Color3?,
    BackgroundColor: Color3?,
    TextColor: Color3?,
    Dismissible: boolean?,
}

type LabelOptions = { Color: Color3?, Accent: boolean?, RichText: boolean? }
type TabOptions = { Columns: number?, Dock: boolean? }
type ControlOptions = { Description: string?, Variant: string?, SaveKey: string?, AllowEmpty: boolean?, Placeholder: string? }
type SectionOptions = { Collapsible: boolean?, Collapsed: boolean? }
type ListEntry = { title: string, action: Action, subtitle: string?, glyph: string? }

-- Public SetUIScale uses actual scale; the settings slider uses a normalized range.
local UI_SCALE_MIN, UI_SCALE_DEFAULT, UI_SCALE_MAX = 0.25, 0.90, 0.95
local function sliderToUIScale(value: number): number
    return UI_SCALE_MIN + bounded(value, 0.93, 0, 1) * (UI_SCALE_MAX - UI_SCALE_MIN)
end
local function uiScaleToSlider(value: number): number
    return math.clamp((value - UI_SCALE_MIN) / (UI_SCALE_MAX - UI_SCALE_MIN), 0, 1)
end

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section


