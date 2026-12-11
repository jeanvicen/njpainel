-- ============================================================
--  NJ GP v1.1  |  Painel de testes para os TEUS jogos
--  Feito para Roblox Studio / servidor privado dos teus jogos
--  Uso: testar, debugar e apresentar os teus jogos.
--  NAO e um cheat universal, NAO tem antiban, NAO e para
--  usar em jogo de outras pessoas.
--
--  FUNCOES PULADAS DE PROPOSITO (do KSX Panel v4.0.4):
--  JerkOff e FaceBang: conteudo sexualizado, nao entram aqui.
--  Fling / Bring em outros jogadores: empurra / puxa outros
--  jogadores sem consentimento, e griefing, nao entra aqui.
--  Qualquer antiban / undetectable: evasao de ban, nao entra.
-- ============================================================
--  COMO USAR NO ROBLOX STUDIO:
--  1. Abre o teu jogo no Roblox Studio
--  2. Em StarterPlayer > StarterPlayerScripts, insere um LocalScript
--  3. Apaga tudo dentro dele e cola este codigo inteiro
--  4. Aperta Play (F5) para testar
--
--  COMO USAR COM O DELTA (SO NOS TEUS JOGOS / SERVIDOR PRIVADO):
--  1. Entra no teu jogo, num servidor privado so teu
--  2. Abre o Delta, cola este codigo e aperta Execute
--  3. O painel abre na tela. RightShift abre/fecha o painel
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local mouse = LocalPlayer:GetMouse()

-- Espera o personagem existir
local function getCharacter()
	return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end
local function getHumanoid()
	local char = getCharacter()
	return char:WaitForChild("Humanoid")
end
local function getRoot()
	local char = getCharacter()
	return char:WaitForChild("HumanoidRootPart")
end

-- ============================================================
-- ESTADO
-- ============================================================
local state = {
	fly = false,
	noclip = false,
	invisible = false,
	esp = false,
	spin = false,
	walkSpeed = 16,
	jumpPower = 50,
	animSpeed = 1,
	flySpeed = 50,
	ctrlClickTP = false,
	selfie = false,
	spectate = false,
	gravity = 196.2,
	bodyScale = 1,
}

local flyConnection = nil
local noclipConnection = nil
local spinConnection = nil
local selfieConnection = nil
local espHighlights = {}
local flashbackPos = nil
local selectedTarget = nil
local savedCameraType = nil

-- ============================================================
-- GUI - NJ GP
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NJ_GP"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 560, 0, 420)
main.Position = UDim2.new(0.5, -280, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(120, 80, 255)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.4
mainStroke.Parent = main

-- Topo
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 48)
top.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
top.BorderSizePixel = 0
top.Parent = main

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = top

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 1, 0)
title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1
title.Text = "NJ GP  v1.1"
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 200, 0, 16)
subtitle.Position = UDim2.new(0, 16, 0, 30)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Painel de testes dos teus jogos"
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11
subtitle.TextColor3 = Color3.fromRGB(170, 170, 190)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = top

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -42, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
closeBtn.Text = "X"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Parent = top

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 32, 0, 32)
minimizeBtn.Position = UDim2.new(1, -82, 0, 8)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
minimizeBtn.Text = "-"
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 18
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Parent = top

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minimizeBtn

-- Menu lateral
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 140, 1, -48)
sidebar.Position = UDim2.new(0, 0, 0, 48)
sidebar.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -140, 1, -48)
content.Position = UDim2.new(0, 140, 0, 48)
content.BackgroundTransparency = 1
content.Parent = main

local tabs = {}
local tabButtons = {}

local function makeTabButton(name, y)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -16, 0, 36)
	btn.Position = UDim2.new(0, 8, 0, y)
	btn.BackgroundColor3 = Color3.fromRGB(30, 30, 44)
	btn.Text = name
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.TextColor3 = Color3.fromRGB(200, 200, 220)
	btn.Parent = sidebar
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = btn
	tabButtons[name] = btn
	return btn
