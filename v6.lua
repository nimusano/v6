--// VOID PULSE ULTRA FIXED
--// Fixes: friend join, low-pop server hop, cfg persistence and cfg/friends scroll.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local ENV = getgenv and getgenv() or _G
ENV.VoidPulseData = ENV.VoidPulseData or {
    Configs = {},
    LastOpenBtn = {X = 16, Y = 16},
}

if PlayerGui:FindFirstChild("VoidPulseUI") then
    PlayerGui.VoidPulseUI:Destroy()
end
if Lighting:FindFirstChild("VoidPulseBlur") then
    Lighting.VoidPulseBlur:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VoidPulseUI"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local Blur = Instance.new("BlurEffect")
Blur.Name = "VoidPulseBlur"
Blur.Size = 0
Blur.Parent = Lighting

local function tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function viewport()
    return (camera and camera.ViewportSize) or Vector2.new(1280, 720)
end

local function clampButton(btn)
    local v = viewport()
    local x = math.clamp(btn.Position.X.Offset, 8, v.X - btn.AbsoluteSize.X - 8)
    local y = math.clamp(btn.Position.Y.Offset, 8, v.Y - btn.AbsoluteSize.Y - 8)
    btn.Position = UDim2.new(0, x, 0, y)
end

local function clampMain(main)
    local v = viewport()
    local w = math.clamp(main.Size.X.Offset, 360, math.floor(v.X * 0.95))
    local h = math.clamp(main.Size.Y.Offset, 260, math.floor(v.Y * 0.92))
    main.Size = UDim2.new(0, w, 0, h)
    local minX = math.floor(-v.X * 0.5 + w * 0.5)
    local maxX = math.floor(v.X * 0.5 - w * 0.5)
    local minY = math.floor(-v.Y * 0.5 + h * 0.5)
    local maxY = math.floor(v.Y * 0.5 - h * 0.5)
    main.Position = UDim2.new(0.5, math.clamp(main.Position.X.Offset, minX, maxX), 0.5, math.clamp(main.Position.Y.Offset, minY, maxY))
end

local function trailDot(parent, x, y, color)
    local d = Instance.new("Frame")
    local s = math.random(3, 7)
    d.Size = UDim2.new(0, s, 0, s)
    d.Position = UDim2.new(0, x - s * 0.5, 0, y - s * 0.5)
    d.BackgroundColor3 = color
    d.BackgroundTransparency = 0.2
    d.BorderSizePixel = 0
    d.ZIndex = 20
    d.Parent = parent
    Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
    tween(d, 0.45, {BackgroundTransparency = 1, Position = UDim2.new(0, d.Position.X.Offset + math.random(-12, 12), 0, d.Position.Y.Offset + math.random(-12, 12))})
    Debris:AddItem(d, 0.5)
end

local OpenBtn = Instance.new("ImageButton")
OpenBtn.Size = UDim2.new(0, 62, 0, 62)
OpenBtn.Position = UDim2.new(0, ENV.VoidPulseData.LastOpenBtn.X, 0, ENV.VoidPulseData.LastOpenBtn.Y)
OpenBtn.BackgroundColor3 = Color3.fromRGB(11, 15, 25)
OpenBtn.BackgroundTransparency = 0.2
OpenBtn.Image = "rbxassetid://94191239902896"
OpenBtn.ScaleType = Enum.ScaleType.Fit
OpenBtn.AutoButtonColor = false
OpenBtn.ZIndex = 10
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 14)
local OpenStroke = Instance.new("UIStroke", OpenBtn)
OpenStroke.Color = Color3.fromRGB(82, 210, 255)
OpenStroke.Thickness = 1.8

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 700, 0, 430)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.BackgroundColor3 = Color3.fromRGB(12, 18, 30)
Main.BackgroundTransparency = 0.1
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Visible = false
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 20)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Thickness = 2
MainStroke.Color = Color3.fromRGB(82, 210, 255)

local Header = Instance.new("TextLabel", Main)
Header.Size = UDim2.new(1, -110, 0, 58)
Header.Position = UDim2.new(0, 18, 0, 8)
Header.BackgroundTransparency = 1
Header.Text = "VOID PULSE"
Header.Font = Enum.Font.GothamBlack
Header.TextSize = 30
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.TextColor3 = Color3.fromRGB(214, 244, 255)
Header.TextTransparency = 1

