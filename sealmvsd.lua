local MIN_KILL_COOLDOWN = 0.5
local LOGO = "rbxassetid://131261307870420"
local DISCORD_LINK = "https://discord.gg/xhn6WaHzs5"
local DEFAULT_WALKSPEED = 32

if _G.SealDevLiteLoaded then
    warn("[SealDev] Already loaded")
    return
end
_G.SealDevLiteLoaded = true
_G.SealDevRunning = true

local loadingGui = nil
local loadingConnections = {}
local loadingActive = true
local loadingFinished = false

local function finishLoading()
    if loadingFinished then return end
    loadingFinished = true
    if not loadingGui or not loadingGui.Parent then return end
    local ts = game:GetService("TweenService")
    local bg = loadingGui:FindFirstChild("bg")
    local logoImage = loadingGui:FindFirstChild("logoImage")
    local fadeOutInfo = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
    if bg then ts:Create(bg, fadeOutInfo, { BackgroundTransparency = 1 }):Play() end
    if logoImage then ts:Create(logoImage, fadeOutInfo, { ImageTransparency = 1 }):Play() end
    task.delay(0.4, function()
        loadingActive = false
        for _, conn in ipairs(loadingConnections) do
            if typeof(conn) == "RBXScriptConnection" then
                pcall(function() conn:Disconnect() end)
            end
        end
        loadingConnections = {}
        if loadingGui then loadingGui:Destroy() end
    end)
end

