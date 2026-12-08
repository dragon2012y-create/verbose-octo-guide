--// UI สไตล์ Linoria ภาษาไทย (ทำตามรูป)
--// ฟังก์ชันที่ใช้งานได้: Crosshair, Color Correction, Bloom, Gun/Hand Chams, Visualize LocalPlayer
--// (ทั้งหมดเป็นเอฟเฟกต์บนจอของตัวเองเท่านั้น)

local repo = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/"

--// แก้ปัญหา "กดอะไรไม่ได้" บนมือถือ:
--// Linoria ดั้งเดิมรับแค่ MouseButton1 แต่การแตะจอเป็น Touch จึงกดไม่ติด
--// เลยแพตช์ซอร์สให้นับ Touch เป็นการคลิกด้วย (ก่อน loadstring)
local UIS = game:GetService("UserInputService")
local env = (getgenv and getgenv()) or _G
env.__DragonTouchDown = false
UIS.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then env.__DragonTouchDown = true end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then env.__DragonTouchDown = false end
end)

local function loadLinoria()
    local src = game:HttpGet(repo .. "Library.lua")
    local patched = src
    -- X.UserInputType == MouseButton1  ->  (… หรือ Touch)
    patched = patched:gsub("([%w_%.]+)%.UserInputType == Enum%.UserInputType%.MouseButton1", function(v)
        return "(" .. v .. ".UserInputType == Enum.UserInputType.MouseButton1 or "
            .. v .. ".UserInputType == Enum.UserInputType.Touch)"
    end)
    -- สไลเดอร์/ลากที่ใช้ IsMouseButtonPressed
    patched = patched:gsub("([%w_]+):IsMouseButtonPressed%(Enum%.UserInputType%.MouseButton1%)", function(v)
        return "(" .. v .. ":IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or getgenv().__DragonTouchDown)"
    end)
    local fn = loadstring(patched)
    if not fn then fn = loadstring(src) end   -- ถ้าแพตช์พัง ใช้ของเดิม
    return fn()
end

local Library = loadLinoria()

local Toggles = getgenv().Toggles or Library.Toggles
local Options = getgenv().Options or Library.Options

local Players          = game:GetService("Players")
local Lighting         = game:GetService("Lighting")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera      = workspace.CurrentCamera

-- ฟอนต์ที่แสดงภาษาไทยได้
Library.Font = Enum.Font.SourceSans

--------------------------------------------------
-- หน้าต่างหลัก
--------------------------------------------------
local Window = Library:CreateWindow({
    Title = "DRAGON HUB",
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2,
})

--------------------------------------------------
-- ลากย้ายหน้าต่าง (เมาส์ + นิ้ว) : ลากที่แถบชื่อด้านบน
--------------------------------------------------
do
    local holder = Window.Holder
    if not holder then return end
    local TITLE_H = 30
    local dragging, startInput, startPos, startMouse

    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch
    end

    holder.InputBegan:Connect(function(i)
        if not isPress(i) then return end
        local rel = i.Position.Y - holder.AbsolutePosition.Y
        if rel > TITLE_H then return end
        dragging, startInput = true, i
        startPos, startMouse = holder.Position, Vector2.new(i.Position.X, i.Position.Y)
    end)

    UserInputService.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        if i.UserInputType == Enum.UserInputType.Touch and i ~= startInput then return end
        local d = Vector2.new(i.Position.X, i.Position.Y) - startMouse
        holder.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end)

    UserInputService.InputEnded:Connect(function(i)
        if isPress(i) then dragging = false end
    end)
end

local Tabs = {
    Legit    = Window:AddTab("หน้าหลัก"),
    Visuals  = Window:AddTab("ภาพ"),
    Rage     = Window:AddTab("ความโกรธ"),
    Misc     = Window:AddTab("เบ็ดเตล็ด"),
    Settings = Window:AddTab("การตั้งค่า"),
}

--------------------------------------------------
-- ซ้ายบน : [อีเอสพีศัตรู | การตั้งค่าอีเอสพี]  (หน้าตา UI เท่านั้น)
--------------------------------------------------
local EspBox      = Tabs.Visuals:AddLeftTabbox()
local EnemyESP    = EspBox:AddTab("อีเอสพีศัตรู")
local ESPSettings = EspBox:AddTab("การตั้งค่าอีเอสพี")

