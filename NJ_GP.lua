-- ============================================================
--  NJ GP v2.3  |  Painel de testes para os TEUS jogos
--  Mobile-first: pequeno, preto semi-transparente, vermelho.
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
--  3. Aparece a tela de carregamento "NJ GP" com @0neajx (~2.5s),
--     depois "NJ GP entrou" com um sinal alto e o painel abre
--  4. "-" esconde e mostra um botaozinho redondo "💀" perto do botao de pular
--  5. RightShift (PC) tambem abre / fecha
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local mouse = LocalPlayer:GetMouse()

-- ---------- TOKENS (design system) ----------
local C = {
	bg = Color3.fromRGB(8, 8, 10),          -- pretinho
	bg2 = Color3.fromRGB(16, 16, 20),
	btn = Color3.fromRGB(30, 30, 30),
	btnOn = Color3.fromRGB(229, 9, 20), -- vermelho (#E50914)
	text = Color3.fromRGB(255, 255, 255),
	muted = Color3.fromRGB(170, 170, 170),
	danger = Color3.fromRGB(255, 70, 70),
}
local BG_TRANS = 0.25 -- pretinho meio transparente

-- ---------- ESTADO ----------
local state = {
	fly = false, noclip = false, invisible = false, esp = false,
	spin = false, ctrlClickTP = false, selfie = false, spectate = false,
	magnet = false, hurricane = false, wallClimb = false, monster = false,
	ghost = false, robot = false, autopilot = false, horror = false,
	walkSpeed = 16, jumpPower = 50, animSpeed = 1, flySpeed = 50,
	gravity = 196.2, bodyScale = 1,
}
local flyUp = false
local flyDown = false
local selectedTarget = nil
local attachMode = nil -- nil | "head" | "back" | "follow"
local ghostTarget = nil
local ghostSaved = {} -- [instance] = transparencia original (modo fantasma)
local ghostKilled = false -- ja matei meu personagem pq o alvo morreu
local flashbackPos = nil
local savedCameraType = nil
local espHighlights = {}
local invisibleSaved = {} -- [instance] = transparencia original
local currentEmoteTrack = nil
local currentEmoteName = nil -- nome do emote tocando via PlayEmote (replicado)
local hurricaneAngles = {}
local sizeSliderSet = nil -- funcao p/ atualizar o slider de tamanho de fora
local monsterSaved = {} -- [part] = cor original (modo monstro)
local robotParts = {} -- {part=..., offset=CFrame, orig=CFrame}
local robotConn = nil
local autopilotConn = nil
local autoDir = nil -- Vector3 da direcao atual do piloto automatico
local autoDirTime = 0
local autoLastPos = nil
local autoStuckTime = 0
local mySavedDescription = nil -- HumanoidDescription original (p/ voltar ao avatar)
local horrorSound = nil -- som de terror em loop (pai = HumanoidRootPart)

-- ---------- HELPERS DE PERSONAGEM (sempre re-busca, nunca guarda morto) ----------
local function getCharacter()
	local char = LocalPlayer.Character
	if char and char.Parent then return char end
	return LocalPlayer.CharacterAdded:Wait()
end
-- versao que NAO espera: devolve nil se nao tem personagem.
-- Usar em todo caminho de DESLIGAR / limpar, p/ nao travar.
local function getCharacterNow()
	local char = LocalPlayer.Character
	if char and char.Parent then return char end
	return nil
end
local function getHumanoidNow()
	local char = getCharacterNow()
	return char and char:FindFirstChildOfClass("Humanoid") or nil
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

-- ---------- TELA DE CARREGAMENTO (tela cheia, ~2.5s) ----------
local loading = Instance.new("Frame")
loading.Name = "Loading"
loading.Size = UDim2.new(1, 0, 1, 0)
loading.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loading.BackgroundTransparency = 0
loading.BorderSizePixel = 0
loading.Visible = true
loading.Parent = screenGui

local loadSkull = Instance.new("TextLabel")
loadSkull.Size = UDim2.new(0, 120, 0, 70)
loadSkull.Position = UDim2.new(0.5, -60, 0.5, -130)
loadSkull.BackgroundTransparency = 1
loadSkull.Text = "💀"
loadSkull.Font = Enum.Font.GothamBold
loadSkull.TextSize = 56
loadSkull.TextColor3 = C.text
loadSkull.Parent = loading

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(0, 300, 0, 60)
loadTitle.Position = UDim2.new(0.5, -150, 0.5, -60)
loadTitle.BackgroundTransparency = 1
loadTitle.Text = "NJ GP"
loadTitle.Font = Enum.Font.GothamBlack
loadTitle.TextSize = 44
loadTitle.TextColor3 = C.btnOn
loadTitle.Parent = loading

local loadHandle = Instance.new("TextLabel")
loadHandle.Size = UDim2.new(0, 300, 0, 28)
loadHandle.Position = UDim2.new(0.5, -150, 0.5, 0)
loadHandle.BackgroundTransparency = 1
loadHandle.Text = "@0neajx"
loadHandle.Font = Enum.Font.GothamBold
loadHandle.TextSize = 18
loadHandle.TextColor3 = C.text
loadHandle.Parent = loading

local loadBarBg = Instance.new("Frame")
loadBarBg.Size = UDim2.new(0, 220, 0, 10)
loadBarBg.Position = UDim2.new(0.5, -110, 0.5, 44)
loadBarBg.BackgroundColor3 = C.btn
loadBarBg.BorderSizePixel = 0
loadBarBg.Parent = loading
corner(loadBarBg, 5)
local loadFill = Instance.new("Frame")
loadFill.Size = UDim2.new(0, 0, 1, 0)
loadFill.BackgroundColor3 = C.btnOn
loadFill.BorderSizePixel = 0
loadFill.Parent = loadBarBg
corner(loadFill, 5)

local loadingLabel = Instance.new("TextLabel")
loadingLabel.Size = UDim2.new(0, 300, 0, 22)
loadingLabel.Position = UDim2.new(0.5, -150, 0.5, 62)
loadingLabel.BackgroundTransparency = 1
loadingLabel.Text = "Carregando..."
loadingLabel.Font = Enum.Font.Gotham
loadingLabel.TextSize = 14
loadingLabel.TextColor3 = C.muted
loadingLabel.Parent = loading

-- som ALTO de entrada: sinal de "ligou" (stinger de terror, som
-- publico do Roblox; se o jogo mutar o asset, so nao toca — pcall)
local function playStartupSound()
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://6754147732" -- Horror Jumpscare
		s.Volume = 3
		s.PlaybackSpeed = 1
		s.Parent = PlayerGui
		s:Play()
		task.delay(3, function() pcall(function() s:Destroy() end) end)
	end)
	-- reforco: som interno do Roblox, sempre disponivel
	pcall(function()
		local s2 = Instance.new("Sound")
		s2.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
		s2.Volume = 0.6
		s2.PlaybackSpeed = 2
		s2.Parent = PlayerGui
		s2:Play()
		task.delay(2, function() pcall(function() s2:Destroy() end) end)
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
title.Text = "💀 NJ GP  v2.3"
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
floatBtn.Size = UDim2.new(0, 48, 0, 48)
-- canto inferior direito, logo ACIMA do botao de pular (que fica
-- embaixo, na direita): nao cobre o pular nem o joystick (esquerda).
floatBtn.Position = UDim2.new(1, -118, 1, -228)
floatBtn.BackgroundColor3 = C.bg
floatBtn.BackgroundTransparency = BG_TRANS
floatBtn.Text = "💀"
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 26
floatBtn.TextColor3 = C.text
floatBtn.Visible = false
floatBtn.Parent = screenGui
corner(floatBtn, 24)
stroke(floatBtn, C.btnOn, 2.5)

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

local tabNames = {"Início", "Personagem", "Alvo", "Animações", "Ênfase", "Mais", "Sobre"}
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
-- decimals: 0 = inteiro, 2 = duas casas (ex: tamanho 0.5x-3x)
-- Devolve (holder, setValue): setValue(v) move o knob e o texto sem
-- disparar onChange (usado pelos botoes de preset e pelo Monstro).
local function addSlider(parent, label, minV, maxV, default, onChange, decimals)
	decimals = decimals or 0
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 42)
	holder.BackgroundTransparency = 1
	holder.Parent = parent
	local lab = Instance.new("TextLabel")
	lab.Size = UDim2.new(1, 0, 0, 16)
	lab.BackgroundTransparency = 1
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
	local function fmt(v)
		if decimals > 0 then return string.format("%." .. decimals .. "f", v) end
		return tostring(math.floor(v))
	end
	local function setValue(v)
		v = math.clamp(v, minV, maxV)
		local a = (v - minV) / (maxV - minV)
		knob.Position = UDim2.new(a, -9, 0.5, -9)
		lab.Text = label .. ": " .. fmt(v)
		return v
	end
	setValue(default)
	local dragging = false
	local function updateFromX(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local raw = minV + a * (maxV - minV)
		local v
		if decimals > 0 then
			local mult = 10 ^ decimals
			v = math.floor(raw * mult + 0.5) / mult
		else
			v = math.floor(raw)
		end
		setValue(v)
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
	return holder, setValue
end

-- ============================================================
-- FUNCOES (todas com pcall / re-busca do personagem)
-- ============================================================
local flyConn, noclipConn, spinConn, selfieConn, spectateConn
local attachConn, magnetConn, hurricaneConn, climbConn, ghostConn
local teleportTo -- declarada antes, usada pelo CtrlClickTP
local setGhost -- declarada antes, usada pelo startAttach (grudar desliga o fantasma)

local function setWalkSpeed(v)
	state.walkSpeed = v
	safe(function() getHumanoid().WalkSpeed = v end)
end
local function setJumpPower(v)
	state.jumpPower = v
	safe(function() getHumanoid().JumpPower = v end)
end

-- FLY (teclado + joystick do celular: Humanoid.MoveDirection)
-- startFlyPhysics() cria BodyVelocity/BodyGyro e o loop. Separado do
-- toggle p/ poder reaplicar no respawn: o personagem novo nao tem
-- BodyVelocity, e o loop sozinho nao recriava.
local function startFlyPhysics()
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
	end)
	if flyConn then flyConn:Disconnect() end
	flyConn = RunService.RenderStepped:Connect(function()
		if not state.fly then return end
		local char = getCharacterNow()
		if not char then return end
		local r2 = char:FindFirstChild("HumanoidRootPart")
		if not r2 then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		-- joystick do celular / WASD: MoveDirection ja vem no espaco do mundo
		local move = Vector3.new(0, 0, 0)
		local hum2 = char:FindFirstChildOfClass("Humanoid")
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
end
local function stopFlyPhysics()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	-- sem esperar personagem: se morreu, o BodyVelocity ja foi com ele
	local char = getCharacterNow()
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
	if root then
		local bv = root:FindFirstChild("NJGP_FlyVelocity")
		if bv then bv:Destroy() end
		local bg = root:FindFirstChild("NJGP_FlyGyro")
		if bg then bg:Destroy() end
	end
end
local function toggleFly()
	state.fly = not state.fly
	if state.fly then
		startFlyPhysics()
	else
		stopFlyPhysics()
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
		local char = getCharacterNow()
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

-- SONS DE TERROR (loop no personagem, os outros escutam)
-- O som fica dentro do HumanoidRootPart do TEU personagem: como o
-- personagem e replicado pro servidor, quem esta perto escuta o som
-- vindo de ti. Funciona melhor nos teus jogos; em jogo de fora o
-- servidor pode mutar o asset ou limitar o alcance do som.
-- ID: "Scary Ambience" (1835337424), som de terror publico do Roblox,
-- citado em varias listas de IDs de terror. Se o asset estiver mutado
-- ou indisponivel naquele jogo, o som so nao toca (pcall, sem erro).
local HORROR_SOUND_ID = "rbxassetid://1835337424"
local function stopHorrorSound()
	if horrorSound then
		pcall(function() horrorSound:Stop() horrorSound:Destroy() end)
		horrorSound = nil
	end
	-- limpa qualquer som velho que tenha ficado no personagem atual
	local char = getCharacterNow()
	if char then
		local r = char:FindFirstChild("HumanoidRootPart")
		if r then
			local old = r:FindFirstChild("NJGP_Horror")
			if old then pcall(function() old:Destroy() end) end
		end
	end
end
local function startHorrorSound()
	stopHorrorSound()
	safe(function()
		local root = getRoot()
		local s = Instance.new("Sound")
		s.Name = "NJGP_Horror"
		s.SoundId = HORROR_SOUND_ID
		s.Volume = 5
		s.Looped = true
		s.RollOffMinDistance = 5
		s.RollOffMaxDistance = 60
		s.Parent = root
		s:Play()
		horrorSound = s
	end)
end
local function toggleHorror()
	state.horror = not state.horror
	if state.horror then startHorrorSound() else stopHorrorSound() end
	return state.horror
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
-- Faz em 2 camadas: (1) os NumberValues BodyHeightScale etc. do
-- Humanoid — esses replicam p/ o servidor e os outros jogadores veem;
-- (2) HumanoidDescription (HeightScale/WidthScale/DepthScale/HeadScale)
-- aplicada via ApplyDescription, que e o caminho oficial do servidor.
-- Limite honesto: alguns jogos resetam a escala no servidor (script
-- do jogo), ai nenhum painel consegue segurar o tamanho — nao e
-- garantido em todo jogo.
local function setBodyScale(scale)
	state.bodyScale = math.clamp(scale, 0.5, 3)
	local s = state.bodyScale
	-- 1) ScaleTo: metodo OFICIAL do Roblox p/ escalar o personagem
	-- inteiro (Model:ScaleTo). Funciona R6 E R15, e e o mais
	-- confiavel — era o que faltava na v2.1 (so BodyScale nao
	-- segura em R6 e em jogo que recria o personagem).
	safe(function()
		local char = getCharacterNow()
		if char then pcall(function() char:ScaleTo(s) end) end
	end)
	-- 2) BodyScale + HumanoidDescription (R15): os NumberValues
	-- BodyHeightScale etc. replicam p/ o servidor e os outros
	-- jogadores veem o tamanho mudar.
	safe(function()
		local hum = getHumanoidNow()
		if not hum then return end
		if hum.RigType ~= Enum.HumanoidRigType.R15 then return end
		for _, name in ipairs({"BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale"}) do
			local v = hum:FindFirstChild(name)
			if v then v.Value = s end
		end
		pcall(function()
			local desc = hum:GetAppliedDescription()
			desc.HeightScale = s
			desc.WidthScale = s
			desc.DepthScale = s
			desc.HeadScale = s
			hum:ApplyDescription(desc)
		end)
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
	safe(function()
		local hum = getHumanoidNow()
		if hum then cam.CameraSubject = hum end
	end)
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
	if state.ghost then setGhost(false) end -- grudar desliga o fantasma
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
-- v2.1: antes o personagem so subia e travava na parede.
-- Agora: ao encostar na parede, ele GRUDA nela, sobe um pouco e
-- depois ANDA NA PAREDE (se move ao longo da superficie). A camera
-- inclina/muda como se estivesse na parede. Quando sai da parede
-- (ou desliga), tudo volta ao normal e a gravidade continua normal.
local wallState = {onWall = false, normal = nil, lastHit = 0, noHitTime = 0, climbed = 0}
local wallSavedCameraType = nil
local function exitWall()
	if not wallState.onWall then return end
	wallState.onWall = false
	wallState.normal = nil
	wallState.climbed = 0
	wallState.noHitTime = 0
	local cam = workspace.CurrentCamera
	if cam and wallSavedCameraType then
		cam.CameraType = wallSavedCameraType
		wallSavedCameraType = nil
	end
	safe(function()
		local root = getRoot()
		-- volta o personagem em pe (olhando p/ frente, sem tilt)
		local pos = root.CFrame.Position
		root.CFrame = CFrame.new(pos, pos + Vector3.new(0, 0, -1))
	end)
end
local function toggleWallClimb()
	state.wallClimb = not state.wallClimb
	if state.wallClimb then
		wallState = {onWall = false, normal = nil, lastHit = 0, noHitTime = 0, climbed = 0}
		if climbConn then climbConn:Disconnect() end
		climbConn = RunService.RenderStepped:Connect(function(dt)
			if not state.wallClimb then return end
			safe(function()
				local root = getRoot()
				local hum = getHumanoid()
				local cam = workspace.CurrentCamera
				local params = RaycastParams.new()
				params.FilterDescendantsInstances = {LocalPlayer.Character}
				params.FilterType = Enum.RaycastFilterType.Exclude
				-- direcao que o jogador quer ir (joystick / WASD)
				local moveDir = hum.MoveDirection
				if moveDir.Magnitude < 0.1 and cam then
					moveDir = cam.CFrame.LookVector
					moveDir = Vector3.new(moveDir.X, 0, moveDir.Z)
					if moveDir.Magnitude > 0.1 then moveDir = moveDir.Unit end
				end
				local hit = nil
				if moveDir.Magnitude > 0.1 then
					hit = workspace:Raycast(root.Position, moveDir * 4, params)
				end
				if hit and hit.Normal then
					local normal = hit.Normal
					if not wallState.onWall then
						-- encostou: gruda na parede
						wallState.onWall = true
						wallState.normal = normal
						wallState.climbed = 0
						wallState.noHitTime = 0
						if cam and not wallSavedCameraType then
							wallSavedCameraType = cam.CameraType
							cam.CameraType = Enum.CameraType.Scriptable
						end
					end
					wallState.noHitTime = 0
					wallState.normal = normal
					-- 1) sobe um pouco (ate 3 studs) enquanto empurra a parede
					local up = 0
					local intoWall = moveDir:Dot(normal * -1)
					if wallState.climbed < 3 and intoWall > 0.2 then
						up = 6 * dt
						wallState.climbed = wallState.climbed + up
					end
					-- 2) anda AO LONGO da parede: projeta o movimento no plano da parede
					local along = moveDir - normal * moveDir:Dot(normal)
					if along.Magnitude > 0.1 then along = along.Unit end
					local speed = math.max(hum.WalkSpeed, 16)
					local newPos = root.Position + Vector3.new(0, up, 0) + along * speed * dt
					-- 3) gruda na superficie: 2.2 studs p/ fora da parede
					local surf = hit.Position + normal * 2.2
					newPos = Vector3.new(surf.X, newPos.Y, surf.Z)
					-- de costas p/ parede, olhando p/ fora (como Homem-Aranha)
					root.CFrame = CFrame.new(newPos, newPos - normal)
					-- 4) camera inclinada: sai da parede olhando p/ ti
					if cam then
						local camPos = newPos + normal * 9 + Vector3.new(0, 3, 0)
						cam.CFrame = CFrame.new(camPos, newPos)
					end
				else
					-- sem parede na frente
					if wallState.onWall then
						wallState.noHitTime = wallState.noHitTime + dt
						if wallState.noHitTime > 0.3 then
							exitWall()
						end
					end
				end
			end)
		end)
	else
		if climbConn then climbConn:Disconnect() climbConn = nil end
		exitWall()
	end
	return state.wallClimb
