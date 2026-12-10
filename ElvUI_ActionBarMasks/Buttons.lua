local E = unpack(ElvUI)
local ABM = E:GetModule('ElvUI_ActionBarMasks')
local AB = E.ActionBars

local texturePath = ABM.TexturePath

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
		button.border:SetVertexColor(db.border.color.r, db.border.color.g, db.border.color.b, db.border.color.a or 1)
		button.border:SetRotation(db.border.rotate)
	end
	if button.shadow then
		-- button.shadow:SetTexture(texturePath..db.general.shape..'\\shadow.tga')
		button.shadow:SetTexture(texturePath..'square\\shadow.tga')
		button.shadow:SetVertexColor(db.shadow.color.r, db.shadow.color.g, db.shadow.color.b, db.shadow.color.a or 1)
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
		button.procFrame.procRing:SetVertexColor(db.proc.color.r, db.proc.color.g, db.proc.color.b, db.proc.color.a or 1)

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
