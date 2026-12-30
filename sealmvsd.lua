local CD_MIN, LOGO = 0.5, "rbxassetid://131261307870420"
if _G.SealDevLiteLoaded then warn("[SealDev] already loaded") return end
_G.SealDevLiteLoaded, _G.SealDevRunning = true, true

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local CG = game:GetService("CoreGui")
local TS = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local CS = game:GetService("CollectionService")
local Me = Players.LocalPlayer

local loadGui, container, containerCorner, sealImage, sealText, devBadge, devText, textGroup, loadingText

local function failAnim(msg)
    if container and container.Parent then pcall(function() container:Destroy() end) end
    if loadGui and loadGui.Parent then pcall(function() loadGui:Destroy() end) end
    _G.SealLoadGui = nil
    warn("[SealDev] " .. tostring(msg))
end

do
    if _G.SealLoadGui and _G.SealLoadGui.Parent then
        pcall(function() _G.SealLoadGui:Destroy() end)
    end
    _G.SealLoadGui = nil

    local topParent = CG
    do
        local ok, h = pcall(function() return (gethui and gethui()) or nil end)
        if ok and h then topParent = h end
    end

    loadGui = Instance.new("ScreenGui")
    loadGui.Name, loadGui.ResetOnSpawn, loadGui.IgnoreGuiInset =
        "SealLoadAnim", false, true
    pcall(function() loadGui.ScreenInsets = Enum.ScreenInsets.None end)
    loadGui.DisplayOrder, loadGui.ZIndexBehavior, loadGui.Parent =
        99998, Enum.ZIndexBehavior.Sibling, topParent
    _G.SealLoadGui = loadGui

    container = Instance.new("CanvasGroup")
    container.Name, container.Size, container.BackgroundColor3, container.BackgroundTransparency,
        container.BorderSizePixel, container.GroupTransparency, container.ZIndex, container.Parent =
        "SealOverlay", UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 0, 0, 0, 10000, loadGui

    containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius, containerCorner.Parent = UDim.new(0, 0), container

    sealImage = Instance.new("ImageLabel")
    sealImage.Name, sealImage.AnchorPoint, sealImage.Position, sealImage.Size =
        "SealLogo", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.40), UDim2.fromOffset(320, 320)
    sealImage.BackgroundTransparency, sealImage.BorderSizePixel, sealImage.Image,
        sealImage.ImageTransparency, sealImage.ScaleType, sealImage.ZIndex, sealImage.Parent =
        1, 0, LOGO, 0, Enum.ScaleType.Fit, 10001, container

    textGroup = Instance.new("Frame")
    textGroup.Name, textGroup.AnchorPoint, textGroup.Position, textGroup.Size =
        "SealTitle", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.40, 250), UDim2.fromOffset(0, 0)
    textGroup.AutomaticSize, textGroup.BackgroundTransparency, textGroup.BorderSizePixel,
        textGroup.ZIndex, textGroup.Parent = Enum.AutomaticSize.XY, 1, 0, 10001, container

    local layout = Instance.new("UIListLayout")
    layout.FillDirection, layout.HorizontalAlignment, layout.VerticalAlignment,
        layout.Padding, layout.SortOrder, layout.Parent =
        Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center,
        Enum.VerticalAlignment.Center, UDim.new(0, 22), Enum.SortOrder.LayoutOrder, textGroup

    sealText = Instance.new("TextLabel")
    sealText.Name, sealText.LayoutOrder, sealText.BackgroundTransparency, sealText.Size,
        sealText.AutomaticSize, sealText.Font, sealText.TextSize, sealText.Text =
        "SealText", 1, 1, UDim2.fromOffset(0, 0), Enum.AutomaticSize.XY,
        Enum.Font.FredokaOne, 48, "Seal"
    sealText.TextColor3, sealText.TextTransparency, sealText.TextXAlignment,
        sealText.TextYAlignment, sealText.Parent =
        Color3.fromRGB(255, 255, 255), 0, Enum.TextXAlignment.Center,
        Enum.TextYAlignment.Center, textGroup

    devBadge = Instance.new("Frame")
    devBadge.Name, devBadge.LayoutOrder, devBadge.BackgroundColor3,
        devBadge.BackgroundTransparency, devBadge.BorderSizePixel, devBadge.Size,
        devBadge.AutomaticSize, devBadge.Parent =
        "DevBadge", 2, Color3.fromRGB(255, 255, 255), 0, 0, UDim2.fromOffset(0, 0),
        Enum.AutomaticSize.XY, textGroup

    local devCorner = Instance.new("UICorner")
    devCorner.CornerRadius, devCorner.Parent = UDim.new(0, 18), devBadge

    local devPad = Instance.new("UIPadding")
    devPad.PaddingLeft, devPad.PaddingRight, devPad.PaddingTop, devPad.PaddingBottom, devPad.Parent =
        UDim.new(0, 28), UDim.new(0, 28), UDim.new(0, 10), UDim.new(0, 10), devBadge

    devText = Instance.new("TextLabel")
    devText.Name, devText.BackgroundTransparency, devText.Size, devText.AutomaticSize,
        devText.Font, devText.TextSize, devText.Text = "DevText", 1, UDim2.fromOffset(0, 0),
        Enum.AutomaticSize.XY, Enum.Font.FredokaOne, 48, "Dev"
    devText.TextColor3, devText.TextTransparency, devText.TextXAlignment,
        devText.TextYAlignment, devText.Parent =
        Color3.fromRGB(0, 0, 0), 0, Enum.TextXAlignment.Center, Enum.TextYAlignment.Center, devBadge

    loadingText = Instance.new("TextLabel")
    loadingText.Name, loadingText.AnchorPoint, loadingText.Position, loadingText.Size =
        "LoadingText", Vector2.new(0, 1), UDim2.new(0, 24, 1, -24), UDim2.fromOffset(0, 0)
    loadingText.AutomaticSize, loadingText.BackgroundTransparency, loadingText.Font,
        loadingText.TextSize, loadingText.Text, loadingText.TextColor3 =
        Enum.AutomaticSize.XY, 1, Enum.Font.RobotoMono, 20, "Loading...", Color3.fromRGB(130, 130, 130)
    loadingText.TextXAlignment, loadingText.TextYAlignment, loadingText.TextTransparency,
        loadingText.ZIndex, loadingText.Parent =
        Enum.TextXAlignment.Left, Enum.TextYAlignment.Bottom, 0, 10001, container
