-- ============================================================
--  NJ GP v3.7  |  So poderes do TEU personagem
--  Mobile-first: pequeno, preto semi-transparente, vermelho.
--  So muda o TEU personagem (coisas do cliente): voar,
--  velocidade, super pulo, atravessar parede, Homem-Aranha,
--  invisivel, ver jogadores e copiar avatar.
--  Funciona via Delta em qualquer jogo, porque mexe so no
--  teu proprio personagem — nao mexe no mapa nem nos outros.
--
--  REMOVIDO NA v3.0 (nao entra mais no painel):
--  Magnet, Furacao, Robo Gigante, Piano / Auto Piano, Fantasma,
--  Grudar / Montar, Piloto Automatico / Modo IA, Espectar,
--  Teleport p/ outros jogadores, Selfie, Flashback, Monstro,
--  CtrlClickTP e a aba Alvo. Tudo isso mexia no mapa, nos
--  outros jogadores ou nao funcionava fora dos teus jogos.
--
--  REMOVIDO NA v3.4: Tamanho, Gravidade, Sons de Terror e o som
--  alto de jumpscare. No lugar do som alto, um sininho (dindon).
--  Super Pulo refeito (JumpPower + JumpHeight), Homem-Aranha
--  reescrito, Invisivel esconde o nome tambem, e Copiar Avatar
--  ganhou lista de jogadores do servidor.
--
--  v3.5: Invisivel REESCRITO como loop persistente no Heartbeat
--  (v3.4 aplicava uma vez so e o jogo te mostrava de volta).
--  Cobre tambem ParticleEmitter, Trail, Beam, SurfaceGui e
--  ForceField. Repo renomeado: jeanvicen/linha-morta -> njpainel.
--
--  v3.6: SISTEMA DE ATUALIZACAO dentro do jogo. O painel verifica
--  o VERSION.txt no GitHub a cada 60s; se sair versao nova, mostra
--  uma notificacao bonita com a versao e o changelog (antes de
--  decidir) e botoes "Sim, atualizar" / "Não, depois". Se apertar
--  Nao, a atualizacao fica guardada em "Sobre a versão" no fim
--  de Poderes. Se apertar Sim, aparece uma animacao de hack
--  (glitch, 60s) e depois recarrega o script novo pelo loadstring.
--  Se nao apertar nada, nada atualiza.
--
--  v3.7: VOO REESCRITO com o metodo moderno — LinearVelocity +
--  AlignOrientation (num Attachment) como primario, e
--  AssemblyLinearVelocity setado direto a cada tick como
--  garantia. O BodyVelocity/BodyGyro deprecated da v3.6 era
--  ignorado em jogos com fisica nova / autoridade do servidor,
--  por isso o voo funcionava em alguns jogos e em outros nao
--  ia p/ lugar nenhum. Loop agora no Heartbeat (fisica), nao
--  no RenderStepped, e o Homem-Aranha pausa enquanto o voo
--  esta ligado (senao brigava pelo CFrame).
--
--  PULADO DE PROPOSITO (KSX Panel v4.0.4):
--  JerkOff e FaceBang: conteudo sexualizado.
--  Fling / Bring em outros jogadores: griefing.
--  Qualquer antiban / undetectable: evasao de ban.
--  Sem antiban. HttpGet / loadstring SO aparecem no caminho de
--  recarregar a atualizacao (v3.6) — o proprio script e carregado
--  pelo loadstring do Delta, entao o reload usa o mesmo mecanismo.
-- ============================================================
--  COMO USAR COM O DELTA:
--  1. Entra no jogo (pode ser qualquer jogo)
--  2. Abre o Delta, cola o loadstring e aperta Execute
--  3. Aparece a tela de carregamento "NJ GP" com @0neajx (~2.5s),
--     depois um sininho (dindon), "NJ GP entrou" e o painel abre
--  4. "-" esconde e mostra um botaozinho redondo "💀" perto do
--     botao de pular. RightShift (PC) tambem abre / fecha
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ---------- TOKENS (design system) ----------
local C = {
	bg = Color3.fromRGB(8, 8, 10),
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
	spider = false,
	walkSpeed = 16, jumpPower = 50, flySpeed = 50,
}
local flyUp = false

-- ---------- SISTEMA DE ATUALIZACAO (v3.6) ----------
-- O painel verifica o VERSION.txt no GitHub (repo njpainel) e
-- avisa quando sai versao nova. A verificacao usa game:HttpGet,
-- que so existe no contexto do executor (Delta) — num LocalScript
-- comum do Studio sem HttpEnabled, a busca falha em silencio e o
-- painel continua funcionando normal na versao antiga.
local CURRENT_VERSION = "3.7"
local VERSION_URL = "https://raw.githubusercontent.com/jeanvicen/njpainel/main/VERSION.txt"
local SCRIPT_URL = "https://raw.githubusercontent.com/jeanvicen/njpainel/main/NJ_GP.lua"
local UPDATE_CHECK_INTERVAL = 60 -- segundos (quase tempo real)
local UPDATE_ANIM_SECONDS = 60 -- animacao de hack antes de recarregar
local updateState = {
	latestVersion = nil, -- string, ex: "3.7"
	latestChangelog = {}, -- {linha1, linha2, ...}
	notifiedFor = nil, -- versao p/ a qual a notificacao ja apareceu
	updating = false, -- true durante a animacao / reload
	newCode = nil, -- codigo novo baixado (validado antes da animacao)
}
-- declaracoes antecipadas (usadas nos botoes da notificacao e de
-- "Sobre a versão", definidos depois, no fim de Poderes)
local showUpdateNotification, hideUpdateNotification, startUpdateFlow, checkForUpdate, updateAboutSection
local aboutCurrentLabel, aboutLatestLabel, aboutChangelogLabel, aboutUpdateBtn
local invisibleSaved = {} -- [instance] = {kind="transparency"|"enabled"|"visible", value=original}
local invisibleConn = nil -- DescendantAdded p/ sumir partes novas
local invisibleLoop = nil -- RunService.Heartbeat: loop que reaplica a cada frame
local invisibleCache = {} -- lista de descendentes p/ o loop (reescaneada 1x/s)
local invisibleTickCount = 0 -- conta ticks p/ o rescan (sem os.clock)
local savedDisplayDistanceType = nil -- DisplayDistanceType original
local espItems = {} -- {hl=Highlight, gui=BillboardGui, label=TextLabel, plr=Player}
local mySavedDescription = nil -- HumanoidDescription original (p/ voltar ao avatar)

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
-- ---------- HELPERS DE VERSAO (puros, testaveis) ----------
local function trim(s)
	return (tostring(s):gsub("^%s+", ""):gsub("%s+$", ""))
end
-- "3.6" -> {3, 6}; "3.10" -> {3, 10}
local function parseVersionParts(v)
	local parts = {}
	for num in tostring(v):gmatch("(%d+)") do
		table.insert(parts, tonumber(num))
	end
	return parts
