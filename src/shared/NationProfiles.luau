--!nocheck
-- Fonte compartilhada dos países em destaque na entrada da partida.
-- Os textos alimentam a interface; bonus.fx e penalty.fx são aplicados pela simulação.
local NationProfiles = {}

NationProfiles.ORDER = {
	"Brasil",
	"Estados Unidos",
	"China",
	"Rússia",
	"Alemanha",
	"Japão",
}

NationProfiles.BY_NAME = {
	["Brasil"] = {
		name = "Brasil",
		slug = "brasil",
		leader = { name = "Marina Valença", title = "Presidente", seed = 101, hair = "long", skin = { 205, 150, 105 }, hairColor = { 60, 38, 28 }, suit = "civil", mood = "calm", military = false },
		government = { key = "cap", label = "República Federal Presidencialista" },
		bonus = { text = "+15% de produção de comida", fx = { prod_food = 0.15 } },
		penalty = { text = "-8% de pesquisa", fx = { research = -0.08 } },
		war = { name = "Força Patriótica", text = "+100 de população por segundo", fx = { popFlat = 100 } },
		palette = { primary = { 65, 72, 78 }, accent = { 40, 180, 120 }, secondary = { 235, 205, 70 } },
		flag = { kind = "brazil" },
		entrance = { kind = "radialPulse", duration = 0.72, direction = 1 },
	},
	["Estados Unidos"] = {
		name = "Estados Unidos",
		slug = "estados-unidos",
		leader = { name = "Elias Ward", title = "Presidente", seed = 202, hair = "short", skin = { 240, 196, 150 }, hairColor = { 120, 100, 80 }, suit = "civil", mood = "firm", military = false },
		government = { key = "cap", label = "República Federal Presidencialista" },
		bonus = { text = "+10% de geração de ouro", fx = { gold = 0.10 } },
		penalty = { text = "-8% de produção de comida", fx = { prod_food = -0.08 } },
		war = { name = "Arsenal da Liberdade", text = "+1 de pesquisa por segundo", fx = { rpFlat = 1 } },
		palette = { primary = { 58, 66, 78 }, accent = { 66, 132, 220 }, secondary = { 210, 66, 72 } },
		flag = { kind = "usa" },
		entrance = { kind = "horizontalScan", duration = 0.68, direction = 1 },
	},
	["China"] = {
		name = "China",
		slug = "china",
		leader = { name = "Lin Meiying", title = "Secretária-Geral", seed = 303, hair = "bun", skin = { 240, 205, 160 }, hairColor = { 25, 22, 24 }, suit = "civil", mood = "focused", military = false },
		government = { key = "com", label = "República Popular" },
		bonus = { text = "+15% de produção de bens", fx = { prod_goods = 0.15 } },
		penalty = { text = "-10% no preço de venda", fx = { marketSell = -0.10 } },
		war = { name = "Grande Mobilização", text = "+250 de população por segundo", fx = { popFlat = 250 } },
		palette = { primary = { 72, 61, 62 }, accent = { 215, 65, 65 }, secondary = { 235, 195, 65 } },
		flag = { kind = "china" },
		entrance = { kind = "verticalStamp", duration = 0.70, direction = -1 },
	},
	["Rússia"] = {
		name = "Rússia",
		slug = "russia",
		leader = { name = "Viktor Sokolov", title = "Presidente", seed = 404, hair = "cap", skin = { 255, 220, 185 }, hairColor = { 185, 185, 190 }, suit = "military", mood = "stern", military = true },
		government = { key = "cap", label = "Federação Presidencial" },
		bonus = { text = "+12% de crescimento de tropas", fx = { troopGrowth = 0.12 } },
		penalty = { text = "-10% de ouro do comércio", fx = { tradeGold = -0.10 } },
		war = { name = "Inverno de Ferro", text = "+0,4 de influência por segundo", fx = { influenceFlat = 0.4 } },
		palette = { primary = { 62, 70, 78 }, accent = { 118, 178, 215 }, secondary = { 214, 225, 235 } },
		flag = { kind = "russia" },
		entrance = { kind = "coldSweep", duration = 0.76, direction = -1 },
	},
	["Alemanha"] = {
		name = "Alemanha",
		slug = "alemanha",
		leader = { name = "Anika Weiss", title = "Chanceler", seed = 505, hair = "bob", skin = { 250, 214, 178 }, hairColor = { 205, 170, 100 }, suit = "civil", mood = "precise", military = false },
		government = { key = "cap", label = "República Parlamentar Federal" },
		bonus = { text = "+12% de pesquisa", fx = { research = 0.12 } },
		penalty = { text = "-8% de crescimento de tropas", fx = { troopGrowth = -0.08 } },
		war = { name = "Engenharia Precisa", text = "+1,5 de pesquisa por segundo", fx = { rpFlat = 1.5 } },
		palette = { primary = { 60, 63, 67 }, accent = { 220, 176, 64 }, secondary = { 188, 58, 58 } },
		flag = { kind = "germany" },
		entrance = { kind = "precisionGrid", duration = 0.66, direction = 1 },
	},
	["Japão"] = {
		name = "Japão",
		slug = "japao",
		leader = { name = "Haruto Mori", title = "Primeiro-Ministro", seed = 606, hair = "short", skin = { 240, 205, 160 }, hairColor = { 20, 20, 22 }, suit = "civil", mood = "calm", military = false },
		government = { key = "cap", label = "Monarquia Constitucional Parlamentar" },
		bonus = { text = "+12% de produção de bens", fx = { prod_goods = 0.12 } },
		penalty = { text = "-8% no limite de tropas", fx = { maxTroops = -0.08 } },
		war = { name = "Espírito Samurai", text = "+60 de população por segundo", fx = { popFlat = 60 } },
		palette = { primary = { 70, 68, 70 }, accent = { 214, 70, 82 }, secondary = { 232, 232, 228 } },
		flag = { kind = "japan" },
		entrance = { kind = "risingDisc", duration = 0.74, direction = 1 },
	},
}

