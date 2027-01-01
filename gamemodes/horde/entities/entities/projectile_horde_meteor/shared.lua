ENT.Type 				= "anim"
ENT.Base 				= "projectile_horde_spell_base"
ENT.PrintName 			= "HE Round"
ENT.Author 				= ""
ENT.Information 		= ""

ENT.Spawnable 			= false


AddCSLuaFile()

ENT.Model = "models/items/ar2_grenade.mdl"
ENT.Models = { "models/props_wasteland/rockgranite03b.mdl" }
ENT.Ticks = 0
ENT.FuseTime = 5
ENT.CollisionGroup = COLLISION_GROUP_PLAYER_MOVEMENT
ENT.CollisionGroupType = COLLISION_GROUP_PLAYER_MOVEMENT
ENT.Removing = nil

if SERVER then

function ENT:CustomOnInitialize()
    self:SetModel( self.Models[math.random( #self.Models )] )
    self:SetMoveType( MOVETYPE_VPHYSICS )
    self:SetSolid( SOLID_VPHYSICS )
    self:PhysicsInit( SOLID_VPHYSICS )
    self:SetCollisionGroup( COLLISION_GROUP_PLAYER_MOVEMENT )
    self:DrawShadow( false )
    local a = Angle( 0, 0, 0 )
    a:Random()
    self:SetAngles( a )

    local phys = self:GetPhysicsObject()
    if phys:IsValid() then
        phys:Wake()
        phys:SetBuoyancyRatio( 0 )
        phys:EnableDrag( false )
        phys:SetMass( 1 )
        phys:EnableGravity( false )
    end

    timer.Simple( 0, function()
        if not IsValid( self ) then return end
        if self:GetCharged() >= 2 then
            self:Ignite( 999 )
            if self:GetCharged() == 2 then
                HORDE:SimpleParticleSystem( "vj_rpg1_fulltrail", self:GetPos(), Angle( 0, 0, 0 ), self )
            else
                HORDE:SimpleParticleSystem( "vj_rpg2_fulltrail", self:GetPos(), Angle( 0, 0, 0 ), self )
            end
        end
    end )

    self.SpawnTime = CurTime()
end

function ENT:Think()
    if SERVER and CurTime() - self.SpawnTime >= self.FuseTime then
        self:Detonate()
    end
end

else

function ENT:Think()
    if self.Ticks % 5 == 0 then
        local emitter = ParticleEmitter(self:GetPos())

        if not self:IsValid() or self:WaterLevel() > 2 then return end
        if not IsValid( emitter ) then return end

        local smoke = emitter:Add( "particle/particle_smokegrenade", self:GetPos() )
        smoke:SetVelocity( VectorRand() * 25 )
        smoke:SetGravity( Vector( math.Rand( -5, 5 ), math.Rand( -5, 5 ), math.Rand( -20, -25 ) ) )
        smoke:SetDieTime( math.Rand( 1.5, 2.0 ) )
        smoke:SetStartAlpha( 255 )
        smoke:SetEndAlpha( 0 )
        smoke:SetStartSize( 0 )
        smoke:SetEndSize( 100 )
        smoke:SetRoll( math.Rand( -180, 180 ) )
        smoke:SetRollDelta( math.Rand( -0.2, 0.2 ) )
        smoke:SetColor( 20, 20, 20 )
        smoke:SetAirResistance( 5 )
        smoke:SetPos( self:GetPos() )
        smoke:SetLighting( false )
        emitter:Finish()
    end

    self.Ticks = self.Ticks + 1
end

end

function ENT:Detonate()
    if not self:IsValid() or self.Removing then return end
    self:EmitSound( "horde/spells/meteor_explode.ogg", 75, 100, 1, CHAN_AUTO )
    for i = 1, math.random( 5, 10 ) do
        local debris = ents.Create( "base_gmodentity" )
        local mat = "debris/debris" .. tostring( math.random( 1, 4 ) )

        debris:SetPos( self:GetPos() )
        debris:SetAngles( VectorRand():Angle() )
        debris:SetModel( "models/props_junk/rock001a.mdl" )
        debris:PhysicsInit( SOLID_VPHYSICS )
        debris:SetCollisionGroup( COLLISION_GROUP_WORLD )

        if self:GetCharged() == 3 then
            debris:Ignite( 999 )
        end
        debris:Spawn()

        local physobj = debris:GetPhysicsObject()
        local force = 1000

        physobj:AddVelocity( Vector( math.random( -force, force ), math.random( -force, force ), math.random( -force, force ) ) )
        physobj:AddAngleVelocity( Vector( math.random( -force, force ), math.random( -force, force ), math.random( -force, force ) ) )

        timer.Simple( 3, function()
            if IsValid( debris ) then
                local effect = EffectData()
                local debrisPos = debris:GetPos()
                effect:SetStart( debrisPos )
                effect:SetOrigin( debrisPos )
                effect:SetEntity( debris )
                util.Effect( "entity_remove", effect )
                debris:Remove()
            end
        end )
    end
    local attacker = self

    if IsValid( self.Owner ) then
        attacker = self.Owner
    end

    local level = self:GetSpellBaseDamage( 1 )
    local blastRadius = 200 + level * 1.25
    local knockbackForce = 100 + level * 1.5
    local dmg = DamageInfo()
    dmg:SetAttacker( attacker )
    dmg:SetInflictor( self )
    dmg:SetDamageType( DMG_GENERIC )
    dmg:SetDamage( self:GetSpellBaseDamage( 1 ) * ( 1 + 0.5 * ( self:GetCharged() - 1 ) ) )
    util.BlastDamageInfo( dmg, self:GetPos(), blastRadius )

    local impactPos = self:GetPos()
    for _, target in ipairs( ents.FindInSphere( impactPos, blastRadius ) ) do
        if IsValid( target ) and HORDE:IsEnemy( target ) then
            local targetPos = target:GetPos() + target:OBBCenter()
            local direction = targetPos - impactPos
            if direction:LengthSqr() <= 1 then
                direction = VectorRand()
            end
            direction:Normalize()
            direction.z = direction.z + 0.35
            direction:Normalize()
            if not target:Horde_GetBossProperties() then
                target:SetVelocity( target:GetVelocity() + direction * knockbackForce )
            end
        end
    end

    if self:GetCharged() == 3 then
        local effectdata = EffectData()
        effectdata:SetOrigin( self:GetPos() )
        effectdata:SetScale( 2 )
        util.Effect( "horde_blaster_flame_explosion", effectdata, true, true )

        local d2 = DamageInfo()
        d2:SetAttacker( attacker )
        d2:SetInflictor( self )
        d2:SetDamageType( DMG_BLAST )
        d2:SetDamage( self:GetSpellBaseDamage( 1 ) / 1.25 )
        util.BlastDamageInfo( d2, self:GetPos(), blastRadius )
    end


    self.Removing = true
    self:Remove()
end

function ENT:PhysicsCollide( colData, collider )
    self:FireBullets( {
        Attacker = self.Owner or self,
        Damage = self:GetSpellBaseDamage( 1 ) * ( 1 + 0.5 * ( self:GetCharged() - 1 ) ),
        Tracer = 0,
        Distance = 400,
        Dir = colData.HitPos - self:GetPos(),
        Src = self:GetPos(),
        Callback = function( att, tr, dmg )
            if tr.HitGroup == HITGROUP_HEAD then
                dmg:SetDamageType( DMG_DIRECT )
                dmg:SetAttacker( self.Owner or self )
                dmg:SetInflictor( self )
            end
            util.Decal( "Scorch", tr.StartPos, tr.HitPos - ( tr.HitNormal * 16 ), self )
        end
     } )
    self:Detonate()
end

function ENT:Draw()
    self:DrawModel()
end