-- Combats 100 % gérés par le serveur : le client envoie seulement une intention
-- (attaque n°, capture, potion, changement, fuite). Tout est validé et calculé ici.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Moves = require(Shared.Moves)
local Formulas = require(Shared.Formulas)
local Views = require(Shared.Views)
local Remotes = require(script.Parent.Remotes)
local DataService = require(script.Parent.DataService)

local BattleService = {}
BattleService.Ended = Instance.new("BindableEvent") -- (player, outcome)

local rng = Random.new()
local battles: { [Player]: any } = {}
local actionLog: { [Player]: { number } } = {}

local function firstHealthy(party)
	for i, c in party do
		if c.hp > 0 then
			return i
		end
	end
	return nil
end

local function freeze(player: Player, frozen: boolean)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum then
		hum.WalkSpeed = if frozen then 0 else 16
		hum.JumpPower = if frozen then 0 else 50
	end
	if root then
		(root :: BasePart).Anchored = frozen
	end
end

local function snapshot(b)
	local profile = DataService.get(b.player)
	return {
		player = Views.creature(profile.party[b.active]),
		wild = Views.creature(b.wild),
		activeIndex = b.active,
		mustSwitch = b.mustSwitch,
		items = table.clone(profile.items),
		party = Views.profile(profile).party,
	}
end

function BattleService.isInBattle(player: Player)
	return battles[player] ~= nil
end

function BattleService.startWild(player: Player, speciesId: string, level: number, zoneName: string?)
	if battles[player] then
		return false
	end
	local profile = DataService.get(player)
	if not profile or not profile.starterChosen then
		return false
	end
	local active = firstHealthy(profile.party)
	if not active then
		return false
	end
	local wild = Formulas.newCreature(speciesId, level, DataService.newUid())
	local b = { player = player, wild = wild, active = active, mustSwitch = false, busy = false, zone = zoneName }
	battles[player] = b
	profile.dex.seen[speciesId] = true
	freeze(player, true)
	Remotes.BattleStart:FireClient(player, snapshot(b), {
		{ kind = "text", text = "Un " .. Creatures[speciesId].name .. " sauvage apparaît !" },
	})
	return true
end

local function finish(b, outcome: string, events)
	local player = b.player
	battles[player] = nil
	local profile = DataService.get(player)
	if outcome == "lose" and profile then
		local lost = math.floor(profile.money * 0.1)
		profile.money -= lost
		for _, c in profile.party do
			c.hp = Formulas.stats(c).maxHp
		end
		table.insert(events, { kind = "text", text = "Ton équipe est K.O.… Tu perds " .. lost .. " ¥ et retournes au centre de soin." })
		local station = CollectionService:GetTagged("HealStation")[1]
		local char = player.Character
		if station and char then
			char:PivotTo(CFrame.new(station.Position + Vector3.new(0, 4, 6)))
		end
	end
	freeze(player, false)
	Remotes.BattleEnd:FireClient(player, outcome, events)
	DataService.push(player)
	BattleService.Ended:Fire(player, outcome)
end