end

local function makeTab(name)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundTransparency = 1
	frame.Visible = false
	frame.Parent = content
	tabs[name] = frame
	return frame
end

local function showTab(name)
	for tabName, frame in pairs(tabs) do
		frame.Visible = (tabName == name)
		if tabButtons[tabName] then
			if tabName == name then
				tabButtons[tabName].BackgroundColor3 = Color3.fromRGB(120, 80, 255)
				tabButtons[tabName].TextColor3 = Color3.fromRGB(255, 255, 255)
			else
				tabButtons[tabName].BackgroundColor3 = Color3.fromRGB(30, 30, 44)
				tabButtons[tabName].TextColor3 = Color3.fromRGB(200, 200, 220)
			end
		end
	end
end

local tabNames = {"Inicio", "Personagem", "Target", "Animations", "Emphasis", "More", "About"}
for i, name in ipairs(tabNames) do
	makeTabButton(name, 12 + (i - 1) * 44)
	makeTab(name)
end

for _, name in ipairs(tabNames) do
	tabButtons[name].MouseButton1Click:Connect(function()
		showTab(name)
	end)
end

-- Helpers de UI
local function makeLabel(parent, text, y)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -24, 0, 20)
	label.Position = UDim2.new(0, 12, 0, y)
	label.BackgroundTransparency = 1
	label.Text = text
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function makeButton(parent, text, x, y, w)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, w or 180, 0, 36)
	btn.Position = UDim2.new(0, x, 0, y)
	btn.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
	btn.Text = text
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = btn
	return btn
end

