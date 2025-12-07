-- Configuración (podés seguir modificándola)
local defaultHighlightColor = Color3.fromRGB(255, 255, 255) -- Color blanco por defecto
local outlineColor = Color3.fromRGB(0, 0, 0) 		   -- Borde negro
local fillTransparency = 0.5 				   -- Transparencia del relleno
local outlineTransparency = 0 				   -- Transparencia del borde
local maxDistance = 500 				   -- Distancia máxima para ver el highlight

-- Tabla para guardar distancias (optimización)
local playerDistances = {}

-- Función para obtener color según equipo
local function getHighlightColor(player)
    local team = player.Team
    if team then
        return team.TeamColor.Color
    else
        return defaultHighlightColor
    end
end

-- Crear highlight
local function createHighlight(player)
    local character = player.Character or player.CharacterAdded:Wait()
    if character and not character:FindFirstChild("PlayerHighlight") then
        local highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.Adornee = character
        highlight.FillColor = getHighlightColor(player)
        highlight.OutlineColor = outlineColor
        highlight.FillTransparency = fillTransparency
        highlight.OutlineTransparency = outlineTransparency
        highlight.Parent = character
    end
end

-- Quitar highlight
local function removeHighlight(player)
    local character = player.Character
    if character then
        local highlight = character:FindFirstChild("PlayerHighlight")
        if highlight then
            highlight:Destroy()
        end
    end
end

-- Actualizar según distancia
local function updateHighlights()
    local localPlayer = game.Players.LocalPlayer
    local localCharacter = localPlayer.Character
    if not localCharacter or not localCharacter.PrimaryPart then return end
    
    local localPosition = localCharacter.PrimaryPart.Position
    
    for _, player in pairs(game.Players:GetPlayers()) do
        if player ~= localPlayer then
            local character = player.Character
            if character and character.PrimaryPart then
                local distance = (localPosition - character.PrimaryPart.Position).Magnitude
                playerDistances[player] = distance
                
                if distance <= maxDistance then
                    createHighlight(player)
                else
                    removeHighlight(player)
                end
            end
        end
    end
end

-- Eventos de jugadores
game.Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait() -- pequeño delay para que cargue bien el personaje
        createHighlight(player)
    end)
    player.CharacterRemoving:Connect(removeHighlight)
end)

game.Players.PlayerRemoving:Connect(function(player)
    removeHighlight(player)
    playerDistances[player] = nil
end)

-- Bucle principal (siempre activo)
spawn(function()
    while task.wait(0.5) do
        updateHighlights()
    end
end)
