PERK.PrintName = "Reinforcement"
PERK.Description = "While in Blade Mode, gain +{1} block. Melee attacks grant {2} barrier. Blade Mode drains an additional {3} armor per second."
PERK.Icon = "materials/perks/samurai/blade_dance.png"
PERK.Params = {
    [1] = {value = 5},
    [2] = {value = 10},
    [3] = {value = 1},
}

PERK.Hooks = {}

PERK.Hooks.Horde_OnPlayerDamageTaken = function(ply, dmginfo, bonus)
    if not ply:Horde_GetPerk("cyborg_ninja_reinforcement") or not ply.Horde_In_Blade_Mode then return end

    bonus.block = bonus.block + 5
end

PERK.Hooks.Horde_OnPlayerDamagePost = function(ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("cyborg_ninja_reinforcement") or not ply.Horde_In_Blade_Mode then return end
    if not HORDE:IsMeleeDamage(dmginfo) then return end

    ply:Horde_AddBarrierStack(10)
end
