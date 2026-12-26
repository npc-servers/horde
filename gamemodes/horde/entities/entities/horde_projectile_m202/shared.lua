ENT.Base 				= "horde_explosive_projectile_base"
ENT.PrintName 			= "M202 Rocket"
ENT.Model = "models/weapons/w_missile_launch.mdl"
ENT.LifeTime = 10 -- Time to removal
ENT.EnableGravity = false
ENT.ProjectileDamage = 425 -- Projectile/explosion damage
ENT.ProjectileUnarmedDamageType = DMG_CLUB -- Damage type when hitting something unarmed
ENT.ProjectileExplosionDamageType = DMG_BLAST -- Explosion damage type
ENT.ProjectileDamageRadius = 200 -- Explosion radius
ENT.ArmDistance = 150 -- Safety distance
ENT.Decal = "Scorch"

ENT.Ticks = 0

AddCSLuaFile()

function ENT:CustomInitialize()
	if CLIENT then
		ParticleEffectAttach( "vj_rpg2_fire", PATTACH_ABSORIGIN_FOLLOW, self, 0 )
		ParticleEffectAttach( "Rocket_Smoke", PATTACH_ABSORIGIN_FOLLOW, self, 0 )
		return
	end
	self.StartLight1 = ents.Create( "light_dynamic" )
	self.StartLight1:SetKeyValue( "brightness", "1" )
	self.StartLight1:SetKeyValue( "distance", "200" )
	self.StartLight1:SetLocalPos( self:GetPos() )
	self.StartLight1:SetLocalAngles( self:GetAngles() )
	self.StartLight1:Fire( "Color", "255 150 0" )
	self.StartLight1:SetParent( self )
	self.StartLight1:Spawn()
	self.StartLight1:Activate()
	self.StartLight1:Fire( "TurnOn", "", 0 )
	self:DeleteOnRemove( self.StartLight1 )

	local owner = self:GetOwner()
	self.has_burner = nil
	if owner and owner:Horde_GetGadget() == "gadget_hydrogen_burner" then
	    self.has_burner = true
	end
end

function ENT:CustomOnExplode()
	ParticleEffect( "explosion_2", self:GetPos(), Angle( 0, 0, 0 ), nil )
	local expLight = ents.Create( "light_dynamic" )
	expLight:SetKeyValue( "brightness", "4" )
	expLight:SetKeyValue( "distance", "300" )
	expLight:SetLocalPos( self:GetPos() )
	expLight:SetLocalAngles( self:GetAngles() )
	expLight:Fire( "Color", "255 150 0" )
	expLight:SetParent( self )
	expLight:Spawn()
	expLight:Activate()
	expLight:Fire( "TurnOn", "", 0 )
	self:DeleteOnRemove( expLight )
	self:EmitSound( ")ambient/explosions/explode_" .. math.random( 1, 5 ) .. ".wav", 125, 100, 1, CHAN_AUTO )

	util.ScreenShake( self:GetPos(), 16, 200, 1, 2000 )

	local effectdata = EffectData()
	effectdata:SetOrigin( self:GetPos() )
	local cloud = ents.Create( "arccw_horde_napalm" )

	if not IsValid( cloud ) then return end

	local vel = Vector( math.Rand( -1, 1 ), math.Rand( -1, 1 ), math.Rand( -1, 1 ) ) * 1500

	cloud:SetPos( self:GetPos() - ( self:GetVelocity() * FrameTime() ) )
	cloud:SetAbsVelocity( vel + self:GetVelocity() )
	cloud:SetOwner( self:GetOwner() )
	cloud:Spawn()

	self:Remove()
end
