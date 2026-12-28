PERK.PrintName = "Aegis"
PERK.Icon = "materials/perks/paladin/smite.png"
PERK.Description = [[
Taking damage when Divine Shield is active heals all players in aura by 10% of their max health]]
PERK.Hooks = {}

if not SERVER then return end

-- Min armor required before divine shielding is active
local divineArmorActive = 25
local healPercent = 0.1

PERK.Hooks.Horde_OnPlayerDamageTakenPost = function( ply, dmginfo )
    if not ply:Horde_GetPerk( "paladin_aegis" ) then return end
    if dmginfo:GetDamage() < 0.5 then return end

    if ply:Armor() < divineArmorActive then return end

    local aura = ply.Horde_PaladinAura
    if not IsValid( aura ) then return end

    local entities = aura.Entities
    if not entities then return end

    for ent, _ in pairs( entities ) do
        if not ent:IsPlayer() then goto cont end

        -- exclude owner
        if ent == ply then goto cont end

        local healInfo = HealInfo:New( { amount = ent:GetMaxHealth() * healPercent, healer = ply } )
        HORDE:OnPlayerHeal( ent, healInfo )

        ::cont::
    end
end