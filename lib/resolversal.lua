-- resolversal.lua
-- Resolversal UI library. Written from scratch, no vendor code.
-- Plain Lua syntax; Roblox executor runtime.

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

Library.CornerRadius = 10
Library.ToggleKeybind = Enum.KeyCode.RightShift

Library.Scheme = {
	Background = Color3.fromRGB(10, 10, 14),
	Panel = Color3.fromRGB(22, 22, 28),
	PanelHigh = Color3.fromRGB(31, 31, 39),
	Card = Color3.fromRGB(17, 17, 22),
	Outline = Color3.fromRGB(32, 32, 40),
	Text = Color3.fromRGB(232, 232, 240),
	TextDim = Color3.fromRGB(110, 110, 124),
	Accent = Color3.fromRGB(124, 108, 240),
	Red = Color3.fromRGB(235, 82, 82),
	White = Color3.fromRGB(255, 255, 255),
}

Library.Font = Enum.Font.Gotham
Library.FontBold = Enum.Font.GothamMedium

local Scheme = Library.Scheme

--==================================================================
-- HELPERS
--==================================================================

local MOLTO_URL = "https://molto.pages.dev/source.lua"

local Molto
local MoltoLoaded = false

local function GetMolto()
	if MoltoLoaded then
		return Molto
	end
	MoltoLoaded = true

	local Success, Result = pcall(function()
		return loadstring(game:HttpGet(MOLTO_URL))()
	end)

	if Success and type(Result) == "table" then
		Molto = Result
	end

	return Molto
end

local ColorProps = {
	BackgroundColor3 = true,
	TextColor3 = true,
	ImageColor3 = true,
	Color = true,
	PlaceholderColor3 = true,
}

