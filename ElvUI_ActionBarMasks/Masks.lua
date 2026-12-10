local E = unpack(ElvUI)
local ABM = E:GetModule('ElvUI_ActionBarMasks')

local texturePath = ABM.TexturePath

local DefaultMasks = {
	circle = {
		defaultBorder = 'border98',
		borders = {
			border1 = '|T'..texturePath..'circle\\border1:15:15:0:0:128:128:2:56:2:56|t Stone Thing (Loading Screen)',
			border2 = '|T'..texturePath..'circle\\border2:15:15:0:0:128:128:2:56:2:56|t Suramar Street',
			border3 = '|T'..texturePath..'circle\\border3:15:15:0:0:128:128:2:56:2:56|t Draenor Moon (WoD)',
			border4 = '|T'..texturePath..'circle\\border4:15:15:0:0:128:128:2:56:2:56|t Wood Texture',
			border5 = '|T'..texturePath..'circle\\border5:15:15:0:0:128:128:2:56:2:56|t Ulduar (Loading Screen)',
			border6 = '|T'..texturePath..'circle\\border6:15:15:0:0:128:128:2:56:2:56|t Throne of Thunder (Loading Screen)',
			border7 = '|T'..texturePath..'circle\\border7:15:15:0:0:128:128:2:56:2:56|t Well of Eternity (Loading Screen)',
			border8 = '|T'..texturePath..'circle\\border8:15:15:0:0:128:128:2:56:2:56|t Kyrian Ring',
			border9 = '|T'..texturePath..'circle\\border9:15:15:0:0:128:128:2:56:2:56|t Necrolord Ring',
			border10 = '|T'..texturePath..'circle\\border10:15:15:0:0:128:128:2:56:2:56|t Night Fae Ring',
			border11 = '|T'..texturePath..'circle\\border11:15:15:0:0:128:128:2:56:2:56|t Venthyr Ring',
			border97 = '|T'..texturePath..'circle\\border97:15:15:0:0:128:128:2:56:2:56|t White (Thin)',
			border98 = '|T'..texturePath..'circle\\border98:15:15:0:0:128:128:2:56:2:56|t Black (Thin)',
			border99 = '|T'..texturePath..'circle\\border99:15:15:0:0:128:128:2:56:2:56|t White',
			border100 = '|T'..texturePath..'circle\\border100:15:15:0:0:128:128:2:56:2:56|t Black',
			border101 = '|T'..texturePath..'circle\\border101:15:15:0:0:128:128:2:56:2:56|t Black (Super Thick)'
		},
	},
	diamond = {
		defaultBorder = 'black3px',
		borders = {
			black3px = 'Black (3px)',
			black6px = 'Black (6px)',
			black8px = 'Black (8px)',
			black9px = 'Black (9px)',
			black10px = 'Black (10px)',
			white3px = 'White (3px)',
			white6px = 'White (6px)',
			white8px = 'White (8px)',
			white9px = 'White (9px)',
			white10px = 'White (10px)',
		},
	},
	hexagon = {
		defaultBorder = 'border98',
		borders = {
			border97 = 'White (Thin)',
			border98 = 'Black (Thin)',
			border99 = 'White',
			border100 = 'Black',
			border101 = 'Black (Super Thick)'
		},
	},
	octagon = {
		defaultBorder = 'border98',
		borders = {
			border97 = 'White (Thin)',
			border98 = 'Black (Thin)',
			border99 = 'White',
			border100 = 'Black',
			border101 = 'Black (Super Thick)'
		},
	},
	pentagon = {
		defaultBorder = 'border98',
		borders = {
			border97 = 'White (Thin)',
			border98 = 'Black (Thin)',
			border99 = 'White',
			border100 = 'Black',
			border101 = 'Black (Super Thick)'
		},
	},
	pentagon2 = {
		defaultBorder = 'border98',
		borders = {
			border97 = 'White (Thin)',
			border98 = 'Black (Thin)',
			border99 = 'White',
			border100 = 'Black',
			border101 = 'Black (Super Thick)'
		},
	},
	square = {
		defaultBorder = 'border98',
		borders = {
			border98 = 'Sort of Glossy',
			border99 = 'Inner Glow',
			border100 = 'Outter Glow',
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
