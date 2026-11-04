--!nocheck
-- Fluxo de entrada: menu principal, busca visual e selecao de seis nacoes em destaque.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local NationProfiles = require(Shared:WaitForChild("NationProfiles"))
local FlagRenderer = require(script.Parent:WaitForChild("FlagRenderer"))
local Portraits = require(script.Parent:WaitForChild("Portraits"))
local NationEntrance = require(script.Parent:WaitForChild("NationEntrance"))

local NationMenu = {}
NationMenu.__index = NationMenu

local BG = Color3.fromRGB(11, 14, 18)
local SURFACE = Color3.fromRGB(20, 25, 32)
local SURFACE_ALT = Color3.fromRGB(27, 34, 43)
local BORDER = Color3.fromRGB(58, 70, 83)
local TEXT = Color3.fromRGB(242, 245, 247)
local MUTED = Color3.fromRGB(148, 160, 172)
local POSITIVE = Color3.fromRGB(89, 211, 155)
local NEGATIVE = Color3.fromRGB(240, 113, 120)
local DISABLED = Color3.fromRGB(88, 97, 107)
local WAR = Color3.fromRGB(240, 196, 84)

local function new(class, props, parent)
	local object = Instance.new(class)
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function corner(parent, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, transparency, thickness)
	return new("UIStroke", { Color = color or BORDER, Transparency = transparency or 0, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

local function label(parent, props)
	local item = new("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextColor3 = TEXT, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 84 }, parent)
	for key, value in props do item[key] = value end
	return item
end

local function asColor(value, fallback)
	if typeof(value) == "Color3" then return value end
	if type(value) == "table" then return Color3.fromRGB(value[1] or value.r or 120, value[2] or value.g or 130, value[3] or value.b or 140) end
	return fallback or MUTED
end

local ACCENTS = {
	["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["é"] = "e", ["ê"] = "e", ["è"] = "e", ["í"] = "i", ["î"] = "i",
	["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ö"] = "o", ["ú"] = "u", ["ü"] = "u", ["ç"] = "c", ["Á"] = "a", ["Â"] = "a", ["Ã"] = "a",
	["É"] = "e", ["Ê"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ú"] = "u", ["Ç"] = "c",
}
local function norm(value)
	value = string.gsub(value or "", "[\192-\255][\128-\191]*", function(character) return ACCENTS[character] or character end)
	return string.lower(value)
end

local function profileFor(name)
	return NationProfiles.get and NationProfiles.get(name) or (NationProfiles.BY_NAME and NationProfiles.BY_NAME[name])
end

local function soundSettings(kind)
	local defaults = {
		hover = { id = "rbxassetid://12221990", volume = 0.18, speed = 1.15 },
		select = { id = "rbxassetid://12222200", volume = 0.28, speed = 1.00 },
		confirm = { id = "rbxassetid://12221944", volume = 0.36, speed = 1.05 },
	}
	local configured = (Config.NATION_UI_SOUNDS or {})[kind]
	local result = defaults[kind]
	if type(configured) == "table" then
		result = { id = configured.id or configured.soundId or result.id, volume = configured.volume or result.volume, speed = configured.speed or configured.playbackSpeed or result.speed }
	elseif configured ~= nil and tostring(configured) ~= "" then
		result = { id = configured, volume = result.volume, speed = result.speed }
	end
	if type(result.id) == "number" then result.id = "rbxassetid://" .. result.id end
	return result
end

function NationMenu.new(parent, fmt, onConfirm, onFocus, options)
	local self = setmetatable({}, NationMenu)
	self.fmt, self.onConfirm, self.onFocus, self.options = fmt, onConfirm, onFocus, options or {}
	self.rows, self.selected, self.pending, self.query = {}, nil, nil, ""
	self.renderedSelection = nil
	self.flowState, self.flowVersion, self.lastHoverAt = "menu", 0, 0

	local overlay = new("Frame", { Name = "NationMenu", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(3, 5, 8), BackgroundTransparency = 0.08, BorderSizePixel = 0, Active = true, Visible = false, ZIndex = 75 }, parent)
	self.panel = overlay
	for i = 1, 11 do new("Frame", { Position = UDim2.fromScale(i / 12, 0), Size = UDim2.fromScale(0.001, 1), BackgroundColor3 = BORDER, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 76 }, overlay) end
	for i = 1, 7 do new("Frame", { Position = UDim2.fromScale(0, i / 8), Size = UDim2.fromScale(1, 0.0015), BackgroundColor3 = BORDER, BackgroundTransparency = 0.92, BorderSizePixel = 0, ZIndex = 76 }, overlay) end

	local shell = new("Frame", { Name = "Shell", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.94, 0.88), BackgroundColor3 = BG, BackgroundTransparency = 0.02, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 78 }, overlay)
	corner(shell, 16); stroke(shell, BORDER, 0.05, 1)
	new("UISizeConstraint", { MaxSize = Vector2.new(1120, 680), MinSize = Vector2.new(300, 360) }, shell)
	self.shell = shell
	local topBar = new("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = SURFACE, BorderSizePixel = 0, ZIndex = 79 }, shell)
	label(topBar, { Position = UDim2.fromOffset(20, 9), Size = UDim2.fromOffset(260, 24), Font = Enum.Font.GothamBlack, TextSize = 20, Text = "POLITICWAR" })
	self.statusLabel = label(topBar, { Position = UDim2.fromOffset(20, 32), Size = UDim2.new(1, -40, 0, 16), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = MUTED, Text = "SISTEMA DE COMANDO // PRONTO" })
	new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, 0), Size = UDim2.fromOffset(116, 3), BackgroundColor3 = BORDER, BorderSizePixel = 0, ZIndex = 80 }, topBar)

	self.menuPage = new("CanvasGroup", { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -58), BackgroundTransparency = 1, ZIndex = 80 }, shell)
	self.title = label(self.menuPage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.32), Size = UDim2.new(0.9, 0, 0, 60), Font = Enum.Font.GothamBlack, TextSize = 36, TextXAlignment = Enum.TextXAlignment.Center, Text = "DOMINE O MUNDO" })
	self.tagline = label(self.menuPage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.43), Size = UDim2.new(0.9, 0, 0, 42), Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = MUTED, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, Text = "ESCOLHA UMA NAÇÃO, ASSUMA O COMANDO E MUDE O CURSO DA HISTÓRIA" })
	local play = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.64), Size = UDim2.fromOffset(260, 54), BackgroundColor3 = TEXT, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBlack, TextColor3 = BG, TextSize = 18, Text = "JOGAR", ZIndex = 82 }, self.menuPage)
	corner(play, 8); local playStroke = stroke(play, TEXT, 0.1, 1)
	self.play = play
	TweenService:Create(playStroke, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.8 }):Play()
	play.MouseEnter:Connect(function() self:playSound("hover"); TweenService:Create(play, TweenInfo.new(0.12), { Size = UDim2.fromOffset(266, 56) }):Play(); playStroke.Thickness = 2 end)
	play.MouseLeave:Connect(function() TweenService:Create(play, TweenInfo.new(0.12), { Size = UDim2.fromOffset(260, 54) }):Play(); playStroke.Thickness = 1 end)
	play.Activated:Connect(function() self:playSound("select"); self:setFlowState("searching") end)

	self.searchPage = new("CanvasGroup", { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -58), BackgroundTransparency = 1, Visible = false, ZIndex = 80 }, shell)
	label(self.searchPage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.43), Size = UDim2.new(0.9, 0, 0, 40), Font = Enum.Font.GothamBlack, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Center, Text = "LOCALIZANDO CAMPO DE BATALHA" })
	self.searchSub = label(self.searchPage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.new(0.8, 0, 0, 28), TextSize = 12, TextColor3 = MUTED, TextXAlignment = Enum.TextXAlignment.Center, Text = "SINCRONIZANDO MAPA // VERIFICANDO NAÇÕES" })
	local scannerTrack = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.new(0.7, 0, 0, 4), BackgroundColor3 = SURFACE_ALT, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 81 }, self.searchPage)
	corner(scannerTrack, 3)
	self.scanner = new("Frame", { Position = UDim2.fromScale(-0.2, 0), Size = UDim2.fromScale(0.2, 1), BackgroundColor3 = TEXT, BorderSizePixel = 0, ZIndex = 82 }, scannerTrack)

	self.selectionPage = new("CanvasGroup", { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -58), BackgroundTransparency = 1, Visible = false, ZIndex = 80 }, shell)
	self.listPanel = new("Frame", { Position = UDim2.fromOffset(14, 14), Size = UDim2.new(0, 340, 1, -28), BackgroundColor3 = SURFACE, BorderSizePixel = 0, ZIndex = 81 }, self.selectionPage)
	corner(self.listPanel, 10); stroke(self.listPanel, BORDER, 0.35, 1)
	label(self.listPanel, { Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 24), Font = Enum.Font.GothamBlack, TextSize = 18, Text = "ESCOLHA SUA NAÇÃO" })
	self.subtitle = label(self.listPanel, { Position = UDim2.fromOffset(14, 37), Size = UDim2.new(1, -28, 0, 17), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = MUTED, Text = "PARTIDA ENCONTRADA // 6 PERFIS DISPONÍVEIS" })
	local search = new("TextBox", { Position = UDim2.fromOffset(14, 62), Size = UDim2.new(1, -28, 0, 40), BackgroundColor3 = SURFACE_ALT, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = TEXT, PlaceholderText = "BUSCAR PAÍS", PlaceholderColor3 = MUTED, Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 83 }, self.listPanel)
	corner(search, 7); new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, search)
	search:GetPropertyChangedSignal("Text"):Connect(function() self.query = norm(search.Text); self:refresh() end)
	self.list = new("ScrollingFrame", { Position = UDim2.fromOffset(8, 112), Size = UDim2.new(1, -16, 1, -120), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = MUTED, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 82 }, self.listPanel)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, self.list)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, self.list)

	self.stage = new("Frame", { Position = UDim2.fromOffset(368, 14), Size = UDim2.new(1, -382, 1, -28), BackgroundColor3 = SURFACE, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 81 }, self.selectionPage)
	corner(self.stage, 10); stroke(self.stage, BORDER, 0.35, 1)
	self.entrance = NationEntrance.new(self.stage)
	self.emptyState = label(self.stage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47), Size = UDim2.new(0.8, 0, 0, 60), TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = MUTED, Font = Enum.Font.GothamBold, TextSize = 15, Text = "SELECIONE UMA NAÇÃO PARA VISUALIZAR O LÍDER" })
	self.flag = new("Frame", { Position = UDim2.fromOffset(20, 18), Size = UDim2.fromOffset(66, 42), BackgroundTransparency = 1, ZIndex = 85 }, self.stage)
	self.countryLabel = label(self.stage, { Position = UDim2.fromOffset(100, 16), Size = UDim2.new(1, -120, 0, 30), Font = Enum.Font.GothamBlack, TextSize = 25, Text = "" })
	self.govLabel = label(self.stage, { Position = UDim2.fromOffset(100, 45), Size = UDim2.new(1, -120, 0, 20), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = MUTED, Text = "" })
	self.portraitHolder = new("Frame", { Position = UDim2.fromOffset(18, 72), Size = UDim2.new(0.55, -18, 1, -154), BackgroundColor3 = BG, BackgroundTransparency = 0.35, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 82 }, self.stage)
	corner(self.portraitHolder, 8)
	self.leaderLabel = label(self.stage, { Position = UDim2.new(0.55, 12, 0, 84), Size = UDim2.new(0.45, -30, 0, 28), Font = Enum.Font.GothamBlack, TextSize = 19, TextWrapped = true, Text = "" })
	self.titleLabel = label(self.stage, { Position = UDim2.new(0.55, 12, 0, 115), Size = UDim2.new(0.45, -30, 0, 34), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = MUTED, TextWrapped = true, Text = "" })
	self.bonusCard = new("CanvasGroup", { Position = UDim2.new(0.55, 12, 0, 164), Size = UDim2.new(0.45, -30, 0, 64), BackgroundColor3 = Color3.fromRGB(18, 48, 40), BorderSizePixel = 0, ZIndex = 83 }, self.stage)
	corner(self.bonusCard, 7); stroke(self.bonusCard, POSITIVE, 0.55, 1)
	label(self.bonusCard, { Position = UDim2.fromOffset(10, 7), Size = UDim2.new(1, -20, 0, 14), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = POSITIVE, Text = "BÔNUS NACIONAL" })
	self.bonusLabel = label(self.bonusCard, { Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -20, 0, 34), TextSize = 12, TextWrapped = true, Text = "" })
	self.penaltyCard = new("CanvasGroup", { Position = UDim2.new(0.55, 12, 0, 238), Size = UDim2.new(0.45, -30, 0, 64), BackgroundColor3 = Color3.fromRGB(58, 31, 35), BorderSizePixel = 0, ZIndex = 83 }, self.stage)
	corner(self.penaltyCard, 7); stroke(self.penaltyCard, NEGATIVE, 0.55, 1)
	label(self.penaltyCard, { Position = UDim2.fromOffset(10, 7), Size = UDim2.new(1, -20, 0, 14), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = NEGATIVE, Text = "PENALIDADE NACIONAL" })
	self.penaltyLabel = label(self.penaltyCard, { Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -20, 0, 34), TextSize = 12, TextWrapped = true, Text = "" })
	self.warCard = new("CanvasGroup", { Position = UDim2.new(0.55, 12, 0, 312), Size = UDim2.new(0.45, -30, 0, 70), BackgroundColor3 = Color3.fromRGB(52, 42, 18), BorderSizePixel = 0, ZIndex = 83 }, self.stage)
	corner(self.warCard, 7); stroke(self.warCard, WAR, 0.4, 1)
	label(self.warCard, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 12), Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = WAR, Text = "NOME DE GUERRA" })
	self.warName = label(self.warCard, { Position = UDim2.fromOffset(10, 19), Size = UDim2.new(1, -20, 0, 22), Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = WAR, Text = "" })
	self.warText = label(self.warCard, { Position = UDim2.fromOffset(10, 43), Size = UDim2.new(1, -20, 0, 22), TextSize = 12, TextWrapped = true, Text = "" })
	self.errorLabel = label(self.stage, { Position = UDim2.new(0.55, 12, 0, 314), Size = UDim2.new(0.45, -30, 0, 42), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(58, 32, 36), TextColor3 = NEGATIVE, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, Text = "", Visible = false })
	corner(self.errorLabel, 7)
	self.button = new("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18), Size = UDim2.new(0.45, -30, 0, 48), BackgroundColor3 = DISABLED, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBlack, TextColor3 = MUTED, TextSize = 14, Text = "SELECIONE UMA NAÇÃO", ZIndex = 86 }, self.stage)
	corner(self.button, 8)
	self.btnStroke = stroke(self.button, TEXT, 0.2, 2); self.btnStroke.Enabled = false
	TweenService:Create(self.btnStroke, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.85 }):Play()
	self.button.Activated:Connect(function() if self.selected and self.canPick and self.flowState == "selecting" then self.onConfirm(self.selected) end end)

	self.sounds = {}
	for _, kind in { "hover", "select", "confirm" } do
		local settings = soundSettings(kind)
		self.sounds[kind] = new("Sound", { Name = "NationUI_" .. kind, SoundId = settings.id, Volume = settings.volume, PlaybackSpeed = settings.speed, Looped = false }, SoundService)
	end
	self:buildAmbient()
	self.sizeConnection = overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:updateLayout() end)
	self:updateLayout(); self:setFlowState("menu")
	return self