end
-- true se a > b (ex: "3.7" > "3.6", "3.10" > "3.9", "4.0" > "3.9")
local function isNewerVersion(a, b)
	local pa, pb = parseVersionParts(a), parseVersionParts(b)
	local n = math.max(#pa, #pb)
	for i = 1, n do
		local x, y = pa[i] or 0, pb[i] or 0
		if x > y then return true end
		if x < y then return false end
	end
	return false
end
-- texto do VERSION.txt -> versao (1a linha) + changelog (resto)
-- Formato: linha 1 = versao, resto = novidades, uma por linha.
local function parseVersionText(body)
	if type(body) ~= "string" or body == "" then return nil, {} end
	local lines = {}
	for line in (body .. "\n"):gmatch("(.-)\r?\n") do
		line = trim(line)
		if line ~= "" then table.insert(lines, line) end
	end
	if #lines == 0 then return nil, {} end
	local version = lines[1]
	local changelog = {}
	for i = 2, #lines do table.insert(changelog, lines[i]) end
	return version, changelog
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

-- sininho "dindon" quando o painel aparece: dois tons suaves
-- (ding-dong) com o som interno do Roblox, volume baixo (1).
-- O som alto de jumpscare da v3.3 foi REMOVIDO.
local function playBellSound()
	pcall(function()
		local s1 = Instance.new("Sound")
		s1.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
		s1.Volume = 1
		s1.PlaybackSpeed = 1.5
		s1.Parent = PlayerGui
		s1:Play()
		task.delay(0.35, function()
			pcall(function()
				local s2 = Instance.new("Sound")
				s2.SoundId = "rbxasset://sounds/electronicpianosound.mp3"
				s2.Volume = 1
				s2.PlaybackSpeed = 1
				s2.Parent = PlayerGui
				s2:Play()
				task.delay(1.5, function() pcall(function() s2:Destroy() end) end)
			end)
		end)
		task.delay(2, function() pcall(function() s1:Destroy() end) end)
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
local topFix = Instance.new("Frame")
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
title.Text = "💀 NJ GP  v3.7"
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

-- ---------- NOTIFICACAO DE ATUALIZACAO (v3.6) ----------
-- Aparece quando o VERSION.txt no GitHub tem versao maior que a
-- atual. Mostra a versao nova + o changelog ANTES de decidir,
-- com botoes "Sim, atualizar" e "Não, depois" e um X p/ fechar.
-- Se fechar sem apertar Sim, NADA atualiza — a noticia fica em
-- "Sobre a versão" no fim de Poderes.
local updateNotif = Instance.new("Frame")
updateNotif.Name = "UpdateNotif"
updateNotif.Size = UDim2.new(0, 300, 0, 0)
updateNotif.AutomaticSize = Enum.AutomaticSize.Y
updateNotif.Position = UDim2.new(0.5, -150, 0.5, -150)
updateNotif.BackgroundColor3 = C.bg
updateNotif.BackgroundTransparency = BG_TRANS
updateNotif.BorderSizePixel = 0
updateNotif.Visible = false
updateNotif.Parent = screenGui
corner(updateNotif, 12)
stroke(updateNotif, C.btnOn, 1.5)
local notifPad = Instance.new("UIPadding")
notifPad.PaddingTop = UDim.new(0, 10)
notifPad.PaddingLeft = UDim.new(0, 12)
notifPad.PaddingRight = UDim.new(0, 12)
notifPad.PaddingBottom = UDim.new(0, 12)
notifPad.Parent = updateNotif
local notifLayout = Instance.new("UIListLayout")
notifLayout.Padding = UDim.new(0, 6)
notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
notifLayout.Parent = updateNotif
local notifTitle = Instance.new("TextLabel")
notifTitle.Size = UDim2.new(1, -24, 0, 20)
notifTitle.BackgroundTransparency = 1
notifTitle.Text = "💀 Nova atualização disponível!"
notifTitle.Font = Enum.Font.GothamBold
notifTitle.TextSize = 14
notifTitle.TextColor3 = C.btnOn
notifTitle.TextXAlignment = Enum.TextXAlignment.Left
notifTitle.Parent = updateNotif
local notifClose = Instance.new("TextButton")
notifClose.Size = UDim2.new(0, 24, 0, 24)
notifClose.Position = UDim2.new(1, -24, 0, 8)
notifClose.BackgroundColor3 = C.danger
notifClose.Text = "✕"
notifClose.Font = Enum.Font.GothamBold
notifClose.TextSize = 13
notifClose.TextColor3 = C.text
notifClose.Parent = updateNotif
corner(notifClose, 7)
local notifVersion = Instance.new("TextLabel")
notifVersion.Size = UDim2.new(1, 0, 0, 18)
notifVersion.BackgroundTransparency = 1
notifVersion.Text = ""
notifVersion.Font = Enum.Font.GothamBold
notifVersion.TextSize = 12
notifVersion.TextColor3 = C.text
notifVersion.TextXAlignment = Enum.TextXAlignment.Left
notifVersion.Parent = updateNotif
local notifChangelog = Instance.new("TextLabel")
notifChangelog.Size = UDim2.new(1, 0, 0, 0)
notifChangelog.AutomaticSize = Enum.AutomaticSize.Y
notifChangelog.BackgroundTransparency = 1
notifChangelog.Text = ""
notifChangelog.Font = Enum.Font.Gotham
notifChangelog.TextSize = 12
notifChangelog.TextColor3 = C.muted
notifChangelog.TextXAlignment = Enum.TextXAlignment.Left
notifChangelog.TextWrapped = true
notifChangelog.Parent = updateNotif
local notifYes = Instance.new("TextButton")
notifYes.Size = UDim2.new(1, 0, 0, 32)
notifYes.BackgroundColor3 = C.btnOn
notifYes.Text = "Sim, atualizar ⬆"
notifYes.Font = Enum.Font.GothamBold
notifYes.TextSize = 13
notifYes.TextColor3 = C.text
notifYes.Parent = updateNotif
corner(notifYes, 8)
local notifNo = Instance.new("TextButton")
notifNo.Size = UDim2.new(1, 0, 0, 30)
notifNo.BackgroundColor3 = C.btn
notifNo.Text = "Não, depois"
notifNo.Font = Enum.Font.Gotham
notifNo.TextSize = 12
notifNo.TextColor3 = C.text
notifNo.Parent = updateNotif
corner(notifNo, 8)

-- ---------- TELA DE ANIMACAO DE HACK (v3.6) ----------
-- Aparece quando o usuario aperta "Sim, atualizar": glitch na
-- tela toda (pisca vermelho/preto, caracteres aleatorios),
-- "ATUALIZANDO NJ GP..." com barra de progresso e contagem de
-- 60 segundos. Depois de 60s, recarrega o script novo.
local updateOverlay = Instance.new("Frame")
updateOverlay.Name = "UpdateOverlay"
updateOverlay.Size = UDim2.new(1, 0, 1, 0)
updateOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
updateOverlay.BackgroundTransparency = 0
updateOverlay.BorderSizePixel = 0
updateOverlay.Visible = false
updateOverlay.Parent = screenGui
local overlayTitle = Instance.new("TextLabel")
overlayTitle.Size = UDim2.new(0, 320, 0, 40)
overlayTitle.Position = UDim2.new(0.5, -160, 0.5, -90)
overlayTitle.BackgroundTransparency = 1
overlayTitle.Text = "💀 ATUALIZANDO NJ GP..."
overlayTitle.Font = Enum.Font.GothamBlack
overlayTitle.TextSize = 20
overlayTitle.TextColor3 = C.btnOn
overlayTitle.Parent = updateOverlay
local overlayGlitch = Instance.new("TextLabel")
overlayGlitch.Size = UDim2.new(0, 320, 0, 30)
overlayGlitch.Position = UDim2.new(0.5, -160, 0.5, -50)
overlayGlitch.BackgroundTransparency = 1
overlayGlitch.Text = ""
overlayGlitch.Font = Enum.Font.Code
overlayGlitch.TextSize = 16
overlayGlitch.TextColor3 = C.danger
overlayGlitch.Parent = updateOverlay
local overlayBarBg = Instance.new("Frame")
overlayBarBg.Size = UDim2.new(0, 240, 0, 12)
overlayBarBg.Position = UDim2.new(0.5, -120, 0.5, -10)
overlayBarBg.BackgroundColor3 = C.btn
overlayBarBg.BorderSizePixel = 0
overlayBarBg.Parent = updateOverlay
corner(overlayBarBg, 6)
local overlayFill = Instance.new("Frame")
overlayFill.Size = UDim2.new(0, 0, 1, 0)
overlayFill.BackgroundColor3 = C.btnOn
overlayFill.BorderSizePixel = 0
overlayFill.Parent = overlayBarBg
corner(overlayFill, 6)
local overlayCountdown = Instance.new("TextLabel")
overlayCountdown.Size = UDim2.new(0, 320, 0, 26)
overlayCountdown.Position = UDim2.new(0.5, -160, 0.5, 14)
overlayCountdown.BackgroundTransparency = 1
overlayCountdown.Text = "60s"
overlayCountdown.Font = Enum.Font.GothamBold
overlayCountdown.TextSize = 16
overlayCountdown.TextColor3 = C.text
overlayCountdown.Parent = updateOverlay
local overlaySub = Instance.new("TextLabel")
overlaySub.Size = UDim2.new(0, 320, 0, 20)
overlaySub.Position = UDim2.new(0.5, -160, 0.5, 44)
overlaySub.BackgroundTransparency = 1
overlaySub.Text = "Não fecha o jogo — o NJ GP vai voltar atualizado"
overlaySub.Font = Enum.Font.Gotham
overlaySub.TextSize = 11
overlaySub.TextColor3 = C.muted
overlaySub.Parent = updateOverlay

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

local tabNames = {"Poderes"}
for _, n in ipairs(tabNames) do makeTab(n) makeTabButton(n) end
for _, n in ipairs(tabNames) do
	tabButtons[n].MouseButton1Click:Connect(function() showTab(n) end)
end

-- ---------- HELPERS DE UI ----------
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
	l.Size = UDim2.new(1, 0, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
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
local flyConn, noclipConn, spiderConn, espConn

local function setWalkSpeed(v)
	state.walkSpeed = v
	safe(function() getHumanoid().WalkSpeed = v end)
end
local function setJumpPower(v)
	state.jumpPower = v
	safe(function()
		local hum = getHumanoid()
		-- POR QUE OS DOIS: jogos novos usam JumpHeight
		-- (UseJumpPower = false, o padrao de lugar novo) e jogos
		-- velhos usam JumpPower (UseJumpPower = true). Setar so
		-- JumpPower nao faz NADA nos jogos novos — era o bug da
		-- v3.3. JumpHeight = JumpPower * 0.144 (50 de forca =
		-- 7.2 studs de altura, o padrao do Roblox).
		hum.JumpPower = v
		pcall(function() hum.JumpHeight = v * 0.144 end)
		pcall(function() hum.UseJumpPower = true end)
	end)
end

-- ---------- VOAR (direcao da CAMERA, v3.7) ----------
-- PESQUISA (feita antes de arrumar): o voo da v3.6 usava
-- BodyVelocity + BodyGyro, que sao DEPRECATED no Roblox e
-- em setups de fisica novos / jogos com autoridade do servidor
-- eles sao ignorados ou brigam com o Humanoid — por isso o voo
-- funcionava em alguns jogos e em outros NAO ia p/ lugar
-- nenhum, mesmo olhando p/ frente. O jeito moderno e o que os
-- scripts de voo bons usam hoje e:
--   LinearVelocity (num Attachment) = movimento,
--   AlignOrientation = rotacao / inclinacao,
--   + AssemblyLinearVelocity setado direto a cada tick =
--   garantia (o personagem e do cliente, entao a velocidade
--   que o cliente seta replica p/ o servidor).
-- O BodyVelocity so entra como FALLBACK se a criacao do
-- LinearVelocity falhar — nunca como primario.
-- OUTROS MOTIVOS do bug da v3.6:
--   1) o loop era no RenderStepped (renderizacao), nao no
--      Heartbeat (fisica) — em jogo pesado / aba em segundo
--      plano ele falhava e a fisica nao acompanhava;
--   2) startFlyPhysics usava getRoot()/getHumanoid(), que
--      ESPERAM o personagem — se o personagem nao estava
--      pronto, travava e o voo nunca ligava de verdade;
--   3) o Homem-Aranha, se ligado junto, setava o CFrame do
--      personagem a cada frame e brigava com o voo — agora o
--      loop do Homem-Aranha pausa enquanto o voo esta ligado.
-- DIRECAO (igual a v3.1, mantida): voa NA DIRECAO QUE A CAMERA
-- OLHA. Joystick p/ frente = voa p/ onde tu ta olhando: olhando
-- p/ baixo, DESCE; olhando p/ cima, SOBE; olhando p/ frente,
-- vai reto. Joystick p/ os lados = voa p/ os lados (relativo a
-- camera). Pular da um empurrao extra p/ cima, Ctrl (PC) desce.
-- Sem joystick, paira parado. Aceleracao suave (lerp) +
-- inclinacao p/ frente + balanco leve (v3.4), p/ nao ficar duro.
-- PlatformStand + estado Physics + AutoRotate desligado sao
-- reafirmados TODO TICK, e as pecas sao recriadas se sumirem
-- (respawn). Desligar destroi tudo e volta a andar normal.
local function createFlyParts(root)
	-- limpa pecas LEGADAS da v3.6 (BodyVelocity/BodyGyro), se
	-- sobrou alguma de uma execucao anterior no personagem
	local legacyVel = root:FindFirstChild("NJGP_FlyVelocity")
	if legacyVel and not legacyVel:IsA("LinearVelocity") then
		pcall(function() legacyVel:Destroy() end)
	end
	local legacyGyro = root:FindFirstChild("NJGP_FlyGyro")
	if legacyGyro then pcall(function() legacyGyro:Destroy() end) end
	-- Attachment (o LinearVelocity e o AlignOrientation precisam dele)
	local att = root:FindFirstChild("NJGP_FlyAttachment")
	if not att then
		att = Instance.new("Attachment")
		att.Name = "NJGP_FlyAttachment"
		att.Parent = root
	end
	-- PRIMARIO: LinearVelocity (moderno, nao deprecated)
	local lv = root:FindFirstChild("NJGP_FlyVelocity")
	local bvFallback = nil
	if not lv or not lv:IsA("LinearVelocity") then
		if lv then pcall(function() lv:Destroy() end) end
		local ok, made = pcall(function()
			local n = Instance.new("LinearVelocity")
			n.Name = "NJGP_FlyVelocity"
			n.Attachment0 = att
			pcall(function() n.RelativeTo = Enum.ActuatorRelativeTo.World end)
			n.MaxForce = math.huge
			n.VectorVelocity = Vector3.new(0, 0, 0)
			n.Parent = root
			return n
		end)
		if ok and made then
			lv = made
		else
			-- FALLBACK: so se o LinearVelocity nao puder ser criado
			lv = nil
			bvFallback = root:FindFirstChild("NJGP_FlyVelocityFallback")
			if not bvFallback then
				pcall(function()
					bvFallback = Instance.new("BodyVelocity")
					bvFallback.Name = "NJGP_FlyVelocityFallback"
					bvFallback.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
					bvFallback.Velocity = Vector3.new(0, 0, 0)
					bvFallback.Parent = root
				end)
			end
		end
	end
	-- ROTACAO: AlignOrientation (moderno, substitui o BodyGyro)
	local ao = root:FindFirstChild("NJGP_FlyAlign")
	if not ao or not ao:IsA("AlignOrientation") then
		if ao then pcall(function() ao:Destroy() end) end
		pcall(function()
			ao = Instance.new("AlignOrientation")
			ao.Name = "NJGP_FlyAlign"
			ao.Attachment0 = att
			ao.MaxTorque = math.huge
			pcall(function() ao.Responsiveness = 200 end)
			pcall(function() ao.Mode = Enum.OrientationAlignmentMode.OneAttachment end)
			ao.Parent = root
		end)
	end
	return lv, ao, att, bvFallback
