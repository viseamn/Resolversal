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
local Window = Library:CreateWindow({
    Title = "Resolversal",
    Icon = 95816097006870,          -- Roblox asset id; omit for text-only wordmark
    Size = UDim2.fromOffset(596, 420),
})

local Tab = Window:AddTab("Combat", "shield")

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
- Icons come from [Molto](https://molto.pages.dev/) (`lucide` provider by default), loaded lazily on first icon.
  Pass a lucide name as the second `AddTab` argument — `"shield"`, `"wrench"`, `"eye"`, `"settings"`, `"search"`.
  If Molto fails to load, icons are skipped and labels shift left; nothing breaks.
- Every element lands in `Library.Options[Idx]` with `.Value`, `:SetValue()`, `:OnChanged()`.
