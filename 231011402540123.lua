--[[ 
    POWERHUB MOBILE - V4.0 (MOUNT HUB REWORK)
    - MOVED: Mount Hub is now inside Teleport Tab (Top Position).
    - CHANGED: Manual Execute Button (Select first, then click Execute).
    - FIXED: Dropdown Scroll & ZIndex issues.
]]

if not getgenv then
    getgenv = function() return _G end
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Camera = Workspace.CurrentCamera

-- ==========================================
-- CONFIG & DATABASE MOUNT (EDIT DISINI)
-- ==========================================
getgenv().PowerHubConfig = {
    LineColor = Color3.fromRGB(115, 85, 255),
    AccentColor = Color3.fromRGB(255, 110, 110),
    CardColor = Color3.fromRGB(30, 30, 35),
}

-- ==========================================
-- CONFIG & DATABASE MOUNT (EDIT DISINI)
-- ==========================================
getgenv().PowerHubConfig = {
    LineColor = Color3.fromRGB(115, 85, 255),
    AccentColor = Color3.fromRGB(255, 110, 110),
    CardColor = Color3.fromRGB(30, 30, 35),
}

-- [[ DAFTAR SCRIPT MOUNT (DATABASE EXTERNAL) ]] --
local MountDatabaseURL = "https://raw.githubusercontent.com/power-datebase/database-mount/refs/heads/main/mount-list.lua"

local MountList = {} -- Tabel kosong default jika link gagal

local success, result = pcall(function()
    -- Mengambil data dari link dan mengubahnya menjadi tabel Lua
    return loadstring(game:HttpGet(MountDatabaseURL))()
end)

if success and type(result) == "table" then
    MountList = result
    print("PowerHub: Database Mount berhasil dimuat!")
else
    warn("PowerHub: Gagal memuat Database Mount! Menggunakan fallback.")
    -- Fallback jika link mati/error, agar script tidak rusak
    MountList = {
        {Name = "Error Loading DB", Link = ""},
        {Name = "Infinite Yield (Backup)", Link = "https://raw.githubusercontent.com/power-datebase/database-mount/refs/heads/main/mount-list.lua"}
    }
end

-- ==========================================
-- 1. INTRO
-- ==========================================
local function PlayIntroAnimation()
    local IntroGui = Instance.new("ScreenGui")
    IntroGui.Name = "PowerHub_Intro"
    IntroGui.Parent = CoreGui 
    if not IntroGui.Parent then IntroGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
    IntroGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local IntroFrame = Instance.new("Frame")
    IntroFrame.Name = "IntroFrame"
    IntroFrame.Parent = IntroGui
    IntroFrame.BackgroundTransparency = 1
    IntroFrame.Size = UDim2.new(1, 0, 1, 0)
    IntroFrame.ZIndex = 999 

    local IntroLogo = Instance.new("ImageLabel")
    IntroLogo.Parent = IntroFrame
    IntroLogo.BackgroundTransparency = 1
    IntroLogo.AnchorPoint = Vector2.new(0.5, 0.5)
    IntroLogo.Position = UDim2.new(0.5, 0, 0.4, 0)
    IntroLogo.Size = UDim2.new(0, 0, 0, 0) 
    IntroLogo.Image = "rbxassetid://108565816615158" 
    IntroLogo.ScaleType = Enum.ScaleType.Fit

    local Corner = Instance.new("UICorner") Corner.CornerRadius = UDim.new(1,0) Corner.Parent = IntroLogo
    local Stroke = Instance.new("UIStroke") Stroke.Parent = IntroLogo Stroke.Thickness = 4

    local IntroText = Instance.new("TextLabel")
    IntroText.Parent = IntroFrame
    IntroText.BackgroundTransparency = 1
    IntroText.AnchorPoint = Vector2.new(0.5, 0)
    IntroText.Position = UDim2.new(0.5, 0, 0.4, 80)
    IntroText.Size = UDim2.new(0, 200, 0, 30)
    IntroText.Font = Enum.Font.GothamBlack
    IntroText.Text = "POWERHUB V.0"
    IntroText.TextColor3 = getgenv().PowerHubConfig.LineColor
    IntroText.TextSize = 24
    IntroText.TextTransparency = 1 

    task.spawn(function()
        local t = 0
        while IntroGui.Parent do
            t = t + 0.05
            local r = 0.4 + 0.4 * math.sin(t)
            local mixedColor = Color3.new(r, 0.2, 1)
            Stroke.Color = mixedColor
            IntroText.TextColor3 = mixedColor
            task.wait(0.03)
        end
    end)

    TweenService:Create(IntroLogo, TweenInfo.new(1.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {Size = UDim2.new(0, 140, 0, 140)}):Play()
    task.wait(1.0)
    TweenService:Create(IntroText, TweenInfo.new(0.8), {TextTransparency = 0}):Play()
    task.wait(4.5) 
    TweenService:Create(IntroLogo, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)}):Play()
    TweenService:Create(IntroText, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
    task.wait(0.6)
    IntroGui:Destroy()
end

PlayIntroAnimation()

-- ==========================================
-- 2. SETUP UI UTAMA
-- ==========================================
local function getParent()
    local success, result = pcall(function() return CoreGui end)
    if success then return result else return LocalPlayer:WaitForChild("PlayerGui") end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PowerHub v1.0"
ScreenGui.Parent = getParent()
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local ActiveTabBtn = nil 
local UIStroke, TopLine, SideLine, FloatingStroke, ConfirmStroke
local MainImgStroke, ProfileStroke 
local TabButtons = {} 
local DropdownStrokes = {}

-- FLOATING BUTTON
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Name = "FloatingButton"
FloatingBtn.Parent = ScreenGui
FloatingBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
FloatingBtn.Position = UDim2.new(0.5, -30, 0.1, 0) 
FloatingBtn.Size = UDim2.new(0, 60, 0, 60)
FloatingBtn.Font = Enum.Font.GothamBold
FloatingBtn.Text = ""
FloatingBtn.Visible = false
FloatingBtn.ClipsDescendants = true

local FloatingImage = Instance.new("ImageLabel")
FloatingImage.Parent = FloatingBtn
FloatingImage.BackgroundTransparency = 1
FloatingImage.AnchorPoint = Vector2.new(0.5, 0.5)
FloatingImage.Position = UDim2.new(0.5, 0, 0.5, 0)
FloatingImage.Size = UDim2.new(0.9, 0, 0.9, 0)
FloatingImage.Image = "rbxassetid://108565816615158"
FloatingImage.ScaleType = Enum.ScaleType.Fit
local ImageCorner = Instance.new("UICorner") ImageCorner.CornerRadius = UDim.new(1, 0) ImageCorner.Parent = FloatingImage
local FloatingCorner = Instance.new("UICorner") FloatingCorner.CornerRadius = UDim.new(1, 0) FloatingCorner.Parent = FloatingBtn
FloatingStroke = Instance.new("UIStroke") FloatingStroke.Parent = FloatingBtn FloatingStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border FloatingStroke.Color = getgenv().PowerHubConfig.LineColor FloatingStroke.Thickness = 3

-- MAIN FRAME
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0) 
MainFrame.BackgroundTransparency = 0.15 
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -150) 
MainFrame.Size = UDim2.new(0, 450, 0, 300) 
MainFrame.ClipsDescendants = true

local UICorner = Instance.new("UICorner") UICorner.CornerRadius = UDim.new(0, 12) UICorner.Parent = MainFrame
UIStroke = Instance.new("UIStroke") UIStroke.Parent = MainFrame UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border UIStroke.Color = getgenv().PowerHubConfig.LineColor UIStroke.Thickness = 3

