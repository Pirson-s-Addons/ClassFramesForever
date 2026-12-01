local ADDON_NAME, ns = ...

-- ==========================================
-- ESPAÑOL (esES / esMX)
-- ==========================================
local locale = GetLocale()
if locale ~= "esES" and locale ~= "esMX" then return end
local L = ns.L

L["OPTIONS_TITLE"] = "Opciones de Class Frames Forever"
L["GENERAL"] = "General"
L["DEFAULTS"] = "Valores por defecto"
L["VERSION"] = "Versión:"
L["AUTHOR"] = "Autor:"
L["LINKS"] = "Enlaces"
L["COMMANDS"] = "Comandos"
L["SELECT"] = "Seleccionar"
L["SELECT_TOOLTIP"] = "Selecciona el enlace entero para que puedas copiarlo con Ctrl+C. WoW no deja a los addons escribir en el portapapeles, así que el último paso lo das tú."
L["ABOUT_DESC"] = "Pinta los marcos de unidad, de grupo y de banda con el color de la clase de cada personaje: borde del marco y aro del retrato, círculo del nivel, nombre y barra de vida. En General eliges qué se colorea en cada marco."
L["CMD_OPEN"] = "Abre el panel de opciones."
L["FRAMES_HEADER"] = "Marcos"
L["EDIT_FRAME"] = "Editar marco:"
L["EDIT_FRAME_TOOLTIP"] = "Elige qué marco configurar. Los ajustes de debajo se aplican solo a ese marco."
L["FRAME_PLAYER"] = "Jugador"
L["FRAME_PET"] = "Mascota / esbirro"
L["FRAME_TARGET"] = "Objetivo"
L["FRAME_TARGETTARGET"] = "Objetivo del objetivo"
L["FRAME_FOCUS"] = "Foco"
L["FRAME_FOCUSTARGET"] = "Objetivo del foco"
L["FRAME_PARTY"] = "Grupo"
L["FRAME_RAID"] = "Banda"
L["ENABLED"] = "Colorear este marco"
L["ENABLED_TOOLTIP"] = "Pinta este marco con el color de clase. Desactivado, el marco se ve como el de Blizzard."
L["PARTS_HEADER"] = "Qué lleva el color de clase"
L["PART_BORDER"] = "Borde del marco y aro del retrato"
L["PART_BORDER_TOOLTIP"] = "El borde dorado del marco, con el aro del retrato incluido (son una sola textura)."
L["PART_LEVEL"] = "Círculo del nivel"
L["PART_LEVEL_TOOLTIP"] = "El círculo pequeño con el nivel junto al retrato."
L["PART_NAME"] = "Nombre"
L["PART_NAME_TOOLTIP"] = "El nombre del personaje."
L["PART_HEALTH"] = "Barra de vida"
L["PART_HEALTH_TOOLTIP"] = "La barra de vida. El marco de la mascota usa el color de tu clase."
L["REACTION"] = "PNJ con el color de su reacción"
L["REACTION_TOOLTIP"] = "Los PNJ no tienen clase: con esto activado llevan el color de su reacción (rojo hostil, amarillo neutral, verde amistoso). Desactivado, se ven como los de Blizzard."
L["HEALTH_HEADER"] = "Barra de vida"
L["HEALTH_CUSTOM"] = "Color personalizado"
L["HEALTH_CUSTOM_TOOLTIP"] = "La barra de vida de este marco usa siempre tu color en vez del de clase."
L["COLOR_PICK_TOOLTIP"] = "Elige el color personalizado de la barra de vida."
