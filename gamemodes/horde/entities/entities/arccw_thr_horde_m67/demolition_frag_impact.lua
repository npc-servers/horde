PERK.PrintName = "Impact Grenade"
PERK.Description = "{1} increased Grenade damage on impact.\nGrenades explode on impact.\nLow-yield explosives increase Stun buildup."
PERK.Icon = "materials/perks/frag_impact.png"
PERK.Params = {
    [1] = {value = 0.25, percent = true},
}

PERK.Hooks = {}
PERK.Hooks.Horde_OnPlayerDamageTaken = function (ply, dmginfo, bonus)
    if not ply:Horde_GetPerk("demolition_frag_impact") then return end
    local attacker = dmginfo:GetAttacker()
    local inflictor = dmginfo:GetInflictor()

    if IsValid(attacker) and attacker == ply and IsValid(inflictor)
            and inflictor:GetClass() == "arccw_thr_horde_m67" then
        bonus.resistance = bonus.resistance + 0.60
    end
end

PERK.Hooks.Horde_OnPlayerDamage = function (ply, npc, bonus, hitgroup, dmginfo)
    if not ply:Horde_GetPerk("demolition_frag_impact")  then return end
    local inflictor = dmginfo:GetInflictor()
    if IsValid(inflictor) and inflictor:GetClass() == "npc_grenade_frag" and (not dmginfo:IsExplosionDamage()) then
        bonus.increase = bonus.increase + 0.25
        local e = EffectData()
        e:SetOrigin(inflictor:GetPos())
        util.Effect("Explosion", e)
        util.BlastDamage(inflictor, ply, inflictor:GetPos(), 150, 150)
        npc:Horde_AddDebuffBuildup(HORDE.Status_Stun, 200, ply, npc:GetPos())
        inflictor:Remove()
    end
end
