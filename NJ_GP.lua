-- ============================================================
--  NJ GP v2.0  |  Painel de testes para os TEUS jogos
--  Mobile-first: pequeno, preto semi-transparente, roxo.
--  Feito para Roblox Studio / servidor privado dos teus jogos.
--  Uso: testar, debugar e apresentar os teus jogos.
--  NAO e um cheat universal, NAO tem antiban, NAO e para
--  usar em jogo de outras pessoas.
--
--  PULADO DE PROPOSITO (KSX Panel v4.0.4):
--  JerkOff e FaceBang: conteudo sexualizado.
--  Fling / Bring em outros jogadores: griefing.
--  Qualquer antiban / undetectable: evasao de ban.
--  Sem loadstring, sem HttpGet dentro do codigo.
-- ============================================================
--  COMO USAR COM O DELTA (SO NOS TEUS JOGOS / PRIVADO):
--  1. Entra no teu jogo, num servidor privado so teu
--  2. Abre o Delta, cola o loadstring e aperta Execute
--  3. Aparece "NJ GP entrou", toca um som, o painel abre
--  4. "-" esconde e mostra um botaozinho redondo "💀" no lado
--  5. RightShift (PC) tambem abre / fecha
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local mouse = LocalPlayer:GetMouse()

-- ---------- TOKENS (design system) ----------
local C = {
	bg = Color3.fromRGB(8, 8, 10),          -- pretinho
	bg2 = Color3.fromRGB(16, 16, 20),
	btn = Color3.fromRGB(32, 32, 42),
	btnOn = Color3.fromRGB(147, 102, 255), -- roxo
	text = Color3.fromRGB(255, 255, 255),
	muted = Color3.fromRGB(170, 170, 190),
	danger = Color3.fromRGB(255, 70, 70),
}
local BG_TRANS = 0.25 -- pretinho meio transparente

-- ---------- ESTADO ----------
local state = {
	fly = false, noclip = false, invisible = false, esp = false,
	spin = false, ctrlClickTP = false, selfie = false, spectate = false,
	magnet = false, hurricane = false, wallClimb = false, monster = false,
	walkSpeed = 16, jumpPower = 50, animSpeed = 1, flySpeed = 50,
	gravity = 196.2, bodyScale = 1,
}
local flyUp = false
local flyDown = false
local selectedTarget = nil
local attachMode = nil -- nil | "head" | "back" | "follow"
local flashbackPos = nil
local savedCameraType = nil
local espHighlights = {}
local invisibleSaved = {} -- [instance] = transparencia original
local currentEmoteTrack = nil
local hurricaneAngles = {}

-- ---------- HELPERS DE PERSONAGEM (sempre re-busca, nunca guarda morto) ----------
local function getCharacter()
	local char = LocalPlayer.Character
	if char and char.Parent then return char end
	return LocalPlayer.CharacterAdded:Wait()
end
local function getHumanoid()
	local char = getCharacter()
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then return hum end
	return char:WaitForChild("Humanoid")
end
local function getRoot()
	local char = getCharacter()
	local root = char:FindFirstChild("HumanoidRootPart")
	if root then return root end
	local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
	if torso then return torso end
	return char:WaitForChild("HumanoidRootPart")
end
local function safe(fn, ...)
	local ok, res = pcall(fn, ...)
	if not ok then warn("[NJ GP] erro: " .. tostring(res)) end
	return ok, res
end
local function isAlive(plr)
	return plr and plr.Character and plr.Character.Parent
		and plr.Character:FindFirstChildOfClass("Humanoid")
		and plr.Character:FindFirstChildOfClass("Humanoid").Health > 0
end

-- ============================================================
-- GUI
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NJ_GP"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = PlayerGui

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = parent
	return c
end
local function stroke(parent, color, thick)
	local s = Instance.new("UIStroke")
	s.Color = color or C.btnOn
	s.Thickness = thick or 1
	s.Transparency = 0.35
	s.Parent = parent
	return s
end

-- ---------- TOAST "NJ GP entrou" ----------
local toast = Instance.new("Frame")
toast.Name = "Toast"
toast.Size = UDim2.new(0, 190, 0, 36)
toast.Position = UDim2.new(0.5, -95, 0, 14)
toast.BackgroundColor3 = C.bg
toast.BackgroundTransparency = BG_TRANS
toast.BorderSizePixel = 0
toast.Visible = false
toast.Parent = screenGui
corner(toast, 18)
stroke(toast)
local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.new(1, 0, 1, 0)
toastLabel.BackgroundTransparency = 1
toastLabel.Text = "💀  NJ GP entrou"
toastLabel.Font = Enum.Font.GothamBold
toastLabel.TextSize = 13
toastLabel.TextColor3 = C.text
toastLabel.Parent = toast

-- som curtinho de entrada (som interno do Roblox, pcall)
local function playJoinSound()
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
		s.Volume = 0.6
		s.PlaybackSpeed = 2
		s.Parent = PlayerGui
		s:Play()
		task.delay(2, function() pcall(function() s:Destroy() end) end)
	end)
end

