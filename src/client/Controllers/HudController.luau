-- HUD : argent, objets, équipe, notifications, choix du starter.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Formulas = require(Shared.Formulas)
local Views = require(Shared.Views)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local UIKit = require(script.Parent.UIKit)
local State = require(script.Parent.State)

local HudController = {}

local totalSpecies = 0
for _ in Creatures do
	totalSpecies += 1
end

local gui: ScreenGui
local topBar: Frame
local moneyLabel: TextLabel
local itemsLabel: TextLabel
local partyPanel: Frame
local starterScreen: Frame?
local toastHolder: Frame

function HudController.notify(text: string)
	local toast = UIKit.label({
		Text = text,
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 0,
		BackgroundColor3 = UIKit.Colors.panel,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = toastHolder,
	})
	UIKit.round(toast, 12)
	UIKit.stroke(toast, 3, UIKit.Colors.accent)
	UIKit.new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), Parent = toast })
	task.delay(4, function()
		TweenService:Create(toast, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.wait(0.45)
		toast:Destroy()
	end)
end

local function renderParty(view)
	UIKit.clear(partyPanel)
	UIKit.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = partyPanel })
	for i, c in view.party do
		local row = UIKit.new("TextButton", {
			Text = "",
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 58),
			BackgroundColor3 = if i == 1 then Color3.fromRGB(255, 235, 200) else UIKit.Colors.panel,
			AutoButtonColor = true,
			Parent = partyPanel,
		})
		UIKit.round(row, 10)
		UIKit.stroke(row, 2)
		UIKit.portrait(c, UDim2.fromOffset(46, 46), row).Position = UDim2.fromOffset(6, 6)
		UIKit.label({ Text = c.name .. "  N." .. c.level, Size = UDim2.new(1, -64, 0, 22), Position = UDim2.fromOffset(58, 5), Parent = row })
		local bar = UIKit.hpBar(row, UDim2.new(1, -70, 0, 10), UDim2.fromOffset(58, 32))
		bar.set(c.hp / c.maxHp)
		UIKit.label({ Text = c.hp .. "/" .. c.maxHp, Size = UDim2.new(0, 80, 0, 12), Position = UDim2.fromOffset(58, 44), TextColor3 = Color3.fromRGB(90, 90, 100), Parent = row })
		if i > 1 then
			row.Activated:Connect(function()
				if not State.inBattle then
					Remotes.SetLead:FireServer(i)
				end
			end)
		end
	end
end

local function showStarterPicker()
	if starterScreen then
		return
	end
	local screen = UIKit.new("Frame", { Name = "Starter", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 225, 235), Parent = gui })
	starterScreen = screen
	UIKit.new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 220, 235), Color3.fromRGB(200, 225, 255)), Rotation = 90, Parent = screen })
	UIKit.label({ Text = "Bienvenue à Pokanime ! Choisis ton premier compagnon", Size = UDim2.new(0.9, 0, 0.1, 0), Position = UDim2.fromScale(0.05, 0.06), TextXAlignment = Enum.TextXAlignment.Center, Parent = screen })
	local row = UIKit.new("Frame", { Size = UDim2.fromScale(0.9, 0.65), Position = UDim2.fromScale(0.05, 0.22), BackgroundTransparency = 1, Parent = screen })
	UIKit.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0.03, 0), Parent = row })
	for _, id in Config.StarterSpecies do
		local view = Views.creature(Formulas.newCreature(id, Config.StarterLevel, "preview"))
		local s = Creatures[id]
		local card = UIKit.new("Frame", { Size = UDim2.fromScale(0.3, 1), BackgroundColor3 = UIKit.Colors.panel, Parent = row })
		UIKit.round(card, 18)
		UIKit.stroke(card, 4, UIKit.typeColor(s.types[1]))
		UIKit.portrait(view, UDim2.fromScale(0.55, 0.55), card).Position = UDim2.fromScale(0.225, 0.05)
		UIKit.label({ Text = s.name .. " · " .. UIKit.typeLabel(s.types[1]), Size = UDim2.fromScale(0.9, 0.1), Position = UDim2.fromScale(0.05, 0.5), TextXAlignment = Enum.TextXAlignment.Center, Parent = card })
		UIKit.label({ Text = s.description, Font = Enum.Font.Gotham, TextWrapped = true, Size = UDim2.fromScale(0.9, 0.18), Position = UDim2.fromScale(0.05, 0.62), TextXAlignment = Enum.TextXAlignment.Center, Parent = card })
		UIKit.button("Choisir", UIKit.typeColor(s.types[1]), { Size = UDim2.fromScale(0.7, 0.1), Position = UDim2.fromScale(0.15, 0.85) }, function()
			Remotes.ChooseStarter:FireServer(id)
		end).Parent = card
	end
end

local function render(view)
	if not view then
		return
	end
	if not view.starterChosen then
		showStarterPicker()
	elseif starterScreen then
		starterScreen:Destroy()
		starterScreen = nil
	end
	moneyLabel.Text = "¥ " .. view.money
	itemsLabel.Text = string.format("Capsules ×%d   Potions ×%d   Carnet %d/%d", view.items.capsule or 0, view.items.potion or 0, view.dexCaught, totalSpecies)
	renderParty(view)
end

function HudController.start()
	local player = Players.LocalPlayer
	gui = UIKit.new("ScreenGui", { Name = "PokanimeHud", ResetOnSpawn = false, IgnoreGuiInset = true, Parent = player:WaitForChild("PlayerGui") })

	topBar = UIKit.new("Frame", { Size = UDim2.new(0, 420, 0, 70), Position = UDim2.fromOffset(16, 56), BackgroundColor3 = UIKit.Colors.panel, Parent = gui })
	UIKit.round(topBar, 14)
	UIKit.stroke(topBar, 3)
	moneyLabel = UIKit.label({ Text = "¥ …", Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 4), Parent = topBar })
	itemsLabel = UIKit.label({ Text = "", Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 38), Parent = topBar })

	partyPanel = UIKit.new("Frame", { Size = UDim2.new(0, 260, 0, 6 * 64), Position = UDim2.new(1, -276, 0, 56), BackgroundTransparency = 1, Parent = gui })

	toastHolder = UIKit.new("Frame", { Size = UDim2.new(0, 520, 0, 200), Position = UDim2.new(0.5, -260, 1, -220), BackgroundTransparency = 1, Parent = gui })
	UIKit.new("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, Parent = toastHolder })

	State.Changed.Event:Connect(render)
	render(State.profile)
	Remotes:WaitForChild("Notify").OnClientEvent:Connect(HudController.notify)
end

function HudController.setVisible(visible: boolean)
	if gui then
		topBar.Visible = visible
		partyPanel.Visible = visible
	end
end

return HudController