end

-- Ambientacao: particulas subindo, varredura lenta e respiracao do fundo.
function NationMenu:buildAmbient()
	self.alive = true
	local layer = new("Frame", { Name = "Ambient", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 79 }, self.shell)
	local rng = Random.new(os.time())
	for _ = 1, 26 do
		local size, x = rng:NextInteger(2, 4), rng:NextNumber()
		local dot = new("Frame", { Size = UDim2.fromOffset(size, size), Position = UDim2.fromScale(x, 1.05), Rotation = 45, BackgroundColor3 = TEXT, BackgroundTransparency = 0.65 + rng:NextNumber() * 0.25, BorderSizePixel = 0, ZIndex = 79 }, layer)
		local speed, drift, y = rng:NextNumber(10, 20), rng:NextNumber(-0.06, 0.06), rng:NextNumber()
		task.spawn(function()
			while self.alive and dot.Parent do
				dot.Position = UDim2.fromScale(x, y)
				local tween = TweenService:Create(dot, TweenInfo.new(speed * (y + 0.05) / 1.1, Enum.EasingStyle.Linear), { Position = UDim2.fromScale(x + drift, -0.05) })
				tween:Play(); tween.Completed:Wait()
				y = 1.05
			end
		end)
	end
	local sweep = new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromScale(0, -0.05), BackgroundColor3 = TEXT, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 79 }, layer)
	self.sweepTween = TweenService:Create(sweep, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Position = UDim2.fromScale(0, 1.05) })
	self.sweepTween:Play()
	self.breathTween = TweenService:Create(self.panel, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.18 })
	self.breathTween:Play()