local Close = Instance.new("TextButton", Main)
Close.Size = UDim2.new(0, 38, 0, 38)
Close.Position = UDim2.new(1, -50, 0, 14)
Close.BackgroundColor3 = Color3.fromRGB(23, 36, 58)
Close.BackgroundTransparency = 0.2
Close.Text = "X"
Close.Font = Enum.Font.GothamBold
Close.TextSize = 18
Close.TextColor3 = Color3.fromRGB(255, 165, 165)
Close.AutoButtonColor = false
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 10)

local DebugLabel = Instance.new("TextLabel", Main)
DebugLabel.Size = UDim2.new(0, 280, 0, 22)
DebugLabel.Position = UDim2.new(0, 10, 1, -28)
DebugLabel.BackgroundColor3 = Color3.fromRGB(12, 20, 36)
DebugLabel.BackgroundTransparency = 0.35
DebugLabel.Font = Enum.Font.Code
DebugLabel.TextSize = 11
DebugLabel.TextColor3 = Color3.fromRGB(164, 210, 224)
DebugLabel.TextXAlignment = Enum.TextXAlignment.Left
DebugLabel.Text = ""
Instance.new("UICorner", DebugLabel).CornerRadius = UDim.new(0, 7)

local TabsFrame = Instance.new("Frame", Main)
TabsFrame.Size = UDim2.new(1, -24, 0, 40)
TabsFrame.Position = UDim2.new(0, 12, 0, 70)
TabsFrame.BackgroundTransparency = 1

local ContentRoot = Instance.new("Frame", Main)
ContentRoot.Size = UDim2.new(1, -24, 1, -154)
ContentRoot.Position = UDim2.new(0, 12, 0, 114)
ContentRoot.BackgroundTransparency = 1
ContentRoot.ClipsDescendants = true

local ActiveLine = Instance.new("Frame", Main)
ActiveLine.Size = UDim2.new(0, 0, 0, 3)
ActiveLine.Position = UDim2.new(0, 0, 0, 109)
ActiveLine.BackgroundColor3 = Color3.fromRGB(82, 210, 255)
ActiveLine.BorderSizePixel = 0
Instance.new("UICorner", ActiveLine).CornerRadius = UDim.new(1, 0)

local UI = {Tabs = {}, Order = {}, Selected = nil}
local function relayoutTabs()
    local n = #UI.Order
    if n == 0 then return end
    local width = TabsFrame.AbsoluteSize.X
    local spacing = math.clamp(math.floor(width * 0.012), 4, 8)
    local btnW = math.max(70, math.floor((width - (n - 1) * spacing) / n))
    local x = 0
    for _, name in ipairs(UI.Order) do
        local b = UI.Tabs[name].Button
        b.Size = UDim2.new(0, btnW, 1, 0)
        b.Position = UDim2.new(0, x, 0, 0)
        b.TextSize = math.clamp(math.floor(btnW * 0.18), 10, 14)
        x += btnW + spacing
    end
end
local function updateLine()
    if not UI.Selected then return end
    local b = UI.Tabs[UI.Selected].Button
    local x = b.AbsolutePosition.X - Main.AbsolutePosition.X
    tween(ActiveLine, 0.2, {Position = UDim2.new(0, x, 0, 109), Size = UDim2.new(0, b.AbsoluteSize.X, 0, 3)})
end
local function showTab(name)
    if not UI.Tabs[name] then return end
    UI.Selected = name
    for tabName, data in pairs(UI.Tabs) do
        local active = tabName == name
        data.Content.Visible = active
        data.Button.TextColor3 = active and Color3.fromRGB(232, 247, 255) or Color3.fromRGB(152, 192, 210)
    end
    updateLine()