local ColorNames = {
	Background = true,
	Panel = true,
	PanelHigh = true,
	Card = true,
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

local function MakeIcon(Parent, Name, Size, ColorName, Position)
	if type(Name) ~= "string" or Name == "" then
		return nil
	end

	local Registry = GetMolto()
	if not Registry then
		return nil
	end

	local Icon = New("ImageLabel", {
		BackgroundTransparency = 1,
		ImageColor3 = ColorName or "TextDim",
		ImageTransparency = 0.25,
		Position = Position,
		Size = UDim2.fromOffset(Size, Size),
		Parent = Parent,
	})

	local Success = pcall(function()
		Registry.SetIcon(Icon, Name)
	end)

	if not Success then
		Icon:Destroy()
		return nil
	end

	return Icon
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

local SubTabProto = {}

function Library:CreateWindow(Info)
	Info = Info or {}

	local Width = 596
	local Height = 420

	if Info.Size then
		Width = Info.Size.X.Offset
		Height = Info.Size.Y.Offset
	end

	local HeaderHeight = 46
	local SidebarWidth = 176
	local ContentPadLeft = 20
	local ContentPadRight = 16
	local ColumnGap = 14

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
	Corner(Main, Info.CornerRadius or 10)
	Stroke(Main, "Outline")

	local Window = {
		ScreenGui = ScreenGui,
		Main = Main,
		Tabs = {},
		ActiveTab = nil,
	}

	--// Wordmark — logo comes from a Roblox asset id; no id, text only
	local LogoId = Info.Icon
	if LogoId ~= nil then
		LogoId = tostring(LogoId):gsub("rbxassetid://", "")
	end

	local HasLogo = type(LogoId) == "string" and LogoId:match("^%d+$") ~= nil

	if HasLogo then
		New("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://" .. LogoId,
			Position = UDim2.fromOffset(18, 15),
			Size = UDim2.fromOffset(16, 16),
			Parent = Main,
		})
	end

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.FontBold,
		Position = UDim2.fromOffset(HasLogo and 42 or 18, 15),
		Size = UDim2.fromOffset(200, 16),
		Text = Info.Title or "Resolversal",
		TextColor3 = "Text",
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Main,
	})

	local DragZone = New("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, HeaderHeight),
		Text = "",
		ZIndex = 5,
		Parent = Main,
	})

	Dragify(Main, DragZone)

	--// Sidebar
	local Sidebar = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, HeaderHeight),
		Size = UDim2.new(0, SidebarWidth, 1, -HeaderHeight),
		Parent = Main,
	})

	local SearchHolder = New("Frame", {
		BackgroundColor3 = "Panel",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(16, 4),
		Size = UDim2.new(0, 144, 0, 20),
		Parent = Sidebar,
	})
	Corner(SearchHolder, 5)

	local SearchIcon = MakeIcon(SearchHolder, "search", 11, "TextDim", UDim2.fromOffset(7, 5))
	if SearchIcon then
		SearchIcon.ImageTransparency = 0.4
	end

	local SearchBox = New("TextBox", {
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Font = Library.Font,
		PlaceholderText = "Search...",
		PlaceholderColor3 = Scheme.TextDim,
		Position = UDim2.fromOffset(22, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = "",
		TextColor3 = "Text",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = SearchHolder,
	})

	local TabList = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 38),
		Size = UDim2.new(1, -32, 1, -38),
		Parent = Sidebar,
	})

	New("UIListLayout", {
		Padding = UDim.new(0, 1),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = TabList,
	})

	--// Content
	local Content = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(SidebarWidth, HeaderHeight),
		Size = UDim2.new(1, -SidebarWidth, 1, -HeaderHeight),
		Parent = Main,
	})

	--// Window methods
	function Window:AddTab(Name, Icon)
		local SubTabsEnabled = false
		local Order

		if type(Name) == "table" then
			local Config = Name
			Name = Config.Name or "Tab"
			Icon = Config.Icon
			SubTabsEnabled = Config.SubTabs == true
			Order = Config.Order
		end

		Name = tostring(Name or "Tab")

		local Tab = {
			Name = Name,
			Icon = Icon,
			Groups = {},
			SubTabs = SubTabsEnabled,
			Order = Order or (#self.Tabs + 1),
		}

		local Button = New("TextButton", {
			BackgroundColor3 = "Panel",
			BackgroundTransparency = 1,
			LayoutOrder = Tab.Order,
			Size = UDim2.new(1, 0, 0, 28),
			Text = "",
			Parent = TabList,
		})
		Corner(Button, 5)

		local IconImage = MakeIcon(Button, Icon, 15, "TextDim", UDim2.fromOffset(6, 7))

		local Label = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Library.Font,
			Position = UDim2.fromOffset(IconImage and 28 or 6, 0),
			Size = UDim2.new(1, -34, 1, 0),
			Text = Name,
			TextColor3 = "TextDim",
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = Button,
		})

		local Page = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			Parent = Content,
		})

		-- subtab bar
		local SubTabBar = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 0, 22),
			Visible = SubTabsEnabled,
			Parent = Page,
		})

		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Parent = SubTabBar,
		})

		local SubTabPages = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, SubTabsEnabled and 38 or 8),
			Size = UDim2.new(1, 0, 1, SubTabsEnabled and -38 or -8),
			Parent = Page,
		})

		Tab.SubTabs = {}

		local ColumnWidth = (Width - SidebarWidth - ContentPadLeft - ContentPadRight - ColumnGap) / 2

		function Tab:AddSubTab(SubName, SubIcon)
			if type(SubName) == "table" then
				local Config = SubName
				SubName = Config.Name or "SubTab"
				SubIcon = Config.Icon
			end

			SubName = tostring(SubName or "SubTab")

			local Index = #self.SubTabs + 1

			local SubButton = New("TextButton", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = "Panel",
				BorderSizePixel = 0,
				LayoutOrder = Index,
				Size = UDim2.fromOffset(0, 22),
				Text = "",
				Parent = SubTabBar,
			})
			Corner(SubButton, 6)

			New("UIPadding", {
				PaddingLeft = UDim.new(0, 9),
				PaddingRight = UDim.new(0, 9),
				Parent = SubButton,
			})

			New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Parent = SubButton,
			})

			local SubIconImage = MakeIcon(SubButton, SubIcon, 12, "TextDim", UDim2.fromOffset(0, 0))
			if SubIconImage then
				SubIconImage.LayoutOrder = 1
			end

			local SubLabel = New("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Font = Library.Font,
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, 22),
				Text = SubName,
				TextColor3 = "TextDim",
				TextSize = 11,
				Parent = SubButton,
			})

			local SubPage = New("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Visible = false,
				Parent = SubTabPages,
			})

			local LeftColumn = New("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(ContentPadLeft, 0),
				Size = UDim2.new(0, ColumnWidth, 1, 0),
				Parent = SubPage,
			})
			New("UIListLayout", {
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = LeftColumn,
			})

			local RightColumn = New("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(ContentPadLeft + ColumnWidth + ColumnGap, 0),
				Size = UDim2.new(0, ColumnWidth, 1, 0),
				Parent = SubPage,
			})
			New("UIListLayout", {
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = RightColumn,
			})

			local SubTab = {
				Name = SubName,
				Icon = SubIcon,
				Button = SubButton,
				Label = SubLabel,
				IconImage = SubIconImage,
				Page = SubPage,
				LeftColumn = LeftColumn,
				RightColumn = RightColumn,
				Tab = self,
			}

			function SubTab:Show()
				for _, Other in pairs(Tab.SubTabs) do
					Other.Page.Visible = false
					Other.Button.BackgroundColor3 = Scheme.Panel
					Other.Label.TextColor3 = Scheme.TextDim
					if Other.IconImage then
						Other.IconImage.ImageColor3 = Scheme.TextDim
					end
				end

				SubPage.Visible = true
				SubButton.BackgroundColor3 = Scheme.PanelHigh
				SubLabel.TextColor3 = Scheme.Text
				if SubIconImage then
					SubIconImage.ImageColor3 = Scheme.Text
				end
				Tab.ActiveSubTab = SubTab
			end

			SubButton.MouseButton1Click:Connect(function()
				SubTab:Show()
			end)

			table.insert(self.SubTabs, SubTab)

			if #self.SubTabs == 1 then
				SubTab:Show()
			end

			return setmetatable(SubTab, { __index = SubTabProto })
		end

		Tab.Button = Button
		Tab.Page = Page
		Tab.Label = Label
		Tab.IconImage = IconImage

		function Tab:Show()
			for _, Other in pairs(Window.Tabs) do
				Other.Page.Visible = false
				Other.Button.BackgroundTransparency = 1
				Other.Label.TextColor3 = Scheme.TextDim
				if Other.IconImage then
					Other.IconImage.ImageColor3 = Scheme.TextDim
				end
			end

			Page.Visible = true
			Button.BackgroundTransparency = 1
			Label.TextColor3 = Scheme.Text
			if IconImage then
				IconImage.ImageColor3 = Scheme.Text
			end
			Window.ActiveTab = Tab
		end

		Button.MouseButton1Click:Connect(function()
			Tab:Show()
		end)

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
		if Value == nil then
			Main.Visible = not Main.Visible
		else
			Main.Visible = Value
		end
	end

	function Window:Destroy()
		ScreenGui:Destroy()
	end

	Library.Window = Window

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