local function makeSlider(parent, text, y, min, max, default, onChange)
	local sliderLabel = makeLabel(parent, text .. ": " .. tostring(default), y)
	local sliderBg = Instance.new("TextButton")
	sliderBg.Size = UDim2.new(1, -24, 0, 8)
	sliderBg.Position = UDim2.new(0, 12, 0, y + 26)
	sliderBg.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
	sliderBg.Text = ""
	sliderBg.AutoButtonColor = false
	sliderBg.Parent = parent
	local sc = Instance.new("UICorner")
	sc.CornerRadius = UDim.new(1, 0)
	sc.Parent = sliderBg

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new((default - min) / (max - min), -9, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
	knob.BorderSizePixel = 0
	knob.Parent = sliderBg
	local kc = Instance.new("UICorner")
	kc.CornerRadius = UDim.new(1, 0)
	kc.Parent = knob

	local dragging = false
	local function updateFromX(x)
		local absPos = sliderBg.AbsolutePosition.X
		local absSize = sliderBg.AbsoluteSize.X
		local alpha = math.clamp((x - absPos) / absSize, 0, 1)
		local value = math.floor(min + alpha * (max - min))
		knob.Position = UDim2.new(alpha, -9, 0.5, -9)
		sliderLabel.Text = text .. ": " .. tostring(value)
		onChange(value)
		return value
	end
	sliderBg.MouseButton1Down:Connect(function(x, yPos)
		dragging = true
		updateFromX(x)
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	return sliderBg
end

-- ============================================================
-- FUNCOES DE TESTE (so no teu jogo)
-- ============================================================
-- Declaracao antecipada: o CtrlClickTP usa teleportTo antes
-- da definicao dele no arquivo.
local teleportTo

local function setWalkSpeed(v)
	state.walkSpeed = v
	local hum = getHumanoid()
	hum.WalkSpeed = v
end

local function setJumpPower(v)
	state.jumpPower = v
	local hum = getHumanoid()
	hum.JumpPower = v
end

local function toggleFly()
	state.fly = not state.fly
	if state.fly then
		local root = getRoot()
		local hum = getHumanoid()
		hum.PlatformStand = true
		local bv = Instance.new("BodyVelocity")
		bv.Name = "NJGP_FlyVelocity"
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.Velocity = Vector3.new(0, 0, 0)
		bv.Parent = root
		local bg = Instance.new("BodyGyro")
		bg.Name = "NJGP_FlyGyro"
		bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		bg.Parent = root
		flyConnection = RunService.RenderStepped:Connect(function()
			if not state.fly then return end
			local cam = workspace.CurrentCamera
			local move = Vector3.new(0, 0, 0)
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
			bv.Velocity = move * state.flySpeed
			bg.CFrame = cam.CFrame
		end)
	else
		if flyConnection then flyConnection:Disconnect() flyConnection = nil end
		local root = getRoot()
		local hum = getHumanoid()
		hum.PlatformStand = false
		local bv = root:FindFirstChild("NJGP_FlyVelocity")
		if bv then bv:Destroy() end
		local bg = root:FindFirstChild("NJGP_FlyGyro")
		if bg then bg:Destroy() end
	end
	return state.fly
end

local function toggleNoClip()
	state.noclip = not state.noclip
	if state.noclip then
		noclipConnection = RunService.Stepped:Connect(function()
			local char = LocalPlayer.Character
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end
			end
		end)
	else
		if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
		local char = LocalPlayer.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.CanCollide = true
				end
			end
		end
	end
	return state.noclip
end

local function toggleInvisible()
	state.invisible = not state.invisible
	local char = getCharacter()
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.Transparency = state.invisible and 1 or 0
		elseif part:IsA("Decal") then
			part.Transparency = state.invisible and 1 or 0
		end
	end
	return state.invisible
end

local function toggleSpin()
	state.spin = not state.spin
	if state.spin then
		spinConnection = RunService.RenderStepped:Connect(function(dt)
			local root = getRoot()
			root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(180 * dt * 2), 0)
		end)
	else
		if spinConnection then spinConnection:Disconnect() spinConnection = nil end
	end
	return state.spin
end

-- CtrlClickTP: com o toggle ligado, Ctrl + clique teleporta
-- o TEU personagem para o ponto clicado, no teu jogo.
local function toggleCtrlClickTP()
	state.ctrlClickTP = not state.ctrlClickTP
	return state.ctrlClickTP
end

mouse.Button1Down:Connect(function()
	if not state.ctrlClickTP then return end
	local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	if not ctrl then return end
	local hit = mouse.Hit
	if hit then
		teleportTo(hit.Position)
	end
end)

-- Selfie: camera na frente do rosto, para foto / teste de camera.
-- Liga e desliga, restaurando o modo de camera anterior.
local function toggleSelfie()
	state.selfie = not state.selfie
	local cam = workspace.CurrentCamera
	if state.selfie then
		savedCameraType = cam.CameraType
		cam.CameraType = Enum.CameraType.Scriptable
		selfieConnection = RunService.RenderStepped:Connect(function()
			if not state.selfie then return end
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and char:FindFirstChild("Head")
			if root and head then
				local target = head.Position + Vector3.new(0, 0.5, 0)
				cam.CFrame = CFrame.new(root.Position + root.CFrame.LookVector * 5 + Vector3.new(0, 1.5, 0), target)
			end
		end)
	else
		if selfieConnection then selfieConnection:Disconnect() selfieConnection = nil end
		cam.CameraType = savedCameraType or Enum.CameraType.Custom
	end
	return state.selfie
end

-- Flashback: salva a posicao atual e volta para ela depois.
-- Tambem salva automaticamente a cada 10 segundos (loop no fim do arquivo).
local function saveFlashback()
	local root = getRoot()
	flashbackPos = root.CFrame
	return flashbackPos
end

local function returnFlashback()
	if flashbackPos then
		local root = getRoot()
		root.CFrame = flashbackPos + Vector3.new(0, 3, 0)
		return true
	end
	return false
end

-- Emphasis (tamanho do personagem, R15): usa BodyScale com pcall.
-- Em R6 nao ha BodyScale, entao nao faz nada e nao da erro.
local function setBodyScale(scale)
	state.bodyScale = math.clamp(scale, 0.5, 2)
	local hum = getHumanoid()
	pcall(function()
		if hum.RigType ~= Enum.HumanoidRigType.R15 then return end
		local s = state.bodyScale
		local height = hum:FindFirstChild("BodyHeightScale")
		local width = hum:FindFirstChild("BodyWidthScale")
		local depth = hum:FindFirstChild("BodyDepthScale")
		local head = hum:FindFirstChild("HeadScale")
		if height then height.Value = s end
		if width then width.Value = s end
		if depth then depth.Value = s end
		if head then head.Value = s end
	end)
	return state.bodyScale
end

-- Spectate: camera segue o jogador selecionado (Target).
-- Desligar volta a camera para o teu personagem.
local function setSpectate(on, targetPlayer)
	state.spectate = on
	local cam = workspace.CurrentCamera
	if on and targetPlayer and targetPlayer.Character then
		local hum = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			cam.CameraSubject = hum
			return true
		end
	end
	local myHum = getHumanoid()
	cam.CameraSubject = myHum
	return false
end

local function clearESP()
	for _, h in ipairs(espHighlights) do
		if h and h.Parent then h:Destroy() end
	end
	espHighlights = {}
end

local function toggleESP()
	state.esp = not state.esp
	clearESP()
	if state.esp then
		-- Destaca jogadores e NPCs com Humanoid no teu jogo
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hl = Instance.new("Highlight")
				hl.FillColor = Color3.fromRGB(120, 80, 255)
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.5
				hl.Parent = plr.Character
				table.insert(espHighlights, hl)
			end
		end
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and obj.Name ~= LocalPlayer.Name then
				-- so NPCs que nao sao jogador
				local isPlayerChar = false
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr.Character == obj then isPlayerChar = true end
				end
				if not isPlayerChar then
					local hl = Instance.new("Highlight")
					hl.FillColor = Color3.fromRGB(255, 200, 0)
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.FillTransparency = 0.6
					hl.Parent = obj
					table.insert(espHighlights, hl)
				end
			end
		end
	end
	return state.esp
end

teleportTo = function(position)
	local root = getRoot()
	root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
end

local function teleportToPlayer(targetPlayer)
	if targetPlayer and targetPlayer.Character then
		local targetRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
		if targetRoot then
			teleportTo(targetRoot.Position)
		end
	end
end

local function resetCharacter()
	local char = getCharacter()
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then hum.Health = 0 end
end

-- ============================================================
-- ABA INICIO
-- ============================================================
local tabInicio = tabs["Inicio"]
makeLabel(tabInicio, "Ola, " .. LocalPlayer.DisplayName .. "!", 12)
local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -24, 0, 40)
infoLabel.Position = UDim2.new(0, 12, 0, 36)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "Jogadores online: " .. #Players:GetPlayers() .. "\nData: " .. os.date("%d/%m/%Y")
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextSize = 12
infoLabel.TextColor3 = Color3.fromRGB(170, 170, 190)
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.Parent = tabInicio