end
local function destroyFlyParts(root)
	if not root then return end
	for _, name in ipairs({"NJGP_FlyVelocity", "NJGP_FlyAlign", "NJGP_FlyAttachment", "NJGP_FlyVelocityFallback", "NJGP_FlyGyro"}) do
		local inst = root:FindFirstChild(name)
		if inst then pcall(function() inst:Destroy() end) end
	end
end
local function startFlyPhysics()
	-- NAO espera o personagem (getRoot/getHumanoid travavam aqui
	-- na v3.6): se nao tem personagem agora, volta false e o
	-- handler de respawn tenta de novo quando ele nascer.
	local root = getCharacterNow() and getCharacterNow():FindFirstChild("HumanoidRootPart") or nil
	local hum = getHumanoidNow()
	if not root or not hum then return false end
	safe(function()
		hum.PlatformStand = true
		pcall(function() hum.AutoRotate = false end)
		-- Humanoid em Physics: ele para de brigar com o voo
		-- (gravidade / andar). Guardado: no mock nao existe.
		if Enum.HumanoidStateType then
			safe(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
		end
		createFlyParts(root)
	end)
	if flyConn then flyConn:Disconnect() end
	local curVel = Vector3.new(0, 0, 0)
	local tiltPitch, tiltRoll = 0, 0
	local t = 0
	-- Heartbeat (fisica), nao RenderStepped (renderizacao): a
	-- fisica acompanha mesmo em jogo pesado.
	flyConn = RunService.Heartbeat:Connect(function(dt)
		if not state.fly then return end
		t = t + dt
		local char = getCharacterNow()
		if not char then return end
		local r2 = char:FindFirstChild("HumanoidRootPart")
		if not r2 then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local hum2 = char:FindFirstChildOfClass("Humanoid")
		-- reafirma todo tick: o Humanoid / o jogo resetam
		-- PlatformStand e o estado sozinhos
		if hum2 then
			hum2.PlatformStand = true
			pcall(function() hum2.AutoRotate = false end)
			if Enum.HumanoidStateType then
				pcall(function() hum2:ChangeState(Enum.HumanoidStateType.Physics) end)
			end
		end
		-- recria as pecas se sumiram (respawn / destruidas / jogo limpou)
		local lv, ao, _att, bvFallback = createFlyParts(r2)
		local camLook = cam.CFrame.LookVector
		local camRight = cam.CFrame.RightVector
		-- joystick: MoveDirection ja vem no espaco do mundo e ja e
		-- relativo a camera no celular (frente = frente da camera)
		local move = Vector3.new(0, 0, 0)
		if hum2 then move = hum2.MoveDirection end
		-- decompom o joystick em frente / lado, relativos a camera
		-- (plano horizontal; a vertical vem do pitch da camera)
		local flat = Vector3.new(camLook.X, 0, camLook.Z)
		local flatMag = flat.Magnitude
		local fwdAmt, strafeAmt = 0, 0
		if flatMag > 0.15 then
			flat = flat.Unit
			fwdAmt = move:Dot(flat)
			strafeAmt = move:Dot(camRight)
		else
			-- camera quase na vertical (olhando reto p/ cima ou
			-- p/ baixo): nao existe "frente horizontal", entao
			-- qualquer empurrao do joystick = na direcao da camera
			fwdAmt = move.Magnitude
			strafeAmt = 0
		end
		-- teclado (PC): W/S frente/tras, A/D lados
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then fwdAmt = fwdAmt + 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then fwdAmt = fwdAmt - 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then strafeAmt = strafeAmt + 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then strafeAmt = strafeAmt - 1 end
		fwdAmt = math.clamp(fwdAmt, -1, 1)
		strafeAmt = math.clamp(strafeAmt, -1, 1)
		-- pular = empurrao extra p/ cima, Ctrl (PC) = descer
		local up = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or flyUp then up = up + 1 end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then up = up - 1 end
		-- DIRECAO DO VOO = direcao da camera:
		-- horizontal do joystick + VERTICAL DO PITCH DA CAMERA.
		-- Olhando p/ baixo (camLook.Y < 0) com joystick p/ frente
		-- = desce; olhando p/ cima = sobe. Sem joystick, paira.
		local target
		if flatMag <= 0.15 and fwdAmt ~= 0 then
			target = camLook * fwdAmt * state.flySpeed
		else
			local horiz = flat * fwdAmt + camRight * strafeAmt
			target = horiz * state.flySpeed
				+ Vector3.new(0, camLook.Y * fwdAmt * state.flySpeed, 0)
		end
		target = target + Vector3.new(0, up * state.flySpeed, 0)
		if fwdAmt ~= 0 or strafeAmt ~= 0 or up ~= 0 then
			target = target + Vector3.new(0, math.sin(t * 2) * 1, 0)
		end
		-- aceleracao / desaceleracao suave (lerp)
		curVel = curVel:Lerp(target, math.clamp(dt * 8, 0, 1))
		-- 3 camadas p/ o movimento acontecer em QUALQUER jogo:
		-- 1) LinearVelocity (moderno) 2) AssemblyLinearVelocity
		-- direto (garantia: o personagem e do cliente) 3) o
		-- BodyVelocity fallback, se ele existir.
		if lv then pcall(function() lv.VectorVelocity = curVel end) end
		pcall(function() r2.AssemblyLinearVelocity = curVel end)
		if bvFallback then pcall(function() bvFallback.Velocity = curVel end) end
		-- ANIMAÇÃO DO VOO (v3.4): inclinação suave p/ frente +
		-- rolagem p/ o lado + balanço leve. O tilt é suavizado
		-- (lerp) p/ a animação não ficar dura / travada.
		tiltPitch = tiltPitch + ((-14 * fwdAmt) - tiltPitch) * math.clamp(dt * 6, 0, 1)
		tiltRoll = tiltRoll + ((10 * strafeAmt) - tiltRoll) * math.clamp(dt * 6, 0, 1)
		if ao then
			local tilt = CFrame.Angles(math.rad(tiltPitch + math.sin(t * 2) * 2), 0, math.rad(tiltRoll))
			pcall(function() ao.CFrame = cam.CFrame * tilt end)
		end
	end)
	return true
