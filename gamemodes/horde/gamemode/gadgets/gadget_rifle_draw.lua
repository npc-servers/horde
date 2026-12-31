GADGET.PrintName = "Rifle Draw"
GADGET.Description = [[Unlocks a special attack (T).
Strike a nearby enemy for 2500 Melee dammage damage.]]
GADGET.Icon = "items/gadgets/rifle_draw.png"
GADGET.Duration = 0
GADGET.Cooldown = 15
GADGET.Active = true
GADGET.Params = {}
GADGET.Hooks = {}

GADGET.Hooks.Horde_UseActiveGadget = function(ply)
    if ply:Horde_GetGadget() ~= "gadget_rifle_draw" then return end

    local range = 196
    local trace = HORDE:traceSolidIgnoreAllies(ply, range)
    local ent = trace.Entity
    local distance = trace.StartPos:Distance(trace.HitPos)

    if not IsValid(ent) or not ent:IsNPC() or distance > range then
        ply:EmitSound("items/suitchargeno1.wav")
        ply:Horde_SetGadgetCooldown(1)
        return
    end

    ply:Horde_SetGadgetCooldown(15)
    sound.Play("horde/weapons/katana/melee_katana_02.ogg", ply:GetPos())

    local effect = EffectData()
    effect:SetOrigin(trace.HitPos)
    effect:SetScale(0.5)
    util.Effect("Explosion", effect)

    local damage = DamageInfo()
    damage:SetDamage(2500)
    damage:SetAttacker(ply)
    damage:SetInflictor(ply)
    damage:SetDamagePosition(ent:GetPos())
    damage:SetDamageType(DMG_SLASH)
    ent:TakeDamageInfo(damage)
end