local flyBtn = makeButton(tabInicio, "Fly: OFF", 12, 84, 180)
local noclipBtn = makeButton(tabInicio, "NoClip: OFF", 204, 84, 180)
local invisBtn = makeButton(tabInicio, "Invisible: OFF", 12, 130, 180)
local espBtn = makeButton(tabInicio, "ESP: OFF", 204, 130, 180)
local spawnBtn = makeButton(tabInicio, "Teleport: Spawn", 12, 176, 180)
local resetBtn = makeButton(tabInicio, "Reset Personagem", 204, 176, 180)
local ctrlTpBtn = makeButton(tabInicio, "CtrlClickTP: OFF", 12, 222, 180)
local selfieBtn = makeButton(tabInicio, "Selfie: OFF", 204, 222, 180)
local savePosBtn = makeButton(tabInicio, "Flashback: Salvar", 12, 268, 180)
local returnPosBtn = makeButton(tabInicio, "Flashback: Voltar", 204, 268, 180)

flyBtn.MouseButton1Click:Connect(function()
	local on = toggleFly()
	flyBtn.Text = on and "Fly: ON" or "Fly: OFF"
	flyBtn.BackgroundColor3 = on and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)
noclipBtn.MouseButton1Click:Connect(function()
	local on = toggleNoClip()
	noclipBtn.Text = on and "NoClip: ON" or "NoClip: OFF"
	noclipBtn.BackgroundColor3 = on and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)
