PERK.PrintName = "Inhuman"
PERK.Description = "Gain immunity to Bleeding and poison damage. Increase max health by {1} and max armor by {2}."
PERK.Icon = "materials/perks/heightened_reflex.png"
PERK.Params = {
    [1] = { value = 25 },
    [2] = { value = 50 }
}
PERK.Hooks = {}

PERK.Hooks.Horde_OnSetMaxHealth = function( ply, bonus )
    if not ply:Horde_GetPerk( "cyborg_ninja_inhuman" ) then return end

    bonus.add = bonus.add + 25
end

PERK.Hooks.Horde_OnSetMaxArmor = function( ply, bonus )
    if not ply:Horde_GetPerk( "cyborg_ninja_inhuman" ) then return end

    bonus.add = bonus.add + 50
end

PERK.Hooks.Horde_OnPlayerDamageTaken = function( ply, dmginfo, bonus )
    if not ply:Horde_GetPerk( "cyborg_ninja_inhuman" ) then return end

    if HORDE:IsPoisonDamage( dmginfo ) then
        bonus.resistance = bonus.resistance + 1
    end
end

PERK.Hooks.Horde_OnPlayerDebuffApply = function( ply, debuff, bonus )
    if not ply:Horde_GetPerk( "cyborg_ninja_inhuman" ) then return end

    if debuff == HORDE.Status_Bleeding or debuff == HORDE.Status_Break then
        bonus.apply = 0
    end
end
