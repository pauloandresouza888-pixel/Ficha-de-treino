--[[
	EscavadeiraBuilder - Cria o jogo de escavadeira dentro do Roblox Studio.
	Usado pelo Plugin.lua. Executa direto no Edit mode do Studio.
]]

local Builder = {}

-- ============ HELPERS ============
local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		if k ~= "Parent" then p[k] = v end
	end
	p.Parent = props.Parent or workspace()
	return p
end

local function modelo(nome, parent)
	local m = Instance.new("Model")
	m.Name = nome
	m.Parent = parent
	return m
end

local function bloquear(m)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true end
	end
end

local CORES = {
	amarelo = Color3.fromRGB(245, 179, 1),
	azul    = Color3.fromRGB(47, 111, 237),
	vermelho= Color3.fromRGB(200, 50, 50),
	verde   = Color3.fromRGB(40, 160, 80),
	laranja = Color3.fromRGB(240, 120, 30),
}

local function achar(workspace_, nome)
	return workspace_:FindFirstChild(nome)
end

-- ============ TERRENO REALISTA ============
function Builder.CriarTerreno()
	local function build()
		-- limpa terreno anterior (o workspace sempre tem 1 Terrain)
		local s = workspace().Terrain
		s:Clear()

		-- materiais: terra (Ground) e grama (Grass)
		local material = Enum.Material.Ground
		local terra = Color3.fromRGB(139, 105, 60)
		local grama = Color3.fromRGB(90, 130, 60)

		-- limpa objetos de versoes anteriores
		for _, n in ipairs({"PlataformaSpawn", "AreaEscavacao", "SpawnInicio"}) do
			local o = workspace():FindFirstChild(n)
			if o then o:Destroy() end
		end

		-- ilha de terra (chao solido)
		local cf = CFrame.new(0, -8, 0)
		local size = Vector3.new(256, 40, 256)
		s:FillBlock(cf, size, material, terra)

		-- morros nas bordas (com capa de grama no topo)
		for i = 1, 6 do
			local ang = i / 6 * math.pi * 2
			local x = math.cos(ang) * 95
			local z = math.sin(ang) * 95
			s:FillBlock(CFrame.new(x, 4, z), Vector3.new(50, 24, 50), material, terra)
			s:FillBlock(CFrame.new(x, 16.5, z), Vector3.new(46, 1, 46), Enum.Material.Grass, grama)
		end

		-- caminho de terra no centro
		s:FillBlock(CFrame.new(0, 12.5, 0), Vector3.new(80, 1, 60), Enum.Material.Ground)

		-- algumas pedras realistas
		for i = 1, 10 do
			local x = math.random(-90, 90)
			local z = math.random(-90, 90)
			if math.abs(x) > 45 or math.abs(z) > 35 then
				s:FillBlock(CFrame.new(x, 13, z), Vector3.new(math.random(4, 9), math.random(3, 6), math.random(4, 9)), Enum.Material.Slate)
			end
		end

		-- plataforma de inicio (spawn)
		local spawn = part({
			Name = "PlataformaSpawn",
			Size = Vector3.new(20, 1, 20),
			Position = Vector3.new(0, 13.5, -60),
			Color = Color3.fromRGB(120, 120, 120),
			Material = Enum.Material.Concrete,
		})
		local spawnLoc = Instance.new("SpawnLocation")
		spawnLoc.Name = "SpawnInicio"
		spawnLoc.Size = Vector3.new(8, 1, 8)
		spawnLoc.Position = Vector3.new(0, 14.6, -60)
		spawnLoc.Anchored = true
		spawnLoc.Material = Enum.Material.Neon
		spawnLoc.Color = Color3.fromRGB(245, 179, 1)
		spawnLoc.Transparency = 0.6
		spawnLoc.Parent = workspace()

		-- area de escavacao marcada
		local marca = part({
			Name = "AreaEscavacao",
			Size = Vector3.new(70, 0.4, 50),
			Position = Vector3.new(0, 13.2, 5),
			Color = Color3.fromRGB(180, 140, 80),
			Material = Enum.Material.Ground,
			Transparency = 0.35,
			CanCollide = false,
		})
	end
	build()