-- TOP BAR
local TopBarHeight = 40
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
TopBar.BackgroundTransparency = 0.5
TopBar.BorderSizePixel = 0
TopBar.Size = UDim2.new(1, 0, 0, TopBarHeight)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Parent = TopBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.Size = UDim2.new(0, 200, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "PowerHub v4.0"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

task.spawn(function()
    local t = 0
    while TitleLabel.Parent do
        t = t + 0.05
        local r = 0.5 + 0.5 * math.sin(t)
        if not TitleLabel.Parent then break end
        TitleLabel.TextColor3 = Color3.new(r, 0.3, 1)
        task.wait(0.05)
    end
end)

local CloseButton = Instance.new("TextButton")
CloseButton.Parent = TopBar
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
CloseButton.Size = UDim2.new(0, 25, 0, 25)
CloseButton.Position = UDim2.new(1, -35, 0.5, -12.5)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 14
local CloseCorner = Instance.new("UICorner") CloseCorner.CornerRadius = UDim.new(0, 6) CloseCorner.Parent = CloseButton

local MiniButton = Instance.new("TextButton")
MiniButton.Parent = TopBar
MiniButton.BackgroundColor3 = Color3.fromRGB(255, 170, 0)
MiniButton.Size = UDim2.new(0, 25, 0, 25)
MiniButton.Position = UDim2.new(1, -70, 0.5, -12.5)
MiniButton.Font = Enum.Font.GothamBold
MiniButton.Text = "-"
MiniButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MiniButton.TextSize = 18
local MiniCorner = Instance.new("UICorner") MiniCorner.CornerRadius = UDim.new(0, 6) MiniCorner.Parent = MiniButton

TopLine = Instance.new("Frame")
TopLine.Parent = MainFrame
TopLine.BorderSizePixel = 0
TopLine.Position = UDim2.new(0, 0, 0, TopBarHeight)
TopLine.Size = UDim2.new(1, 0, 0, 2)
TopLine.BackgroundColor3 = getgenv().PowerHubConfig.LineColor

local SidebarWidth = 120
local ContentStartY = TopBarHeight + 2

local SideBar = Instance.new("Frame")
SideBar.Parent = MainFrame
SideBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
SideBar.BackgroundTransparency = 0.5
SideBar.BorderSizePixel = 0
SideBar.Position = UDim2.new(0, 0, 0, ContentStartY)
SideBar.Size = UDim2.new(0, SidebarWidth, 1, -ContentStartY)

SideLine = Instance.new("Frame")
SideLine.Parent = MainFrame
SideLine.BorderSizePixel = 0
SideLine.Position = UDim2.new(0, SidebarWidth, 0, ContentStartY)
SideLine.Size = UDim2.new(0, 2, 1, -ContentStartY)
SideLine.BackgroundColor3 = getgenv().PowerHubConfig.LineColor

local PagesContainer = Instance.new("Frame")
PagesContainer.Name = "PagesContainer"
PagesContainer.Parent = MainFrame
PagesContainer.BackgroundTransparency = 1
PagesContainer.BorderSizePixel = 0
PagesContainer.Position = UDim2.new(0, SidebarWidth + 2, 0, ContentStartY)
PagesContainer.Size = UDim2.new(1, -(SidebarWidth + 2), 1, -ContentStartY)

-- CONFIRMATION FRAME
local ConfirmFrame = Instance.new("Frame")
ConfirmFrame.Parent = ScreenGui
ConfirmFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
ConfirmFrame.Position = UDim2.new(0.5, -100, 0.5, -50)
ConfirmFrame.Size = UDim2.new(0, 200, 0, 100)
ConfirmFrame.Visible = false
ConfirmFrame.ZIndex = 10
local ConfirmCorner = Instance.new("UICorner") ConfirmCorner.CornerRadius = UDim.new(0, 10) ConfirmCorner.Parent = ConfirmFrame
ConfirmStroke = Instance.new("UIStroke") ConfirmStroke.Parent = ConfirmFrame ConfirmStroke.Color = getgenv().PowerHubConfig.LineColor ConfirmStroke.Thickness = 2.5 ConfirmStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
local ConfirmText = Instance.new("TextLabel") ConfirmText.Parent = ConfirmFrame ConfirmText.BackgroundTransparency = 1 ConfirmText.Size = UDim2.new(1, 0, 0, 40) ConfirmText.Font = Enum.Font.GothamBold ConfirmText.Text = "Tutup Script?" ConfirmText.TextColor3 = Color3.fromRGB(255, 255, 255) ConfirmText.TextSize = 14
local YesBtn = Instance.new("TextButton") YesBtn.Parent = ConfirmFrame YesBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40) YesBtn.Position = UDim2.new(0, 15, 0, 50) YesBtn.Size = UDim2.new(0, 80, 0, 30) YesBtn.Font = Enum.Font.GothamBold YesBtn.Text = "YES" YesBtn.TextColor3 = Color3.fromRGB(255, 255, 255) YesBtn.TextSize = 12 local YesCorner = Instance.new("UICorner") YesCorner.CornerRadius = UDim.new(0, 6) YesCorner.Parent = YesBtn
local NoBtn = Instance.new("TextButton") NoBtn.Parent = ConfirmFrame NoBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60) NoBtn.Position = UDim2.new(1, -95, 0, 50) NoBtn.Size = UDim2.new(0, 80, 0, 30) NoBtn.Font = Enum.Font.GothamBold NoBtn.Text = "NO" NoBtn.TextColor3 = Color3.fromRGB(255, 255, 255) NoBtn.TextSize = 12 local NoCorner = Instance.new("UICorner") NoCorner.CornerRadius = UDim.new(0, 6) NoCorner.Parent = NoBtn

local function UpdateTheme(newColor)
    getgenv().PowerHubConfig.LineColor = newColor
    UIStroke.Color = newColor
    TopLine.BackgroundColor3 = newColor
    SideLine.BackgroundColor3 = newColor
    FloatingStroke.Color = newColor
    ConfirmStroke.Color = newColor
    if MainImgStroke then MainImgStroke.Color = newColor end 
    if ProfileStroke then ProfileStroke.Color = newColor end
    if ActiveTabBtn then ActiveTabBtn.TextColor3 = newColor end
    for _, stroke in pairs(DropdownStrokes) do
        stroke.Color = newColor
    end
end

-- ==========================================
-- TAB SYSTEM
-- ==========================================
local TabListLayout = Instance.new("UIListLayout")
TabListLayout.Parent = SideBar
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabListLayout.Padding = UDim.new(0, 5) 
local TabPadding = Instance.new("UIPadding")
TabPadding.Parent = SideBar
TabPadding.PaddingTop = UDim.new(0, 10)
TabPadding.PaddingLeft = UDim.new(0, 8)

local TabNames = {"Main", "Player", "Teleport", "Setting"}
local Tabs = {}