local GroupProto = {}

function GroupProto:AddToggle(Idx, Info)
	Info = Info or {}

	local Row = New("TextButton", {
		BackgroundTransparency = 1,
		LayoutOrder = self:NextOrder(),
		Size = UDim2.new(1, 0, 0, 18),
		Text = "",
		Parent = self.Container,
	})

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.Font,
		Size = UDim2.new(1, -22, 1, 0),
		Text = Info.Text or Idx,
		TextColor3 = "Text",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Row,
	})

	local Box = New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = "Panel",
		BorderSizePixel = 0,
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Parent = Row,
	})
	Corner(Box, 3)
	local BoxStroke = Stroke(Box, "Outline")

	local Tick = New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.FontBold,
		Size = UDim2.fromScale(1, 1),
		Text = "\u{2713}",
		TextColor3 = "White",
		TextSize = 9,
		TextTransparency = 1,
		Parent = Box,
	})

	local Toggle = {
		Type = "Toggle",
		Idx = Idx,
		Value = Info.Default == true,
		Disabled = Info.Disabled == true,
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

function GroupProto:AddSlider(Idx, Info)
	Info = Info or {}

	local Min = Info.Min or 0
	local Max = Info.Max or 100
	local Step = Info.Rounding or 0

	local Holder = New("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = self:NextOrder(),
		Size = UDim2.new(1, 0, 0, 26),
		Parent = self.Container,
	})

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.Font,
		Size = UDim2.new(1, -60, 0, 13),
		Text = Info.Text or Idx,
		TextColor3 = "Text",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Holder,
	})

	local ValueLabel = New("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Font = Library.Font,
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 60, 0, 13),
		Text = "",
		TextColor3 = "TextDim",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = Holder,
	})

	local Bar = New("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 10),
		Text = "",
		Parent = Holder,
	})

	local Track = New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = "PanelHigh",
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 3),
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
		Size = UDim2.fromOffset(9, 9),
		ZIndex = 3,
		Parent = Bar,
	})
	Corner(Knob, 5)

	local Slider = {
		Type = "Slider",
		Idx = Idx,
		Value = Info.Default or Min,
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
		Slider:Display()
	end

	function Slider:SetMin(NewMin)
		Slider.Min = NewMin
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

function GroupProto:AddDropdown(Idx, Info)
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
		LayoutOrder = self:NextOrder(),
		Size = UDim2.new(1, 0, 0, 40),
		Parent = self.Container,
	})

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.Font,
		Size = UDim2.new(1, 0, 0, 13),
		Text = Info.Text or Idx,
		TextColor3 = "Text",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Row,
	})

	local Field = New("TextButton", {
		BackgroundColor3 = "Panel",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 17),
		Size = UDim2.new(1, 0, 0, 22),
		Text = "",
		Parent = Row,
	})
	Corner(Field, 5)
	Stroke(Field, "Outline")

	local FieldLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.Font,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Text = "",
		TextColor3 = "TextDim",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Field,
	})

	New("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Font = Library.Font,
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(10, 10),
		Text = "\u{2304}",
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
				BackgroundTransparency = 0.1,
				Position = UDim2.fromOffset(0, 24 + (Index - 1) * 20),
				Size = UDim2.new(1, 0, 0, 20),
				Text = "",
				ZIndex = 10,
				Parent = Field,
			})

			New("TextLabel", {
				BackgroundTransparency = 1,
				Font = Library.Font,
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -16, 1, 0),
				Text = tostring(Option),
				TextColor3 = "Text",
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 10,
				Parent = OptionRow,
			})

			OptionRow.MouseButton1Click:Connect(function()
				if Dropdown.Multi then
					if Dropdown.Value[Option] then
						Dropdown.Value[Option] = nil
					else
						Dropdown.Value[Option] = true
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

function GroupProto:AddLabel(Info)
	local Text = Info
	local Size = 11

	if type(Info) == "table" then
		Text = Info.Text or ""
		Size = Info.Size or 11
	end

	local Instance = New("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = Library.Font,
		LayoutOrder = self:NextOrder(),
		Size = UDim2.new(1, 0, 0, 0),
		Text = Text,
		TextColor3 = "Text",
		TextSize = Size,
		TextTransparency = 0.15,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = self.Container,
	})

	local Label = { Instance = Instance, Type = "Label" }

	function Label:SetText(NewText)
		Instance.Text = NewText
	end

	function Label:SetVisible(Visible)
		Instance.Visible = Visible
	end

	return setmetatable(Label, { __index = Instance })