local function wildAttack(b, events)
	local profile = DataService.get(b.player)
	local mine = profile.party[b.active]
	local moveId = b.wild.moves[rng:NextInteger(1, #b.wild.moves)]
	local res = Formulas.damage(b.wild, mine, moveId, rng)
	local wildName = Creatures[b.wild.species].name
	table.insert(events, { kind = "text", text = wildName .. " sauvage utilise " .. Moves[moveId].name .. " !" })
	if not res.hit then
		table.insert(events, { kind = "text", text = "Mais il rate son attaque !" })
		return
	end
	mine.hp = math.max(0, mine.hp - res.damage)
	table.insert(events, { kind = "hp", side = "player", hp = mine.hp, maxHp = Formulas.stats(mine).maxHp, effectiveness = res.effectiveness, crit = res.crit })
	if mine.hp <= 0 then
		local name = mine.nickname or Creatures[mine.species].name
		table.insert(events, { kind = "text", text = name .. " est K.O. !" })
	end
end

local function playerAttack(b, moveId, events)
	local profile = DataService.get(b.player)
	local mine = profile.party[b.active]
	local res = Formulas.damage(mine, b.wild, moveId, rng)
	local name = mine.nickname or Creatures[mine.species].name
	table.insert(events, { kind = "text", text = name .. " utilise " .. Moves[moveId].name .. " !" })
	if not res.hit then
		table.insert(events, { kind = "text", text = "L'attaque échoue !" })
		return
	end
	b.wild.hp = math.max(0, b.wild.hp - res.damage)
	table.insert(events, { kind = "hp", side = "wild", hp = b.wild.hp, maxHp = Formulas.stats(b.wild).maxHp, effectiveness = res.effectiveness, crit = res.crit })
end

local function afterWildFainted(b, events)
	local profile = DataService.get(b.player)
	local mine = profile.party[b.active]
	local wildName = Creatures[b.wild.species].name
	table.insert(events, { kind = "text", text = wildName .. " sauvage est K.O. !" })
	local xp = Formulas.xpReward(b.wild)
	local gained = Formulas.grantXp(mine, xp)
	local name = mine.nickname or Creatures[mine.species].name
	table.insert(events, { kind = "text", text = name .. " gagne " .. xp .. " points d'expérience." })
	for _, lvl in gained.levels do
		table.insert(events, { kind = "text", text = name .. " passe au niveau " .. lvl .. " !" })
	end
	for _, m in gained.learned do
		table.insert(events, { kind = "text", text = name .. " apprend " .. Moves[m].name .. " !" })
	end
	local money = b.wild.level * Config.MoneyPerWinPerLevel
	profile.money += money
	table.insert(events, { kind = "text", text = "Tu gagnes " .. money .. " ¥." })
	finish(b, "win", events)
end

-- Vérifie l'état après les attaques : renvoie true si le combat est terminé.
local function checkFaints(b, events)
	local profile = DataService.get(b.player)
	if b.wild.hp <= 0 then
		afterWildFainted(b, events)
		return true
	end
	if profile.party[b.active].hp <= 0 then
		if firstHealthy(profile.party) then
			b.mustSwitch = true
			table.insert(events, { kind = "text", text = "Choisis une autre créature !" })
		else
			finish(b, "lose", events)
			return true
		end
	end
	return false
end

local function rateLimited(player: Player)
	local now = os.clock()
	local log = actionLog[player] or {}
	actionLog[player] = log
	while log[1] and now - log[1] > 1 do
		table.remove(log, 1)
	end
	if #log >= Config.MaxActionsPerSecond then
		return true
	end
	table.insert(log, now)
	return false
end

local function handleAction(player: Player, action: any)
	if type(action) ~= "table" or type(action.kind) ~= "string" or rateLimited(player) then
		return
	end
	local b = battles[player]
	if not b or b.busy then
		return
	end
	local profile = DataService.get(player)
	if not profile then
		return
	end
	local index = action.index
	if index ~= nil and (type(index) ~= "number" or index ~= index or index % 1 ~= 0) then
		return
	end
	local kind = action.kind
	if b.mustSwitch and kind ~= "switch" then
		return
	end

	local events = {}
	b.busy = true
	local mine = profile.party[b.active]

	if kind == "move" then
		local moveId = index and mine.moves[index]
		if not moveId then
			b.busy = false
			return
		end
		local mySpd = Formulas.stats(mine).spd
		local wildSpd = Formulas.stats(b.wild).spd
		local playerFirst = mySpd > wildSpd or (mySpd == wildSpd and rng:NextNumber() < 0.5)
		if playerFirst then
			playerAttack(b, moveId, events)
			if b.wild.hp > 0 then
				wildAttack(b, events)
			end
		else
			wildAttack(b, events)
			if mine.hp > 0 then
				playerAttack(b, moveId, events)
			end
		end
	elseif kind == "capture" then
		if (profile.items.capsule or 0) <= 0 then
			b.busy = false
			return
		end
		profile.items.capsule -= 1
		local chance = Formulas.captureChance(b.wild, Config.CapsuleBonus)
		local shakes = 0
		local perShake = chance ^ (1 / 3)
		for _ = 1, 3 do
			if rng:NextNumber() < perShake then
				shakes += 1
			else
				break
			end
		end
		local success = shakes == 3
		table.insert(events, { kind = "text", text = "Tu lances une Capsule Astrale !" })
		table.insert(events, { kind = "capture", shakes = shakes, success = success })
		local wildName = Creatures[b.wild.species].name
		if success then
			table.insert(events, { kind = "text", text = "Bravo ! " .. wildName .. " est capturé !" })
			profile.dex.caught[b.wild.species] = true
			if #profile.party < Config.MaxPartySize then
				table.insert(profile.party, b.wild)
			else
				table.insert(profile.box, b.wild)
				table.insert(events, { kind = "text", text = wildName .. " a été envoyé dans ta boîte de stockage." })
			end
			finish(b, "capture", events)
			return
		end
		table.insert(events, { kind = "text", text = "Oh non ! " .. wildName .. " s'est libéré !" })
		wildAttack(b, events)
	elseif kind == "potion" then
		if (profile.items.potion or 0) <= 0 then
			b.busy = false
			return
		end
		local maxHp = Formulas.stats(mine).maxHp
		if mine.hp >= maxHp then
			b.busy = false
			return
		end
		profile.items.potion -= 1
		mine.hp = math.min(maxHp, mine.hp + Config.PotionHeal)
		table.insert(events, { kind = "text", text = "Tu utilises une Potion de Thé Vert." })
		table.insert(events, { kind = "hp", side = "player", hp = mine.hp, maxHp = maxHp })
		wildAttack(b, events)
	elseif kind == "switch" then
		local target = index and profile.party[index]
		if not target or target.hp <= 0 or index == b.active then
			b.busy = false
			return
		end
		local forced = b.mustSwitch
		b.active = index
		b.mustSwitch = false
		local name = target.nickname or Creatures[target.species].name
		table.insert(events, { kind = "switch", text = "À toi, " .. name .. " !" })
		if not forced then
			wildAttack(b, events)
		end
	elseif kind == "run" then
		if rng:NextNumber() < Config.RunChance then
			table.insert(events, { kind = "text", text = "Tu prends la fuite !" })
			finish(b, "run", events)
			return
		end
		table.insert(events, { kind = "text", text = "Impossible de fuir !" })
		wildAttack(b, events)
	else
		b.busy = false
		return
	end

	if checkFaints(b, events) then
		return
	end
	b.busy = false
	Remotes.BattleUpdate:FireClient(player, snapshot(b), events)
end

function BattleService.start()
	Remotes.BattleAction.OnServerEvent:Connect(handleAction)
	Players.PlayerRemoving:Connect(function(player)
		battles[player] = nil
		actionLog[player] = nil
	end)
	-- Si le personnage meurt/réapparaît pendant un combat, on annule proprement.
	local function hook(player: Player)
		player.CharacterAdded:Connect(function()
			if battles[player] then
				battles[player] = nil
				Remotes.BattleEnd:FireClient(player, "run", {})
			end
		end)
	end
	Players.PlayerAdded:Connect(hook)
	for _, p in Players:GetPlayers() do
		hook(p)
	end
end

return BattleService
