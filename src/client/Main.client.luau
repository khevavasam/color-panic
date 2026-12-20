local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local visual = Config.Visual
local state = ReplicatedStorage:WaitForChild("ColorPanicState")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui")
screen.Name = "ColorPanicHUD"
screen.ResetOnSpawn = false
screen.Parent = playerGui

local panel = Instance.new("CanvasGroup")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 12)
panel.Size = UDim2.new(0.9, 0, 0, visual.HudHeight)
panel.BackgroundColor3 = visual.HudBackground
panel.BorderSizePixel = 0
panel.GroupTransparency = 1
panel.Parent = screen

local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(visual.HudWidth, visual.HudHeight)
limit.Parent = panel

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = visual.Accent
stroke.Transparency = 0.3
stroke.Thickness = 1.5
stroke.Parent = panel

local function makeLabel(name, position, size, font, textSize, color)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Position = position
    label.Size = size
    label.BackgroundTransparency = 1
    label.Font = font
    label.TextSize = textSize
    label.TextColor3 = color
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = panel
    return label
end

local caption = makeLabel("Caption", UDim2.new(0, 18, 0, 10), UDim2.new(1, -36, 0, 24),
    Enum.Font.Code, 15, visual.HudMuted)

local swatch = Instance.new("Frame")
swatch.Name = "ColorIndicator"
swatch.Position = UDim2.new(0, 18, 0, 43)
swatch.Size = UDim2.fromOffset(48, 48)
swatch.BackgroundColor3 = visual.Accent
swatch.BorderSizePixel = 0
swatch.Parent = panel

local swatchCorner = Instance.new("UICorner")
swatchCorner.CornerRadius = UDim.new(0, 12)
swatchCorner.Parent = swatch

local target = makeLabel("Target", UDim2.new(0, 78, 0, 39), UDim2.new(1, -158, 0, 54),
    Enum.Font.GothamBold, 28, visual.HudText)
target.TextTruncate = Enum.TextTruncate.AtEnd

local timer = makeLabel("Timer", UDim2.new(1, -76, 0, 39), UDim2.fromOffset(58, 54),
    Enum.Font.Code, 27, visual.HudText)
timer.TextXAlignment = Enum.TextXAlignment.Right

local track = Instance.new("Frame")
track.Name = "ProgressTrack"
track.Position = UDim2.new(0, 18, 1, -29)
track.Size = UDim2.new(1, -36, 0, 8)
track.BackgroundColor3 = visual.Structure
track.BorderSizePixel = 0
track.Parent = panel

local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = track

local fill = Instance.new("Frame")
fill.Name = "Progress"
fill.Size = UDim2.fromScale(1, 1)
fill.BackgroundColor3 = visual.Accent
fill.BorderSizePixel = 0
fill.Parent = track

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = fill

local progressTween
local colorTween
local strokeTween
local transition = TweenInfo.new(visual.TransitionTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local durations = {
    Intermission = Config.IntermissionDuration,
    Countdown = Config.CountdownDuration,
    Hidden = Config.HiddenDuration,
}

local function updatePhase()
    local phase = state:GetAttribute("Phase")
    local color = Config.Colors[state:GetAttribute("ColorIndex") or 0]
    local duration = durations[phase] or 0
    local remaining = math.max(0, (state:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow())
    local accent = color and color.Value or visual.Accent

    caption.Text = phase == "Countdown" and "FIND THE SAFE COLOR"
        or phase == "Hidden" and "STAY ON THE SAFE TILE"
        or "COLOR PANIC / ROUND " .. tostring(state:GetAttribute("Round") or 0)
    target.Text = color and (phase == "Countdown" or phase == "Hidden") and color.Name
        or (phase == "Intermission" and "Get ready" or "Waiting")

    if colorTween then colorTween:Cancel() end
    if strokeTween then strokeTween:Cancel() end
    colorTween = TweenService:Create(swatch, transition, { BackgroundColor3 = accent })
    strokeTween = TweenService:Create(stroke, transition, { Color = accent })
    colorTween:Play()
    strokeTween:Play()
    fill.BackgroundColor3 = accent

    if progressTween then progressTween:Cancel() end
    local fraction = duration > 0 and math.clamp(remaining / duration, 0, 1) or 0
    fill.Size = UDim2.fromScale(fraction, 1)
    if remaining > 0 and duration > 0 then
        progressTween = TweenService:Create(fill, TweenInfo.new(remaining, Enum.EasingStyle.Linear), {
            Size = UDim2.fromScale(0, 1),
        })
        progressTween:Play()
    end
end

local pending = false
local function scheduleUpdate()
    if pending then return end
    pending = true
    task.defer(function()
        pending = false
        updatePhase()
    end)
end

for _, attribute in { "Phase", "ColorIndex", "EndsAt", "Round" } do
    state:GetAttributeChangedSignal(attribute):Connect(scheduleUpdate)
end
updatePhase()
TweenService:Create(panel, transition, { GroupTransparency = 0 }):Play()

RunService.RenderStepped:Connect(function()
    local phase = state:GetAttribute("Phase")
    local remaining = math.max(0, math.ceil((state:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow()))
    local text = durations[phase] and tostring(remaining) .. "s" or ""
    if timer.Text ~= text then timer.Text = text end
end)
