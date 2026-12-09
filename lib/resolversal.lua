-- resolversal.lua
-- Resolversal UI library — built from scratch.
-- Base pass: window, sidebar, tabs, groupboxes, five element types.
-- Plain Lua syntax so it parses clean; Roblox executor runtime.

local cloneref = cloneref or function(instance)
	return instance
end

local Players = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local CoreGui = cloneref(game:GetService("CoreGui"))

local gethui = gethui or function()
	return CoreGui
end
local protectgui = protectgui or function() end

local LocalPlayer = Players.LocalPlayer

--==================================================================
-- SCHEME
--==================================================================

local Library = {}

Library.Options = {}
Library.Toggles = {}
Library.Flags = {}
Library.Connections = {}

Library.CornerRadius = 8
Library.ToggleKeybind = Enum.KeyCode.RightShift
Library.Accent = Color3.fromRGB(139, 123, 245)

Library.Scheme = {
	Background = Color3.fromRGB(15, 15, 19),
	Panel = Color3.fromRGB(26, 26, 32),
	PanelHigh = Color3.fromRGB(33, 33, 40),
	Outline = Color3.fromRGB(38, 38, 46),
	Text = Color3.fromRGB(235, 235, 242),
	TextDim = Color3.fromRGB(122, 122, 136),
	Accent = Color3.fromRGB(139, 123, 245),
	Red = Color3.fromRGB(235, 82, 82),
	White = Color3.fromRGB(255, 255, 255),
}

Library.Font = Enum.Font.Gotham
Library.FontBold = Enum.Font.GothamMedium

local Scheme = Library.Scheme

--==================================================================
-- HELPERS
--==================================================================

local ColorProps = {
	BackgroundColor3 = true,
	TextColor3 = true,
	ImageColor3 = true,
}

local Icons = {
	shield = "\u{25C8}",
	wrench = "\u{2726}",
	eye = "\u{25C9}",
	settings = "\u{2699}",
	sparkles = "\u{2726}",
	user = "\u{25CF}",
	code = "\u{25C6}",
	star = "\u{2726}",
}

local function ResolveIcon(Icon)
	if type(Icon) ~= "string" or Icon == "" then
		return ""
	end
	local Glyph = Icons[string.lower(Icon)]
	if Glyph then
		return Glyph
	end
	if #Icon <= 2 then
		return Icon
	end
	return "\u{2022}"
end

local ColorNames = {
	Background = true,
	Panel = true,
	PanelHigh = true,
	Outline = true,
	Text = true,
	TextDim = true,
	Accent = true,
	Red = true,
	White = true,
}

local function New(ClassName, Props)
	local Instance = Instance.new(ClassName)

	for Key, Value in pairs(Props) do
		if Key ~= "Parent" then
			if type(Value) == "string" and ColorProps[Key] and ColorNames[Value] then
				Value = Scheme[Value]
			end
			Instance[Key] = Value
		end
	end

	if Props.Parent then
		Instance.Parent = Props.Parent
	end

	return Instance
end

local function Corner(Parent, Radius)
	return New("UICorner", {
		CornerRadius = UDim.new(0, Radius or Library.CornerRadius),
		Parent = Parent,
	})
end

local function Stroke(Parent, ColorName, Thickness)
	return New("UIStroke", {
		Color = ColorName or "Outline",
		Thickness = Thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = Parent,
	})
end

local function Padding(Parent, Top, Right, Bottom, Left)
	return New("UIPadding", {
		PaddingTop = UDim.new(0, Top or 0),
		PaddingRight = UDim.new(0, Right or Top or 0),
		PaddingBottom = UDim.new(0, Bottom or Top or 0),
		PaddingLeft = UDim.new(0, Left or Right or Top or 0),
		Parent = Parent,
	})
end