local function CreateTab(name)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = name .. "Btn"
    TabButton.Parent = SideBar
    TabButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    TabButton.Size = UDim2.new(1, -15, 0, 35) 
    TabButton.Font = Enum.Font.GothamBold
    TabButton.Text = "  " .. name
    TabButton.TextColor3 = Color3.fromRGB(150, 150, 150)
    TabButton.TextSize = 14
    TabButton.TextXAlignment = Enum.TextXAlignment.Left
    
    local BtnCorner = Instance.new("UICorner") BtnCorner.CornerRadius = UDim.new(0, 6) BtnCorner.Parent = TabButton
    
    local Page = Instance.new("ScrollingFrame")
    Page.Name = name .. "Page"
    Page.Parent = PagesContainer
    Page.BackgroundTransparency = 1
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.Visible = false
    Page.ScrollingDirection = Enum.ScrollingDirection.Y 
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.CanvasSize = UDim2.new(0, 0, 0, 0) 
    Page.ScrollBarThickness = 3 
    Page.ScrollBarImageColor3 = Color3.fromRGB(200, 200, 200)
    
    local PageLayout = Instance.new("UIListLayout")
    PageLayout.Parent = Page
    PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PageLayout.Padding = UDim.new(0, 10) 
    local PagePadding = Instance.new("UIPadding")
    PagePadding.Parent = Page
    PagePadding.PaddingTop = UDim.new(0, 10)
    PagePadding.PaddingLeft = UDim.new(0, 10)
    PagePadding.PaddingRight = UDim.new(0, 10)
    PagePadding.PaddingBottom = UDim.new(0, 10)
    
    Tabs[name] = {Button = TabButton, Page = Page}
    table.insert(TabButtons, TabButton)
    
    TabButton.MouseButton1Click:Connect(function()
        for _, tabData in pairs(Tabs) do
            tabData.Button.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            tabData.Button.TextColor3 = Color3.fromRGB(150, 150, 150)
            tabData.Page.Visible = false
        end
        ActiveTabBtn = TabButton
        TabButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        TabButton.TextColor3 = getgenv().PowerHubConfig.LineColor
        Page.Visible = true
    end)
end
for _, name in pairs(TabNames) do CreateTab(name) end
if Tabs["Main"] then ActiveTabBtn = Tabs["Main"].Button Tabs["Main"].Button.BackgroundColor3 = Color3.fromRGB(60, 60, 60) Tabs["Main"].Button.TextColor3 = getgenv().PowerHubConfig.LineColor Tabs["Main"].Page.Visible = true end

-- ==========================================
-- UI HELPER FUNCTIONS
-- ==========================================
local function CreateSection(pageName, title)
    if not Tabs[pageName] then return nil end
    local Page = Tabs[pageName].Page

    local SectionFrame = Instance.new("Frame")
    SectionFrame.Name = title.."Section"
    SectionFrame.Parent = Page
    SectionFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    SectionFrame.BackgroundTransparency = 0.5 
    SectionFrame.Size = UDim2.new(1, 0, 0, 0) 
    SectionFrame.AutomaticSize = Enum.AutomaticSize.Y
    local SectionCorner = Instance.new("UICorner") SectionCorner.CornerRadius = UDim.new(0, 8) SectionCorner.Parent = SectionFrame

    local SectionLabel = Instance.new("TextLabel")
    SectionLabel.Parent = SectionFrame
    SectionLabel.BackgroundTransparency = 1
    SectionLabel.Position = UDim2.new(0, 10, 0, 5)
    SectionLabel.Size = UDim2.new(1, -20, 0, 20)
    SectionLabel.Font = Enum.Font.GothamBold
    SectionLabel.Text = title
    SectionLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    SectionLabel.TextSize = 12
    SectionLabel.TextXAlignment = Enum.TextXAlignment.Left

    local Container = Instance.new("Frame")
    Container.Parent = SectionFrame
    Container.BackgroundTransparency = 1
    Container.Position = UDim2.new(0, 0, 0, 30)
    Container.Size = UDim2.new(1, 0, 0, 0)
    Container.AutomaticSize = Enum.AutomaticSize.Y

    local CLayout = Instance.new("UIListLayout")
    CLayout.Parent = Container
    CLayout.SortOrder = Enum.SortOrder.LayoutOrder
    CLayout.Padding = UDim.new(0, 5)
    local CPadding = Instance.new("UIPadding") CPadding.Parent = Container CPadding.PaddingLeft = UDim.new(0, 10) CPadding.PaddingRight = UDim.new(0, 10) CPadding.PaddingBottom = UDim.new(0, 10)

    return Container
end

-- Toggle Button
local function AddToggle(parent, text, callback)
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Parent = parent
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    ToggleBtn.Size = UDim2.new(1, 0, 0, 35) 
    ToggleBtn.Font = Enum.Font.GothamSemibold
    ToggleBtn.Text = "  " .. text
    ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleBtn.TextSize = 13
    ToggleBtn.TextXAlignment = Enum.TextXAlignment.Left
    
    local TCorner = Instance.new("UICorner") TCorner.CornerRadius = UDim.new(0, 8) TCorner.Parent = ToggleBtn
    
    local SwitchBg = Instance.new("Frame")
    SwitchBg.Name = "SwitchBg"
    SwitchBg.Parent = ToggleBtn
    SwitchBg.AnchorPoint = Vector2.new(1, 0.5)
    SwitchBg.Position = UDim2.new(1, -10, 0.5, 0)
    SwitchBg.Size = UDim2.new(0, 44, 0, 22) 
    SwitchBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30) 
    local SwitchCorner = Instance.new("UICorner") SwitchCorner.CornerRadius = UDim.new(1, 0) SwitchCorner.Parent = SwitchBg
    
    local SwitchStroke = Instance.new("UIStroke") 
    SwitchStroke.Parent = SwitchBg 
    SwitchStroke.Thickness = 1.5 
    SwitchStroke.Color = Color3.fromRGB(60, 60, 60)

    local Knob = Instance.new("Frame")
    Knob.Name = "Knob"
    Knob.Parent = SwitchBg
    Knob.AnchorPoint = Vector2.new(0, 0.5)
    Knob.Position = UDim2.new(0, 2, 0.5, 0) 
    Knob.Size = UDim2.new(0, 18, 0, 18) 
    Knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200) 
    local KnobCorner = Instance.new("UICorner") KnobCorner.CornerRadius = UDim.new(1, 0) KnobCorner.Parent = Knob
    
    local toggled = false
    
    ToggleBtn.MouseButton1Click:Connect(function()
        toggled = not toggled
        if callback then callback(toggled) end
        
        if toggled then
            TweenService:Create(SwitchBg, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundColor3 = getgenv().PowerHubConfig.LineColor}):Play()
            TweenService:Create(SwitchStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
            TweenService:Create(Knob, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(1, -20, 0.5, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
        else
            TweenService:Create(SwitchBg, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(30, 30, 30)}):Play()
            TweenService:Create(SwitchStroke, TweenInfo.new(0.3), {Transparency = 0}):Play()
            TweenService:Create(Knob, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = Color3.fromRGB(200, 200, 200)}):Play()
        end
    end)
end

-- Slider
local function AddSlider(parent, text, min, max, default, callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Parent = parent
    SliderFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    SliderFrame.Size = UDim2.new(1, 0, 0, 50) 
    local SFCorner = Instance.new("UICorner") SFCorner.CornerRadius = UDim.new(0, 8) SFCorner.Parent = SliderFrame

    local Label = Instance.new("TextLabel")
    Label.Parent = SliderFrame
    Label.BackgroundTransparency = 1
    Label.Position = UDim2.new(0, 10, 0, 5)
    Label.Size = UDim2.new(1, -20, 0, 20)
    Label.Font = Enum.Font.GothamSemibold
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Parent = SliderFrame
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Position = UDim2.new(1, -60, 0, 5)
    ValueLabel.Size = UDim2.new(0, 50, 0, 20)
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.Text = tostring(default)
    ValueLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    ValueLabel.TextSize = 13
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local SliderBar = Instance.new("Frame")
    SliderBar.Parent = SliderFrame
    SliderBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    SliderBar.Position = UDim2.new(0, 10, 0, 30)
    SliderBar.Size = UDim2.new(1, -20, 0, 6)
    local BarCorner = Instance.new("UICorner") BarCorner.CornerRadius = UDim.new(1, 0) BarCorner.Parent = SliderBar

    local FillBar = Instance.new("Frame")
    FillBar.Parent = SliderBar
    FillBar.BackgroundColor3 = getgenv().PowerHubConfig.LineColor
    FillBar.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    local FillCorner = Instance.new("UICorner") FillCorner.CornerRadius = UDim.new(1, 0) FillCorner.Parent = FillBar

    local SliderKnob = Instance.new("Frame")
    SliderKnob.Parent = SliderBar
    SliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    SliderKnob.Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0)
    SliderKnob.Size = UDim2.new(0, 14, 0, 14)
    SliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    local KnobCorner = Instance.new("UICorner") KnobCorner.CornerRadius = UDim.new(1, 0) KnobCorner.Parent = SliderKnob
    
    local isDragging = false

    local function UpdateSlider(input)
        local pos = input.Position.X
        local sliderPos = SliderBar.AbsolutePosition.X
        local sliderSize = SliderBar.AbsoluteSize.X
        local percent = math.clamp((pos - sliderPos) / sliderSize, 0, 1)
        
        local value = math.floor(min + (max - min) * percent)
        ValueLabel.Text = tostring(value)
        
        TweenService:Create(FillBar, TweenInfo.new(0.1), {Size = UDim2.new(percent, 0, 1, 0)}):Play()
        TweenService:Create(SliderKnob, TweenInfo.new(0.1), {Position = UDim2.new(percent, 0, 0.5, 0)}):Play()
        
        if callback then callback(value) end
    end

    SliderBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            UpdateSlider(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateSlider(input)
        end
    end)
