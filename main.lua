--[[
    ============================================================================================
    PRISM HUB - [UPD] SURVIVE THE APOCALYPSE
    Style Preset : Glass Monochrome Edition (black glass, white edge light, light-gray pills)
    PlaceId      : 116139828947259 | Lobby PlaceId: 90148635862803 | UniverseId: 9098570654
    ============================================================================================
    Master Loader & Orchestrator:
    1. Safe Cleanup of Previous Instance & Protection Setup
    2. Downloads & Injects Core Environment, Remotes, Compatibility & Configuration
    3. Loads Modular Engines: Combat, Abilities, Looting, Structures, Movement & Visuals
    4. Compiles the PRISM HUB UI Library (Sidebar Tabs + Horizontal Sub Tabs)
    5. Instantiates 8 Hub Tabs with Live Telemetry, Drag/Resize & Responsive Text

    !! BEFORE PUBLISHING: set RAW_BASE_URL below to YOUR OWN repository (raw URL ending in "/").
    !! Alternatively set  _G.PRISM_RAW_BASE_URL = "https://raw.githubusercontent.com/<you>/<repo>/main/"
    !! before running this file. Local files in the executor workspace are always tried first.
    ============================================================================================
]]

-- 1. Instance Cleanup Guard
if _G.STA_MasterHub_Loaded and type(_G.STA_MasterHub_Cleanup) == "function" then
    pcall(_G.STA_MasterHub_Cleanup)
end
_G.STA_MasterHub_Loaded = true

-- 2. Shared Master Hub Context
local Hub = {
    Alive = true,
}
_G.STA_MasterHub = Hub

local RAW_BASE_URL = rawget(_G, "PRISM_RAW_BASE_URL") or "https://raw.githubusercontent.com/noire-ux/ESTEA/main/"

local readfile_fn = rawget(_G, "readfile") or rawget(getfenv and getfenv() or {}, "readfile")
local isfile_fn = rawget(_G, "isfile") or rawget(getfenv and getfenv() or {}, "isfile")

local function LoadModule(relativePath)
    local source = nil

    -- Check local filesystem in workspace for offline testing / development
    if isfile_fn and readfile_fn then
        local localPaths = {
            relativePath,
            "survive the apocalypse/" .. relativePath,
            "Survive the Apocalypse Script/" .. relativePath,
            "SurviveTheApocalypse/" .. relativePath,
            "PrismHub/" .. relativePath,
            "PRISM HUB/" .. relativePath,
        }
        for _, path in ipairs(localPaths) do
            local okE, exists = pcall(isfile_fn, path)
            if okE and exists then
                local okR, content = pcall(readfile_fn, path)
                if okR and type(content) == "string" and #content > 10 then
                    source = content
                    break
                end
            end
        end
    end

    -- If not local, fetch live from GitHub Raw
    if not source then
        if RAW_BASE_URL:find("<USERNAME>", 1, true) then
            error("[PRISM HUB Loader] RAW_BASE_URL is not set. Edit main.lua (or set _G.PRISM_RAW_BASE_URL) to your own repository, or place the files in your executor workspace folder.")
        end
        local targetUrl = RAW_BASE_URL .. relativePath .. "?t=" .. tostring(os.time())
        local okGet, res = pcall(function()
            return game:HttpGet(targetUrl)
        end)
        if okGet and type(res) == "string" and #res > 10 then
            source = res
        else
            error(string.format("[PRISM HUB Loader] Failed to fetch module '%s' from GitHub: %s", relativePath, tostring(res)))
        end
    end

    local chunk, compileErr = loadstring(source, relativePath)
    if not chunk then
        error(string.format("[PRISM HUB Loader] Syntax error in module '%s': %s", relativePath, tostring(compileErr)))
    end

    local okExec, result = pcall(chunk, Hub)
    if not okExec then
        error(string.format("[PRISM HUB Loader] Runtime error executing module '%s': %s", relativePath, tostring(result)))
    end

    return result
end

-- 3. Sequenced Modular Bootstrap

-- Stage 1: Core Foundation & Configuration
LoadModule("core/env.lua")
LoadModule("core/config.lua")
LoadModule("core/lang.lua")
LoadModule("core/utils.lua")

-- Stage 2: Feature Engines
LoadModule("modules/combat.lua")
LoadModule("modules/abilities.lua")
LoadModule("modules/looting.lua")
LoadModule("modules/structures.lua")
LoadModule("modules/movement.lua")
LoadModule("modules/visuals.lua")
LoadModule("modules/autofarm.lua")

-- Stage 3: PRISM HUB UI Library Engine
local uilib = LoadModule("ui/uilib.lua")
if uilib and not Hub.UILib then
    Hub.UILib = uilib
end

-- Stage 4: Interface Construction & Automation Loops
LoadModule("interface.lua")

-- 4. Global Cleanup Registration
_G.STA_MasterHub_Cleanup = function()
    Hub.Alive = false
    _G.STA_MasterHub_Loaded = false

    if Hub.Connections then
        for _, conn in ipairs(Hub.Connections) do
            pcall(function() conn:Disconnect() end)
        end
    end

    if Hub.Lang and Hub.Lang.Clear then
        pcall(Hub.Lang.Clear)
    end

    if Hub.Visuals and Hub.Visuals.ClearAllESP then
        pcall(Hub.Visuals.ClearAllESP)
    end

    if Hub.Combat then
        pcall(function()
            if Hub.Combat.KillAuraHighlight then Hub.Combat.KillAuraHighlight:Destroy() end
            if Hub.Combat.VirtualBulletPart then Hub.Combat.VirtualBulletPart:Destroy() end
        end)
        if Hub.Combat.Cleanup then
            pcall(Hub.Combat.Cleanup)
        end
        if Hub.GameModules and Hub.GameModules.Bullet then
            if Hub.Combat.OriginalBulletHitscan then
                Hub.GameModules.Bullet.BulletHitscan = Hub.Combat.OriginalBulletHitscan
            end
            Hub.GameModules.Bullet.__PrismHooked = nil
        end
        if Hub.Combat.ShakeModule then
            if Hub.Combat.OriginalShake then
                Hub.Combat.ShakeModule.Shake = Hub.Combat.OriginalShake
            end
            if Hub.Combat.OriginalShakeChar then
                Hub.Combat.ShakeModule.ShakeChar = Hub.Combat.OriginalShakeChar
            end
        end
        if Hub.Combat.OriginalGetAutoTarget then
            _G.getCurrentAutoTargetPosition = Hub.Combat.OriginalGetAutoTarget
        end
        if Hub.Combat.OriginalRecoil then
            _G.recoil = Hub.Combat.OriginalRecoil
        end
    end

    if Hub.Visuals and Hub.Visuals.ESPContainer then
        pcall(function() Hub.Visuals.ESPContainer:Destroy() end)
    end

    if Hub.Window and Hub.Window.ScreenGui then
        pcall(function() Hub.Window.ScreenGui:Destroy() end)
    end
end
