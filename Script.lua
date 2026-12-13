
--============================================================
-- NEXUS AI v2.0 | ALL-IN-ONE
-- Natural Disaster Survival
-- Client-side observation and survival assistant
--============================================================

-- SERVICES
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--============================================================
-- CONFIGURATION
--============================================================

local CONFIG = {
    Radius = 120,
    PredictionTime = 3,
    UpdateInterval = 0.5,
    SignalInterval = 2,
    MemoryInterval = 2,
    MaxMemory = 100,
    MaxEvents = 80,
    MaxSearchResults = 12
}

--============================================================
-- NEXUS CORE
--============================================================

local Nexus = {
    Version = "2.0",
    Running = false,

    Spy = true,
    Radar = true,
    Adaptive = true,

    Objects = {},
    Threats = {},
    Memory = {},
    Patterns = {},
    Events = {},
    Connections = {},

    Signals = {},
    LastRisk = "INDETERMINADO",
    LastState = "AGUARDANDO",
    Confidence = "BAIXA",

    LastAlert = "",
    LastMemory = 0,
    LastSignalScan = 0,

    Recommendation = "Aguardando observações...",
    StartedAt = 0
}

--============================================================
-- GUI HELPERS
--============================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NexusAI_v20"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(440, 540)
Main.Position = UDim2.new(0.5, -220, 0.5, -270)
Main.BackgroundColor3 = Color3.fromRGB(17, 19, 27)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(65, 105, 180)
Stroke.Thickness = 1.5
Stroke.Parent = Main

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, -55, 0, 45)
Header.Position = UDim2.fromOffset(12, 0)
Header.BackgroundTransparency = 1
Header.Text = "NEXUS AI  |  MISSION CONTROL"
Header.TextColor3 = Color3.fromRGB(110, 175, 255)
Header.Font = Enum.Font.GothamBold
Header.TextSize = 15
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Parent = Main

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(35, 32)
Close.Position = UDim2.new(1, -43, 0, 7)
Close.BackgroundColor3 = Color3.fromRGB(120, 45, 55)
Close.Text = "X"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.Font = Enum.Font.GothamBold
Close.TextSize = 14
Close.Parent = Main

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 7)
CloseCorner.Parent = Close

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -24, 0, 28)
Status.Position = UDim2.fromOffset(12, 48)
Status.BackgroundColor3 = Color3.fromRGB(28, 33, 45)
Status.TextColor3 = Color3.fromRGB(100, 220, 150)
Status.Font = Enum.Font.GothamBold
Status.TextSize = 12
Status.Text = "INICIALIZANDO..."
Status.Parent = Main

local StatusCorner = Instance.new("UICorner")
StatusCorner.CornerRadius = UDim.new(0, 6)
StatusCorner.Parent = Status

local Output = Instance.new("ScrollingFrame")
Output.Size = UDim2.new(1, -24, 1, -150)
Output.Position = UDim2.fromOffset(12, 85)
Output.BackgroundColor3 = Color3.fromRGB(23, 26, 36)
Output.BorderSizePixel = 0
Output.ScrollBarThickness = 5
Output.CanvasSize = UDim2.new()
Output.Parent = Main

local OutputCorner = Instance.new("UICorner")
OutputCorner.CornerRadius = UDim.new(0, 7)
OutputCorner.Parent = Output

local OutputText = Instance.new("TextLabel")
OutputText.Size = UDim2.new(1, -20, 0, 0)
OutputText.Position = UDim2.fromOffset(10, 10)
OutputText.AutomaticSize = Enum.AutomaticSize.Y
OutputText.BackgroundTransparency = 1
OutputText.TextColor3 = Color3.fromRGB(220, 225, 240)
OutputText.Font = Enum.Font.Code
OutputText.TextSize = 12
OutputText.TextWrapped = true
OutputText.TextXAlignment = Enum.TextXAlignment.Left
OutputText.TextYAlignment = Enum.TextYAlignment.Top
OutputText.Text = "NEXUS AI carregando..."
OutputText.Parent = Output

