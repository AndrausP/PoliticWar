--!nocheck
-- Busto 3D estilo Roblox (peito para cima) renderizado em ViewportFrame.
-- Usa so Parts (sem assets externos): cabeca cilindrica, torso, bracos, rosto, cabelo e terno por perfil.
-- Animacao: respiracao, olhar lento para os lados e piscadas.
local RunService = game:GetService("RunService")

local Leader3D = {}

local DEFAULT_SKIN = Color3.fromRGB(240, 196, 150)
local DEFAULT_HAIR = Color3.fromRGB(50, 36, 28)

local function color(value, fallback)
	if typeof(value) == "Color3" then
		return value
	end
	if type(value) == "table" then
		return Color3.fromRGB(value[1] or value.r or 128, value[2] or value.g or 128, value[3] or value.b or 128)
	end
	return fallback
end

local function darker(c, amount)
	return c:Lerp(Color3.new(0, 0, 0), amount)
end

function Leader3D.make(parent, profile)
	local leader = profile.leader or {}
	local palette = profile.palette or {}
	local accent = color(palette.accent, Color3.fromRGB(80, 160, 150))
	local secondary = color(palette.secondary, Color3.fromRGB(230, 230, 230))
	local military = leader.military == true
	local suit = color(palette.primary, Color3.fromRGB(64, 72, 82))
	if military then
		suit = suit:Lerp(Color3.fromRGB(70, 82, 64), 0.45)
	end
	local skin = color(leader.skin, DEFAULT_SKIN)
	local hairColor = color(leader.hairColor, DEFAULT_HAIR)
	local hair = leader.hair or "short"
	local mood = leader.mood
	if type(mood) ~= "number" then
		mood = ({ calm = 0.35, firm = 0, focused = 0.1, stern = -0.45, precise = 0.05 })[mood] or 0.15
	end

	local root = Instance.new("CanvasGroup")
	root.Name = "LeaderAvatar"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.54)
	root.Size = UDim2.fromScale(0.58, 0.76)
	root.BackgroundTransparency = 1
	root.GroupTransparency = 0
	root.ZIndex = leader.z or 84

	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Bust3D"
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundTransparency = 1
	viewport.BorderSizePixel = 0
	viewport.Ambient = Color3.fromRGB(150, 155, 165)
	viewport.LightColor = Color3.fromRGB(255, 244, 230)
	viewport.LightDirection = Vector3.new(0.55, -0.65, 1)
	viewport.ZIndex = root.ZIndex
	viewport.Parent = root

	local model = Instance.new("Model")
	model.Name = "Bust"
	model.Parent = viewport

	-- cada peca guarda a posicao local do grupo (corpo ou cabeca) para animar por CFrame
	local pieces = { body = {}, head = {} }
	local function add(group, name, size, localCF, tint, shape, material)
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
		part.Size = size
		part.Color = tint
		part.Material = material or Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if shape then
			part.Shape = shape
		end
		part.CFrame = localCF
		part.Parent = model
		pieces[group][#pieces[group] + 1] = { part = part, base = localCF }
		return part
	end
	local upright = CFrame.Angles(0, 0, math.pi / 2) -- cilindro de pe (eixo X vira eixo Y)

	-- ===== corpo (coordenadas de mundo em repouso; o pescoco fica em y = 1) =====
	local torso = add("body", "Torso", Vector3.new(2, 2.6, 1), CFrame.new(0, -0.3, 0), suit)
	local armL = add("body", "ArmL", Vector3.new(1, 2.6, 1), CFrame.new(1.55, -0.3, 0), darker(suit, 0.08))
	local armR = add("body", "ArmR", Vector3.new(1, 2.6, 1), CFrame.new(-1.55, -0.3, 0), darker(suit, 0.08))
	add("body", "Neck", Vector3.new(0.5, 0.3, 0.5), CFrame.new(0, 1.05, 0), skin)
	add("body", "Shirt", Vector3.new(0.9, 0.75, 0.06), CFrame.new(0, 0.6, -0.51), Color3.fromRGB(236, 238, 242))
	add("body", "LapelL", Vector3.new(0.5, 1.2, 0.07), CFrame.new(0.58, 0.3, -0.52) * CFrame.Angles(0, 0, math.rad(-14)), darker(suit, 0.22))
	add("body", "LapelR", Vector3.new(0.5, 1.2, 0.07), CFrame.new(-0.58, 0.3, -0.52) * CFrame.Angles(0, 0, math.rad(14)), darker(suit, 0.22))
	add("body", "TieKnot", Vector3.new(0.24, 0.2, 0.09), CFrame.new(0, 0.82, -0.55), accent)
	add("body", "Tie", Vector3.new(0.2, 1.15, 0.08), CFrame.new(0, 0.2, -0.55), accent)
	add("body", "Pin", Vector3.new(0.2, 0.13, 0.05), CFrame.new(-0.7, 0.55, -0.57), secondary, nil, Enum.Material.Neon)
	if military then
		for side = -1, 1, 2 do
			add("body", "Epaulet", Vector3.new(0.95, 0.12, 0.62), CFrame.new(side * 1.5, 1.06, 0), Color3.fromRGB(225, 190, 65), nil, Enum.Material.Metal)
		end
		local medalColors = { Color3.fromRGB(225, 190, 65), accent, Color3.fromRGB(210, 70, 70) }
		for i, medalColor in medalColors do
			add("body", "Medal" .. i, Vector3.new(0.17, 0.2, 0.05), CFrame.new(0.42 + (i - 1) * 0.21, 0.35, -0.55), medalColor, nil, Enum.Material.Metal)
		end
	end

	-- ===== cabeca (coordenadas locais ao pescoco) =====
	local headCF = CFrame.new(0, 0.65, 0) * upright
	add("head", "Head", Vector3.new(1.3, 1.3, 1.3), headCF, skin, Enum.PartType.Cylinder)
	add("head", "BrowL", Vector3.new(0.3, 0.07, 0.04), CFrame.new(0.29, 0.97, -0.6) * CFrame.Angles(0, 0, math.rad(-mood * 14)), hairColor)
	add("head", "BrowR", Vector3.new(0.3, 0.07, 0.04), CFrame.new(-0.29, 0.97, -0.6) * CFrame.Angles(0, 0, math.rad(mood * 14)), hairColor)
	local eyeL = add("head", "EyeL", Vector3.new(0.17, 0.26, 0.05), CFrame.new(0.28, 0.76, -0.6), Color3.fromRGB(20, 22, 26))
	local eyeR = add("head", "EyeR", Vector3.new(0.17, 0.26, 0.05), CFrame.new(-0.28, 0.76, -0.6), Color3.fromRGB(20, 22, 26))
	add("head", "Mouth", Vector3.new(0.42, 0.06, 0.04), CFrame.new(0, 0.38, -0.635), Color3.fromRGB(110, 54, 52))
	if mood > 0.1 then
		for side = -1, 1, 2 do
			add("head", "Smile", Vector3.new(0.07, 0.07, 0.04), CFrame.new(side * 0.25, 0.42, -0.62), Color3.fromRGB(110, 54, 52))
		end
	end

	-- cabelo / quepe
	if hair == "cap" then
		local capColor = darker(suit, 0.1)
		add("head", "CapBand", Vector3.new(0.5, 1.46, 1.46), CFrame.new(0, 1.12, 0) * upright, capColor, Enum.PartType.Cylinder)
		add("head", "CapTop", Vector3.new(0.12, 1.58, 1.58), CFrame.new(0, 1.4, 0) * upright, capColor, Enum.PartType.Cylinder)
		add("head", "Visor", Vector3.new(1.1, 0.07, 0.55), CFrame.new(0, 0.95, -0.82), darker(capColor, 0.4))
		add("head", "Badge", Vector3.new(0.2, 0.2, 0.04), CFrame.new(0, 1.12, -0.74), Color3.fromRGB(225, 190, 65), nil, Enum.Material.Metal)
		add("head", "SideHair", Vector3.new(1.34, 0.4, 0.5), CFrame.new(0, 0.62, 0.45), hairColor)
	else
		add("head", "HairTop", Vector3.new(0.38, 1.4, 1.4), CFrame.new(0, 1.2, 0) * upright, hairColor, Enum.PartType.Cylinder)
		add("head", "Fringe", Vector3.new(1.0, 0.2, 0.12), CFrame.new(0.1, 1.0, -0.56), hairColor)
		add("head", "HairBack", Vector3.new(1.34, 0.7, 0.3), CFrame.new(0, 0.85, 0.5), hairColor)
		if hair == "long" or hair == "bob" then
			local length = hair == "long" and 1.9 or 1.0
			add("head", "HairLong", Vector3.new(1.46, length, 0.38), CFrame.new(0, 1.3 - length / 2, 0.52), hairColor)
			for side = -1, 1, 2 do
				add("head", "HairSide", Vector3.new(0.2, length * 0.62, 0.8), CFrame.new(side * 0.7, 1.0 - length * 0.31 + 0.1, 0.12), hairColor)
			end
		elseif hair == "bun" then
			add("head", "Bun", Vector3.new(0.6, 0.6, 0.6), CFrame.new(0, 1.62, 0.3), hairColor, Enum.PartType.Ball)
		end
	end

	-- ===== camera em 3/4, levemente de baixo para dar presenca =====
	local camera = Instance.new("Camera")
	camera.FieldOfView = 38
	camera.CFrame = CFrame.lookAt(Vector3.new(1.3, 1.0, -6.4), Vector3.new(0, 0.82, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	-- ===== vida: respiracao, olhar e piscadas =====
	local start = os.clock()
	local nextBlink = start + 2 + (leader.seed or 1) % 3
	local blinkEnd = 0
	local connection
	connection = RunService.RenderStepped:Connect(function()
		if not viewport.Parent then
			connection:Disconnect()
			return
		end
		local t = os.clock() - start
		local breath = math.sin(t * 1.6)
		local lift = breath * 0.05
		torso.Size = Vector3.new(2 + breath * 0.07, 2.6, 1 + breath * 0.06)
		armL.Size = Vector3.new(1, 2.6, 1)
		for _, piece in pieces.body do
			local base = piece.base
			if piece.part == armL then
				base = base * CFrame.new(breath * 0.04, 0, 0)
			elseif piece.part == armR then
				base = base * CFrame.new(-breath * 0.04, 0, 0)
			end
			piece.part.CFrame = CFrame.new(0, lift, 0) * base
		end
		local yaw = math.sin(t * 0.55) * 0.24 + math.sin(t * 0.21 + 1) * 0.1 - 0.12
		local pitch = math.sin(t * 0.4) * 0.05 - 0.02 + breath * 0.012
		local headWorld = CFrame.new(0, 1.0 + lift * 1.3, 0) * CFrame.Angles(pitch, yaw, math.sin(t * 0.3) * 0.02)
		for _, piece in pieces.head do
			piece.part.CFrame = headWorld * piece.base
		end
		local now = os.clock()
		if now >= nextBlink then
			blinkEnd = now + 0.13
			nextBlink = now + 2.6 + math.random() * 2.4
		end
		local eyeHeight = now < blinkEnd and 0.03 or 0.26
		eyeL.Size = Vector3.new(0.17, eyeHeight, 0.05)
		eyeR.Size = Vector3.new(0.17, eyeHeight, 0.05)
	end)
	viewport.Destroying:Connect(function()
		connection:Disconnect()
	end)

	root.Parent = parent
	return root
end

return Leader3D