local function Dragify(Frame, Handle)
	local Dragging = false
	local StartPos
	local StartMouse

	Handle.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = true
			StartMouse = Input.Position
			StartPos = Frame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(Input)
		if not Dragging then
			return
		end
		if Input.UserInputType == Enum.UserInputType.MouseMovement
			or Input.UserInputType == Enum.UserInputType.Touch then
			local Delta = Input.Position - StartMouse
			Frame.Position = UDim2.new(
				StartPos.X.Scale,
				StartPos.X.Offset + Delta.X,
				StartPos.Y.Scale,
				StartPos.Y.Offset + Delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = false
		end
	end)
end

local function Round(Number, Step)
	if Step and Step > 0 then
		return math.floor(Number / Step + 0.5) * Step
	end
	return math.floor(Number + 0.5)
end

local function TrimNumber(Number)
	if Number % 1 == 0 then
		return tostring(math.floor(Number))
	end
	return tostring(Number)
end

--==================================================================
-- WINDOW
--==================================================================

function Library:CreateWindow(Info)
	Info = Info or {}

	local Width = 620
	local Height = 470

	if Info.Size then
		Width = Info.Size.X.Offset
		Height = Info.Size.Y.Offset
	end

	local ScreenGui = New("ScreenGui", {
		Name = "Resolversal",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	protectgui(ScreenGui)
	ScreenGui.Parent = gethui()

	local Main = New("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = "Background",
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(Width, Height),
		Parent = ScreenGui,
	})
	Corner(Main, Info.CornerRadius or 8)
	Stroke(Main, "Outline")

	local Window = {
		ScreenGui = ScreenGui,
		Main = Main,
		Tabs = {},
		ActiveTab = nil,
		Connections = {},
	}

	--// Header
	local Header = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 44),
		Parent = Main,
	})

	local Logo = New("Frame", {
		BackgroundColor3 = "Accent",
		Position = UDim2.fromOffset(16, 14),
		Size = UDim2.fromOffset(16, 16),
		Parent = Header,
	})
	Corner(Logo, 5)

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.FontBold,
		Position = UDim2.fromOffset(40, 14),
		Size = UDim2.fromOffset(160, 16),
		Text = Info.Title or "Resolversal",
		TextColor3 = "Text",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Header,
	})

	local DragZone = New("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -220, 1, 0),
		Text = "",
		Parent = Header,
	})

	Dragify(Main, DragZone)

	--// Body
	local Body = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		Parent = Main,
	})

	--// Sidebar
	local Sidebar = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 160, 1, 0),
		Parent = Body,
	})

	local SearchHolder = New("Frame", {
		BackgroundColor3 = "Panel",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 0, 26),
		Parent = Sidebar,
	})
	Corner(SearchHolder, 6)

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.Font,
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.fromOffset(12, 26),
		Text = "o",
		TextColor3 = "TextDim",
		TextSize = 11,
		Parent = SearchHolder,
	})

	local SearchBox = New("TextBox", {
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = Library.Font,
		PlaceholderText = "Search...",
		PlaceholderColor3 = Scheme.TextDim,
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = "",
		TextColor3 = "Text",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = SearchHolder,
	})

	local TabList = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 36),
		Size = UDim2.new(1, -24, 1, -36),
		Parent = Sidebar,
	})

	New("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = TabList,
	})

	--// Content
	local Content = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(160, 0),
		Size = UDim2.new(1, -160, 1, 0),
		Parent = Body,
	})

	--// Window methods
	function Window:AddTab(Name, Icon)
		Icon = ResolveIcon(Icon)
		local Tab = {
			Name = Name,
			Icon = Icon,
			Buttons = {},
			Groups = {},
			Order = #self.Tabs + 1,
		}

		local Button = New("TextButton", {
			BackgroundColor3 = "Panel",
			BackgroundTransparency = 1,
			LayoutOrder = Tab.Order,
			Size = UDim2.new(1, 0, 0, 30),
			Text = "",
			Parent = TabList,
		})
		Corner(Button, 6)

		local IconLabel = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.fromOffset(16, 30),
			Text = Tab.Icon,
			TextColor3 = "TextDim",
			TextSize = 13,
			Parent = Button,
		})

		local Label = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Position = UDim2.fromOffset(32, 0),
			Size = UDim2.new(1, -40, 1, 0),
			Text = Name,
			TextColor3 = "TextDim",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Button,
		})

		local Page = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			Parent = Content,
		})

		-- tab pill header
		local Pill = New("Frame", {
			BackgroundColor3 = "Panel",
			AnchorPoint = Vector2.new(0.5, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 0, 4),
			Size = UDim2.fromOffset(96, 22),
			Parent = Page,
		})
		Corner(Pill, 6)

		New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Size = UDim2.fromScale(1, 1),
			Text = Tab.Icon ~= "" and (Tab.Icon .. "  " .. Name) or Name,
			TextColor3 = "Text",
			TextSize = 12,
			Parent = Pill,
		})

		local Columns = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 34),
			Size = UDim2.new(1, 0, 1, -34),
			Parent = Page,
		})

		local LeftColumn = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(0.5, -14, 1, 0),
			Parent = Columns,
		})
		New("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = LeftColumn,
		})

		local RightColumn = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 4, 0, 0),
			Size = UDim2.new(0.5, -14, 1, 0),
			Parent = Columns,
		})
		New("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = RightColumn,
		})

		Tab.Button = Button
		Tab.Page = Page
		Tab.LeftColumn = LeftColumn
		Tab.RightColumn = RightColumn

		function Tab:Show()
			for _, Other in pairs(Window.Tabs) do
				Other.Page.Visible = false
				Other.Button.BackgroundTransparency = 1
				Other.Label.TextColor3 = Scheme.TextDim
				Other.IconLabel.TextColor3 = Scheme.TextDim
			end

			Page.Visible = true
			Button.BackgroundTransparency = 0.55
			Label.TextColor3 = Scheme.Text
			IconLabel.TextColor3 = Scheme.Text
			Window.ActiveTab = Tab
		end

		Button.MouseButton1Click:Connect(function()
			Tab:Show()
		end)

		Tab.Label = Label
		Tab.IconLabel = IconLabel

		table.insert(self.Tabs, Tab)

		if #self.Tabs == 1 then
			Tab:Show()
		end

		return Tab
	end

	function Window:SelectTab(Name)
		for _, Tab in pairs(self.Tabs) do
			if Tab.Name == Name then
				Tab:Show()
				return Tab
			end
		end
		return nil
	end

	function Window:Toggle(Value)
		local Visible
		if Value == nil then
			Visible = not Main.Visible
		else
			Visible = Value
		end
		Main.Visible = Visible
	end

	function Window:Destroy()
		ScreenGui:Destroy()
	end

	Library.Window = Window

	--// Toggle key
	UserInputService.InputBegan:Connect(function(Input, GameProcessed)
		if GameProcessed then
			return
		end
		if Input.KeyCode == Library.ToggleKeybind then
			Main.Visible = not Main.Visible
		end
	end)

	return Window
