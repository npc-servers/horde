PERK.PrintName = "Man"
PERK.Description = "Melee attacks build Bleeding based on {1} of damage, deal {2} more damage, and leech {3} health."
PERK.Icon = "materials/perks/graceful_guard.png"
PERK.Params = {
    [1] = {value = 0.1, percent = true},
    [2] = {value = 0.5, percent = true},
    [3] = {value = 5},
}

PERK.Hooks = {}

PERK.Hooks.Horde_OnPlayerDamage = function(ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("cyborg_ninja_man") or not HORDE:IsMeleeDamage(dmginfo) then return end

    bonus.more = bonus.more * 1.5
    npc:Horde_AddDebuffBuildup(HORDE.Status_Bleeding, dmginfo:GetDamage() * 0.1, ply, dmginfo:GetDamagePosition())
end

PERK.Hooks.Horde_OnPlayerDamagePost = function(ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("cyborg_ninja_man") or not HORDE:IsMeleeDamage(dmginfo) then return end

    HORDE:SelfHeal(ply, 5)
end