end

-- ============ ESCAVADEIRA ============
function Builder.CriarEscavadeira(corNome)
	local cor = CORES[corNome] or CORES.amarelo
	local old = achar(workspace(), "Escavadeira")
	if old then old:Destroy() end

	local m = modelo("Escavadeira", workspace())
	local base = Vector3.new(-30, 16, -50)

	-- chassi
	part({Name="Chassi", Size=Vector3.new(8, 2.4, 5), Position=base+Vector3.new(0,2.4,0), Color=cor, Material=Enum.Material.Metal, Parent=m})
	-- cabine
	part({Name="Cabine", Size=Vector3.new(3.4, 3, 4), Position=base+Vector3.new(-2, 5.3, 0), Color=cor, Material=Enum.Material.Metal, Parent=m})
	part({Name="Vidro", Size=Vector3.new(3.2, 1.8, 3.6), Position=base+Vector3.new(-2, 5.8, 0), Color=Color3.fromRGB(150, 200, 255), Material=Enum.Material.Glass, Transparency=0.4, CanCollide=false, Parent=m})
	-- esteiras (loop de partes)
	for i = -3, 3 do
		part({Name="Esteira", Size=Vector3.new(1.2, 2.2, 1.1), Position=base+Vector3.new(i*1.1, 1.1, 2.9), Color=Color3.fromRGB(40,40,40), Material=Enum.Material.Rubber, Parent=m})
		part({Name="Esteira", Size=Vector3.new(1.2, 2.2, 1.1), Position=base+Vector3.new(i*1.1, 1.1, -2.9), Color=Color3.fromRGB(40,40,40), Material=Enum.Material.Rubber, Parent=m})
	end
	-- roda dentada
	for i = -2, 2 do
		part({Name="Roda", Size=Vector3.new(1.8, 1.8, 0.4), Position=base+Vector3.new(i*1.5, 1.1, 3.5), Shape=Enum.PartType.Cylinder, Color=Color3.fromRGB(60,60,60), Material=Enum.Material.Metal, Parent=m})
		part({Name="Roda", Size=Vector3.new(1.8, 1.8, 0.4), Position=base+Vector3.new(i*1.5, 1.1, -3.5), Shape=Enum.PartType.Cylinder, Color=Color3.fromRGB(60,60,60), Material=Enum.Material.Metal, Parent=m})
	end

	-- BRACO (pivot para animar depois)
	local braco = Instance.new("Model")
	braco.Name = "Braco"
	braco.Parent = m
	local piv = part({Name="Pivot", Size=Vector3.new(0.6,0.6,0.6), Position=base+Vector3.new(3, 5.5, 0), Transparency=1, CanCollide=false, Parent=braco})
	part({Name="Braço1", Size=Vector3.new(7, 1, 1.4), Position=base+Vector3.new(6.5, 6.5, 0), Color=cor, Material=Enum.Material.Metal, Parent=braco})
	part({Name="Braço2", Size=Vector3.new(5.5, 0.9, 1.2), Position=base+Vector3.new(11.5, 4.6, 0), Color=cor, Material=Enum.Material.Metal, Parent=braco})
	-- concha
	local concha = part({Name="Concha", Size=Vector3.new(3, 1.6, 2.6), Position=base+Vector3.new(14.5, 3.4, 0), Color=Color3.fromRGB(70,70,70), Material=Enum.Material.Metal, Parent=braco})
	part({Name="ConchaBico", Size=Vector3.new(3, 0.6, 2.6), Position=base+Vector3.new(15.8, 2.6, 0), Color=Color3.fromRGB(70,70,70), Material=Enum.Material.Metal, Parent=braco})

	-- dente da concha
	for i = -1, 1 do
		part({Name="Dente", Size=Vector3.new(0.4, 0.7, 0.5), Position=base+Vector3.new(17, 2.2, i*0.9), Color=Color3.fromRGB(200,200,200), Material=Enum.Material.Metal, Parent=braco})
	end

	bloquear(m)

	-- gui de dinheiro
	local guiOld = game:GetService("Players").PlayerGui:FindFirstChild("EscavadeiraGui")
	if guiOld then guiOld:Destroy() end