end
local function stopFlyPhysics()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	local char = getCharacterNow()
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = false
		pcall(function() hum.AutoRotate = true end)
		if Enum.HumanoidStateType then
			safe(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
	end
	if root then
		pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
		destroyFlyParts(root)
	end
end
local function toggleFly()
	state.fly = not state.fly
	if state.fly then startFlyPhysics() else stopFlyPhysics() end
	return state.fly
end
UserInputService.JumpRequest:Connect(function()
	if state.fly then flyUp = true task.delay(0.25, function() flyUp = false end) end
end)

-- ---------- ATRAVESSAR PAREDES ----------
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

-- ---------- INVISIVEL (p/ TODOS os jogadores) — v3.5: LOOP PERSISTENTE ----------
-- BUG DA v3.4 (por que os outros ainda te viam): o invisivel era
-- aplicado UMA VEZ SO. Qualquer coisa que resetasse a
-- transparencia depois — protecao de spawn, forcefield, script
-- do jogo, morph, ferramenta equipada, acessorio que entra
-- depois — te mostrava de novo, e o painel nunca reaplicava.
-- Alem disso, a v3.4 nao cobria efeitos visiveis: ParticleEmitter,
-- Trail, Beam, SurfaceGui e ForceField ficavam aparecendo.
-- v3.5: um loop no RunService.Heartbeat reaplica Transparency 1
-- (e Enabled = false nos efeitos) EM TODO FRAME enquanto o
-- invisivel esta ligado — se o jogo tentar te mostrar de novo,
-- some de novo no frame seguinte. E o jeito que os scripts de
-- invisivel que funcionam de verdade fazem.
-- Transparencia no TEU personagem replica p/ o servidor (nao
-- usa LocalTransparencyModifier, que seria so local — tu te
-- veria invisivel e os outros te veriam normal). Salva o valor
-- original de cada um ANTES de esconder e restaura ao desligar.
-- Esconde tambem o NOME e a barra de vida (DisplayDistanceType
-- = None, reaplicado a cada tick) e placas BillboardGui de nome
-- de jogos. Sombra nao da p/ esconder do lado do cliente — se
-- o jogo tiver sombra forte, ela pode te entregar.
-- PROVA 100%: so pedindo p/ um amigo no jogo se ele te ve.
local function invisibleHideOne(inst)
	pcall(function()
		if inst:IsA("BasePart") or inst:IsA("Decal") or inst:IsA("Texture") then
			if invisibleSaved[inst] == nil then
				invisibleSaved[inst] = {kind = "transparency", value = inst.Transparency}
			end
			inst.Transparency = 1
		elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui")
			or inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
			if invisibleSaved[inst] == nil then
				invisibleSaved[inst] = {kind = "enabled", value = inst.Enabled}
			end
			inst.Enabled = false
		elseif inst:IsA("ForceField") then
			if invisibleSaved[inst] == nil then
				invisibleSaved[inst] = {kind = "visible", value = inst.Visible}
			end
			inst.Visible = false
		end
	end)
end
-- esconde o nome / barra de vida (reaplicado a cada tick, o
-- jogo pode tentar voltar o DisplayDistanceType sozinho).
local function invisibleHideNameTag(char)
	pcall(function()
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			if savedDisplayDistanceType == nil then
				savedDisplayDistanceType = hum.DisplayDistanceType
			end
			if Enum.HumanoidDisplayDistanceType then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
	end)
end
-- tick do loop: re-esconde tudo, reescaneia a lista 1x/s
-- (a cada ~20 ticks) p/ pegar partes que entraram no personagem.
local function invisibleTick()
	if not state.invisible then return end
	local char = getCharacterNow()
	if not char then return end
	invisibleTickCount = invisibleTickCount + 1
	if invisibleTickCount >= 20 then
		invisibleTickCount = 0
		pcall(function() invisibleCache = char:GetDescendants() end)
	end
	for _, inst in ipairs(invisibleCache) do
		invisibleHideOne(inst)
	end
	invisibleHideNameTag(char)
end
local function applyInvisible()
	safe(function()
		local char = getCharacter()
		-- para loop / conexao velhos (respawn: eram do personagem antigo)
		if invisibleLoop then invisibleLoop:Disconnect() invisibleLoop = nil end
		if invisibleConn then invisibleConn:Disconnect() invisibleConn = nil end
		invisibleCache = char:GetDescendants()
		for _, inst in ipairs(invisibleCache) do
			invisibleHideOne(inst)
		end
		invisibleHideNameTag(char)
		-- parte nova que entrar no personagem some na hora
		invisibleConn = char.DescendantAdded:Connect(function(inst)
			if not state.invisible then return end
			invisibleHideOne(inst)
			table.insert(invisibleCache, inst)
		end)
		-- LOOP: reaplica a cada frame enquanto ligado
		invisibleTickCount = 0
		invisibleLoop = RunService.Heartbeat:Connect(invisibleTick)
	end)
end
local function restoreInvisible()
	if invisibleLoop then invisibleLoop:Disconnect() invisibleLoop = nil end
	if invisibleConn then invisibleConn:Disconnect() invisibleConn = nil end
	invisibleCache = {}
	for inst, rec in pairs(invisibleSaved) do
		pcall(function()
			if rec.kind == "transparency" then
				inst.Transparency = rec.value
			elseif rec.kind == "enabled" then
				inst.Enabled = rec.value
			elseif rec.kind == "visible" then
				inst.Visible = rec.value
			end
		end)
	end
	invisibleSaved = {}
	pcall(function()
		local hum = getHumanoidNow()
		if hum and savedDisplayDistanceType ~= nil then
			hum.DisplayDistanceType = savedDisplayDistanceType
			savedDisplayDistanceType = nil
		end
	end)
end
local function toggleInvisible()
	state.invisible = not state.invisible
	if state.invisible then applyInvisible() else restoreInvisible() end
	return state.invisible
end

-- ---------- HOMEM-ARANHA (parede E teto, reescrito v3.4) ----------
-- BUG DA v3.3 (por que ainda travava): o Humanoid continuava no
-- modo normal enquanto o codigo mudava o CFrame a cada frame — a
-- fisica do personagem (gravidade + andar) brigava com a posicao
-- forcada e ele ficava tremendo / encalhado na parede.
-- v3.4: enquanto grudado, o Humanoid fica em PlatformStand (ele
-- para de brigar) e o AutoRotate desliga. O movimento e projetado
-- no plano da superficie; ao sair, tudo volta ao normal.
-- Como funciona: raycast p/ frente acha parede (4 studs), raycast
-- p/ cima acha teto (3 studs). Grudado, anda AO LONGO da
-- superficie; empurrando P/ DENTRO da parede, SOBE. A camera
-- inclina junto (Scriptable) e volta ao sair. Sem superficie por
-- 0.3s, solta sozinho. Desligar solta na hora.
local spider = {attached = false, normal = nil, surface = nil, noHitTime = 0, savedCam = nil}
local function detachSpider()
	if not spider.attached then return end
	spider.attached = false
	spider.normal = nil
	spider.surface = nil
	spider.noHitTime = 0
	local cam = workspace.CurrentCamera
	if cam and spider.savedCam then
		pcall(function() cam.CameraType = spider.savedCam end)
		spider.savedCam = nil
	end
	safe(function()
		local hum = getHumanoidNow()
		if hum then
			hum.PlatformStand = false
			pcall(function() hum.AutoRotate = true end)
		end
		local char = getCharacterNow()
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			local pos = root.CFrame.Position
			local fwd = Vector3.new(0, 0, -1)
			if cam then
				local cl = cam.CFrame.LookVector
				fwd = Vector3.new(cl.X, 0, cl.Z)
				if fwd.Magnitude < 0.1 then fwd = Vector3.new(0, 0, -1) else fwd = fwd.Unit end
			end
			root.CFrame = CFrame.new(pos, pos + fwd)
		end
	end)
end
local function toggleSpider()
	state.spider = not state.spider
	if state.spider then
		spider = {attached = false, normal = nil, surface = nil, noHitTime = 0, savedCam = nil}
		if spiderConn then spiderConn:Disconnect() end
		spiderConn = RunService.RenderStepped:Connect(function(dt)
			if not state.spider then return end
			-- v3.7: o voo tem prioridade — se o voo esta ligado, o
			-- Homem-Aranha pausa (senao ele setava o CFrame a cada
			-- frame e brigava com o voo). Quando o voo desliga,
			-- o Homem-Aranha volta sozinho, se ainda estiver ligado.
			if state.fly then return end
			safe(function()
				local char = getCharacterNow()
				if not char then return end
				local root = char:FindFirstChild("HumanoidRootPart")
				local hum = char:FindFirstChildOfClass("Humanoid")
				if not root or not hum then return end
				local cam = workspace.CurrentCamera
				local params = RaycastParams.new()
				params.FilterDescendantsInstances = {char}
				params.FilterType = Enum.RaycastFilterType.Exclude
				-- direcao que o jogador quer ir (joystick / WASD)
				local moveDir = hum.MoveDirection
				if moveDir.Magnitude < 0.1 and cam then
					local cl = cam.CFrame.LookVector
					moveDir = Vector3.new(cl.X, 0, cl.Z)
					if moveDir.Magnitude > 0.1 then moveDir = moveDir.Unit end
				end
				if not spider.attached then
					-- procura superficie: parede na frente (4 studs)
					-- ou teto em cima (3 studs)
					local hit = nil
					if moveDir.Magnitude > 0.1 then
						hit = workspace:Raycast(root.Position, moveDir * 4, params)
					end
					if not hit then
						hit = workspace:Raycast(root.Position, Vector3.new(0, 3, 0), params)
					end
					if hit and hit.Normal then
						local normal = hit.Normal
						local isCeiling = normal.Y < -0.7
						spider.attached = true
						spider.surface = isCeiling and "ceiling" or "wall"
						spider.normal = normal
						spider.noHitTime = 0
						hum.PlatformStand = true
						pcall(function() hum.AutoRotate = false end)
						if cam and not spider.savedCam then
							spider.savedCam = cam.CameraType
							pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
						end
					end
					return
				end
				-- GRUDADO: confirma que a superficie ainda ta ai
				local normal = spider.normal
				local confirm = workspace:Raycast(root.Position, normal * -3, params)
				if not confirm then
					spider.noHitTime = spider.noHitTime + dt
					if spider.noHitTime > 0.3 then detachSpider() end
					return
				end
				spider.noHitTime = 0
				spider.normal = confirm.Normal
				normal = confirm.Normal
				local isCeiling = spider.surface == "ceiling"
				-- movimento projetado no plano da superficie
				local along = moveDir - normal * moveDir:Dot(normal)
				if along.Magnitude > 0.1 then along = along.Unit end
				local speed = math.max(hum.WalkSpeed, 16)
				-- empurrando P/ DENTRO da parede: SOBE (escala a parede).
				-- "Cima" da superficie = Y do mundo projetado no plano.
				local climb = Vector3.new(0, 0, 0)
				if not isCeiling then
					local intoWall = moveDir:Dot(normal * -1)
					if intoWall > 0.2 then
						local up = Vector3.new(0, 1, 0)
						local surfUp = up - normal * up:Dot(normal)
						if surfUp.Magnitude > 0.1 then climb = surfUp.Unit * 6 * dt end
					end
				end
				local newPos = root.Position + along * speed * dt + climb
				-- gruda a 2.2 studs da superficie (projeta no plano,
				-- sem deriva: nao soma 2.2 a cada frame)
				local d = (newPos - confirm.Position):Dot(normal)
				newPos = newPos + normal * (2.2 - d)
				if isCeiling then
					-- teto: de cabeca p/ baixo, pendurado no teto
					local yaw = 0
					if cam then yaw = math.atan2(-cam.CFrame.LookVector.X, -cam.CFrame.LookVector.Z) end
					root.CFrame = CFrame.new(newPos) * CFrame.Angles(math.rad(180), yaw, 0)
					if cam then
						pcall(function()
							cam.CFrame = CFrame.new(newPos + Vector3.new(0, -6, 0) + cam.CFrame.LookVector * 4, newPos)
						end)
					end
				else
					-- parede: de costas p/ parede, olhando p/ fora
					root.CFrame = CFrame.new(newPos, newPos - normal)
					if cam then
						pcall(function()
							local camPos = newPos + normal * 9 + Vector3.new(0, 3, 0)
							cam.CFrame = CFrame.new(camPos, newPos)
						end)
					end
				end
			end)
		end)
	else
		if spiderConn then spiderConn:Disconnect() spiderConn = nil end
		detachSpider()
	end
	return state.spider
end

-- ---------- VISAO / ESP ----------
-- P/ CADA jogador do mapa: um Highlight no personagem + uma
-- placa (BillboardGui) em cima da cabeca com NOME, DISTANCIA em
-- studs e VIDA, visivel de longe (AlwaysOnTop, alcance alto).
-- Atualiza a cada 0.25s e quando jogador entra/sai. Desligar
-- destroi tudo.
local function clearESP()
	for _, e in ipairs(espItems) do
		pcall(function() if e.hl then e.hl:Destroy() end end)
		pcall(function() if e.gui then e.gui:Destroy() end end)
	end
	espItems = {}
	if espConn then espConn:Disconnect() espConn = nil end
end
local function addESPFor(plr)
	if plr == LocalPlayer then return end
	local char = plr.Character
	if not char then return end
	pcall(function()
		local hl = Instance.new("Highlight")
		hl.FillColor = C.btnOn
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.5
		hl.Parent = char
		local head = char:FindFirstChild("Head")
		if not head then return end
		local gui = Instance.new("BillboardGui")
		gui.Name = "NJGP_ESP"
		gui.Adornee = head
		gui.Size = UDim2.new(0, 200, 0, 50)
		gui.StudsOffset = Vector3.new(0, 3, 0)
		gui.AlwaysOnTop = true
		gui.MaxDistance = 10000
		gui.Parent = head
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextSize = 13
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextStrokeTransparency = 0
		label.Text = plr.DisplayName
		label.Parent = gui
		table.insert(espItems, {hl = hl, gui = gui, label = label, plr = plr})
	end)
end
local function toggleESP()
	state.esp = not state.esp
	clearESP()
	if state.esp then
		for _, plr in ipairs(Players:GetPlayers()) do
			addESPFor(plr)
		end
		local acc = 0
		if espConn then espConn:Disconnect() end
		espConn = RunService.RenderStepped:Connect(function(dt)
			if not state.esp then return end
			acc = acc + dt
			if acc < 0.25 then return end
			acc = 0
			local myChar = getCharacterNow()
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			for i = #espItems, 1, -1 do
				local e = espItems[i]
				local plr = e.plr
				local char = plr and plr.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local head = char and char:FindFirstChild("Head")
				if not hum or hum.Health <= 0 or not head or not e.gui.Parent then
					-- jogador saiu / morreu / sem cabeca: tira a placa dele
					pcall(function() if e.hl then e.hl:Destroy() end end)
					pcall(function() if e.gui then e.gui:Destroy() end end)
					table.remove(espItems, i)
				else
					local dist = 0
					if myRoot then dist = math.floor((head.Position - myRoot.Position).Magnitude) end
					e.label.Text = plr.DisplayName .. "  •  " .. dist .. "m  •  ❤️ " .. math.floor(hum.Health)
					-- se o personagem dele foi recriado, reanexa o Highlight
					if not e.hl.Parent then
						pcall(function()
							local hl = Instance.new("Highlight")
							hl.FillColor = C.btnOn
							hl.OutlineColor = Color3.fromRGB(255, 255, 255)
							hl.FillTransparency = 0.5
							hl.Parent = char
							e.hl = hl
						end)
					end
				end
			end
		end)
	end
	return state.esp
end
Players.PlayerAdded:Connect(function(plr)
	if state.esp then
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			if state.esp then addESPFor(plr) end
		end)
	end
end)
Players.PlayerRemoving:Connect(function(plr)
	for i = #espItems, 1, -1 do
		if espItems[i].plr == plr then
			pcall(function() if espItems[i].hl then espItems[i].hl:Destroy() end end)
			pcall(function() if espItems[i].gui then espItems[i].gui:Destroy() end end)
			table.remove(espItems, i)
		end
	end
end)