local Input = Instance.new("TextBox")
Input.Size = UDim2.new(1, -105, 0, 38)
Input.Position = UDim2.new(0, 12, 1, -52)
Input.BackgroundColor3 = Color3.fromRGB(31, 36, 49)
Input.TextColor3 = Color3.new(1, 1, 1)
Input.PlaceholderColor3 = Color3.fromRGB(145, 150, 165)
Input.PlaceholderText = "Digite um comando..."
Input.Text = ""
Input.ClearTextOnFocus = false
Input.Font = Enum.Font.Gotham
Input.TextSize = 13
Input.Parent = Main

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 7)
InputCorner.Parent = Input

local Send = Instance.new("TextButton")
Send.Size = UDim2.fromOffset(80, 38)
Send.Position = UDim2.new(1, -92, 1, -52)
Send.BackgroundColor3 = Color3.fromRGB(45, 100, 180)
Send.Text = "ENVIAR"
Send.TextColor3 = Color3.new(1, 1, 1)
Send.Font = Enum.Font.GothamBold
Send.TextSize = 12
Send.Parent = Main

local SendCorner = Instance.new("UICorner")
SendCorner.CornerRadius = UDim.new(0, 7)
SendCorner.Parent = Send

-- Parent GUI
ScreenGui.Parent = PlayerGui

local function SetOutput(text)
    OutputText.Text = tostring(text)
    task.defer(function()
        Output.CanvasSize = UDim2.fromOffset(
            0,
            OutputText.AbsoluteSize.Y + 25
        )
        Output.CanvasPosition = Vector2.new(0, 0)
    end)
end

local function SetStatus(text, color)
    Status.Text = tostring(text)

    if color then
        Status.TextColor3 = color
    end
end

-- Drag window
local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

--============================================================
-- NORMALIZATION
--============================================================

local function Normalize(value)
    value = string.lower(tostring(value or ""))

    local accents = {
        ["á"]="a", ["à"]="a", ["ã"]="a", ["â"]="a",
        ["é"]="e", ["ê"]="e",
        ["í"]="i",
        ["ó"]="o", ["ô"]="o", ["õ"]="o",
        ["ú"]="u",
        ["ç"]="c"
    }

    for original, replacement in pairs(accents) do
        value = value:gsub(original, replacement)
    end

    return value
end

--============================================================
-- EVENT MEMORY
--============================================================

local function AddEvent(category, message)
    table.insert(Nexus.Events, 1, {
        Time = os.clock(),
        Category = category,
        Message = tostring(message)
    })

    while #Nexus.Events > CONFIG.MaxEvents do
        table.remove(Nexus.Events)
    end
end

--============================================================
-- THREAT DATABASE
--============================================================

local ThreatKeywords = {
    lava = {"lava", "magma"},
    fire = {"fire", "flame", "fogo", "incendio"},
    meteor = {"meteor", "meteoro"},
    tsunami = {"wave", "tsunami", "onda"},
    falling = {"falling", "debris", "rubble", "destroco"},
    tornado = {"tornado", "twister"},
    flood = {"flood", "enchente", "inundacao"},
    earthquake = {"earthquake", "terremoto"},
    volcano = {"volcano", "vulcao"},
    blizzard = {"blizzard", "nevasca"},
    acid_rain = {"acid rain", "chuva acida"}
}

local Advice = {
    lava = "Afaste-se da lava e procure terreno seguro.",
    fire = "Afaste-se das chamas e procure cobertura.",
    meteor = "Observe os impactos e procure abrigo.",
    tsunami = "Procure terreno elevado e evite áreas baixas.",
    falling = "Afaste-se de objetos em queda.",
    tornado = "Procure abrigo resistente e evite janelas.",
    flood = "Procure locais elevados.",
    earthquake = "Afaste-se de estruturas instáveis.",
    volcano = "Mantenha distância da lava e do vulcão.",
    blizzard = "Procure abrigo e evite áreas expostas.",
    acid_rain = "Procure cobertura e evite exposição."
}

local function IdentifyThreat(name)
    name = Normalize(name)

    for threatType, keywords in pairs(ThreatKeywords) do
        for _, keyword in ipairs(keywords) do
            if name:find(Normalize(keyword), 1, true) then
                return threatType
            end
        end
    end

    return nil
