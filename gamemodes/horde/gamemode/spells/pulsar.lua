SPELL.PrintName       = "Pulsar"
SPELL.Weapon          = { "horde_astral_relic" }
SPELL.Mind            = { 50 }
SPELL.ChargeTime      = { 5 }
SPELL.ChargeRelease   = nil
SPELL.Cooldown        = 40
SPELL.Upgrades        = 3
SPELL.Slot            = HORDE.Spell_Slot_Reload
SPELL.DamageType      = { HORDE.DMG_LIGHTNING }
SPELL.Icon            = "spells/pulsar.png"
SPELL.Type            = { HORDE.Spell_Type_Projectile }
SPELL.Description     = [[Launches a pulsar that seeks nearby enemies, bouncing between them. Deals damage over time to nearby enemies as it travels or stands still.]]
SPELL.Fire            = function ( ply, wpn, charge_stage )
	local tr = util.TraceHull( {
		start = ply:GetShootPos(),
		endpos = ply:GetShootPos() + ( ply:GetAimVector() * 100000 ),
		filter = ply,
		mins = Vector( -10, -10, -10 ),
		maxs = Vector( 10, 10, 10 ),
		mask = MASK_SHOT_HULL
	} )

	local ent = ents.Create( "projectile_horde_pulsar" )
	ent:SetOwner( ply )

	local level = ply:Horde_GetSpellUpgrade( "pulsar" )
	ent:SetSpellLevel( level )
	ent:SetSpellBaseDamages( { math.floor( 250 + math.pow( level, 1.5 ) * 100 ) } )
	ent:SetPos( ply:EyePos() + ( ply:GetAimVector() * 16 ) )
	ent:SetAngles( ply:EyeAngles() )

	ent.Target = tr.Entity
	ent:Spawn()

	local phys = ent:GetPhysicsObject()
	if ( !IsValid( phys ) ) then ent:Remove() return end
	local velocity = ply:GetAimVector()
	velocity = velocity * 750
	phys:ApplyForceCenter( velocity )
end
SPELL.Price                      = 1500
SPELL.Upgrades                   = 3
SPELL.Upgrade_Description        = "Increases damage and grants additional bounces."
SPELL.Upgrade_Prices             = function ( upgrade_level )
	return 800 + 100 * upgrade_level
end
