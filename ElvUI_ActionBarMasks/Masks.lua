local E, L = unpack(ElvUI)
local ABM = E:GetModule('ElvUI_ActionBarMasks')

local texturePath = ABM.TexturePath

local DefaultMasks = {
	circle = {
		defaultBorder = 'border98',
		borders = {
			border1 = '|T'..texturePath..'circle\\border1:15:15:0:0:128:128:2:56:2:56|t '..L["Stone (Loading Screen)"],
			border2 = '|T'..texturePath..'circle\\border2:15:15:0:0:128:128:2:56:2:56|t '..L["Suramar Street"],
			border3 = '|T'..texturePath..'circle\\border3:15:15:0:0:128:128:2:56:2:56|t '..L["Draenor Moon (WoD)"],
			border4 = '|T'..texturePath..'circle\\border4:15:15:0:0:128:128:2:56:2:56|t '..L["Wood Texture"],
			border5 = '|T'..texturePath..'circle\\border5:15:15:0:0:128:128:2:56:2:56|t '..L["Ulduar (Loading Screen)"],
			border6 = '|T'..texturePath..'circle\\border6:15:15:0:0:128:128:2:56:2:56|t '..L["Throne of Thunder (Loading Screen)"],
			border7 = '|T'..texturePath..'circle\\border7:15:15:0:0:128:128:2:56:2:56|t '..L["Well of Eternity (Loading Screen)"],
			border8 = '|T'..texturePath..'circle\\border8:15:15:0:0:128:128:2:56:2:56|t '..L["Kyrian Ring"],
			border9 = '|T'..texturePath..'circle\\border9:15:15:0:0:128:128:2:56:2:56|t '..L["Necrolord Ring"],
			border10 = '|T'..texturePath..'circle\\border10:15:15:0:0:128:128:2:56:2:56|t '..L["Night Fae Ring"],
			border11 = '|T'..texturePath..'circle\\border11:15:15:0:0:128:128:2:56:2:56|t '..L["Venthyr Ring"],
			border97 = '|T'..texturePath..'circle\\border97:15:15:0:0:128:128:2:56:2:56|t '..L["White (Thin)"],
			border98 = '|T'..texturePath..'circle\\border98:15:15:0:0:128:128:2:56:2:56|t '..L["Black (Thin)"],
			border99 = '|T'..texturePath..'circle\\border99:15:15:0:0:128:128:2:56:2:56|t '..L["White"],
			border100 = '|T'..texturePath..'circle\\border100:15:15:0:0:128:128:2:56:2:56|t '..L["Black"],
			border101 = '|T'..texturePath..'circle\\border101:15:15:0:0:128:128:2:56:2:56|t '..L["Black (Extra Thick)"]
		},
	},
	diamond = {
		defaultBorder = 'black3px',
		borders = {
			black3px = L["Black (3px)"],
			black6px = L["Black (6px)"],
			black8px = L["Black (8px)"],
			black9px = L["Black (9px)"],
			black10px = L["Black (10px)"],
			white3px = L["White (3px)"],
			white6px = L["White (6px)"],
			white8px = L["White (8px)"],
			white9px = L["White (9px)"],
			white10px = L["White (10px)"],
		},
	},
	hexagon = {
		defaultBorder = 'border98',
		borders = {
			border97 = L["White (Thin)"],
			border98 = L["Black (Thin)"],
			border99 = L["White"],
			border100 = L["Black"],
			border101 = L["Black (Extra Thick)"]
		},
	},
	octagon = {
		defaultBorder = 'border98',
		borders = {
			border97 = L["White (Thin)"],
			border98 = L["Black (Thin)"],
			border99 = L["White"],
			border100 = L["Black"],
			border101 = L["Black (Extra Thick)"]
		},
	},
	pentagon = {
		defaultBorder = 'border98',
		borders = {
			border97 = L["White (Thin)"],
			border98 = L["Black (Thin)"],
			border99 = L["White"],
			border100 = L["Black"],
			border101 = L["Black (Extra Thick)"]
		},
	},
	pentagon2 = {
		defaultBorder = 'border98',
		borders = {
			border97 = L["White (Thin)"],
			border98 = L["Black (Thin)"],
			border99 = L["White"],
			border100 = L["Black"],
			border101 = L["Black (Extra Thick)"]
		},
	},
	square = {
		defaultBorder = 'border98',
		borders = {
			border98 = L["Glossy"],
			border99 = L["Inner Glow"],
			border100 = L["Outer Glow"],
		},
	}
}

function ABM:GetMasksTable()
	return DefaultMasks
end

function ABM:GetValidBorder()
	local db = E.db.abm.global
	local maskDB = ABM:GetMasksTable()
	local shape = maskDB[db.general.shape] and db.general.shape or 'circle'

	local border = db.border.style
	if not maskDB[shape].borders[border] then
		border = maskDB[shape].defaultBorder
	end

	-- Keep the options and rendered textures on the same valid selection.
	db.general.shape = shape
	db.border.style = border

	local path = texturePath..shape..'\\'..border

	return path, border, shape
end