do
    local lp = game:GetService("Players").LocalPlayer
    local pg = lp:WaitForChild("PlayerGui")
    local ts = game:GetService("TweenService")

    loadingGui = Instance.new("ScreenGui")
    loadingGui.Name = "SealDevLoading"
    loadingGui.ResetOnSpawn = false
    loadingGui.IgnoreGuiInset = true
    loadingGui.DisplayOrder = 999999
    loadingGui.Parent = pg

    local bg = Instance.new("Frame")
    bg.Name = "bg"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bg.BackgroundTransparency = 1
    bg.BorderSizePixel = 0
    bg.ZIndex = 1
    bg.Parent = loadingGui

    local logoImage = Instance.new("ImageLabel")
    logoImage.Name = "logoImage"
    logoImage.AnchorPoint = Vector2.new(0.5, 0.5)
    logoImage.Position = UDim2.new(0.5, 0, 0.5, -60)
    logoImage.Size = UDim2.new(0, 150, 0, 150)
    logoImage.BackgroundTransparency = 1
    logoImage.Image = LOGO
    logoImage.ImageTransparency = 1
    logoImage.ScaleType = Enum.ScaleType.Fit
    logoImage.ZIndex = 5
    logoImage.Parent = loadingGui

    local author = Instance.new("TextLabel")
    author.Name = "author"
    author.AnchorPoint = Vector2.new(0.5, 0.5)
    author.Position = UDim2.new(0.5, 0, 0.5, 60)
    author.Size = UDim2.new(0, 400, 0, 30)
    author.BackgroundTransparency = 1
    author.Text = "by SealDev — Lite"
    author.TextColor3 = Color3.fromRGB(160, 160, 200)
    author.Font = Enum.Font.Gotham
    author.TextSize = 16
    author.TextTransparency = 1
    author.ZIndex = 5
    author.Parent = loadingGui

    local FADE = TweenInfo.new(0.27, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    ts:Create(bg, FADE, { BackgroundTransparency = 0 }):Play()
    task.wait(0.2)
    ts:Create(logoImage, FADE, { ImageTransparency = 0 }):Play()
    task.wait(0.2)
    ts:Create(author, FADE, { TextTransparency = 0.2 }):Play()
end

local ok, UI = pcall(function()
    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
end)
if not ok or not UI then
    warn("[SealDev] WindUI failed:", UI)
    _G.SealDevLiteLoaded = nil
    _G.SealDevRunning = false
    finishLoading()
    return
end

local Hub
do
    local ok2, res = pcall(function()
        return UI:CreateWindow({
            Title = "SealDev Lite", Icon = LOGO, Author = "SealDev",
            Folder = "SealDevConfigs", Size = UDim2.fromOffset(540, 420),
            ToggleKey = Enum.KeyCode.LeftControl, Theme = "Dark",
            Transparent = false, Resizable = true, SideBarWidth = 160,
            User = { Enabled = true, Anonymous = true },
        })
    end)
    if not ok2 or not res then
        warn("[SealDev] CreateWindow failed:", res)
        _G.SealDevLiteLoaded = nil
        _G.SealDevRunning = false
        finishLoading()
        return
    end
    Hub = res
end

pcall(function()
    Hub:EditOpenButton({
        Title = "Open SealDev", Icon = LOGO, CornerRadius = UDim.new(0, 10),
        Color = ColorSequence.new(Color3.fromHex("#8a63ff"), Color3.fromHex("#cfe6ff")),
        Enabled = true, Draggable = true,
    })
end)

local PlayersService      = game:GetService("Players")
local RS                  = game:GetService("ReplicatedStorage")
local WorkspaceService    = game:GetService("Workspace")
local RunServiceRef       = game:GetService("RunService")
local UserInputServiceRef = game:GetService("UserInputService")
local VirtualUserService  = game:GetService("VirtualUser")
local CoreGuiRef          = game:GetService("CoreGui")
local TweenServiceRef     = game:GetService("TweenService")
local DebrisService       = game:GetService("Debris")
local CollectionServiceRef = game:GetService("CollectionService")
local MyPlayer            = PlayersService.LocalPlayer

local S = {
    InMatch = false, EnemyList = {}, EnemySet = {},
    HitboxOn = false, HitboxShow = false, HitboxSize = 8,
    HitboxColor = Color3.fromRGB(255, 0, 0),
    CharmESP = false, NameESP = false, TracerESP = false,
    MateColor = Color3.fromRGB(255, 255, 255), FoeColor = Color3.fromRGB(0, 0, 0),
    TriggerOn = false,
    FarmMode = nil, 
    FarmLastShot = {},
    FarmLastMatch = nil, FarmRoundStart = 0, FarmLastTeleport = 0, FarmLastPadTeleport = 0,
    PadMode = nil,
}

local antiAfkConn = nil
local antiAfkThread = nil

local function startAntiAfk()
    if antiAfkConn then return end
    
    antiAfkConn = MyPlayer.Idled:Connect(function()
        pcall(function()
            VirtualUserService:CaptureController()
            VirtualUserService:ClickButton2(Vector2.new())
        end)
    end)
    
    if not antiAfkThread or coroutine.status(antiAfkThread) == "dead" then
        antiAfkThread = task.spawn(function()
            while _G.SealDevRunning and S.FarmMode ~= nil do
                task.wait(30)
                if S.FarmMode then
                    pcall(function()
                        VirtualUserService:CaptureController()
                        VirtualUserService:ClickButton2(Vector2.new())
                        local char = MyPlayer.Character
                        if char then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum then
                                hum.Jump = true
                            end
                        end
                    end)
                end
            end
        end)
    end
end

local function stopAntiAfk()
    if antiAfkConn then
        antiAfkConn:Disconnect()
        antiAfkConn = nil
    end
    if antiAfkThread then
        pcall(function() task.cancel(antiAfkThread) end)
        antiAfkThread = nil
    end
end

local function FindGun()
    for _, c in ipairs({ MyPlayer:FindFirstChildOfClass("Backpack"), MyPlayer.Character }) do
        if c then
            for _, t in ipairs(c:GetChildren()) do
                if t:IsA("Tool") and t:FindFirstChild("Fire") and t:FindFirstChild("Reload") then
                    return t
                end
            end
        end
    end
    return nil
end

local function getEquippedGun()
    local char = MyPlayer.Character
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t:FindFirstChild("Fire") and t:FindFirstChild("Reload") then
            return t
        end
    end
    return nil
end

local function equipGun()
    local char = MyPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local gun = FindGun()
    if gun then pcall(function() hum:EquipTool(gun) end) end
end

local function isTeammate(other)
    if not other or other == MyPlayer then return true end
    if other.Team and MyPlayer.Team and other.Team == MyPlayer.Team then return true end
    local myTC, otherTC = MyPlayer.TeamColor, other.TeamColor
    if myTC and otherTC and myTC == otherTC then
        if myTC ~= BrickColor.new("Medium stone grey") and myTC ~= BrickColor.new("White") then
            return true
        end
    end
    for _, attr in ipairs({"Team","team","Side","side"}) do
        local a, b = MyPlayer:GetAttribute(attr), other:GetAttribute(attr)
        if a ~= nil and b ~= nil and a == b then return true end
    end
    return false
end

local RemoteFolder = RS:WaitForChild("Remotes", 10)
local BulletRendererColor = Color3.fromRGB(255, 255, 255)

local function BulletRenderer(origin, targetPos)
    local function CreatePseudoPart(cf)
        local p = Instance.new("Part")
        p.Size = Vector3.new(0.1, 0.1, 0.1)
        p.Transparency = 1
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.Anchored = true
        p.CFrame = cf
        p.Parent = WorkspaceService
        return p
    end
    local startPart = CreatePseudoPart(CFrame.lookAt(origin, targetPos) * CFrame.new(0, 0, -1))
    local endPart = CreatePseudoPart(CFrame.new(targetPos))
    local beam = Instance.new("Beam")
    beam.Texture = ""
    beam.TextureLength = 1
    beam.TextureMode = Enum.TextureMode.Stretch
    beam.TextureSpeed = 0
    beam.Color = ColorSequence.new(BulletRendererColor)
    beam.LightEmission = 1
    beam.LightInfluence = 0
    beam.Brightness = 5
    beam.Width0 = 0
    beam.Width1 = 0
    local att0 = Instance.new("Attachment", startPart)
    local att1 = Instance.new("Attachment", endPart)
    beam.Attachment0 = att0
    beam.Attachment1 = att1
    beam.Parent = startPart
    startPart:SetAttribute("SealDevMine", true)
    endPart:SetAttribute("SealDevMine", true)
    local fadeIn = TweenServiceRef:Create(beam, TweenInfo.new(0.05, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
        Width0 = 0.3, Width1 = 0.6
    })
    local fadeOut = TweenServiceRef:Create(beam, TweenInfo.new(0.1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
        Width0 = 0, Width1 = 0
    })
    fadeIn:Play()
    fadeIn.Completed:Connect(function() fadeOut:Play() end)
    DebrisService:AddItem(startPart, 0.3)
    DebrisService:AddItem(endPart, 0.3)
end

local function CharacterRayOrigin(char)
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    return (hrp.CFrame * CFrame.new(0, 0, hrp.Size.Z / 2)).Position
end

local function hasClearLOS(muzzlePos, targetChar, targetPoint)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { MyPlayer.Character }
    params.IgnoreWater = true
    local dir = targetPoint - muzzlePos
    if dir.Magnitude < 0.1 then return true end
    local res = WorkspaceService:Raycast(muzzlePos, dir, params)
    if res then
        return res.Instance:IsDescendantOf(targetChar)
    end
    return true
end

local function hasBodyLOS(muzzlePos, targetChar)
    for _, name in ipairs({"Head", "UpperTorso", "Torso", "LowerTorso"}) do
        local part = targetChar:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            if hasClearLOS(muzzlePos, targetChar, part.Position) then
                return true, part
            end
        end
    end
    return false, nil
end

local function realClick()
    if typeof(mouse1click) == "function" then
        local ok1 = pcall(mouse1click)
        if ok1 then return true end
    end
    if typeof(mouse1press) == "function" and typeof(mouse1release) == "function" then
        local ok2 = pcall(function()
            mouse1press()
            task.wait(0.01)
            mouse1release()
        end)
        if ok2 then return true end
    end
    if VirtualUserService then
        local loc = UserInputServiceRef:GetMouseLocation()
        local ok3 = pcall(function() VirtualUserService:ClickButton1(loc) end)
        if ok3 then return true end
    end
    return false
end

local function getWeaponCooldown(gun)
    if not gun then return MIN_KILL_COOLDOWN end
    for _, attr in ipairs({"Cooldown", "FireCooldown", "ShootCooldown", "ReloadTime"}) do
        local v = gun:GetAttribute(attr)
        if v and typeof(v) == "number" and v > 0 then
            return math.max(v, 0.05)
        end
    end
    local fr = gun:GetAttribute("FireRate")
    if fr and typeof(fr) == "number" and fr > 0 then
        return math.max(1 / fr, 0.05)
    end
    return MIN_KILL_COOLDOWN
end

pcall(function()
    for _, p in ipairs(PlayersService:GetPlayers()) do
        if p ~= MyPlayer and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if r and r.Size.Magnitude > 6 then
                r.Size = Vector3.new(2, 2, 1)
            end
        end
    end
end)

task.spawn(function()
    while _G.SealDevRunning do
        task.wait(0.15)
        if not _G.SealDevRunning then break end
        local cm = MyPlayer:GetAttribute("Match")
        local inMatch = cm ~= nil and cm ~= false
        S.InMatch = inMatch
        local list = {}
        if inMatch then
            for _, o in ipairs(PlayersService:GetPlayers()) do
                if o ~= MyPlayer and o:GetAttribute("Match") == cm then
                    local b = o.Character
                    local h = b and b:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 and not isTeammate(o) then
                        list[#list + 1] = o
                    end
                end
            end
        else
            S.FarmLastShot = {}
        end
        local same = #list == #S.EnemyList
        if same then
            for i = 1, #list do
                if list[i] ~= S.EnemyList[i] then same = false; break end
            end
        end
        if not same then
            S.EnemyList = list
            local set = {}
            for _, p in ipairs(list) do set[p.UserId] = true end
            S.EnemySet = set
        end
    end
end)

local function ensureFolder(name)
    local f = CoreGuiRef:FindFirstChild(name)
    if not f then
        f = Instance.new("Folder")
        f.Name = name
        pcall(function() f.Parent = CoreGuiRef end)
    end
    for _, c in ipairs(f:GetChildren()) do pcall(function() c:Destroy() end) end
    return f
end

local CharmFolder  = ensureFolder("SealDevCharm")
local TracerFolder = ensureFolder("SealDevTracer")
local NameFolder   = ensureFolder("SealDevInfo")
local HitboxFolder = ensureFolder("SealDevHitbox")

local origHRPSizes = setmetatable({}, { __mode = "k" })

local function restoreAllHitboxes()
    for _, o in ipairs(PlayersService:GetPlayers()) do
        if o ~= MyPlayer and o.Character then
            local r = o.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local orig = origHRPSizes[o]
                pcall(function() r.Size = orig or Vector3.new(2, 2, 1) end)
            end
        end
    end
    origHRPSizes = setmetatable({}, { __mode = "k" })
    for _, b in ipairs(HitboxFolder:GetChildren()) do pcall(function() b:Destroy() end) end
end

task.spawn(function()
    while _G.SealDevRunning do
        task.wait(0.1)
        if not _G.SealDevRunning then break end
        if S.HitboxOn then
            local s = Vector3.new(S.HitboxSize, S.HitboxSize, S.HitboxSize)
            local es = S.EnemySet
            for _, o in ipairs(PlayersService:GetPlayers()) do
                if o ~= MyPlayer and o.Character then
                    local r = o.Character:FindFirstChild("HumanoidRootPart")
                    if r then
                        if es[o.UserId] and not isTeammate(o) then
                            if origHRPSizes[o] == nil then origHRPSizes[o] = r.Size end
                            if r.Size ~= s then r.Size = s end
                            local b = HitboxFolder:FindFirstChild(o.Name)
                            if not b then
                                b = Instance.new("BoxHandleAdornment")
                                b.Name = o.Name
                                b.Adornee = r
                                b.AlwaysOnTop = true
                                b.ZIndex = 10
                                b.Color3 = S.HitboxColor
                                b.Transparency = 0.7
                                b.Visible = S.HitboxShow
                                b.Size = s
                                b.Parent = HitboxFolder
                            else
                                b.Adornee = r
                                b.Size = s
                                b.Visible = S.HitboxShow
                                b.Color3 = S.HitboxColor
                            end
                        else
                            if origHRPSizes[o] ~= nil then
                                if r.Size ~= origHRPSizes[o] then r.Size = origHRPSizes[o] end
                                origHRPSizes[o] = nil
                            elseif r.Size ~= Vector3.new(2, 2, 1) then
                                r.Size = Vector3.new(2, 2, 1)
                            end
                            local b = HitboxFolder:FindFirstChild(o.Name)
                            if b then b:Destroy() end
                        end
                    end
                end
            end
        else
            for _, o in ipairs(PlayersService:GetPlayers()) do
                if o ~= MyPlayer and o.Character then
                    local r = o.Character:FindFirstChild("HumanoidRootPart")
                    if r and origHRPSizes[o] ~= nil then
                        pcall(function() r.Size = origHRPSizes[o] end)
                        origHRPSizes[o] = nil
                    end
                end
            end
            for _, b in ipairs(HitboxFolder:GetChildren()) do pcall(function() b:Destroy() end) end
        end
    end
end)

local EspPage = Hub:Tab({ Title = "ESP", Icon = "eye", Locked = false })

EspPage:Toggle({
    Title = "Chams", Default = false,
    Callback = function(v)
        S.CharmESP = v
        if not v then
            for _, c in ipairs(CharmFolder:GetChildren()) do c:Destroy() end
            return
        end
        task.spawn(function()
            while _G.SealDevRunning and S.CharmESP do
                if not _G.SealDevRunning then break end
                local nameSet = {}
                for _, o in ipairs(S.EnemyList) do
                    if not isTeammate(o) then nameSet[o.Name] = true end
                end
                for _, o in ipairs(S.EnemyList) do
                    if o.Character and not isTeammate(o) then
                        local m = CharmFolder:FindFirstChild(o.Name)
                        if not m then
                            m = Instance.new("Highlight")
                            m.Name = o.Name
                            m.FillTransparency = 0.55
                            m.OutlineTransparency = 0.35
                            m.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            m.Parent = CharmFolder
                        end
                        m.FillColor = S.FoeColor
                        m.OutlineColor = S.FoeColor
                        m.Adornee = o.Character
                    end
                end
                for _, m in ipairs(CharmFolder:GetChildren()) do
                    if not nameSet[m.Name] then m:Destroy() end
                end
                task.wait(0.25)
            end
        end)
    end,
})

EspPage:Toggle({
    Title = "Names", Default = false,
    Callback = function(v)
        S.NameESP = v
        if not v then
            for _, c in ipairs(NameFolder:GetChildren()) do c:Destroy() end
            return
        end
        task.spawn(function()
            while _G.SealDevRunning and S.NameESP do
                if not _G.SealDevRunning then break end
                local nameSet = {}
                for _, o in ipairs(S.EnemyList) do
                    if not isTeammate(o) then nameSet[o.Name] = true end
                end
                for _, o in ipairs(S.EnemyList) do
                    if not isTeammate(o) then
                        local b = o.Character
                        local t = NameFolder:FindFirstChild(o.Name)
                        if b and b:FindFirstChild("Head") and b:FindFirstChildOfClass("Humanoid") and b.Humanoid.Health > 0 then
                            if not t then
                                t = Instance.new("BillboardGui")
                                t.Name = o.Name
                                t.Size = UDim2.fromOffset(180, 34)
                                t.StudsOffset = Vector3.new(0, 2.6, 0)
                                t.AlwaysOnTop = true
                                t.Parent = NameFolder
                                local l = Instance.new("TextLabel")
                                l.Name = "name"
                                l.BackgroundTransparency = 1
                                l.Size = UDim2.new(1, 0, 1, 0)
                                l.Font = Enum.Font.GothamBold
                                l.TextScaled = true
                                l.TextStrokeTransparency = 0.3
                                l.TextColor3 = S.FoeColor
                                l.Parent = t
                            end
                            t.Adornee = b.Head
                            local l = t:FindFirstChild("name")
                            if l then l.Text = o.Name; l.TextColor3 = S.FoeColor end
                        elseif t then
                            t:Destroy()
                        end
                    end
                end
                for _, m in ipairs(NameFolder:GetChildren()) do
                    if not nameSet[m.Name] then m:Destroy() end
                end
                task.wait(0.25)
            end
        end)
    end,
})

local TracerConn
EspPage:Toggle({
    Title = "Tracers", Default = false,
    Callback = function(v)
        S.TracerESP = v
        if TracerConn then TracerConn:Disconnect(); TracerConn = nil end
        if not v then
            for _, c in ipairs(TracerFolder:GetChildren()) do c:Destroy() end
            return
        end
        TracerConn = RunServiceRef.RenderStepped:Connect(function()
            if not _G.SealDevRunning or not S.TracerESP then return end
            local r = MyPlayer.Character and MyPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not r then return end
            local nameSet = {}
            for _, o in ipairs(S.EnemyList) do
                if not isTeammate(o) then nameSet[o.Name] = true end
            end
            for _, o in ipairs(S.EnemyList) do
                if not isTeammate(o) then
                    local b = o.Character
                    local l = TracerFolder:FindFirstChild(o.Name)
                    if b and b:FindFirstChild("HumanoidRootPart") and b:FindFirstChildOfClass("Humanoid") and b.Humanoid.Health > 0 then
                        if not l then
                            l = Instance.new("LineHandleAdornment")
                            l.Name = o.Name
                            l.Thickness = 1.5
                            l.ZIndex = 10
                            l.AlwaysOnTop = true
                            l.Parent = TracerFolder
                        end
                        l.Color3 = S.FoeColor
                        l.Adornee = WorkspaceService.Terrain
                        l.CFrame = CFrame.lookAt(r.Position, b.HumanoidRootPart.Position)
                        l.Length = (r.Position - b.HumanoidRootPart.Position).Magnitude
                    elseif l then
                        l:Destroy()
                    end
                end
            end
            for _, l in ipairs(TracerFolder:GetChildren()) do
                if not nameSet[l.Name] then l:Destroy() end
            end
        end)
    end,
})

EspPage:Colorpicker({
    Title = "Enemy Color", Default = Color3.fromRGB(255, 0, 0), Transparency = 0,
    Callback = function(c) S.FoeColor = c end,
})

local function getPlayerFromHit(inst)
    local current = inst
    while current and current ~= WorkspaceService do
        if current:FindFirstChildOfClass("Humanoid") then
            local plr = PlayersService:GetPlayerFromCharacter(current)
            if plr then return plr, current end
        end
        current = current.Parent
    end
    return nil, nil
end

local function validEnemy(enemy, character)
    if not enemy or enemy == MyPlayer then return false end
    character = character or enemy.Character
    if not character then return false end
    if isTeammate(enemy) then return false end
    local h = character:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if CollectionServiceRef:HasTag(character, "Invulnerable") then return false end
    return true
end

local lastTriggerClick = 0

RunServiceRef.Heartbeat:Connect(function()
    if not _G.SealDevRunning or not S.TriggerOn or not S.InMatch then return end
    local myChar = MyPlayer.Character
    if not myChar then return end
    local gun = getEquippedGun()
    if not gun then return end
    local weaponCD = getWeaponCooldown(gun)
    local now = os.clock()
    if now - lastTriggerClick < weaponCD then return end
    local cam = WorkspaceService.CurrentCamera
    if not cam then return end
    local mousePos = UserInputServiceRef:GetMouseLocation()
    local ray = cam:ViewportPointToRay(mousePos.X, mousePos.Y)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { myChar }
    rp.IgnoreWater = true
    local result = WorkspaceService:Raycast(ray.Origin, ray.Direction * 2000, rp)
    if not result then return end
    local hitPlr, hitChar = getPlayerFromHit(result.Instance)
    if not hitPlr or not hitChar or not validEnemy(hitPlr, hitChar) then return end
    local muzzle = gun:FindFirstChild("Muzzle", true)
    local muzzlePos = (muzzle and muzzle:IsA("BasePart") and muzzle.WorldPosition) or CharacterRayOrigin(myChar)
    if not muzzlePos then return end
    local bodyVisible, visiblePart = hasBodyLOS(muzzlePos, hitChar)
    if not bodyVisible then return end
    if realClick() then
        lastTriggerClick = now
        if visiblePart then
            pcall(BulletRenderer, muzzlePos, visiblePart.Position)
        end
    end
end)

local FightPage = Hub:Tab({ Title = "Fight", Icon = "crosshair", Locked = false })

FightPage:Section({ Title = "TriggerBot" })
FightPage:Toggle({
    Title = "TriggerBot (human)",
    Default = false,
    Callback = function(v)
        S.TriggerOn = v
        if v and not getEquippedGun() then
        end
    end,
})

FightPage:Section({ Title = "Hitbox" })
FightPage:Toggle({
    Title = "Hitbox Expander", Default = false,
    Callback = function(v)
        S.HitboxOn = v
        if not v then restoreAllHitboxes() end
    end,
})

FightPage:Toggle({
    Title = "Show Hitboxes", Default = false,
    Callback = function(v)
        S.HitboxShow = v
        for _, b in ipairs(HitboxFolder:GetChildren()) do
            pcall(function() b.Visible = v end)
        end
    end,
})

FightPage:Slider({
    Title = "Hitbox Size", Step = 1,
    Value = { Min = 3, Max = 150, Default = 8 },
    Callback = function(v) S.HitboxSize = v end,
})

local farmSavedHitboxOn, farmSavedHitboxSize
local GemsFarmToggle, XPFarmToggle, LeftPadToggle, RightPadToggle

local function getLobby()
    return WorkspaceService:FindFirstChild("Lobby")
end

local function getTargetPad()
    local lobby = getLobby(); if not lobby then return nil end
    local dg = lobby:FindFirstChild("DuelRingsGroup"); if not dg then return nil end
    local ring = dg:FindFirstChild("DuelRing_1v1"); if not ring then return nil end

    local pads = {}
    for _, pad in ipairs(ring:GetChildren()) do
        if pad:IsA("Model") and pad.Name == "DuelPad" and pad.PrimaryPart then
            table.insert(pads, pad)
        end
    end

    if #pads == 0 then return nil end

    table.sort(pads, function(a, b)
        return a.PrimaryPart.Position.X < b.PrimaryPart.Position.X
    end)

    if S.PadMode == "Left" then
        return pads[1]
    elseif S.PadMode == "Right" then
        return pads[#pads]
    end
    return nil
end

local function farmTeleportToSafeLobby()
    local lobby = getLobby()
    if not lobby then return end
    local myChar = MyPlayer.Character
    local hrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local safePos = Vector3.new(0, 500, 0)
    local spawn = lobby:FindFirstChildWhichIsA("SpawnLocation")
    if spawn then
        safePos = spawn.Position
    else
        local base = lobby:FindFirstChildWhichIsA("BasePart")
        if base then safePos = base.Position + Vector3.new(0, 10, 0) end
    end
    hrp.CFrame = CFrame.new(safePos)
end

local function farmShootAt(enemy)
    local myChar = MyPlayer.Character
    if not myChar then return false end
    local gun = getEquippedGun()
    if not gun then
        equipGun()
        return false
    end
    local enemyChar = enemy.Character
    local head = enemyChar and enemyChar:FindFirstChild("Head")
    if not head then return false end
    local enemyHum = enemyChar:FindFirstChildOfClass("Humanoid")
    if not enemyHum or enemyHum.Health <= 0 then return false end
    if CollectionServiceRef:HasTag(enemyChar, "Invulnerable") then return false end
    local origin = CharacterRayOrigin(myChar)
    if not origin then return false end
    local aimOffset = Vector3.new((math.random() - 0.5) * 0.6, (math.random() - 0.5) * 0.6, (math.random() - 0.5) * 0.6)
    local targetPos = head.Position + aimOffset
    pcall(BulletRenderer, origin, targetPos)
    local sg = RemoteFolder and RemoteFolder:FindFirstChild("ShootGun")
    if sg then
        pcall(function() sg:FireServer(origin, targetPos, head, targetPos) end)
    end
    local sound = gun:FindFirstChild("Fire")
    if sound and sound:IsA("Sound") then
        pcall(function() sound:Play() end)
    end
    return true
end

local function farmDisable()
    S.FarmLastShot = {}
    S.FarmLastMatch = nil
    pcall(restoreAllHitboxes)
    stopAntiAfk()
end

local function updateFarmLocks()
    if S.FarmMode == "Gems" then
        if GemsFarmToggle and GemsFarmToggle.Unlock then GemsFarmToggle:Unlock() end
        if XPFarmToggle and XPFarmToggle.Lock then XPFarmToggle:Lock() end
    elseif S.FarmMode == "XP" then
        if GemsFarmToggle and GemsFarmToggle.Lock then GemsFarmToggle:Lock() end
        if XPFarmToggle and XPFarmToggle.Unlock then XPFarmToggle:Unlock() end
    else
        if GemsFarmToggle and GemsFarmToggle.Unlock then GemsFarmToggle:Unlock() end
        if XPFarmToggle and XPFarmToggle.Unlock then XPFarmToggle:Unlock() end
    end
end

local function updatePadLocks()
    if S.PadMode == "Left" then
        if LeftPadToggle and LeftPadToggle.Unlock then LeftPadToggle:Unlock() end
        if RightPadToggle and RightPadToggle.Lock then RightPadToggle:Lock() end
    elseif S.PadMode == "Right" then
        if LeftPadToggle and LeftPadToggle.Lock then LeftPadToggle:Lock() end
        if RightPadToggle and RightPadToggle.Unlock then RightPadToggle:Unlock() end
    else
        if LeftPadToggle and LeftPadToggle.Unlock then LeftPadToggle:Unlock() end
        if RightPadToggle and RightPadToggle.Unlock then RightPadToggle:Unlock() end
    end
end

local FarmPage = Hub:Tab({ Title = "Auto Farm", Icon = "wheat", Locked = false })

FarmPage:Section({ Title = "Pad Selector" })
LeftPadToggle = FarmPage:Toggle({
    Title = "Left Pad",
    Default = false,
    Callback = function(v)
        if v then
            if S.PadMode == "Right" then
                LeftPadToggle:Set(false)
                return
            end
            S.PadMode = "Left"
            S.FarmLastPadTeleport = 0
            updatePadLocks()
        else
            if S.PadMode == "Left" then
                S.PadMode = nil
                updatePadLocks()
            end
        end
    end,
})

RightPadToggle = FarmPage:Toggle({
    Title = "Right Pad",
    Default = false,
    Callback = function(v)
        if v then
            if S.PadMode == "Left" then
                RightPadToggle:Set(false)
                return
            end
            S.PadMode = "Right"
            S.FarmLastPadTeleport = 0
            updatePadLocks()
        else
            if S.PadMode == "Right" then
                S.PadMode = nil
                updatePadLocks()
            end
        end
    end,
})

FarmPage:Section({ Title = "Gems Farm" })
GemsFarmToggle = FarmPage:Toggle({
    Title = "Gems farm",
    Default = false,
    Callback = function(v)
        if v then
            if S.FarmMode == "XP" then
                GemsFarmToggle:Set(false)
                return
            end
            S.FarmMode = "Gems"
            farmSavedHitboxOn = S.HitboxOn
            farmSavedHitboxSize = S.HitboxSize
            S.HitboxOn = true
            S.HitboxSize = 100
            S.FarmLastShot = {}
            S.FarmRoundStart = 0
            S.FarmLastTeleport = 0
            S.FarmLastMatch = nil
            startAntiAfk()
            updateFarmLocks()
        else
            if S.FarmMode == "Gems" then
                S.FarmMode = nil
                farmDisable()
                S.HitboxOn = farmSavedHitboxOn or false
                S.HitboxSize = farmSavedHitboxSize or 8
                updateFarmLocks()
            end
        end
    end,
})

FarmPage:Section({ Title = "XP Farm" })
XPFarmToggle = FarmPage:Toggle({
    Title = "XP farm (2 accs recommedned)",
    Default = false,
    Callback = function(v)
        if v then
            if S.FarmMode == "Gems" then
                XPFarmToggle:Set(false)
                return
            end
            S.FarmMode = "XP"
            farmSavedHitboxOn = S.HitboxOn
            farmSavedHitboxSize = S.HitboxSize
            S.HitboxOn = true
            S.HitboxSize = 100
            S.FarmLastShot = {}
            S.FarmRoundStart = 0
            S.FarmLastTeleport = 0
            S.FarmLastMatch = nil
            startAntiAfk()
            updateFarmLocks()
        else
            if S.FarmMode == "XP" then
                S.FarmMode = nil
                farmDisable()
                S.HitboxOn = farmSavedHitboxOn or false
                S.HitboxSize = farmSavedHitboxSize or 8
                updateFarmLocks()
            end
        end
    end,
})

RunServiceRef.Heartbeat:Connect(function()
    if not _G.SealDevRunning then return end
    if S.FarmMode ~= "Gems" then return end
    local currentMatch = MyPlayer:GetAttribute("Match")
    if currentMatch == nil or currentMatch == false then return end
    if S.FarmLastMatch ~= currentMatch then
        S.FarmLastMatch = currentMatch
        S.FarmRoundStart = os.clock()
        S.FarmLastShot = {}
        S.FarmLastTeleport = 0
    end
    local myChar = MyPlayer.Character
    if not myChar then return end
    local gun = getEquippedGun()
    if not gun then return end
    local weaponCD = getWeaponCooldown(gun)
    local now = os.clock()
    for _, o in ipairs(S.EnemyList) do
        if not isTeammate(o) then
            local last = S.FarmLastShot[o.UserId]
            if not last or (now - last >= weaponCD) then
                if farmShootAt(o) then
                    S.FarmLastShot[o.UserId] = now
                end
            end
        end
    end
end)

task.spawn(function()
    while _G.SealDevRunning do
        task.wait(0.1)
        if not _G.SealDevRunning then break end
        if S.FarmMode then
            local currentMatch = MyPlayer:GetAttribute("Match")
            local inMatch = currentMatch ~= nil and currentMatch ~= false

            if inMatch then
                if S.FarmLastMatch ~= currentMatch then
                    S.FarmLastMatch = currentMatch
                    S.FarmRoundStart = os.clock()
                    S.FarmLastShot = {}
                    S.FarmLastTeleport = 0
                end
                local now = os.clock()
                
                if now - (S.FarmLastTeleport or 0) >= 10 then
                    farmTeleportToSafeLobby()
                    S.FarmLastTeleport = now
                end
                
                if not getEquippedGun() then equipGun() end
                local gun = getEquippedGun()
                local weaponCD = gun and getWeaponCooldown(gun) or MIN_KILL_COOLDOWN
                
                if S.FarmMode == "XP" then
                    local startDelay = 9
                    local repeatDelay = 30
                    if now - S.FarmRoundStart >= startDelay then
                        for _, o in ipairs(S.EnemyList) do
                            if not isTeammate(o) then
                                local last = S.FarmLastShot[o.UserId]
                                local baseCD = math.max(repeatDelay, weaponCD)
                                if not last or (now - last >= baseCD) then
                                    if farmShootAt(o) then
                                        S.FarmLastShot[o.UserId] = now
                                    end
                                end
                            end
                        end
                    end
                end
            else
                S.FarmLastMatch = nil
                if S.PadMode then
                    local now = os.clock()
                    if now - (S.FarmLastPadTeleport or 0) >= 10 then
                        local targetPad = getTargetPad()
                        if targetPad then
                            local r = MyPlayer.Character and MyPlayer.Character:FindFirstChild("HumanoidRootPart")
                            local targetPos = targetPad.PrimaryPart.Position + Vector3.new(0, 5, 0)
                            if r then
                                r.CFrame = CFrame.new(targetPos)
                            end
                        end
                        S.FarmLastPadTeleport = now
                    end
                end
            end
        end
    end
end)

MyPlayer.CharacterAdded:Connect(function(_char)
    if S.FarmMode then
        S.FarmRoundStart = 0
        S.FarmLastTeleport = 0
        S.FarmLastMatch = nil
        S.FarmLastPadTeleport = 0
    end
end)

pcall(function()
    Hub:OnDestroy(function()
        _G.SealDevRunning = false
        _G.SealDevLiteLoaded = nil
        S.FarmMode = nil
        S.PadMode = nil
        S.TriggerOn = false
        S.HitboxOn = false
        S.CharmESP = false
        S.NameESP = false
        S.TracerESP = false
        pcall(restoreAllHitboxes)
        pcall(farmDisable)
        stopAntiAfk()
        if TracerConn then pcall(function() TracerConn:Disconnect() end) end
        for _, f in ipairs({ CharmFolder, TracerFolder, NameFolder, HitboxFolder }) do
            pcall(function() f:ClearAllChildren() end)
        end
    end)
end)

pcall(function()
    UI:AddTheme({
        Name = "sealdev",
        Accent = Color3.fromHex("#8a63ff"),
        Background = Color3.fromHex("#0d0d12"),
        Text = Color3.fromHex("#e7eefc"),
        Button = Color3.fromHex("#171722"),
        Icon = Color3.fromHex("#a3b8e8"),
        Hover = Color3.fromHex("#8a63ff"),
        Toggle = Color3.fromHex("#171722"),
        ToggleBar = Color3.fromHex("#8a63ff"),
        Slider = Color3.fromHex("#171722"),
        SliderThumb = Color3.fromHex("#8a63ff"),
    })
    UI:SetTheme("sealdev")
end)

finishLoading()
