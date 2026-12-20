local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local RoundManager = {}
RoundManager.__index = RoundManager

function RoundManager.new(arena, state)
    return setmetatable({
        Arena = arena,
        State = state,
        Random = Random.new(),
        Round = 0,
        SafeColor = nil,
        Hidden = false,
    }, RoundManager)
end

function RoundManager:SetPhase(phase, duration)
    self.State:SetAttribute("Round", self.Round)
    self.State:SetAttribute("ColorIndex", self.SafeColor)
    self.State:SetAttribute("EndsAt", workspace:GetServerTimeNow() + duration)
    self.State:SetAttribute("Phase", phase)
    task.wait(duration)
end

function RoundManager:GetSpawnColor()
    return self.Hidden and self.SafeColor or nil
end

function RoundManager:Run()
    while true do
        if #Players:GetPlayers() == 0 then
            self.State:SetAttribute("Phase", "Waiting")
            task.wait(0.5)
        else
            self.Round += 1
            self.SafeColor = nil
            self.Hidden = false
            self.Arena:Restore()
            self.Arena:Randomize()
            self:SetPhase("Intermission", Config.IntermissionDuration)

            self.SafeColor = self.Random:NextInteger(1, #Config.Colors)
            self:SetPhase("Countdown", Config.CountdownDuration)

            self.Hidden = true
            self.Arena:ShowSafeColor(self.SafeColor)
            self:SetPhase("Hidden", Config.HiddenDuration)
        end
    end
end

return RoundManager