end

-- Entrada de pagina: fade + deslize curto.
function NationMenu:showPage(page)
	page.GroupTransparency, page.Position = 1, UDim2.fromOffset(0, 78)
	TweenService:Create(page, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0, Position = UDim2.fromOffset(0, 58) }):Play()
end

-- Maquina de escrever; um token por label evita duas animacoes brigando pelo mesmo texto.
local function typewrite(item, text, step)
	local token = (item:GetAttribute("tw") or 0) + 1
	item:SetAttribute("tw", token)
	item.Text, item.MaxVisibleGraphemes = text, 0
	task.spawn(function()
		for i = 1, utf8.len(text) or #text do
			if item:GetAttribute("tw") ~= token then return end
			item.MaxVisibleGraphemes = i
			task.wait(step or 0.03)
		end
		if item:GetAttribute("tw") == token then item.MaxVisibleGraphemes = -1 end
	end)
end

local function fadeIn(item, delay, property)
	property = property or "TextTransparency"
	item[property] = 1
	TweenService:Create(item, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, delay or 0), { [property] = 0 }):Play()
end

function NationMenu:playSound(kind)
	if kind == "hover" then
		if self.flowState == "searching" or self.flowState == "confirming" or os.clock() - self.lastHoverAt < 0.08 then return end
		self.lastHoverAt = os.clock()
	end
	local sound = self.sounds and self.sounds[kind]
	if sound and sound.SoundId ~= "" then sound:Stop(); sound.TimePosition = 0; sound:Play() end
