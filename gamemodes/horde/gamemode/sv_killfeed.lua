util.AddNetworkString( "killfeed_player_killed_npc" )
util.AddNetworkString( "killfeed_player_died" )

-- Send name and team instead of the entity, it can be NULL on clients
local function writePlayer( ply )
    net.WriteString( ply:Nick() )
    net.WriteUInt( ply:Team(), 16 )
end

-- Disable defaults
function GM:SendDeathNotice() end
function GM:OnNPCKilled( ent, attacker, inflictor )
    if not attacker:IsPlayer() then return end

    local class = ent:GetClass()

    net.Start( "killfeed_player_killed_npc" )
        writePlayer( attacker )
        net.WriteString( inflictor:GetClass() )
        net.WriteString( class )
    net.Broadcast()
end

hook.Add( "PlayerDeath", "Horde_PlayerDeath", function( victim, _, attacker )
    if not IsValid( victim ) or not IsValid( attacker ) then return end

    local attackerName = attacker:IsPlayer() and "suicide" or "#" .. attacker:GetClass()
    net.Start( "killfeed_player_died" )
        writePlayer( victim )
        net.WriteString( attackerName )
    net.Broadcast()
end )