invisBtn.MouseButton1Click:Connect(function()
	local on = toggleInvisible()
	invisBtn.Text = on and "Invisible: ON" or "Invisible: OFF"
	invisBtn.BackgroundColor3 = on and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)
espBtn.MouseButton1Click:Connect(function()
	local on = toggleESP()
	espBtn.Text = on and "ESP: ON" or "ESP: OFF"
	espBtn.BackgroundColor3 = on and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)
spawnBtn.MouseButton1Click:Connect(function()
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn then
		teleportTo(spawn.Position)
	else
		teleportTo(Vector3.new(0, 10, 0))
	end
end)
resetBtn.MouseButton1Click:Connect(function()
	resetCharacter()
end)
ctrlTpBtn.MouseButton1Click:Connect(function()
	local on = toggleCtrlClickTP()
	ctrlTpBtn.Text = on and "CtrlClickTP: ON" or "CtrlClickTP: OFF"
	ctrlTpBtn.BackgroundColor3 = on and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)
selfieBtn.MouseButton1Click:Connect(function()
	local on = toggleSelfie()
	selfieBtn.Text = on and "Selfie: ON" or "Selfie: OFF"
	selfieBtn.BackgroundColor3 = on and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)
savePosBtn.MouseButton1Click:Connect(function()
	saveFlashback()
	savePosBtn.Text = "Flashback: Salvo!"
	task.wait(1)
	savePosBtn.Text = "Flashback: Salvar"
end)
returnPosBtn.MouseButton1Click:Connect(function()
	if not returnFlashback() then
		returnPosBtn.Text = "Sem posicao salva"
		task.wait(1)
		returnPosBtn.Text = "Flashback: Voltar"
	end
end)

-- ============================================================
-- ABA PERSONAGEM
-- ============================================================
local tabPersonagem = tabs["Personagem"]
makeSlider(tabPersonagem, "Walk Speed", 12, 16, 200, 16, function(v)
	setWalkSpeed(v)
end)
makeSlider(tabPersonagem, "Jump Power", 70, 50, 500, 50, function(v)
	setJumpPower(v)
end)
makeSlider(tabPersonagem, "Fly Speed", 128, 10, 150, 50, function(v)
	state.flySpeed = v
end)

local resetStatsBtn = makeButton(tabPersonagem, "Resetar Speed / Jump", 12, 186, 200)
resetStatsBtn.MouseButton1Click:Connect(function()
	setWalkSpeed(16)
	setJumpPower(50)
end)

-- ============================================================
-- ABA TARGET
-- ============================================================
local tabTarget = tabs["Target"]
makeLabel(tabTarget, "Clica num jogador para selecionar:", 12)

local selectedLabel = Instance.new("TextLabel")
selectedLabel.Size = UDim2.new(1, -24, 0, 20)
selectedLabel.Position = UDim2.new(0, 12, 0, 36)
selectedLabel.BackgroundTransparency = 1
selectedLabel.Text = "Selecionado: nenhum"
selectedLabel.Font = Enum.Font.Gotham
selectedLabel.TextSize = 12
selectedLabel.TextColor3 = Color3.fromRGB(170, 170, 190)
selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
selectedLabel.Parent = tabTarget

local teleportSelectedBtn = makeButton(tabTarget, "Teleport p/ selecionado", 12, 60, 180)
local spectateBtn = makeButton(tabTarget, "Spectate: OFF", 204, 60, 180)

