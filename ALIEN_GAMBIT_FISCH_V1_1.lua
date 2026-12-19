--[[
    ALIEN GAMBIT - FISCH EDITION
    Human-Like Auto Fish foundation
    Version: 1.1

    Includes the requested human-style behavior engine:
      - variable reaction timing
      - changing performance (excellent / average / imperfect)
      - small tracking errors and recovery chances
      - occasional deliberate missed catches

    IMPORTANT: The behavior engine is ready to be driven by a Fisch bar detector,
    but Fisch's current minigame UI detector and executor input adapter are not
    connected in this file yet. The GUI will not fish by itself until those are
    matched to the live minigame.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("AlienGambitFisch")
if old then
    old:Destroy()
end

local GREEN = Color3.fromRGB(80, 255, 120)
local DARK = Color3.fromRGB(10, 16, 13)
local PANEL = Color3.fromRGB(17, 27, 21)
local MUTED = Color3.fromRGB(150, 170, 155)
local WHITE = Color3.fromRGB(235, 245, 237)

local gui = Instance.new("ScreenGui")
gui.Name = "AlienGambitFisch"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(560, 370)
main.Position = UDim2.new(0.5, -280, 0.5, -185)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = GREEN
stroke.Thickness = 1.5
stroke.Transparency = 0.15
stroke.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 58)
header.BackgroundColor3 = PANEL
header.BorderSizePixel = 0
header.Parent = main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 7)
title.Size = UDim2.new(1, -90, 0, 25)
title.Font = Enum.Font.GothamBold
title.Text = "👽  ALIEN GAMBIT"
title.TextColor3 = GREEN
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(18, 32)
subtitle.Size = UDim2.new(1, -100, 0, 16)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "FISCH EDITION  •  HUMAN-LIKE FISHING"
subtitle.TextColor3 = MUTED
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 30)
close.Position = UDim2.new(1, -44, 0, 14)
close.BackgroundColor3 = Color3.fromRGB(35, 55, 41)
close.Text = "×"
close.TextColor3 = WHITE
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.Parent = header
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(12, 70)
sidebar.Size = UDim2.fromOffset(138, 286)
sidebar.BackgroundColor3 = PANEL
sidebar.BorderSizePixel = 0
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 9)

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(162, 70)
content.Size = UDim2.new(1, -174, 1, -82)
content.BackgroundColor3 = PANEL
content.BorderSizePixel = 0
content.Parent = main
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 9)

local pageTitle = Instance.new("TextLabel")
pageTitle.BackgroundTransparency = 1
pageTitle.Position = UDim2.fromOffset(16, 12)
pageTitle.Size = UDim2.new(1, -32, 0, 26)
pageTitle.Font = Enum.Font.GothamBold
pageTitle.Text = "HUMAN-LIKE AUTO FISH"
pageTitle.TextColor3 = WHITE
pageTitle.TextSize = 16
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.Parent = content

local pageHint = Instance.new("TextLabel")
pageHint.BackgroundTransparency = 1
pageHint.Position = UDim2.fromOffset(16, 39)
pageHint.Size = UDim2.new(1, -32, 0, 34)
pageHint.Font = Enum.Font.Gotham
pageHint.Text = "Variable reactions, imperfect tracking, recovery, and occasional misses. Detector hookup still required."
pageHint.TextColor3 = MUTED
pageHint.TextSize = 11
pageHint.TextWrapped = true
pageHint.TextXAlignment = Enum.TextXAlignment.Left
pageHint.Parent = content

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(16, 82)
status.Size = UDim2.new(1, -32, 0, 34)
status.BackgroundColor3 = Color3.fromRGB(27, 45, 32)
status.BorderSizePixel = 0
status.Font = Enum.Font.GothamSemibold
status.Text = "●  STATUS: UI READY — BEHAVIOR ENGINE READY / DETECTOR NEEDED"
status.TextColor3 = GREEN
status.TextSize = 10
status.TextWrapped = true
status.Parent = content
Instance.new("UICorner", status).CornerRadius = UDim.new(0, 7)

