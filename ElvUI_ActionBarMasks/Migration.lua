local E = unpack(ElvUI)
local ABM = E:GetModule('ElvUI_ActionBarMasks')

local MIGRATION_VERSION = 2 -- Saved layout version, independent of addon releases.

local function DBMigration()
	local legacy = type(E.db.rab) == 'table' and E.db.rab.general
	if type(legacy) == 'table' then
		-- General Settings
		if legacy.enable ~= nil then
			E.db.abm.global.enable = legacy.enable
		end
		if legacy.shape ~= nil then
			E.db.abm.global.general.shape = legacy.shape
		end

		-- Border Settings
		if legacy.borderColor ~= nil then
			E.db.abm.global.border.color = legacy.borderColor
		end
		if legacy.borderStyle ~= nil then
			E.db.abm.global.border.style = legacy.borderStyle
		end

		-- Shadow Settings
		if legacy.shadowEnable ~= nil then
			E.db.abm.global.shadow.enable = legacy.shadowEnable
		end
		if legacy.shadowColor ~= nil then
			E.db.abm.global.shadow.color = legacy.shadowColor
		end

		-- Proc Settings
		if legacy.procEnable ~= nil then
			E.db.abm.global.proc.enable = legacy.procEnable
		end
		if legacy.procStyle ~= nil then
			E.db.abm.global.proc.style = legacy.procStyle
		end
		if legacy.procColor ~= nil then
			E.db.abm.global.proc.color = legacy.procColor
		end
		if legacy.procReverse ~= nil then
			E.db.abm.global.proc.reverse = legacy.procReverse
		end
		if legacy.procSpeed ~= nil then
			E.db.abm.global.proc.speed = legacy.procSpeed
		end
		if legacy.procPulse ~= nil then
			E.db.abm.global.proc.pulse = legacy.procPulse
		end
		if legacy.procSpin ~= nil then
			E.db.abm.global.proc.spin = legacy.procSpin
		end

		-- Remove traces of old db
		E.db.rab = nil
	end
end

local function DBMigration2()
	if type(E.db.abm.general) == 'table' then
		E:CopyTable(E.db.abm.global, E.db.abm.general)
		if E.db.abm.global.shape ~= nil then
			E.db.abm.global.general.shape = E.db.abm.global.shape
			E.db.abm.global.shape = nil
		end
		E.db.abm.general = nil
	end
end

function ABM:DBConversions()
	local db = E.db.abm
	if db.migrationVersion == MIGRATION_VERSION and E.db.rab == nil and db.general == nil then return end

	DBMigration() -- Version 1.08 -> 1.09
	DBMigration2() -- Version 1.11 -> 1.12

	-- Mark completion only after both conversions succeed. Legacy fields still
	-- trigger conversion if older settings are later imported into this profile.
	db.dbConverted = nil
	db.migrationVersion = MIGRATION_VERSION
end