EnemyESP:AddToggle("Nametags", { Text = "ป้ายชื่อ", Default = true })
    :AddColorPicker("NametagsColor", { Default = Color3.fromRGB(255, 255, 255), Title = "ป้ายชื่อ" })

EnemyESP:AddToggle("DisplayDistance", { Text = "แสดงระยะทาง", Default = true })

EnemyESP:AddToggle("Boxes", { Text = "กล่อง", Default = true })
    :AddColorPicker("BoxesColor", { Default = Color3.fromRGB(255, 255, 255), Title = "กล่อง" })
    :AddColorPicker("BoxesOutline", { Default = Color3.fromRGB(255, 255, 255), Title = "ขอบกล่อง" })

EnemyESP:AddToggle("Healthbars", { Text = "แถบสุขภาพ", Default = true })
    :AddColorPicker("HealthbarsColor", { Default = Color3.fromRGB(140, 170, 255), Title = "แถบสุขภาพ" })

EnemyESP:AddToggle("OffscreenArrows", { Text = "ลูกศรนอกจอ", Default = true })
    :AddColorPicker("OffscreenArrowsColor", { Default = Color3.fromRGB(255, 0, 255), Title = "ลูกศรนอกจอ" })

--------------------------------------------------
-- ซ้ายล่าง : [ท้องถิ่น | ศัตรู]
--------------------------------------------------
local ChamsBox = Tabs.Visuals:AddLeftTabbox()
local LocalTab = ChamsBox:AddTab("ท้องถิ่น")
local EnemyTab = ChamsBox:AddTab("ศัตรู")

LocalTab:AddToggle("GunChams", { Text = "กัน ชัมส์", Default = true })
    :AddColorPicker("GunChamsColor", { Default = Color3.fromRGB(110, 40, 255), Title = "กัน ชัมส์" })
LocalTab:AddSlider("GunChamsTransparency", {
    Text = "ความโปร่งใสของ Gun Chams", Default = 33, Min = 0, Max = 100, Rounding = 0, Suffix = "%",
})

LocalTab:AddToggle("HandChams", { Text = "จามมือ", Default = true })
    :AddColorPicker("HandChamsColor", { Default = Color3.fromRGB(80, 30, 255), Title = "จามมือ" })
LocalTab:AddSlider("HandChamsTransparency", {
    Text = "ความโปร่งใสของ Hand Chams", Default = 33, Min = 0, Max = 100, Rounding = 0, Suffix = "%",
})

LocalTab:AddToggle("VisualizeLocalPlayer", { Text = "เห็นภาพ LocalPlayer", Default = true })
    :AddColorPicker("VisualizeLocalPlayerColor", { Default = Color3.fromRGB(80, 30, 255), Title = "LocalPlayer" })
LocalTab:AddSlider("LocalPlayerTransparency", {
    Text = "ความโปร่งใสของ LocalPlayer", Default = 78, Min = 0, Max = 100, Rounding = 0, Suffix = "%",
})

LocalTab:AddToggle("UseCustomCharacterModel", { Text = "ใช้โมเดลตัวละครแบบกำหนดเอง", Default = false })
LocalTab:AddDropdown("SelectedCharacterModel", {
    Text = "โมเดลตัวละครที่เลือก",
    Values = { "เสื้อคลุม (กำหนดเอง)" },
    Default = 1,
    Multi = false,
})
LocalTab:AddSlider("CharacterModelTransparency", {
    Text = "ความโปร่งใสของโมเดลตัวละคร", Default = 0, Min = 0, Max = 100, Rounding = 0, Suffix = "%",
})

--------------------------------------------------
-- ขวาบน : ครอสแฮร์
--------------------------------------------------
local Crosshair = Tabs.Visuals:AddRightGroupbox("ครอสแฮร์")

Crosshair:AddToggle("EnableCrosshair", { Text = "เปิดใช้งาน Crosshair", Default = true })
    :AddColorPicker("CrosshairColor", { Default = Color3.fromRGB(140, 0, 255), Title = "Crosshair" })
Crosshair:AddToggle("AttachToMouse", { Text = "แนบไปกับเมาส์", Default = true })
Crosshair:AddToggle("ShowCrosshairDot", { Text = "แสดงจุดเล็ง", Default = false })
Crosshair:AddSlider("CrosshairSize", {
    Text = "ขนาดเป้าเล็ง", Default = 7, Min = 0, Max = 100, Rounding = 0, Suffix = "px",
})
Crosshair:AddSlider("CrosshairSpacing", {
    Text = "ระยะห่างของ Crosshair", Default = 2, Min = 0, Max = 20, Rounding = 0, Suffix = "px",
})