local settings = {
    enabled = false,
    reactionDelay = 0.22,
    smoothness = 0.65,
    correction = 0.45,
    naturalDelay = true,
    smooth = true,
    -- Human-like performance probabilities, selected per catch attempt.
    excellentChance = 0.34,
    averageChance = 0.46,
    imperfectChance = 0.20,
    missChance = 0.055,
    recoveryChance = 0.62,
    minReaction = 0.12,
    maxReaction = 0.48,
}

local function makeToggle(y, labelText, callback)
    local row = Instance.new("Frame")
    row.Position = UDim2.fromOffset(16, y)
    row.Size = UDim2.new(1, -32, 0, 42)
    row.BackgroundColor3 = Color3.fromRGB(22, 35, 26)
    row.BorderSizePixel = 0
    row.Parent = content
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(12, 0)
    label.Size = UDim2.new(1, -100, 1, 0)
    label.Font = Enum.Font.GothamSemibold
    label.Text = labelText
    label.TextColor3 = WHITE
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(68, 26)
    button.Position = UDim2.new(1, -80, 0.5, -13)
    button.BackgroundColor3 = Color3.fromRGB(48, 62, 51)
    button.Text = "OFF"
    button.TextColor3 = WHITE
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.Parent = row
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

    button.MouseButton1Click:Connect(function()
        local value = callback()
        button.Text = value and "ON" or "OFF"
        button.BackgroundColor3 = value and GREEN or Color3.fromRGB(48, 62, 51)
        button.TextColor3 = value and DARK or WHITE
    end)
    return button
end

makeToggle(128, "Human-like Auto Fish", function()
    settings.enabled = not settings.enabled
    -- Placeholder only: no game input is sent until the Fisch bar detector is implemented.
    status.Text = settings.enabled
        and "●  STATUS: ARMED — WAITING FOR FISHING-BAR INTEGRATION"
        or "●  STATUS: PAUSED — DETECTOR NOT CONNECTED"
    return settings.enabled
end)

makeToggle(178, "Smooth Tracking Mode", function()
    settings.smooth = not settings.smooth
    return settings.smooth
end)

makeToggle(228, "Natural Reaction Delay", function()
    settings.naturalDelay = not settings.naturalDelay
    return settings.naturalDelay
end)

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.Position = UDim2.new(0, 16, 1, -30)
footer.Size = UDim2.new(1, -32, 0, 18)
footer.Font = Enum.Font.Gotham
footer.Text = "MADE BY ALIEN GAMBIT  •  NEVER STOP EVOLVING"
footer.TextColor3 = MUTED
footer.TextSize = 9
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Parent = content