-- ---------- AVATAR / COPIAR AVATAR ----------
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
	-- so copia quem esta PERTO (ate 50 studs): sem limite, ele
	-- copiaria alguem do outro lado do mapa sem tu perceber
	if bestD > 50 then return nil end
	return best
end
-- Copia o avatar do jogador mais proximo, PECA POR PECA, direto
-- no TEU personagem (que replica p/ o servidor, entao os outros
-- jogadores veem o clone).
-- POR QUE MANUAL: na v3.2 o clone usava so hum:ApplyDescription(),
-- e esse chamado a partir de um LocalScript e bloqueado na maioria
-- dos jogos — apertar "Copiar avatar" nao fazia NADA. A copia
-- manual (acessorios, roupa, cores, rosto) nao depende dele.
-- O ApplyDescription continua sendo tentado como reforco (pcall),
-- e as animacoes sao copiadas do script Animate do alvo, se tiver.
-- Salva a tua aparencia antes p/ poder voltar. Limite honesto:
-- alguns jogos resetam o avatar no servidor, ai o clone nao segura.
local mySavedAvatar = nil -- aparencia original (p/ voltar ao avatar)
local selectedAvatarPlayer = nil -- jogador escolhido na lista
local function snapshotAvatar(char)
	local snap = {accessories = {}, shirt = nil, pants = nil, graphic = nil, colors = nil, face = nil}
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Accessory") then
			pcall(function() table.insert(snap.accessories, c:Clone()) end)
		end
	end
	local shirt = char:FindFirstChildOfClass("Shirt")
	if shirt then snap.shirt = shirt.ShirtTemplate end
	local pants = char:FindFirstChildOfClass("Pants")
	if pants then snap.pants = pants.PantsTemplate end
	local graphic = char:FindFirstChildOfClass("ShirtGraphic")
	if graphic then snap.graphic = graphic.Graphic end
	local bc = char:FindFirstChildOfClass("BodyColors")
	if bc then
		snap.colors = {
			HeadColor = bc.HeadColor, TorsoColor = bc.TorsoColor,
			LeftArmColor = bc.LeftArmColor, RightArmColor = bc.RightArmColor,
			LeftLegColor = bc.LeftLegColor, RightLegColor = bc.RightLegColor,
		}
	end
	local head = char:FindFirstChild("Head")
	if head then
		local face = head:FindFirstChildOfClass("Decal")
		if face then snap.face = face.Texture end
	end
	return snap
