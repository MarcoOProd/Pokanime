-- Petits utilitaires d'interface (style animé : couleurs vives, coins arrondis, contours épais).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TypeChart = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("TypeChart"))

local UIKit = {}

UIKit.Font = Enum.Font.FredokaOne
UIKit.Colors = {
	panel = Color3.fromRGB(255, 250, 240),
	ink = Color3.fromRGB(40, 35, 60),
	accent = Color3.fromRGB(255, 110, 150),
	hpGood = Color3.fromRGB(90, 210, 110),
	hpMid = Color3.fromRGB(250, 200, 60),
	hpLow = Color3.fromRGB(235, 80, 70),
}

function UIKit.new(className: string, props: { [string]: any }, children: { Instance }?)
	local inst = Instance.new(className)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	if children then
		for _, c in children do
			c.Parent = inst
		end
	end
	if props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

function UIKit.round(inst: GuiObject, radius: number?)
	UIKit.new("UICorner", { CornerRadius = UDim.new(0, radius or 12), Parent = inst })
	return inst
end

function UIKit.stroke(inst: GuiObject, thickness: number?, color: Color3?)
	UIKit.new("UIStroke", { Thickness = thickness or 3, Color = color or UIKit.Colors.ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = inst })
	return inst
end

function UIKit.typeColor(typeName: string): Color3
	local t = TypeChart.Types[typeName]
	return if t then t.color else Color3.new(0.6, 0.6, 0.6)
end

function UIKit.typeLabel(typeName: string): string
	local t = TypeChart.Types[typeName]
	return if t then t.label else typeName
end

function UIKit.label(props)
	local defaults = {
		BackgroundTransparency = 1,
		Font = UIKit.Font,
		TextColor3 = UIKit.Colors.ink,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in props do
		defaults[k] = v
	end
	return UIKit.new("TextLabel", defaults)
end

function UIKit.button(text: string, color: Color3, props, onClick: () -> ())
	local defaults = {
		Text = text,
		Font = UIKit.Font,
		TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundColor3 = color,
		AutoButtonColor = true,
	}
	for k, v in props do
		defaults[k] = v
	end
	local b = UIKit.new("TextButton", defaults)
	UIKit.round(b, 10)
	UIKit.stroke(b, 3)
	UIKit.new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), Parent = b })
	UIKit.new("UITextSizeConstraint", { MaxTextSize = 28, Parent = b })
	b.Activated:Connect(onClick)
	return b
end

-- Portrait provisoire : cercle coloré selon le type + initiale. Utilise view.image si défini.
function UIKit.portrait(view, size: UDim2, parent: Instance?)
	local color = UIKit.typeColor(view.types[1])
	local frame = UIKit.new("Frame", { Name = "Portrait", Size = size, BackgroundColor3 = color, Parent = parent })
	UIKit.new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = frame })
	UIKit.stroke(frame, 4)
	UIKit.new("UIAspectRatioConstraint", { Parent = frame })
	if view.image and view.image ~= "" then
		UIKit.new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = view.image, ScaleType = Enum.ScaleType.Fit, Parent = frame })
	else
		if view.types[2] then
			UIKit.new("UIGradient", { Color = ColorSequence.new(color, UIKit.typeColor(view.types[2])), Rotation = 45, Parent = frame })
		end
		UIKit.label({ Text = string.sub(view.name, 1, 1), Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Color3.new(1, 1, 1), Parent = frame })
	end
	return frame
end

function UIKit.hpColor(ratio: number): Color3
	if ratio > 0.5 then
		return UIKit.Colors.hpGood
	elseif ratio > 0.2 then
		return UIKit.Colors.hpMid
	end
	return UIKit.Colors.hpLow
end

function UIKit.hpBar(parent: Instance, size: UDim2, position: UDim2)
	local back = UIKit.new("Frame", { Name = "HpBar", Size = size, Position = position, BackgroundColor3 = Color3.fromRGB(60, 55, 70), Parent = parent })
	UIKit.round(back, 6)
	local fill = UIKit.new("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = UIKit.Colors.hpGood, Parent = back })
	UIKit.round(fill, 6)
	local api = {}
	function api.set(ratio: number, animate: boolean?)
		ratio = math.clamp(ratio, 0, 1)
		local goal = { Size = UDim2.fromScale(ratio, 1), BackgroundColor3 = UIKit.hpColor(ratio) }
		if animate then
			TweenService:Create(fill, TweenInfo.new(0.5, Enum.EasingStyle.Quad), goal):Play()
		else
			fill.Size = goal.Size
			fill.BackgroundColor3 = goal.BackgroundColor3
		end
	end
	return api
end

function UIKit.clear(parent: Instance)
	for _, c in parent:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

return UIKit