end

function GroupProto:AddButton(Info)
	local Text = Info
	local Callback

	if type(Info) == "table" then
		Text = Info.Text or ""
		Callback = Info.Callback or Info.Func
	end

	local Instance = New("TextButton", {
		BackgroundColor3 = "Panel",
		BorderSizePixel = 0,
		Font = Library.Font,
		LayoutOrder = self:NextOrder(),
		Size = UDim2.new(1, 0, 0, 24),
		Text = Text,
		TextColor3 = "Text",
		TextSize = 11,
		Parent = self.Container,
	})
	Corner(Instance, 5)
	Stroke(Instance, "Outline")

	Instance.MouseButton1Click:Connect(function()
		if Callback then
			Callback()
		end
	end)

	local Button = { Instance = Instance, Type = "Button" }

	function Button:SetText(NewText)
		Instance.Text = NewText
	end

	function Button:SetVisible(Visible)
		Instance.Visible = Visible
	end

	return setmetatable(Button, { __index = Instance })
end

function GroupProto:NextOrder()
	self.ElementCount = (self.ElementCount or 0) + 1
	return self.ElementCount
end

local function CreateGroupbox(Tab, Column, Name)
	local Holder = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = "Card",
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Column,
	})
	Corner(Holder, 8)
	Stroke(Holder, "Outline")

	New("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 10),
		Parent = Holder,
	})

	New("UIListLayout", {
		Padding = UDim.new(0, 9),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = Holder,
	})

	New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Library.Font,
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 14),
		Text = Name,
		TextColor3 = "TextDim",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Holder,
	})

	local Container = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = Holder,
	})

	New("UIListLayout", {
		Padding = UDim.new(0, 9),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = Container,
	})

	local Group = setmetatable({
		Type = "Groupbox",
		Name = Name,
		Holder = Holder,
		Container = Container,
		Tab = Tab,
		ElementCount = 0,
	}, { __index = GroupProto })

	table.insert(Tab.Groups, Group)

	return Group
