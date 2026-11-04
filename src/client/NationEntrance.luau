--!nocheck
-- Entradas visuais cancelaveis para o palco de selecao de pais.
local TweenService = game:GetService("TweenService")

local NationEntrance = {}
NationEntrance.__index = NationEntrance

local function toColor(value, fallback)
	if typeof(value) == "Color3" then
		return value
	end
	if type(value) == "table" then
		return Color3.fromRGB(value[1] or value.r or 150, value[2] or value.g or 160, value[3] or value.b or 170)
	end
	return fallback or Color3.fromRGB(120, 130, 140)
end

local function frame(parent, props)
	local item = Instance.new("Frame")
	item.BorderSizePixel = 0
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

function NationEntrance.new(stage)
	local self = setmetatable({}, NationEntrance)
	self.stage = stage
	self.version = 0
	self.tweens = {}
	self.idle = {}
	self.fx = frame(stage, {
		Name = "EntranceFx",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 81,
	})
	return self
end

function NationEntrance:_tween(item, info, goal)
	local tween = TweenService:Create(item, info, goal)
	self.tweens[#self.tweens + 1] = tween
	tween:Play()
	return tween
end

function NationEntrance:cancel()
	self.version += 1
	for _, tween in self.tweens do
		pcall(function()
			tween:Cancel()
		end)
	end
	table.clear(self.tweens)
	for _, tween in self.idle do
		pcall(function()
			tween:Cancel()
		end)
	end
	table.clear(self.idle)
	self.fx:ClearAllChildren()
end

-- Ambiente persistente atras do lider: halo pulsante, chao com reflexo e colchetes tecnicos.
function NationEntrance:_ambience(portrait, accent, duration)
	local holder = portrait.Parent
	if not holder then
		return
	end
	local halo = frame(holder, {
		Name = "Halo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.2, 0.2), BackgroundColor3 = accent, BackgroundTransparency = 1, ZIndex = 83,
	})
	Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)
	local haloIn = TweenService:Create(halo, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(0.82, 0.82), BackgroundTransparency = 0.86,
	})
	haloIn:Play()
	self.tweens[#self.tweens + 1] = haloIn
	local floor = frame(holder, {
		Name = "Floor", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.93),
		Size = UDim2.fromScale(0.1, 0.035), BackgroundColor3 = accent, BackgroundTransparency = 1, ZIndex = 83,
	})
	Instance.new("UICorner", floor).CornerRadius = UDim.new(1, 0)
	local floorIn = TweenService:Create(floor, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(0.52, 0.035), BackgroundTransparency = 0.55,
	})
	floorIn:Play()
	self.tweens[#self.tweens + 1] = floorIn
	-- colchetes de mira nos quatro cantos
	for _, corner in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do
		local bracket = frame(holder, {
			AnchorPoint = Vector2.new(corner[1], corner[2]), Position = UDim2.new(corner[1], corner[1] == 0 and 10 or -10, corner[2], corner[2] == 0 and 10 or -10),
			Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, ZIndex = 85,
		})
		local line = Instance.new("UIStroke")
		line.Color, line.Thickness, line.Transparency = accent, 2, 1
		line.Parent = bracket
		local bIn = TweenService:Create(bracket, TweenInfo.new(duration, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(18, 18) })
		local sIn = TweenService:Create(line, TweenInfo.new(duration), { Transparency = 0.35 })
		bIn:Play(); sIn:Play()
		self.tweens[#self.tweens + 1] = bIn
		self.tweens[#self.tweens + 1] = sIn
	end
end

local function scanLine(parent, horizontal, accent, z)
	return frame(parent, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = horizontal and UDim2.fromScale(-0.1, 0.5) or UDim2.fromScale(0.5, 1.1),
		Size = horizontal and UDim2.fromScale(0.16, 1.1) or UDim2.fromScale(1.1, 0.12),
		BackgroundColor3 = accent,
		BackgroundTransparency = 0.24,
		ZIndex = z,
	})
end

function NationEntrance:play(profile, portrait)
	self:cancel()
	local version = self.version
	local entrance = profile.entrance or {}
	local kind = entrance.kind or "horizontalScan"
	local duration = entrance.duration or 0.72
	local palette = profile.palette or {}
	local accent = toColor(palette.accent, Color3.fromRGB(110, 190, 180))
	local fast = TweenInfo.new(duration * 0.72, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	portrait.GroupTransparency = 1
	portrait.Rotation = 0
	portrait.Position = UDim2.fromScale(0.5, 0.56)
	portrait.Size = UDim2.fromScale(0.56, 0.74)

	if kind == "radialPulse" then
		portrait.Size = UDim2.fromScale(0.42, 0.58)
		for i = 1, 3 do
			local ring = frame(self.fx, {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.06, 0.06),
				BackgroundTransparency = 1, ZIndex = 82,
			})
			local stroke = Instance.new("UIStroke")
			stroke.Color = accent
			stroke.Thickness = 3 - i * 0.4
			stroke.Transparency = 0.08 + i * 0.16
			stroke.Parent = ring
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(1, 0)
			round.Parent = ring
			self:_tween(ring, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, (i - 1) * 0.06), { Size = UDim2.fromScale(0.9, 0.9) })
			self:_tween(stroke, TweenInfo.new(duration * 0.9), { Transparency = 1 })
		end
	elseif kind == "verticalStamp" then
		portrait.Size = UDim2.fromScale(0.5, 0.66)
		for i = 1, 7 do
			local line = frame(self.fx, { Position = UDim2.fromScale(i / 8, -0.2), Size = UDim2.fromScale(0.004, 1.4), BackgroundColor3 = accent, BackgroundTransparency = 0.74, ZIndex = 81 })
			self:_tween(line, TweenInfo.new(duration * 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, i * 0.025), { Position = UDim2.fromScale(i / 8, 0) })
		end
		local stamp = scanLine(self.fx, false, accent, 83)
		self:_tween(stamp, TweenInfo.new(duration * 0.58, Enum.EasingStyle.Quad), { Position = UDim2.fromScale(0.5, 0.34), BackgroundTransparency = 0.86 })
	elseif kind == "coldSweep" then
		portrait.Position = UDim2.fromScale(0.38, 0.56)
		for i = 1, 6 do
			local block = frame(self.fx, { Position = UDim2.fromScale(-0.35 + i * 0.05, i * 0.12), Size = UDim2.fromScale(0.42, 0.06), Rotation = -18, BackgroundColor3 = accent, BackgroundTransparency = 0.56, ZIndex = 82 })
			self:_tween(block, TweenInfo.new(duration * 0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, i * 0.025), { Position = UDim2.fromScale(0.85, i * 0.12), BackgroundTransparency = 0.9 })
		end
	elseif kind == "precisionGrid" then
		for i = 1, 5 do
			local h = frame(self.fx, { Position = UDim2.fromScale(0, i / 6), Size = UDim2.fromScale(0, 0.003), BackgroundColor3 = accent, BackgroundTransparency = 0.58, ZIndex = 81 })
			local v = frame(self.fx, { Position = UDim2.fromScale(i / 6, 0), Size = UDim2.fromScale(0.003, 0), BackgroundColor3 = accent, BackgroundTransparency = 0.58, ZIndex = 81 })
			self:_tween(h, TweenInfo.new(duration * 0.48, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, 0.003) })
			self:_tween(v, TweenInfo.new(duration * 0.48, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(0.003, 1) })
		end
	elseif kind == "risingDisc" then
		portrait.Position = UDim2.fromScale(0.5, 0.66)
		local disc = frame(self.fx, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 1.05), Size = UDim2.fromScale(0.72, 0.72), BackgroundColor3 = accent, BackgroundTransparency = 0.76, ZIndex = 81 })
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = disc
		self:_tween(disc, TweenInfo.new(duration * 0.62, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.56), BackgroundTransparency = 0.88 })
	else -- horizontalScan
		portrait.Position = UDim2.fromScale(0.65, 0.56)
		local scan = scanLine(self.fx, true, accent, 83)
		self:_tween(scan, TweenInfo.new(duration * 0.58, Enum.EasingStyle.Quad), { Position = UDim2.fromScale(1.1, 0.5), BackgroundTransparency = 0.88 })
		for i = 1, 4 do
			local stripe = frame(self.fx, { Position = UDim2.fromScale(-0.25, 0.18 + i * 0.15), Size = UDim2.fromScale(0.24, 0.018), BackgroundColor3 = accent, BackgroundTransparency = 0.5, ZIndex = 82 })
			self:_tween(stripe, TweenInfo.new(duration * 0.62, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, i * 0.035), { Position = UDim2.fromScale(0.9, 0.18 + i * 0.15), BackgroundTransparency = 0.92 })
		end
	end

	self:_ambience(portrait, accent, duration)
	-- aterrissagem com leve overshoot em vez de parada seca
	self:_tween(portrait, TweenInfo.new(duration * 0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromScale(0.58, 0.76),
	})
	self:_tween(portrait, TweenInfo.new(duration * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 })
	task.delay(duration + 0.08, function()
		if self.version == version then
			self.fx:ClearAllChildren()
			table.clear(self.tweens)
			-- respiracao ociosa do lider e pulso do halo
			local bob = TweenService:Create(portrait, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				Position = UDim2.fromScale(0.5, 0.525),
			})
			bob:Play()
			self.idle[#self.idle + 1] = bob
			local halo = portrait.Parent and portrait.Parent:FindFirstChild("Halo")
			if halo then
				local pulse = TweenService:Create(halo, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
					Size = UDim2.fromScale(0.92, 0.92), BackgroundTransparency = 0.93,
				})
				pulse:Play()
				self.idle[#self.idle + 1] = pulse
			end
		end
	end)
end

function NationEntrance:destroy()
	self:cancel()
	self.fx:Destroy()
end

return NationEntrance
