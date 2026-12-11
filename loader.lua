
local url = "https://raw.githubusercontent.com/scriptboxxx/XREXZOB-DEX/main/main.lua"

local ok, source = pcall(function()
    return game:HttpGet(url)
end)

if not ok then
    warn("Gagal download main.lua: " .. tostring(source))
    return
end

local fn, err = loadstring(source)
if not fn then
    warn("Gagal menjalankan script: " .. tostring(err))
    return
end

fn()