end

--============================================================
-- TRIPLE SCAN
--============================================================

local Aliases = {
    cura = {"heal", "health", "medkit", "bandage"},
    vida = {"health", "heal"},
    velocidade = {"speed", "sprint"},
    protecao = {"shield", "protection"},
    abrigo = {"shelter", "house", "building"},
    barco = {"boat", "ship"},
    veiculo = {"vehicle", "car"}
}

local function TripleScan(query)
    query = Normalize(query)

    local roots = {
        Workspace,
        ReplicatedStorage,
        Player:FindFirstChildOfClass("Backpack"),
        Player.Character
    }

    local results = {}
    local seen = {}

    local function Add(object, score, reason)
        if not object or seen[object] then
            return
        end

        seen[object] = true

        table.insert(results, {
            Object = object,
            Name = object.Name,
            Location = object.Parent and object.Parent:GetFullName() or "?",
            Score = score,
            Reason = reason
        })
    end

    -- PASS 1: exact name
    for _, root in ipairs(roots) do
        if root then
            for _, object in ipairs(root:GetDescendants()) do
                if Normalize(object.Name) == query then
                    Add(object, 100, "Nome exato")
                end
            end
        end
    end

    -- PASS 2: aliases
    for key, words in pairs(Aliases) do
        if query:find(key, 1, true) then
            for _, word in ipairs(words) do
                for _, root in ipairs(roots) do
                    if root then
                        for _, object in ipairs(root:GetDescendants()) do
                            if Normalize(object.Name):find(word, 1, true) then
                                Add(object, 80, "Alias: " .. key)
                            end
                        end
                    end
                end
            end
        end
    end

    -- PASS 3: partial name
    for _, root in ipairs(roots) do
        if root then
            for _, object in ipairs(root:GetDescendants()) do
                if Normalize(object.Name):find(query, 1, true) then
                    Add(object, 60, "Correspondência parcial")
                end
            end
        end
    end

    table.sort(results, function(a, b)
        return a.Score > b.Score
    end)

    return results
end

--============================================================
-- THREAT INDEX
--============================================================

local function RegisterObject(object)
    if not object:IsA("BasePart") then
        return
    end

    if Nexus.Objects[object] then
        return
    end

    local threatType = IdentifyThreat(object.Name)

    if not threatType then
        return
    end

    Nexus.Objects[object] = {
        Type = threatType,
        Position = object.Position,
        PreviousPosition = object.Position,
        Velocity = Vector3.zero,
        LastUpdate = os.clock()
    }
end

local function RemoveObject(object)
    Nexus.Objects[object] = nil
end

local function BuildIndex()
    table.clear(Nexus.Objects)

    local descendants = Workspace:GetDescendants()

    for index, object in ipairs(descendants) do
        RegisterObject(object)

        if index % 500 == 0 then
            task.wait()
        end
    end
end

--============================================================
-- CHARACTER
--============================================================

local function GetRoot()
    local character = Player.Character

    if not character then
        return nil
    end

    return character:FindFirstChild("HumanoidRootPart")
end

--============================================================
-- MOTION ANALYZER
--============================================================

local function UpdateThreats()
    local root = GetRoot()

    if not root then
        Nexus.Threats = {}
        return Nexus.Threats
    end

    local now = os.clock()
    local found = {}

    for object, data in pairs(Nexus.Objects) do
        if object.Parent then
            local position = object.Position

            local deltaTime = math.max(
                now - data.LastUpdate,
                0.01
            )

            local delta = position - data.PreviousPosition

            data.Velocity = delta / deltaTime
            data.PreviousPosition = position
            data.Position = position
            data.LastUpdate = now

            local distance = (position - root.Position).Magnitude

            data.Distance = distance
            data.PredictedPosition =
                position + data.Velocity * CONFIG.PredictionTime

            if distance <= CONFIG.Radius then
                local direction = Vector3.zero

                if distance > 0.01 then
                    direction = (root.Position - position).Unit
                end

                local approaching =
                    data.Velocity:Dot(direction) > 1

                table.insert(found, {
                    Object = object,
                    Name = object.Name,
                    Type = data.Type,
                    Distance = distance,
                    Speed = data.Velocity.Magnitude,
                    Velocity = data.Velocity,
                    PredictedPosition = data.PredictedPosition,
                    Approaching = approaching
                })
            end
        else
            RemoveObject(object)
        end
    end

    table.sort(found, function(a, b)
        return a.Distance < b.Distance
    end)

    Nexus.Threats = found

    return found