end

function NationMenu:updateLayout()
	local mobile = self.panel.AbsoluteSize.X < 760
	if mobile then
		self.shell.Size = UDim2.fromScale(0.96, 0.94)
		self.listPanel.Position, self.listPanel.Size = UDim2.new(0, 10, 0.52, 0), UDim2.new(1, -20, 0.48, -10)
		self.stage.Position, self.stage.Size = UDim2.fromOffset(10, 8), UDim2.new(1, -20, 0.50, -8)
		self.portraitHolder.Size = UDim2.new(0.42, -12, 1, -94)
		self.leaderLabel.Position, self.titleLabel.Position = UDim2.new(0.42, 8, 0, 74), UDim2.new(0.42, 8, 0, 102)
		self.bonusCard.Position, self.bonusCard.Size = UDim2.new(0.42, 8, 0, 137), UDim2.new(0.58, -18, 0, 52)
		self.penaltyCard.Position, self.penaltyCard.Size = UDim2.new(0.42, 8, 0, 195), UDim2.new(0.58, -18, 0, 52)
		self.warCard.Position, self.warCard.Size = UDim2.new(0.42, 8, 0, 253), UDim2.new(0.58, -18, 0, 60)
			self.errorLabel.Position, self.errorLabel.Size = UDim2.new(0.42, 8, 0, 319), UDim2.new(0.58, -18, 0, 34)
		self.button.Position, self.button.Size = UDim2.new(1, -10, 1, -10), UDim2.new(0.58, -18, 0, 44)
	else
		self.shell.Size = UDim2.fromScale(0.94, 0.88)
		self.listPanel.Position, self.listPanel.Size = UDim2.fromOffset(14, 14), UDim2.new(0, 340, 1, -28)
		self.stage.Position, self.stage.Size = UDim2.fromOffset(368, 14), UDim2.new(1, -382, 1, -28)
		self.portraitHolder.Size = UDim2.new(0.55, -18, 1, -154)
		self.leaderLabel.Position, self.titleLabel.Position = UDim2.new(0.55, 12, 0, 84), UDim2.new(0.55, 12, 0, 115)
		self.bonusCard.Position, self.bonusCard.Size = UDim2.new(0.55, 12, 0, 164), UDim2.new(0.45, -30, 0, 64)
		self.penaltyCard.Position, self.penaltyCard.Size = UDim2.new(0.55, 12, 0, 238), UDim2.new(0.45, -30, 0, 64)
		self.warCard.Position, self.warCard.Size = UDim2.new(0.55, 12, 0, 312), UDim2.new(0.45, -30, 0, 70)
			self.errorLabel.Position, self.errorLabel.Size = UDim2.new(0.55, 12, 0, 390), UDim2.new(0.45, -30, 0, 42)
		self.button.Position, self.button.Size = UDim2.new(1, -18, 1, -18), UDim2.new(0.45, -30, 0, 48)
	end
