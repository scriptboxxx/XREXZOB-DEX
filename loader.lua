-- XREXZOB DEX Explorer loader
-- Replace the two values below after uploading to GitHub.
local OWNER = "YOUR_GITHUB_USERNAME"
local REPO = "YOUR_REPOSITORY"
local BRANCH = "main"
local FILE = "src/main.lua"

local url = ("https://raw.githubusercontent.com/%s/%s/%s/%s"):format(
    OWNER, REPO, BRANCH, FILE
)

local ok, source = pcall(function()
    return game:HttpGet(url)
end)

if not ok or type(source) ~= "string" or #source < 100 then
    warn("[XREXZOB DEX] Failed to download main.lua. Check OWNER/REPO/BRANCH.")
    return
end

local compile = loadstring
if type(compile) ~= "function" then
    warn("[XREXZOB DEX] This environment does not provide loadstring.")
    return
end

local fn, err = compile(source)
if not fn then
    warn("[XREXZOB DEX] Compile error: " .. tostring(err))
    return
end

local ran, runErr = pcall(fn)
if not ran then
    warn("[XREXZOB DEX] Runtime error: " .. tostring(runErr))
end
