local E = unpack(ElvUI)
local EP = LibStub('LibElvUIPlugin-1.0')
local LCG = E.Libs.CustomGlow
local AB = E.ActionBars
local LAB = E.Libs.LAB

local AddOnName, Engine = ...

local ABM = E:NewModule(AddOnName, 'AceHook-3.0')
_G[AddOnName] = Engine

local GetAddOnMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata

ABM.Title = GetAddOnMetadata(AddOnName, 'Title')

ABM.Configs = {}
_G.ABMDB = {}

local ACTION_SLOTS = _G.NUM_PET_ACTION_SLOTS or 10
local texturePath = 'Interface\\Addons\\ElvUI_ActionBarMasks\\Textures\\'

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

function ABM:ParseVersionString()
	local version = GetAddOnMetadata(AddOnName, 'Version') or ''
	local prevVersion = GetAddOnMetadata(AddOnName, 'X-PreviousVersion') or '0.0.0'
	if version == '' or strfind(version, 'project%-version') then
		return prevVersion, prevVersion..'-git', nil, true
	end

	local release, extra = strmatch(version, '^v?(%d[%d.]*)(.*)')
	if release and not strfind(release, '%.%.') and not strfind(release, '%.$') and (extra == '' or strfind(extra, '^[-+]')) then
		-- Keep the release identifier intact; multipart versions are not Lua numbers.
		return release, release..extra, extra ~= ''
	end

	-- Packager can use a bare commit hash when no release tag is available.
	return prevVersion, version, true
end

ABM.version, ABM.versionString, ABM.versionDev, ABM.versionGit = ABM:ParseVersionString()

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

function ABM:Print(...)
	(E.db and _G[E.db.general.messageRedirect] or _G.DEFAULT_CHAT_FRAME):AddMessage(strjoin('', E.media.hexvaluecolor or '|cff00b3ff', 'ActionBar Masks:|r ', ...)) -- I put DEFAULT_CHAT_FRAME as a fail safe.
end

local function GetOptions()
	for _, func in pairs(ABM.Configs) do
		func()
	end
end

local defaultGlows = { '_PixelGlow', '_ButtonGlow', '_AutoCastGlow', '_ProcGlow' }

function ABM:UpdateProc(button)
	if not button or not button.procFrame then return end

	local db = E.db.abm.global
	local square = db.general.shape == 'square'
	local proc = button.procFrame

	for _, key in ipairs(defaultGlows) do
		local glow = button[key]
		if glow then
			if not square then
				glow:Hide()
			elseif button.procActive then
				glow:Show()
				if key == '_PixelGlow' or key == '_AutoCastGlow' then
					glow:ClearAllPoints()
					glow:Point('TOPLEFT', button, 'TOPLEFT', 5, -5)
					glow:Point('BOTTOMRIGHT', button, 'BOTTOMRIGHT', -5, 5)
				end
			end
		end
	end

	if button:GetParent() == _G.ElvUI_BarPet then
		local name = button:GetName()
		local shine = button.AutoCastShine or (name and _G[name..'Shine'])
		local autoCast = button.AutoCastOverlay or button.AutoCastable
		if shine then shine:SetAlpha(square and 1 or 0) end
		if autoCast then autoCast:SetAlpha(square and 1 or 0) end
	end

	if not square and db.proc.enable and button.procActive then
		proc:Show()
		if db.proc.spin then
			if not proc.spinner:IsPlaying() then proc.spinner:Play(db.proc.reverse) end
		else
			proc.spinner:Stop()
		end
		if db.proc.pulse then
			if not proc.pulse:IsPlaying() then proc.pulse:Play() end
		else
			proc.pulse:Stop()
		end
	else
		proc:Hide()
		proc.spinner:Stop()
		proc.pulse:Stop()
	end
end