end

--==================================================================
-- GROUPBOX
--==================================================================

local function CreateGroupbox(Tab, Column, Name)
	local Holder = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Column,
	})

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.FontBold,
		Size = UDim2.new(1, 0, 0, 16),
		Text = Name,
		TextColor3 = "TextDim",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Holder,
	})

	local Container = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Holder,
	})

	New("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = Container,
	})

	local Group = {
		Type = "Groupbox",
		Name = Name,
		Holder = Holder,
		Container = Container,
		Tab = Tab,
		ElementCount = 0,
	}

	Group.__index = Group

	local function NextOrder()
		Group.ElementCount = Group.ElementCount + 1
		return Group.ElementCount
	end

	--// Toggle (checkbox)
	function Group:AddToggle(Idx, Info)
		Info = Info or {}

		local Value = Info.Default == true

		local Row = New("TextButton", {
			BackgroundTransparency = 1,
			LayoutOrder = NextOrder(),
			Size = UDim2.new(1, 0, 0, 20),
			Text = "",
			Parent = Container,
		})

		New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Size = UDim2.new(1, -24, 1, 0),
			Text = Info.Text or Idx,
			TextColor3 = "Text",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Row,
		})

		local Box = New("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = "Panel",
			BorderSizePixel = 0,
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(16, 16),
			Parent = Row,
		})
		Corner(Box, 4)
		local BoxStroke = Stroke(Box, "Outline")

		local Tick = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.FontBold,
			Size = UDim2.fromScale(1, 1),
			Text = "x",
			TextColor3 = "White",
			TextSize = 10,
			TextTransparency = 1,
			Parent = Box,
		})

		local Toggle = {
			Type = "Toggle",
			Idx = Idx,
			Value = Value,
			Disabled = Info.Disabled == true,
			Connections = {},
		}

		function Toggle:Display()
			if Toggle.Value then
				Box.BackgroundColor3 = Scheme.Accent
				BoxStroke.Transparency = 1
				Tick.TextTransparency = 0
			else
				Box.BackgroundColor3 = Scheme.Panel
				BoxStroke.Transparency = 0
				Tick.TextTransparency = 1
			end
		end

		function Toggle:SetValue(NewValue)
			Toggle.Value = NewValue and true or false
			Toggle:Display()
			if Info.Callback then
				Info.Callback(Toggle.Value)
			end
			if Info.Changed then
				Info.Changed(Toggle.Value)
			end
		end

		function Toggle:OnChanged(Func)
			Info.Changed = Func
		end

		Row.MouseButton1Click:Connect(function()
			if Toggle.Disabled then
				return
			end
			Toggle:SetValue(not Toggle.Value)
		end)

		Toggle:Display()

		Library.Options[Idx] = Toggle
		Library.Toggles[Idx] = Toggle

		return Toggle
	end

	--// Slider
	function Group:AddSlider(Idx, Info)
		Info = Info or {}

		local Min = Info.Min or 0
		local Max = Info.Max or 100
		local Step = Info.Rounding or 0
		local Value = Info.Default or Min

		local Holder = New("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = NextOrder(),
			Size = UDim2.new(1, 0, 0, 28),
			Parent = Container,
		})

		New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Size = UDim2.new(1, -70, 0, 14),
			Text = Info.Text or Idx,
			TextColor3 = "Text",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Holder,
		})

		local ValueLabel = New("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Font = Library.Font,
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.new(0, 70, 0, 14),
			Text = "",
			TextColor3 = "TextDim",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = Holder,
		})

		local Bar = New("TextButton", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 18),
			Size = UDim2.new(1, 0, 0, 10),
			Text = "",
			Parent = Holder,
		})

		local Track = New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = "Outline",
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 4),
			Parent = Bar,
		})
		Corner(Track, 2)

		local Fill = New("Frame", {
			BackgroundColor3 = "Accent",
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0, 1),
			Parent = Track,
		})
		Corner(Fill, 2)

		local Knob = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = "Text",
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(10, 10),
			ZIndex = 3,
			Parent = Bar,
		})
		Corner(Knob, 5)

		local Slider = {
			Type = "Slider",
			Idx = Idx,
			Value = Value,
			Min = Min,
			Max = Max,
			Disabled = Info.Disabled == true,
		}

		function Slider:Display()
			local X = 0
			if Slider.Max ~= Slider.Min then
				X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
			end
			X = math.clamp(X, 0, 1)

			Fill.Size = UDim2.fromScale(X, 1)
			Knob.Position = UDim2.fromScale(X, 0.5)

			local Text
			if Info.FormatDisplayValue then
				Text = Info.FormatDisplayValue(Slider, Slider.Value)
			else
				Text = TrimNumber(Slider.Value) .. (Info.Suffix or "")
			end
			ValueLabel.Text = tostring(Text)
		end

		function Slider:SetValue(NewValue)
			local Number = tonumber(NewValue)
			if not Number then
				return
			end

			Number = math.clamp(Number, Slider.Min, Slider.Max)
			Number = Round(Number, Step)

			if Number == Slider.Value then
				return
			end

			Slider.Value = Number
			Slider:Display()

			if Info.Callback then
				Info.Callback(Slider.Value)
			end
			if Info.Changed then
				Info.Changed(Slider.Value)
			end
		end

		function Slider:OnChanged(Func)
			Info.Changed = Func
		end

		function Slider:SetMax(NewMax)
			Slider.Max = NewMax
			Slider:SetValue(math.min(Slider.Value, NewMax))
			Slider:Display()
		end

		function Slider:SetMin(NewMin)
			Slider.Min = NewMin
			Slider:SetValue(math.max(Slider.Value, NewMin))
			Slider:Display()
		end

		local Dragging = false

		local function UpdateFromInput(Input)
			local Relative = (Input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X
			Relative = math.clamp(Relative, 0, 1)
			Slider:SetValue(Slider.Min + (Slider.Max - Slider.Min) * Relative)
		end

		Bar.InputBegan:Connect(function(Input)
			if Slider.Disabled then
				return
			end
			if Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch then
				Dragging = true
				UpdateFromInput(Input)
			end
		end)

		UserInputService.InputChanged:Connect(function(Input)
			if not Dragging then
				return
			end
			if Input.UserInputType == Enum.UserInputType.MouseMovement
				or Input.UserInputType == Enum.UserInputType.Touch then
				UpdateFromInput(Input)
			end
		end)

		UserInputService.InputEnded:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch then
				Dragging = false
			end
		end)

		Slider:Display()

		Library.Options[Idx] = Slider

		return Slider
	end

	--// Dropdown
	function Group:AddDropdown(Idx, Info)
		Info = Info or {}

		local Values = {}
		for _, Value in ipairs(Info.Values or {}) do
			table.insert(Values, Value)
		end

		local Multi = Info.Multi == true
		local Value

		if Multi then
			Value = {}
			if type(Info.Default) == "table" then
				for Key, State in pairs(Info.Default) do
					if State then
						Value[Key] = true
					end
				end
			end
		else
			Value = Info.Default or Values[1]
		end

		local Row = New("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = NextOrder(),
			Size = UDim2.new(1, 0, 0, 44),
			Parent = Container,
		})

		New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Size = UDim2.new(1, 0, 0, 14),
			Text = Info.Text or Idx,
			TextColor3 = "Text",
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Row,
		})

		local Field = New("TextButton", {
			BackgroundColor3 = "Panel",
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, 18),
			Size = UDim2.new(1, 0, 0, 24),
			Text = "",
			Parent = Row,
		})
		Corner(Field, 5)
		Stroke(Field, "Outline")

		local FieldLabel = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Position = UDim2.fromOffset(9, 0),
			Size = UDim2.new(1, -30, 1, 0),
			Text = "",
			TextColor3 = "TextDim",
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Field,
		})

		New("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			Font = Library.Font,
			Position = UDim2.new(1, -9, 0.5, 0),
			Size = UDim2.fromOffset(10, 10),
			Text = "v",
			TextColor3 = "TextDim",
			TextSize = 10,
			Parent = Field,
		})

		local Dropdown = {
			Type = "Dropdown",
			Idx = Idx,
			Value = Value,
			Values = Values,
			Multi = Multi,
			Open = false,
			Disabled = Info.Disabled == true,
			Buttons = {},
		}

		local function DisplayValue()
			if Multi then
				local Picked = {}
				for Key, State in pairs(Dropdown.Value) do
					if State then
						table.insert(Picked, Key)
					end
				end
				if #Picked == 0 then
					FieldLabel.Text = "..."
				else
					FieldLabel.Text = table.concat(Picked, ", ")
				end
			else
				FieldLabel.Text = tostring(Dropdown.Value or "...")
			end
		end

		function Dropdown:Close()
			for _, Button in pairs(self.Buttons) do
				Button:Destroy()
			end
			self.Buttons = {}
			self.Open = false
		end

		function Dropdown:OpenList()
			self:Close()

			for Index, Option in ipairs(self.Values) do
				local OptionRow = New("TextButton", {
					BackgroundColor3 = "Panel",
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(0, 26 + (Index - 1) * 22),
					Size = UDim2.new(1, 0, 0, 22),
					Text = "",
					ZIndex = 10,
					Parent = Field,
				})

				New("TextLabel", {
					BackgroundTransparency = 1,
					Font = Library.Font,
					Position = UDim2.fromOffset(9, 0),
					Size = UDim2.new(1, -18, 1, 0),
					Text = tostring(Option),
					TextColor3 = "TextDim",
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 10,
					Parent = OptionRow,
				})

				OptionRow.MouseButton1Click:Connect(function()
					if Dropdown.Multi then
						Dropdown.Value[Option] = not Dropdown.Value[Option] or nil
						if Dropdown.Value[Option] == false then
							Dropdown.Value[Option] = nil
						end
					else
						Dropdown.Value = Option
						Dropdown:Close()
					end

					DisplayValue()

					if Info.Callback then
						Info.Callback(Dropdown.Value)
					end
					if Info.Changed then
						Info.Changed(Dropdown.Value)
					end
				end)

				table.insert(self.Buttons, OptionRow)
			end

			self.Open = true
		end

		Field.MouseButton1Click:Connect(function()
			if Dropdown.Disabled then
				return
			end
			if Dropdown.Open then
				Dropdown:Close()
			else
				Dropdown:OpenList()
			end
		end)

		function Dropdown:SetValue(NewValue)
			Dropdown.Value = NewValue
			DisplayValue()
		end

		function Dropdown:OnChanged(Func)
			Info.Changed = Func
		end

		DisplayValue()

		Library.Options[Idx] = Dropdown

		return Dropdown
	end

	--// Label
	function Group:AddLabel(Info)
		local Text = Info
		if type(Info) == "table" then
			Text = Info.Text or ""
		end

		local Label = New("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Library.Font,
			LayoutOrder = NextOrder(),
			Size = UDim2.new(1, 0, 0, 0),
			Text = Text,
			TextColor3 = "TextDim",
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = Container,
		})

		function Label:SetText(NewText)
			Label.Text = NewText
		end

		return Label
	end

	--// Button
	function Group:AddButton(Info)
		local Text = Info
		local Callback
		if type(Info) == "table" then
			Text = Info.Text or ""
			Callback = Info.Callback or Info.Func
		end

		local Button = New("TextButton", {
			BackgroundColor3 = "Panel",
			BorderSizePixel = 0,
			Font = Library.Font,
			LayoutOrder = NextOrder(),
			Size = UDim2.new(1, 0, 0, 26),
			Text = Text,
			TextColor3 = "Text",
			TextSize = 12,
			Parent = Container,
		})
		Corner(Button, 5)
		Stroke(Button, "Outline")

		Button.MouseButton1Click:Connect(function()
			if Callback then
				Callback()
			end
		end)

		return Button
	end

	table.insert(Tab.Groups, Group)

	return Group
end

function Library:AddGroupbox(Tab, Side, Name)
	local Column = Tab.LeftColumn
	if Side == "Right" then
		Column = Tab.RightColumn
	end
	return CreateGroupbox(Tab, Column, Name)
end

--==================================================================
-- TAB EXTENSIONS
--==================================================================

local TabProto = {}

function TabProto:AddLeftGroupbox(Name)
	return CreateGroupbox(self, self.LeftColumn, Name)
end

function TabProto:AddRightGroupbox(Name)
	return CreateGroupbox(self, self.RightColumn, Name)
end

function TabProto:AddGroupbox(Name)
	return CreateGroupbox(self, self.LeftColumn, Name)
end

-- patch AddTab to give tabs their prototype
local BaseCreateWindow = Library.CreateWindow
function Library:CreateWindow(Info)
	local Window = BaseCreateWindow(self, Info)

	local BaseAddTab = Window.AddTab
	function Window:AddTab(Name, Icon)
		local Tab = BaseAddTab(self, Name, Icon)
		setmetatable(Tab, { __index = TabProto })
		return Tab
	end

	return Window
end

getgenv().Library = Library

return Library