end

--============================================================
-- SPY SENSOR
--============================================================

local function ScanVisibleSignals()
    local signals = {}
    local gui = Player:FindFirstChildOfClass("PlayerGui")

    if not gui then
        return signals
    end

    for _, object in ipairs(gui:GetDescendants()) do
        if object:IsA("TextLabel")
            or object:IsA("TextButton")
            or object:IsA("TextBox") then

            local text = Normalize(object.Text)

            for disaster, keywords in pairs(ThreatKeywords) do
                for _, keyword in ipairs(keywords) do
                    if text:find(Normalize(keyword), 1, true) then
                        signals[disaster] = true
                    end
                end
            end
        end
    end

    return signals
end

--============================================================
-- RISK ANALYZER
--============================================================

local function CalculateRisk(threats)
    local risk = "BAIXO"

    for _, threat in ipairs(threats) do
        if threat.Distance < 18 then
            return "ALTO"
        end

        if threat.Approaching and threat.Distance < 35 then
            return "ALTO"
        end

        if threat.Approaching and threat.Distance < 70 then
            risk = "MÉDIO"
        elseif threat.Distance < 45 and risk == "BAIXO" then
            risk = "MÉDIO"
        end
    end

    return risk
end

--============================================================
-- ADAPTIVE INTELLIGENCE
--============================================================

local function RecordMemory(threats, risk)
    if not Nexus.Adaptive then
        return
    end

    local now = os.clock()

    if now - Nexus.LastMemory < CONFIG.MemoryInterval then
        return
    end

    Nexus.LastMemory = now

    local sample = {
        Time = now,
        Risk = risk,
        ThreatCount = #threats,
        Types = {}
    }

    for _, threat in ipairs(threats) do
        local kind = threat.Type

        sample.Types[kind] =
            (sample.Types[kind] or 0) + 1

        if not Nexus.Patterns[kind] then
            Nexus.Patterns[kind] = {
                Observations = 0,
                High = 0,
                Medium = 0,
                Low = 0,
                Closest = math.huge,
                MaxSpeed = 0
            }
        end

        local pattern = Nexus.Patterns[kind]

        pattern.Observations = pattern.Observations + 1
        pattern.Closest = math.min(pattern.Closest, threat.Distance)
        pattern.MaxSpeed = math.max(pattern.MaxSpeed, threat.Speed)

        if risk == "ALTO" then
            pattern.High = pattern.High + 1
        elseif risk == "MÉDIO" then
            pattern.Medium = pattern.Medium + 1
        else
            pattern.Low = pattern.Low + 1
        end
    end

    table.insert(Nexus.Memory, 1, sample)

    while #Nexus.Memory > CONFIG.MaxMemory do
        table.remove(Nexus.Memory)
    end
end

--============================================================
-- ESCAPE ADVISOR
--============================================================