end

-- Input Box
local function AddInputBox(parent, text, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Parent = parent
    Frame.BackgroundTransparency = 1
    Frame.Size = UDim2.new(1, 0, 0, 30)
    
    local Label = Instance.new("TextLabel")
    Label.Parent = Frame
    Label.BackgroundTransparency = 1
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.Font = Enum.Font.GothamSemibold
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local Box = Instance.new("TextBox")
    Box.Parent = Frame
    Box.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    Box.Position = UDim2.new(0.6, 0, 0.1, 0)
    Box.Size = UDim2.new(0.4, 0, 0.8, 0)
    Box.Font = Enum.Font.Gotham
    Box.Text = tostring(default)
    Box.TextColor3 = Color3.fromRGB(255, 255, 255)
    Box.TextSize = 12
    local BCorner = Instance.new("UICorner") BCorner.CornerRadius = UDim.new(0, 4) BCorner.Parent = Box

    Box.FocusLost:Connect(function()
        local num = tonumber(Box.Text)
        if num then
            callback(num)
        else
            Box.Text = tostring(default)
        end
    end)
end

-- Button
local function AddButton(parent, text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Parent = parent
    Btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    Btn.Size = UDim2.new(1, 0, 0, 30) 
    Btn.Font = Enum.Font.GothamSemibold
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 13 
    local C = Instance.new("UICorner") C.CornerRadius = UDim.new(0, 6) C.Parent = Btn
    Btn.MouseButton1Click:Connect(function()
        Btn.BackgroundColor3 = Color3.fromRGB(60, 200, 60)
        task.wait(0.1)
        Btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        if callback then callback() end
    end)
end

-- ===================================================
--  THEME DROPDOWN
-- ===================================================
local function AddThemeDropdown(parent, title, categories, callback)
    local Wrapper = Instance.new("Frame")
    Wrapper.Parent = parent
    Wrapper.BackgroundTransparency = 1
    Wrapper.Size = UDim2.new(1, 0, 0, 45) 
    Wrapper.ClipsDescendants = true 

    local Label = Instance.new("TextLabel")
    Label.Parent = Wrapper
    Label.BackgroundTransparency = 1
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.Size = UDim2.new(0.4, 0, 0, 45)
    Label.Font = Enum.Font.GothamSemibold
    Label.Text = title
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left

    local DropBtn = Instance.new("TextButton")
    DropBtn.Name = "DropdownButton"
    DropBtn.Parent = Wrapper
    DropBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    DropBtn.Position = UDim2.new(0.4, 0, 0, 8) 
    DropBtn.Size = UDim2.new(0.58, 0, 0, 30)
    DropBtn.Font = Enum.Font.Gotham
    DropBtn.Text = "Select Theme..."
    DropBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    DropBtn.TextSize = 12
    
    local DropCorner = Instance.new("UICorner") DropCorner.CornerRadius = UDim.new(0, 6) DropCorner.Parent = DropBtn
    local DropStroke = Instance.new("UIStroke") DropStroke.Parent = DropBtn DropStroke.Color = Color3.fromRGB(60,60,60) DropStroke.Thickness = 1

    local Arrow = Instance.new("ImageLabel")
    Arrow.Parent = DropBtn
    Arrow.BackgroundTransparency = 1
    Arrow.Position = UDim2.new(1, -25, 0.5, -6)
    Arrow.Size = UDim2.new(0, 12, 0, 12)
    Arrow.Image = "rbxassetid://6031091004"
    Arrow.ImageColor3 = Color3.fromRGB(150, 150, 150)

    local ListFrame = Instance.new("ScrollingFrame")
    ListFrame.Name = "ListFrame"
    ListFrame.Parent = Wrapper
    ListFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ListFrame.BackgroundTransparency = 0.5
    ListFrame.Position = UDim2.new(0.4, 0, 0, 45) 
    ListFrame.Size = UDim2.new(0.58, 0, 0, 150) 
    ListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    ListFrame.ScrollBarThickness = 2
    ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    ListFrame.Visible = true 
    
    local ListCorner = Instance.new("UICorner") ListCorner.CornerRadius = UDim.new(0, 6) ListCorner.Parent = ListFrame
    local ListStroke = Instance.new("UIStroke") ListStroke.Parent = ListFrame ListStroke.Color = getgenv().PowerHubConfig.LineColor ListStroke.Thickness = 1
    table.insert(DropdownStrokes, ListStroke)

    local ListLayout = Instance.new("UIListLayout")
    ListLayout.Parent = ListFrame
    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ListLayout.Padding = UDim.new(0, 5)
    local ListPad = Instance.new("UIPadding") ListPad.Parent = ListFrame ListPad.PaddingTop = UDim.new(0,5) ListPad.PaddingLeft = UDim.new(0,5) ListPad.PaddingRight = UDim.new(0,5) ListPad.PaddingBottom = UDim.new(0,5)

    local isOpen = false
    
    DropBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        
        if isOpen then
            TweenService:Create(Wrapper, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 200)}):Play() 
            TweenService:Create(Arrow, TweenInfo.new(0.2), {Rotation = 180}):Play()
            ListStroke.Color = getgenv().PowerHubConfig.LineColor 
        else
            TweenService:Create(Wrapper, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 45)}):Play()
            TweenService:Create(Arrow, TweenInfo.new(0.2), {Rotation = 0}):Play()
        end
    end)

    for categoryName, items in pairs(categories) do
        local CatHeader = Instance.new("TextLabel")
        CatHeader.Parent = ListFrame
        CatHeader.BackgroundTransparency = 1
        CatHeader.Size = UDim2.new(1, 0, 0, 20)
        CatHeader.Font = Enum.Font.GothamBlack
        CatHeader.Text = "  " .. string.upper(categoryName)
        CatHeader.TextColor3 = Color3.fromRGB(100, 100, 100)
        CatHeader.TextSize = 10
        CatHeader.TextXAlignment = Enum.TextXAlignment.Left

        for _, item in pairs(items) do
            local ItemBtn = Instance.new("TextButton")
            ItemBtn.Parent = ListFrame
            ItemBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            ItemBtn.Size = UDim2.new(1, 0, 0, 25)
            ItemBtn.Font = Enum.Font.GothamSemibold
            ItemBtn.Text = "   " .. item.Name
            ItemBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
            ItemBtn.TextSize = 12
            ItemBtn.TextXAlignment = Enum.TextXAlignment.Left
            
            local ItemCorner = Instance.new("UICorner") ItemCorner.CornerRadius = UDim.new(0, 4) ItemCorner.Parent = ItemBtn
            
            local ColorDot = Instance.new("Frame")
            ColorDot.Parent = ItemBtn
            ColorDot.AnchorPoint = Vector2.new(1, 0.5)
            ColorDot.Position = UDim2.new(1, -10, 0.5, 0)
            ColorDot.Size = UDim2.new(0, 14, 0, 14)
            ColorDot.BackgroundColor3 = item.Color
            local DotCorner = Instance.new("UICorner") DotCorner.CornerRadius = UDim.new(1,0) DotCorner.Parent = ColorDot
            
            ItemBtn.MouseButton1Click:Connect(function()
                isOpen = false
                TweenService:Create(Wrapper, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 45)}):Play()
                TweenService:Create(Arrow, TweenInfo.new(0.2), {Rotation = 0}):Play()
                DropBtn.Text = item.Name
                callback(item.Color)
            end)
        end
    end
