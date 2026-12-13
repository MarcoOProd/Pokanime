-- Écran de combat. N'envoie que des intentions au serveur et rejoue les événements reçus.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local UIKit = require(script.Parent.UIKit)
local State = require(script.Parent.State)
local HudController = require(script.Parent.HudController)

local BattleController = {}

local gui: ScreenGui
local root: Frame
local logLabel: TextLabel
local menu: Frame
local sides = {} -- side -> { frame, nameLabel, hpBar, hpText, portraitHolder }
local snapshot = nil
local locked = true

local TEXT_DELAY = 1.1

local function buildSide(side: string)
	local isPlayer = side == "player"
	local panel = UIKit.new("Frame", {
		Size = UDim2.fromScale(0.36, 0.14),
		Position = if isPlayer then UDim2.fromScale(0.58, 0.5) else UDim2.fromScale(0.06, 0.08),
		BackgroundColor3 = UIKit.Colors.panel,
		Parent = root,
	})
	UIKit.round(panel, 14)
	UIKit.stroke(panel, 4)
	local nameLabel = UIKit.label({ Size = UDim2.fromScale(0.9, 0.35), Position = UDim2.fromScale(0.05, 0.08), Parent = panel })
	local bar = UIKit.hpBar(panel, UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.05, 0.5))
	local hpText = UIKit.label({ Size = UDim2.fromScale(0.5, 0.22), Position = UDim2.fromScale(0.45, 0.7), TextXAlignment = Enum.TextXAlignment.Right, Visible = isPlayer, Parent = panel })
	local holder = UIKit.new("Frame", {
		Size = UDim2.fromScale(0.22, 0.3),
		Position = if isPlayer then UDim2.fromScale(0.14, 0.33) else UDim2.fromScale(0.64, 0.06),
		BackgroundTransparency = 1,
		Parent = root,
	})
	-- ombre au sol
	local shadow = UIKit.new("Frame", { Size = UDim2.fromScale(1.2, 0.18), Position = UDim2.fromScale(-0.1, 0.9), BackgroundColor3 = Color3.fromRGB(70, 120, 70), BackgroundTransparency = 0.4, Parent = holder })
	UIKit.new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = shadow })
	sides[side] = { panel = panel, nameLabel = nameLabel, bar = bar, hpText = hpText, holder = holder }
end

local function renderSide(side: string, view)
	local s = sides[side]
	s.nameLabel.Text = string.format("%s   N.%d", view.name, view.level)
	s.bar.set(view.hp / view.maxHp)
	s.hpText.Text = view.hp .. " / " .. view.maxHp
	local old = s.holder:FindFirstChild("Portrait")
	if old then
		old:Destroy()
	end
	local p = UIKit.portrait(view, UDim2.fromScale(1, 1), s.holder)
	p.Position = UDim2.fromScale(0, 0)
end

local function say(text: string)
	logLabel.Text = text
	task.wait(TEXT_DELAY)
end

local function shake(frame: GuiObject)
	local base = frame.Position
	for _ = 1, 3 do
		frame.Position = base + UDim2.fromOffset(8, 0)
		task.wait(0.05)
		frame.Position = base - UDim2.fromOffset(8, 0)
		task.wait(0.05)
	end
	frame.Position = base
end

local function playEvents(events)
	for _, e in events do
		if e.kind == "text" or e.kind == "switch" then
			if e.kind == "switch" and snapshot then
				renderSide("player", snapshot.player)
			end
			say(e.text)
		elseif e.kind == "hp" then
			local s = sides[e.side]
			local portrait = s.holder:FindFirstChild("Portrait")
			if portrait then
				task.spawn(shake, portrait)
			end
			s.bar.set(e.hp / e.maxHp, true)
			s.hpText.Text = e.hp .. " / " .. e.maxHp
			task.wait(0.6)
			if e.crit then
				say("Coup critique !")
			end
			if e.effectiveness and e.effectiveness > 1 then
				say("C'est super efficace !")
			elseif e.effectiveness and e.effectiveness < 1 then
				say("Ce n'est pas très efficace…")
			end
		elseif e.kind == "capture" then
			local wildPortrait = sides.wild.holder:FindFirstChild("Portrait")
			if wildPortrait then
				TweenService:Create(wildPortrait, TweenInfo.new(0.3), { BackgroundTransparency = 1, Size = UDim2.fromScale(0.3, 0.3) }):Play()
			end
			local capsule = UIKit.new("Frame", { Size = UDim2.fromScale(0.35, 0.35), Position = UDim2.fromScale(0.33, 0.5), BackgroundColor3 = UIKit.Colors.accent, Parent = sides.wild.holder })
			UIKit.new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = capsule })
			UIKit.stroke(capsule, 3)
			UIKit.new("UIAspectRatioConstraint", { Parent = capsule })
			task.wait(0.5)
			for _ = 1, e.shakes do
				logLabel.Text = logLabel.Text .. " …"
				shake(capsule)
				task.wait(0.45)
			end
			capsule:Destroy()
			if not e.success and wildPortrait and snapshot then
				renderSide("wild", snapshot.wild)
			end
		end
	end
end

