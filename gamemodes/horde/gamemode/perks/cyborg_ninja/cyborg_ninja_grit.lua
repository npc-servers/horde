PERK.PrintName = "Grit"
PERK.Description = "Gain {1} physical damage resistance and +{2} block."
PERK.Icon = "materials/perks/bushido.png"
PERK.Params = {
    [1] = { value = 0.2, percent = true },
    [2] = { value = 3 }
}
PERK.Hooks = {}

PERK.Hooks.Horde_OnPlayerDamageTaken = function( ply, dmginfo, bonus )
    if not ply:Horde_GetPerk( "cyborg_ninja_grit" ) then return end

    bonus.block = bonus.block + 3

    if HORDE:IsPhysicalDamage( dmginfo ) then
        bonus.resistance = bonus.resistance + 0.2
    end
end