teleportSelectedBtn.MouseButton1Click:Connect(function()
	if selectedTarget then
		teleportToPlayer(selectedTarget)
	end
end)
spectateBtn.MouseButton1Click:Connect(function()
	if not selectedTarget then return end
	local on = not state.spectate
	setSpectate(on, selectedTarget)
	spectateBtn.Text = state.spectate and "Spectate: ON" or "Spectate: OFF"
	spectateBtn.BackgroundColor3 = state.spectate and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)

local targetList = Instance.new("ScrollingFrame")
targetList.Size = UDim2.new(1, -24, 1, -120)
targetList.Position = UDim2.new(0, 12, 0, 104)
targetList.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
targetList.BorderSizePixel = 0
targetList.ScrollBarThickness = 4
targetList.Parent = tabTarget

local function refreshTargetList()
	for _, child in ipairs(targetList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	local y = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -8, 0, 32)
			b.Position = UDim2.new(0, 4, 0, y)
			b.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
			b.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			b.Font = Enum.Font.Gotham
			b.TextSize = 12
			b.TextColor3 = Color3.fromRGB(255, 255, 255)
			b.Parent = targetList
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 6)
			c.Parent = b
			b.MouseButton1Click:Connect(function()
				-- Trocar de alvo desliga o spectate do alvo anterior
				if state.spectate then
					setSpectate(false, nil)
					spectateBtn.Text = "Spectate: OFF"
					spectateBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
				end
				selectedTarget = plr
				selectedLabel.Text = "Selecionado: " .. plr.DisplayName
			end)
			y = y + 38
		end
	end
	targetList.CanvasSize = UDim2.new(0, 0, 0, y)
end

refreshTargetList()
Players.PlayerAdded:Connect(refreshTargetList)
Players.PlayerRemoving:Connect(refreshTargetList)

-- ============================================================
-- ABA ANIMATIONS
-- ============================================================
local tabAnim = tabs["Animations"]
makeLabel(tabAnim, "Animacoes e movimento:", 12)

local spinBtn = makeButton(tabAnim, "Spin: OFF", 12, 40, 180)
spinBtn.MouseButton1Click:Connect(function()
	local on = toggleSpin()
	spinBtn.Text = on and "Spin: ON" or "Spin: OFF"
	spinBtn.BackgroundColor3 = on and Color3.fromRGB(120, 80, 255) or Color3.fromRGB(45, 45, 65)
end)

makeSlider(tabAnim, "Anim Speed", 96, 1, 5, 1, function(v)
	state.animSpeed = v
	-- Aplica na proxima animacao carregada pelo jogo
	local hum = getHumanoid()
	for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
		track:AdjustSpeed(v)
	end
end)

local emoteLabel = makeLabel(tabAnim, "Emotes (digita /e wave no chat tambem funciona):", 150)
local waveBtn = makeButton(tabAnim, "Wave", 12, 176, 110)
local danceBtn = makeButton(tabAnim, "Dance", 134, 176, 110)
local cheerBtn = makeButton(tabAnim, "Cheer", 256, 176, 110)

local function playEmote(animationId)
	-- pcall: se o id do emote nao existir / nao carregar, nao quebra o painel
	pcall(function()
		local hum = getHumanoid()
		local anim = Instance.new("Animation")
		anim.AnimationId = animationId
		local track = hum:LoadAnimation(anim)
		track:AdjustSpeed(state.animSpeed)
		track:Play()
	end)
end

-- Auto Piano: um som interno do Roblox, com PlaybackSpeed
-- diferente por nota (C=1, D, E, F, G, A, B). pcall para
-- um som ruim nunca quebrar o painel.
local pianoSound = Instance.new("Sound")
pianoSound.Name = "NJGP_Piano"
pianoSound.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
pianoSound.Volume = 0.7
pianoSound.Parent = PlayerGui