end

local ok, UI = pcall(function()
    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if not ok or not UI then
    _G.SealDevLiteLoaded, _G.SealDevRunning = nil, false
    failAnim("WindUI failed: " .. tostring(UI))
    return
end

local Hub
do
    local ok2, res = pcall(function()
        return UI:CreateWindow({
            Title = "SealDev Lite", Icon = LOGO, Author = "SealDev", Folder = "SealDevConfigs",
            Size = UDim2.fromOffset(540, 420), ToggleKey = Enum.KeyCode.LeftControl,
            Theme = "Dark", Transparent = false, Resizable = true, SideBarWidth = 160,
            User = {Enabled = true, Anonymous = true},
        })
    end)
    if not ok2 or not res then
        _G.SealDevLiteLoaded, _G.SealDevRunning = nil, false
        failAnim("CreateWindow failed: " .. tostring(res))
        return
    end
    Hub = res
end

local root = Hub.UIElements and Hub.UIElements.Main

pcall(function()
    Hub:EditOpenButton({
        Title = "Open SealDev", Icon = LOGO, CornerRadius = UDim.new(0, 10),
        Color = ColorSequence.new(Color3.fromHex("#8a63ff"), Color3.fromHex("#cfe6ff")),
        Enabled = true, Draggable = true,
    })
end)

local S = {
    InMatch = false, EnemyList = {}, EnemySet = {}, HitboxOn = false, HitboxShow = false,
    HitboxSize = 8, HitboxColor = Color3.fromRGB(255, 0, 0), Chams = false, Names = false,
    Tracers = false, FoeColor = Color3.new(0, 0, 0), Trigger = false, Farm = nil,
    LastShot = {}, LastMatch = nil, RoundStart = 0, LastTp = 0, LastPadTp = 0, Pad = nil,
}

local afkConn, afkThread
local function antiAfkStart()
    if afkConn then return end
    afkConn = Me.Idled:Connect(function()
        pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end)
    end)
    if not afkThread or coroutine.status(afkThread) == "dead" then
        afkThread = task.spawn(function()
            while _G.SealDevRunning and S.Farm do
                task.wait(30)
                if S.Farm then
                    pcall(function()
                        VU:CaptureController(); VU:ClickButton2(Vector2.new())
                        local h = Me.Character and Me.Character:FindFirstChildOfClass("Humanoid")
                        if h then h.Jump = true end
                    end)
                end
            end
        end)
    end
end
local function antiAfkStop()
    if afkConn then afkConn:Disconnect(); afkConn = nil end
    afkThread = nil
end

local function isGun(t) return t:IsA("Tool") and t:FindFirstChild("Fire") and t:FindFirstChild("Reload") end
local function findGun()
    for _, c in ipairs({Me:FindFirstChildOfClass("Backpack") or false, Me.Character or false}) do
        if c then for _, t in ipairs(c:GetChildren()) do if isGun(t) then return t end end end
    end
end
local function equippedGun()
    local ch = Me.Character; if not ch then return end
    for _, t in ipairs(ch:GetChildren()) do if isGun(t) then return t end end
end
local function equipGun()
    local ch = Me.Character; if not ch then return end
    local h = ch:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return end
    local g = findGun()
    if g then pcall(h.EquipTool, h, g) end