end

function NationMenu:setFlowState(state)
	self.flowVersion += 1
	local version = self.flowVersion
	self.flowState = state
	self.menuPage.Visible, self.searchPage.Visible = state == "menu", state == "searching"
	self.selectionPage.Visible = state == "selecting" or state == "confirming"
	self.statusLabel.Text = "SISTEMA DE COMANDO // " .. string.upper(state)
	if self.scannerTween then self.scannerTween:Cancel(); self.scannerTween = nil end
	local page = ({ menu = self.menuPage, searching = self.searchPage })[state]
	if state == "selecting" and self.lastState == "searching" then page = self.selectionPage end
	if page then self:showPage(page) end
	self.lastState = state
	if state == "menu" then
		typewrite(self.title, "DOMINE O MUNDO", 0.045)
		fadeIn(self.tagline, 0.7); fadeIn(self.play, 0.9, "BackgroundTransparency"); fadeIn(self.play, 0.9)
	elseif state == "searching" then
		local messages = { "SINCRONIZANDO MAPA // VERIFICANDO NAÇÕES", "ESTABELECENDO LINK SEGURO // CRIPTOGRAFIA ATIVA", "VARRENDO SALAS ATIVAS // LATÊNCIA OK", "PARTIDA ENCONTRADA // PREPARANDO COMANDO" }
		task.spawn(function()
			for _, message in messages do
				if self.flowVersion ~= version then return end
				self.searchSub.Text = message
				task.wait(math.max(0.2, (Config.NATION_SEARCH_DURATION or 1.4) / #messages))
			end
		end)
		self.scanner.Position = UDim2.fromScale(-0.2, 0)
		self.scannerTween = TweenService:Create(self.scanner, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1), { Position = UDim2.fromScale(1, 0) })
		self.scannerTween:Play()
		task.delay(Config.NATION_SEARCH_DURATION or 1.4, function() if self.flowVersion == version and self.panel.Visible then self:setFlowState("selecting"); self:refresh(); self:animateRows() end end)
	elseif state == "selecting" then
		self:refreshSelection()
	elseif state == "confirming" then
		self.canPick = false; self.button.Text = "ASSUMINDO COMANDO..."; self.button.BackgroundColor3 = DISABLED; self.button.TextColor3 = TEXT
	end
end

function NationMenu:setVisible(value)
	local wasVisible = self.panel.Visible
	self.panel.Visible = value
	if value and not wasVisible and (self.flowState == "complete" or self.flowState == "hidden") then
		self.pending, self.selected, self.renderedSelection = nil, nil, nil
		self.portraitHolder:ClearAllChildren()
		corner(self.portraitHolder, 8)
		self:setFlowState("menu")
	elseif not value and wasVisible then
		self.flowVersion += 1; self.entrance:cancel(); self.flowState = "hidden"
	end
end
function NationMenu:isVisible() return self.panel.Visible end
function NationMenu:isConfirming() return self.flowState == "confirming" end

function NationMenu:canSelect(id)
	for _, nation in self.nations or {} do if nation.i == id then return profileFor(nation.n) ~= nil end end
	return false
end

local function makeRow(self, id)
	local row = new("TextButton", { Name = "Nation_" .. id, Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = SURFACE_ALT, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 83 }, self.list)
	corner(row, 8)
	local selectionStroke = stroke(row, TEXT, 0.15, 2); selectionStroke.Enabled = false
	local flag = new("Frame", { Position = UDim2.fromOffset(10, 18), Size = UDim2.fromOffset(44, 28), BackgroundTransparency = 1, ZIndex = 84 }, row)
	local name = label(row, { Position = UDim2.fromOffset(66, 9), Size = UDim2.new(1, -76, 0, 24), Font = Enum.Font.GothamBold, TextSize = 15, Text = "" })
	local status = label(row, { Position = UDim2.fromOffset(66, 34), Size = UDim2.new(1, -76, 0, 18), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = MUTED, Text = "" })
	row.MouseEnter:Connect(function() self:playSound("hover"); if self.selected ~= id then row.BackgroundColor3 = SURFACE_ALT:Lerp(TEXT, 0.06) end end)
	row.MouseLeave:Connect(function() if self.selected ~= id then row.BackgroundColor3 = SURFACE_ALT end end)
	row.Activated:Connect(function() if self.flowState == "selecting" then self:select(id); if self.onFocus then self.onFocus(id) end end end)
	local scale = new("UIScale", { Scale = 1 }, row)
	local result = { scale = scale, row = row, flag = flag, name = name, status = status, stroke = selectionStroke }
	self.rows[id] = result
	return result
end

function NationMenu:update(nations, land, phaseText)
	self.nations, self.land = nations, land
	if phaseText and self.flowState == "selecting" then self.subtitle.Text = phaseText end
	if self.panel.Visible then self:refresh() end
end

function NationMenu:animateRows()
	local index = 0
	for _, row in self.rows do
		index += 1
		row.scale.Scale = 0.82
		TweenService:Create(row.scale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, index * 0.07), { Scale = 1 }):Play()
	end