end

-- ---------- MAGNET / PUXAR COISAS SOLTAS (nunca personagem) ----------
-- v2.1: reescrito. Antes varria o workspace todo a cada tick e um
-- erro numa parte matava o tick inteiro. Agora: lista as partes uma
-- vez por segundo (cache), cada parte em pcall separado, forca maior
-- e por perto puxa com CFrame tambem. Limite honesto: o cliente so
-- consegue mover parte que ele tem posse de rede (network ownership)
-- — nos TEUS jogos tu controla isso (ou as partes ja sao tuas), em
-- jogo dos outros o servidor pode ignorar e a parte volta.
local magnetPartsCache = {}
local magnetCacheTime = 0
local function collectLooseParts(maxDist, rootPos)
	local nowT = os.clock()
	if nowT - magnetCacheTime > 1 or #magnetPartsCache == 0 then
		magnetCacheTime = nowT
		magnetPartsCache = {}
		for _, part in ipairs(workspace:GetDescendants()) do
			if part:IsA("BasePart") and not part.Anchored
				and not part:IsDescendantOf(LocalPlayer.Character) then
				table.insert(magnetPartsCache, part)
			end
		end
	end
	return magnetPartsCache
end
local function toggleMagnet()
	state.magnet = not state.magnet
	if state.magnet then
		magnetPartsCache = {}
		magnetCacheTime = 0
		if magnetConn then magnetConn:Disconnect() end
		magnetConn = RunService.Heartbeat:Connect(function()
			if not state.magnet then return end
			local char = getCharacterNow()
			if not char then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then return end
			for _, part in ipairs(collectLooseParts(25, root.Position)) do
				pcall(function()
					if not part.Parent then return end
					local d = (part.Position - root.Position).Magnitude
					if d < 25 and d > 2 then
						local dir = (root.Position - part.Position).Unit
						part.AssemblyLinearVelocity = dir * 40
						-- bem perto: puxa direto (nao deixa escapar)
						if d < 5 then
							part.CFrame = CFrame.new(part.Position + dir * 0.5)
						end
					end
				end)
			end
		end)
	else
		if magnetConn then magnetConn:Disconnect() magnetConn = nil end
		magnetPartsCache = {}
	end
	return state.magnet