end

local function isMate(o)
    if not o or o == Me then return true end
    if o.Team and Me.Team and o.Team == Me.Team then return true end
    local a, b = Me.TeamColor, o.TeamColor
    if a and b and a == b and a ~= BrickColor.new("Medium stone grey") and a ~= BrickColor.new("White") then return true end
    for _, k in ipairs({"Team", "team", "Side", "side"}) do
        local x, y = Me:GetAttribute(k), o:GetAttribute(k)
        if x ~= nil and y ~= nil and x == y then return true end
    end
    return false
end

local Remotes = RS:WaitForChild("Remotes", 10)

local function drawTracer(from, to)
    local function mk(cf)
        local p = Instance.new("Part")
        p.Size, p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.Anchored, p.CFrame, p.Parent =
            Vector3.new(0.1, 0.1, 0.1), 1, false, false, false, true, cf, WS
        return p
    end
    local a = mk(CFrame.lookAt(from, to) * CFrame.new(0, 0, -1))
    local b = mk(CFrame.new(to))
    local beam = Instance.new("Beam")
    beam.Texture, beam.TextureLength, beam.TextureMode, beam.TextureSpeed =
        "", 1, Enum.TextureMode.Stretch, 0
    beam.Color, beam.LightEmission, beam.LightInfluence, beam.Brightness =
        ColorSequence.new(Color3.new(1, 1, 1)), 1, 0, 5
    beam.Width0, beam.Width1 = 0, 0
    beam.Attachment0 = Instance.new("Attachment", a)
    beam.Attachment1 = Instance.new("Attachment", b)
    beam.Parent = a
    a:SetAttribute("SealDevMine", true); b:SetAttribute("SealDevMine", true)
    local tIn = TS:Create(beam, TweenInfo.new(0.05, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {Width0 = 0.3, Width1 = 0.6})
    local tOut = TS:Create(beam, TweenInfo.new(0.1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Width0 = 0, Width1 = 0})
    tIn:Play()
    tIn.Completed:Connect(function() tOut:Play() end)
    Debris:AddItem(a, 0.3); Debris:AddItem(b, 0.3)
end

local function rayOrigin(ch)
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    return (hrp.CFrame * CFrame.new(0, 0, hrp.Size.Z / 2)).Position
end

local function los(muzzle, targetChar, point)
    local p = RaycastParams.new()
    p.FilterType, p.FilterDescendantsInstances, p.IgnoreWater = Enum.RaycastFilterType.Exclude, {Me.Character}, true
    local d = point - muzzle
    if d.Magnitude < 0.1 then return true end
    local r = WS:Raycast(muzzle, d, p)
    return r and r.Instance:IsDescendantOf(targetChar) or true
end

local function bodyLos(muzzle, ch)
    for _, n in ipairs({"Head", "UpperTorso", "Torso", "LowerTorso"}) do
        local part = ch:FindFirstChild(n)
        if part and part:IsA("BasePart") and los(muzzle, ch, part.Position) then return true, part end
    end
    return false
end

local function click()
    if typeof(mouse1click) == "function" and pcall(mouse1click) then return true end
    if typeof(mouse1press) == "function" and typeof(mouse1release) == "function" then
        if pcall(function() mouse1press(); task.wait(0.01); mouse1release() end) then return true end
    end
    if VU then
        local loc = UIS:GetMouseLocation()
        if pcall(VU.ClickButton1, VU, loc) then return true end
    end
    return false
end

local function weaponCD(gun)
    if not gun then return CD_MIN end
    for _, a in ipairs({"Cooldown", "FireCooldown", "ShootCooldown", "ReloadTime"}) do
        local v = gun:GetAttribute(a)
        if v and typeof(v) == "number" and v > 0 then return math.max(v, 0.05) end
    end
    local fr = gun:GetAttribute("FireRate")
    if fr and typeof(fr) == "number" and fr > 0 then return math.max(1 / fr, 0.05) end
    return CD_MIN
end

pcall(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Me and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r and r.Size.Magnitude > 6 then r.Size = Vector3.new(2, 2, 1) end
        end
    end
end)

task.spawn(function()
    while _G.SealDevRunning do
        task.wait(0.15)
        if not _G.SealDevRunning then break end
        local m = Me:GetAttribute("Match")
        local inM = m ~= nil and m ~= false
        S.InMatch = inM
        local list = {}
        if inM then
            for _, o in ipairs(Players:GetPlayers()) do
                if o ~= Me and o:GetAttribute("Match") == m then
                    local ch = o.Character
                    local h = ch and ch:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 and not isMate(o) then list[#list + 1] = o end
                end
            end
        else
            S.LastShot = {}
        end
        local same = #list == #S.EnemyList
        if same then for i = 1, #list do if list[i] ~= S.EnemyList[i] then same = false; break end end end
        if not same then
            S.EnemyList = list
            local st = {}
            for _, p in ipairs(list) do st[p.UserId] = true end
            S.EnemySet = st
        end
    end
end)

local function folder(name)
    local f = CG:FindFirstChild(name)
    if not f then
        f = Instance.new("Folder"); f.Name = name
        pcall(function() f.Parent = CG end)
    end
    for _, c in ipairs(f:GetChildren()) do pcall(function() c:Destroy() end) end
    return f
end

local ChamsF, TracerF, NameF, HitboxF =
    folder("SealDevChams"), folder("SealDevTracer"), folder("SealDevNames"), folder("SealDevHitbox")
local origSizes = setmetatable({}, {__mode = "k"})

local function restoreHitboxes()
    for _, o in ipairs(Players:GetPlayers()) do
        if o ~= Me and o.Character then
            local r = o.Character:FindFirstChild("HumanoidRootPart")
            if r then pcall(function() r.Size = origSizes[o] or Vector3.new(2, 2, 1) end) end
        end
    end
    origSizes = setmetatable({}, {__mode = "k"})
    for _, b in ipairs(HitboxF:GetChildren()) do pcall(function() b:Destroy() end) end
end

task.spawn(function()
    while _G.SealDevRunning do
        task.wait(0.1)
        if not _G.SealDevRunning then break end
        if S.HitboxOn then
            local sz = Vector3.new(S.HitboxSize, S.HitboxSize, S.HitboxSize)
            local es = S.EnemySet
            for _, o in ipairs(Players:GetPlayers()) do
                if o ~= Me and o.Character then
                    local r = o.Character:FindFirstChild("HumanoidRootPart")
                    if r then
                        if es[o.UserId] and not isMate(o) then
                            if origSizes[o] == nil then origSizes[o] = r.Size end
                            if r.Size ~= sz then r.Size = sz end
                            local b = HitboxF:FindFirstChild(o.Name)
                            if not b then
                                b = Instance.new("BoxHandleAdornment")
                                b.Name, b.Adornee, b.AlwaysOnTop, b.ZIndex = o.Name, r, true, 10
                                b.Color3, b.Transparency, b.Visible, b.Size, b.Parent = S.HitboxColor, 0.7, S.HitboxShow, sz, HitboxF
                            else
                                b.Adornee, b.Size, b.Visible, b.Color3 = r, sz, S.HitboxShow, S.HitboxColor
                            end
                        else
                            if origSizes[o] ~= nil then
                                if r.Size ~= origSizes[o] then r.Size = origSizes[o] end
                                origSizes[o] = nil
                            elseif r.Size ~= Vector3.new(2, 2, 1) then
                                r.Size = Vector3.new(2, 2, 1)
                            end
                            local b = HitboxF:FindFirstChild(o.Name)
                            if b then b:Destroy() end
                        end
                    end
                end
            end
        else
            for _, o in ipairs(Players:GetPlayers()) do
                if o ~= Me and o.Character then
                    local r = o.Character:FindFirstChild("HumanoidRootPart")
                    if r and origSizes[o] ~= nil then
                        pcall(function() r.Size = origSizes[o] end)
                        origSizes[o] = nil
                    end
                end
            end
            for _, b in ipairs(HitboxF:GetChildren()) do pcall(function() b:Destroy() end) end
        end
    end
end)

local Esp = Hub:Tab({Title = "ESP", Icon = "eye", Locked = false})

Esp:Toggle({
    Title = "Chams", Default = false,
    Callback = function(v)
        S.Chams = v
        if not v then for _, c in ipairs(ChamsF:GetChildren()) do c:Destroy() end return end
        task.spawn(function()
            while _G.SealDevRunning and S.Chams do
                local names = {}
                for _, o in ipairs(S.EnemyList) do if not isMate(o) then names[o.Name] = true end end
                for _, o in ipairs(S.EnemyList) do
                    if o.Character and not isMate(o) then
                        local h = ChamsF:FindFirstChild(o.Name)
                        if not h then
                            h = Instance.new("Highlight")
                            h.Name, h.FillTransparency, h.OutlineTransparency, h.DepthMode, h.Parent =
                                o.Name, 0.55, 0.35, Enum.HighlightDepthMode.AlwaysOnTop, ChamsF
                        end
                        h.FillColor, h.OutlineColor, h.Adornee = S.FoeColor, S.FoeColor, o.Character
                    end
                end
                for _, h in ipairs(ChamsF:GetChildren()) do if not names[h.Name] then h:Destroy() end end
                task.wait(0.25)
            end
        end)
    end,
})

Esp:Toggle({
    Title = "Names", Default = false,
    Callback = function(v)
        S.Names = v
        if not v then for _, c in ipairs(NameF:GetChildren()) do c:Destroy() end return end
        task.spawn(function()
            while _G.SealDevRunning and S.Names do
                local names = {}
                for _, o in ipairs(S.EnemyList) do if not isMate(o) then names[o.Name] = true end end
                for _, o in ipairs(S.EnemyList) do
                    if not isMate(o) then
                        local ch = o.Character
                        local t = NameF:FindFirstChild(o.Name)
                        local head = ch and ch:FindFirstChild("Head")
                        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                        if head and hum and hum.Health > 0 then
                            if not t then
                                t = Instance.new("BillboardGui")
                                t.Name, t.Size, t.StudsOffset, t.AlwaysOnTop, t.Parent =
                                    o.Name, UDim2.fromOffset(180, 34), Vector3.new(0, 2.6, 0), true, NameF
                                local l = Instance.new("TextLabel", t)
                                l.Name, l.BackgroundTransparency, l.Size, l.Font =
                                    "name", 1, UDim2.new(1, 0, 1, 0), Enum.Font.GothamBold
                                l.TextScaled, l.TextStrokeTransparency, l.TextColor3 = true, 0.3, S.FoeColor
                            end
                            t.Adornee = head
                            local l = t:FindFirstChild("name")
                            if l then l.Text, l.TextColor3 = o.Name, S.FoeColor end
                        elseif t then t:Destroy() end
                    end
                end
                for _, t in ipairs(NameF:GetChildren()) do if not names[t.Name] then t:Destroy() end end
                task.wait(0.25)
            end
        end)
    end,
})

local tracerConn
Esp:Toggle({
    Title = "Tracers", Default = false,
    Callback = function(v)
        S.Tracers = v
        if tracerConn then tracerConn:Disconnect(); tracerConn = nil end
        if not v then for _, c in ipairs(TracerF:GetChildren()) do c:Destroy() end return end
        tracerConn = Run.RenderStepped:Connect(function()
            if not _G.SealDevRunning or not S.Tracers then return end
            local r = Me.Character and Me.Character:FindFirstChild("HumanoidRootPart")
            if not r then return end
            local names = {}
            for _, o in ipairs(S.EnemyList) do if not isMate(o) then names[o.Name] = true end end
            for _, o in ipairs(S.EnemyList) do
                if not isMate(o) then
                    local ch = o.Character
                    local l = TracerF:FindFirstChild(o.Name)
                    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                    if hrp and hum and hum.Health > 0 then
                        if not l then
                            l = Instance.new("LineHandleAdornment")
                            l.Name, l.Thickness, l.ZIndex, l.AlwaysOnTop, l.Parent =
                                o.Name, 1.5, 10, true, TracerF
                        end
                        l.Color3, l.Adornee = S.FoeColor, WS.Terrain
                        l.CFrame = CFrame.lookAt(r.Position, hrp.Position)
                        l.Length = (r.Position - hrp.Position).Magnitude
                    elseif l then l:Destroy() end
                end
            end
            for _, l in ipairs(TracerF:GetChildren()) do if not names[l.Name] then l:Destroy() end end
        end)
    end,
})

Esp:Colorpicker({
    Title = "Enemy Color", Default = Color3.fromRGB(255, 0, 0), Transparency = 0,
    Callback = function(c) S.FoeColor = c end,
})

local function playerFromHit(inst)
    local cur = inst
    while cur and cur ~= WS do
        if cur:FindFirstChildOfClass("Humanoid") then
            local p = Players:GetPlayerFromCharacter(cur)
            if p then return p, cur end
        end
        cur = cur.Parent
    end
end

local function validEnemy(p, ch)
    if not p or p == Me then return false end
    ch = ch or p.Character
    if not ch then return false end
    if isMate(p) then return false end
    local h = ch:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if CS:HasTag(ch, "Invulnerable") then return false end
    return true
end

local lastClick = 0
Run.Heartbeat:Connect(function()
    if not _G.SealDevRunning or not S.Trigger or not S.InMatch then return end
    local myCh = Me.Character; if not myCh then return end
    local gun = equippedGun(); if not gun then return end
    local cd = weaponCD(gun)
    local now = os.clock()
    if now - lastClick < cd then return end
    local cam = WS.CurrentCamera; if not cam then return end
    local mp = UIS:GetMouseLocation()
    local ray = cam:ViewportPointToRay(mp.X, mp.Y)
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances, rp.IgnoreWater = Enum.RaycastFilterType.Exclude, {myCh}, true
    local res = WS:Raycast(ray.Origin, ray.Direction * 2000, rp)
    if not res then return end
    local p, ch = playerFromHit(res.Instance)
    if not p or not ch or not validEnemy(p, ch) then return end
    local muzzle = gun:FindFirstChild("Muzzle", true)
    local mp2 = (muzzle and muzzle:IsA("BasePart") and muzzle.WorldPosition) or rayOrigin(myCh)
    if not mp2 then return end
    local vis, part = bodyLos(mp2, ch)
    if not vis then return end
    if click() then
        lastClick = now
        if part then pcall(drawTracer, mp2, part.Position) end
    end
end)

local Fight = Hub:Tab({Title = "Fight", Icon = "crosshair", Locked = false})
Fight:Section({Title = "TriggerBot"})
Fight:Toggle({Title = "TriggerBot (human)", Default = false, Callback = function(v) S.Trigger = v end})
Fight:Section({Title = "Hitbox"})
Fight:Toggle({
    Title = "Hitbox Expander", Default = false,
    Callback = function(v) S.HitboxOn = v; if not v then restoreHitboxes() end end,
})
Fight:Toggle({
    Title = "Show Hitboxes", Default = false,
    Callback = function(v)
        S.HitboxShow = v
        for _, b in ipairs(HitboxF:GetChildren()) do pcall(function() b.Visible = v end) end
    end,
})
Fight:Slider({Title = "Hitbox Size", Step = 1, Value = {Min = 3, Max = 150, Default = 8}, Callback = function(v) S.HitboxSize = v end})

local savedHbx, savedHbxSize, GemsToggle, LeftToggle, RightToggle

local function lobby() return WS:FindFirstChild("Lobby") end

local function padIs1v1(pad)
    for _, d in ipairs(pad:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local t = d.Text
            local den = t:match("^%s*%d+%s*/%s*(%d+)%s*$")
            if den and tonumber(den) == 1 then return true end
            if t:lower():find("1v1", 1, true) then return true end
        end
    end
    for _, a in ipairs(pad:GetAttributes()) do
        local v = pad:GetAttribute(a)
        local al = a:lower()
        if typeof(v) == "number" and v == 1
            and (al:find("max") or al:find("capacity") or al:find("limit") or al:find("team"))
            and not al:find("character") then
            return true
        end
    end
    return false
end

local function targetPad()
    local lb = lobby(); if not lb then return end
    local dg = lb:FindFirstChild("DuelRingsGroup"); if not dg then return end
    if S.Pad ~= "Left" and S.Pad ~= "Right" then return end
    local cands = {}
    for _, ring in ipairs(dg:GetChildren()) do
        if ring.Name == "DuelRing" then
            local pads = {}
            for _, c in ipairs(ring:GetChildren()) do
                if c:IsA("Model") and c.Name == "DuelPad" and c.PrimaryPart then pads[#pads + 1] = c end
            end
            if #pads >= 2 then
                local ok1v1 = false
                for _, p in ipairs(pads) do if padIs1v1(p) then ok1v1 = true; break end end
                if not ok1v1 then
                    for _, d in ipairs(ring:GetDescendants()) do
                        if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:lower():find("1v1", 1, true) then ok1v1 = true; break end
                    end
                end
                if ok1v1 then
                    table.sort(pads, function(a, b) return a.PrimaryPart.Position.X < b.PrimaryPart.Position.X end)
                    local mine = (S.Pad == "Left") and pads[1] or pads[#pads]
                    local other = (S.Pad == "Left") and pads[#pads] or pads[1]
                    local c1 = mine:GetAttribute("CharacterCount") or 0
                    local c2 = other:GetAttribute("CharacterCount") or 0
                    local score = (c2 > 0 and 100 or 0) + (c1 == 0 and 10 or 0)
                    cands[#cands + 1] = {pad = mine, score = score}
                end
            end
        end
    end
    if #cands == 0 then return end
    table.sort(cands, function(a, b) return a.score > b.score end)
    return cands[1].pad
end

local function tpSafe()
    local lb = lobby(); if not lb then return end
    local hrp = Me.Character and Me.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = Vector3.new(0, 500, 0)
    local sp = lb:FindFirstChildWhichIsA("SpawnLocation")
    if sp then pos = sp.Position
    else
        local bp = lb:FindFirstChildWhichIsA("BasePart")
        if bp then pos = bp.Position + Vector3.new(0, 10, 0) end
    end
    hrp.CFrame = CFrame.new(pos)
end

local function shootAt(enemy)
    local myCh = Me.Character; if not myCh then return false end
    local gun = equippedGun()
    if not gun then equipGun(); return false end
    local eCh = enemy.Character
    local head = eCh and eCh:FindFirstChild("Head")
    if not head then return false end
    local hum = eCh:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if CS:HasTag(eCh, "Invulnerable") then return false end
    local org = rayOrigin(myCh); if not org then return false end
    local tp = head.Position + Vector3.new(
        (math.random() - 0.5) * 0.6, (math.random() - 0.5) * 0.6, (math.random() - 0.5) * 0.6)
    pcall(drawTracer, org, tp)
    local sg = Remotes and Remotes:FindFirstChild("ShootGun")
    if sg then pcall(function() sg:FireServer(org, tp, head, tp) end) end
    local snd = gun:FindFirstChild("Fire")
    if snd and snd:IsA("Sound") then pcall(function() snd:Play() end) end
    return true
end

local function farmOff()
    S.LastShot = {}; S.LastMatch = nil
    pcall(restoreHitboxes)
    antiAfkStop()
end

local function lockPadLocks()
    if S.Pad == "Left" then
        if LeftToggle and LeftToggle.Unlock then LeftToggle:Unlock() end
        if RightToggle and RightToggle.Lock then RightToggle:Lock() end
    elseif S.Pad == "Right" then
        if LeftToggle and LeftToggle.Lock then LeftToggle:Lock() end
        if RightToggle and RightToggle.Unlock then RightToggle:Unlock() end
    else
        if LeftToggle and LeftToggle.Unlock then LeftToggle:Unlock() end
        if RightToggle and RightToggle.Unlock then RightToggle:Unlock() end
    end
end

local Farm = Hub:Tab({Title = "Auto Farm", Icon = "wheat", Locked = false})
Farm:Section({Title = "Pad Selector"})

LeftToggle = Farm:Toggle({
    Title = "Left Pad", Default = false,
    Callback = function(v)
        if v then
            if S.Pad == "Right" then LeftToggle:Set(false); return end
            S.Pad, S.LastPadTp = "Left", 0
            lockPadLocks()
        elseif S.Pad == "Left" then
            S.Pad = nil; lockPadLocks()
        end
    end,
})

RightToggle = Farm:Toggle({
    Title = "Right Pad", Default = false,
    Callback = function(v)
        if v then
            if S.Pad == "Left" then RightToggle:Set(false); return end
            S.Pad, S.LastPadTp = "Right", 0
            lockPadLocks()
        elseif S.Pad == "Right" then
            S.Pad = nil; lockPadLocks()
        end
    end,
})

Farm:Section({Title = "Gems Farm"})
GemsToggle = Farm:Toggle({
    Title = "Gems farm", Default = false,
    Callback = function(v)
        if v then
            S.Farm = "Gems"
            savedHbx, savedHbxSize = S.HitboxOn, S.HitboxSize
            S.HitboxOn, S.HitboxSize = true, 100
            S.LastShot, S.RoundStart, S.LastTp, S.LastMatch = {}, 0, 0, nil
            antiAfkStart()
        elseif S.Farm == "Gems" then
            S.Farm = nil; farmOff()
            S.HitboxOn, S.HitboxSize = savedHbx or false, savedHbxSize or 8
        end
    end,
})

Run.Heartbeat:Connect(function()
    if not _G.SealDevRunning or S.Farm ~= "Gems" then return end
    local m = Me:GetAttribute("Match")
    if m == nil or m == false then return end
    if S.LastMatch ~= m then S.LastMatch = m; S.RoundStart = os.clock(); S.LastShot = {}; S.LastTp = 0 end
    local myCh = Me.Character; if not myCh then return end
    local gun = equippedGun(); if not gun then return end
    local cd = weaponCD(gun)
    local now = os.clock()
    for _, o in ipairs(S.EnemyList) do
        if not isMate(o) then
            local last = S.LastShot[o.UserId]
            if not last or now - last >= cd then
                if shootAt(o) then S.LastShot[o.UserId] = now end
            end
        end
    end
end)

task.spawn(function()
    while _G.SealDevRunning do
        task.wait(0.1)
        if not _G.SealDevRunning then break end
        if S.Farm then
            local m = Me:GetAttribute("Match")
            local inM = m ~= nil and m ~= false
            if inM then
                if S.LastMatch ~= m then S.LastMatch = m; S.RoundStart = os.clock(); S.LastShot = {}; S.LastTp = 0 end
                if os.clock() - (S.LastTp or 0) >= 10 then tpSafe(); S.LastTp = os.clock() end
                if not equippedGun() then equipGun() end
            else
                S.LastMatch = nil
                if S.Pad and os.clock() - (S.LastPadTp or 0) >= 10 then
                    local pad = targetPad()
                    if pad then
                        local r = Me.Character and Me.Character:FindFirstChild("HumanoidRootPart")
                        if r then r.CFrame = CFrame.new(pad.PrimaryPart.Position + Vector3.new(0, 5, 0)) end
                    end
                    S.LastPadTp = os.clock()
                end
            end
        end
    end
end)

Me.CharacterAdded:Connect(function()
    if S.Farm then S.RoundStart, S.LastTp, S.LastMatch, S.LastPadTp = 0, 0, nil, 0 end
end)

do
    local Duping = Hub:Tab({Title = "Duping", Icon = "copy", Locked = false})
    pcall(function()
        Duping:Paragraph({
            Title = "@.sealer. dm to get the duping script for cheap",
            Desc = "",
        })
    end)
end

pcall(function()
    Hub:OnDestroy(function()
        _G.SealDevRunning, _G.SealDevLiteLoaded = false, nil
        S.Farm, S.Pad, S.Trigger, S.HitboxOn, S.Chams, S.Names, S.Tracers =
            nil, nil, false, false, false, false, false
        pcall(restoreHitboxes); pcall(farmOff); antiAfkStop()
        if tracerConn then pcall(function() tracerConn:Disconnect() end) end
        for _, f in ipairs({ChamsF, TracerF, NameF, HitboxF}) do pcall(function() f:ClearAllChildren() end) end
    end)
end)

pcall(function()
    UI:AddTheme({
        Name = "sealdev", Accent = Color3.fromHex("#8a63ff"), Background = Color3.fromHex("#0d0d12"),
        Text = Color3.fromHex("#e7eefc"), Button = Color3.fromHex("#171722"), Icon = Color3.fromHex("#a3b8e8"),
        Hover = Color3.fromHex("#8a63ff"), Toggle = Color3.fromHex("#171722"), ToggleBar = Color3.fromHex("#8a63ff"),
        Slider = Color3.fromHex("#171722"), SliderThumb = Color3.fromHex("#8a63ff"),
    })
    UI:SetTheme("sealdev")
end)

local function finishLoadingAnimation()
    if not container or not container.Parent then return end
    if not root then failAnim("Hub.UIElements.Main not found"); return end

    local main = root:WaitForChild("Main", 5)
    if not main then failAnim("WindUI structure changed: root.Main not found"); return end

    do
        local deadline = os.clock() + 5
        while not main.Visible and os.clock() < deadline do task.wait() end
    end

    do
        local timeout, stableFramesNeeded = 4, 3
        local t0, lastSize, stable = os.clock(), nil, 0
        while os.clock() - t0 < timeout do
            task.wait()
            local sz = root.AbsoluteSize
            if lastSize and sz == lastSize then
                stable += 1
                if stable >= stableFramesNeeded then break end
            else
                stable, lastSize = 0, sz
            end
        end
    end

    do
        local fadeOutInfo = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        local tSealText  = TS:Create(sealText,    fadeOutInfo, {TextTransparency = 1})
        local tDevText   = TS:Create(devText,     fadeOutInfo, {TextTransparency = 1})
        local tDevBadge  = TS:Create(devBadge,    fadeOutInfo, {BackgroundTransparency = 1})
        local tLoading   = TS:Create(loadingText, fadeOutInfo, {TextTransparency = 1})
        tSealText:Play(); tDevText:Play(); tDevBadge:Play(); tLoading:Play()
        tSealText.Completed:Wait()
        if textGroup and textGroup.Parent then textGroup:Destroy() end
        if loadingText and loadingText.Parent then loadingText:Destroy() end
    end

    local radius = 16
    do
        local r = Hub.UICorner
        if typeof(r) == "number" then radius = r
        elseif typeof(r) == "Instance" and r.CornerRadius then radius = r.CornerRadius.Offset
        else
            local c = root:FindFirstChildWhichIsA("UICorner", true)
            if c then radius = c.CornerRadius.Offset end
        end
    end

    local scale = 1
    do
        if type(Hub.GetUIScale) == "function" then
            local okS, s = pcall(function() return Hub:GetUIScale() end)
            if okS and type(s) == "number" then scale = s end
        end
        if scale == 1 then
            local sc = root:FindFirstChildWhichIsA("UIScale", true)
            if sc then scale = sc.Scale end
        end
    end

    local targetPos  = root.AbsolutePosition - loadGui.AbsolutePosition
    local targetSize = root.AbsoluteSize

    local shrinkInfo = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    local shrinkTween = TS:Create(container, shrinkInfo, {
        Position = UDim2.fromOffset(targetPos.X, targetPos.Y),
        Size = UDim2.fromOffset(targetSize.X, targetSize.Y),
    })
    local cornerTween = TS:Create(containerCorner, shrinkInfo, {
        CornerRadius = UDim.new(0, radius * scale),
    })
    local sealShrinkTween = TS:Create(sealImage, shrinkInfo, {
        Size = UDim2.fromOffset(180, 180),
    })
    shrinkTween:Play(); cornerTween:Play(); sealShrinkTween:Play()
    shrinkTween.Completed:Wait()

    local fadeInfo = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    local groupFade = TS:Create(container, fadeInfo, {GroupTransparency = 1})
    groupFade:Play()
    groupFade.Completed:Wait()

    if container and container.Parent then pcall(function() container:Destroy() end) end
    if loadGui and loadGui.Parent then pcall(function() loadGui:Destroy() end) end
    _G.SealLoadGui = nil
end

if root then
    task.spawn(function() pcall(finishLoadingAnimation) end)
else
    failAnim("Hub.UIElements.Main not found")
end
