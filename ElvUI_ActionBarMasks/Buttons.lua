local E = unpack(ElvUI)
local ABM = E:GetModule('ElvUI_ActionBarMasks')
local AB = E.ActionBars

local texturePath = ABM.TexturePath

local defaultGlows = { '_PixelGlow', '_ButtonGlow', '_AutoCastGlow', '_ProcGlow' }
local shadowTexture = texturePath..'square\\shadow.tga'
local pixelProcTexture = texturePath..'repooctest.tga'

local function GetAppearance()
	local path, border, shape = ABM:GetValidBorder()
	local db = E.db.abm.global
	return {
		db = db,
		shape = shape,
		border = border,
		borderTexture = path,
		maskTexture = texturePath..shape..'\\mask.tga',
		procRingTexture = texturePath..shape..'\\procRingWhite',
		procMaskTexture = db.proc.style == 'solid' and texturePath..shape..'\\mask' or pixelProcTexture,
	}
end

local function UpdateCastMask(frame, button, appearance, ...)
	local shaped = appearance.shape ~= 'square'
	local mask = frame.ABM_CastMask
	if shaped then
		if not mask then
			mask = frame:CreateMaskTexture(nil, 'ARTWORK')
			mask:SetAllPoints(button)
			frame.ABM_CastMask = mask
		end
		mask:SetTexture(appearance.maskTexture, 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
		mask:SetRotation(appearance.db.border.rotate)
	end

	-- Keep the native animation masks; add only a static clip for our button shape.
	for i = 1, select('#', ...) do
		local texture = select(i, ...)
		if texture then
			if shaped and not texture.ABM_CastMask then
				texture:AddMaskTexture(mask)
				texture.ABM_CastMask = mask
			elseif not shaped and texture.ABM_CastMask then
				texture:RemoveMaskTexture(texture.ABM_CastMask)
				texture.ABM_CastMask = nil
			end
		end
	end
end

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

function ABM:UpdateButton(button, appearance)
	if not button or not button.ABM_Styled then return end

	appearance = appearance or GetAppearance()
	local db, shape = appearance.db, appearance.shape
	local name = button:GetName()
	local cooldown = button.cooldown or (name and _G[name..'Cooldown'])

	if button.mask then
		button.mask:SetTexture(appearance.maskTexture, 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
		button.mask:SetRotation(db.border.rotate)
	end
	if button.border then
		button.border:SetTexture(appearance.borderTexture)
		button.border:SetVertexColor(db.border.color.r, db.border.color.g, db.border.color.b, db.border.color.a or 1)
		button.border:SetRotation(db.border.rotate)
	end
	if button.shadow then
		button.shadow:SetTexture(shadowTexture)
		button.shadow:SetVertexColor(db.shadow.color.r, db.shadow.color.g, db.shadow.color.b, db.shadow.color.a or 1)
		button.shadow:SetShown(db.shadow.enable and shape == 'square' and appearance.border ~= 'border100')
		button.shadow:SetRotation(db.border.rotate)
	end
	-- GetDrawSwipe can be secret on Retail. A texture change leaves visibility alone.
	if cooldown then
		cooldown:SetSwipeTexture(appearance.maskTexture)
	end
	if button.chargeCooldown then
		button.chargeCooldown:SetSwipeTexture(appearance.maskTexture)
	end
	if button.lossOfControlCooldown then
		button.lossOfControlCooldown:SetSwipeTexture(appearance.maskTexture)
	end
	if button.AuraCooldown then
		button.AuraCooldown:SetSwipeTexture(appearance.maskTexture)
	end
	if button.procFrame then
		button.procFrame.procRing:SetTexture(appearance.procRingTexture)
		button.procFrame.procRing:SetVertexColor(db.proc.color.r, db.proc.color.g, db.proc.color.b, db.proc.color.a or 1)

		if button.procFrame.procMask then
			button.procFrame.procMask:SetTexture(appearance.procMaskTexture, 'CLAMPTOBLACKADDITIVE', 'CLAMPTOBLACKADDITIVE')
		end
		if button.procFrame.spinner then
			button.procFrame.spinner:SetLooping('REPEAT')
		end
		if button.procFrame.rotate then
			button.procFrame.rotate:SetDuration(db.proc.speed)
		end
	end
	local cast = button.SpellCastAnimFrame
	if cast then
		local fill, burst = cast.Fill, cast.EndBurst
		if fill then UpdateCastMask(fill, button, appearance, fill.CastFill, fill.InnerGlowTexture) end
		if burst then UpdateCastMask(burst, button, appearance, burst.GlowRing) end
	end
	ABM:UpdateProc(button)

	if button.icon and button:GetParent() == _G.ElvUI_StanceBar then
		local left, right, top, bottom = -0.05, 1.05, -0.1, 1.1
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
	local appearance = GetAppearance()
	for button in pairs(AB.handledbuttons) do
		ABM:UpdateButton(button, appearance)
	end
end

local function SetupMask(button)
	if not button then return end

	local name = button:GetName()
	local normal = button.NormalTexture or (name and _G[name..'NormalTexture'])
	if not button.ABM_Styled and button.procActive == nil then
		-- ElvUI may have started an overlay before our glow hooks were installed.
		button.procActive = false
		for _, key in ipairs(defaultGlows) do
			local glow = button[key]
			if glow and glow:IsShown() and not (glow.animOut and glow.animOut:IsPlaying()) then
				button.procActive = true
				break
			end
		end
	end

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

	if button.mask and not button.ABM_Styled then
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
		button.procFrame.procRing:AddMaskTexture(button.procFrame.procMask)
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

	button.ABM_Styled = true
end

-- AceHook passes the original ActionBars receiver before the button.
function ABM:StyleButton(_, button)
	if not button or not AB.handledbuttons[button] then return end

	SetupMask(button)
	ABM:UpdateButton(button)
end