end

-- ---------- FURACAO ----------
-- v2.1: gira as partes soltas ao redor de ti com velocidade
-- tangencial + puxada p/ dentro. Limpa tudo ao desligar.
local function toggleHurricane()
	state.hurricane = not state.hurricane
	if state.hurricane then
		hurricaneAngles = {}
		magnetPartsCache = {}
		magnetCacheTime = 0
		if hurricaneConn then hurricaneConn:Disconnect() end
		hurricaneConn = RunService.RenderStepped:Connect(function(dt)
			if not state.hurricane then return end
			local char = getCharacterNow()
			if not char then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then return end
			local center = root.Position
			for _, part in ipairs(collectLooseParts(25, center)) do
				pcall(function()
					if not part.Parent then hurricaneAngles[part] = nil return end
					local d = (part.Position - center).Magnitude
					if d < 25 then
						local a = (hurricaneAngles[part] or 0) + dt * 3
						hurricaneAngles[part] = a
						local r = 8
						local pos = center + Vector3.new(math.cos(a) * r, 3 + math.sin(a * 2) * 1.5, math.sin(a) * r)
						part.CFrame = CFrame.new(pos)
						part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					end
				end)
			end
		end)
	else
		if hurricaneConn then hurricaneConn:Disconnect() hurricaneConn = nil end
		for part, _ in pairs(hurricaneAngles) do
			pcall(function() part.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
		end
		hurricaneAngles = {}
		magnetPartsCache = {}
	end
	return state.hurricane
end

-- ---------- MONSTRO ----------
-- v2.1: antes so mudava a escala e ninguem via. Agora: efeito de
-- transformacao (som + cresce aos poucos), corpo PRETO, tamanho
-- via BodyScale + HumanoidDescription (mesmo do slider de tamanho)
-- — isso replica p/ o servidor e os outros jogadores veem o monstro.
-- Nao agarra / nao joga outros jogadores.
local function playTransformSound()
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
		s.Volume = 0.8
		s.PlaybackSpeed = 0.5
		s.Parent = PlayerGui
		s:Play()
		task.delay(2, function() pcall(function() s:Destroy() end) end)
	end)
