PERK.PrintName = "Sacred Blade"
PERK.Icon = "materials/perks/paladin/shield_bash.png"
PERK.Description = "Melee hits heal 3% and 3 Armor to all players in aura"
PERK.Hooks = {}

if not SERVER then return end

local healPercent = 0.03
local armorToGive = 3

PERK.Hooks.Horde_OnPlayerDamage = function( ply, _, _, _, dmginfo )
    if not ply:Horde_GetPerk( "paladin_sacred_blade" ) then return end
    if not HORDE:IsMeleeDamage( dmginfo ) then return end

    local aura = ply.Horde_PaladinAura
    if not IsValid( aura ) then return end

    local entities = aura.Entities
    if not entities then return end

    for ent, _ in pairs( entities ) do
        if not ent:IsPlayer() then goto cont end

        ent:Horde_GiveArmor( armorToGive, ply )

        if ent == ply then
            HORDE:SelfHeal( ply, ply:GetMaxHealth() * healPercent )

            goto cont
        end

        local healInfo = HealInfo:New( { amount = ent:GetMaxHealth() * healPercent, healer = ply } )
        HORDE:OnPlayerHeal( ent, healInfo )

        ::cont::
    end
end