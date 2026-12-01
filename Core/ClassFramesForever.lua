-- Class Frames Forever: los marcos de unidad, de grupo y de banda de WoW Forever con el
-- color de la clase de cada personaje (borde y aro del retrato, circulo del nivel, nombre
-- y barra de vida). Solo WoW Forever.
--
-- Como se tine: la textura de Blizzard se desatura y se le pone el color (SetDesaturated +
-- SetVertexColor; en las barras SetStatusBarDesaturated + SetStatusBarColor). Se guarda
-- como estaba para devolverla al apagar la opcion o al pasar a una unidad sin color.
-- Blizzard vuelve a pintar el marco en ciertos momentos (cambio de objetivo, clasificacion
-- elite/rara, vehiculo, grupo): ahi se engancha el addon para volver a tenir.
--
-- Marcos compactos (grupo estilo banda y banda): usan el mismo codigo que las placas de
-- nombre, asi que solo se tocan los que tienen groupType de grupo o banda. Blizzard los
-- pinta en CompactUnitFrame_UpdateHealthColor / _UpdateName y aqui se tine justo despues.
--
-- Valores secretos: UnitIsPlayer, UnitClass y UnitReaction se comprueban con issecretvalue
-- antes de usarlos como clave; si llegan secretos, ese marco se queda como Blizzard.
-- Estructura de los marcos contrastada con Gethe/wow-ui-source, rama "forever".

local ADDON_NAME, ns = ...

-- Claves de los ajustes: marcos de unidad, grupo y banda
ns.FRAMES = { "player", "pet", "target", "targettarget", "focus", "focustarget", "party", "raid" }
-- Partes que se pueden tenir; cada marco dice cuales tiene
ns.PARTS = { "border", "level", "name", "health" }

function ns.DefaultFrame()
    return { enabled = true, border = true, level = true, name = true, health = true,
        reaction = false, healthCustom = false, rgb = { r = 0.2, g = 0.8, b = 0.2 } }
end

local function Secret(v) return issecretvalue and issecretvalue(v) end

-- Color de la unidad: el de su clase si es un jugador y, si se pide, el de su reaccion
-- (hostil, neutral, amistoso) si es un PNJ. nil = sin color (se queda el de Blizzard).
function ns.UnitColor(unit, reaction)
    if not unit or Secret(unit) or not UnitExists(unit) then return end
    local isPlayer = UnitIsPlayer(unit)
    if Secret(isPlayer) then return end
    if isPlayer then
        local _, class = UnitClass(unit)
        if class == nil or Secret(class) then return end
        local c = (C_ClassColor and C_ClassColor.GetClassColor(class)) or RAID_CLASS_COLORS[class]
        if c then return c.r, c.g, c.b end
        return
    end
    if reaction then
        local r = UnitReaction(unit, "player")
        if r == nil or Secret(r) then return end
        local c = FACTION_BAR_COLORS and FACTION_BAR_COLORS[r]
        if c then return c.r, c.g, c.b end
    end
end

-- ==========================================
-- TENIR Y DEVOLVER
-- ==========================================
-- Como estaba cada region antes de tenirla (claves debiles: los marcos de grupo se reciclan)
local orig = setmetatable({}, { __mode = "k" })
ns.orig = orig
local painting = false

-- Textura o barra. fresh: Blizzard la acaba de pintar (marcos compactos), asi que sin color
-- no hay que devolver nada, solo olvidar lo guardado.
local function Tint(obj, r, g, b, fresh)
    if not obj then return end
    local bar = obj.SetStatusBarColor ~= nil
    painting = true
    if r then
        if not orig[obj] then
            if bar then
                local o = { obj:GetStatusBarColor() }
                o.desat = obj.GetStatusBarDesaturated and obj:GetStatusBarDesaturated() or false
                orig[obj] = o
            else
                local o = { obj:GetVertexColor() }
                o.desat = obj:IsDesaturated() or false
                orig[obj] = o
            end
        end
        if bar then
            if obj.SetStatusBarDesaturated then obj:SetStatusBarDesaturated(true) end
            obj:SetStatusBarColor(r, g, b)
        else
            obj:SetDesaturated(true)
            obj:SetVertexColor(r, g, b)
        end
    elseif orig[obj] then
        local o = orig[obj]
        orig[obj] = nil
        if not fresh then
            if bar then
                if obj.SetStatusBarDesaturated then obj:SetStatusBarDesaturated(o.desat) end
                obj:SetStatusBarColor(o[1], o[2], o[3], o[4])
            else
                obj:SetDesaturated(o.desat)
                obj:SetVertexColor(o[1], o[2], o[3], o[4])
            end
        end
    end
    painting = false
end

-- Texto del nombre. Los marcos de unidad lo pintan con su fuente (amarillo de
-- GameFontNormalSmall) y se cambia con SetTextColor; los compactos con SetVertexColor
-- (compact = true), como hace Blizzard en CompactUnitFrame_UpdateName.
local function TintText(fs, r, g, b, fresh, compact)
    if not fs then return end
    local get, set = compact and "GetVertexColor" or "GetTextColor", compact and "SetVertexColor" or "SetTextColor"
    if r then
        if not orig[fs] then orig[fs] = { fs[get](fs) } end
        fs[set](fs, r, g, b)
    elseif orig[fs] then
        local o = orig[fs]
        orig[fs] = nil
        if not fresh then fs[set](fs, o[1], o[2], o[3], o[4]) end
    end