end
local function growTo(targetScale)
	task.spawn(function()
		local from = state.bodyScale
		for i = 1, 10 do
			if not state.monster and targetScale > 1 then return end
			if state.monster and targetScale <= 1 then return end
			setBodyScale(from + (targetScale - from) * i / 10)
			if sizeSliderSet then sizeSliderSet(state.bodyScale) end
			task.wait(0.1)
		end
		setBodyScale(targetScale)
		if sizeSliderSet then sizeSliderSet(targetScale) end
	end)
end
local function toggleMonster()
	state.monster = not state.monster
	if state.monster then
		playTransformSound()
		growTo(2.5)
		setWalkSpeed(32)
		setJumpPower(120)
		-- corpo preto assustador (salva a cor original p/ voltar)
		safe(function()
			local char = getCharacter()
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					if monsterSaved[part] == nil then monsterSaved[part] = part.Color3 end
					pcall(function() part.Color3 = Color3.fromRGB(10, 10, 12) end)
					pcall(function() part.BrickColor = BrickColor.new("Really black") end)
				end
			end
		end)
	else
		growTo(1)
		setWalkSpeed(16)
		setJumpPower(50)
		for inst, col in pairs(monsterSaved) do
			pcall(function() inst.Color3 = col end)
		end
		monsterSaved = {}
	end
	return state.monster
end

-- ---------- FANTASMA / POSSUIR (Target) ----------
-- Entra DENTRO do alvo, meio transparente, e fica grudado nele.
-- Se o alvo morre, tu morre junto; quando ele respawna, tu respawna
-- junto e continua grudado. SO para quando apertar o botao de novo.
-- Nunca para sozinho. Outros jogadores VEEM o fantasma (transparencia
-- e posicao sao do teu proprio personagem, entao replicam p/ o servidor).
local function applyGhostTransparency()
	local char = getCharacterNow()
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if ghostSaved[part] == nil then ghostSaved[part] = part.Transparency end
			part.Transparency = 0.5
		elseif part:IsA("Decal") or part:IsA("Texture") then
			if ghostSaved[part] == nil then ghostSaved[part] = part.Transparency end
			part.Transparency = 0.5
		end
	end
end
local function restoreGhostTransparency()
	for inst, t in pairs(ghostSaved) do
		pcall(function() inst.Transparency = t end)
	end
	ghostSaved = {}
end
local function startGhostLoop()
	if ghostConn then ghostConn:Disconnect() end
	ghostConn = RunService.RenderStepped:Connect(function()
		if not state.ghost then return end
		local target = ghostTarget
		if not target then return end -- alvo saiu: fica esperando, nao desliga
		local myChar = getCharacterNow()
		if not myChar then return end
		local myRoot = myChar:FindFirstChild("HumanoidRootPart")
		local myHum = myChar:FindFirstChildOfClass("Humanoid")
		if not myRoot or not myHum or myHum.Health <= 0 then return end
		if isAlive(target) then
			ghostKilled = false
			safe(function()
				local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
				if tRoot then
					-- dentro do alvo, na mesma posicao
					myRoot.CFrame = tRoot.CFrame
				end
			end)
		else
			-- alvo morreu: morre junto (uma vez so)
			if not ghostKilled then
				ghostKilled = true
				safe(function() myHum.Health = 0 end)
			end
			-- fica no loop: quando o alvo respawnar, tu ja respawnou
			-- junto (CharacterAdded reaplica o fantasma) e gruda de novo
		end
	end)
end
setGhost = function(on, targetPlayer)
	if on then
		if not targetPlayer then return false end
		stopAttach() -- fantasma e grudar nao podem brigar pelo root
		state.ghost = true
		ghostTarget = targetPlayer
		ghostKilled = false
		applyGhostTransparency()
		startGhostLoop()
		return true
	end
	state.ghost = false
	ghostTarget = nil
	ghostKilled = false
	if ghostConn then ghostConn:Disconnect() ghostConn = nil end
	restoreGhostTransparency()
	-- sai de dentro do alvo: da um passinho p/ fora (sem esperar personagem)
	local char = getCharacterNow()
	if char then
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then root.CFrame = root.CFrame + Vector3.new(0, 0, 3) end
	end
	return false
end

-- ---------- JOGADOR MAIS PROXIMO (usado por clone, robo e piloto) ----------
local function findNearestPlayer()
	local myChar = getCharacterNow()
	if not myChar then return nil end
	local myRoot = myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end
	local best, bestD = nil, math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and isAlive(plr) then
			local r = plr.Character:FindFirstChild("HumanoidRootPart")
			if r then
				local d = (r.Position - myRoot.Position).Magnitude
				if d < bestD then bestD = d best = plr end
			end
		end
	end
	return best
end