local function GetEscapeAdvice()
    local root = GetRoot()

    if not root then
        return "Personagem não encontrado."
    end

    local threats = Nexus.Threats

    if #threats == 0 then
        return "Nenhuma ameaça reconhecida no radar."
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {Player.Character}

    local directions = {
        Vector3.new(1, 0, 0),
        Vector3.new(-1, 0, 0),
        Vector3.new(0, 0, 1),
        Vector3.new(0, 0, -1),
        Vector3.new(1, 0, 1).Unit,
        Vector3.new(-1, 0, 1).Unit,
        Vector3.new(1, 0, -1).Unit,
        Vector3.new(-1, 0, -1).Unit
    }

    local bestDirection = nil
    local bestScore = -math.huge

    for _, direction in ipairs(directions) do
        local candidate = root.Position + direction * 24

        local hit = Workspace:Raycast(
            candidate + Vector3.new(0, 20, 0),
            Vector3.new(0, -80, 0),
            params
        )

        if hit then
            local minimumDistance = math.huge

            for _, threat in ipairs(threats) do
                local distance = (
                    hit.Position - threat.PredictedPosition
                ).Magnitude

                minimumDistance = math.min(
                    minimumDistance,
                    distance
                )
            end

            if minimumDistance > bestScore then
                bestScore = minimumDistance
                bestDirection = direction
            end
        end
    end

    if not bestDirection then
        return "Nenhuma direção com chão foi encontrada. Verifique o ambiente."
    end

    return string.format(
        "DIREÇÃO CANDIDATA\nX: %.1f\nZ: %.1f\nDistância: 24 studs\n\n" ..
        "Esta direção não garante segurança. Confira os obstáculos.",
        bestDirection.X,
        bestDirection.Z
    )
end

--============================================================
-- MISSION CONTROL
--============================================================

local function GetRecommendation(threats, risk)
    if risk == "ALTO" then
        local nearest = threats[1]

        if nearest then
            return "PERIGO PRÓXIMO: " ..
                nearest.Name ..
                ". Afaste-se e procure cobertura."
        end
    end

    if risk == "MÉDIO" then
        return "ATENÇÃO: acompanhe os movimentos e mantenha uma rota de fuga."
    end

    if #threats == 0 then
        return "Nenhuma ameaça reconhecida no raio monitorado."
    end

    return "Continue observando o ambiente."
end

local function UpdateMission(threats, risk)
    if os.clock() - Nexus.LastSignalScan >= CONFIG.SignalInterval then
        Nexus.Signals = ScanVisibleSignals()
        Nexus.LastSignalScan = os.clock()
    end

    local signalCount = 0

    for _ in pairs(Nexus.Signals) do
        signalCount = signalCount + 1
    end

    if #threats > 0 and signalCount > 0 then
        Nexus.Confidence = "ALTA"
    elseif #threats > 0 or signalCount > 0 then
        Nexus.Confidence = "MÉDIA"
    else
        Nexus.Confidence = "BAIXA"
    end

    local state

    if risk == "ALTO" then
        state = "PERIGO"
    elseif risk == "MÉDIO" then
        state = "ATENÇÃO"
    elseif #threats > 0 or signalCount > 0 then
        state = "MONITORANDO"
    else
        state = "SEM AMEAÇA RECONHECIDA"
    end

    if risk ~= Nexus.LastRisk then
        AddEvent(
            "RISCO",
            tostring(Nexus.LastRisk) .. " -> " .. risk
        )
        Nexus.LastRisk = risk
    end

    if state ~= Nexus.LastState then
        AddEvent(
            "MISSÃO",
            tostring(Nexus.LastState) .. " -> " .. state
        )
        Nexus.LastState = state
    end

    Nexus.Recommendation = GetRecommendation(threats, risk)

    RecordMemory(threats, risk)
end

--============================================================
-- REPORTS
--============================================================

local function MissionReport()
    local lines = {
        "NEXUS AI v2.0 | MISSION CONTROL",
        "",
        "Estado: " .. Nexus.LastState,
        "Risco: " .. Nexus.LastRisk,
        "Confiança: " .. Nexus.Confidence,
        "Ameaças próximas: " .. #Nexus.Threats,
        "Memória: " .. #Nexus.Memory .. " amostras",
        "",
        "RECOMENDAÇÃO:",
        Nexus.Recommendation,
        "",
        "SINAIS VISÍVEIS:"
    }

    local found = false

    for signal in pairs(Nexus.Signals) do
        found = true
        table.insert(lines, "- " .. signal)
    end

    if not found then
        table.insert(lines, "- Nenhum sinal reconhecido.")
    end

    return table.concat(lines, "\n")
end

