GADGET.PrintName = "Static Discharge"
GADGET.Description = "Taking damage from an enemy releases a pulse that deals {1} Electric damage."
GADGET.Icon = "items/gadgets/static_discharge.png"
GADGET.Duration = 0
GADGET.Cooldown = 0
GADGET.Active = false
GADGET.Params = {
    [1] = { value = 500 },
}
GADGET.Hooks = {}

GADGET.Hooks.Horde_OnPlayerDamageTaken = function (ply, dmg, bonus)
    if not IsValid(ply) or ply:Horde_GetGadget() ~= "gadget_static_discharge" or not ply:Alive() then return end
    if ply.DischargeActive or not dmg or dmg:GetDamage() <= 0 then return end

    local attacker = dmg:GetAttacker()
    if not IsValid(attacker) or not attacker:IsNPC() then return end

    local damage = DamageInfo()
    damage:SetAttacker(ply)
    damage:SetInflictor(ply)
    damage:SetDamageType(DMG_SHOCK)
    damage:SetDamage(GADGET.Params[1].value)

    local effect = EffectData()
    effect:SetOrigin(ply:GetPos())
    util.Effect("explosion_shock", effect, true, true)

    ply.DischargeActive = true
    util.BlastDamageInfo(damage, ply:GetPos(), GADGET.Params[1].value)
    ply.DischargeActive = nil
end