--------------------------------------------------
-- ขวาล่าง : [เรนเดอร์ | โลก]
--------------------------------------------------
local WorldBox  = Tabs.Visuals:AddRightTabbox()
local RenderTab = WorldBox:AddTab("เรนเดอร์")
local WorldTab  = WorldBox:AddTab("โลก")

RenderTab:AddToggle("ColorCorrection", { Text = "การแก้ไขสี", Default = true })
    :AddColorPicker("ColorCorrectionColor", { Default = Color3.fromRGB(170, 150, 220), Title = "การแก้ไขสี" })
RenderTab:AddSlider("Brightness", {
    Text = "ความสว่าง", Default = 0, Min = 0, Max = 100, Rounding = 0, Suffix = "%",
})
RenderTab:AddSlider("Contrast", {
    Text = "ตัดกัน", Default = 0, Min = 0, Max = 100, Rounding = 0, Suffix = "%",
})
RenderTab:AddSlider("Saturation", {
    Text = "ความอิ่มตัว", Default = 65, Min = 0, Max = 100, Rounding = 0, Suffix = "%",
})

RenderTab:AddToggle("Bloom", { Text = "บลูม", Default = false })
RenderTab:AddSlider("BloomIntensity", { Text = "ความเข้ม", Default = 12, Min = 0, Max = 40, Rounding = 0 })
RenderTab:AddSlider("BloomSize",      { Text = "ขนาด",     Default = 24, Min = 0, Max = 56, Rounding = 0 })
RenderTab:AddSlider("BloomThreshold", { Text = "เกณฑ์",    Default = 8,  Min = 0, Max = 40, Rounding = 0 })

