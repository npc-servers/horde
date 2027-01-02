GADGET.PrintName = "Shock Nova"
GADGET.Description =
[[Warden Aura rapidly generates a series of shockwaves.
Each shockwave deals 150 Lightning damage.]]
GADGET.Icon = "items/gadgets/shock_nova.png"
GADGET.Duration = 5
GADGET.Cooldown = 10
GADGET.Active = true
GADGET.Params = {}
GADGET.Hooks = {}

local function AdjustZ(pos)
    local newpos = pos + Vector(0, 0, 15)
    return newpos
end

local function DoShockNova(ply, pos, inflictor)
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    util.Effect("explosion_shock", effectdata)

    local radius = ply:Horde_GetWardenAuraRadius()

    for _, ent in ipairs(ents.FindInSphere(pos, radius)) do
        if IsValid(ent) and HORDE:IsEnemy(ent) then
            local dmg = DamageInfo()
            dmg:SetAttacker(ply)
            dmg:SetInflictor(IsValid(inflictor) and inflictor or ply)
            dmg:SetDamageType(DMG_SHOCK)
            dmg:SetDamage(150)
            dmg:SetDamagePosition(ent:GetPos())

            ent:TakeDamageInfo(dmg)
        end
    end
end

local function GetShockNovaTimerName(ply)
    return "Warden_ShocknovaTimer" .. ply:SteamID()
end

GADGET.Hooks.Horde_UseActiveGadget = function(ply)
    if CLIENT then return end
    if ply:Horde_GetGadget() ~= "gadget_shock_nova" then return end

    local timer_shocknova = GetShockNovaTimerName(ply)

    timer.Create(timer_shocknova, 0.25, 20, function()
        if not IsValid(ply) then
            timer.Remove(timer_shocknova)
            return
        end

        local positions = {
            {
                pos = AdjustZ(ply:GetPos()),
                inflictor = ply
            }
        }

        if ply.Horde_GetPerk and ply:Horde_GetPerk("warden_ex_machina") then
            local towers = HORDE.player_drop_entities and HORDE.player_drop_entities[ply:SteamID()]

            if towers then
                for _, ent in pairs(towers) do
                    if IsValid(ent) and ent.Horde_WardenAura then
                        table.insert(positions, {
                            pos = AdjustZ(ent:GetPos()),
                            inflictor = ent
                        })
                    end
                end
            end

            local extra = ply.Horde_Extra_Watchtower

            if extra and IsValid(extra) and extra.Horde_WardenAura then
                table.insert(positions, {
                    pos = AdjustZ(extra:GetPos()),
                    inflictor = extra
                })
            end
        end

        for _, data in ipairs(positions) do
            DoShockNova(ply, data.pos, data.inflictor)
        end
    end)
end

GADGET.Hooks.Horde_OnUnsetGadget = function(ply, gadget)
    if CLIENT then return end
    if gadget ~= "gadget_shock_nova" then return end

    timer.Remove(GetShockNovaTimerName(ply))
end