end
local function clearAccessories(char)
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Accessory") then pcall(function() c:Destroy() end) end
	end
end
local function applySnapshot(char, snap)
	-- acessorios: tira os teus, clona os do alvo
	clearAccessories(char)
	for _, acc in ipairs(snap.accessories or {}) do
		pcall(function()
			local copy = acc:Clone()
			copy.Parent = char
		end)
	end
	-- camisa / calca / grafico: clona a peca ou copia o template
	local function setClothing(className, field, template)
		local item = char:FindFirstChildOfClass(className)
		if template then
			if not item then
				item = Instance.new(className)
				item.Parent = char
			end
			pcall(function() item[field] = template end)
		elseif item then
			pcall(function() item:Destroy() end)
		end
	end
	setClothing("Shirt", "ShirtTemplate", snap.shirt)
	setClothing("Pants", "PantsTemplate", snap.pants)
	setClothing("ShirtGraphic", "Graphic", snap.graphic)
	-- cores do corpo
	if snap.colors then
		local bc = char:FindFirstChildOfClass("BodyColors")
		if not bc then
			bc = Instance.new("BodyColors")
			bc.Parent = char
		end
		pcall(function()
			bc.HeadColor = snap.colors.HeadColor
			bc.TorsoColor = snap.colors.TorsoColor
			bc.LeftArmColor = snap.colors.LeftArmColor
			bc.RightArmColor = snap.colors.RightArmColor
			bc.LeftLegColor = snap.colors.LeftLegColor
			bc.RightLegColor = snap.colors.RightLegColor
		end)
	end
	-- rosto: Decal da cabeca
	local head = char:FindFirstChild("Head")
	if head then
		local face = head:FindFirstChildOfClass("Decal")
		if snap.face then
			if not face then
				face = Instance.new("Decal")
				face.Name = "face"
				face.Parent = head
			end
			pcall(function() face.Texture = snap.face end)
		elseif face then
			pcall(function() face:Destroy() end)
		end
	end
end
local function copyAnimateIds(myChar, targetChar)
	-- Animacoes: copia os ids do script Animate do alvo p/ o teu,
	-- se os dois tiverem Animate. Best-effort, nunca quebra o clone.
	pcall(function()
		local myAnim = myChar:FindFirstChild("Animate")
		local targetAnim = targetChar:FindFirstChild("Animate")
		if not myAnim or not targetAnim then return end
		for _, v in ipairs(targetAnim:GetChildren()) do
			local mine = myAnim:FindFirstChild(v.Name)
			if mine and v.Value ~= nil and mine.Value ~= nil then
				pcall(function() mine.Value = v.Value end)
			end
		end
	end)