end
local function createTab(name)
    local b = Instance.new("TextButton", TabsFrame)
    b.BackgroundColor3 = Color3.fromRGB(20, 30, 48)
    b.BackgroundTransparency = 0.2
    b.AutoButtonColor = false
    b.Text = name
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.fromRGB(152, 192, 210)
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    local c = Instance.new("ScrollingFrame", ContentRoot)
    c.Size = UDim2.fromScale(1, 1)
    c.BackgroundColor3 = Color3.fromRGB(10, 18, 30)
    c.BackgroundTransparency = 0.92
    c.BorderSizePixel = 0
    c.ScrollBarThickness = 4
    c.AutomaticCanvasSize = Enum.AutomaticSize.Y
    c.CanvasSize = UDim2.new()
    c.Visible = false
    Instance.new("UICorner", c).CornerRadius = UDim.new(0, 12)
    local list = Instance.new("UIListLayout", c)
    list.Padding = UDim.new(0, 8)
    local pad = Instance.new("UIPadding", c)
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    b.MouseButton1Click:Connect(function() showTab(name) end)
    UI.Tabs[name] = {Button = b, Content = c}
    table.insert(UI.Order, name)
    relayoutTabs()
    updateLine()
end

createTab("MAIN")
createTab("FARM")
createTab("FARM 2")
createTab("AFK")

local MainTab = UI.Tabs["MAIN"].Content
local Status = Instance.new("TextLabel", MainTab)
Status.Size = UDim2.new(1, 0, 0, 22)
Status.BackgroundTransparency = 1
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Font = Enum.Font.GothamSemibold
Status.TextSize = 12
Status.TextColor3 = Color3.fromRGB(160, 208, 226)
Status.Text = "Status: ready"
local function setStatus(text, color)
    Status.TextTransparency = 0.5
    Status.Text = "Status: " .. text
    Status.TextColor3 = color or Color3.fromRGB(160, 208, 226)
    tween(Status, 0.2, {TextTransparency = 0})
end

local Input = Instance.new("TextBox", MainTab)
Input.Size = UDim2.new(1, 0, 0, 34)
Input.BackgroundColor3 = Color3.fromRGB(19, 34, 53)
Input.BackgroundTransparency = 0.12
Input.PlaceholderText = "Friend nickname"
Input.ClearTextOnFocus = false
Input.Text = ""
Input.Font = Enum.Font.Gotham
Input.TextSize = 13
Input.TextColor3 = Color3.fromRGB(230, 244, 255)
Input.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", Input).CornerRadius = UDim.new(0, 8)
local ip = Instance.new("UIPadding", Input)
ip.PaddingLeft = UDim.new(0, 8)

local row1 = Instance.new("Frame", MainTab)
row1.Size = UDim2.new(1, 0, 0, 34)
row1.BackgroundTransparency = 1
local JoinBtn = Instance.new("TextButton", row1)
JoinBtn.Size = UDim2.new(0.5, -4, 1, 0)
JoinBtn.BackgroundColor3 = Color3.fromRGB(42, 112, 79)
JoinBtn.Text = "JOIN FRIEND"
JoinBtn.Font = Enum.Font.GothamBold
JoinBtn.TextSize = 12
JoinBtn.TextColor3 = Color3.fromRGB(230, 255, 240)
JoinBtn.AutoButtonColor = false
Instance.new("UICorner", JoinBtn).CornerRadius = UDim.new(0, 8)
local HopBtn = Instance.new("TextButton", row1)
HopBtn.Size = UDim2.new(0.5, -4, 1, 0)
HopBtn.Position = UDim2.new(0.5, 8, 0, 0)
HopBtn.BackgroundColor3 = Color3.fromRGB(45, 82, 120)
HopBtn.Text = "HOP <=1 PLAYER"
HopBtn.Font = Enum.Font.GothamBold
HopBtn.TextSize = 12
HopBtn.TextColor3 = Color3.fromRGB(225, 244, 255)
HopBtn.AutoButtonColor = false
Instance.new("UICorner", HopBtn).CornerRadius = UDim.new(0, 8)

