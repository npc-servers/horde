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

GADGET.Hooks.PlayerHurt = function(victim, attacker)
    if not IsValid(victim) or victim:Horde_GetGadget() ~= "gadget_static_discharge" or not victim:Alive() then return end
    if victim.DischargeActive or not IsValid(attacker) or not attacker:IsNPC() then return end

    local damage = DamageInfo()
    damage:SetAttacker(victim)
    damage:SetInflictor(victim)
    damage:SetDamageType(DMG_SHOCK)
    damage:SetDamage(500)

    local effect = EffectData()
    effect:SetOrigin(victim:GetPos())
    util.Effect("explosion_shock", effect, true, true)

    victim.DischargeActive = true
    util.BlastDamageInfo(damage, victim:GetPos(), 500)
    victim.DischargeActive = nil
end