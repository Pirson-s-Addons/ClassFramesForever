local ADDON_NAME, ns = ...
local L = ns.L

-- ==========================================
-- OPCIONES
-- ==========================================
-- Raiz "Acerca de" (UI/About.lua) y, colgando de ella, "General": arriba se elige el
-- marco (jugador, objetivo, grupo, banda...) y debajo que partes se tinen con el color de
-- clase, si los PNJ llevan el color de su reaccion y el color propio de la barra de vida.

local HEADER = "|cffC47FF3"
local LOGO = "Interface\\AddOns\\ClassFramesForever\\img\\logo_cff"
local ICON = "Interface\\AddOns\\ClassFramesForever\\img\\icon_cff"

local function AddTooltip(widget, text)
    widget:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(text, nil, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- Atenuado: SetEnabled (si es un control) + alpha 0.5
local function SetActive(region, on)
    if region.SetEnabled then region:SetEnabled(on) end
    region:SetAlpha(on and 1 or 0.5)
end

local function CreateGeneral()
    local panel = CreateFrame("Frame")
    panel:Hide()
    local x = 16
    local selected = "player"
    local refreshers = {}
    local function Refresh()
        for _, refresh in ipairs(refreshers) do refresh() end
    end
    local function Frame() return ClassFramesForeverDB.frames[selected] end
    local function Changed()
        Refresh()
        ns.PaintAll()
    end

    local function Label(dx, y, text, template)
        local fs = panel:CreateFontString(nil, "ARTWORK", template or "GameFontHighlight")
        fs:SetPoint("TOPLEFT", dx, y)
        fs:SetText(text)
        return fs
    end
    local function Line(y)
        local line = panel:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(1, 1, 1, 0.1)
        line:SetSize(580, 1)
        line:SetPoint("TOPLEFT", x, y)
    end
    local function Checkbox(name, dx, y, text, tooltip, get, set)
        local cb = CreateFrame("CheckButton", name, panel, "InterfaceOptionsCheckButtonTemplate")
        cb:SetPoint("TOPLEFT", dx, y)
        _G[cb:GetName() .. "Text"]:SetText(text)
        cb:SetScript("OnClick", function(self)
            set(self:GetChecked() and true or false)
            Changed()
        end)
        AddTooltip(cb, tooltip)
        refreshers[#refreshers + 1] = function() cb:SetChecked(get()) end
        return cb
    end

    Label(x, -16, L.OPTIONS_TITLE, "GameFontNormalLarge")
    local logo = panel:CreateTexture(nil, "ARTWORK")
    logo:SetSize(110, 110)
    logo:SetPoint("TOPRIGHT", -38, -5)
    logo:SetTexture(LOGO)
    local version = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    version:SetPoint("TOP", logo, "BOTTOM", 0, -2)
    version:SetText("v" .. (C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "?"))

    -- Marco que se edita
    Label(x, -56, HEADER .. L.FRAMES_HEADER .. "|r", "GameFontNormal")
    Label(x, -86, L.EDIT_FRAME)
    local dropdown = CreateFrame("Frame", "ClassFramesForever_Frame", panel, "UIDropDownMenuTemplate")
    dropdown:SetPoint("TOPLEFT", x + 130, -78)
    UIDropDownMenu_SetWidth(dropdown, 180)
    AddTooltip(dropdown, L.EDIT_FRAME_TOOLTIP)
    UIDropDownMenu_Initialize(dropdown, function()
        for _, key in ipairs(ns.FRAMES) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = L["FRAME_" .. key:upper()]
            info.value = key
            info.checked = selected == key
            info.func = function()
                selected = key
                Refresh()
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    refreshers[#refreshers + 1] = function() UIDropDownMenu_SetText(dropdown, L["FRAME_" .. selected:upper()]) end

    local enabled = Checkbox("ClassFramesForever_Enabled", x, -112, L.ENABLED, L.ENABLED_TOOLTIP,
        function() return Frame().enabled end, function(on) Frame().enabled = on end)
    Line(-148)

    -- Partes del marco
    Label(x, -164, HEADER .. L.PARTS_HEADER .. "|r", "GameFontNormal")
    local parts = {}
    for i, part in ipairs(ns.PARTS) do
        parts[part] = Checkbox("ClassFramesForever_" .. part, x, -184 - (i - 1) * 26, L["PART_" .. part:upper()],
            L["PART_" .. part:upper() .. "_TOOLTIP"], function() return Frame()[part] end, function(on) Frame()[part] = on end)
    end
    local reaction = Checkbox("ClassFramesForever_Reaction", x, -298, L.REACTION, L.REACTION_TOOLTIP,
        function() return Frame().reaction end, function(on) Frame().reaction = on end)
    Line(-334)

    -- Color propio de la barra de vida, con su muestra
    Label(x, -350, HEADER .. L.HEALTH_HEADER .. "|r", "GameFontNormal")
    local custom = Checkbox("ClassFramesForever_HealthCustom", x, -370, L.HEALTH_CUSTOM, L.HEALTH_CUSTOM_TOOLTIP,
        function() return Frame().healthCustom end, function(on) Frame().healthCustom = on end)
    local swatch = CreateFrame("Button", nil, panel)
    swatch:SetSize(22, 22)
    swatch:SetPoint("LEFT", _G[custom:GetName() .. "Text"], "RIGHT", 10, 0)
    local border = swatch:CreateTexture(nil, "BACKGROUND")
    border:SetAllPoints()
    border:SetColorTexture(1, 1, 1, 0.6)
    local fill = swatch:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", 2, -2)
    fill:SetPoint("BOTTOMRIGHT", -2, 2)
    local function SetColor(r, g, b)
        Frame().rgb = { r = r, g = g, b = b }
        Changed()
    end
    swatch:SetScript("OnClick", function()
        local c = Frame().rgb
        ColorPickerFrame:SetupColorPickerAndShow({
            r = c.r, g = c.g, b = c.b, hasOpacity = false,
            swatchFunc = function() SetColor(ColorPickerFrame:GetColorRGB()) end,
            cancelFunc = function(prev) SetColor(prev.r, prev.g, prev.b) end,
        })
    end)
    AddTooltip(swatch, L.COLOR_PICK_TOOLTIP)

    -- Atenuado: el marco apagado, las partes que ese marco no tiene y la muestra sin color propio
    refreshers[#refreshers + 1] = function()
        local on, has = Frame().enabled, ns.HAS[selected]
        for part, cb in pairs(parts) do SetActive(cb, on and has[part] == true) end
        SetActive(reaction, on and selected ~= "raid" and selected ~= "party")
        SetActive(custom, on and Frame().health)
        local c = Frame().rgb
        fill:SetColorTexture(c.r, c.g, c.b)
        SetActive(swatch, on and Frame().health and Frame().healthCustom)
    end
    Line(-410)

    local reset = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    reset:SetSize(180, 26)
    reset:SetPoint("TOPLEFT", x, -426)
    reset:SetText(L.DEFAULTS)
    reset:SetScript("OnClick", function()
        for _, key in ipairs(ns.FRAMES) do ClassFramesForeverDB.frames[key] = ns.DefaultFrame() end
        Changed()
    end)

    -- "Aplicar a...": menu con una casilla por cada otro marco (todas marcadas de
    -- entrada) y "Aplicar", que copia los ajustes del marco que se edita en los marcados
    -- (las partes que un marco no tiene se guardan igual y no hacen nada)
    local applyTo = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    applyTo:SetSize(180, 26)
    applyTo:SetPoint("LEFT", reset, "RIGHT", 10, 0)
    applyTo:SetText(L.APPLY_TO)
    AddTooltip(applyTo, L.APPLY_TO_TOOLTIP)
    local skip = {} -- marcos desmarcados en el menu (se recuerda mientras dure la sesion)
    applyTo:SetScript("OnClick", function(self)
        MenuUtil.CreateContextMenu(self, function(_, root)
            for _, key in ipairs(ns.FRAMES) do
                if key ~= selected then
                    root:CreateCheckbox(L["FRAME_" .. key:upper()],
                        function() return not skip[key] end,
                        function() skip[key] = not skip[key] or nil end)
                end
            end
            root:CreateDivider()
            root:CreateButton(L.APPLY, function()
                for _, key in ipairs(ns.FRAMES) do
                    if key ~= selected and not skip[key] then
                        ClassFramesForeverDB.frames[key] = CopyTable(Frame())
                    end
                end
                Changed()
            end)
        end)
    end)

    panel:SetScript("OnShow", Refresh)
    return panel
end

function ns.CreateOptions()
    local root = ns.CreateAbout({
        name = "Class Frames Forever",
        listName = "Class Frames",
        logo = LOGO,
        icon = ICON,
        github = "https://github.com/Pirson-s-Addons/ClassFramesForever",
        curseforge = "https://www.curseforge.com/wow/addons/class-frames-forever",
        commands = { { "/cff", L.CMD_OPEN } },
    })
    local general = Settings.RegisterCanvasLayoutSubcategory(root, CreateGeneral(), L.GENERAL)

    SLASH_CLASSFRAMESFOREVER1 = "/cff"
    SlashCmdList.CLASSFRAMESFOREVER = function() Settings.OpenToCategory(general:GetID()) end
end

-- Menu de addons del minimapa (## AddonCompartmentFunc del .toc): lo mismo que el comando
function ClassFramesForever_OnAddonCompartmentClick()
    local open = SlashCmdList and SlashCmdList.CLASSFRAMESFOREVER
    if open then open("") end
end