-- ---------- CLONE DE AVATAR ----------
-- Copia o avatar do jogador mais proximo (HumanoidDescription:
-- roupa, rosto, cabelo, acessorios e animacoes) p/ o teu Humanoid.
-- ApplyDescription no teu proprio personagem replica p/ o servidor,
-- entao os outros jogadores te veem igual a ele. Salva a tua
-- descricao antes p/ poder voltar. So no teu jogo / servidor privado.
local function cloneAvatar()
	local target = findNearestPlayer()
	if not target then return false end
	local ok = pcall(function()
		local hum = getHumanoid()
		local targetHum = target.Character:FindFirstChildOfClass("Humanoid")
		if not targetHum then error("alvo sem humanoid") end
		if not mySavedDescription then
			mySavedDescription = hum:GetAppliedDescription()
		end
		local desc = targetHum:GetAppliedDescription()
		hum:ApplyDescription(desc)
	end)
	return ok
end
local function restoreAvatar()
	if not mySavedDescription then return false end
	local ok = pcall(function()
		getHumanoid():ApplyDescription(mySavedDescription)
	end)
	if ok then mySavedDescription = nil end
	return ok
end

-- ---------- ROBO GIGANTE ----------
-- Puxa ate 12 partes soltas do mapa e gruda elas em volta de ti
-- como armadura (anel de placas ao redor do corpo). Tu controla o
-- robo andando normal. "Desmontar" devolve as partes p/ o lugar
-- onde estavam e limpa tudo.
local ROBOT_OFFSETS = {
	CFrame.new(0, 2.6, 0), CFrame.new(-1.8, 1.5, 0), CFrame.new(1.8, 1.5, 0),
	CFrame.new(-1.8, 0.5, 0), CFrame.new(1.8, 0.5, 0), CFrame.new(0, 1.5, -1.8),
	CFrame.new(0, 1.5, 1.8), CFrame.new(-1.2, 2.6, -1.2), CFrame.new(1.2, 2.6, 1.2),
	CFrame.new(-1.2, -0.5, 0), CFrame.new(1.2, -0.5, 0), CFrame.new(0, 0.5, -2.2),
}
local function toggleRobot()
	state.robot = not state.robot
	if state.robot then
		robotParts = {}
		local myChar = getCharacterNow()
		if not myChar then state.robot = false return false end
		local myRoot = myChar:FindFirstChild("HumanoidRootPart")
		if not myRoot then state.robot = false return false end
		local cands = {}
		for _, part in ipairs(workspace:GetDescendants()) do
			if part:IsA("BasePart") and not part.Anchored
				and not part:IsDescendantOf(LocalPlayer.Character) then
				table.insert(cands, part)
			end
		end
		table.sort(cands, function(a, b)
			return (a.Position - myRoot.Position).Magnitude < (b.Position - myRoot.Position).Magnitude
		end)
		for i = 1, math.min(12, #cands) do
			local part = cands[i]
			table.insert(robotParts, {part = part, offset = ROBOT_OFFSETS[i], orig = part.CFrame})
		end
		if robotConn then robotConn:Disconnect() end
		robotConn = RunService.RenderStepped:Connect(function()
			if not state.robot then return end
			local char = getCharacterNow()
			if not char then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then return end
			for _, e in ipairs(robotParts) do
				pcall(function()
					if e.part.Parent then e.part.CFrame = root.CFrame * e.offset end
				end)
			end
		end)
		return #robotParts > 0
	end
	if robotConn then robotConn:Disconnect() robotConn = nil end
	for _, e in ipairs(robotParts) do
		pcall(function()
			e.part.CFrame = e.orig
			e.part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end)
	end
	robotParts = {}
	return true
end

-- ---------- PILOTO AUTOMATICO / MODO IA (so nos teus jogos) ----------
-- Anda sozinho com PathfindingService: calcula um caminho ate o
-- jogador mais perto (desvia de paredes sozinho, sem ficar preso)
-- e anda waypoint por waypoint. Sem ninguem por perto, vagueia
-- pelo mapa. Se o pathfinding falhar, cai p/ Humanoid:MoveTo
-- direto. Desligou, o loop morre na hora e tu controla normal.
-- POR QUE A v2.1 NAO FUNCIONAVA: o MoveTo era chamado todo frame
-- (o Humanoid reiniciava o caminho sem parar), o alvo a menos de
-- 4 studs fazia ele vaguear p/ longe, e alvo a mais de 30 studs
-- era ignorado — ele vagueava em vez de ir ate o amigo.
-- LIMITE: isso NAO e um auto-farm de Blox Fruits nem joga nenhum
-- jogo por ti — e so seguir/vaguear. Nenhum script generico sabe
-- jogar um jogo especifico.
local autopilotToken = 0
local function autopilotComputePath(fromPos, goalPos)
	local ok, path = pcall(function()
		return PathfindingService:CreatePath({
			AgentRadius = 2, AgentHeight = 5,
			AgentCanJump = true, AgentCanClimb = false,
		})
	end)
	if not ok or not path then return nil end
	local ok2 = pcall(function() path:ComputeAsync(fromPos, goalPos) end)
	if not ok2 then return nil end
	if path.Status ~= Enum.PathStatus.Success then return nil end
	local ok3, wps = pcall(function() return path:GetWaypoints() end)
	if not ok3 or not wps or #wps == 0 then return nil end
	return wps
end
local function toggleAutopilot()
	state.autopilot = not state.autopilot
	if state.autopilot then
		autopilotToken = autopilotToken + 1
		local myToken = autopilotToken
		task.spawn(function()
			local autoTarget = nil
			local autoTargetTime = -10
			local clock = 0 -- tempo acumulado (funciona no Roblox e no mock)
			local wanderGoal = nil
			local lastPos = nil
			local stuckTime = 0
			while state.autopilot and myToken == autopilotToken do
				local hum = getHumanoidNow()
				local char = getCharacterNow()
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if not hum or not root or hum.Health <= 0 then
					task.wait(0.3)
					clock = clock + 0.3
				else
					-- re-escolhe o alvo a cada 2s
					if clock - autoTargetTime > 2 then
						autoTarget = findNearestPlayer()
						autoTargetTime = clock
					end
					local goal = nil
					local stayPut = false -- ja esta perto do alvo: fica ali
					if autoTarget and isAlive(autoTarget) then
						local tRoot = autoTarget.Character:FindFirstChild("HumanoidRootPart")
						if tRoot then
							local d = (tRoot.Position - root.Position).Magnitude
							if d > 4 then
								goal = tRoot.Position
							else
								-- perto do amigo: NAO vagueia p/ longe,
								-- fica parado esperando ele andar
								stayPut = true
							end
						end
					end
					if stayPut then
						task.wait(0.3)
						clock = clock + 0.3
					elseif not goal then
						-- vagueia: ponto novo a cada 6s, quando chega,
						-- ou quando fica travado
						if not wanderGoal or (root.Position - wanderGoal).Magnitude < 3 or stuckTime > 2 then
							local angle = math.random() * math.pi * 2
							wanderGoal = root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 15
							stuckTime = 0
						end
						goal = wanderGoal
					end
					-- travado? (nao andou 0.3 stud em 2s)
					if lastPos and (root.Position - lastPos).Magnitude < 0.3 then
						stuckTime = stuckTime + 0.15
					else
						stuckTime = 0
					end
					lastPos = root.Position
					-- anda pelo caminho calculado
					local wps = autopilotComputePath(root.Position, goal)
					if wps then
						for _, wp in ipairs(wps) do
							if not state.autopilot or myToken ~= autopilotToken then break end
							hum:MoveTo(wp.Position)
							if wp.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
							local waited = 0
							while state.autopilot and myToken == autopilotToken and waited < 3 do
								local r2 = getCharacterNow()
								local root2 = r2 and r2:FindFirstChild("HumanoidRootPart")
								if not root2 then break end
								if (root2.Position - wp.Position).Magnitude < 2.5 then break end
								task.wait(0.15)
								waited = waited + 0.15
								clock = clock + 0.15
							end
						end
					else
						-- pathfinding falhou: anda direto (fallback)
						hum:MoveTo(goal)
						task.wait(0.5)
						clock = clock + 0.5
					end
					task.wait(0.1)
					clock = clock + 0.1
				end
			end
		end)
	else
		-- desliga: mata o loop (token) e para o personagem onde esta
		autopilotToken = autopilotToken + 1
		safe(function()
			local hum = getHumanoidNow()
			local char = getCharacterNow()
			if hum and char then
				local root = char:FindFirstChild("HumanoidRootPart")
				if root then hum:MoveTo(root.Position) end
			end
		end)
	end
	return state.autopilot
end

-- ---------- EMOTES ----------
-- Como parar: se tocou via track local, Stop(). Se tocou via
-- Humanoid:PlayEmote (o caminho oficial, que os outros jogadores
-- VEEM), o emote curto termina sozinho; o de danca (loop) para
-- quando tocar outro emote ou apertar "Parar emote" (que forca
-- a troca p/ um emote curto e para o track).
local function stopEmote()
	if currentEmoteTrack then
		pcall(function() currentEmoteTrack:Stop() end)
		currentEmoteTrack = nil
	end
	if currentEmoteName then
		-- troca p/ um emote curto p/ cortar o loop da danca
		pcall(function() getHumanoid():PlayEmote("wave") end)
		pcall(function()
			local hum = getHumanoid()
			for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
				if t.Animation and t.Animation.AnimationId == "rbxassetid://507770239" then
					t:Stop()
				end
			end
		end)
		currentEmoteName = nil
	end
end
-- name: nome oficial do emote (p/ PlayEmote, que replica p/ os outros
-- jogadores). id: animation id p/ tocar local caso o PlayEmote falhe.
local function playEmote(name, animationId)
	stopEmote()
	-- 1) caminho oficial: replica p/ o servidor, todo mundo ve
	local ok = pcall(function()
		local hum = getHumanoid()
		hum:PlayEmote(name)
	end)
	if ok then
		currentEmoteName = name
		return
	end
	-- 2) fallback local: carrega a animacao direto (so tu ve)
	currentEmoteName = nil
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
-- IDs conferidos no Animate oficial do Roblox (content/avatar):
-- o set gratis padrao do Roblox sao SO 7 emotes: wave, point, dance,
-- dance2, dance3, laugh e cheer. Os ids abaixo sao os do proprio
-- script Animate do Roblox — os da v2.0 estavam errados (Dance estava
-- com o id do Cheer, Laugh com o id do Dance, etc.). As variantes
-- "Dance (alt)" sao as outras animacoes de danca do mesmo script.
local EMOTES = {
	{"Acenar", "wave", "rbxassetid://507770239"},
	{"Dançar", "dance", "rbxassetid://507771019"},
	{"Dançar 2", "dance2", "rbxassetid://507776043"},
	{"Dançar 3", "dance3", "rbxassetid://507777268"},
	{"Comemorar", "cheer", "rbxassetid://507770677"},
	{"Rir", "laugh", "rbxassetid://507770818"},
	{"Apontar", "point", "rbxassetid://507770453"},
	{"Dançar (alt 1)", "dance", "rbxassetid://507771955"},
	{"Dançar (alt 2)", "dance", "rbxassetid://507772104"},
	{"Dançar 2 (alt 1)", "dance2", "rbxassetid://507776720"},
	{"Dançar 2 (alt 2)", "dance2", "rbxassetid://507776879"},
	{"Dançar 3 (alt 1)", "dance3", "rbxassetid://507777451"},
	{"Dançar 3 (alt 2)", "dance3", "rbxassetid://507777623"},
}

