local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Arena = require(script.Parent.Arena)
local RoundManager = require(script.Parent.RoundManager)

local arena = Arena.new()
arena:Generate()

local state = Instance.new("Folder")
state.Name = "ColorPanicState"
state.Parent = ReplicatedStorage

local rounds = RoundManager.new(arena, state)

local function onCharacterAdded(player, character)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    if not root or player.Character ~= character then
        return
    end
    character:PivotTo(arena:GetSpawnCFrame(rounds:GetSpawnColor()))
end

local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)
    if player.Character then
        task.spawn(onCharacterAdded, player, player.Character)
    end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
    onPlayerAdded(player)
end

task.spawn(function()
    while true do
        for _, player in Players:GetPlayers() do
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and root.Position.Y < Config.ArenaHeight - Config.FallDistance then
                humanoid.Health = 0
            end
        end
        task.wait(0.25)
    end
end)

rounds:Run()