function ABM:UpdateButton(button)
	if not button or not button.rabHooked then return end

	local path, border, shape = ABM:GetValidBorder()
	local db = E.db.abm.global
	local name = button:GetName()
	local cooldown = button.cooldown or (name and _G[name..'Cooldown'])

	if button.mask then
		button.mask:SetTexture(texturePath..shape..'\\mask.tga', 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
		button.mask:SetRotation(db.border.rotate)
	end
	if button.border then
		button.border:SetTexture(path)
		button.border:SetVertexColor(db.border.color.r, db.border.color.g, db.border.color.b, 1)
		button.border:SetRotation(db.border.rotate)
	end
	if button.shadow then
		-- button.shadow:SetTexture(texturePath..db.general.shape..'\\shadow.tga')
		button.shadow:SetTexture(texturePath..'square\\shadow.tga')
		button.shadow:SetVertexColor(db.shadow.color.r, db.shadow.color.g, db.shadow.color.b, 1)
		button.shadow:SetShown(db.shadow.enable and shape == 'square' and border ~= 'border100')
		button.shadow:SetRotation(db.border.rotate)
	end
	-- GetDrawSwipe can be secret on Retail. A texture change leaves visibility alone.
	if cooldown then
		cooldown:SetSwipeTexture(texturePath..shape..'\\mask.tga')
	end
	if button.chargeCooldown then
		button.chargeCooldown:SetSwipeTexture(texturePath..shape..'\\mask.tga')
	end
	if button.lossOfControlCooldown then
		button.lossOfControlCooldown:SetSwipeTexture(texturePath..shape..'\\mask.tga')
	end
	if button.AuraCooldown then
		button.AuraCooldown:SetSwipeTexture(texturePath..shape..'\\mask.tga')
	end
	if button.procFrame then
		button.procFrame.procRing:SetTexture(texturePath..shape..'\\procRingWhite')
		button.procFrame.procRing:SetVertexColor(db.proc.color.r, db.proc.color.g, db.proc.color.b, 1)

		if button.procFrame.procMask then
			if db.proc.style == 'solid' then
				button.procFrame.procMask:SetTexture(texturePath..shape..'\\mask', 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
			else
				button.procFrame.procMask:SetTexture(texturePath..'repooctest.tga', 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
			end
			button.procFrame.procRing:AddMaskTexture(button.procFrame.procMask)
		end
		if button.procFrame.spinner then
			button.procFrame.spinner:SetLooping('REPEAT') --maybe an option... idk yet
		end
		if button.procFrame.rotate then
			button.procFrame.rotate:SetDuration(db.proc.speed)
		end
	end
	ABM:UpdateProc(button)

	if button.icon and button:GetParent() == _G.ElvUI_StanceBar then
		local left, right, top, bottom = unpack({-0.05, 1.05, -0.1, 1.1})
		local changeRatio = button.db and not button.db.keepSizeRatio
		if changeRatio then
			local width, height = button:GetSize()
			local ratio = width / height
			if ratio > 1 then
				local trimAmount = (1 - (1 / ratio)) / 2
				top = top + trimAmount
				bottom = bottom - trimAmount
			else
				local trimAmount = (1 - ratio) / 2
				left = left + trimAmount
				right = right - trimAmount
			end
		end

		-- always when masque is off, otherwise only when keepSizeRatio is off
		if not button.useMasque or changeRatio then
			button.icon:SetTexCoord(left, right, top, bottom)
		end
	end
end

function ABM:UpdateOptions()
	for button in pairs(AB.handledbuttons) do
		ABM:UpdateButton(button)
	end
end

function ABM:UpdateProfile()
	ABM:DBConversions()
	if ABM.Initialized then ABM:UpdateOptions() end
end

local function SetupMask(button)
	if not button then return end

	local name = button:GetName()
	local normal = button.NormalTexture or (name and _G[name..'NormalTexture'])

	-- ElvUI can show these again when it reapplies a button template.
	if button.RightEdge then button.RightEdge:Hide() end
	if button.LeftEdge then button.LeftEdge:Hide() end
	if button.TopEdge then button.TopEdge:Hide() end
	if button.TopRightCorner then button.TopRightCorner:Hide() end
	if button.TopLeftCorner then button.TopLeftCorner:Hide() end
	if button.BottomRightCorner then button.BottomRightCorner:Hide() end
	if button.BottomLeftCorner then button.BottomLeftCorner:Hide() end
	if button.BottomEdge then button.BottomEdge:Hide() end
	if button.iborder then button.iborder:Hide() end
	if button.oborder then button.oborder:Hide() end

	if not button.mask then
		button.mask = button:CreateMaskTexture(nil, 'BACKGROUND', nil, 4)
		button.mask:SetAllPoints(button)
	end

	if button.mask and not button.rabHooked then
		if button.SpellHighlightTexture then button.SpellHighlightTexture:AddMaskTexture(button.mask) end
		if button.checked then button.checked:AddMaskTexture(button.mask) end
		if button.hover then button.hover:AddMaskTexture(button.mask) end
		if button.icon then button.icon:AddMaskTexture(button.mask) end
		if button.pushed then button.pushed:AddMaskTexture(button.mask) end
		if button.Center then button.Center:AddMaskTexture(button.mask) end
		if normal then normal:AddMaskTexture(button.mask) end
	end

	--==============--
	--= Add Border =--
	--==============--
	if not button.border then
		button.border = button:CreateTexture(nil, 'OVERLAY', nil, 5)
		button.border:SetAllPoints(button)
	end

	--==============--
	--= Add Shadow =--
	--==============--
	if not button.shadow then
		button.shadow = button:CreateTexture(nil, 'BACKGROUND')
		button.shadow:SetAllPoints(button)
	end

	--==================--
	--= Add Proc Frame =--
	--==================--
	if not button.procFrame then
		button.procFrame = CreateFrame('Frame')
		button.procFrame:SetParent(button)
		button.procFrame:SetAllPoints(button)
		button.procFrame:Hide()
	end

	if not button.ABM_TextParent then
		button.ABM_TextParent = CreateFrame('Frame')
		button.ABM_TextParent:SetParent(button)
		button.ABM_TextParent:SetAllPoints()
	end
	-- ElvUI reparents HotKey during styling, so restore the overlay each time.
	button.ABM_TextParent:SetFrameLevel(button:GetFrameLevel() + 10)
	if button.HotKey then button.HotKey:SetParent(button.ABM_TextParent) end
	if button.Count then button.Count:SetParent(button.ABM_TextParent) end

	--=================--
	--= Add Proc Ring =--
	--=================--
	if not button.procFrame.procRing then
		button.procFrame.procRing = button.procFrame:CreateTexture()
		button.procFrame.procRing:SetParent(button.procFrame)
		button.procFrame.procRing:SetAllPoints(button.procFrame)
		button.procFrame.procRing:SetDrawLayer('BORDER')
	end

	--================--
	--= Add ProcMask =--
	--================--
	if not button.procFrame.procMask then
		button.procFrame.procMask = button.procFrame:CreateMaskTexture()
		button.procFrame.procMask:SetParent(button.procFrame)
		button.procFrame.procMask:SetPoint('CENTER', button.procFrame.procRing)
		button.procFrame.procMask:SetSize(80, 80)
	end

	--==========================--
	--= Add Spinner Anim Group =--
	--==========================--
	if not button.procFrame.spinner then
		button.procFrame.spinner = button.procFrame:CreateAnimationGroup()
	end

	--===================--
	--= Add Rotate Anim =--
	--===================--
	if not button.procFrame.rotate then
		button.procFrame.rotate = button.procFrame.spinner:CreateAnimation('Rotation')
		button.procFrame.rotate:SetOrder(1)
		button.procFrame.rotate:SetTarget(button.procFrame.procMask)
		button.procFrame.rotate:SetStartDelay(0)
		button.procFrame.rotate:SetDegrees(360)
		-- button.procFrame.rotate:SetSmoothing('OUT')
		-- button.procFrame.rotate:SetOrigin('CENTER', 0, 0)
	end

	--========================--
	--= Add Pulse Anim Group =--
	--========================--
	if not button.procFrame.pulse then
		button.procFrame.pulse = button.procFrame:CreateAnimationGroup()
		button.procFrame.pulse:SetLooping('BOUNCE')
	end

	--======================--
	--= Add Scale Out Anim =--
	--======================--
	if not button.procFrame.scaleOut then
		button.procFrame.scaleOut = button.procFrame.pulse:CreateAnimation('Scale')
		button.procFrame.scaleOut:SetOrder(1)
		button.procFrame.scaleOut:SetDuration(0.7)
		button.procFrame.scaleOut:SetStartDelay(0)
		button.procFrame.scaleOut:SetSmoothing('OUT')
		button.procFrame.scaleOut:SetScaleFrom(0.98, 0.98)
		button.procFrame.scaleOut:SetScaleTo(1.05, 1.05)
	end

	button.rabHooked = true
end

-- AceHook passes the original ActionBars receiver before the button.
function ABM:StyleButton(_, button)
	if not button or not AB.handledbuttons[button] then return end

	SetupMask(button)
	ABM:UpdateButton(button)
end

local function ControlProc(button, active)
	if not button or not button.procFrame then return end
	button.procActive = active
	ABM:UpdateProc(button)
end

function ABM:UpdatePet(_, event, unit)
	if (event == 'UNIT_FLAGS' and unit ~= 'pet') or (event == 'UNIT_PET' and unit ~= 'player') then return end

	for i = 1, ACTION_SLOTS do
		local button = _G['PetActionButton'..i]
		if button and button.procFrame then
			local _, _, _, _, _, autoCastEnabled = GetPetActionInfo(i)
			ControlProc(button, autoCastEnabled)
		end
	end
end

function ABM.LAB_OnChargeCreated(_, parent, cooldown)
	if parent.rabHooked then
		local _, _, shape = ABM:GetValidBorder()
		cooldown:SetSwipeTexture(texturePath..shape..'\\mask.tga')
	end
end

function ABM:Initialize()
	EP:RegisterPlugin(AddOnName, GetOptions, nil, ABM.versionString)
	ABM:DBConversions()
	ABM:SecureHook(E, 'UpdateDB', 'UpdateProfile')
	if not AB.Initialized or not E.db.abm.global.enable then return end

	for button in next, AB.handledbuttons do
		ABM:StyleButton(AB, button)
	end

	ABM:SecureHook(AB, 'StyleButton')
	ABM:SecureHook(AB, 'SetupFlyoutButton', 'StyleButton')
	if AB.SkinMultiCastButton then
		ABM:SecureHook(AB, 'SkinMultiCastButton', 'StyleButton')
	end
	if AB.ExtraButtons_BossStyle then
		ABM:SecureHook(AB, 'ExtraButtons_BossStyle', 'StyleButton')
	end

	LAB.RegisterCallback(ABM, 'OnChargeCreated', ABM.LAB_OnChargeCreated)
	ABM:SecureHook(LCG, 'ShowOverlayGlow', function(button) ControlProc(button, true) end)
	ABM:SecureHook(LCG, 'HideOverlayGlow', function(button) ControlProc(button, false) end)

	ABM:SecureHook(AB, 'UpdatePet')
	ABM:UpdatePet(AB) -- Restore autocast indicators that were active before initialization.
	ABM.Initialized = true
end

E.Libs.EP:HookInitialize(ABM, ABM.Initialize)