end

-- ============ CAMINHAO CACAMBA ============
function Builder.CriarCaminhao()
	local old = achar(workspace(), "Caminhao")
	if old then old:Destroy() end
	local m = modelo("Caminhao", workspace())
	local base = Vector3.new(35, 16, -50)
	local cor = Color3.fromRGB(40, 120, 60)

	part({Name="Chassi", Size=Vector3.new(12, 2, 5), Position=base+Vector3.new(0,2,0), Color=cor, Material=Enum.Material.Metal, Parent=m})
	part({Name="Cabine", Size=Vector3.new(3.6, 3.2, 4.6), Position=base+Vector3.new(-5, 4.6, 0), Color=cor, Material=Enum.Material.Metal, Parent=m})
	part({Name="Vidro", Size=Vector3.new(3.4, 1.6, 4.2), Position=base+Vector3.new(-5, 5.2, 0), Color=Color3.fromRGB(150,200,255), Material=Enum.Material.Glass, Transparency=0.4, CanCollide=false, Parent=m})
	-- cacamba (aberta em cima)
	part({Name="CacambaFundo", Size=Vector3.new(8, 0.5, 5), Position=base+Vector3.new(2.5, 3.2, 0), Color=Color3.fromRGB(90,90,90), Material=Enum.Material.Metal, Parent=m})
	part({Name="CacambaLado1", Size=Vector3.new(8, 2.4, 0.4), Position=base+Vector3.new(2.5, 4.6, 2.3), Color=Color3.fromRGB(90,90,90), Material=Enum.Material.Metal, Parent=m})
	part({Name="CacambaLado2", Size=Vector3.new(8, 2.4, 0.4), Position=base+Vector3.new(2.5, 4.6, -2.3), Color=Color3.fromRGB(90,90,90), Material=Enum.Material.Metal, Parent=m})
	part({Name="CacambaFrente", Size=Vector3.new(0.4, 2.4, 5), Position=base+Vector3.new(6.3, 4.6, 0), Color=Color3.fromRGB(90,90,90), Material=Enum.Material.Metal, Parent=m})
	part({Name="CacambaTras", Size=Vector3.new(0.4, 2.4, 5), Position=base+Vector3.new(-1.3, 4.6, 0), Color=Color3.fromRGB(90,90,90), Material=Enum.Material.Metal, Parent=m})

	-- rodas
	for i = -4, 4, 2.6 do
		part({Name="Roda", Size=Vector3.new(2.2, 2.2, 0.6), Shape=Enum.PartType.Cylinder, Position=base+Vector3.new(i, 1.1, 2.7), Color=Color3.fromRGB(30,30,30), Material=Enum.Material.Rubber, Parent=m})
		part({Name="Roda", Size=Vector3.new(2.2, 2.2, 0.6), Shape=Enum.PartType.Cylinder, Position=base+Vector3.new(i, 1.1, -2.7), Color=Color3.fromRGB(30,30,30), Material=Enum.Material.Rubber, Parent=m})
	end
	bloquear(m)
end

-- ============ CENARIO (arvores, cones, pedras) ============
function Builder.CriarCenario()
	local old = achar(workspace(), "CenarioObjetos")
	if old then old:Destroy() end
	local m = modelo("CenarioObjetos", workspace())

	for i = 1, 8 do
		local x = math.random(-110, 110)
		local z = math.random(-110, 110)
		if math.abs(x) > 50 or math.abs(z) > 45 then
			part({Name="Tronco", Size=Vector3.new(1.6, 7, 1.6), Position=Vector3.new(x, 17, z), Color=Color3.fromRGB(110, 75, 40), Material=Enum.Material.Wood, Parent=m})
			part({Name="Folha", Size=Vector3.new(7, 6, 7), Position=Vector3.new(x, 23, z), Shape=Enum.PartType.Ball, Color=Color3.fromRGB(50, 120, 50), Material=Enum.Material.Grass, Parent=m})
		end
	end
	-- cones de seguranca na area
	for i = -3, 3 do
		local cone = part({Name="Cone", Size=Vector3.new(1.4, 2, 1.4), Shape=Enum.PartType.Cylinder, Position=Vector3.new(i*8, 14, -32), Color=Color3.fromRGB(240, 90, 20), Material=Enum.Material.SmoothPlastic, Parent=m})
		cone.Orientation = Vector3.new(0, 0, 90)
	end
	bloquear(m)