local row2 = Instance.new("Frame", MainTab)
row2.Size = UDim2.new(1, 0, 0, 34)
row2.BackgroundTransparency = 1
local RefreshBtn = Instance.new("TextButton", row2)
RefreshBtn.Size = UDim2.new(0.5, -4, 1, 0)
RefreshBtn.BackgroundColor3 = Color3.fromRGB(28, 74, 113)
RefreshBtn.Text = "REFRESH FRIENDS"
RefreshBtn.Font = Enum.Font.GothamBold
RefreshBtn.TextSize = 12
RefreshBtn.TextColor3 = Color3.fromRGB(224, 244, 255)
RefreshBtn.AutoButtonColor = false
Instance.new("UICorner", RefreshBtn).CornerRadius = UDim.new(0, 8)
local ClearAutoBtn = Instance.new("TextButton", row2)
ClearAutoBtn.Size = UDim2.new(0.5, -4, 1, 0)
ClearAutoBtn.Position = UDim2.new(0.5, 8, 0, 0)
ClearAutoBtn.BackgroundColor3 = Color3.fromRGB(115, 62, 62)
ClearAutoBtn.Text = "CLEAR AUTO-JOIN"
ClearAutoBtn.Font = Enum.Font.GothamBold
ClearAutoBtn.TextSize = 12
ClearAutoBtn.TextColor3 = Color3.fromRGB(255, 229, 229)
ClearAutoBtn.AutoButtonColor = false
Instance.new("UICorner", ClearAutoBtn).CornerRadius = UDim.new(0, 8)

local FriendsTitle = Instance.new("TextLabel", MainTab)
FriendsTitle.Size = UDim2.new(1, 0, 0, 20)
FriendsTitle.BackgroundTransparency = 1
FriendsTitle.TextXAlignment = Enum.TextXAlignment.Left
FriendsTitle.Font = Enum.Font.GothamBold
FriendsTitle.TextSize = 12
FriendsTitle.TextColor3 = Color3.fromRGB(179, 221, 240)
FriendsTitle.Text = "Friends: green=joinable, red=not joinable"

local FriendsScroll = Instance.new("ScrollingFrame", MainTab)
FriendsScroll.Size = UDim2.new(1, 0, 0, 220)
FriendsScroll.BackgroundColor3 = Color3.fromRGB(9, 18, 30)
FriendsScroll.BackgroundTransparency = 0.1
FriendsScroll.BorderSizePixel = 0
FriendsScroll.ScrollBarThickness = 4
FriendsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
FriendsScroll.CanvasSize = UDim2.new()
FriendsScroll.ScrollingDirection = Enum.ScrollingDirection.Y
Instance.new("UICorner", FriendsScroll).CornerRadius = UDim.new(0, 9)
local FriendsList = Instance.new("UIListLayout", FriendsScroll)
FriendsList.Padding = UDim.new(0, 6)
local fp = Instance.new("UIPadding", FriendsScroll)
fp.PaddingTop = UDim.new(0, 8)
fp.PaddingBottom = UDim.new(0, 8)
fp.PaddingLeft = UDim.new(0, 8)
fp.PaddingRight = UDim.new(0, 8)

local friendRows = {}
local pendingAutoJoin = nil
local visitedServers = {}

local function getFriendsSet()
    local map = {}
    local ok, pages = pcall(function() return Players:GetFriendsAsync(player.UserId) end)
    if not ok or not pages then return map end
    repeat
        for _, f in ipairs(pages:GetCurrentPage()) do
            map[f.Username] = f.Id
        end
        if pages.IsFinished then break end
        local nextOk = pcall(function() pages:AdvanceToNextPageAsync() end)
        if not nextOk then break end
    until false
    return map
end

local function resolveJoinability(userId)
    local ok, current, placeId, jobId = pcall(function()
        return TeleportService:GetPlayerPlaceInstanceAsync(userId)
    end)
    if not ok then return false, false, nil, nil end
    if current then return true, false, placeId, jobId end
    return true, placeId ~= nil and jobId ~= nil, placeId, jobId
end

local function teleportTo(placeId, jobId)
    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(placeId, jobId, player)
    end)
    if not ok then setStatus("teleport failed: " .. tostring(err), Color3.fromRGB(255, 176, 176)) end
    return ok
end