local pianoNotes = {
	{"C", 1},
	{"D", 1.122},
	{"E", 1.260},
	{"F", 1.335},
	{"G", 1.498},
	{"A", 1.682},
	{"B", 1.888},
}

local function playPianoNote(speed)
	pcall(function()
		pianoSound.PlaybackSpeed = speed
		pianoSound:Play()
	end)
end

local function autoPlayPiano()
	-- Sequencia curta: C - E - G - C (oitava acima)
	task.spawn(function()
		local seq = {1, 1.260, 1.498, 2}
		for _, speed in ipairs(seq) do
			playPianoNote(speed)
			task.wait(0.5)
		end
	end)
end

-- IDs de emotes padrao do Roblox (catalogo oficial)
waveBtn.MouseButton1Click:Connect(function() playEmote("rbxassetid://507770239") end)
danceBtn.MouseButton1Click:Connect(function() playEmote("rbxassetid://507770677") end)
cheerBtn.MouseButton1Click:Connect(function() playEmote("rbxassetid://507770669") end)

-- Emotes gratis extras
local laughBtn = makeButton(tabAnim, "Laugh", 12, 218, 110)
local pointBtn = makeButton(tabAnim, "Point", 134, 218, 110)
local sitBtn = makeButton(tabAnim, "Sit", 256, 218, 110)
laughBtn.MouseButton1Click:Connect(function() playEmote("rbxassetid://507771019") end)
pointBtn.MouseButton1Click:Connect(function() playEmote("rbxassetid://507770453") end)
sitBtn.MouseButton1Click:Connect(function() playEmote("rbxassetid://507770846") end)

-- Auto Piano: teclado com 7 teclas (C D E F G A B)
makeLabel(tabAnim, "Auto Piano:", 256)
for i, note in ipairs(pianoNotes) do
	local keyBtn = makeButton(tabAnim, note[1], 12 + (i - 1) * 54, 280, 46)
	keyBtn.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
	keyBtn.TextColor3 = Color3.fromRGB(20, 20, 20)
	keyBtn.Font = Enum.Font.GothamBold
	keyBtn.MouseButton1Click:Connect(function()
		playPianoNote(note[2])
	end)
end
local autoPlayBtn = makeButton(tabAnim, "Auto Play: C-E-G-C", 12, 322 - 2, 180)
autoPlayBtn.MouseButton1Click:Connect(function()
	autoPlayPiano()
end)

-- ============================================================
-- ABA EMPHASIS
-- ============================================================
local tabEmphasis = tabs["Emphasis"]
makeLabel(tabEmphasis, "Tamanho do personagem (R15):", 12)

local scaleLabel = Instance.new("TextLabel")
scaleLabel.Size = UDim2.new(1, -24, 0, 20)
scaleLabel.Position = UDim2.new(0, 12, 0, 36)
scaleLabel.BackgroundTransparency = 1
scaleLabel.Text = "Escala atual: 1.00x (R6 nao tem BodyScale)"
scaleLabel.Font = Enum.Font.Gotham
scaleLabel.TextSize = 12
scaleLabel.TextColor3 = Color3.fromRGB(170, 170, 190)
scaleLabel.TextXAlignment = Enum.TextXAlignment.Left
scaleLabel.Parent = tabEmphasis

local function refreshScaleLabel()
	scaleLabel.Text = string.format("Escala atual: %.2fx", state.bodyScale)
end

local growBtn = makeButton(tabEmphasis, "Grow (+)", 12, 64, 180)
local shrinkBtn = makeButton(tabEmphasis, "Shrink (-)", 204, 64, 180)
local resetScaleBtn = makeButton(tabEmphasis, "Reset tamanho (1x)", 12, 110, 180)

growBtn.MouseButton1Click:Connect(function()
	setBodyScale(state.bodyScale + 0.25)
	refreshScaleLabel()
end)
shrinkBtn.MouseButton1Click:Connect(function()
	setBodyScale(state.bodyScale - 0.25)
	refreshScaleLabel()
end)
resetScaleBtn.MouseButton1Click:Connect(function()
	setBodyScale(1)
	refreshScaleLabel()
end)

