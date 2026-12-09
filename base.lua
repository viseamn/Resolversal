-- base.lua — Resolversal base UI
-- Structure only. No logic, no theme manager, no save manager.
-- Element inventory mirrors the reference screenshot 1:1.

local REPO = "https://raw.githubusercontent.com/viseamn/Resolversal/main/lib/"

local Library = loadstring(game:HttpGet(REPO .. "resolversal.lua"))()
local Options = Library.Options

--// Window
local Window = Library:CreateWindow({
	Title = "Resolversal",
	Icon = "sparkles",
	Size = UDim2.fromOffset(620, 470),
	Center = true,
	AutoShow = true,
	Resizable = false,
	CornerRadius = 8,
	NotifySide = "Right",
	ShowCustomCursor = true,
})

--// Tabs
local Tabs = {
	Combat = Window:AddTab("Combat", "shield"),
	Misc = Window:AddTab("Misc", "wrench"),
	Visuals = Window:AddTab("Visuals", "eye"),
	Settings = Window:AddTab("Settings", "settings"),
}

local Combat = Tabs.Combat

--// Columns
local Left = Combat:AddLeftGroupbox("Section 1")
local Right = Combat:AddRightGroupbox("Section 1")

--============================ LEFT ============================--

Left:AddToggle("L_Toggle", {
	Text = "Toggle",
})

Left:AddToggle("L_EnabledToggle", {
	Text = "Enabled Toggle",
	Default = true,
})

Left:AddToggle("L_TooltipField", {
	Text = "Tooltip Field Toggle",
	Default = true,
	Tooltip = "Single line tooltip",
})

Left:AddToggle("L_TooltipMultiline", {
	Text = "Tooltip Multiline Toggle",
	Default = true,
	Tooltip = "Line one\nLine two\nLine three",
})

Left:AddSlider("L_IntegerSlider", {
	Text = "Integer Slider",
	Min = 0,
	Max = 100,
	Default = 50,
	Rounding = 1,
	Suffix = "%",
})

Left:AddSlider("L_FloatSlider", {
	Text = "Float Slider",
	Min = 0,
	Max = 10,
	Default = 0,
	Rounding = 0.1,
	Suffix = "m/s",
})

Left:AddSlider("L_DecimalSlider", {
	Text = "Decimal Slider",
	Min = 0,
	Max = 1,
	Default = 0.5,
	Rounding = 0.01,
	Suffix = "s",
})

Left:AddSlider("L_StringSlider", {
	Text = "String Slider",
	Min = 0,
	Max = 100,
	Default = 0,
	FormatDisplayValue = function()
		return "inf"
	end,
})

Left:AddSlider("L_RangeSlider", {
	Text = "Range Slider",
	Min = 0,
	Max = 1000,
	Default = 500,
	Rounding = 1,
	FormatDisplayValue = function()
		return "0 - 1000"
	end,
})

Left:AddLabel({
	Text = "This Is A Text Label That Can Also Be Used As A Paragraph. The Quick Brown Fox Jumps Over The Lazy Dog. You Can Also Break Lines Like This. Or Like This",
	DoesWrap = true,
	Size = 12,
})

Left:AddDropdown("L_DropdownSingle", {
	Text = "Dropdown (Single)",
	Values = { "option1", "option2", "option3" },
	Default = "option1",
})

Left:AddDropdown("L_DropdownMulti", {
	Text = "Dropdown (Multi)",
	Values = { "option1", "option2", "option3" },
	Default = {},
	Multi = true,
})

--============================ RIGHT ============================--

Right:AddToggle("R_Toggle", {
	Text = "Toggle",
})

Right:AddToggle("R_EnabledToggle", {
	Text = "Enabled Toggle",
	Default = true,
})

Right:AddToggle("R_TooltipField", {
	Text = "Tooltip Field Toggle",
	Default = true,
	Tooltip = "Single line tooltip",
})

Right:AddToggle("R_TooltipMultiline", {
	Text = "Tooltip Multiline Toggle",
	Default = true,
	Tooltip = "Line one\nLine two\nLine three",
})

Right:AddSlider("R_IntegerSlider", {
	Text = "Integer Slider",
	Min = 0,
	Max = 100,
	Default = 50,
	Rounding = 1,
	Suffix = "%",
})

Right:AddSlider("R_FloatSlider", {
	Text = "Float Slider",
	Min = 0,
	Max = 10,
	Default = 0,
	Rounding = 0.1,
	Suffix = "m/s",
})

Right:AddSlider("R_DecimalSlider", {
	Text = "Decimal Slider",
	Min = 0,
	Max = 1,
	Default = 0.5,
	Rounding = 0.01,
	Suffix = "s",
})

Right:AddSlider("R_StringSlider", {
	Text = "String Slider",
	Min = 0,
	Max = 100,
	Default = 0,
	FormatDisplayValue = function()
		return "inf"
	end,
})

Right:AddSlider("R_RangeSlider", {
	Text = "Range Slider",
	Min = 0,
	Max = 1000,
	Default = 500,
	Rounding = 1,
	FormatDisplayValue = function()
		return "0 - 1000"
	end,
})

Right:AddLabel({
	Text = "This Is A Text Label That Can Also Be Used As A Paragraph. The Quick Brown Fox Jumps Over The Lazy Dog. You Can Also Break Lines Like This. Or Like This",
	DoesWrap = true,
	Size = 12,
})

Right:AddDropdown("R_DropdownSingle", {
	Text = "Dropdown (Single)",
	Values = { "option1", "option2", "option3" },
	Default = "option1",
})

Right:AddDropdown("R_DropdownMulti", {
	Text = "Dropdown (Multi)",
	Values = { "option1", "option2", "option3" },
	Default = {},
	Multi = true,
})

--// Menu toggle key
Library.ToggleKeybind = Enum.KeyCode.RightShift