local function ThreatReport()
    local lines = {
        "NEXUS THREAT RADAR",
        "",
        "Risco: " .. Nexus.LastRisk,
        "Ameaças: " .. #Nexus.Threats,
        ""
    }

    for index = 1, math.min(#Nexus.Threats, 10) do
        local threat = Nexus.Threats[index]

        table.insert(lines,
            index .. ". " .. threat.Name ..
            "\nTipo: " .. threat.Type ..
            "\nDistância: " .. math.floor(threat.Distance) ..
            "\nVelocidade: " .. math.floor(threat.Speed) ..
            "\nAproximando: " ..
            (threat.Approaching and "SIM" or "NÃO")
        )
    end

    if #Nexus.Threats == 0 then
        table.insert(lines, "Nenhuma ameaça reconhecida.")
    end

    return table.concat(lines, "\n\n")
end

local function HistoryReport()
    local lines = {"NEXUS EVENT HISTORY", ""}

    if #Nexus.Events == 0 then
        table.insert(lines, "Nenhum evento registrado.")
    end

    for index = 1, math.min(#Nexus.Events, 20) do
        local event = Nexus.Events[index]

        table.insert(lines,
            "[" .. event.Category .. "] " .. event.Message
        )
    end

    return table.concat(lines, "\n")
end

local function MemoryReport()
    local lines = {
        "NEXUS ADAPTIVE INTELLIGENCE",
        "",
        "Amostras: " .. #Nexus.Memory,
        ""
    }

    for kind, pattern in pairs(Nexus.Patterns) do
        table.insert(lines,
            kind ..
            "\nObservações: " .. pattern.Observations ..
            "\nRisco alto observado: " .. pattern.High ..
            "\nMenor distância: " .. math.floor(pattern.Closest) ..
            "\nVelocidade máxima: " .. math.floor(pattern.MaxSpeed)
        )
    end

    if next(Nexus.Patterns) == nil then
        table.insert(lines, "Ainda não existem padrões registrados.")
    end

    table.insert(lines, "")
    table.insert(lines, "Estatísticas da sessão, não aprendizado causal.")

    return table.concat(lines, "\n\n")
end

local function Diagnostics()
    local checks = {
        {"Personagem", GetRoot() ~= nil},
        {"NEXUS CORE", Nexus.Running},
        {"SPY SENSOR", Nexus.Spy},
        {"THREAT RADAR", Nexus.Radar},
        {"ADAPTIVE MEMORY", Nexus.Adaptive},
        {"MISSION CONTROL", true},
        {"Threat Index", next(Nexus.Objects) ~= nil}
    }

    local lines = {"NEXUS SYSTEM DIAGNOSTICS", ""}
    local passed = 0

    for _, item in ipairs(checks) do
        if item[2] then
            passed = passed + 1
        end

        table.insert(lines,
            item[1] .. ": " .. (item[2] and "ONLINE" or "INATIVO")
        )
    end

    table.insert(lines, "")
    table.insert(lines,
        "Componentes ativos: " .. passed .. "/" .. #checks
    )

    return table.concat(lines, "\n")
end

--============================================================
-- COMMAND ENGINE
--============================================================

local function ProcessCommand(raw)
    local command = Normalize(raw)

    if command == "" then
        return "Digite um comando."
    end

    AddEvent("COMANDO", raw)

    if command == "ajuda" or command == "help" then
        return [[
NEXUS AI v2.0 COMMANDS

status - Relatório geral
missao - Mission Control
diagnostico - Diagnóstico
spy - Ativar Spy
parar spy - Desativar Spy
radar - Ativar Radar
parar radar - Desativar Radar
perigos - Ameaças próximas
prever - Análise de movimento
rota - Direção candidata de fuga
risco - Nível de risco
eventos - Histórico
aprendizado - Memória adaptativa
ativar aprendizado - Ativar memória
pausar aprendizado - Pausar memória
limpar memoria - Limpar memória
limpar historico - Limpar eventos
scan [nome] - Procurar objeto
]]

    elseif command == "status"
        or command == "missao"
        or command == "mission"
        or command == "situacao"
        or command == "desastre" then

        return MissionReport()

    elseif command == "diagnostico"
        or command == "diagnostics" then

        return Diagnostics()

    elseif command == "spy"
        or command == "vigiar"
        or command == "monitor" then

        Nexus.Spy = true
        return "SPY SENSOR ativado."

    elseif command == "parar spy" then

        Nexus.Spy = false
        Nexus.Signals = {}
        return "SPY SENSOR desativado."

    elseif command == "radar"
        or command == "ativar radar" then

        Nexus.Radar = true
        return "THREAT RADAR ativado."

    elseif command == "parar radar" then

        Nexus.Radar = false
        return "THREAT RADAR desativado."

    elseif command == "perigos"
        or command == "prever"
        or command == "predicao"
        or command == "previsao" then

        return ThreatReport()

    elseif command == "risco"
        or command == "nivel de perigo" then

        return "NEXUS RISK: " .. Nexus.LastRisk

    elseif command == "rota"
        or command == "rota de fuga"
        or command == "onde me esconder" then

        return GetEscapeAdvice()

    elseif command == "eventos"
        or command == "historico de eventos" then

        return HistoryReport()

    elseif command == "limpar historico" then

        table.clear(Nexus.Events)
        AddEvent("SISTEMA", "Histórico reiniciado.")
        return "Histórico reiniciado."

    elseif command == "aprendizado"
        or command == "memoria" then

        return MemoryReport()

    elseif command == "ativar aprendizado" then

        Nexus.Adaptive = true
        return "Adaptive Intelligence ativada."

    elseif command == "pausar aprendizado" then

        Nexus.Adaptive = false
        return "Adaptive Intelligence pausada."

    elseif command == "limpar memoria" then

        table.clear(Nexus.Memory)
        table.clear(Nexus.Patterns)
        return "Memória estatística reiniciada."

    elseif command:sub(1, 4) == "scan" then

        local query = command:gsub("^scan%s*", "")

        if query == "" then
            return "Uso: scan nome_do_objeto"
        end

        local results = TripleScan(query)
        local lines = {"NEXUS TRIPLE SCAN", ""}

        for index = 1, math.min(#results, CONFIG.MaxSearchResults) do
            local result = results[index]

            table.insert(lines,
                index .. ". " .. result.Name ..
                "\nCorrespondência: " .. result.Reason ..
                "\nLocal: " .. result.Location
            )
        end

        if #results == 0 then
            table.insert(lines, "Nenhum objeto encontrado.")
        end

        return table.concat(lines, "\n\n")
    end

    -- Natural language fallback
    if command:find("o que eu faco", 1, true)
        or command:find("como sobreviver", 1, true)
        or command:find("e agora", 1, true)
        or command:find("qual o perigo", 1, true) then

        return MissionReport()
    end

    if command:find("abrigo", 1, true)
        or command:find("esconder", 1, true) then

        return GetEscapeAdvice()
    end

    if command:find("procurar", 1, true)
        or command:find("encontrar", 1, true) then

        local query = command:gsub("procurar", "")
        query = query:gsub("encontrar", "")
        query = query:gsub("^%s+", "")

        if query ~= "" then
            local results = TripleScan(query)

            if #results > 0 then
                return "Encontrei: " .. results[1].Name ..
                    "\nLocal: " .. results[1].Location
            end
        end
    end

    return "Não reconheci esse comando. Digite 'ajuda'."
end

--============================================================
-- MAIN MONITOR
--============================================================

local function MonitorStep()
    local threats = {}

    if Nexus.Radar then
        threats = UpdateThreats()
    else
        Nexus.Threats = {}
    end

    local risk = CalculateRisk(threats)

    if Nexus.Spy then
        UpdateMission(threats, risk)
    else
        Nexus.LastRisk = risk
        Nexus.Recommendation = GetRecommendation(threats, risk)
        RecordMemory(threats, risk)
    end

    if Nexus.Radar and risk == "ALTO" then
        local nearest = threats[1]
        local alertKey = nearest and
            nearest.Type .. ":" .. nearest.Name or "HIGH"

        if alertKey ~= Nexus.LastAlert then
            Nexus.LastAlert = alertKey

            SetOutput(
                "!! NEXUS ALERT !!\n\n" ..
                "Risco alto detectado.\n" ..
                "Objeto: " .. (nearest and nearest.Name or "Desconhecido") ..
                "\n\n" .. Nexus.Recommendation
            )
        end
    else
        Nexus.LastAlert = ""
    end

    SetStatus(
        "NEXUS ONLINE | RISCO: " .. Nexus.LastRisk,
        risk == "ALTO"
            and Color3.fromRGB(255, 100, 100)
            or risk == "MÉDIO"
                and Color3.fromRGB(255, 200, 90)
                or Color3.fromRGB(100, 220, 150)
    )
end

--============================================================
-- START / STOP
--============================================================

function Nexus.Start()
    if Nexus.Running then
        return "NEXUS AI já está ativo."
    end

    Nexus.Running = true
    Nexus.StartedAt = os.clock()

    SetStatus("INDEXANDO OBJETOS...", Color3.fromRGB(255, 200, 90))
    SetOutput("NEXUS AI v2.0\nConstruindo índice de ameaças...")

    task.spawn(function()
        local ok, err = pcall(BuildIndex)

        if not ok then
            warn("[NEXUS AI] Index error: " .. tostring(err))
        end

        if not Nexus.Running then
            return
        end

        table.insert(
            Nexus.Connections,
            Workspace.DescendantAdded:Connect(function(object)
                if Nexus.Running then
                    RegisterObject(object)
                end
            end)
        )

        table.insert(
            Nexus.Connections,
            Workspace.DescendantRemoving:Connect(function(object)
                RemoveObject(object)
            end)
        )

        AddEvent("SISTEMA", "NEXUS AI v2.0 iniciado.")

        SetOutput(
            "NEXUS AI v2.0 ONLINE\n\n" ..
            "SPY SENSOR: ATIVO\n" ..
            "THREAT RADAR: ATIVO\n" ..
            "PREDICTIVE: ATIVO\n" ..
            "ADAPTIVE MEMORY: ATIVA\n" ..
            "MISSION CONTROL: ATIVO\n\n" ..
            "Digite 'ajuda' para ver os comandos."
        )

        task.spawn(function()
            while Nexus.Running do
                local success, monitorError = pcall(MonitorStep)

                if not success then
                    warn("[NEXUS AI] Monitor: " .. tostring(monitorError))
                end

                task.wait(CONFIG.UpdateInterval)
            end
        end)
    end)

    return "NEXUS AI v2.0 iniciando."
end

function Nexus.Stop()
    Nexus.Running = false
    Nexus.Spy = false
    Nexus.Radar = false

    for _, connection in ipairs(Nexus.Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    table.clear(Nexus.Connections)
    table.clear(Nexus.Objects)
    table.clear(Nexus.Threats)

    AddEvent("SISTEMA", "NEXUS AI encerrado.")

    SetStatus("NEXUS OFFLINE", Color3.fromRGB(255, 100, 100))
    SetOutput("NEXUS AI encerrado.\nA interface continua aberta.")

    return "NEXUS AI encerrado."
end

--============================================================
-- GUI COMMAND CONNECTIONS
--============================================================

local function SubmitCommand()
    local command = Input.Text

    if command == "" then
        return
    end

    Input.Text = ""

    local ok, response = pcall(ProcessCommand, command)

    if ok then
        SetOutput(response)
    else
        SetOutput("Erro ao executar comando:\n" .. tostring(response))
    end
end

Send.Activated:Connect(SubmitCommand)

Input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        SubmitCommand()
    end
end)

Close.Activated:Connect(function()
    Nexus.Stop()
    ScreenGui:Destroy()
end)

--============================================================
-- CHARACTER RESPAWN SUPPORT
--============================================================

table.insert(
    Nexus.Connections,
    Player.CharacterAdded:Connect(function()
        task.wait(0.5)
        AddEvent("PERSONAGEM", "Personagem reapareceu.")
    end)
)

--============================================================
-- INITIALIZATION
--============================================================

SetOutput(
    "NEXUS AI v2.0 | ALL-IN-ONE\n\n" ..
    "Preparando sistemas...\n" ..
    "A inicialização automática começará agora."
)

Nexus.Start()

print("[NEXUS AI] v2.0 ALL-IN-ONE carregado.")
