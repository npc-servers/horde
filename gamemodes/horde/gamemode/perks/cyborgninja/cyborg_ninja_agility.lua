PERK.PrintName = "Agility"
PERK.Description = "Gain {1} movement speed. Melee attacks outside Blade Mode restore {2} armor."
PERK.Icon = "materials/perks/breathing_technique.png"
PERK.Params = {
    [1] = {value = 0.25, percent = true},
    [2] = {value = 10},
}

PERK.Hooks = {}

PERK.Hooks.Horde_PlayerMoveBonus = function(ply, bonus_walk, bonus_run)
    if not ply:Horde_GetPerk("cyborg_ninja_agility") then return end

    bonus_walk.increase = bonus_walk.increase + 0.25
    bonus_run.increase = bonus_run.increase + 0.25
end

PERK.Hooks.Horde_OnPlayerDamagePost = function(ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("cyborg_ninja_agility") or ply.Horde_In_Blade_Mode then return end
    if not HORDE:IsMeleeDamage(dmginfo) then return end

    ply:SetArmor(math.min(ply:GetMaxArmor(), ply:Armor() + 10))
end
