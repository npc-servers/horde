PERK.PrintName = "Respirocytes"
PERK.Description = "While in Blade Mode, gain {1} movement speed. Blade Mode drains an additional {2} armor per second. Kills in Blade Mode restore {3} armor."
PERK.Icon = "materials/perks/artificer/purge.png"
PERK.Params = {
    [1] = {value = 0.5, percent = true},
    [2] = {value = 1},
    [3] = {value = 15},
}

PERK.Hooks = {}

PERK.Hooks.Horde_PlayerMoveBonus = function(ply, bonus_walk, bonus_run)
    if not ply:Horde_GetPerk("cyborg_ninja_respirocytes") or not ply.Horde_In_Blade_Mode then return end

    bonus_walk.increase = bonus_walk.increase + 0.5
    bonus_run.increase = bonus_run.increase + 0.5
end

PERK.Hooks.Horde_OnEnemyKilled = function(victim, killer)
    if not IsValid(killer) or not killer:IsPlayer() then return end
    if not killer:Horde_GetPerk("cyborg_ninja_respirocytes") or not killer.Horde_In_Blade_Mode then return end

    killer:SetArmor(math.min(killer:GetMaxArmor(), killer:Armor() + 15))
end
