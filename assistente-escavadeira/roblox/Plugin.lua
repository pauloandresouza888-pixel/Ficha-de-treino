--[[
	Assistente Escavadeira - PLUGIN do Roblox Studio
	Conecta no servidor local (iniciar.bat) e executa os comandos do painel web.

	INSTALACAO:
	1. No Roblox Studio: Plugins > Manage Plugins > pasta do plugin (ou arraste este arquivo)
	2. Ou: copie este arquivo para: Documents\Roblox\Plugins\AssistenteEscavadeira.lua
	3. Reinicie o Studio, clique no botao "Assistente" na barra de plugins.
]]

local HttpService = game:GetService("HttpService")
local toolbar = plugin:CreateToolbar("Assistente Escavadeira")
local btn = toolbar:CreateButton("Assistente", "Conectar no assistente local", "rbxassetid://0")
btn.ClickableWhenViewportHidden = true

local SERVER = "http://localhost:5000"
local conectado = false

local okRequire, Builder = pcall(function()
	return require(script.Parent:WaitForChild("EscavadeiraBuilder", 15))
end)
if not okRequire or not Builder then
	warn("[Assistente] Nao achei o EscavadeiraBuilder.lua! " ..
		"Copie os 2 arquivos .lua da pasta roblox/ para Documentos\\Roblox\\Plugins\\")
	Builder = nil
end

local function ack(msg)
	pcall(function()
		HttpService:PostAsync(SERVER .. "/api/roblox/ack", HttpService:JSONEncode({msg = msg}))
	end)
end

local function executar(cmd)
	if not Builder then
		warn("[Assistente] Builder nao carregado - veja o Output do Studio.")
		return
	end
	local acao = cmd.acao
	if acao == "criar_terreno" then
		Builder.CriarTerreno()
		ack("Terreno realista criado!")
	elseif acao == "criar_escavadeira" then
		Builder.CriarEscavadeira(cmd.cor or "amarelo")
		ack("Escavadeira criada (" .. tostring(cmd.cor) .. ")!")
	elseif acao == "criar_caminhao" then
		Builder.CriarCaminhao()
		ack("Caminhao cacamba criado!")
	elseif acao == "criar_cenario" then
		Builder.CriarCenario()
		ack("Cenario criado (arvores, pedras, cones)!")
	elseif acao == "ativar_sistema_escavacao" then
		Builder.AtivarSistemaEscavacao()
		ack("Sistema de escavacao ativado!")
	end
end

local function loop()
	while conectado do
		local ok, res = pcall(function()
			return HttpService:GetAsync(SERVER .. "/api/roblox/poll")
		end)
		if ok and res then
			local data = HttpService:JSONDecode(res)
			for _, cmd in ipairs(data.comandos or {}) do
				local ok2, err = pcall(executar, cmd)
				if not ok2 then
					warn("[Assistente] Erro: " .. tostring(err))
					ack("Erro: " .. tostring(err))
				end
			end
		end
		task.wait(1)
	end
end

btn.Click:Connect(function()
	conectado = not conectado
	if conectado then
		btn:SetActive(true)
		print("[Assistente] Conectado! Aguardando comandos do painel web...")
		ack("Plugin conectado ao assistente!")
		task.spawn(loop)
	else
		btn:SetActive(false)
		print("[Assistente] Desconectado.")
	end
end)

print("[Assistente Escavadeira] Plugin carregado. Clique no botao Assistente para conectar.")