-- ---------- PAINEL PRINCIPAL (compacto, celular) ----------
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 330, 0, 250)
main.Position = UDim2.new(0.5, -165, 0.5, -125)
main.BackgroundColor3 = C.bg
main.BackgroundTransparency = BG_TRANS
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Visible = false -- so aparece depois do toast
main.Parent = screenGui
corner(main, 12)
stroke(main, C.btnOn, 1.5)

-- topo
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = C.bg2
top.BackgroundTransparency = BG_TRANS
top.BorderSizePixel = 0
top.Parent = main
corner(top, 12)
local topFix = Instance.new("Frame") -- tapa o canto arredondado de baixo do topo
topFix.Size = UDim2.new(1, 0, 0, 12)
topFix.Position = UDim2.new(0, 0, 1, -12)
topFix.BackgroundColor3 = C.bg2
topFix.BackgroundTransparency = BG_TRANS
topFix.BorderSizePixel = 0
topFix.Parent = top

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "💀 NJ GP  v2.0"
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = C.text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local function topBtn(text, x, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 26, 0, 26)
	b.Position = UDim2.new(1, x, 0, 4)
	b.BackgroundColor3 = color or C.btn
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = C.text
	b.Parent = top
	corner(b, 8)
	return b
end
local closeBtn = topBtn("✕", -32, C.danger)
local minimizeBtn = topBtn("–", -64, C.btn)

-- ---------- BOTAO FLUTUANTE REDONDO (quando minimizado) ----------
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatBtn"
floatBtn.Size = UDim2.new(0, 44, 0, 44)
floatBtn.Position = UDim2.new(1, -54, 0.5, -22)
floatBtn.BackgroundColor3 = C.bg
floatBtn.BackgroundTransparency = BG_TRANS
floatBtn.Text = "💀"
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 20
floatBtn.TextColor3 = C.text
floatBtn.Visible = false
floatBtn.Parent = screenGui
corner(floatBtn, 22)
stroke(floatBtn, C.btnOn, 1.5)

-- ---------- SIDEBAR (rolavel) + CONTEUDO ----------
local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -34)
body.Position = UDim2.new(0, 0, 0, 34)
body.BackgroundTransparency = 1
body.Parent = main

local sidebar = Instance.new("ScrollingFrame")
sidebar.Size = UDim2.new(0, 88, 1, 0)
sidebar.BackgroundColor3 = C.bg2
sidebar.BackgroundTransparency = BG_TRANS
sidebar.BorderSizePixel = 0
sidebar.ScrollBarThickness = 2
sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
sidebar.Parent = body
local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 5)
sideLayout.Parent = sidebar
local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 6)
sidePad.PaddingLeft = UDim.new(0, 6)
sidePad.PaddingRight = UDim.new(0, 6)
sidePad.PaddingBottom = UDim.new(0, 6)
sidePad.Parent = sidebar

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -88, 1, 0)
contentArea.Position = UDim2.new(0, 88, 0, 0)
contentArea.BackgroundTransparency = 1
contentArea.Parent = body

local tabs = {}
local tabButtons = {}
local function makeTab(name)
	local f = Instance.new("ScrollingFrame")
	f.Name = name
	f.Size = UDim2.new(1, 0, 1, 0)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ScrollBarThickness = 3
	f.AutomaticCanvasSize = Enum.AutomaticSize.Y
	f.CanvasSize = UDim2.new(0, 0, 0, 0)
	f.Visible = false
	f.Parent = contentArea
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = f
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, 8)
	p.PaddingLeft = UDim.new(0, 8)
	p.PaddingRight = UDim.new(0, 8)
	p.PaddingBottom = UDim.new(0, 8)
	p.Parent = f
	tabs[name] = f
	return f
end
local function makeTabButton(name)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = C.btn
	b.Text = name
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.TextColor3 = C.muted
	b.Parent = sidebar
	corner(b, 7)
	tabButtons[name] = b
	return b
end
local function showTab(name)
	for n, f in pairs(tabs) do
		f.Visible = (n == name)
		if tabButtons[n] then
			local on = (n == name)
			tabButtons[n].BackgroundColor3 = on and C.btnOn or C.btn
			tabButtons[n].TextColor3 = on and C.text or C.muted
		end
	end
end

local tabNames = {"Início", "Personagem", "Target", "Animações", "Emphasis", "Mais", "Sobre"}
for _, n in ipairs(tabNames) do makeTab(n) makeTabButton(n) end
for _, n in ipairs(tabNames) do
	tabButtons[n].MouseButton1Click:Connect(function() showTab(n) end)
end

-- ---------- HELPERS DE UI (dentro das abas rolaveis) ----------
local function addLabel(parent, text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 16)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = Enum.Font.GothamBold
	l.TextSize = 12
	l.TextColor3 = C.text
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end
local function addSub(parent, text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 14)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = Enum.Font.Gotham
	l.TextSize = 11
	l.TextColor3 = C.muted
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Parent = parent
	return l
end
local function addButton(parent, text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 30)
	b.BackgroundColor3 = C.btn
	b.Text = text
	b.Font = Enum.Font.Gotham
	b.TextSize = 12
	b.TextColor3 = C.text
	b.Parent = parent
	corner(b, 7)
	return b