end
local function cloneAvatar(targetPlayer)
	local target = targetPlayer or findNearestPlayer()
	if not target or not target.Character then return false end
	local myChar = getCharacterNow()
	if not myChar then return false end
	local targetChar = target.Character
	local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
	if not targetHum or targetHum.Health <= 0 then return false end
	if not mySavedAvatar then
		mySavedAvatar = snapshotAvatar(myChar)
		pcall(function()
			local hum = myChar:FindFirstChildOfClass("Humanoid")
			if hum then mySavedDescription = hum:GetAppliedDescription() end
		end)
	end
	-- 1) reforco: tenta o ApplyDescription (na maioria dos jogos
	-- nao faz nada vindo de LocalScript, mas nao custa tentar)
	pcall(function()
		local hum = myChar:FindFirstChildOfClass("Humanoid")
		if hum then hum:ApplyDescription(targetHum:GetAppliedDescription()) end
	end)
	-- 2) caminho principal: copia manual, peca por peca
	local targetSnap = snapshotAvatar(targetChar)
	applySnapshot(myChar, targetSnap)
	copyAnimateIds(myChar, targetChar)
	return true
end
local function restoreAvatar()
	if not mySavedAvatar then return false end
	local myChar = getCharacterNow()
	if not myChar then return false end
	pcall(function()
		local hum = myChar:FindFirstChildOfClass("Humanoid")
		if hum and mySavedDescription then hum:ApplyDescription(mySavedDescription) end
	end)
	applySnapshot(myChar, mySavedAvatar)
	mySavedAvatar = nil
	mySavedDescription = nil
	return true
end

-- ============================================================
-- ABAS (so 1: Poderes — Visão e Avatar agora ficam dentro de Poderes)
-- ============================================================
-- PODERES
do
	local tab = tabs["Poderes"]
	addLabel(tab, "Voar:")
	addToggle(tab, "Voar", function() return state.fly end, toggleFly)
	addSub(tab, "Joystick empurra p/ frente = voa p/ onde tu olha. Botão de pular = sobe. Vai e volta suave, inclinando p/ frente.")
	addSlider(tab, "Velocidade de Voo", 10, 150, 50, function(v) state.flySpeed = v end)
	addLabel(tab, "Velocidade:")
	local _, setSpeedSlider = addSlider(tab, "Velocidade", 16, 250, 16, setWalkSpeed)
	local function speedPreset(v)
		setWalkSpeed(v)
		if setSpeedSlider then setSpeedSlider(v) end
	end
	local b1 = addButton(tab, "Normal 16")
	b1.MouseButton1Click:Connect(function() speedPreset(16) end)
	local b2 = addButton(tab, "Rápido 100")
	b2.MouseButton1Click:Connect(function() speedPreset(100) end)
	local b3 = addButton(tab, "Muito Rápido 200")
	b3.MouseButton1Click:Connect(function() speedPreset(200) end)
	addLabel(tab, "Super Pulo:")
	local _, setJumpSlider = addSlider(tab, "Força do Pulo", 50, 500, 50, setJumpPower)
	local function jumpPreset(v)
		setJumpPower(v)
		if setJumpSlider then setJumpSlider(v) end
	end
	local j1 = addButton(tab, "Normal 50")
	j1.MouseButton1Click:Connect(function() jumpPreset(50) end)
	local j2 = addButton(tab, "Alto 200")
	j2.MouseButton1Click:Connect(function() jumpPreset(200) end)
	local j3 = addButton(tab, "Super 400")
	j3.MouseButton1Click:Connect(function() jumpPreset(400) end)
	addToggle(tab, "Atravessar Paredes", function() return state.noclip end, toggleNoClip)
	addToggle(tab, "Homem-Aranha", function() return state.spider end, toggleSpider)
	addSub(tab, "Gruda na parede E no teto e anda na superfície. A câmera inclina junto. Sai sozinho quando acaba a superfície.")
	addToggle(tab, "Invisível", function() return state.invisible end, toggleInvisible)
	addSub(tab, "Loop invisível: reaplica a cada frame — se o jogo tentar te mostrar de novo, some de novo. Corpo, rosto, acessórios, efeitos e NOME somem. Pede p/ um amigo confirmar no jogo se ele te vê.")
	addLabel(tab, "Ver jogadores (ESP):")
	addToggle(tab, "Ver Jogadores", function() return state.esp end, toggleESP)
	addSub(tab, "Mostra TODOS os jogadores do mapa: uma marca vermelha no corpo e uma placa em cima da cabeça com o NOME, a DISTÂNCIA em studs e a VIDA, visível de longe. Atualiza sozinho quando alguém entra ou sai.")
	addLabel(tab, "Copiar avatar:")
	addSub(tab, "Escolhe um jogador na lista e aperta Transformar, ou copia o mais próximo de ti. Os outros te veem igual a ele.")
	-- LISTA DE JOGADORES DO SERVIDOR (rolavel, atualiza sozinha)
	local avatarList = Instance.new("ScrollingFrame")
	avatarList.Name = "AvatarList"
	avatarList.Size = UDim2.new(1, 0, 0, 96)
	avatarList.BackgroundColor3 = C.bg2
	avatarList.BackgroundTransparency = BG_TRANS
	avatarList.BorderSizePixel = 0
	avatarList.ScrollBarThickness = 3
	avatarList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	avatarList.CanvasSize = UDim2.new(0, 0, 0, 0)
	avatarList.Parent = tab
	corner(avatarList, 7)
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 3)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = avatarList
	local listPad = Instance.new("UIPadding")
	listPad.PaddingTop = UDim.new(0, 4)
	listPad.PaddingLeft = UDim.new(0, 4)
	listPad.PaddingRight = UDim.new(0, 4)
	listPad.PaddingBottom = UDim.new(0, 4)
	listPad.Parent = avatarList
	local function refreshAvatarList()
		for _, c in ipairs(avatarList:GetChildren()) do
			if c:IsA("TextButton") then pcall(function() c:Destroy() end) end
		end
		local players = Players:GetPlayers()
		table.sort(players, function(a, b) return a.DisplayName < b.DisplayName end)
		for _, plr in ipairs(players) do
			if plr ~= LocalPlayer then
				local row = Instance.new("TextButton")
				row.Size = UDim2.new(1, 0, 0, 26)
				row.BackgroundColor3 = (selectedAvatarPlayer == plr) and C.btnOn or C.btn
				row.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
				row.Font = Enum.Font.Gotham
				row.TextSize = 12
				row.TextColor3 = C.text
				row.Parent = avatarList
				corner(row, 6)
				row.MouseButton1Click:Connect(function()
					selectedAvatarPlayer = plr
					refreshAvatarList()
				end)
			end
		end
	end
	Players.PlayerAdded:Connect(function() refreshAvatarList() end)
	Players.PlayerRemoving:Connect(function(plr)
		if selectedAvatarPlayer == plr then selectedAvatarPlayer = nil end
		refreshAvatarList()
	end)
	-- atualiza a lista quando o painel abre
	pcall(function()
		main:GetPropertyChangedSignal("Visible"):Connect(function()
			if main.Visible then refreshAvatarList() end
		end)
	end)
	refreshAvatarList()
	local transformBtn = addButton(tab, "Transformar no selecionado 👤")
	transformBtn.MouseButton1Click:Connect(function()
		if not selectedAvatarPlayer then
			transformBtn.Text = "Escolhe um jogador na lista!"
			task.wait(1.5)
			transformBtn.Text = "Transformar no selecionado 👤"
			return
		end
		if cloneAvatar(selectedAvatarPlayer) then
			transformBtn.Text = "Virou " .. selectedAvatarPlayer.DisplayName .. "! ✓"
		else
			transformBtn.Text = "Não deu p/ copiar esse jogador"
		end
		task.wait(1.5)
		transformBtn.Text = "Transformar no selecionado 👤"
	end)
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
	addSub(tab, "Copia o avatar — roupa, rosto, cabelo, acessórios, cores do corpo e animações — peça por peça, direto no teu personagem, e os outros jogadores te veem igual a ele. Se o jogo resetar o avatar no servidor, o clone não segura. Só dentro do jogo: quando tu sai, volta ao normal.")
	-- ---------- SOBRE A VERSÃO (v3.6) ----------
	-- Se sair atualização nova e tu apertar "Não, depois" na
	-- notificação, a notícia FICA AQUI: versão atual, versão mais
	-- recente, o changelog e o botão "Atualizar agora".
	addLabel(tab, "Sobre a versão:")
	aboutCurrentLabel = addSub(tab, "Versão atual: " .. CURRENT_VERSION)
	aboutLatestLabel = addSub(tab, "Versão mais recente: — (a verificar)")
	aboutChangelogLabel = addSub(tab, "Novidades: —")
	aboutUpdateBtn = addButton(tab, "Verificar atualização 🔄")
	aboutUpdateBtn.MouseButton1Click:Connect(function()
		-- Se ja existe versao nova conhecida, o botao vira
		-- "Atualizar agora" e apertar inicia a atualizacao.
		-- Se nao, ele verifica o GitHub de novo e mostra o
		-- resultado (notificacao + "Sobre a versão").
		if updateState.latestVersion and isNewerVersion(updateState.latestVersion, CURRENT_VERSION) then
			startUpdateFlow()
			return
		end
		aboutUpdateBtn.Text = "A verificar..."
		local _, okCheck = safe(checkForUpdate)
		task.wait(0.5)
		if okCheck ~= true then
			aboutUpdateBtn.Text = "Falha ao verificar — tenta de novo"
			task.wait(1.5)
		end
		updateAboutSection()
	end)
