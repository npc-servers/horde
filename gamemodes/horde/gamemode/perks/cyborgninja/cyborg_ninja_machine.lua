PERK.PrintName = "Machine"
PERK.Description = "Blade Mode melee damage increased by {1}. Blade Mode drains an additional {2} armor per second."
PERK.Icon = "materials/perks/samurai/demon_strike.png"
PERK.Params = {
    [1] = {value = 2, percent = true},
    [2] = {value = 1},
}

PERK.Hooks = {}

PERK.Hooks.Horde_OnPlayerDamage = function(ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("cyborg_ninja_machine") or not ply.Horde_In_Blade_Mode then return end
    if not HORDE:IsMeleeDamage(dmginfo) then return end

    bonus.increase = bonus.increase + 2
end