end
-- toggle: botao que mostra ON/OFF e muda de cor
local function addToggle(parent, label, getState, onToggle)
	local b = addButton(parent, label .. ": OFF")
	local function refresh()
		local on = getState()
		b.Text = label .. (on and ": ON" or ": OFF")
		b.BackgroundColor3 = on and C.btnOn or C.btn
	end
	b.MouseButton1Click:Connect(function()
		safe(onToggle)
		refresh()
	end)
	refresh()
	return b, refresh
end
local function addSlider(parent, label, minV, maxV, default, onChange)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 42)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local lab = Instance.new("TextLabel")
	lab.Size = UDim2.new(1, 0, 0, 16)
	lab.BackgroundTransparency = 1
	lab.Text = label .. ": " .. tostring(default)
	lab.Font = Enum.Font.GothamBold
	lab.TextSize = 12
	lab.TextColor3 = C.text
	lab.TextXAlignment = Enum.TextXAlignment.Left
	lab.Parent = holder
	local bar = Instance.new("TextButton")
	bar.Size = UDim2.new(1, 0, 0, 10)
	bar.Position = UDim2.new(0, 0, 0, 24)
	bar.BackgroundColor3 = C.btn
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.Parent = holder
	corner(bar, 5)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new((default - minV) / (maxV - minV), -9, 0.5, -9)
	knob.BackgroundColor3 = C.btnOn
	knob.BorderSizePixel = 0
	knob.Parent = bar
	corner(knob, 9)
	local dragging = false
	local function updateFromX(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = math.floor(minV + a * (maxV - minV))
		knob.Position = UDim2.new(a, -9, 0.5, -9)
		lab.Text = label .. ": " .. tostring(v)
		safe(onChange, v)
	end
	bar.MouseButton1Down:Connect(function(x) dragging = true updateFromX(x) end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	return holder
end

-- ============================================================
-- FUNCOES (todas com pcall / re-busca do personagem)
-- ============================================================
local flyConn, noclipConn, spinConn, selfieConn, spectateConn
local attachConn, magnetConn, hurricaneConn, climbConn
local teleportTo -- declarada antes, usada pelo CtrlClickTP

local function setWalkSpeed(v)
	state.walkSpeed = v
	safe(function() getHumanoid().WalkSpeed = v end)
end
local function setJumpPower(v)
	state.jumpPower = v
	safe(function() getHumanoid().JumpPower = v end)
end

-- FLY (teclado + joystick do celular: Humanoid.MoveDirection)
local function toggleFly()
	state.fly = not state.fly
	if state.fly then
		safe(function()
			local root = getRoot()
			local hum = getHumanoid()
			hum.PlatformStand = true
			local bv = root:FindFirstChild("NJGP_FlyVelocity") or Instance.new("BodyVelocity")
			bv.Name = "NJGP_FlyVelocity"
			bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			bv.Velocity = Vector3.new(0, 0, 0)
			bv.Parent = root
			local bg = root:FindFirstChild("NJGP_FlyGyro") or Instance.new("BodyGyro")
			bg.Name = "NJGP_FlyGyro"
			bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
			bg.Parent = root
			if flyConn then flyConn:Disconnect() end
			flyConn = RunService.RenderStepped:Connect(function()
				if not state.fly then return end
				local ok2, r2 = pcall(getRoot)
				if not ok2 then return end
				local cam = workspace.CurrentCamera
				if not cam then return end
				-- joystick do celular / WASD: MoveDirection ja vem no espaco do mundo
				local move = Vector3.new(0, 0, 0)
				local hum2 = r2.Parent and r2.Parent:FindFirstChildOfClass("Humanoid")
				if hum2 then move = hum2.MoveDirection end
				-- teclado (PC) como reforco
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
				local up = 0
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) or flyUp then up = up + 1 end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or flyDown then up = up - 1 end
				-- MoveDirection ja inclui a direcao da camera no celular; normaliza
				if move.Magnitude > 1 then move = move.Unit end
				local vel = Vector3.new(move.X, 0, move.Z) * state.flySpeed
				vel = vel + Vector3.new(0, up * state.flySpeed, 0)
				local b = r2:FindFirstChild("NJGP_FlyVelocity")
				if b then b.Velocity = vel end
				local g = r2:FindFirstChild("NJGP_FlyGyro")
				if g then g.CFrame = cam.CFrame end
			end)
		end)
	else
		if flyConn then flyConn:Disconnect() flyConn = nil end
		safe(function()
			local root = getRoot()
			local hum = getHumanoid()
			hum.PlatformStand = false
			local bv = root:FindFirstChild("NJGP_FlyVelocity")
			if bv then bv:Destroy() end
			local bg = root:FindFirstChild("NJGP_FlyGyro")
			if bg then bg:Destroy() end
		end)
	end
	return state.fly
end
UserInputService.JumpRequest:Connect(function()
	if state.fly then flyUp = true task.delay(0.25, function() flyUp = false end) end
end)

local function toggleNoClip()
	state.noclip = not state.noclip
	if state.noclip then
		if noclipConn then noclipConn:Disconnect() end
		noclipConn = RunService.Stepped:Connect(function()
			local char = LocalPlayer.Character
			if not char then return end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = false end
			end
		end)
	else
		if noclipConn then noclipConn:Disconnect() noclipConn = nil end
		safe(function()
			local char = getCharacter()
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.CanCollide = true
				end
			end
		end)
	end
	return state.noclip
end

local function applyInvisible()
	safe(function()
		local char = getCharacter()
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				if invisibleSaved[part] == nil then invisibleSaved[part] = part.Transparency end
				part.Transparency = 1
			elseif part:IsA("Decal") or part:IsA("Texture") then
				if invisibleSaved[part] == nil then invisibleSaved[part] = part.Transparency end
				part.Transparency = 1
			end
		end
	end)
end
local function restoreInvisible()
	for inst, t in pairs(invisibleSaved) do
		pcall(function() inst.Transparency = t end)
	end
	invisibleSaved = {}
end
local function toggleInvisible()
	state.invisible = not state.invisible
	if state.invisible then applyInvisible() else restoreInvisible() end
	return state.invisible
end

local function toggleSpin()
	state.spin = not state.spin
	if state.spin then
		if spinConn then spinConn:Disconnect() end
		spinConn = RunService.RenderStepped:Connect(function(dt)
			safe(function()
				local root = getRoot()
				root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(360 * dt), 0)
			end)
		end)
	else
		if spinConn then spinConn:Disconnect() spinConn = nil end
	end
	return state.spin