local ALLOWED_EFFECTS = {
	atk = true, def = true, speed = true, troopGrowth = true, maxTroops = true,
	gold = true, research = true, popGrowth = true, happy = true, trainGold = true,
	tradeGold = true, boatSpeed = true, boatRange = true, missileRadius = true,
	missileRange = true, aa = true, buildCost = true, prod = true,
	prod_food = true, prod_wood = true, prod_steel = true, prod_oil = true,
	popFlat = true, rpFlat = true, influenceFlat = true,
	prod_goods = true, persuade = true, bribe = true, influence = true,
	marketSell = true, generalXp = true,
}

function NationProfiles.get(name)
	return NationProfiles.BY_NAME[name]
end

function NationProfiles.isFeatured(name)
	return NationProfiles.BY_NAME[name] ~= nil
end

function NationProfiles.list()
	local profiles = {}
	for _, name in NationProfiles.ORDER do
		profiles[#profiles + 1] = NationProfiles.BY_NAME[name]
	end
	return profiles
end

function NationProfiles.effects(name)
	local effects = {}
	local profile = NationProfiles.get(name)
	if not profile then
		return effects
	end
	for key, value in profile.bonus.fx do
		effects[key] = (effects[key] or 0) + value
	end
	for key, value in profile.penalty.fx do
		effects[key] = (effects[key] or 0) + value
	end
	if profile.war then
		for key, value in profile.war.fx do
			effects[key] = (effects[key] or 0) + value
		end
	end
	return effects
end

function NationProfiles.validate(worldNames, governments)
	local errors = {}
	local worldSet = {}
	for key, value in worldNames or {} do
		if type(key) == "number" then
			worldSet[value] = true
		elseif value == true then
			worldSet[key] = true
		end
	end
	local seenNames, seenSlugs, seenLeaders = {}, {}, {}
	if #NationProfiles.ORDER ~= 6 then
		errors[#errors + 1] = "O catálogo deve conter exatamente seis países"
	end
	for _, name in NationProfiles.ORDER do
		local profile = NationProfiles.BY_NAME[name]
		if seenNames[name] then
			errors[#errors + 1] = "País duplicado: " .. name
		end
		seenNames[name] = true
		if not profile then
			errors[#errors + 1] = "Perfil ausente: " .. name
			continue
		end
		if not worldSet[name] then
			errors[#errors + 1] = "País ausente do mapa: " .. name
		end
		if seenSlugs[profile.slug] then
			errors[#errors + 1] = "Slug duplicado: " .. profile.slug
		end
		seenSlugs[profile.slug] = true
		if seenLeaders[profile.leader.name] then
			errors[#errors + 1] = "Líder duplicado: " .. profile.leader.name
		end
		seenLeaders[profile.leader.name] = true
		if not governments or not governments[profile.government.key] then
			errors[#errors + 1] = "Governo inválido em " .. name
		end
		local positive, negative = false, false
		for key, value in profile.bonus.fx do
			if not ALLOWED_EFFECTS[key] then
				errors[#errors + 1] = "Efeito desconhecido em " .. name .. ": " .. key
			end
			positive = positive or value > 0
		end
		for key, value in profile.penalty.fx do
			if not ALLOWED_EFFECTS[key] then
				errors[#errors + 1] = "Efeito desconhecido em " .. name .. ": " .. key
			end
			negative = negative or value < 0
		end
		if not profile.war or not profile.war.name or not profile.war.text then
			errors[#errors + 1] = "Nome de guerra ausente em " .. name
		else
			for key in profile.war.fx do
				if not ALLOWED_EFFECTS[key] then
					errors[#errors + 1] = "Efeito desconhecido no nome de guerra de " .. name .. ": " .. key
				end
			end
		end
		if not positive or not negative then
			errors[#errors + 1] = "Bônus e penalidade inválidos em " .. name
		end
	end
	return errors
end

return NationProfiles
