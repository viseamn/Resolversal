# Resolversal

Roblox executor UI base built on a Linoria-derived library.

## Layout

```
base.lua             entry — base window scaffold
lib/
  resolversal.lua    UI library (vendored)
  ThemeManager.lua   theme save/load/apply + 18 built-in themes
  SaveManager.lua    config save/load/autoload
example/
  Example.lua        full reference build
```

## Load

```lua
local repo = "https://raw.githubusercontent.com/viseamn/Resolversal/main/lib/"
local Library = loadstring(game:HttpGet(repo .. "resolversal.lua"))()
```

## Notes

- Executor-side only: needs `game:HttpGet`, `loadstring`, `writefile` / `isfile` / `listfiles`.
- UI textures are fetched from the upstream library CDN at runtime, not from this repo.
