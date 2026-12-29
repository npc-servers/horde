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
PERK.Icon = "materials/subclasses/cyborg_ninja.png"
-- I had to clean up the base suit power regen with some hardcoding as it wasn't working as I wanted it to
-- thats why the params are not starting at 1
-- Shower 12/19/2026
PERK.Params = {
    [4] = { level = 4, max = 100, classname = "Cyborg Ninja" },
    [5] = { value = 5 },
    [6] = { value = 1 },
    [7] = { value = 1 },
    [8] = { percent = true, value = 1 }
}
PERK.Hooks = {}

-- This function turns on Blade Mode
PERK.Hooks.PlayerSwitchFlashlight = function( ply, switchOn )
    if not ply:Horde_GetPerk( "cyborg_ninja_base" ) then return end

    if switchOn and ply:Armor() >= 1 then
        -- Enable Blade Mode
        sound.Play( "weapons/physcannon/superphys_launch4.wav", ply:GetPos() )
        net.Start( "Horde_SyncStatus" )
            net.WriteUInt( HORDE.Status_Blade_Mode, 8 )
            net.WriteUInt( 1, 8 )
        net.Send( ply )

        ply.Horde_In_Blade_Mode = true
        ply:Horde_SetArmorRegenEnabled( nil )
        ply.Horde_Armor_Drain_Time = CurTime()
        ply:ScreenFade( SCREENFADE.STAYOUT, Color( 60, 60, 200, 50 ), 0.2, 5 )
    else
        -- Disable Blade Mode
        net.Start( "Horde_SyncStatus" )
            net.WriteUInt( HORDE.Status_Blade_Mode, 8 )
            net.WriteUInt( 0, 8 )
        net.Send( ply )

        ply.Horde_In_Blade_Mode = nil
        ply:Horde_SetArmorRegenEnabled( true )
        ply:ScreenFade( SCREENFADE.PURGE, Color( 60, 60, 200, 0 ), 0.1, 0.1 )
    end
end

-- Bonus melee damage from Blade Mode
PERK.Hooks.Horde_OnPlayerDamage = function( ply, _, bonus, _, dmginfo )
    if not ply:Horde_GetPerk( "cyborg_ninja_base" ) then return end
    if not ply.Horde_In_Blade_Mode or not HORDE:IsMeleeDamage( dmginfo ) then return end

    bonus.increase = bonus.increase + 1
end

if CLIENT then return end

-- This computes the armor regen and the armor max bonus
PERK.Hooks.Horde_PrecomputePerkLevelBonus = function( ply )
    if not ply:Horde_GetPerk( "cyborg_ninja_base" ) then return end

    local level = ply:Horde_GetLevel( "Cyborg Ninja" )
    ply:Horde_SetPerkLevelBonus( "cyborg_ninja_base_armor_regen", math.min( math.floor( level / 5 ), 5 ) )
    ply:Horde_SetPerkLevelBonus( "cyborg_ninja_base_armor_max", math.min( level * 4, 100 ) )

    timer.Simple( 0, function()
        if not IsValid( ply ) then return end
        ply:Horde_SetArmorRegenMax( 1 )
    end )

    ply:Horde_SetArmorRegenAmount( 10 + ply:Horde_GetPerkLevelBonus( "cyborg_ninja_base_armor_regen" ) )
    ply:Horde_SetArmorRegenEnabled( not ply.Horde_In_Blade_Mode )
    ply:Horde_SetMaxArmor()
end

-- This sets up the armor regen and max armor bonus
PERK.Hooks.Horde_OnSetPerk = function( ply, perk )
    if perk ~= "cyborg_ninja_base" then return end

    timer.Simple( 0, function()
        ply:Horde_SetArmorRegenMax( 1 )
    end )

    ply:Horde_SetArmorRegenAmount( 10 + ply:Horde_GetPerkLevelBonus( "cyborg_ninja_base_armor_regen" ) )
    ply:Horde_SetArmorRegenEnabled( not ply.Horde_In_Blade_Mode )
end

PERK.Hooks.Horde_OnUnsetPerk = function( ply, perk )
    if perk ~= "cyborg_ninja_base" then return end

    ply:Horde_SetArmorRegenEnabled( nil )
    ply:Horde_SetArmorRegenAmount( 1 )
end

PERK.Hooks.Horde_OnSetMaxArmor = function( ply, bonus )
    if not ply:Horde_GetPerk( "cyborg_ninja_base" ) then return end

    bonus.add = bonus.add + ply:Horde_GetPerkLevelBonus( "cyborg_ninja_base_armor_max" )
end

-- This function handles the armor decay of Blade Mode and exiting Blade Mode
PERK.Hooks.PlayerTick = function( ply, _ )
    if not ply:Horde_GetPerk( "cyborg_ninja_base" ) then return end

    if ply.Horde_In_Blade_Mode and CurTime() >= ply.Horde_Armor_Drain_Time then
        local armorDrain = 1

        if ply:Horde_GetPerk( "cyborg_ninja_nanodetoxifiers" ) then
            armorDrain = armorDrain + 1
        end

        if ply:Horde_GetPerk( "cyborg_ninja_respirocytes" ) then
            armorDrain = armorDrain + 1
        end

        if ply:Horde_GetPerk( "cyborg_ninja_reinforcement" ) then
            armorDrain = armorDrain + 1
        end

        if ply:Horde_GetPerk( "cyborg_ninja_machine" ) then
            armorDrain = armorDrain + 1
        end

        ply:SetArmor( math.max( 0, ply:Armor() - armorDrain ) )
        ply.Horde_Armor_Drain_Time = CurTime() + 1
    end

    if ply:Armor() < 1 or not ply:Alive() then
        -- Disable Blade Mode
        net.Start( "Horde_SyncStatus" )
            net.WriteUInt( HORDE.Status_Blade_Mode, 8 )
            net.WriteUInt( 0, 8 )
        net.Send( ply )

        ply.Horde_In_Blade_Mode = nil

        if ply:Horde_GetPerk( "cyborg_ninja_base" ) and ply:Alive() then
            ply:Horde_SetArmorRegenEnabled( true )
        end

        ply:ScreenFade( SCREENFADE.PURGE, Color( 60, 60, 200, 0 ), 0.1, 0.1 )
    end
end