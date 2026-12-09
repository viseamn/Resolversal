# Resolversal

Roblox executor UI library, written from scratch. No vendored code.

## Layout

```
base.lua             entry — base window scaffold
lib/
  resolversal.lua    UI library (1,138 lines)
```

## Load

```lua
local repo = "https://raw.githubusercontent.com/viseamn/Resolversal/main/lib/"
local Library = loadstring(game:HttpGet(repo .. "resolversal.lua"))()
```

## API

```lua
local Window = Library:CreateWindow({ Title = "Resolversal", Size = UDim2.fromOffset(620, 470) })
local Tab    = Window:AddTab("Combat", "shield")

local Left  = Tab:AddLeftGroupbox("Section 1")
local Right = Tab:AddRightGroupbox("Section 1")

Left:AddToggle("Idx", { Text = "Toggle", Default = true })
Left:AddSlider("Idx", { Text = "Slider", Min = 0, Max = 100, Default = 50, Rounding = 1, Suffix = "%" })
Left:AddDropdown("Idx", { Text = "Dropdown", Values = { "a", "b" }, Default = "a" })
Left:AddLabel("Text")
Left:AddButton({ Text = "Button", Callback = function() end })
```

## Notes

- Executor-side only: needs `loadstring`, `game:HttpGet`, `gethui`.
- No external assets — icons are unicode glyphs, no CDN fetches.
- Every element lands in `Library.Options[Idx]` with `.Value`, `:SetValue()`, `:OnChanged()`.
