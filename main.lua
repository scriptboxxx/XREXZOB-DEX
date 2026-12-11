-- XREXZOB DEX Explorer - read-only client-side explorer
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("XREXZOB_DEX")
if old then old:Destroy() end

local SERVICES = {
    "Workspace", "Players", "Lighting", "ReplicatedFirst",
    "ReplicatedStorage", "ServerScriptService", "ServerStorage",
    "StarterGui", "StarterPack", "StarterPlayer", "SoundService",
    "Teams", "TextChatService", "Chat", "CollectionService",
    "ContentProvider", "HttpService", "LocalizationService",
    "MarketplaceService", "MaterialService", "RunService",
    "TweenService", "UserInputService", "GuiService"
}

local gui = Instance.new("ScreenGui")
gui.Name = "XREXZOB_DEX"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0.94, 0, 0.78, 0)
main.Position = UDim2.new(0.03, 0, 0.11, 0)
main.BackgroundColor3 = Color3.fromRGB(25, 27, 34)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 9)

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Color3.fromRGB(37, 40, 50),
    BorderSizePixel = 0
}, main)

local title = make("TextLabel", {
    Size = UDim2.new(1, -45, 1, 0),
    Position = UDim2.fromOffset(10, 0),
    BackgroundTransparency = 1,
    Text = "XREXZOB DEX EXPLORER",
    TextColor3 = Color3.fromRGB(245, 245, 250),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(34, 28),
    Position = UDim2.new(1, -39, 0, 5),
    Text = "X",
    TextColor3 = Color3.new(1,1,1),
    BackgroundColor3 = Color3.fromRGB(160, 55, 65),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    BorderSizePixel = 0
}, top)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Drag window from title bar
local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or
       input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                  startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local search = make("TextBox", {
    Position = UDim2.fromOffset(8, 44),
    Size = UDim2.new(1, -16, 0, 30),
    BackgroundColor3 = Color3.fromRGB(42, 45, 56),
    TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "Search instance name / class...",
    PlaceholderColor3 = Color3.fromRGB(160,160,170),
    Text = "",
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    BorderSizePixel = 0
}, main)

local left = make("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 80),
    Size = UDim2.new(0.48, -10, 1, -88),
    BackgroundColor3 = Color3.fromRGB(31, 34, 43),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new()
}, main)
local leftLayout = make("UIListLayout", {Padding = UDim.new(0, 2)}, left)
leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    left.CanvasSize = UDim2.new(0, 0, 0, leftLayout.AbsoluteContentSize.Y + 8)
end)

local right = make("ScrollingFrame", {
    Position = UDim2.new(0.50, 2, 0, 80),
    Size = UDim2.new(0.50, -10, 1, -88),
    BackgroundColor3 = Color3.fromRGB(31, 34, 43),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new()
}, main)
local rightLayout = make("UIListLayout", {Padding = UDim.new(0, 4)}, right)
rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    right.CanvasSize = UDim2.new(0, 0, 0, rightLayout.AbsoluteContentSize.Y + 8)
end)

local selected
local function clear(frame)
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("GuiObject") and child ~= leftLayout and child ~= rightLayout then
            child:Destroy()
        end
    end
end

local function line(text, parent, height)
    return make("TextLabel", {
        Size = UDim2.new(1, -8, 0, height or 24),
        BackgroundColor3 = Color3.fromRGB(42, 45, 56),
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = Color3.fromRGB(230, 232, 240),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
        Font = Enum.Font.Code,
        TextSize = 11
    }, parent)
end

local function showProperties(obj)
    selected = obj
    clear(right)
    line("PROPERTIES", right, 27)
    line("Name: " .. obj.Name, right)
    line("ClassName: " .. obj.ClassName, right)
    line("Parent: " .. (obj.Parent and obj.Parent:GetFullName() or "nil"), right, 40)

    local ok, attrs = pcall(function() return obj:GetAttributes() end)
    if ok then
        line("ATTRIBUTES", right, 25)
        local found = false
        for k, v in pairs(attrs) do
            found = true
            line(tostring(k) .. " = " .. tostring(v), right, 34)
        end
        if not found then line("(no attributes)", right) end
    end

    local props = {"SoundId", "Volume", "PlaybackSpeed", "Looped", "AnimationId",
                   "Value", "Enabled", "Visible"}
    line("READABLE PROPERTIES", right, 25)
    for _, prop in ipairs(props) do
        local success, value = pcall(function() return obj[prop] end)
        if success and value ~= nil then line(prop .. ": " .. tostring(value), right, 34) end
    end

    if obj:IsA("LuaSourceContainer") then
        line("SCRIPT SOURCE", right, 25)
        line("Source is protected in normal client contexts. No source was fabricated.", right, 55)
    end

    local count = 0
    pcall(function() count = #obj:GetChildren() end)
    line("Children: " .. count, right)
end

local function makeNode(obj, depth, parent)
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, 25),
        BackgroundColor3 = Color3.fromRGB(37, 40, 50),
        BorderSizePixel = 0,
        TextColor3 = Color3.fromRGB(225, 228, 238),
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Code,
        TextSize = 11,
        Text = string.rep("  ", math.min(depth, 5)) .. (obj.Name or obj.ClassName)
    }, parent)
    b.MouseButton1Click:Connect(function() showProperties(obj) end)
end

local function buildTree(filter)
    clear(left)
    local matches = filter and filter:lower() or ""
    for _, serviceName in ipairs(SERVICES) do
        local ok, service = pcall(function() return game:GetService(serviceName) end)
        if ok and service then
            local serviceButton = make("TextButton", {
                Size = UDim2.new(1, -4, 0, 27),
                BackgroundColor3 = Color3.fromRGB(65, 70, 88),
                BorderSizePixel = 0,
                TextColor3 = Color3.fromRGB(255, 190, 95),
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                Text = "▸ " .. service.Name
            }, left)
            serviceButton.MouseButton1Click:Connect(function()
                showProperties(service)
                local expanded = serviceButton.Text:sub(1, 1) == "▸"
                serviceButton.Text = (expanded and "▾ " or "▸ ") .. service.Name
                if expanded then
                    local children = service:GetChildren()
                    for _, child in ipairs(children) do
                        if matches == "" or child.Name:lower():find(matches, 1, true)
                           or child.ClassName:lower():find(matches, 1, true) then
                            makeNode(child, 1, left)
                        end
                    end
                else
                    buildTree(matches)
                end
            end)
        end
    end

    if matches ~= "" then
        line("SEARCH MATCHES", left, 25)
        for _, serviceName in ipairs(SERVICES) do
            local ok, service = pcall(function() return game:GetService(serviceName) end)
            if ok and service then
                local descendants = {}
                pcall(function() descendants = service:GetDescendants() end)
                for _, obj in ipairs(descendants) do
                    if obj.Name:lower():find(matches, 1, true) or
                       obj.ClassName:lower():find(matches, 1, true) then
                        makeNode(obj, 1, left)
                    end
                end
            end
        end
    end
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    buildTree(search.Text)
end)

buildTree("")
line("Select an instance to inspect its properties.", right, 42)