local navItems = {"Home", "Auto Fish", "Settings", "Info"}
for index, item in ipairs(navItems) do
    local nav = Instance.new("TextButton")
    nav.Position = UDim2.fromOffset(9, 10 + (index - 1) * 48)
    nav.Size = UDim2.new(1, -18, 0, 38)
    nav.BackgroundColor3 = index == 2 and Color3.fromRGB(35, 68, 43) or PANEL
    nav.BorderSizePixel = 0
    nav.Text = item
    nav.TextColor3 = index == 2 and GREEN or MUTED
    nav.TextSize = 12
    nav.Font = Enum.Font.GothamSemibold
    nav.Parent = sidebar
    Instance.new("UICorner", nav).CornerRadius = UDim.new(0, 7)
    nav.MouseButton1Click:Connect(function()
        for _, child in ipairs(sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                child.BackgroundColor3 = PANEL
                child.TextColor3 = MUTED
            end
        end
        nav.BackgroundColor3 = Color3.fromRGB(35, 68, 43)
        nav.TextColor3 = GREEN
        if item == "Home" then
            pageTitle.Text = "WELCOME TO ALIEN GAMBIT"
            pageHint.Text = "Fisch Edition — your fishing assistant dashboard."
        elseif item == "Auto Fish" then
            pageTitle.Text = "HUMAN-LIKE AUTO FISH"
            pageHint.Text = "Variable reactions, imperfect tracking, recovery, and occasional misses. Detector hookup still required."
        elseif item == "Settings" then
            pageTitle.Text = "SETTINGS"
            pageHint.Text = "Reaction delay: 0.12–0.48s. Performance varies each attempt; small errors can recover, and rare misses happen."
        else
            pageTitle.Text = "INFORMATION"
            pageHint.Text = "Made by Alien Gambit and ChatGPT. Human behavior engine included; live Fisch detector/input adapter remains to be connected."
        end
    end)
end

-- Drag window with mouse or touch.
local dragging, dragInput, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

--[[
    HUMAN-LIKE BEHAVIOR ENGINE

    A future Fisch UI detector should call:
        local profile = _G.ALIEN_GAMBIT_FISCH.BeginAttempt()
        local delay = _G.ALIEN_GAMBIT_FISCH.GetReactionDelay()
        local result = _G.ALIEN_GAMBIT_FISCH.Step(barCenter, targetCenter, barWidth)

    Step() returns a normalized movement recommendation and state. It does NOT
    send inputs; an executor-specific input adapter must apply the recommendation.
]]
local behavior = {
    profile = "average",
    missThisAttempt = false,
    recovered = false,
    errorBias = 0,
    lastStep = 0,
}

local function randomRange(low, high)
    return low + (high - low) * math.random()
end

local function beginAttempt()
    local roll = math.random()
    if roll <= settings.excellentChance then
        behavior.profile = "excellent"
    elseif roll <= settings.excellentChance + settings.averageChance then
        behavior.profile = "average"
    else
        behavior.profile = "imperfect"
    end
    behavior.missThisAttempt = math.random() < settings.missChance
    behavior.recovered = false
    behavior.errorBias = 0
    behavior.lastStep = 0
    return {
        profile = behavior.profile,
        willOccasionallyMiss = behavior.missThisAttempt,
    }
end

local function getReactionDelay()
    if not settings.naturalDelay then
        return 0.05
    end
    local delay = randomRange(settings.minReaction, settings.maxReaction)
    if behavior.profile == "excellent" then
        delay = delay * randomRange(0.72, 0.92)
    elseif behavior.profile == "imperfect" then
        delay = delay * randomRange(1.12, 1.45)
    end
    return delay
end

-- barCenter and targetCenter are normalized screen positions (0 to 1).
-- barWidth is the normalized width of the controllable bar.
local function step(barCenter, targetCenter, barWidth)
    if not settings.enabled then
        return { active = false, reason = "disabled" }
    end
    if type(barCenter) ~= "number" or type(targetCenter) ~= "number" or type(barWidth) ~= "number" then
        return { active = false, reason = "invalid detector data" }
    end
    if behavior.missThisAttempt then
        return { active = true, miss = true, movement = 0, profile = behavior.profile }
    end

    local error = targetCenter - barCenter
    local tolerance = math.max(0.006, barWidth * 0.08)
    local accuracy = behavior.profile == "excellent" and 0.94
        or behavior.profile == "average" and 0.76 or 0.56

    -- Imperfect profiles add occasional small directional errors.
    if behavior.profile ~= "excellent" and math.random() < (behavior.profile == "imperfect" and 0.28 or 0.11) then
        behavior.errorBias = randomRange(-0.025, 0.025)
    else
        behavior.errorBias = behavior.errorBias * 0.55
    end

    local movement = error * accuracy + behavior.errorBias
    if settings.smooth then
        movement = movement * settings.smoothness
    end

    -- After a mistake, some attempts naturally correct back toward the target.
    local outside = math.abs(error) > tolerance
    if outside and not behavior.recovered and math.random() < settings.recoveryChance then
        behavior.recovered = true
        movement = error * math.min(0.98, accuracy + 0.18)
    end

    behavior.lastStep = movement
    return {
        active = true,
        miss = false,
        movement = math.clamp(movement, -0.12, 0.12),
        profile = behavior.profile,
        withinTolerance = math.abs(error) <= tolerance,
        recovered = behavior.recovered,
        reactionDelay = getReactionDelay(),
    }
end

_G.ALIEN_GAMBIT_FISCH = {
    Settings = settings,
    BeginAttempt = beginAttempt,
    GetReactionDelay = getReactionDelay,
    Step = step,
}

print("[ALIEN GAMBIT] Fisch GUI + human-like behavior engine loaded. Live detector/input adapter still required.")