makeLabel(tabEmphasis, "Grow aumenta, Shrink diminui, Reset volta a 1x.", 156)

-- ============================================================
-- ABA MORE
-- ============================================================
local tabMore = tabs["More"]
makeLabel(tabMore, "Teleports rapidos (edita as posicoes aqui):", 12)

-- EDITA AQUI: adiciona os pontos do TEU mapa
local checkpoints = {
	{"Spawn", Vector3.new(0, 10, 0)},
	{"Ponto 1", Vector3.new(50, 10, 0)},
	{"Ponto 2", Vector3.new(-50, 10, 0)},
	{"Ponto 3", Vector3.new(0, 10, 50)},
}

for i, cp in ipairs(checkpoints) do
	local name, pos = cp[1], cp[2]
	local x = 12 + ((i - 1) % 2) * 192
	local y = 40 + math.floor((i - 1) / 2) * 44
	local b = makeButton(tabMore, "Teleport: " .. name, x, y, 180)
	b.MouseButton1Click:Connect(function()
		teleportTo(pos)
	end)
end

makeLabel(tabMore, "Dica: muda os Vector3 acima para os pontos do teu mapa.", 140)

-- Gravidade do mundo (padrao do Roblox: 196.2)
workspace.Gravity = 196.2
makeSlider(tabMore, "Gravity", 176, 0, 300, 196, function(v)
	state.gravity = v
	workspace.Gravity = v
end)

-- ============================================================
-- ABA ABOUT
-- ============================================================
local tabAbout = tabs["About"]
local aboutText = Instance.new("TextLabel")
aboutText.Size = UDim2.new(1, -24, 1, -24)
aboutText.Position = UDim2.new(0, 12, 0, 12)
aboutText.BackgroundTransparency = 1
aboutText.Text = "NJ GP v1.1\n\nPainel de testes para os teus jogos no Roblox Studio.\n\nCriado para o Jean.\n\nUse somente nos teus jogos e em servidor privado.\nNao use em jogos de outras pessoas.\n\nRightShift abre / fecha o painel."
aboutText.Font = Enum.Font.Gotham
aboutText.TextSize = 14
aboutText.TextColor3 = Color3.fromRGB(220, 220, 240)
aboutText.TextXAlignment = Enum.TextXAlignment.Left
aboutText.TextYAlignment = Enum.TextYAlignment.Top
aboutText.TextWrapped = true
aboutText.Parent = tabAbout

-- ============================================================
-- ABRIR / FECHAR
-- ============================================================
showTab("Inicio")

closeBtn.MouseButton1Click:Connect(function()
	screenGui:Destroy()
end)

local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	sidebar.Visible = not minimized
	content.Visible = not minimized
	if minimized then
		main.Size = UDim2.new(0, 560, 0, 48)
	else
		main.Size = UDim2.new(0, 560, 0, 420)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.RightShift and not gameProcessed then
		main.Visible = not main.Visible
	end
end)

-- Reaplica speed/jump quando o personagem respawnar
LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(0.5)
	local hum = char:WaitForChild("Humanoid")
	hum.WalkSpeed = state.walkSpeed
	hum.JumpPower = state.jumpPower
	workspace.Gravity = state.gravity
	if state.bodyScale ~= 1 then
		setBodyScale(state.bodyScale)
	end
	if state.invisible then
		-- reaplica invisibilidade no novo personagem
		task.wait(0.2)
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.Transparency = 1
			end
		end
	end
end)

print("[NJ GP] Painel carregado. RightShift abre/fecha.")

-- Flashback automatico: salva a posicao a cada 10 segundos,
-- para voltar depois com o botao "Flashback: Voltar".
task.spawn(function()
	while screenGui.Parent do
		task.wait(10)
		pcall(function()
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				flashbackPos = root.CFrame
			end
		end)
	end
end)
