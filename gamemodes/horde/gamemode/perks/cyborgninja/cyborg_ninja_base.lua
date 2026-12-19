PERK.PrintName = "Cyborg Ninja Base"
PERK.Description = [[
COMPLEXITY: HIGH

NANOMACHINES SON

Base suit power regen is 10 per second, increasing by 1 every 5 levels, up to 15 per second
{4} Max suit power, increasing by {5} per every {6} levels

Press F to enter Blade Mode, replacing your flashlight.

Blade Mode uses Suit Power and will drain it starting at {7} power per second
Blade Mode disables passive suit power regen

{8} increased melee damage in Blade Mode.

]]
-- need to rework this so I have passive armor regen and everything here works properly, I want to get this working before I unfuck the perks
-- 
PERK.Icon = "materials/subclasses/cyborg_ninja.png"
-- I had to clean up the base suit power regen with some hardcoding as it wasn't working as I wanted it to
-- thats why the params are not starting at 1
-- Shower 12/19/2026 
PERK.Params = {
    [4] = {level = 4, max = 100, classname = "cyborg_ninja_test"},
    [5] = {value = 5},
    [6] = {value = 1},
    [7] = {value = 1},
    [8] = {percent = true, value = 1}

}
PERK.Hooks = {}




HORDE:RegisterStatus("Blade_Mode", "materials/subclasses/cyborg_ninja.png") 
-- this computes the the armor regen and the armor regen
PERK.Hooks.Horde_PrecomputePerkLevelBonus = function (ply)
    if SERVER then
        local level = ply:Horde_GetLevel("cyborg_ninja_test")
        ply:Horde_SetPerkLevelBonus("cyborg_ninja_base_armor_regen", math.min(math.floor(level / 5), 5))
        ply:Horde_SetPerkLevelBonus("cyborg_ninja_base_armor_max", math.min(level * 4, 100))
        if ply:Horde_GetPerk("cyborg_ninja_base") then
            ply:Horde_SetArmorRegenMax(1)
            ply:Horde_SetArmorRegenAmount(10 + ply:Horde_GetPerkLevelBonus("cyborg_ninja_base_armor_regen"))
        end
    end
end
-- this sets up the armor regen and max armor bonus
PERK.Hooks.Horde_OnSetPerk = function(ply, perk)
    if not SERVER or perk ~= "cyborg_ninja_base" then return end

    ply:Horde_SetArmorRegenMax(1)
    ply:Horde_SetArmorRegenAmount(10 + ply:Horde_GetPerkLevelBonus("cyborg_ninja_base_armor_regen"))
    ply:Horde_SetArmorRegenEnabled(not ply.Horde_In_Blade_Mode)
end

PERK.Hooks.Horde_OnUnsetPerk = function(ply, perk)
    if not SERVER or perk ~= "cyborg_ninja_base" then return end

    ply:Horde_SetArmorRegenEnabled(nil)
    ply:Horde_SetArmorRegenAmount(1)
end

PERK.Hooks.Horde_OnSetMaxArmor = function(ply, bonus)
    if not SERVER or not ply:Horde_GetPerk("cyborg_ninja_base") then return end

    bonus.add = bonus.add + ply:Horde_GetPerkLevelBonus("cyborg_ninja_base_armor_max")
end





-- this function handles the armor decay of blade mode and exiting blade mode
PERK.Hooks.PlayerTick = function (ply, mv)
	if not ply:Horde_GetPerk("cyborg_ninja_base") then return end
	if SERVER then
    if ply.Horde_In_Blade_Mode and CurTime() >= ply.Horde_Armor_Drain_Time then
        local armor_drain = 1
        if ply:Horde_GetPerk("cyborg_ninja_nanodetoxifiers") then
            armor_drain = armor_drain + 1
        end
        if ply:Horde_GetPerk("cyborg_ninja_respirocytes") then
            armor_drain = armor_drain + 1
        end
        if ply:Horde_GetPerk("cyborg_ninja_reinforcement") then
            armor_drain = armor_drain + 1
        end
        if ply:Horde_GetPerk("cyborg_ninja_machine") then
            armor_drain = armor_drain + 1
        end
        ply:SetArmor(math.max(0, ply:Armor() - armor_drain))
        ply.Horde_Armor_Drain_Time = CurTime() + 1
    end
		if ply:Armor()<1 or not ply:Alive() then
        -- Disable Frenzy mode
        net.Start("Horde_SyncStatus")
            net.WriteUInt(HORDE.Status_Blade_Mode, 8)
            net.WriteUInt(0, 8)
        net.Send(ply)
        ply.Horde_In_Blade_Mode = nil 
        if ply:Horde_GetPerk("cyborg_ninja_base") and ply:Alive() then
            ply:Horde_SetArmorRegenEnabled(true)
        end
        ply:ScreenFade(SCREENFADE.PURGE, Color(60, 60, 200, 0), 0.1, 0.1)
	end
	end
end

-- this function turns on blade mode
PERK.Hooks.PlayerSwitchFlashlight = function (ply, switchOn)
    if not ply:Horde_GetPerk("cyborg_ninja_base") then return end
	
    if switchOn and ply:Armor()>= 1 then
        -- Enable Frenzy mode
		sound.Play("weapons/physcannon/superphys_launch4.wav", ply:GetPos()) 
        net.Start("Horde_SyncStatus")
           net.WriteUInt(HORDE.Status_Blade_Mode, 8)
            net.WriteUInt(1, 8)
        net.Send(ply)
        ply.Horde_In_Blade_Mode = true
        ply:Horde_SetArmorRegenEnabled(nil)
        ply.Horde_Armor_Drain_Time = CurTime()
        ply:ScreenFade(SCREENFADE.STAYOUT, Color(60, 60, 200, 50), 0.2, 5)
	else
        -- Disable Frenzy mode
        net.Start("Horde_SyncStatus")
            net.WriteUInt(HORDE.Status_Blade_Mode, 8)
            net.WriteUInt(0, 8)
        net.Send(ply)
        ply.Horde_In_Blade_Mode = nil 
        ply:Horde_SetArmorRegenEnabled(true)
        ply:ScreenFade(SCREENFADE.PURGE, Color(60, 60, 200, 0), 0.1, 0.1)
    end
end

-- bonus melee damage from blade mode
PERK.Hooks.Horde_OnPlayerDamage = function(ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("cyborg_ninja_base") then return end
    if not ply.Horde_In_Blade_Mode or not HORDE:IsMeleeDamage(dmginfo) then return end

    bonus.increase = bonus.increase + 1
end