end

function NationMenu:refresh()
	if not self.nations then return end
	local orderByName = {}
	for index, name in NationProfiles.ORDER or {} do orderByName[name] = index end
	local featured = {}
	for _, nation in self.nations do if profileFor(nation.n) then featured[#featured + 1] = nation end end
	table.sort(featured, function(a, b) return (orderByName[a.n] or 999) < (orderByName[b.n] or 999) end)
	local seen = {}
	for index, nation in featured do
		local row = self.rows[nation.i] or makeRow(self, nation.i)
		local profile = profileFor(nation.n); seen[nation.i] = true
		row.row.LayoutOrder, row.row.Visible = index, self.query == "" or string.find(norm(nation.n), self.query, 1, true) ~= nil
		row.name.Text = nation.n
		local taken = (nation.u or 0) > 0
		row.status.Text = taken and ("OCUPADO POR " .. string.upper(nation.pl or "JOGADOR")) or "LIVRE // TOQUE PARA INSPECIONAR"
		row.status.TextColor3, row.row.BackgroundTransparency, row.name.TextColor3 = taken and MUTED or POSITIVE, taken and 0.4 or 0, taken and MUTED or TEXT
		row.stroke.Enabled = self.selected == nation.i
		FlagRenderer.render(row.flag, profile.flag)
	end
	for id, row in self.rows do if not seen[id] then row.row:Destroy(); self.rows[id] = nil end end
	self:refreshSelection()
end

function NationMenu:select(id)
	if not self:canSelect(id) or self.flowState == "confirming" then return end
	self.selected, self.errorLabel.Visible = id, false
	for rowId, row in self.rows do
		local selected = rowId == id; row.stroke.Enabled = selected; row.row.BackgroundColor3 = selected and SURFACE_ALT:Lerp(TEXT, 0.10) or SURFACE_ALT
	end
	self:playSound("select"); self:refreshSelection()
end

function NationMenu:refreshSelection()
	self:_refreshSelection()
	self.btnStroke.Enabled = self.canPick == true
end

function NationMenu:_refreshSelection()
	local nation
	for _, item in self.nations or {} do if item.i == self.selected then nation = item; break end end
	local profile = nation and profileFor(nation.n)
	if not nation or not profile then
		self.renderedSelection = nil
		self.canPick = false; self.emptyState.Visible = true; self.button.Text = "SELECIONE UMA NAÇÃO"; self.button.BackgroundColor3 = DISABLED; self.button.TextColor3 = MUTED; return
	end
	self.emptyState.Visible = false
	if self.renderedSelection ~= nation.i then
		self.renderedSelection = nation.i
		self.countryLabel.Text = nation.n
		local government, leader = profile.government or {}, profile.leader or {}
		self.govLabel.Text = string.upper(government.label or government.name or "GOVERNO")
		self.leaderLabel.Text = leader.name or "LÍDER NACIONAL"
		self.titleLabel.Text = string.upper((leader.title or "LÍDER") .. " // " .. (government.label or government.name or "GOVERNO"))
		self.bonusLabel.Text = (profile.bonus and profile.bonus.text) or "Bônus nacional"
		self.penaltyLabel.Text = (profile.penalty and profile.penalty.text) or "Penalidade nacional"
			self.warName.Text = string.upper((profile.war and profile.war.name) or "SEM NOME")
			self.warText.Text = (profile.war and profile.war.text) or ""
		FlagRenderer.render(self.flag, profile.flag)
		self.portraitHolder:ClearAllChildren(); corner(self.portraitHolder, 8)
		typewrite(self.countryLabel, nation.n, 0.025)
		fadeIn(self.govLabel, 0.15); fadeIn(self.leaderLabel, 0.25); fadeIn(self.titleLabel, 0.35)
		fadeIn(self.bonusCard, 0.45, "GroupTransparency"); fadeIn(self.penaltyCard, 0.6, "GroupTransparency"); fadeIn(self.warCard, 0.75, "GroupTransparency")
		self.entrance:play(profile, Portraits.makeLeader(self.portraitHolder, profile))
	end
	local taken = (nation.u or 0) > 0
	if self.flowState == "confirming" then
		self.canPick = false
		self.button.Text, self.button.BackgroundColor3, self.button.TextColor3 = "ASSUMINDO COMANDO...", DISABLED, TEXT
		return
	end
	self.canPick = not taken and self.flowState == "selecting"
	if taken then
		self.button.Text, self.button.BackgroundColor3, self.button.TextColor3 = "PAÍS INDISPONÍVEL", DISABLED, MUTED
	else
		local accent = asColor((profile.palette or {}).accent, TEXT)
		self.button.Text, self.button.BackgroundColor3 = "CONFIRMAR " .. string.upper(nation.n), accent
		self.button.TextColor3 = if accent.R + accent.G + accent.B > 1.7 then BG else TEXT
	end
end

function NationMenu:confirmFx()
	local flash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = TEXT, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 120 }, self.stage)
	local tween = TweenService:Create(flash, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
	tween.Completed:Once(function() flash:Destroy() end); tween:Play()
	local ring = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.3, 0.5), Size = UDim2.fromScale(0.1, 0.1), BackgroundTransparency = 1, ZIndex = 119 }, self.stage)
	local ringStroke = stroke(ring, TEXT, 0, 3); new("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	local ringTween = TweenService:Create(ring, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1.6, 1.6) })
	ringTween.Completed:Once(function() ring:Destroy() end); ringTween:Play()
	TweenService:Create(ringStroke, TweenInfo.new(0.7), { Transparency = 1 }):Play()
	task.spawn(function()
		for i = 1, 8 do
			if not self.shell.Parent then return end
			local falloff = (9 - i) / 8
			self.shell.Position = UDim2.new(0.5, math.random(-5, 5) * falloff, 0.5, math.random(-4, 4) * falloff)
			task.wait(0.03)
		end
		self.shell.Position = UDim2.fromScale(0.5, 0.5)
	end)
end

function NationMenu:setConfirming(id)
	if self.flowState ~= "selecting" or not self.canPick or id ~= self.selected then return false end
	self.pending, self.errorLabel.Visible = id, false
	self:playSound("confirm"); self:setFlowState("confirming"); self:confirmFx()
	task.delay(Config.NATION_CONFIRM_TIMEOUT or 6, function()
		if self.flowState == "confirming" and self.pending == id then
			self:resolveConfirm(false, "O SERVIDOR NÃO CONFIRMOU A ESCOLHA. TENTE NOVAMENTE.")
		end
	end)
	return true
end

function NationMenu:resolveConfirm(success, message)
	if self.flowState ~= "confirming" then return end
	if success then
		self.pending, self.flowState, self.panel.Visible = nil, "complete", false; self.entrance:cancel()
	else
		self.pending = nil; self:setFlowState("selecting")
		self.errorLabel.Text = string.upper(message or "NÃO FOI POSSÍVEL CONFIRMAR. TENTE NOVAMENTE."); self.errorLabel.Visible = true; self:refreshSelection()
	end
end

function NationMenu:destroy()
	if self.sizeConnection then self.sizeConnection:Disconnect() end
	self.alive = false
	if self.scannerTween then self.scannerTween:Cancel() end
	if self.sweepTween then self.sweepTween:Cancel() end
	if self.breathTween then self.breathTween:Cancel() end
	self.entrance:destroy()
	for _, sound in self.sounds or {} do sound:Destroy() end
	self.panel:Destroy()
end

return NationMenu