end

-- ==========================================
-- ISI KONTEN (MAIN)
-- ==========================================

if Tabs["Main"] then
    local MainPage = Tabs["Main"].Page
    
    local WelcomeContainer = Instance.new("Frame")
    WelcomeContainer.Parent = MainPage
    WelcomeContainer.BackgroundTransparency = 1
    WelcomeContainer.Size = UDim2.new(1, 0, 0, 110) 
    
    local MainImage = Instance.new("ImageLabel")
    MainImage.Parent = WelcomeContainer
    MainImage.BackgroundTransparency = 1
    MainImage.AnchorPoint = Vector2.new(0.5, 0)
    MainImage.Position = UDim2.new(0.5, 0, 0, 5)
    MainImage.Size = UDim2.new(0, 75, 0, 75)
    MainImage.Image = "rbxassetid://108565816615158"
    MainImage.ScaleType = Enum.ScaleType.Fit
    local MC = Instance.new("UICorner") MC.CornerRadius = UDim.new(1,0) MC.Parent = MainImage
    MainImgStroke = Instance.new("UIStroke") MainImgStroke.Parent = MainImage MainImgStroke.Thickness = 2
    MainImgStroke.Color = getgenv().PowerHubConfig.LineColor
    
    local WelcomeText = Instance.new("TextLabel")
    WelcomeText.Parent = WelcomeContainer
    WelcomeText.BackgroundTransparency = 1
    WelcomeText.AnchorPoint = Vector2.new(0.5, 0)
    WelcomeText.Position = UDim2.new(0.5, 0, 0, 85)
    WelcomeText.Size = UDim2.new(1, 0, 0, 20)
    WelcomeText.Font = Enum.Font.GothamBold
    WelcomeText.Text = "Welcome To @PowerHUb"
    WelcomeText.TextColor3 = Color3.fromRGB(255, 255, 255)
    WelcomeText.TextSize = 15

    local ProfileFrame = Instance.new("Frame")
    ProfileFrame.Parent = MainPage
    ProfileFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ProfileFrame.Size = UDim2.new(1, 0, 0, 120) 
    
    local PCorner = Instance.new("UICorner") PCorner.CornerRadius = UDim.new(0, 8) PCorner.Parent = ProfileFrame
    ProfileStroke = Instance.new("UIStroke") ProfileStroke.Parent = ProfileFrame ProfileStroke.Thickness = 1.5 
    ProfileStroke.Color = getgenv().PowerHubConfig.LineColor
    
    local Photo = Instance.new("ImageLabel")
    Photo.Parent = ProfileFrame
    Photo.BackgroundTransparency = 1
    Photo.Position = UDim2.new(0, 12, 0, 12)
    Photo.Size = UDim2.new(0, 60, 0, 60)
    Photo.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
    local PhotoCorner = Instance.new("UICorner") PhotoCorner.CornerRadius = UDim.new(1, 0) PhotoCorner.Parent = Photo

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Parent = ProfileFrame
    NameLabel.BackgroundTransparency = 1
    NameLabel.Position = UDim2.new(0, 82, 0, 12)
    NameLabel.Size = UDim2.new(1, -90, 0, 20)
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.Text = LocalPlayer.DisplayName
    NameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    NameLabel.TextSize = 16
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left

    local UserLabel = Instance.new("TextLabel")
    UserLabel.Parent = ProfileFrame
    UserLabel.BackgroundTransparency = 1
    UserLabel.Position = UDim2.new(0, 82, 0, 32)
    UserLabel.Size = UDim2.new(1, -90, 0, 15)
    UserLabel.Font = Enum.Font.Gotham
    UserLabel.Text = "@" .. LocalPlayer.Name
    UserLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    UserLabel.TextSize = 12
    UserLabel.TextXAlignment = Enum.TextXAlignment.Left

    local Separator = Instance.new("Frame")
    Separator.Parent = ProfileFrame
    Separator.BorderSizePixel = 0
    Separator.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Separator.Position = UDim2.new(0, 10, 0, 80)
    Separator.Size = UDim2.new(1, -20, 0, 1)

    local InfoContainer = Instance.new("Frame")
    InfoContainer.Parent = ProfileFrame
    InfoContainer.BackgroundTransparency = 1
    InfoContainer.Position = UDim2.new(0, 10, 0, 85)
    InfoContainer.Size = UDim2.new(1, -20, 0, 30)

    local UI_Layout = Instance.new("UIListLayout")
    UI_Layout.Parent = InfoContainer
    UI_Layout.FillDirection = Enum.FillDirection.Horizontal
    UI_Layout.SortOrder = Enum.SortOrder.LayoutOrder
    UI_Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    UI_Layout.Padding = UDim.new(0, 15)

    local function CreateInfoText(text)
        local L = Instance.new("TextLabel")
        L.Parent = InfoContainer
        L.BackgroundTransparency = 1
        L.AutomaticSize = Enum.AutomaticSize.X
        L.Size = UDim2.new(0, 0, 1, 0)
        L.Font = Enum.Font.GothamBold
        L.Text = text
        L.TextColor3 = Color3.fromRGB(200, 200, 200)
        L.TextSize = 11
        return L
    end

    local membershipType = "Standard"
    if LocalPlayer.MembershipType == Enum.MembershipType.Premium then
        membershipType = "Premium"
    end

    CreateInfoText("ID: " .. LocalPlayer.UserId)
    CreateInfoText("|")
    CreateInfoText("Age: " .. LocalPlayer.AccountAge .. " Days")
    CreateInfoText("|")
    local MemLabel = CreateInfoText(membershipType)
    if membershipType == "Premium" then MemLabel.TextColor3 = Color3.fromRGB(255, 215, 0) end

    local LinkSection = CreateSection("Main", "Actions")
    AddButton(LinkSection, "Copy Profile Link", function()
        setclipboard("https://www.roblox.com/users/"..LocalPlayer.UserId.."/profile")
        StarterGui:SetCore("SendNotification", {Title="Success", Text="Link Copied!", Duration=2})
    end)

    local SecSection = CreateSection("Main", "System & Security")
    
    AddToggle(SecSection, "Anti-AFK (No Kick)", function(state)
        _antiAfk = state
        if state then
            StarterGui:SetCore("SendNotification", {Title="System", Text="Anti-AFK Enabled", Duration=2})
        end
    end)

    AddToggle(SecSection, "Safe Mode (Anti-Detect)", function(state)
        _safeMode = state
        if state then
            StarterGui:SetCore("SendNotification", {Title="System", Text="Safe Mode: Speed Capped", Duration=2})
        end
    end)

    AddButton(SecSection, "Low Graphics (FPS Boost)", function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 0
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("Terrain") then
                v.Material = Enum.Material.Plastic
                v.Reflectance = 0
                v.CastShadow = false
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
        end
        StarterGui:SetCore("SendNotification", {Title="System", Text="Low Graphics Applied!", Duration=2})
    end)
end