local function joinFriend(username)
    if username == "" then
        setStatus("enter nickname", Color3.fromRGB(255, 212, 163))
        return
    end
    local friends = getFriendsSet()
    local userId = friends[username]
    if not userId then
        setStatus("not in friends", Color3.fromRGB(255, 176, 176))
        return
    end
    setStatus("checking " .. username .. "...", Color3.fromRGB(255, 230, 140))
    local online, joinable, placeId, jobId = resolveJoinability(userId)
    if online and joinable and placeId and jobId then
        setStatus("joining " .. username, Color3.fromRGB(107, 233, 164))
        teleportTo(placeId, jobId)
    else
        pendingAutoJoin = {Name = username, UserId = userId}
        setStatus("auto-join waiting for " .. username, Color3.fromRGB(255, 230, 140))
    end
end

local function clearFriendRows()
    for _, r in ipairs(friendRows) do
        if r and r.Parent then r:Destroy() end
    end
    friendRows = {}
end

local function renderFriendRow(username, userId)
    local row = Instance.new("TextButton", FriendsScroll)
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BackgroundColor3 = Color3.fromRGB(20, 35, 52)
    row.BackgroundTransparency = 0.08
    row.Text = username
    row.Font = Enum.Font.Gotham
    row.TextSize = 12
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextColor3 = Color3.fromRGB(227, 244, 255)
    row.AutoButtonColor = false
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
    local pad = Instance.new("UIPadding", row)
    pad.PaddingLeft = UDim.new(0, 26)
    local dot = Instance.new("Frame", row)
    dot.Size = UDim2.new(0, 9, 0, 9)
    dot.Position = UDim2.new(0, 9, 0.5, -4)
    dot.BorderSizePixel = 0
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    local online, joinable = resolveJoinability(userId)
    dot.BackgroundColor3 = (online and joinable) and Color3.fromRGB(95, 214, 144) or Color3.fromRGB(235, 102, 102)
    row.MouseButton1Click:Connect(function()
        Input.Text = username
        joinFriend(username)
    end)
    table.insert(friendRows, row)
end

