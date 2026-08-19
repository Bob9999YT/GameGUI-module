local module = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local ClientSounds = script.Sounds

local Appear = ClientSounds.Appear
local Disappear = ClientSounds.Disappear
local TitleMusic = ClientSounds.Loading

local Camera = workspace.CurrentCamera

local Open, OpenUI = false, nil
local TimesOpened = 0

local FunctionTypes = {

	--[[
	-- a example, this stuff does extra stuff when opening if u want
	["Inventory"] = {
		Function = function(Toggle)
			if not Toggle then
				InventoryModule.CloseAllNets()
			end
		end
	}
	]]

	["Disable"] = {
		Function = function()

		end,
	}
}

local Tweens = {
	["Open"] = {
		[Camera] = {
			Info = TweenInfo.new(.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

			Target = {
				FieldOfView = 40
			},

			Target2 = {
				FieldOfView = 15
			},

			Target3 = {
				FieldOfView = 0
			}
		},

		[Lighting.Blur] = {
			Info = TweenInfo.new(.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

			Target = {
				Size = 40
			},

			Target2 = {
				Size = 120
			},

			Target3 = {
				Size = 999
			}
		},
	},

	["Close"] = {
		[Camera] = {
			Info = TweenInfo.new(.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

			Target = {
				FieldOfView = 70
			},

			Target2 = {
				FieldOfView = 40
			},

			Target3 = {
				FieldOfView = 0
			}
		},

		[Lighting.Blur] = {
			Info = TweenInfo.new(.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),

			Target = {
				Size = 0
			},

			Target2 = {
				Size = 40
			},

			Target3 = {
				Size = 999
			}
		},
	},
}

function module.Opening(UI, State)
	if not UI:GetAttribute("TargetSize") then
		UI:SetAttribute("TargetSize", UI.Size)
	end

	--Match.DisableUIS(true)
	if not _G.DisableKeybinds then
		local Function = function()
			UI.Visible = not UI.Visible
			print(State)
			Open = {
				UI = UI,
				State = UI.Visible,
			}

			if UI.Visible then
				OpenUI = UI	
				Appear:Play()

				UI.Size = UDim2.new(UI.Size.X.Scale / 1.3 , 0, UI.Size.Y.Scale / 1.3, 0)

				TweenService:Create(UI, TweenInfo.new(.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Size = UI:GetAttribute("TargetSize")}):Play()
				UI:GetPropertyChangedSignal("Visible"):Once(function()
					if not UI.Visible then
						UI.Size = UI:GetAttribute("TargetSize") 
						OpenUI = nil
					end
				end)
			else
				UI.Size = UI:GetAttribute("TargetSize") 
				Disappear:Play()

				OpenUI = nil
			end	

			module.Zoom(State, nil, {UI, Open})
			TimesOpened += 1
		end

		if Open then
			if Open.UI ~= UI and Open.State then		
				if Open.State == false then
					Function()
				end

				Open.UI.Visible = false
				UI.Visible = true

				Open = {
					UI = UI,
					State = UI.Visible,
				}
				return 
			end
		end
		Function()
	end
end

function module.GetInt(t)
	for Key, Value in pairs(t) do
		return {
			Key = Key,
			Value = Value,
		}
	end
end

function module.Zoom(State, Bypass, Function, Load)
	for Key, Int in pairs(Tweens) do
		if State == Key then
			if Function then
				if FunctionTypes[Function[1].Name] then
					FunctionTypes[Function[1].Name].Function(Function[2].State)
				end
			end

			for TweenKey, Item in pairs(Int) do
				if typeof(Item) == "table" then
					local Target = module.GetInt(Item.Target)

					if Bypass then
						Target = module.GetInt(Tweens[State][TweenKey].Target2)
						Item = Tweens[State][TweenKey]
					elseif Load then
						Target = module.GetInt(Tweens[State][TweenKey].Target3)
						Item = Tweens[State][TweenKey]
					end

					-- manual cuz automatic keys are impossible (at least i remember when scripting this)
					if Target.Key == "FieldOfView" then
						TweenService:Create(TweenKey, Item.Info, {FieldOfView = Target.Value}):Play()
					elseif Target.Key == "Size" then
						TweenService:Create(TweenKey, Item.Info, {Size = Target.Value}):Play()
					end
				end
			end
		end
	end
end

return module