end

-- ============ SISTEMA DE ESCAVACAO (scripts do jogo) ============
function Builder.AtivarSistemaEscavacao()
	-- limpa scripts antigos
	if game:GetService("ServerScriptService"):FindFirstChild("EscavacaoServer") then
		game:GetService("ServerScriptService").EscavacaoServer:Destroy()
	end
	if game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts") and
	   game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("EscavacaoClient") then
		game:GetService("StarterPlayer").StarterPlayerScripts.EscavacaoClient:Destroy()
	end

	-- SERVER: controla dinheiro e terra escavada
	local srv = Instance.new("Script")
	srv.Name = "EscavacaoServer"
	srv.Source = [==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local dinheiro = {}
local ultimoDig = 0
local ultimoDep = 0

Players.PlayerAdded:Connect(function(p)
	dinheiro[p] = 0
	local playerGui = p:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "EscavadeiraGui"
	gui.Parent = playerGui

	local fundo = Instance.new("Frame")
	fundo.Name = "Fundo"
	fundo.Size = UDim2.new(0, 230, 0, 56)
	fundo.Position = UDim2.new(0, 12, 0, 12)
	fundo.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	fundo.BackgroundTransparency = 0.25
	fundo.Parent = gui

	local titulo = Instance.new("TextLabel")
	titulo.Size = UDim2.new(1, -16, 0, 20)
	titulo.Position = UDim2.new(0, 8, 0, 5)
	titulo.BackgroundTransparency = 1
	titulo.Text = "DINHEIRO DA ESCAVADEIRA"
	titulo.TextColor3 = Color3.fromRGB(245, 179, 1)
	titulo.TextScaled = true
	titulo.Font = Enum.Font.GothamBold
	titulo.Parent = fundo

	local valor = Instance.new("TextLabel")
	valor.Name = "Valor"
	valor.Size = UDim2.new(1, -16, 0, 24)
	valor.Position = UDim2.new(0, 8, 0, 27)
	valor.BackgroundTransparency = 1
	valor.Text = "$0"
	valor.TextColor3 = Color3.fromRGB(100, 255, 160)
	valor.TextScaled = true
	valor.Font = Enum.Font.GothamBold
	valor.Parent = fundo
end)

Players.PlayerRemoving:Connect(function(p)
	dinheiro[p] = nil
end)

local function darDinheiro(p, q)
	if not dinheiro[p] then return end
	dinheiro[p] = dinheiro[p] + q
	local pg = p:FindFirstChild("PlayerGui")
	if not pg then return end
	local gui = pg:FindFirstChild("EscavadeiraGui")
	if not gui then return end
	local fundo = gui:FindFirstChild("Fundo")
	if not fundo then return end
	local v = fundo:FindFirstChild("Valor")
	if v then v.Text = "$" .. tostring(dinheiro[p]) end
end

RunService.Heartbeat:Connect(function()
	local esc = workspace:FindFirstChild("Escavadeira")
	if not esc then return end
	local braco = esc:FindFirstChild("Braco")
	local concha = braco and braco:FindFirstChild("Concha")
	if not concha then return end

	local agora = os.clock()

	-- escavar: concha rente ao chao ganha dinheiro
	if concha.Position.Y <= 16.8 and agora - ultimoDig > 0.5 then
		ultimoDig = agora
		for _, p in ipairs(Players:GetPlayers()) do
			darDinheiro(p, 3)
		end
	end

	-- despejar na cacamba do caminhao ganha bonus
	local cam = workspace:FindFirstChild("Caminhao")
	if cam and agora - ultimoDep > 0.6 then
		local alvo = cam:GetPivot().Position
		local cac = cam:FindFirstChild("CacambaFundo")
		if cac then alvo = cac.Position end
		if (concha.Position - alvo).Magnitude < 14 then
			ultimoDep = agora
			for _, p in ipairs(Players:GetPlayers()) do
				darDinheiro(p, 15)
			end
		end
	end
end)
]==]
	srv.Parent = game:GetService("ServerScriptService")

	-- CLIENT: controla a escavadeira (WASD + Q/E + R/F)
	local cli = Instance.new("LocalScript")
	cli.Name = "EscavacaoClient"
	cli.Source = [==[
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local teclas = {}
local espacoAntes = false

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	teclas[input.KeyCode] = true
end)
UIS.InputEnded:Connect(function(input)
	teclas[input.KeyCode] = nil
end)

local VELOC = 16      -- studs por segundo
local GIRO = 1.4      -- radianos por segundo
local bracoLev = 0    -- -0.5 (baixo) .. 1 (alto)
local conchaAberta = 0 -- 0 .. 1
local freio = false

local rel = nil    -- CFrame de cada parte em relacao ao chassi
local pos = nil    -- posicao atual da maquina
local heading = 0  -- direcao atual (radianos)

local function montar(esc)
	rel = {}
	local chassi = esc:FindFirstChild("Chassi")
	if not chassi then return false end
	for _, d in ipairs(esc:GetDescendants()) do
		if d:IsA("BasePart") then
			rel[d] = chassi.CFrame:ToObjectSpace(d.CFrame)
		end
	end
	pos = chassi.Position
	heading = 0
	return true
end

RunService.Heartbeat:Connect(function(dt)
	local esc = workspace:FindFirstChild("Escavadeira")
	if not esc or not esc:FindFirstChild("Chassi") then return end
	if not rel or rel[esc.Chassi] == nil then
		if not montar(esc) then return end
	end

	-- freio de mao (Espaco)
	local esp = teclas[Enum.KeyCode.Space]
	if esp and not espacoAntes then freio = not freio end
	espacoAntes = esp and true or false

	-- W/S = frente/tras, A/D = girar
	local dirZ, dirX = 0, 0
	if teclas[Enum.KeyCode.W] then dirZ = dirZ - 1 end
	if teclas[Enum.KeyCode.S] then dirZ = dirZ + 1 end
	if teclas[Enum.KeyCode.A] then dirX = dirX - 1 end
	if teclas[Enum.KeyCode.D] then dirX = dirX + 1 end

	if not freio then
		heading = heading + dirX * GIRO * dt
		local frente = Vector3.new(math.cos(heading), 0, -math.sin(heading))
		pos = pos + frente * (-dirZ) * VELOC * dt
	end

	-- aplica a pose nova em TODAS as partes da maquina
	local cf = CFrame.new(pos) * CFrame.Angles(0, heading, 0)
	for d, r in pairs(rel) do
		if d.Parent then
			d.CFrame = cf * r
		end
	end

	-- braco: Q/E levanta/abaixa, R/F abre/fecha a concha
	local braco = esc:FindFirstChild("Braco")
	if braco then
		if teclas[Enum.KeyCode.Q] then bracoLev = math.min(1, bracoLev + dt * 0.8) end
		if teclas[Enum.KeyCode.E] then bracoLev = math.max(-0.5, bracoLev - dt * 0.8) end
		if teclas[Enum.KeyCode.R] then conchaAberta = math.min(1, conchaAberta + dt * 2) end
		if teclas[Enum.KeyCode.F] then conchaAberta = math.max(0, conchaAberta - dt * 2) end

		local pivot = braco:FindFirstChild("Pivot")
		if pivot then
			local base = pivot.CFrame
			local rot = CFrame.Angles(0, 0, math.rad(-15 + bracoLev * 45))
			-- rotaciona o braco inteiro ao redor do pivot
			for _, d in ipairs(braco:GetDescendants()) do
				if d:IsA("BasePart") then
					d.CFrame = base * rot * base:ToObjectSpace(d.CFrame)
				end
			end
			-- concha abre (fica mais rasa)
			local concha = braco:FindFirstChild("Concha")
			if concha then
				concha.Size = Vector3.new(3, 1.6 - conchaAberta * 0.9, 2.6)
			end
		end
	end
end)
]==]
	cli.Parent = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
end

return Builder