end

-- ============================================================
-- SISTEMA DE ATUALIZACAO (v3.6) — funcoes
-- ============================================================
local function changelogText(changelog)
	if not changelog or #changelog == 0 then return "Sem novidades listadas." end
	local out = {}
	for _, line in ipairs(changelog) do
		table.insert(out, "• " .. line)
	end
	return table.concat(out, "\n")
end
updateAboutSection = function()
	if not aboutCurrentLabel then return end
	aboutCurrentLabel.Text = "Versão atual: " .. CURRENT_VERSION
	if updateState.latestVersion then
		aboutLatestLabel.Text = "Versão mais recente: " .. updateState.latestVersion
		aboutChangelogLabel.Text = "Novidades:\n" .. changelogText(updateState.latestChangelog)
		if isNewerVersion(updateState.latestVersion, CURRENT_VERSION) then
			aboutUpdateBtn.Text = "Atualizar agora ⬆ (v" .. updateState.latestVersion .. ")"
			aboutUpdateBtn.BackgroundColor3 = C.btnOn
		else
			aboutUpdateBtn.Text = "Já estás na versão mais recente! ✓"
			aboutUpdateBtn.BackgroundColor3 = C.btn
		end
	else
		aboutLatestLabel.Text = "Versão mais recente: — (a verificar)"
		aboutChangelogLabel.Text = "Novidades: —"
	end
end
hideUpdateNotification = function()
	updateNotif.Visible = false
end
showUpdateNotification = function(version, changelog)
	notifVersion.Text = "Nova versão: " .. version .. "  (tu tens a " .. CURRENT_VERSION .. ")"
	notifChangelog.Text = "Novidades:\n" .. changelogText(changelog)
	updateNotif.Visible = true
end
-- Tela de erro quando o reload falha: o painel antigo ja foi
-- destruido, entao cria uma GUI nova so com a mensagem.
local function showReloadError()
	pcall(function()
		local errGui = Instance.new("ScreenGui")
		errGui.Name = "NJ_GP_Erro"
		errGui.ResetOnSpawn = false
		errGui.Parent = PlayerGui
		local box = Instance.new("Frame")
		box.Size = UDim2.new(0, 280, 0, 90)
		box.Position = UDim2.new(0.5, -140, 0.5, -45)
		box.BackgroundColor3 = C.bg
		box.BorderSizePixel = 0
		box.Parent = errGui
		corner(box, 12)
		stroke(box, C.btnOn, 1.5)
		local lab = Instance.new("TextLabel")
		lab.Size = UDim2.new(1, -20, 1, -20)
		lab.Position = UDim2.new(0, 10, 0, 10)
		lab.BackgroundTransparency = 1
		lab.Text = "💀 Falha ao atualizar — executa o loadstring de novo"
		lab.Font = Enum.Font.GothamBold
		lab.TextSize = 13
		lab.TextColor3 = C.text
		lab.TextWrapped = true
		lab.Parent = box
	end)
end
local GLITCH_CHARS = "01#@$%&<>!?/\\|_█▓▒░01NJGP"
local function randomGlitchString()
	local s = {}
	for _ = 1, 24 do
		local i = math.random(1, #GLITCH_CHARS)
		table.insert(s, GLITCH_CHARS:sub(i, i))
	end
	return table.concat(s)
end
startUpdateFlow = function()
	if updateState.updating then return end
	updateState.updating = true
	hideUpdateNotification()
	-- 1) Baixa o codigo novo ANTES da animacao, p/ validar. Se
	-- falhar aqui, nao destroi nada: avisa e volta o painel.
	local okFetch, code = pcall(function() return game:HttpGet(SCRIPT_URL) end)
	if not okFetch or type(code) ~= "string" or #code < 100 then
		updateState.updating = false
		notifVersion.Text = "Falha ao baixar a atualização — tenta de novo"
		notifChangelog.Text = "Não consegui baixar a versão nova. Verifica a internet e aperta \"Atualizar agora\" em \"Sobre a versão\" de novo."
		updateNotif.Visible = true
		return
	end
	updateState.newCode = code
	-- 2) Animacao de hack: glitch na tela toda por 60 segundos.
	main.Visible = false
	floatBtn.Visible = false
	updateOverlay.Visible = true
	task.spawn(function()
		while updateState.updating do
			overlayGlitch.Text = randomGlitchString()
			if math.random() > 0.5 then
				updateOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			else
				updateOverlay.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
			end
			task.wait(0.1)
		end
	end)
	for i = UPDATE_ANIM_SECONDS, 1, -1 do
		overlayCountdown.Text = i .. "s"
		overlayFill.Size = UDim2.new((UPDATE_ANIM_SECONDS - i + 1) / UPDATE_ANIM_SECONDS, 0, 1, 0)
		task.wait(1)
	end
	updateOverlay.Visible = false
	updateState.updating = false
	-- 3) Destroi a GUI velha COMPLETAMENTE e recarrega o script
	-- novo pelo mesmo loadstring de sempre.
	pcall(function() screenGui:Destroy() end)
	local okRun = pcall(function()
		local fn = loadstring(game:HttpGet(SCRIPT_URL))
		fn()
	end)
	if not okRun then
		showReloadError()
	end
end
checkForUpdate = function()
	if updateState.updating then return false end
	-- Se a busca falhar (sem internet, HttpGet bloqueado), nao
	-- faz nada e tenta de novo no proximo ciclo — nunca quebra
	-- o painel e nunca enche a tela de erro.
	local ok, body = pcall(function() return game:HttpGet(VERSION_URL) end)
	if not ok or type(body) ~= "string" or body == "" then return false end
	local version, changelog = parseVersionText(body)
	if not version then return false end
	updateState.latestVersion = version
	updateState.latestChangelog = changelog
	updateAboutSection()
	-- So mostra a notificacao UMA vez por versao nova. Se o
	-- usuario apertar Nao / fechar, a noticia fica guardada em
	-- "Sobre a versão" e nao aparece de novo sozinha.
	if isNewerVersion(version, CURRENT_VERSION) and updateState.notifiedFor ~= version then
		updateState.notifiedFor = version
		showUpdateNotification(version, changelog)
	end
	return true
end
notifYes.MouseButton1Click:Connect(function() safe(startUpdateFlow) end)
notifNo.MouseButton1Click:Connect(function()
	hideUpdateNotification()
	updateAboutSection()
end)
notifClose.MouseButton1Click:Connect(function()
	hideUpdateNotification()
	updateAboutSection()
end)

-- ============================================================
-- ABRIR / FECHAR / MINIMIZAR
-- ============================================================
showTab("Poderes")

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
		pcall(function() hum.JumpHeight = state.jumpPower * 0.144 end)
		pcall(function() hum.UseJumpPower = true end)
		if state.invisible then task.wait(0.2) applyInvisible() end
		if state.fly then startFlyPhysics() end
	end)
end)

-- ---------- SEQUENCIA DE ENTRADA ----------
-- 1) tela de carregamento ~2.5s (bolinhas + barra + @0neajx)
-- 2) some o loading, aparece o toast "NJ GP entrou" e toca um sininho (dindon)
-- 3) abre o painel
print("[NJ GP] v3.7 carregado.")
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
playBellSound()
task.wait(1.2)
toast.Visible = false
showPanel()
-- SISTEMA DE ATUALIZACAO (v3.6): verifica agora e depois a cada
-- 60 segundos (quase tempo real). Se nao apertar nada na
-- notificacao, NADA atualiza — o painel segue na versao velha.
updateAboutSection()
safe(checkForUpdate)
task.spawn(function()
	while true do
		task.wait(UPDATE_CHECK_INTERVAL)
		safe(checkForUpdate)
	end
end)
