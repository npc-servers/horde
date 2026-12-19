PERK.PrintName = "Cyborg Ninja Base"
PERK.Description = [[
COMPLEXITY: HIGH

NANOMACHINES SON

{1} Base suit power regen, increasing by {2} every {3} levels
{4} Max suit power, increasing by {5} per every {6} levels

Press F to enter Blade Mode, replacing your flashlight.

Blade Mode uses Suit Power and will drain it starting at {7} power per second
Blade Mode disables passive suit power regen

{8} increased melee damage in Blade Mode.

]]
-- need to rework this so I have passive armor regen and everything here works properly, I want to get this working before I unfuck the perks
-- 
PERK.Icon = "materials/subclasses/cyborg_ninja.png"
PERK.Params = {
    [1] = {base = 10, level = 1, per_level = 5, max = 15, classname = "CyborgNinja"}, 
    [2] = {value = 1},
    [3] = {value = 5},
    [4] = {level = 5, max = 100, classname = "CyborgNinja"},
    [5] = {value = 5},
    [6] = {value = 1},
    [7] = {value = 1},
    [8] = {percent = true, value = 1}

}
PERK.Hooks = {}




HORDE:RegisterStatus("Blade_Mode", "materials/subclasses/cyborg_ninja.png") 
-- this computes the the armor regen
PERK.Hooks.Horde_PrecomputePerkLevelBonus = function (ply)
    if SERVER then
        ply:Horde_SetPerkLevelBonus("cyborg_ninja_base_armor_regen", math.min(math.floor(ply:Horde_GetLevel("CyborgNinja") / 5),5))
    end
end
-- this computes the max armor bonus
PERK.Hooks.Horde_PrecomputePerkLevelBonus = function (ply)
    if SERVER then
        ply:Horde_SetPerkLevelBonus("cyborg_ninja_base_armor_max", math.min(ply:Horde_GetLevel("CyborgNinja") * 4, 100))
    end
end





-- this function handles the armor decay of blade mode and exiting blade mode
-- depending on perk choices I will need to refactor this code to increase the amount of drain 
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
        ply.Horde_Armor_Drain_Time = CurTime()
        ply:ScreenFade(SCREENFADE.STAYOUT, Color(60, 60, 200, 50), 0.2, 5)
	else
        -- Disable Frenzy mode
        net.Start("Horde_SyncStatus")
            net.WriteUInt(HORDE.Status_Blade_Mode, 8)
            net.WriteUInt(0, 8)
        net.Send(ply)
        ply.Horde_In_Blade_Mode = nil 
        ply:ScreenFade(SCREENFADE.PURGE, Color(60, 60, 200, 0), 0.1, 0.1)
    end
end

PERK.Hooks.Horde_OnPlayerDamage = function(ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("cyborg_ninja_base") then return end
    if not ply.Horde_In_Blade_Mode or not HORDE:IsMeleeDamage(dmginfo) then return end

    bonus.increase = bonus.increase + 1
end