local function rebuildFriendList()
    clearFriendRows()
    local friends = getFriendsSet()
    local names = {}
    for n in pairs(friends) do table.insert(names, n) end
    table.sort(names)
    for _, n in ipairs(names) do renderFriendRow(n, friends[n]) end
    setStatus("friends loaded: " .. tostring(#names), Color3.fromRGB(160, 208, 226))
end

local function httpGet(url)
    local req = (syn and syn.request) or http_request or request
    if req then
        local ok, response = pcall(function() return req({Url = url, Method = "GET"}) end)
        if ok and response and response.Success and response.Body then return true, response.Body end
        return false, "request failed"
    end
    local ok, body = pcall(function() return HttpService:GetAsync(url) end)
    if ok then return true, body end
    return false, body
end

local function hopLowPop(maxPlayers)
    maxPlayers = maxPlayers or 1
    local placeId = game.PlaceId
    local cursor = ""
    for _ = 1, 10 do
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true%s", placeId, cursor ~= "" and ("&cursor=" .. cursor) or "")
        local ok, body = httpGet(url)
        if not ok then
            setStatus("hop api blocked, fallback", Color3.fromRGB(255, 230, 140))
            TeleportService:Teleport(placeId, player)
            return
        end
        local parsedOk, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not parsedOk or type(data) ~= "table" then
            setStatus("hop parse failed", Color3.fromRGB(255, 176, 176))
            return
        end
        for _, server in ipairs(data.data or {}) do
            if server.id ~= game.JobId and (server.playing or 999) <= maxPlayers and not visitedServers[server.id] then
                visitedServers[server.id] = true
                setStatus("hop to " .. tostring(server.playing) .. " players", Color3.fromRGB(107, 233, 164))
                TeleportService:TeleportToPlaceInstance(placeId, server.id, player)
                return
            end
        end
        cursor = data.nextPageCursor or ""
        if cursor == "" then break end
    end
    setStatus("no <=1 server found", Color3.fromRGB(255, 176, 176))
end

JoinBtn.MouseButton1Click:Connect(function() joinFriend(Input.Text) end)
HopBtn.MouseButton1Click:Connect(function() hopLowPop(1) end)
RefreshBtn.MouseButton1Click:Connect(rebuildFriendList)
ClearAutoBtn.MouseButton1Click:Connect(function()
    pendingAutoJoin = nil
    setStatus("auto-join cleared", Color3.fromRGB(160, 208, 226))
end)

local FolderBtn = Instance.new("TextButton", Main)
FolderBtn.Size = UDim2.new(0, 34, 0, 34)
FolderBtn.Position = UDim2.new(0, 10, 0, 12)
FolderBtn.BackgroundColor3 = Color3.fromRGB(26, 48, 72)
FolderBtn.BackgroundTransparency = 0.1
FolderBtn.Text = "CFG"
FolderBtn.Font = Enum.Font.GothamBold
FolderBtn.TextSize = 11
FolderBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
FolderBtn.AutoButtonColor = false
Instance.new("UICorner", FolderBtn).CornerRadius = UDim.new(0, 8)

local CfgPanel = Instance.new("Frame", Main)
CfgPanel.Size = UDim2.new(0, 250, 0, 260)
CfgPanel.Position = UDim2.new(0, -256, 0, 116)
CfgPanel.BackgroundColor3 = Color3.fromRGB(12, 24, 39)
CfgPanel.BackgroundTransparency = 0.06
Instance.new("UICorner", CfgPanel).CornerRadius = UDim.new(0, 12)

local CfgTitle = Instance.new("TextLabel", CfgPanel)
CfgTitle.Size = UDim2.new(1, -16, 0, 22)
CfgTitle.Position = UDim2.new(0, 8, 0, 8)
CfgTitle.BackgroundTransparency = 1
CfgTitle.TextXAlignment = Enum.TextXAlignment.Left
CfgTitle.Font = Enum.Font.GothamBold
CfgTitle.TextSize = 12
CfgTitle.TextColor3 = Color3.fromRGB(183, 221, 239)
CfgTitle.Text = "CONFIG FOLDER"

local CfgName = Instance.new("TextBox", CfgPanel)
CfgName.Size = UDim2.new(1, -16, 0, 28)
CfgName.Position = UDim2.new(0, 8, 0, 32)
CfgName.BackgroundColor3 = Color3.fromRGB(18, 34, 52)
CfgName.BackgroundTransparency = 0.1
CfgName.PlaceholderText = "Config name"
CfgName.ClearTextOnFocus = false
CfgName.Text = ""
CfgName.Font = Enum.Font.Gotham
CfgName.TextSize = 12
CfgName.TextColor3 = Color3.fromRGB(229, 244, 255)
CfgName.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", CfgName).CornerRadius = UDim.new(0, 8)
local CfgNamePad = Instance.new("UIPadding", CfgName)
CfgNamePad.PaddingLeft = UDim.new(0, 8)

local CfgSave = Instance.new("TextButton", CfgPanel)
CfgSave.Size = UDim2.new(1, -16, 0, 28)
CfgSave.Position = UDim2.new(0, 8, 0, 64)
CfgSave.BackgroundColor3 = Color3.fromRGB(44, 110, 83)
CfgSave.Text = "SAVE CURRENT"
CfgSave.Font = Enum.Font.GothamBold
CfgSave.TextSize = 12
CfgSave.TextColor3 = Color3.fromRGB(230, 255, 240)
CfgSave.AutoButtonColor = false
Instance.new("UICorner", CfgSave).CornerRadius = UDim.new(0, 8)

local CfgScroll = Instance.new("ScrollingFrame", CfgPanel)
CfgScroll.Size = UDim2.new(1, -16, 1, -104)
CfgScroll.Position = UDim2.new(0, 8, 0, 96)
CfgScroll.BackgroundColor3 = Color3.fromRGB(9, 18, 30)
CfgScroll.BackgroundTransparency = 0.1
CfgScroll.BorderSizePixel = 0
CfgScroll.ScrollBarThickness = 4
CfgScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
CfgScroll.CanvasSize = UDim2.new()
CfgScroll.ScrollingDirection = Enum.ScrollingDirection.Y
Instance.new("UICorner", CfgScroll).CornerRadius = UDim.new(0, 8)
local CfgList = Instance.new("UIListLayout", CfgScroll)
CfgList.Padding = UDim.new(0, 6)
local cp = Instance.new("UIPadding", CfgScroll)
cp.PaddingTop = UDim.new(0, 8)
cp.PaddingBottom = UDim.new(0, 8)
cp.PaddingLeft = UDim.new(0, 8)
cp.PaddingRight = UDim.new(0, 8)

local cfgOpen = false
FolderBtn.MouseButton1Click:Connect(function()
    cfgOpen = not cfgOpen
    tween(CfgPanel, 0.22, {Position = cfgOpen and UDim2.new(0, 10, 0, 116) or UDim2.new(0, -256, 0, 116)})
end)

local function snapshotConfig(name)
    return {
        Name = name,
        MainSize = {W = Main.Size.X.Offset, H = Main.Size.Y.Offset},
        MainPos = {X = Main.Position.X.Offset, Y = Main.Position.Y.Offset},
        OpenBtnPos = {X = OpenBtn.Position.X.Offset, Y = OpenBtn.Position.Y.Offset},
        SelectedTab = UI.Selected,
        FriendInput = Input.Text,
        PendingAutoJoin = pendingAutoJoin and pendingAutoJoin.Name or "",
    }
end

local function applyConfig(cfg)
    if not cfg then return end
    if cfg.MainSize then Main.Size = UDim2.new(0, cfg.MainSize.W or Main.Size.X.Offset, 0, cfg.MainSize.H or Main.Size.Y.Offset) end
    if cfg.MainPos then Main.Position = UDim2.new(0.5, cfg.MainPos.X or 0, 0.5, cfg.MainPos.Y or 0) end
    if cfg.OpenBtnPos then
        OpenBtn.Position = UDim2.new(0, cfg.OpenBtnPos.X or 16, 0, cfg.OpenBtnPos.Y or 16)
        clampButton(OpenBtn)
    end
    if cfg.SelectedTab and UI.Tabs[cfg.SelectedTab] then showTab(cfg.SelectedTab) end
    Input.Text = cfg.FriendInput or ""
    if cfg.PendingAutoJoin and cfg.PendingAutoJoin ~= "" then
        local friends = getFriendsSet()
        local id = friends[cfg.PendingAutoJoin]
        pendingAutoJoin = id and {Name = cfg.PendingAutoJoin, UserId = id} or nil
    else
        pendingAutoJoin = nil
    end
    clampMain(Main)
    relayoutTabs()
    updateLine()
    setStatus("cfg loaded", Color3.fromRGB(107, 233, 164))
end

local function drawCfgRows()
    for _, ch in ipairs(CfgScroll:GetChildren()) do
        if ch:IsA("Frame") then ch:Destroy() end
    end
    for i, cfg in ipairs(ENV.VoidPulseData.Configs) do
        local row = Instance.new("Frame", CfgScroll)
        row.Size = UDim2.new(1, 0, 0, 30)
        row.BackgroundColor3 = Color3.fromRGB(19, 33, 50)
        row.BackgroundTransparency = 0.08
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
        local load = Instance.new("TextButton", row)
        load.Size = UDim2.new(0.68, 0, 1, 0)
        load.BackgroundTransparency = 1
        load.Text = cfg.Name or ("CFG " .. i)
        load.TextXAlignment = Enum.TextXAlignment.Left
        load.Font = Enum.Font.Gotham
        load.TextSize = 12
        load.TextColor3 = Color3.fromRGB(225, 240, 255)
        local lp = Instance.new("UIPadding", load)
        lp.PaddingLeft = UDim.new(0, 8)
        local del = Instance.new("TextButton", row)
        del.Size = UDim2.new(0.32, -4, 1, -6)
        del.Position = UDim2.new(0.68, 4, 0, 3)
        del.BackgroundColor3 = Color3.fromRGB(126, 64, 64)
        del.Text = "DELETE"
        del.Font = Enum.Font.GothamBold
        del.TextSize = 11
        del.TextColor3 = Color3.fromRGB(255, 235, 235)
        del.AutoButtonColor = false
        Instance.new("UICorner", del).CornerRadius = UDim.new(0, 7)
        load.MouseButton1Click:Connect(function() applyConfig(cfg) end)
        del.MouseButton1Click:Connect(function()
            table.remove(ENV.VoidPulseData.Configs, i)
            drawCfgRows()
            setStatus("cfg deleted", Color3.fromRGB(255, 188, 188))
        end)
    end
end

CfgSave.MouseButton1Click:Connect(function()
    local name = CfgName.Text ~= "" and CfgName.Text or ("CFG " .. os.date("%H:%M:%S"))
    table.insert(ENV.VoidPulseData.Configs, snapshotConfig(name))
    drawCfgRows()
    setStatus("cfg saved", Color3.fromRGB(107, 233, 164))
end)

task.spawn(function()
    while ScreenGui.Parent do
        task.wait(7)
        if pendingAutoJoin then
            local online, joinable, placeId, jobId = resolveJoinability(pendingAutoJoin.UserId)
            if online and joinable and placeId and jobId then
                setStatus("auto-join found: " .. pendingAutoJoin.Name, Color3.fromRGB(107, 233, 164))
                teleportTo(placeId, jobId)
                pendingAutoJoin = nil
            end
        end
    end
end)

local opened = false
local dragInput, dragStart, btnStart
local moved = false

OpenBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
        dragStart = input.Position
        btnStart = OpenBtn.Position
        moved = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragInput and input == dragInput then
        local delta = input.Position - dragStart
        if delta.Magnitude > 5 then moved = true end
        OpenBtn.Position = UDim2.new(0, btnStart.X.Offset + delta.X, 0, btnStart.Y.Offset + delta.Y)
        clampButton(OpenBtn)
        trailDot(ScreenGui, OpenBtn.Position.X.Offset + 31, OpenBtn.Position.Y.Offset + 31, Color3.fromRGB(120, 230, 255))
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if dragInput and input == dragInput then
        dragInput = nil
        ENV.VoidPulseData.LastOpenBtn.X = OpenBtn.Position.X.Offset
        ENV.VoidPulseData.LastOpenBtn.Y = OpenBtn.Position.Y.Offset
    end
end)

local function openGui()
    opened = true
    Main.Visible = true
    Main.Size = UDim2.new(0, 12, 0, 12)
    Header.TextTransparency = 1
    tween(Main, 0.42, {Size = UDim2.new(0, 700, 0, 430)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    tween(Blur, 0.35, {Size = 18}, Enum.EasingStyle.Sine)
    task.delay(0.1, function() tween(Header, 0.24, {TextTransparency = 0}) end)
    clampMain(Main)
    relayoutTabs()
    updateLine()
end

local function closeGui()
    opened = false
    tween(Blur, 0.25, {Size = 0}, Enum.EasingStyle.Sine)
    local t = tween(Main, 0.24, {Size = UDim2.new(0, 20, 0, 20), BackgroundTransparency = 0.35}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    t.Completed:Connect(function()
        Main.Visible = false
        Main.BackgroundTransparency = 0.1
    end)
end

OpenBtn.MouseButton1Click:Connect(function()
    if moved then return end
    if opened then closeGui() else openGui() end
end)
Close.MouseButton1Click:Connect(closeGui)

local dragging, mStart, startPos
Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        mStart = input.Position
        startPos = Main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - mStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        clampMain(Main)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local Resize = Instance.new("Frame", Main)
Resize.Size = UDim2.new(0, 18, 0, 18)
Resize.Position = UDim2.new(1, -22, 1, -22)
Resize.BackgroundColor3 = Color3.fromRGB(82, 210, 255)
Resize.BackgroundTransparency = 0.2
Instance.new("UICorner", Resize).CornerRadius = UDim.new(0, 5)

local resizing, rs, ss
Resize.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        rs = input.Position
        ss = Main.Size
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - rs
        Main.Size = UDim2.new(0, ss.X.Offset + delta.X, 0, ss.Y.Offset + delta.Y)
        clampMain(Main)
        relayoutTabs()
        updateLine()
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = false
    end
end)

RunService.RenderStepped:Connect(function()
    DebugLabel.Text = string.format("W:%d H:%d X:%d Y:%d CFG:%d", Main.AbsoluteSize.X, Main.AbsoluteSize.Y, Main.Position.X.Offset, Main.Position.Y.Offset, #ENV.VoidPulseData.Configs)
end)

Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    relayoutTabs()
    updateLine()
end)
if camera then
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        clampMain(Main)
        clampButton(OpenBtn)
        relayoutTabs()
        updateLine()
    end)
end

showTab("MAIN")
drawCfgRows()
rebuildFriendList()
clampButton(OpenBtn)