end

local function toggleCtrlClickTP()
	state.ctrlClickTP = not state.ctrlClickTP
	return state.ctrlClickTP
end
mouse.Button1Down:Connect(function()
	if not state.ctrlClickTP then return end
	-- PC: precisa Ctrl. Celular (toque): nao precisa, o toque ja e o clique.
	local needCtrl = not UserInputService.TouchEnabled
	if needCtrl then
		local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
		if not ctrl then return end
	end
	if mouse.Hit then teleportTo(mouse.Hit.Position) end
end)

local function toggleSelfie()
	state.selfie = not state.selfie
	local cam = workspace.CurrentCamera
	if not cam then return state.selfie end
	if state.selfie then
		savedCameraType = cam.CameraType
		cam.CameraType = Enum.CameraType.Scriptable
		if selfieConn then selfieConn:Disconnect() end
		selfieConn = RunService.RenderStepped:Connect(function()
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
		if selfieConn then selfieConn:Disconnect() selfieConn = nil end
		cam.CameraType = savedCameraType or Enum.CameraType.Custom
	end
	return state.selfie
end

local function saveFlashback()
	safe(function() flashbackPos = getRoot().CFrame end)
	return flashbackPos ~= nil
end
local function returnFlashback()
	if not flashbackPos then return false end
	safe(function() getRoot().CFrame = flashbackPos + Vector3.new(0, 3, 0) end)
	return true
end

-- Emphasis / tamanho (R15, pcall). R6 nao tem BodyScale: nao da erro.
local function setBodyScale(scale)
	state.bodyScale = math.clamp(scale, 0.5, 3)
	safe(function()
		local hum = getHumanoid()
		if hum.RigType ~= Enum.HumanoidRigType.R15 then return end
		local s = state.bodyScale
		for _, name in ipairs({"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}) do
			local v = hum:FindFirstChild(name)
			if v then v.Value = s end
		end
	end)
	return state.bodyScale
end

-- ESP
local function clearESP()
	for _, h in ipairs(espHighlights) do pcall(function() h:Destroy() end) end
	espHighlights = {}
end
local function toggleESP()
	state.esp = not state.esp
	clearESP()
	if state.esp then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				pcall(function()
					local hl = Instance.new("Highlight")
					hl.FillColor = C.btnOn
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.FillTransparency = 0.5
					hl.Parent = plr.Character
					table.insert(espHighlights, hl)
				end)
			end
		end
	end
	return state.esp
end

teleportTo = function(position)
	safe(function()
		local root = getRoot()
		root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
	end)
end

-- Teleport p/ jogador: espera o alvo existir, tenta ate 3x
local function teleportToPlayer(targetPlayer)
	if not targetPlayer then return false end
	for _ = 1, 3 do
		local ok = pcall(function()
			local char = targetPlayer.Character
			if not char then error("sem personagem") end
			local root = char:FindFirstChild("HumanoidRootPart")
				or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
			if not root then error("sem root") end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health <= 0 then error("morto") end
			teleportTo(root.Position + root.CFrame.LookVector * 2)
		end)
		if ok then return true end
		task.wait(0.5)
	end
	return false
end

-- Spectate: loop mantem a camera no alvo (sobrevive a respawn do alvo)
local function setSpectate(on, targetPlayer)
	state.spectate = on
	if spectateConn then spectateConn:Disconnect() spectateConn = nil end
	local cam = workspace.CurrentCamera
	if on and targetPlayer then
		spectateConn = RunService.RenderStepped:Connect(function()
			if not state.spectate then return end
			local char = targetPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				cam.CameraSubject = hum
			else
				-- alvo sem personagem: volta pra mim ate ele respawnar
				local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if myHum then cam.CameraSubject = myHum end
			end
		end)
		return true
	end
	safe(function() cam.CameraSubject = getHumanoid() end)
	return false
end

local function resetCharacter()
	safe(function()
		local hum = getHumanoid()
		hum.Health = 0
	end)
end

-- ---------- GRUDAR / MONTAR (Target) ----------
local function stopAttach()
	attachMode = nil
	if attachConn then attachConn:Disconnect() attachConn = nil end
end
local function startAttach(mode)
	if not selectedTarget then return false end
	attachMode = mode
	if attachConn then attachConn:Disconnect() end
	attachConn = RunService.RenderStepped:Connect(function()
		if not attachMode then return end
		if not isAlive(selectedTarget) then stopAttach() return end
		safe(function()
			local tRoot = selectedTarget.Character:FindFirstChild("HumanoidRootPart")
			local myRoot = getRoot()
			if not tRoot then return end
			if attachMode == "head" then
				myRoot.CFrame = tRoot.CFrame + Vector3.new(0, 4.5, 0)
			elseif attachMode == "back" then
				myRoot.CFrame = tRoot.CFrame - tRoot.CFrame.LookVector * 1.6 + Vector3.new(0, 0.5, 0)
			elseif attachMode == "follow" then
				local goal = tRoot.CFrame - tRoot.CFrame.LookVector * 4 + Vector3.new(0, 3, 0)
				myRoot.CFrame = myRoot.CFrame:Lerp(goal, 0.15)
			end
		end)
	end)
	return true
end

-- ---------- PAREDE / HOMEM-ARANHA ----------
local function toggleWallClimb()
	state.wallClimb = not state.wallClimb
	if state.wallClimb then
		if climbConn then climbConn:Disconnect() end
		climbConn = RunService.RenderStepped:Connect(function(dt)
			if not state.wallClimb then return end
			safe(function()
				local root = getRoot()
				local hum = getHumanoid()
				if hum.MoveDirection.Magnitude < 0.1 then return end
				local params = RaycastParams.new()
				params.FilterDescendantsInstances = {LocalPlayer.Character}
				params.FilterType = Enum.RaycastFilterType.Exclude
				local dir = hum.MoveDirection.Unit
				local hit = workspace:Raycast(root.Position, dir * 4, params)
				if hit then
					-- tem parede na frente: sobe
					root.CFrame = root.CFrame + Vector3.new(0, 14 * dt, 0)
				end
			end)
		end)
	else
		if climbConn then climbConn:Disconnect() climbConn = nil end
	end
	return state.wallClimb
end

-- ---------- MAGNET / PUXAR COISAS SOLTAS (nunca personagem) ----------
local function toggleMagnet()
	state.magnet = not state.magnet
	if state.magnet then
		if magnetConn then magnetConn:Disconnect() end
		magnetConn = RunService.Heartbeat:Connect(function()
			if not state.magnet then return end
			safe(function()
				local root = getRoot()
				for _, part in ipairs(workspace:GetDescendants()) do
					if part:IsA("BasePart") and not part.Anchored
						and not part:IsDescendantOf(LocalPlayer.Character) then
						local d = (part.Position - root.Position).Magnitude
						if d < 20 and d > 2 then
							local dir = (root.Position - part.Position).Unit
							part.AssemblyLinearVelocity = dir * 30
						end
					end
				end
			end)
		end)
	else
		if magnetConn then magnetConn:Disconnect() magnetConn = nil end
	end
	return state.magnet
end

-- ---------- FURACAO ----------
local function toggleHurricane()
	state.hurricane = not state.hurricane
	if state.hurricane then
		hurricaneAngles = {}
		if hurricaneConn then hurricaneConn:Disconnect() end
		hurricaneConn = RunService.RenderStepped:Connect(function(dt)
			if not state.hurricane then return end
			safe(function()
				local root = getRoot()
				local center = root.Position
				for _, part in ipairs(workspace:GetDescendants()) do
					if part:IsA("BasePart") and not part.Anchored
						and not part:IsDescendantOf(LocalPlayer.Character) then
						local d = (part.Position - center).Magnitude
						if d < 25 then
							local a = (hurricaneAngles[part] or 0) + dt * 3
							hurricaneAngles[part] = a
							local r = 8
							local pos = center + Vector3.new(math.cos(a) * r, 3 + math.sin(a * 2) * 1.5, math.sin(a) * r)
							part.CFrame = CFrame.new(pos)
							part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						end
					end
				end
			end)
		end)
	else
		if hurricaneConn then hurricaneConn:Disconnect() hurricaneConn = nil end
		safe(function()
			for part, _ in pairs(hurricaneAngles) do
				pcall(function() part.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
			end
		end)
		hurricaneAngles = {}
	end
	return state.hurricane
end

-- ---------- MONSTRO ----------
local function toggleMonster()
	state.monster = not state.monster
	if state.monster then
		setBodyScale(2.5)
		setWalkSpeed(32)
		setJumpPower(120)
	else
		setBodyScale(1)
		setWalkSpeed(16)
		setJumpPower(50)
	end
	return state.monster
end

-- ---------- EMOTES ----------
local function stopEmote()
	if currentEmoteTrack then
		pcall(function() currentEmoteTrack:Stop() end)
		currentEmoteTrack = nil
	end
end
local function playEmote(animationId)
	stopEmote()
	pcall(function()
		local hum = getHumanoid()
		local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator")
		local anim = Instance.new("Animation")
		anim.AnimationId = animationId
		local track = animator:LoadAnimation(anim)
		track:AdjustSpeed(state.animSpeed)
		track:Play()
		currentEmoteTrack = track
	end)
end
local EMOTES = {
	{"Wave", "rbxassetid://507770239"},
	{"Dance", "rbxassetid://507770677"},
	{"Dance 2", "rbxassetid://507770778"},
	{"Dance 3", "rbxassetid://507770871"},
	{"Cheer", "rbxassetid://507770669"},
	{"Laugh", "rbxassetid://507771019"},
	{"Point", "rbxassetid://507770453"},
	{"Sit", "rbxassetid://507770846"},
	{"Sleep", "rbxassetid://507770881"},
	{"Bow", "rbxassetid://507771045"},
	{"Salute", "rbxassetid://507770754"},
	{"Clap", "rbxassetid://507770793"},
}

-- ---------- AUTO PIANO ----------
local pianoSound = Instance.new("Sound")
pianoSound.Name = "NJGP_Piano"
pianoSound.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
pianoSound.Volume = 0.7
pianoSound.Parent = PlayerGui
local function playPianoNote(speed)
	pcall(function()
		pianoSound.PlaybackSpeed = speed
		pianoSound:Play()
	end)
end
local function autoPlayPiano()
	task.spawn(function()
		for _, speed in ipairs({1, 1.260, 1.498, 2}) do
			playPianoNote(speed)
			task.wait(0.5)
		end
	end)
end

-- ============================================================
-- ABAS
-- ============================================================
-- INICIO
do
	local tab = tabs["Início"]
	addLabel(tab, "Olá, " .. LocalPlayer.DisplayName .. "!")
	addSub(tab, "Jogadores online: " .. #Players:GetPlayers() .. "  •  " .. os.date("%d/%m/%Y"))
	addToggle(tab, "Fly", function() return state.fly end, toggleFly)
	addToggle(tab, "NoClip", function() return state.noclip end, toggleNoClip)
	addToggle(tab, "Invisible", function() return state.invisible end, toggleInvisible)
	addToggle(tab, "ESP", function() return state.esp end, toggleESP)
	addToggle(tab, "CtrlClickTP", function() return state.ctrlClickTP end, toggleCtrlClickTP)
	addToggle(tab, "Selfie", function() return state.selfie end, toggleSelfie)
	local b = addButton(tab, "Teleport: Spawn")
	b.MouseButton1Click:Connect(function()
		safe(function()
			local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
			if spawn then teleportTo(spawn.Position) else teleportTo(Vector3.new(0, 10, 0)) end
		end)
	end)
	local b2 = addButton(tab, "Reset Personagem")
	b2.MouseButton1Click:Connect(function() resetCharacter() end)
	local b3 = addButton(tab, "Flashback: Salvar posição")
	b3.MouseButton1Click:Connect(function()
		if saveFlashback() then b3.Text = "Flashback: Salvo! ✓" task.wait(1) b3.Text = "Flashback: Salvar posição" end
	end)
	local b4 = addButton(tab, "Flashback: Voltar")
	b4.MouseButton1Click:Connect(function()
		if not returnFlashback() then b4.Text = "Sem posição salva" task.wait(1) b4.Text = "Flashback: Voltar" end
	end)
end

-- PERSONAGEM
do
	local tab = tabs["Personagem"]
	addSlider(tab, "Walk Speed", 16, 200, 16, setWalkSpeed)
	addSlider(tab, "Jump Power", 50, 500, 50, setJumpPower)
	addSlider(tab, "Fly Speed", 10, 150, 50, function(v) state.flySpeed = v end)
	addToggle(tab, "Homem-Aranha (parede)", function() return state.wallClimb end, toggleWallClimb)
	addToggle(tab, "Magnet (puxar coisas)", function() return state.magnet end, toggleMagnet)
	addToggle(tab, "Furacão", function() return state.hurricane end, toggleHurricane)
	addToggle(tab, "Virar Monstro", function() return state.monster end, toggleMonster)
	local b = addButton(tab, "Resetar Speed / Jump")
	b.MouseButton1Click:Connect(function() setWalkSpeed(16) setJumpPower(50) end)
end

-- TARGET
do
	local tab = tabs["Target"]
	addLabel(tab, "Jogador selecionado:")
	local selLabel = addSub(tab, "Selecionado: nenhum")
	local tpBtn = addButton(tab, "Teleport p/ selecionado")
	tpBtn.MouseButton1Click:Connect(function()
		if not selectedTarget then tpBtn.Text = "Escolhe um jogador ↓" task.wait(1) tpBtn.Text = "Teleport p/ selecionado" return end
		if not teleportToPlayer(selectedTarget) then
			tpBtn.Text = "Não consegui (alvo sem personagem)" task.wait(1.5) tpBtn.Text = "Teleport p/ selecionado"
		end
	end)
	local specBtn, specRefresh = addToggle(tab, "Spectate", function() return state.spectate end, function()
		if not selectedTarget then return end
		setSpectate(not state.spectate, selectedTarget)
	end)
	addLabel(tab, "Grudar / Montar:")
	local headBtn = addButton(tab, "Na cabeça 👆")
	headBtn.MouseButton1Click:Connect(function()
		if selectedTarget and startAttach("head") then attachMode = "head" end
	end)
	local backBtn = addButton(tab, "Nas costas (mochila) 🎒")
	backBtn.MouseButton1Click:Connect(function()
		if selectedTarget and startAttach("back") then attachMode = "back" end
	end)
	local followBtn = addButton(tab, "Seguir")
	followBtn.MouseButton1Click:Connect(function()
		if selectedTarget and startAttach("follow") then attachMode = "follow" end
	end)
	local detachBtn = addButton(tab, "Soltar")
	detachBtn.MouseButton1Click:Connect(function() stopAttach() end)

	-- lista de jogadores (dentro da aba, rola junto)
	local listHolder = Instance.new("Frame")
	listHolder.Size = UDim2.new(1, 0, 0, 110)
	listHolder.BackgroundTransparency = 1
	listHolder.Parent = tab
	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, 0, 1, 0)
	list.BackgroundColor3 = C.bg2
	list.BackgroundTransparency = BG_TRANS
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 3
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.Parent = listHolder
	corner(list, 7)
	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 4)
	ll.Parent = list
	local lp = Instance.new("UIPadding")
	lp.PaddingTop = UDim.new(0, 4) lp.PaddingLeft = UDim.new(0, 4)
	lp.PaddingRight = UDim.new(0, 4) lp.PaddingBottom = UDim.new(0, 4)
	lp.Parent = list

	local function refreshTargetList()
		for _, ch in ipairs(list:GetChildren()) do
			if ch:IsA("TextButton") then ch:Destroy() end
		end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 28)
				b.BackgroundColor3 = C.btn
				b.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
				b.Font = Enum.Font.Gotham
				b.TextSize = 12
				b.TextColor3 = C.text
				b.Parent = list
				corner(b, 6)
				b.MouseButton1Click:Connect(function()
					if state.spectate then setSpectate(false, nil) specRefresh() end
					stopAttach()
					selectedTarget = plr
					selLabel.Text = "Selecionado: " .. plr.DisplayName
				end)
			end
		end
	end
	refreshTargetList()
	Players.PlayerAdded:Connect(refreshTargetList)
	Players.PlayerRemoving:Connect(function(plr)
		if plr == selectedTarget then
			selectedTarget = nil
			selLabel.Text = "Selecionado: nenhum"
			if state.spectate then setSpectate(false, nil) specRefresh() end
			stopAttach()
		end
		refreshTargetList()
	end)
end

-- ANIMACOES
do
	local tab = tabs["Animações"]
	addToggle(tab, "Spin", function() return state.spin end, toggleSpin)
	addSlider(tab, "Anim Speed", 1, 5, 1, function(v)
		state.animSpeed = v
		safe(function()
			for _, t in ipairs(getHumanoid():GetPlayingAnimationTracks()) do
				t:AdjustSpeed(v)
			end
		end)
	end)
	addLabel(tab, "Emotes:")
	local emoteBtn = addButton(tab, "Abrir painel de emotes 😀")
	local emotePanel = Instance.new("ScrollingFrame")
	emotePanel.Size = UDim2.new(1, 0, 0, 150)
	emotePanel.BackgroundTransparency = 1
	emotePanel.BorderSizePixel = 0
	emotePanel.ScrollBarThickness = 3
	emotePanel.AutomaticCanvasSize = Enum.AutomaticSize.Y
	emotePanel.CanvasSize = UDim2.new(0, 0, 0, 0)
	emotePanel.Visible = false
	emotePanel.Parent = tab
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0, 102, 0, 28)
	grid.CellPadding = UDim2.new(0, 4, 0, 4)
	grid.Parent = emotePanel
	for _, e in ipairs(EMOTES) do
		local name, id = e[1], e[2]
		local b = Instance.new("TextButton")
		b.BackgroundColor3 = C.btn
		b.Text = name
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.TextColor3 = C.text
		b.Parent = emotePanel
		corner(b, 6)
		b.MouseButton1Click:Connect(function() playEmote(id) end)
	end
	local stopBtn = addButton(tab, "Parar emote ⏹")
	stopBtn.Visible = false
	stopBtn.MouseButton1Click:Connect(function() stopEmote() end)
	emoteBtn.MouseButton1Click:Connect(function()
		emotePanel.Visible = not emotePanel.Visible
		stopBtn.Visible = emotePanel.Visible
		emoteBtn.Text = emotePanel.Visible and "Fechar painel de emotes" or "Abrir painel de emotes 😀"
	end)
	addLabel(tab, "Auto Piano:")
	local pianoRow = Instance.new("Frame")
	pianoRow.Size = UDim2.new(1, 0, 0, 30)
	pianoRow.BackgroundTransparency = 1
	pianoRow.Parent = tab
	local pl = Instance.new("UIListLayout")
	pl.FillDirection = Enum.FillDirection.Horizontal
	pl.Padding = UDim.new(0, 3)
	pl.Parent = pianoRow
	for _, n in ipairs({{"C", 1}, {"D", 1.122}, {"E", 1.260}, {"F", 1.335}, {"G", 1.498}, {"A", 1.682}, {"B", 1.888}}) do
		local k = Instance.new("TextButton")
		k.Size = UDim2.new(0, 28, 0, 30)
		k.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
		k.Text = n[1]
		k.Font = Enum.Font.GothamBold
		k.TextSize = 12
		k.TextColor3 = Color3.fromRGB(20, 20, 20)
		k.Parent = pianoRow
		corner(k, 5)
		k.MouseButton1Click:Connect(function() playPianoNote(n[2]) end)
	end
	local ap = addButton(tab, "Auto Play: C-E-G-C 🎹")
	ap.MouseButton1Click:Connect(function() autoPlayPiano() end)
end

-- EMPHASIS
do
	local tab = tabs["Emphasis"]
	addLabel(tab, "Tamanho (R15):")
	local scaleLabel = addSub(tab, "Escala atual: 1.00x")
	local function refreshScale()
		scaleLabel.Text = string.format("Escala atual: %.2fx", state.bodyScale)
	end
	local g = addButton(tab, "Grow (+)")
	g.MouseButton1Click:Connect(function() setBodyScale(state.bodyScale + 0.25) refreshScale() end)
	local s = addButton(tab, "Shrink (−)")
	s.MouseButton1Click:Connect(function() setBodyScale(state.bodyScale - 0.25) refreshScale() end)
	local r = addButton(tab, "Reset tamanho (1x)")
	r.MouseButton1Click:Connect(function() setBodyScale(1) refreshScale() end)
	addSub(tab, "R6 não tem BodyScale — nessas contas o botão não faz nada e não dá erro.")
end

-- MAIS
do
	local tab = tabs["Mais"]
	addLabel(tab, "Teleports rápidos:")
	local checkpoints = {
		{"Spawn", Vector3.new(0, 10, 0)},
		{"Ponto 1", Vector3.new(50, 10, 0)},
		{"Ponto 2", Vector3.new(-50, 10, 0)},
		{"Ponto 3", Vector3.new(0, 10, 50)},
	}
	for _, cp in ipairs(checkpoints) do
		local b = addButton(tab, "Teleport: " .. cp[1])
		b.MouseButton1Click:Connect(function() teleportTo(cp[2]) end)
	end
	addSlider(tab, "Gravity", 0, 300, 196, function(v)
		state.gravity = v
		workspace.Gravity = v
	end)
	addSub(tab, "Edita os Vector3 acima p/ os pontos do teu mapa.")
end

-- SOBRE
do
	local tab = tabs["Sobre"]
	addLabel(tab, "NJ GP v2.0 💀")
	addSub(tab, "Painel de testes p/ os teus jogos no Roblox Studio. Criado p/ o Jean. Use só nos teus jogos e em servidor privado. RightShift abre / fecha.")
end

-- ============================================================
-- ABRIR / FECHAR / MINIMIZAR
-- ============================================================
showTab("Início")
workspace.Gravity = 196.2

local function hidePanel()
	main.Visible = false
	floatBtn.Visible = true
end
local function showPanel()
	main.Visible = true
	floatBtn.Visible = false
end
minimizeBtn.MouseButton1Click:Connect(hidePanel)
floatBtn.MouseButton1Click:Connect(showPanel)
closeBtn.MouseButton1Click:Connect(function()
	screenGui:Destroy()
end)
UserInputService.InputBegan:Connect(function(input, gpe)
	if input.KeyCode == Enum.KeyCode.RightShift and not gpe then
		if main.Visible then hidePanel() else showPanel() end
	end
end)

-- ---------- RESPAWN: reaplica tudo que estava ligado ----------
LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(0.5)
	safe(function()
		local hum = char:WaitForChild("Humanoid")
		hum.WalkSpeed = state.walkSpeed
		hum.JumpPower = state.jumpPower
		workspace.Gravity = state.gravity
		if state.bodyScale ~= 1 then setBodyScale(state.bodyScale) end
		if state.invisible then task.wait(0.2) applyInvisible() end
		if state.spectate and selectedTarget then
			-- o loop do spectate ja cuida de voltar a camera
		end
	end)
end)

-- Flashback automatico: salva a posicao a cada 10s
task.spawn(function()
	while screenGui.Parent do
		task.wait(10)
		pcall(function()
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then flashbackPos = root.CFrame end
		end)
	end
end)

-- ---------- SEQUENCIA DE ENTRADA ----------
toast.Visible = true
playJoinSound()
print("[NJ GP] v2.0 carregado.")
task.wait(1.5)
toast.Visible = false
showPanel()