local function showMenu(kind: string)
	UIKit.clear(menu)
	if locked or not snapshot then
		return
	end
	local grid = UIKit.new("UIGridLayout", { CellSize = UDim2.fromScale(0.48, 0.28), CellPadding = UDim2.fromScale(0.02, 0.04), SortOrder = Enum.SortOrder.LayoutOrder, Parent = menu })
	local _ = grid
	local function send(action)
		if locked then
			return
		end
		locked = true
		UIKit.clear(menu)
		logLabel.Text = "…"
		Remotes.BattleAction:FireServer(action)
	end

	if snapshot.mustSwitch then
		kind = "party"
	end

	if kind == "main" then
		logLabel.Text = "Que doit faire " .. snapshot.player.name .. " ?"
		UIKit.button("Attaquer", Color3.fromRGB(235, 95, 85), { LayoutOrder = 1, Parent = menu }, function()
			showMenu("moves")
		end)
		UIKit.button("Capsule ×" .. (snapshot.items.capsule or 0), UIKit.Colors.accent, { LayoutOrder = 2, Parent = menu }, function()
			if (snapshot.items.capsule or 0) > 0 then
				send({ kind = "capture" })
			end
		end)
		UIKit.button("Potion ×" .. (snapshot.items.potion or 0), Color3.fromRGB(90, 190, 120), { LayoutOrder = 3, Parent = menu }, function()
			if (snapshot.items.potion or 0) > 0 and snapshot.player.hp < snapshot.player.maxHp then
				send({ kind = "potion" })
			end
		end)
		UIKit.button("Équipe", Color3.fromRGB(110, 140, 235), { LayoutOrder = 4, Parent = menu }, function()
			showMenu("party")
		end)
		UIKit.button("Fuite", Color3.fromRGB(140, 135, 150), { LayoutOrder = 5, Parent = menu }, function()
			send({ kind = "run" })
		end)
	elseif kind == "moves" then
		for i, m in snapshot.player.moves do
			UIKit.button(string.format("%s  (%s · %d)", m.name, UIKit.typeLabel(m.type), m.power), UIKit.typeColor(m.type), { LayoutOrder = i, Parent = menu }, function()
				send({ kind = "move", index = i })
			end)
		end
		UIKit.button("Retour", Color3.fromRGB(140, 135, 150), { LayoutOrder = 10, Parent = menu }, function()
			showMenu("main")
		end)
	elseif kind == "party" then
		logLabel.Text = if snapshot.mustSwitch then "Choisis une créature pour continuer." else "Quelle créature envoyer ?"
		for i, c in snapshot.party do
			local usable = c.hp > 0 and i ~= snapshot.activeIndex
			local label = string.format("%s N.%d  %d/%d", c.name, c.level, c.hp, c.maxHp)
			UIKit.button(label, if usable then UIKit.typeColor(c.types[1]) else Color3.fromRGB(120, 120, 120), { LayoutOrder = i, Parent = menu }, function()
				if usable then
					send({ kind = "switch", index = i })
				end
			end)
		end
		if not snapshot.mustSwitch then
			UIKit.button("Retour", Color3.fromRGB(140, 135, 150), { LayoutOrder = 10, Parent = menu }, function()
				showMenu("main")
			end)
		end
	end
end

local function open(snap, events)
	snapshot = snap
	State.inBattle = true
	HudController.setVisible(false)
	root.Visible = true
	locked = true
	UIKit.clear(menu)
	renderSide("wild", snap.wild)
	renderSide("player", snap.player)
	playEvents(events)
	say("À toi, " .. snap.player.name .. " !")
	locked = false
	showMenu("main")
end

local function update(snap, events)
	snapshot = snap
	playEvents(events)
	renderSide("player", snap.player)
	renderSide("wild", snap.wild)
	locked = false
	showMenu("main")
end

local function close(_outcome, events)
	locked = true
	UIKit.clear(menu)
	playEvents(events)
	task.wait(0.4)
	root.Visible = false
	snapshot = nil
	State.inBattle = false
	HudController.setVisible(true)
end

function BattleController.start()
	gui = UIKit.new("ScreenGui", { Name = "PokanimeBattle", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	root = UIKit.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Visible = false, Parent = gui })
	UIKit.new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(170, 215, 255), Color3.fromRGB(190, 235, 170)), Rotation = 90, Parent = root })

	buildSide("wild")
	buildSide("player")

	local bottom = UIKit.new("Frame", { Size = UDim2.fromScale(0.96, 0.3), Position = UDim2.fromScale(0.02, 0.68), BackgroundColor3 = UIKit.Colors.panel, Parent = root })
	UIKit.round(bottom, 16)
	UIKit.stroke(bottom, 4)
	logLabel = UIKit.label({ Text = "", TextWrapped = true, Size = UDim2.fromScale(0.44, 0.8), Position = UDim2.fromScale(0.03, 0.1), Parent = bottom })
	UIKit.new("UITextSizeConstraint", { MaxTextSize = 30, Parent = logLabel })
	menu = UIKit.new("Frame", { Size = UDim2.fromScale(0.5, 0.9), Position = UDim2.fromScale(0.49, 0.05), BackgroundTransparency = 1, Parent = bottom })

	-- Les événements serveur sont traités dans l'ordre, un à la fois.
	local queue = {}
	local running = false
	local function enqueue(fn, ...)
		table.insert(queue, table.pack(fn, ...))
		if running then
			return
		end
		running = true
		task.spawn(function()
			while #queue > 0 do
				local job = table.remove(queue, 1)
				job[1](table.unpack(job, 2, job.n))
			end
			running = false
		end)
	end
	Remotes:WaitForChild("BattleStart").OnClientEvent:Connect(function(...)
		enqueue(open, ...)
	end)
	Remotes:WaitForChild("BattleUpdate").OnClientEvent:Connect(function(...)
		enqueue(update, ...)
	end)
	Remotes:WaitForChild("BattleEnd").OnClientEvent:Connect(function(...)
		enqueue(close, ...)
	end)
end

return BattleController
