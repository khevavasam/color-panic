local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Tile = require(script.Parent.Tile)

local Arena = {}
Arena.__index = Arena

function Arena.new()
    return setmetatable({ Tiles = {}, Random = Random.new() }, Arena)
end

local function sceneryPart(parent, name, size, position, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color
    part.Material = material
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Parent = parent
    return part
end

function Arena:GenerateScenery()
    local visual = Config.Visual
    local scenery = Instance.new("Model")
    scenery.Name = "ColorPanicScenery"
    local extent = ((Config.GridSize - 1) * (Config.TileSize + Config.TileGap) + Config.TileSize) / 2
        + visual.DecorationOffset
    local height = Config.ArenaHeight

    for _, direction in { -1, 1 } do
        local side = direction * extent
        local positions = {
            Vector3.new(side, height - 3, 0),
            Vector3.new(0, height - 3, side),
        }
        local sizes = {
            Vector3.new(1.2, 1.6, extent * 2),
            Vector3.new(extent * 2, 1.6, 1.2),
        }
        for index, position in positions do
            sceneryPart(scenery, "Perimeter", sizes[index], position, visual.Structure, Enum.Material.Metal)
            local glowSize = Vector3.new(sizes[index].X + 0.05, 0.18, sizes[index].Z + 0.05)
            sceneryPart(scenery, "LightStrip", glowSize, position + Vector3.new(0, 0.9, 0), visual.Accent, Enum.Material.Neon)
        end
        for _, other in { -1, 1 } do
            local position = Vector3.new(side, height + 1, other * extent)
            sceneryPart(scenery, "Beacon", Vector3.new(2.5, 12, 2.5), position, visual.Structure, Enum.Material.Metal)
            sceneryPart(scenery, "BeaconLight", Vector3.new(2.7, 0.35, 2.7),
                position + Vector3.new(0, 6, 0), visual.SecondaryAccent, Enum.Material.Neon)
            sceneryPart(scenery, "BeaconBand", Vector3.new(2.7, 0.25, 2.7),
                position + Vector3.new(0, 3.5, 0), visual.Accent, Enum.Material.Neon)
        end
    end

    local planetPosition = Vector3.new(0, height, 0) + visual.PlanetOffset
    local diameter = visual.PlanetRadius * 2
    local planet = sceneryPart(scenery, "Planet", Vector3.new(diameter, diameter, diameter),
        planetPosition, visual.PlanetColor, Enum.Material.SmoothPlastic)
    planet.Shape = Enum.PartType.Ball

    local lightAnchor = sceneryPart(scenery, "PlanetLight", Vector3.new(1, 1, 1),
        planetPosition + Vector3.new(-40, 25, 30), visual.OrbitColor, Enum.Material.SmoothPlastic)
    lightAnchor.Transparency = 1
    local light = Instance.new("PointLight")
    light.Color = visual.OrbitColor
    light.Brightness = 3
    light.Range = 60
    light.Parent = lightAnchor

    local tilt = CFrame.Angles(math.rad(18), 0, math.rad(-12))
    local function orbitPoint(angle)
        local radius = visual.PlanetRadius * 1.65
        local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
        return planetPosition + tilt:VectorToWorldSpace(offset)
    end
    for segment = 0, 47 do
        local startPoint = orbitPoint(segment / 48 * math.pi * 2)
        local endPoint = orbitPoint((segment + 1) / 48 * math.pi * 2)
        local midpoint = (startPoint + endPoint) / 2
        local ring = sceneryPart(scenery, "Orbit", Vector3.new(0.65, 0.65, (endPoint - startPoint).Magnitude + 0.1),
            midpoint, visual.OrbitColor, Enum.Material.Neon)
        ring.CFrame = CFrame.lookAt(midpoint, endPoint)
    end

    local random = Random.new(42)
    for _ = 1, visual.StarCount do
        local angle = random:NextNumber(0, math.pi * 2)
        local elevation = random:NextNumber(-0.75, 0.9)
        local horizontal = math.sqrt(1 - elevation * elevation)
        local position = Vector3.new(math.cos(angle) * horizontal, elevation, math.sin(angle) * horizontal)
            * visual.StarRadius + Vector3.new(0, height, 0)
        local size = random:NextNumber(0.25, 0.85)
        local star = sceneryPart(scenery, "Star", Vector3.new(size, size, size),
            position, Config.Visual.HudText, Enum.Material.Neon)
        star.Shape = Enum.PartType.Ball
    end
    scenery.Parent = workspace
end

function Arena:Generate()
    local model = Instance.new("Model")
    model.Name = "ColorPanicArena"
    local spacing = Config.TileSize + Config.TileGap
    local center = (Config.GridSize - 1) / 2

    for row = 1, Config.GridSize do
        for column = 1, Config.GridSize do
            local position = Vector3.new(
                (column - 1 - center) * spacing,
                Config.ArenaHeight,
                (row - 1 - center) * spacing
            )
            table.insert(self.Tiles, Tile.new(position, Config, model))
        end
    end

    self:Randomize()
    model.Parent = workspace
    self:GenerateScenery()
end

function Arena:Randomize()
    local colors = {}
    for index = 1, #self.Tiles do
        colors[index] = (index - 1) % #Config.Colors + 1
    end
    for index = #colors, 2, -1 do
        local other = self.Random:NextInteger(1, index)
        colors[index], colors[other] = colors[other], colors[index]
    end
    for index, tile in self.Tiles do
        local colorIndex = colors[index]
        tile:SetColor(colorIndex, Config.Colors[colorIndex].Value)
    end
end

function Arena:ShowSafeColor(colorIndex)
    for _, tile in self.Tiles do
        tile:SetVisible(tile.ColorIndex == colorIndex)
    end
end

function Arena:Restore()
    for _, tile in self.Tiles do
        tile:SetVisible(true)
    end
end

function Arena:GetSpawnCFrame(colorIndex)
    local closest
    local distance = math.huge
    for _, tile in self.Tiles do
        if not colorIndex or tile.ColorIndex == colorIndex then
            local position = tile.Part.Position
            local horizontalDistance = position.X ^ 2 + position.Z ^ 2
            if horizontalDistance < distance then
                closest = position
                distance = horizontalDistance
            end
        end
    end
    return CFrame.new(closest + Vector3.new(0, Config.TileThickness / 2 + Config.SpawnHeight, 0))
end

return Arena