end
ns.Tint, ns.TintText = Tint, TintText

-- ==========================================
-- MARCOS DE UNIDAD Y DE GRUPO
-- ==========================================
-- Cada marco: su unidad, de quien toma el color (la mascota, del jugador) y sus partes.
-- Las partes se buscan al pintar: algunas no existen hasta que carga el marco.
local function Main(frame) return frame.TargetFrameContent.TargetFrameContentMain end
local UNIT_FRAMES = {
    player = { unit = "player", parts = function()
        local c, m = PlayerFrame.PlayerFrameContainer, PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
        return { border = c.FrameTexture, level = m.LevelBackgroundCircle, name = PlayerName, health = PlayerFrame_GetHealthBar() }
    end },
    pet = { unit = "pet", colorUnit = "player", parts = function()
        return { border = PetFrameTexture, name = PetName, health = PetFrameHealthBar }
    end },
}
local function TargetLike(key, frame)
    UNIT_FRAMES[key] = { unit = key, parts = function()
        local m = Main(frame)
        return { border = frame.TargetFrameContainer.FrameTexture, level = m.LevelBackgroundCircle, name = m.Name,
            health = m.HealthBarsContainer.HealthBar }
    end }
    UNIT_FRAMES[key .. "target"] = { unit = key .. "target", parts = function()
        local tot = frame.totFrame
        return { border = tot.FrameTexture, name = tot.Name, health = tot.HealthBar }
    end }
end
ns.UNIT_FRAMES = UNIT_FRAMES

-- Que partes tiene cada clave de ajustes (para el panel)
ns.HAS = {
    player = { border = true, level = true, name = true, health = true },
    pet = { border = true, name = true, health = true },
    target = { border = true, level = true, name = true, health = true },
    focus = { border = true, level = true, name = true, health = true },
    targettarget = { border = true, name = true, health = true },
    focustarget = { border = true, name = true, health = true },
    party = { border = true, name = true, health = true },
    raid = { name = true, health = true },
}

local function DB(key) return ClassFramesForeverDB.frames[key] end

-- Color de cada parte segun los ajustes; nil = la de Blizzard
local function PartColors(cfg, unit, colorUnit, isConnected)
    local r, g, b
    if cfg.enabled and isConnected ~= false then r, g, b = ns.UnitColor(colorUnit or unit, cfg.reaction) end
    local hr, hg, hb = r, g, b
    if cfg.enabled and cfg.health and cfg.healthCustom and UnitExists(unit) then
        hr, hg, hb = cfg.rgb.r, cfg.rgb.g, cfg.rgb.b
    end
    return r, g, b, hr, hg, hb
end
ns.PartColors = PartColors

local function PaintParts(key, parts, unit, colorUnit, fresh)
    local cfg = DB(key)
    local r, g, b, hr, hg, hb = PartColors(cfg, unit, colorUnit)
    local function On(part) return cfg[part] and ns.HAS[key][part] end
    Tint(parts.border, On("border") and r or nil, g, b)
    Tint(parts.level, On("level") and r or nil, g, b)
    TintText(parts.name, On("name") and r or nil, g, b, fresh)
    Tint(parts.health, On("health") and hr or nil, hg, hb, fresh)
end

-- La barra de vida de un marco de unidad: si Blizzard la repinta, se vuelve a tenir
local hookedBars = {}
local function WatchBar(bar, repaint)
    if not bar or hookedBars[bar] then return end
    hookedBars[bar] = true
    hooksecurefunc(bar, "SetStatusBarColor", function()
        if orig[bar] and not painting then repaint() end
    end)
end

local function PaintUnitFrame(key)
    local info = UNIT_FRAMES[key]
    local ok, parts = pcall(info.parts) -- un marco que aun no existe no rompe el resto
    if not ok or not parts then return end
    WatchBar(parts.health, function() PaintUnitFrame(key) end)
    PaintParts(key, parts, info.unit, info.colorUnit)
end

-- Grupo clasico (PartyFrame.MemberFrame1..4): cada uno con su unidad (party1..4)
local function PaintParty()
    if not PartyFrame or not PartyFrame.PartyMemberFramePool then return end
    for member in PartyFrame.PartyMemberFramePool:EnumerateActive() do
        local parts = { border = member.Texture, name = member.Name,
            health = member.HealthBarContainer and member.HealthBarContainer.HealthBar }
        WatchBar(parts.health, function() PaintParty() end)
        PaintParts("party", parts, member.unit)
    end
end