--==================================================
-- ฟังก์ชันการทำงาน
--==================================================
local connections, cleanups = {}, {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

--------------------------------------------------
-- Crosshair (ใช้ Drawing API)
--------------------------------------------------
local lines = {}
for i = 1, 4 do
    local l = Drawing.new("Line")
    l.Thickness = 1.5
    l.Visible = false
    lines[i] = l
end
local dot = Drawing.new("Circle")
dot.Radius = 2
dot.Filled = true
dot.NumSides = 16
dot.Visible = false

connect(RunService.RenderStepped, function()
    if not Toggles.EnableCrosshair.Value then
        for _, l in ipairs(lines) do l.Visible = false end
        dot.Visible = false
        return
    end

    local center = Toggles.AttachToMouse.Value
        and UserInputService:GetMouseLocation()
        or (Camera.ViewportSize / 2)

    local size  = Options.CrosshairSize.Value
    local gap   = Options.CrosshairSpacing.Value
    local color = Options.CrosshairColor.Value

    local dirs = { Vector2.new(0, -1), Vector2.new(0, 1), Vector2.new(-1, 0), Vector2.new(1, 0) }
    for i, d in ipairs(dirs) do
        local l = lines[i]
        l.From = center + d * gap
        l.To   = center + d * (gap + size)
        l.Color = color
        l.Visible = size > 0
    end

    dot.Position = center
    dot.Color = color
    dot.Visible = Toggles.ShowCrosshairDot.Value
end)

table.insert(cleanups, function()
    for _, l in ipairs(lines) do l:Remove() end
    dot:Remove()
end)

--------------------------------------------------
-- Color Correction + Bloom (Lighting)
--------------------------------------------------
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "UI_ColorCorrection"
cc.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "UI_Bloom"
bloom.Parent = Lighting

local function updateRender()
    cc.Enabled = Toggles.ColorCorrection.Value
    cc.Brightness = Options.Brightness.Value / 100
    cc.Contrast   = Options.Contrast.Value / 100
    cc.Saturation = Options.Saturation.Value / 100
    cc.TintColor  = Options.ColorCorrectionColor.Value

    bloom.Enabled   = Toggles.Bloom.Value
    bloom.Intensity = Options.BloomIntensity.Value / 10
    bloom.Size      = Options.BloomSize.Value
    bloom.Threshold = Options.BloomThreshold.Value / 10
end

for _, id in ipairs({ "ColorCorrection", "Bloom" }) do
    Toggles[id]:OnChanged(updateRender)
end
for _, id in ipairs({ "Brightness", "Contrast", "Saturation", "ColorCorrectionColor",
                      "BloomIntensity", "BloomSize", "BloomThreshold" }) do
    Options[id]:OnChanged(updateRender)
end
updateRender()

table.insert(cleanups, function()
    cc:Destroy()
    bloom:Destroy()
end)

--------------------------------------------------
-- Gun Chams / Hand Chams (viewmodel ของตัวเองบน Camera)
--------------------------------------------------
local original = setmetatable({}, { __mode = "k" })

local function isHandPart(part)
    local m = part:FindFirstAncestorWhichIsA("Model")
    while m do
        if m.Name:lower():find("arm") or m.Name:lower():find("hand") then return true end
        m = m:FindFirstAncestorWhichIsA("Model")
    end
    return false
end

local function paint(part, enabled, color, transparency)
    if enabled then
        if not original[part] then
            original[part] = { part.Material, part.Color, part.Transparency }
        end
        part.Material = Enum.Material.ForceField
        part.Color = color
        part.Transparency = transparency
    elseif original[part] then
        local o = original[part]
        part.Material, part.Color, part.Transparency = o[1], o[2], o[3]
        original[part] = nil
    end
end

connect(RunService.RenderStepped, function()
    for _, obj in ipairs(Camera:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
            if isHandPart(obj) then
                paint(obj, Toggles.HandChams.Value,
                    Options.HandChamsColor.Value, Options.HandChamsTransparency.Value / 100)
            else
                paint(obj, Toggles.GunChams.Value,
                    Options.GunChamsColor.Value, Options.GunChamsTransparency.Value / 100)
            end
        end
    end
end)

table.insert(cleanups, function()
    for part, o in pairs(original) do
        if part and part.Parent then
            part.Material, part.Color, part.Transparency = o[1], o[2], o[3]
        end
    end
end)

--------------------------------------------------
-- Visualize LocalPlayer (Highlight บนตัวละครตัวเอง)
--------------------------------------------------
local hl = Instance.new("Highlight")
hl.Name = "UI_LocalHighlight"
hl.DepthMode = Enum.HighlightDepthMode.Occluded
hl.OutlineTransparency = 1

connect(RunService.RenderStepped, function()
    local char = LocalPlayer.Character
    if Toggles.VisualizeLocalPlayer.Value and char then
        hl.Adornee = char
        hl.Parent = char
        hl.FillColor = Options.VisualizeLocalPlayerColor.Value
        hl.FillTransparency = Options.LocalPlayerTransparency.Value / 100
        hl.Enabled = true
    else
        hl.Enabled = false
    end
end)
table.insert(cleanups, function() hl:Destroy() end)

--------------------------------------------------
-- แตะ 3 นิ้ว 2 ครั้ง เพื่อเปิด/ปิดเมนู (มือถือ)
--   ใช้ท่าเดียวกันทั้งเปิดและปิด
--------------------------------------------------
local REQUIRED_FINGERS = 3
local REQUIRED_TAPS    = 2
local TAP_GAP          = 1.5   -- แตะครั้งที่ 2 ต้องตามมาภายในกี่วินาที

local touches, armed = {}, true
local tapCount, lastTap = 0, 0

local function count()
    local n = 0
    for input in pairs(touches) do
        if input.UserInputState == Enum.UserInputState.End
            or input.UserInputState == Enum.UserInputState.Cancel then
            touches[input] = nil
        else
            n += 1
        end
    end
    return n
end

connect(UserInputService.InputBegan, function(input)
    if input.UserInputType ~= Enum.UserInputType.Touch then return end
    touches[input] = true

    if armed and count() >= REQUIRED_FINGERS then
        armed = false
        local now = os.clock()
        if now - lastTap > TAP_GAP then tapCount = 0 end
        lastTap = now
        tapCount += 1

        if tapCount >= REQUIRED_TAPS then
            tapCount = 0
            Library:Toggle()
        end
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType ~= Enum.UserInputType.Touch then return end
    touches[input] = nil
    if count() < REQUIRED_FINGERS then armed = true end   -- ต้องยกนิ้วก่อนถึงนับครั้งต่อไป
end)

--------------------------------------------------
-- เก็บกวาดตอนปิดสคริปต์
--------------------------------------------------
Library:OnUnload(function()
    for _, c in ipairs(connections) do c:Disconnect() end
    for _, f in ipairs(cleanups) do pcall(f) end
end)
