ExoYsCombatLogger = ExoYsCombatLogger or {}

local ECL = ExoYsCombatLogger
local LibExoY = LibExoYsUtilities
local EM = GetEventManager() 
local SV 
local CombatLog = {}
local EffectLog = {}

ECL.name = "ExoYsCombatLogger" 

local function OnCombatStart( )
    CombatLog = {}
    EffectLog = {}
end

local function OnCombatEnd() 
    table.insert(SV.combatLog, CombatLog) 
    table.insert(SV.effectLog, EffectLog)
end

local function OnCombatEvent( ... ) 
    local param = {...} 

    local abilityId = param[17]
    --if not watchedAbility[abilityId] then return end 

    local abilityName = GetAbilityName(abilityId) 
    if not string.find(string.lower(abilityName), "ritual") then return end 
    table.remove(param, 1)
    local eventTable = {}
    table.insert(eventTable, GetTimeString() )
    for _, v in ipairs(param) do 
        table.insert(eventTable, v)
    end

    table.insert(CombatLog, eventTable) 
end 

local function OnEffectChanged( ... ) 
    local param = {...} 

    local abilityId = param[16]
    local abilityName = GetAbilityName(abilityId) 
    if not string.find(string.lower(abilityName), "ritual") then return end 
    table.remove(param, 1)

    local eventTable = {}
    table.insert(eventTable, GetTimeString() )
    for _, v in ipairs(param) do 
        table.insert(eventTable, v)
    end

    table.insert(CombatLog, eventTable) 
end

local function Initialize() 
    SV = ZO_SavedVars:NewAccountWide("ExoYsCombatLoggerSavedVariable", 0, nil, {combatLog = {}, effectLog={}})
    EM:RegisterForEvent( ECL.name.."CombatEvent", EVENT_COMBAT_EVENT, OnCombatEvent )
    EM:RegisterForEvent( ECL.name.."EffectChanged", EVENT_EFFECT_CHANGED, OnEffectChanged ) 
    LibExoY.RegisterForEvent("CombatStart", "ExoYsCombatLogger", OnCombatStart )
    LibExoY.RegisterForEvent("CombatEnd", "ExoYsCombatLogger", OnCombatEnd )
end

local function OnAddonLoaded(_, addonName) 
    if addonName ~= ECL.name then return end 
    EM:UnregisterForEvent( ECL.name, EVENT_ADD_ON_LOADED )
    Initialize() 
end

EM:RegisterForEvent( ECL.name, EVENT_ADD_ON_LOADED, OnAddonLoaded )