if Tabs["Player"] then
    local MoveSection = CreateSection("Player", "Movement Modifiers")
    
    AddInputBox(MoveSection, "Walk Speed", 16, function(val)
        _speed = val
    end)
    
    AddInputBox(MoveSection, "Jump Power", 50, function(val)
        _jump = val
    end)

    AddToggle(MoveSection, "Infinity Jump", function(state)
        _infJump = state
    end)

    local PhysSection = CreateSection("Player", "World Physics")

    AddToggle(PhysSection, "Walk on Water", function(state)
        _waterWalk = state
        if not _waterWalk then
            local Platform = workspace:FindFirstChild("WaterPlat")
            if Platform then Platform:Destroy() end
        end
    end)

    AddToggle(PhysSection, "Noclip (Wall)", function(state)
        _noclip = state
    end)

    local FlySection = CreateSection("Player", "Fly Settings")
    
    AddToggle(FlySection, "Fly Mode", function(state)
        _fly = state
        if not state and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local oldBP = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlyVelocity")
            local oldBG = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("FlyGyro")
            if oldBP then oldBP:Destroy() end
            if oldBG then oldBG:Destroy() end
        end
    end)

    AddSlider(FlySection, "Fly Speed", 10, 300, 50, function(val)
        _flySpeed = val
    end)
end

