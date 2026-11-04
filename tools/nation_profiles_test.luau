-- Rodado por tools/run_nation_profiles_test.sh com módulos compartilhados injetados.
local errors = NationProfiles.validate(WorldMap.names, CivData.GOVS)
assert(#errors == 0, table.concat(errors, "\n"))
assert(#NationProfiles.list() == 6, "catálogo deve expor seis perfis")

for _, name in NationProfiles.ORDER do
	local profile = NationProfiles.get(name)
	assert(profile and profile.name == name, "perfil inválido: " .. name)
	local fx = NationProfiles.effects(name)
	local positive, negative = false, false
	for _, value in fx do
		positive = positive or value > 0
		negative = negative or value < 0
	end
	assert(positive and negative, "traits incompletos: " .. name)
end

assert(NationProfiles.get("França") == nil, "nação comum não deve ganhar perfil destacado")
assert(next(NationProfiles.effects("França")) == nil, "nação comum não deve ganhar traits")

Civ.install(Sim)
local cfg = table.clone(Config)
local sim = Sim.new(cfg, 441, WorldMap)
sim:setupCountries()
sim:civInit(WorldMap)

local expectedGovernments = {
	["Brasil"] = "cap",
	["Estados Unidos"] = "cap",
	["China"] = "com",
	["Rússia"] = "cap",
	["Alemanha"] = "cap",
	["Japão"] = "cap",
}
local regimeEffects = {
	cap = { gold = 0.05, marketSell = 0.05 },
	com = { prod = 0.05, persuade = 0.10 },
	fas = { atk = 0.05, troopGrowth = 0.05 },
}
local featured = {}
for _, nation in sim.nations do
	local expected = expectedGovernments[nation.name]
	if expected then
		featured[nation.name] = nation
		assert(nation.gov == expected, "governo inicial incorreto: " .. nation.name)
		for key, value in NationProfiles.effects(nation.name) do
			local regimeValue = regimeEffects[expected][key] or 0
			assert(math.abs((nation.mods[key] or 0) - regimeValue - value) < 0.0001, "trait não aplicado: " .. nation.name .. "/" .. key)
		end
	end
end
assert(#NationProfiles.ORDER == 6)
for _, name in NationProfiles.ORDER do
	assert(featured[name], "nação destacada não inicializada: " .. name)
end

local brazil = featured["Brasil"]
sim:changeRegime(brazil, "com", true)
assert(math.abs((brazil.mods.prod_food or 0) - 0.15) < 0.0001, "trait nacional não persistiu após mudança de regime")
assert(math.abs((brazil.mods.research or 0) + 0.08) < 0.0001, "penalidade nacional não persistiu após mudança de regime")

local pop0 = brazil.pop
assert(math.abs((brazil.mods.popFlat or 0) - 100) < 0.0001, "Força Patriótica deve dar +100 pop/s ao Brasil")
for _, name in NationProfiles.ORDER do
	local war = NationProfiles.get(name).war
	assert(war and war.name ~= "" and war.text ~= "" and next(war.fx), "nome de guerra ausente: " .. name)
end

print("nation profiles: 6 perfis, governos, traits e persistência conferidos")