-- ==========================================
-- MARCOS COMPACTOS (GRUPO ESTILO BANDA Y BANDA)
-- ==========================================
-- Solo grupo y banda: las placas de nombre y la arena usan el mismo codigo
local function CompactKey(frame)
    if not frame or (frame.IsForbidden and frame:IsForbidden()) then return end
    local types = CompactRaidGroupTypeEnum
    if not types or not frame.unit or Secret(frame.unit) then return end
    if frame.groupType == types.Raid then return "raid" end
    if frame.groupType == types.Party then return "party" end
end
ns.CompactKey = CompactKey

-- Desde el gancho (Blizzard acaba de pintar) restore es nil; desde PaintAll (cambio en
-- el panel) es true y, sin color, se devuelve el de antes.
local function OnCompactHealth(frame, restore)
    local key = CompactKey(frame)
    if not key then return end
    local cfg = DB(key)
    local connected = UnitIsConnected(frame.unit)
    if Secret(connected) then connected = nil end
    local _, _, _, hr, hg, hb = PartColors(cfg, frame.unit, nil, connected)
    painting = true
    Tint(frame.healthBar, cfg.health and hr or nil, hg, hb, not restore)
    painting = false
end

local function OnCompactName(frame, restore)
    local key = CompactKey(frame)
    if not key then return end
    local cfg = DB(key)
    local r, g, b = PartColors(cfg, frame.unit)
    TintText(frame.name, cfg.name and r or nil, g, b, not restore, true)
end
ns.OnCompactHealth, ns.OnCompactName = OnCompactHealth, OnCompactName

function ns.PaintAll()
    for key in pairs(UNIT_FRAMES) do PaintUnitFrame(key) end
    PaintParty()
    -- Compactos: se tinen aqui mismo (llamar a las funciones de Blizzard desde un addon
    -- ensuciaria (taint) los marcos de banda, que son protegidos)
    local function Compact(frame)
        OnCompactHealth(frame, true)
        OnCompactName(frame, true)
    end
    if CompactRaidFrameContainer and CompactRaidFrameContainer.ApplyToFrames then
        CompactRaidFrameContainer:ApplyToFrames("normal", Compact)
    end
    if CompactPartyFrame and CompactPartyFrame.memberUnitFrames then
        for _, f in ipairs(CompactPartyFrame.memberUnitFrames) do Compact(f) end
    end
end

-- Despues de los manejadores de Blizzard del mismo evento
local pending
local function PaintSoon()
    if pending then return end
    pending = true
    C_Timer.After(0, function()
        pending = false
        ns.PaintAll()
    end)
end
ns.PaintSoon = PaintSoon

-- ==========================================
-- ARRANQUE
-- ==========================================
local function LoadDB()
    local db = ClassFramesForeverDB or {}
    ClassFramesForeverDB = db
    db.frames = type(db.frames) == "table" and db.frames or {}
    for _, key in ipairs(ns.FRAMES) do
        local f, def = db.frames[key], ns.DefaultFrame()
        if type(f) ~= "table" then f = def end
        for k, v in pairs(def) do
            if type(v) == "boolean" then f[k] = (f[k] == nil) and v or f[k] == true end
        end
        local c = type(f.rgb) == "table" and f.rgb or {}
        local function Channel(v, d) return type(v) == "number" and math.min(math.max(v, 0), 1) or d end
        f.rgb = { r = Channel(c.r, def.rgb.r), g = Channel(c.g, def.rgb.g), b = Channel(c.b, def.rgb.b) }
        db.frames[key] = f
    end
end
ns.LoadDB = LoadDB

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        self:UnregisterEvent("ADDON_LOADED")
        LoadDB()
        TargetLike("target", TargetFrame)
        TargetLike("focus", FocusFrame)
        ns.CreateOptions()

        -- Momentos en que Blizzard vuelve a pintar el arte del marco
        for _, f in ipairs({ TargetFrame, FocusFrame }) do
            if f and f.CheckClassification then hooksecurefunc(f, "CheckClassification", PaintSoon) end
            if f and f.totFrame and f.totFrame.Update then hooksecurefunc(f.totFrame, "Update", PaintSoon) end
        end
        for _, fn in ipairs({ "PlayerFrame_ToPlayerArt", "PlayerFrame_ToVehicleArt", "PlayerFrame_UpdateLevel" }) do
            if _G[fn] then hooksecurefunc(fn, PaintSoon) end
        end
        if PetFrame and PetFrame.Update then hooksecurefunc(PetFrame, "Update", PaintSoon) end
        if PartyFrame and PartyFrame.UpdateMemberFrames then hooksecurefunc(PartyFrame, "UpdateMemberFrames", PaintSoon) end
        if CompactUnitFrame_UpdateHealthColor then hooksecurefunc("CompactUnitFrame_UpdateHealthColor", OnCompactHealth) end
        if CompactUnitFrame_UpdateName then hooksecurefunc("CompactUnitFrame_UpdateName", OnCompactName) end

        for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED",
            "GROUP_ROSTER_UPDATE", "UNIT_PET", "UNIT_FACTION", "UNIT_NAME_UPDATE", "UNIT_CONNECTION" }) do
            self:RegisterEvent(e)
        end
        self:RegisterUnitEvent("UNIT_TARGET", "target", "focus")
        return
    end
    PaintSoon()
end)