-- ==========================================
-- TELEPORT TAB (MOUNT HUB + TELEPORT)
-- ==========================================
if Tabs["Teleport"] then
    local TPPage = Tabs["Teleport"].Page

    -- ===================================
    -- 1. MOUNT HUB SECTION (TOP POSITION)
    -- ===================================
    local MountBox = Instance.new("Frame")
    MountBox.Parent = TPPage
    MountBox.BackgroundColor3 = getgenv().PowerHubConfig.CardColor
    MountBox.Size = UDim2.new(1, 0, 0, 115) 
    MountBox.ClipsDescendants = false 
    MountBox.ZIndex = 5 -- High priority over TP box
    local MBC = Instance.new("UICorner") MBC.CornerRadius = UDim.new(0, 10) MBC.Parent = MountBox
    
    local MBTitle = Instance.new("TextLabel")
    MBTitle.Parent = MountBox
    MBTitle.Text = "Mount / Script Hub"
    MBTitle.Font = Enum.Font.GothamBold
    MBTitle.TextSize = 13
    MBTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
    MBTitle.Size = UDim2.new(1, -20, 0, 25)
    MBTitle.Position = UDim2.new(0, 10, 0, 0)
    MBTitle.BackgroundTransparency = 1
    MBTitle.TextXAlignment = Enum.TextXAlignment.Left

    local MountDropBtn = Instance.new("TextButton")
    MountDropBtn.Parent = MountBox
    MountDropBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    MountDropBtn.Size = UDim2.new(1, -20, 0, 30) 
    MountDropBtn.Position = UDim2.new(0, 10, 0, 30)
    MountDropBtn.Font = Enum.Font.GothamSemibold
    MountDropBtn.Text = "  Select Mount..."
    MountDropBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    MountDropBtn.TextSize = 12
    MountDropBtn.TextXAlignment = Enum.TextXAlignment.Left
    MountDropBtn.ZIndex = 6
    local MDC = Instance.new("UICorner") MDC.CornerRadius = UDim.new(0, 6) MDC.Parent = MountDropBtn
    
    local MountIcon = Instance.new("TextLabel")
    MountIcon.Parent = MountDropBtn
    MountIcon.BackgroundTransparency = 1
    MountIcon.Size = UDim2.new(0, 30, 1, 0)
    MountIcon.Position = UDim2.new(1, -30, 0, 0)
    MountIcon.Text = "v"
    MountIcon.TextColor3 = Color3.fromRGB(150, 150, 150)
    MountIcon.Font = Enum.Font.GothamBold
    MountIcon.ZIndex = 6
    
    local ExecMountBtn = Instance.new("TextButton")
    ExecMountBtn.Parent = MountBox
    ExecMountBtn.BackgroundColor3 = Color3.fromRGB(45, 120, 200) -- Blue for Execute
    ExecMountBtn.Size = UDim2.new(1, -20, 0, 35) 
    ExecMountBtn.Position = UDim2.new(0, 10, 0, 70)
    ExecMountBtn.Font = Enum.Font.GothamBlack
    ExecMountBtn.Text = "EXECUTE SCRIPT"
    ExecMountBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ExecMountBtn.TextSize = 12
    ExecMountBtn.ZIndex = 5
    local EMC = Instance.new("UICorner") EMC.CornerRadius = UDim.new(0, 6) EMC.Parent = ExecMountBtn

    -- List Container (Dropdown)
    local MountListFrame = Instance.new("ScrollingFrame")
    MountListFrame.Parent = MountBox
    MountListFrame.Size = UDim2.new(1, -20, 0, 0) 
    MountListFrame.Position = UDim2.new(0, 10, 0, 65) 
    MountListFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    MountListFrame.BorderSizePixel = 0
    MountListFrame.ZIndex = 20 -- Very High ZIndex to overlap TP box
    MountListFrame.Visible = false
    MountListFrame.ScrollBarThickness = 3
    
    local MLayout = Instance.new("UIListLayout") MLayout.Parent = MountListFrame MLayout.SortOrder = Enum.SortOrder.LayoutOrder
    
    local selectedMountItem = nil
    local isMountOpen = false

    local function ToggleMountList()
        isMountOpen = not isMountOpen
        MountListFrame.Visible = isMountOpen
        if isMountOpen then
             MountListFrame.Size = UDim2.new(1, -20, 0, 140) -- Show list
             MountIcon.Text = "^"
        else
             MountListFrame.Size = UDim2.new(1, -20, 0, 0)
             MountIcon.Text = "v"
        end
    end

    -- Build Mount List
    for _, m in pairs(MountList) do
        local Btn = Instance.new("TextButton")
        Btn.Parent = MountListFrame
        Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        Btn.Size = UDim2.new(1, 0, 0, 30)
        Btn.Text = "  " .. m.Name
        Btn.TextColor3 = Color3.fromRGB(200, 200, 200)
        Btn.TextXAlignment = Enum.TextXAlignment.Left
        Btn.Font = Enum.Font.Gotham
        Btn.TextSize = 11
        Btn.ZIndex = 21
        
        Btn.MouseButton1Click:Connect(function()
            selectedMountItem = m
            MountDropBtn.Text = "  " .. m.Name
            MountDropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            ToggleMountList()
        end)
    end
    MountListFrame.CanvasSize = UDim2.new(0, 0, 0, MLayout.AbsoluteContentSize.Y)
    
    MountDropBtn.MouseButton1Click:Connect(ToggleMountList)
    
    ExecMountBtn.MouseButton1Click:Connect(function()
        if selectedMountItem and selectedMountItem.Link then
            ExecMountBtn.Text = "EXECUTING..."
            ExecMountBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 0)
            
            local success, err = pcall(function()
                loadstring(game:HttpGet(selectedMountItem.Link))()
            end)
            
            if success then
                ExecMountBtn.Text = "SUCCESS!"
                ExecMountBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
            else
                ExecMountBtn.Text = "FAILED!"
                ExecMountBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
                warn("Mount Error: " .. tostring(err))
            end
            
            task.wait(1)
            ExecMountBtn.Text = "EXECUTE SCRIPT"
            ExecMountBtn.BackgroundColor3 = Color3.fromRGB(45, 120, 200)
        else
            StarterGui:SetCore("SendNotification", {Title="PowerHub", Text="Select a script first!", Duration=2})
        end
    end)


    -- ===================================
    -- 2. PLAYER TELEPORT SECTION (BOTTOM)
    -- ===================================
    local GroupBox = Instance.new("Frame")
    GroupBox.Parent = TPPage
    GroupBox.BackgroundColor3 = getgenv().PowerHubConfig.CardColor
    GroupBox.Size = UDim2.new(1, 0, 0, 115) 
    GroupBox.ClipsDescendants = false 
    GroupBox.ZIndex = 1 -- Lower ZIndex
    local GC = Instance.new("UICorner") GC.CornerRadius = UDim.new(0, 10) GC.Parent = GroupBox
    
    local BoxTitle = Instance.new("TextLabel")
    BoxTitle.Parent = GroupBox
    BoxTitle.Text = "Teleport Manager"
    BoxTitle.Font = Enum.Font.GothamBold
    BoxTitle.TextSize = 13
    BoxTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
    BoxTitle.Size = UDim2.new(1, -20, 0, 25)
    BoxTitle.Position = UDim2.new(0, 10, 0, 0)
    BoxTitle.BackgroundTransparency = 1
    BoxTitle.TextXAlignment = Enum.TextXAlignment.Left

    local DropdownBtn = Instance.new("TextButton")
    DropdownBtn.Parent = GroupBox
    DropdownBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    DropdownBtn.Size = UDim2.new(1, -20, 0, 30) 
    DropdownBtn.Position = UDim2.new(0, 10, 0, 30)
    DropdownBtn.Font = Enum.Font.GothamSemibold
    DropdownBtn.Text = "  Select Player..."
    DropdownBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    DropdownBtn.TextSize = 12
    DropdownBtn.TextXAlignment = Enum.TextXAlignment.Left
    local DC = Instance.new("UICorner") DC.CornerRadius = UDim.new(0, 6) DC.Parent = DropdownBtn
    
    local DropIcon = Instance.new("TextLabel")
    DropIcon.Parent = DropdownBtn
    DropIcon.BackgroundTransparency = 1
    DropIcon.Size = UDim2.new(0, 30, 1, 0)
    DropIcon.Position = UDim2.new(1, -30, 0, 0)
    DropIcon.Text = "v"
    DropIcon.TextColor3 = Color3.fromRGB(150, 150, 150)
    DropIcon.Font = Enum.Font.GothamBold
    
    local RefreshBtn = Instance.new("TextButton")
    RefreshBtn.Parent = GroupBox
    RefreshBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    RefreshBtn.Size = UDim2.new(0.48, -5, 0, 30) 
    RefreshBtn.Position = UDim2.new(0, 10, 0, 70)
    RefreshBtn.Font = Enum.Font.GothamBold
    RefreshBtn.Text = "Refresh"
    RefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    RefreshBtn.TextSize = 11
    local RC = Instance.new("UICorner") RC.CornerRadius = UDim.new(0, 6) RC.Parent = RefreshBtn

    local TeleportBtn = Instance.new("TextButton")
    TeleportBtn.Parent = GroupBox
    TeleportBtn.BackgroundColor3 = getgenv().PowerHubConfig.AccentColor
    TeleportBtn.Size = UDim2.new(0.48, -5, 0, 30)
    TeleportBtn.Position = UDim2.new(0.52, 0, 0, 70)
    TeleportBtn.Font = Enum.Font.GothamBold
    TeleportBtn.Text = "Teleport"
    TeleportBtn.TextColor3 = Color3.fromRGB(50, 20, 20)
    TeleportBtn.TextSize = 11
    local TC = Instance.new("UICorner") TC.CornerRadius = UDim.new(0, 6) TC.Parent = TeleportBtn

    local StatusText = Instance.new("TextLabel")
    StatusText.Parent = TPPage
    StatusText.BackgroundTransparency = 1
    StatusText.Size = UDim2.new(1, 0, 0, 25)
    StatusText.Position = UDim2.new(0, 0, 0, 250) -- Adjusted position below both boxes
    StatusText.Font = Enum.Font.Code
    StatusText.Text = "Status: Ready to track"
    StatusText.TextColor3 = Color3.fromRGB(150, 150, 150)
    StatusText.TextSize = 11

    local ListContainer = Instance.new("ScrollingFrame")
    ListContainer.Parent = GroupBox
    ListContainer.Size = UDim2.new(1, -20, 0, 0) 
    ListContainer.Position = UDim2.new(0, 10, 0, 65) 
    ListContainer.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    ListContainer.BorderSizePixel = 0
    ListContainer.ZIndex = 5
    ListContainer.ScrollBarThickness = 2
    ListContainer.Visible = false
    
    local ListLayout = Instance.new("UIListLayout") ListLayout.Parent = ListContainer ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    
    local selectedPlayer = nil
    local isDropdownOpen = false

    local function ToggleDropdown()
        isDropdownOpen = not isDropdownOpen
        ListContainer.Visible = isDropdownOpen
        if isDropdownOpen then
             ListContainer.Size = UDim2.new(1, -20, 0, 120) 
             DropIcon.Text = "^"
        else
             ListContainer.Size = UDim2.new(1, -20, 0, 0)
             DropIcon.Text = "v"
        end
    end

    local function RefreshList()
        for _, v in pairs(ListContainer:GetChildren()) do
            if v:IsA("TextButton") then v:Destroy() end
        end
        selectedPlayer = nil
        DropdownBtn.Text = "  Select Player..."
        
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local ItemBtn = Instance.new("TextButton")
                ItemBtn.Parent = ListContainer
                ItemBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
                ItemBtn.Size = UDim2.new(1, 0, 0, 25)
                ItemBtn.Text = "  " .. plr.DisplayName
                ItemBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
                ItemBtn.TextXAlignment = Enum.TextXAlignment.Left
                ItemBtn.Font = Enum.Font.Gotham
                ItemBtn.TextSize = 11
                ItemBtn.ZIndex = 6
                
                ItemBtn.MouseButton1Click:Connect(function()
                    selectedPlayer = plr
                    DropdownBtn.Text = "  " .. plr.DisplayName
                    DropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    ToggleDropdown()
                end)
            end
        end
        ListContainer.CanvasSize = UDim2.new(0,0,0, ListLayout.AbsoluteContentSize.Y)
    end
    
    DropdownBtn.MouseButton1Click:Connect(ToggleDropdown)
    RefreshBtn.MouseButton1Click:Connect(RefreshList)
    
    -- [[ ULTIMATE TELEPORT LOGIC V3.8 ]] --
    TeleportBtn.MouseButton1Click:Connect(function()
        if not selectedPlayer then 
            StatusText.Text = "Error: Select a player first!"
            StatusText.TextColor3 = Color3.fromRGB(255, 80, 80)
            return 
        end
        
        local targetChar = selectedPlayer.Character
        if not targetChar then
             StatusText.Text = "Error: Target is dead/respawning!"
             StatusText.TextColor3 = Color3.fromRGB(255, 80, 80)
             return
        end
        
        -- CHECK STREAMING ENABLED
        local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot then
            StatusText.Text = "FAILED: Target Too Far / Not Loaded!"
            StatusText.TextColor3 = Color3.fromRGB(255, 50, 50)
            return -- Stop here, cannot TP to void
        end

        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChild("Humanoid")
        
        if myRoot and myHum then
            StatusText.Text = "Teleporting..."
            StatusText.TextColor3 = Color3.fromRGB(255, 255, 100)
            
            -- 1. FORCE UNSIT
            myHum.Sit = false
            task.wait(0.05) 

            -- 2. CALC POSITION
            local safePos = targetRoot.CFrame * CFrame.new(0, 3, 2)
            
            -- 3. LOOP TELEPORT (ANTI-RUBBERBAND)
            task.spawn(function()
                for i = 1, 5 do 
                    if myRoot and targetRoot then
                        myRoot.CFrame = safePos
                        myRoot.AssemblyLinearVelocity = Vector3.new(0,0,0) 
                        myRoot.AssemblyAngularVelocity = Vector3.new(0,0,0)
                    end
                    RunService.RenderStepped:Wait()
                end
                StatusText.Text = "Success!"
                StatusText.TextColor3 = Color3.fromRGB(100, 255, 100)
            end)
        else
            StatusText.Text = "Error: Character Not Found"
        end
    end)
    
    -- Live Tracker
    RunService.RenderStepped:Connect(function()
        if not Tabs["Teleport"].Page.Visible then return end
        if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
             local pos = selectedPlayer.Character.HumanoidRootPart.Position
             local dist = math.floor((LocalPlayer.Character:GetPivot().Position - pos).Magnitude)
             StatusText.Text = string.format("Tracking: %dm | %d, %d, %d", dist, pos.X, pos.Y, pos.Z)
             StatusText.TextColor3 = Color3.fromRGB(100, 255, 100)
        elseif selectedPlayer then
             StatusText.Text = "Target Out of Range / Not Loaded"
             StatusText.TextColor3 = Color3.fromRGB(255, 150, 50)
        end
    end)

    RefreshList()