end



function SubTabProto:AddLeftGroupbox(Name)
	return CreateGroupbox(self, self.LeftColumn, Name)
end

function SubTabProto:AddRightGroupbox(Name)
	return CreateGroupbox(self, self.RightColumn, Name)
end

function SubTabProto:AddGroupbox(Name)
	return CreateGroupbox(self, self.LeftColumn, Name)
end

local TabProto = {}

function TabProto:SetVisible(Visible)
	self.Button.Visible = Visible
	if not Visible and self.Page.Visible then
		self.Page.Visible = false
	end
end

function TabProto:SetName(NewName)
	self.Name = NewName
	self.Label.Text = NewName
end

function TabProto:SetIcon(NewIcon)
	self.Icon = NewIcon
	if self.IconImage then
		self.IconImage:Destroy()
		self.IconImage = nil
	end
	self.IconImage = MakeIcon(self.Button, NewIcon, 15, "TextDim", UDim2.fromOffset(6, 7))
	self.Label.Position = UDim2.fromOffset(self.IconImage and 28 or 6, 0)
end

function TabProto:SetOrder(Order)
	self.Order = Order
	self.Button.LayoutOrder = Order
end

function TabProto:SetTooltip(Text)
	self.Tooltip = Text
end

function TabProto:DefaultSubTab()
	if not self._DefaultSubTab then
		self._DefaultSubTab = self:AddSubTab(self.Name, self.Icon)
	end
	return self._DefaultSubTab
end

function TabProto:AddLeftGroupbox(Name)
	return self:DefaultSubTab():AddLeftGroupbox(Name)
end

function TabProto:AddRightGroupbox(Name)
	return self:DefaultSubTab():AddRightGroupbox(Name)
end

function TabProto:AddGroupbox(Name)
	return self:DefaultSubTab():AddGroupbox(Name)
end

-- tabs get the prototype
local BaseCreateWindow = Library.CreateWindow

function Library:CreateWindow(Info)
	local Window = BaseCreateWindow(self, Info)

	local BaseAddTab = Window.AddTab

	function Window:AddTab(Name, Icon)
		local Tab = BaseAddTab(self, Name, Icon)
		return setmetatable(Tab, { __index = TabProto })
	end

	return Window
end

getgenv().Library = Library

return Library