-- ---------- AUTO PIANO ----------
local pianoSound = Instance.new("Sound")
pianoSound.Name = "NJGP_Piano"
pianoSound.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
pianoSound.Volume = 0.7
pianoSound.Parent = PlayerGui
-- nota -> velocidade de playback (tom). C=1, cada semitom ~1.059x.
local NOTE_SPEED = {
	C = 1, D = 1.122, E = 1.260, F = 1.335, G = 1.498, A = 1.682, B = 1.888,
	C2 = 2, D2 = 2.244, E2 = 2.52,
	-- oitava de baixo (G0/A0/F0 ficam abaixo do C)
	G0 = 0.749, A0 = 0.841, F0 = 0.794,
}
local function playPianoNote(speed)
	pcall(function()
		pianoSound.PlaybackSpeed = speed
		pianoSound:Play()
	end)
end
local function playPianoNoteName(name)
	local speed = NOTE_SPEED[name]
	if speed then playPianoNote(speed) end
end
-- Musicas prontas: {nota, batidas}. 1 batida = 0.45s.
local MELODIES = {
	["Parabéns 🎂"] = {
		{"G0", 0.75}, {"G0", 0.75}, {"A0", 1}, {"G0", 1}, {"C", 1}, {"B", 2},
		{"G0", 0.75}, {"G0", 0.75}, {"A0", 1}, {"G0", 1}, {"D", 1}, {"C", 2},
		{"G0", 0.75}, {"G0", 0.75}, {"G", 1}, {"E", 1}, {"C", 1}, {"B", 1}, {"A0", 2},
		{"F", 0.75}, {"F", 0.75}, {"E", 1}, {"C", 1}, {"D", 1}, {"C", 2},
	},
	["Ode à Alegria 🎻"] = {
		{"E", 1}, {"E", 1}, {"F", 1}, {"G", 1}, {"G", 1}, {"F", 1}, {"E", 1}, {"D", 1},
		{"C", 1}, {"C", 1}, {"D", 1}, {"E", 1}, {"E", 1.5}, {"D", 0.5}, {"D", 2},
		{"E", 1}, {"E", 1}, {"F", 1}, {"G", 1}, {"G", 1}, {"F", 1}, {"E", 1}, {"D", 1},
		{"C", 1}, {"C", 1}, {"D", 1}, {"E", 1}, {"D", 1.5}, {"C", 0.5}, {"C", 2},
	},
	["Brilha Brilha ✨"] = {
		{"C", 1}, {"C", 1}, {"G", 1}, {"G", 1}, {"A", 1}, {"A", 1}, {"G", 2},
		{"F", 1}, {"F", 1}, {"E", 1}, {"E", 1}, {"D", 1}, {"D", 1}, {"C", 2},
		{"G", 1}, {"G", 1}, {"F", 1}, {"F", 1}, {"E", 1}, {"E", 1}, {"D", 2},
		{"G", 1}, {"G", 1}, {"F", 1}, {"F", 1}, {"E", 1}, {"E", 1}, {"D", 2},
		{"C", 1}, {"C", 1}, {"G", 1}, {"G", 1}, {"A", 1}, {"A", 1}, {"G", 2},
		{"F", 1}, {"F", 1}, {"E", 1}, {"E", 1}, {"D", 1}, {"D", 1}, {"C", 2},
	},
	["Jingle Bells 🔔"] = {
		{"E", 1}, {"E", 1}, {"E", 2}, {"E", 1}, {"E", 1}, {"E", 2},
		{"E", 1}, {"G", 1}, {"C", 1.5}, {"D", 0.5}, {"E", 4},
		{"F", 1}, {"F", 1}, {"F", 1.5}, {"F", 0.5}, {"F", 1}, {"E", 1}, {"E", 1},
		{"E", 0.5}, {"E", 0.5}, {"D", 1}, {"D", 1}, {"E", 1}, {"D", 2}, {"G", 2},
	},
}
local function playMelody(name)
	local seq = MELODIES[name]
	if not seq then return false end
	task.spawn(function()
		for _, note in ipairs(seq) do
			playPianoNoteName(note[1])
			task.wait(note[2] * 0.45)
		end
	end)
	return true