end

-- =========================================================
-- LOGIC LOOPS
-- =========================================================
UserInputService.JumpRequest:Connect(function()
    if _infJump and LocalPlayer.Character then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

LocalPlayer.Idled:Connect(function()
    if _antiAfk then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

RunService.Stepped:Connect(function()
    if _noclip and LocalPlayer.Character then
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("BasePart") and v.CanCollide == true then
                v.CanCollide = false
            end
        end
    end
    
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local human = LocalPlayer.Character.Humanoid
        if _safeMode then
            if human.WalkSpeed > 30 then human.WalkSpeed = 20 end
            if human.JumpPower > 60 then human.JumpPower = 50 end
        else
            if human.WalkSpeed ~= _speed then human.WalkSpeed = _speed end
            if human.JumpPower ~= _jump then human.JumpPower = _jump end
        end
        if not human.UseJumpPower then human.UseJumpPower = true end
    end

    if _waterWalk and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local HRP = LocalPlayer.Character.HumanoidRootPart
        local params = RaycastParams.new()
        local ignoreList = {LocalPlayer.Character}
        local existingPlat = workspace:FindFirstChild("WaterPlat")
        if existingPlat then table.insert(ignoreList, existingPlat) end
        params.FilterDescendantsInstances = ignoreList
        params.FilterType = Enum.RaycastFilterType.Blacklist
        local result = workspace:Raycast(HRP.Position, Vector3.new(0, -15, 0), params)
        if result and result.Material == Enum.Material.Water then
            local Platform = workspace:FindFirstChild("WaterPlat")
            if not Platform then
                Platform = Instance.new("Part")
                Platform.Name = "WaterPlat"
                Platform.Parent = workspace
                Platform.Anchored = true
                Platform.CanCollide = true
                Platform.Transparency = 1
                Platform.Size = Vector3.new(12, 1, 12)
            end
            Platform.Position = Vector3.new(HRP.Position.X, result.Position.Y, HRP.Position.Z)
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if _fly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local HRP = LocalPlayer.Character.HumanoidRootPart
        local Humanoid = LocalPlayer.Character.Humanoid
        local Camera = workspace.CurrentCamera
        local BP = HRP:FindFirstChild("FlyVelocity")
        local BG = HRP:FindFirstChild("FlyGyro")
        if not BP then
            BP = Instance.new("BodyVelocity") BP.Name = "FlyVelocity" BP.Parent = HRP BP.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        end
        if not BG then
            BG = Instance.new("BodyGyro") BG.Name = "FlyGyro" BG.Parent = HRP BG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge) BG.P = 1000 BG.D = 50
        end
        local MoveDir = Humanoid.MoveDirection
        if MoveDir.Magnitude > 0 then
            BP.Velocity = Camera.CFrame.LookVector * _flySpeed
        else
            BP.Velocity = Vector3.zero
        end
        BG.CFrame = Camera.CFrame
    end
end)

if Tabs["Setting"] then
    local ThemeSection = CreateSection("Setting", "Interface Configuration")
    local ThemeCategories = {
        ["Neon & Bright"] = {
            {Name = "Cyber White", Color = Color3.fromRGB(255, 255, 255)},
            {Name = "Neon Cyan", Color = Color3.fromRGB(0, 255, 255)},
            {Name = "Neon Lime", Color = Color3.fromRGB(0, 255, 0)},
            {Name = "Hot Pink", Color = Color3.fromRGB(255, 20, 147)},
            {Name = "Bright Yellow", Color = Color3.fromRGB(255, 255, 0)},
            {Name = "Electric Purple", Color = Color3.fromRGB(170, 0, 255)},
            {Name = "Plasma Orange", Color = Color3.fromRGB(255, 85, 0)},
        },
        ["Dark & Elegant"] = {
            {Name = "Deep Red", Color = Color3.fromRGB(139, 0, 0)},
            {Name = "Midnight Blue", Color = Color3.fromRGB(25, 25, 112)},
            {Name = "Charcoal Grey", Color = Color3.fromRGB(105, 105, 105)},
            {Name = "Forest Green", Color = Color3.fromRGB(34, 139, 34)},
            {Name = "Royal Purple", Color = Color3.fromRGB(75, 0, 130)},
            {Name = "Crimson", Color = Color3.fromRGB(220, 20, 60)},
        },
        ["Pastel & Soft"] = {
            {Name = "Baby Blue", Color = Color3.fromRGB(137, 207, 240)},
            {Name = "Soft Pink", Color = Color3.fromRGB(255, 182, 193)},
            {Name = "Mint Green", Color = Color3.fromRGB(152, 251, 152)},
            {Name = "Lavender", Color = Color3.fromRGB(230, 230, 250)},
            {Name = "Peach", Color = Color3.fromRGB(255, 218, 185)},
            {Name = "Cream", Color = Color3.fromRGB(255, 253, 208)},
        },
        ["Special"] = {
            {Name = "Gold", Color = Color3.fromRGB(255, 215, 0)},
            {Name = "Silver", Color = Color3.fromRGB(192, 192, 192)},
            {Name = "Bronze", Color = Color3.fromRGB(205, 127, 50)},
            {Name = "Rbx Red", Color = Color3.fromRGB(255, 40, 40)},
            {Name = "Default Blurple", Color = Color3.fromRGB(115, 85, 255)},
        }
    }
    AddThemeDropdown(ThemeSection, "Theme Color", ThemeCategories, function(color) UpdateTheme(color) end)
end

CloseButton.MouseButton1Click:Connect(function() ConfirmFrame.Visible = true end)
YesBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
NoBtn.MouseButton1Click:Connect(function() ConfirmFrame.Visible = false end)
MiniButton.MouseButton1Click:Connect(function() MainFrame.Visible = false ConfirmFrame.Visible = false FloatingBtn.Visible = true end)
FloatingBtn.MouseButton1Click:Connect(function() MainFrame.Visible = true FloatingBtn.Visible = false end)

local function MakeDraggable(uiObject, triggerObject)
    local target = triggerObject or uiObject
    local dragging, dragInput, dragStart, startPos
    target.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true dragStart = input.Position startPos = uiObject.Position input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end) end end)
    target.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end end)
    UserInputService.InputChanged:Connect(function(input) if input == dragInput and dragging then local delta = input.Position - dragStart TweenService:Create(uiObject, TweenInfo.new(0.05, Enum.EasingStyle.Sine), {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)}):Play() end end)
end
MakeDraggable(MainFrame, TopBar)
MakeDraggable(FloatingBtn)
MakeDraggable(ConfirmFrame)

if VirtualUser then LocalPlayer.Idled:Connect(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end) end
StarterGui:SetCore("SendNotification", {Title = "PowerHub", Text = "V4.0 Updated!", Duration = 5})
