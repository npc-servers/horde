PERK.PrintName = "Nanodetoxifiers"
PERK.Description = "While in Blade Mode, gain immunity to all status effects. \nBlade Mode drains an additional {1} armor per second."
PERK.Icon = "materials/perks/unwavering_guard.png"
PERK.Params = {
    [1] = {value = 1},
}

PERK.Hooks = {}

PERK.Hooks.Horde_OnPlayerDebuffApply = function (ply, debuff, bonus)
    if not ply:Horde_GetPerk("cyborg_ninja_nanodetoxifiers") or not ply.Horde_In_Blade_Mode then return end

    bonus.apply = 0
end