end
local function autoPlayPiano()
	-- compat: o botao antigo tocava C-E-G-C; agora toca Parabens
	playMelody("Parabéns 🎂")
end

-- ============================================================
-- ABAS
-- ============================================================
-- INICIO
do
	local tab = tabs["Início"]
	addLabel(tab, "Olá, " .. LocalPlayer.DisplayName .. "!")
	addSub(tab, "Jogadores online: " .. #Players:GetPlayers() .. "  •  " .. os.date("%d/%m/%Y"))
	addToggle(tab, "Voar", function() return state.fly end, toggleFly)
	addToggle(tab, "Atravessar Paredes", function() return state.noclip end, toggleNoClip)
	addToggle(tab, "Invisível", function() return state.invisible end, toggleInvisible)
	addToggle(tab, "ESP", function() return state.esp end, toggleESP)
	addToggle(tab, "Ctrl+Clique p/ Teleportar", function() return state.ctrlClickTP end, toggleCtrlClickTP)
	addToggle(tab, "Selfie", function() return state.selfie end, toggleSelfie)
	local b = addButton(tab, "Teleportar: Spawn")
	b.MouseButton1Click:Connect(function()
		safe(function()
			local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
			if spawn then teleportTo(spawn.Position) else teleportTo(Vector3.new(0, 10, 0)) end
		end)
	end)
	local b2 = addButton(tab, "Resetar Personagem")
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
	addSlider(tab, "Velocidade", 16, 200, 16, setWalkSpeed)
	addSlider(tab, "Força do Pulo", 50, 500, 50, setJumpPower)
	addSlider(tab, "Velocidade de Voo", 10, 150, 50, function(v) state.flySpeed = v end)
	addToggle(tab, "Homem-Aranha (parede)", function() return state.wallClimb end, toggleWallClimb)
	addToggle(tab, "Magnet (puxar coisas)", function() return state.magnet end, toggleMagnet)
	addToggle(tab, "Furacão", function() return state.hurricane end, toggleHurricane)
	addToggle(tab, "Virar Monstro", function() return state.monster end, toggleMonster)
	addToggle(tab, "Robô Gigante", function() return state.robot end, toggleRobot)
	addToggle(tab, "Modo IA / Piloto Automático", function() return state.autopilot end, toggleAutopilot)
	addSub(tab, "Piloto automático: segue o jogador mais perto ou vagueia sozinho, desvia de parede. Sem voar. Não é auto-farm de nenhum jogo.")
	local b = addButton(tab, "Resetar Velocidade / Pulo")
	b.MouseButton1Click:Connect(function() setWalkSpeed(16) setJumpPower(50) end)
end

-- TARGET
do
	local tab = tabs["Alvo"]
	addLabel(tab, "Jogador selecionado:")
	local selLabel = addSub(tab, "Selecionado: nenhum")
	local tpBtn = addButton(tab, "Teleport p/ selecionado")
	tpBtn.MouseButton1Click:Connect(function()
		if not selectedTarget then tpBtn.Text = "Escolhe um jogador ↓" task.wait(1) tpBtn.Text = "Teleport p/ selecionado" return end
		if not teleportToPlayer(selectedTarget) then
			tpBtn.Text = "Não consegui (alvo sem personagem)" task.wait(1.5) tpBtn.Text = "Teleport p/ selecionado"
		end
	end)
	local specBtn, specRefresh = addToggle(tab, "Espectar", function() return state.spectate end, function()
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
	addLabel(tab, "Fantasma / Possuir:")
	local ghostBtn, ghostRefresh = addToggle(tab, "Virar Fantasma 👻", function() return state.ghost end, function()
		if state.ghost then
			setGhost(false)
		else
			if not selectedTarget then return end
			setGhost(true, selectedTarget)
		end
	end)
	addSub(tab, "Fantasma entra DENTRO do alvo e fica grudado. Se ele morre, tu morre junto; quando ele respawna, tu respawna junto. Só para quando desligar.")
	addLabel(tab, "Avatar:")
	local cloneBtn = addButton(tab, "Copiar avatar do mais próximo 👥")
	cloneBtn.MouseButton1Click:Connect(function()
		if cloneAvatar() then
			cloneBtn.Text = "Avatar copiado! ✓"
		else
			cloneBtn.Text = "Ninguém perto p/ copiar"
		end
		task.wait(1.5)
		cloneBtn.Text = "Copiar avatar do mais próximo 👥"
	end)
	local restoreBtn = addButton(tab, "Voltar ao meu avatar ↩️")
	restoreBtn.MouseButton1Click:Connect(function()
		if restoreAvatar() then
			restoreBtn.Text = "Teu avatar de volta! ✓"
		else
			restoreBtn.Text = "Tu já tá com teu avatar"
		end
		task.wait(1.5)
		restoreBtn.Text = "Voltar ao meu avatar ↩️"
	end)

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
					-- fantasma ligado e trocou de alvo: possui o novo
					if state.ghost then
						ghostTarget = plr
						ghostKilled = false
					end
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
		-- fantasma: o alvo saiu, mas o modo NAO desliga sozinho.
		-- Fica esperando (sem alvo) ate tu escolher outro jogador
		-- ou desligar no botao.
		if plr == ghostTarget then ghostTarget = nil end
		refreshTargetList()
	end)
end

-- ANIMACOES
do
	local tab = tabs["Animações"]
	addToggle(tab, "Girar", function() return state.spin end, toggleSpin)
	addSlider(tab, "Velocidade da Animação", 1, 5, 1, function(v)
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
		local label, name, id = e[1], e[2], e[3]
		local b = Instance.new("TextButton")
		b.BackgroundColor3 = C.btn
		b.Text = label
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.TextColor3 = C.text
		b.Parent = emotePanel
		corner(b, 6)
		b.MouseButton1Click:Connect(function() playEmote(name, id) end)
	end
	local stopBtn = addButton(tab, "Parar emote ⏹")
	stopBtn.Visible = false
	stopBtn.MouseButton1Click:Connect(function() stopEmote() end)
	emoteBtn.MouseButton1Click:Connect(function()
		emotePanel.Visible = not emotePanel.Visible
		stopBtn.Visible = emotePanel.Visible
		emoteBtn.Text = emotePanel.Visible and "Fechar painel de emotes" or "Abrir painel de emotes 😀"
	end)
	addLabel(tab, "Auto Piano (teclado completo):")
	local pianoRow = Instance.new("Frame")
	pianoRow.Size = UDim2.new(1, 0, 0, 30)
	pianoRow.BackgroundTransparency = 1
	pianoRow.Parent = tab
	local pl = Instance.new("UIListLayout")
	pl.FillDirection = Enum.FillDirection.Horizontal
	pl.Padding = UDim.new(0, 3)
	pl.Parent = pianoRow
	for _, n in ipairs({{"C", 1}, {"D", 1.122}, {"E", 1.260}, {"F", 1.335}, {"G", 1.498}, {"A", 1.682}, {"B", 1.888}, {"C2", 2}}) do
		local k = Instance.new("TextButton")
		k.Size = UDim2.new(0, 24, 0, 30)
		k.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
		k.Text = n[1]
		k.Font = Enum.Font.GothamBold
		k.TextSize = 11
		k.TextColor3 = Color3.fromRGB(20, 20, 20)
		k.Parent = pianoRow
		corner(k, 5)
		k.MouseButton1Click:Connect(function() playPianoNote(n[2]) end)
	end
	addLabel(tab, "Músicas prontas:")
	for melodyName, _ in pairs(MELODIES) do
		local mb = addButton(tab, "▶ " .. melodyName)
		mb.MouseButton1Click:Connect(function() playMelody(melodyName) end)
	end
	local ap = addButton(tab, "Tocar Sozinho: Parabéns 🎹")
	ap.MouseButton1Click:Connect(function() autoPlayPiano() end)
end

-- EMPHASIS
do
	local tab = tabs["Ênfase"]
	addLabel(tab, "Tamanho — todo mundo vê:")
	local scaleLabel = addSub(tab, "Tamanho atual: 1.00x")
	local function refreshScale()
		scaleLabel.Text = string.format("Tamanho atual: %.2fx", state.bodyScale)
	end
	-- Slider 0.5x a 3.0x: muda BodyScale do teu personagem, que replica
	-- p/ o servidor — os outros jogadores veem o tamanho mudar.
	local _, setSizeSlider = addSlider(tab, "Tamanho", 0.5, 3.0, 1, function(v)
		setBodyScale(v)
		refreshScale()
	end, 2)
	sizeSliderSet = setSizeSlider
	local small = addButton(tab, "Pequeno 0.5x")
	small.MouseButton1Click:Connect(function()
		setBodyScale(0.5) if sizeSliderSet then sizeSliderSet(0.5) end refreshScale()
	end)
	local normal = addButton(tab, "Normal 1x")
	normal.MouseButton1Click:Connect(function()
		setBodyScale(1) if sizeSliderSet then sizeSliderSet(1) end refreshScale()
	end)
	local giant = addButton(tab, "Gigante 3x")
	giant.MouseButton1Click:Connect(function()
		setBodyScale(3) if sizeSliderSet then sizeSliderSet(3) end refreshScale()
	end)
	local g = addButton(tab, "Crescer (+)")
	g.MouseButton1Click:Connect(function()
		setBodyScale(state.bodyScale + 0.25)
		if sizeSliderSet then sizeSliderSet(state.bodyScale) end refreshScale()
	end)
	local s = addButton(tab, "Encolher (−)")
	s.MouseButton1Click:Connect(function()
		setBodyScale(state.bodyScale - 0.25)
		if sizeSliderSet then sizeSliderSet(state.bodyScale) end refreshScale()
	end)
	local r = addButton(tab, "Reset tamanho (1x)")
	r.MouseButton1Click:Connect(function()
		setBodyScale(1)
		if sizeSliderSet then sizeSliderSet(1) end refreshScale()
	end)
	addSub(tab, "Usa o ScaleTo oficial do Roblox (R6 e R15). Se o jogo resetar o tamanho no servidor, nenhum painel segura.")
end

-- MAIS
do
	local tab = tabs["Mais"]
	addLabel(tab, "Teletransportes rápidos:")
	local checkpoints = {
		{"Spawn", Vector3.new(0, 10, 0)},
		{"Ponto 1", Vector3.new(50, 10, 0)},
		{"Ponto 2", Vector3.new(-50, 10, 0)},
		{"Ponto 3", Vector3.new(0, 10, 50)},
	}
	for _, cp in ipairs(checkpoints) do
		local b = addButton(tab, "Teleportar: " .. cp[1])
		b.MouseButton1Click:Connect(function() teleportTo(cp[2]) end)
	end
	addSlider(tab, "Gravidade", 0, 300, 196, function(v)
		state.gravity = v
		workspace.Gravity = v
	end)
	addLabel(tab, "Sons de terror:")
	addToggle(tab, "Sons de Terror", function() return state.horror end, toggleHorror)
	addSub(tab, "Toca um som de terror em loop no teu personagem — os outros jogadores perto de ti escutam. Desliga p/ parar o som. Funciona melhor nos teus jogos.")
	addSub(tab, "Edita os Vector3 acima p/ os pontos do teu mapa.")
end

-- SOBRE
do
	local tab = tabs["Sobre"]
	addLabel(tab, "NJ GP v2.3 💀")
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
		-- sons de terror: o som velho morreu com o personagem velho;
		-- recria no personagem novo se ainda estiver ligado
		if state.horror then startHorrorSound() end
		-- fly: o personagem novo nao tem BodyVelocity; recria
		if state.fly then startFlyPhysics() end
		-- fantasma: reaplica a transparencia no personagem novo;
		-- o loop do fantasma continua e gruda de novo no alvo
		if state.ghost then applyGhostTransparency() end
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
-- 1) tela de carregamento ~2.5s (bolinhas + barra + @0neajx)
-- 2) some o loading, aparece o toast "NJ GP entrou" e toca o sinal alto
-- 3) abre o painel
print("[NJ GP] v2.3 carregado.")
local loadDots = {"Carregando.", "Carregando..", "Carregando..."}
for i = 1, 25 do
	loadingLabel.Text = loadDots[(i % 3) + 1]
	loadFill.Size = UDim2.new(i / 25, 0, 1, 0)
	task.wait(0.1)
end
loadingLabel.Text = "Carregando..."
loadFill.Size = UDim2.new(1, 0, 1, 0)
loading.Visible = false
toast.Visible = true
playStartupSound()
task.wait(1.2)
toast.Visible = false
showPanel()
