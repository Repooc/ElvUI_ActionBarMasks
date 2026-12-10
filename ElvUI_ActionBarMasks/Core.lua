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

local ACTION_SLOTS = _G.NUM_PET_ACTION_SLOTS or 10
ABM.TexturePath = 'Interface\\Addons\\ElvUI_ActionBarMasks\\Textures\\'
local texturePath = ABM.TexturePath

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

function ABM:Print(...)
	(E.db and _G[E.db.general.messageRedirect] or _G.DEFAULT_CHAT_FRAME):AddMessage(strjoin('', E.media.hexvaluecolor or '|cff00b3ff', 'ActionBar Masks:|r ', ...)) -- I put DEFAULT_CHAT_FRAME as a fail safe.
end

local function GetOptions()
	for _, func in pairs(ABM.Configs) do
		func()
	end
end

function ABM:UpdateProfile()
	ABM:DBConversions()
	if AB.Initialized and (not not E.db.abm.global.enable) ~= (not not ABM.Initialized) then
		E:StaticPopup_Show('CONFIG_RL')
	end
	if ABM.Initialized then ABM:UpdateOptions() end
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
	if parent.ABM_Styled then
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
