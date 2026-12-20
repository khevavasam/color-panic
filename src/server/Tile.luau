local Tile = {}
Tile.__index = Tile

function Tile.new(position, config, parent)
    local part = Instance.new("Part")
    part.Name = "Tile"
    part.Size = Vector3.new(config.TileSize, config.TileThickness, config.TileSize)
    part.Position = position
    part.Anchored = true
    part.Material = Enum.Material.SmoothPlastic
    part.Color = config.Visual.TileFrame

    local surface = Instance.new("Part")
    surface.Name = "NeonSurface"
    local visual = config.Visual
    surface.Size = Vector3.new(
        config.TileSize - visual.TileBorder * 2,
        visual.TileSurfaceHeight,
        config.TileSize - visual.TileBorder * 2
    )
    surface.Position = position + Vector3.new(0, config.TileThickness / 2 + visual.TileSurfaceHeight / 2 - 0.01, 0)
    surface.Anchored = true
    surface.Material = Enum.Material.Neon
    surface.CanCollide = false
    surface.CanTouch = false
    surface.CanQuery = false
    surface.CastShadow = false
    surface.Parent = part
    part.Parent = parent

    return setmetatable({ Part = part, Surface = surface }, Tile)
end

function Tile:SetColor(index, color)
    self.ColorIndex = index
    self.Surface.Color = color
end

function Tile:SetVisible(visible)
    self.Part.Transparency = visible and 0 or 1
    self.Surface.Transparency = visible and 0 or 1
    self.Part.CanCollide = visible
    self.Part.CanTouch = visible
    self.Part.CanQuery = visible
end

return Tile
