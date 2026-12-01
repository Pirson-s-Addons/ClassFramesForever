local ADDON_NAME, ns = ...

-- ==========================================
-- IDIOMA POR DEFECTO (enUS / enGB)
-- ==========================================
-- Este fichero define TODAS las claves. Los demas Locales/<idioma>.lua se
-- cargan despues y sobrescriben las suyas; lo que falte se queda en ingles.

local L = ns.L or {}
ns.L = L

L["OPTIONS_TITLE"] = "Class Frames Forever Options"
L["GENERAL"] = "General"
L["DEFAULTS"] = "Reset to defaults"
L["APPLY_TO"] = "Apply to..."
L["APPLY"] = "Apply"
L["APPLY_TO_TOOLTIP"] = "Copies the settings of the frame you are editing to the frames you tick."
L["VERSION"] = "Version:"
L["AUTHOR"] = "Author:"
L["LINKS"] = "Links"
L["COMMANDS"] = "Commands"
L["SELECT"] = "Select"
L["SELECT_TOOLTIP"] = "Selects the whole link so you can copy it with Ctrl+C. WoW does not let addons write to the clipboard, so the last step is yours."
L["ABOUT_DESC"] = "Paints the unit, party and raid frames with the class color of each character: frame border and portrait ring, level circle, name and health bar. Choose in General what is colored on each frame."
L["CMD_OPEN"] = "Opens the options panel."
L["FRAMES_HEADER"] = "Frames"
L["EDIT_FRAME"] = "Edit frame:"
L["EDIT_FRAME_TOOLTIP"] = "Choose which frame to set up. The settings below apply only to that frame."
L["FRAME_PLAYER"] = "Player"
L["FRAME_PET"] = "Pet / minion"
L["FRAME_TARGET"] = "Target"
L["FRAME_TARGETTARGET"] = "Target of target"
L["FRAME_FOCUS"] = "Focus"
L["FRAME_FOCUSTARGET"] = "Target of focus"
L["FRAME_PARTY"] = "Party"
L["FRAME_RAID"] = "Raid"
L["ENABLED"] = "Color this frame"
L["ENABLED_TOOLTIP"] = "Paint this frame with the class color. When off, the frame looks like Blizzard's."
L["PARTS_HEADER"] = "What gets the class color"
L["PART_BORDER"] = "Frame border and portrait ring"
L["PART_BORDER_TOOLTIP"] = "The golden border of the frame, ring around the portrait included (they are one texture)."
L["PART_LEVEL"] = "Level circle"
L["PART_LEVEL_TOOLTIP"] = "The small circle with the level next to the portrait."
L["PART_NAME"] = "Name"
L["PART_NAME_TOOLTIP"] = "The name of the character."
L["PART_HEALTH"] = "Health bar"
L["PART_HEALTH_TOOLTIP"] = "The health bar. The pet frame takes your class color."
L["REACTION"] = "NPCs with reaction color"
L["REACTION_TOOLTIP"] = "NPCs have no class: with this on they get the color of their reaction (red hostile, yellow neutral, green friendly). When off they keep Blizzard's look."
L["HEALTH_HEADER"] = "Health bar"
L["HEALTH_CUSTOM"] = "Custom color"
L["HEALTH_CUSTOM_TOOLTIP"] = "The health bar of this frame always uses your color instead of the class color."
L["COLOR_PICK_TOOLTIP"] = "Choose the custom color of the health bar."
