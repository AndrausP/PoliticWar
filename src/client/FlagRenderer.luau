--!nocheck
-- Bandeiras vetoriais construidas apenas com GUI, sem depender de imagens externas.
local FlagRenderer = {}

local function frame(parent, props)
	local item = Instance.new("Frame")
	item.BorderSizePixel = 0
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function color(value, fallback)
	if typeof(value) == "Color3" then
		return value
	end
	if type(value) == "table" then
		return Color3.fromRGB(value[1] or value.r or 255, value[2] or value.g or 255, value[3] or value.b or 255)
	end
	return fallback or Color3.new(1, 1, 1)
end

function FlagRenderer.render(parent, spec)
	for _, child in parent:GetChildren() do
		if child.Name == "FlagArt" then
			child:Destroy()
		end
	end

	local kind = type(spec) == "table" and spec.kind or spec
	local root = frame(parent, {
		Name = "FlagArt",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(238, 238, 238),
		ClipsDescendants = true,
		ZIndex = 1,
	})
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 3)
	corner.Parent = root

	if kind == "brazil" then
		root.BackgroundColor3 = Color3.fromRGB(0, 156, 59)
		local diamond = frame(root, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.56, 0.72),
			BackgroundColor3 = Color3.fromRGB(255, 223, 0), Rotation = 45, ZIndex = 2,
		})
		local disc = frame(root, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.28, 0.48),
			BackgroundColor3 = Color3.fromRGB(0, 39, 118), ZIndex = 3,
		})
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = disc
		diamond.Name = "Diamond"
	elseif kind == "usa" then
		root.BackgroundColor3 = Color3.fromRGB(247, 247, 247)
		for i = 0, 6 do
			frame(root, { Position = UDim2.fromScale(0, i * 2 / 13), Size = UDim2.fromScale(1, 1 / 13), BackgroundColor3 = Color3.fromRGB(178, 34, 52), ZIndex = 2 })
		end
		frame(root, { Size = UDim2.fromScale(0.42, 7 / 13), BackgroundColor3 = Color3.fromRGB(60, 59, 110), ZIndex = 3 })
	elseif kind == "china" then
		root.BackgroundColor3 = Color3.fromRGB(222, 41, 16)
		local star = Instance.new("TextLabel")
		star.BackgroundTransparency = 1
		star.Position = UDim2.fromScale(0.08, 0.04)
		star.Size = UDim2.fromScale(0.32, 0.48)
		star.Font = Enum.Font.GothamBlack
		star.Text = "★"
		star.TextScaled = true
		star.TextColor3 = Color3.fromRGB(255, 222, 0)
		star.ZIndex = 3
		star.Parent = root
	elseif kind == "russia" then
		root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		frame(root, { Position = UDim2.fromScale(0, 1 / 3), Size = UDim2.fromScale(1, 1 / 3), BackgroundColor3 = Color3.fromRGB(0, 57, 166), ZIndex = 2 })
		frame(root, { Position = UDim2.fromScale(0, 2 / 3), Size = UDim2.fromScale(1, 1 / 3), BackgroundColor3 = Color3.fromRGB(213, 43, 30), ZIndex = 2 })
	elseif kind == "germany" then
		root.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		frame(root, { Position = UDim2.fromScale(0, 1 / 3), Size = UDim2.fromScale(1, 1 / 3), BackgroundColor3 = Color3.fromRGB(221, 0, 0), ZIndex = 2 })
		frame(root, { Position = UDim2.fromScale(0, 2 / 3), Size = UDim2.fromScale(1, 1 / 3), BackgroundColor3 = Color3.fromRGB(255, 206, 0), ZIndex = 2 })
	elseif kind == "japan" then
		root.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		local disc = frame(root, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.34, 0.58),
			BackgroundColor3 = Color3.fromRGB(188, 0, 45), ZIndex = 2,
		})
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(1, 0)
		round.Parent = disc
	else
		root.BackgroundColor3 = color(type(spec) == "table" and spec.color, Color3.fromRGB(90, 96, 108))
	end

	return root
end

return FlagRenderer
