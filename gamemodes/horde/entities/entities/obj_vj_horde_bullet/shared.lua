AddCSLuaFile()
if not file.Exists( "autorun/vj_base_autorun.lua", "LUA" ) then return end

ENT.Type = "anim"
ENT.Base = "obj_vj_projectile_base"
ENT.PrintName = "Blaster Rod"
ENT.Author = "DrVrej"
ENT.Contact = "http://steamcommunity.com/groups/vrejgaming"
ENT.Information = "Projectiles for my addons"
ENT.Category = "Projectiles"

if CLIENT then
	local Name = "Blaster Rod"
	local LangName = "obj_vj_blasterrod"
	language.Add( LangName, Name )
	killicon.Add( LangName, "HUD/killicons/default", Color( 255, 80, 0, 255 ) )
	language.Add( "#" .. LangName, Name )
	killicon.Add( "#" .. LangName, "HUD/killicons/default", Color( 255, 80, 0, 255 ) )
end

if not SERVER then return end

ENT.Model = { "models/items/ar2_grenade.mdl" }
ENT.DoesDirectDamage = true
ENT.DirectDamage = 5
ENT.DirectDamageType = DMG_BULLET
ENT.TracerColor = Color( 255, 255, 128 )
ENT.TracerWidth = 5
ENT.Horde_Plague_Soldier = true

function ENT:CustomOnInitialize()
	self:DrawShadow( false )
	self:SetRenderMode( RENDERMODE_TRANSCOLOR )
	self:SetColor( Color( 255, 255, 255, 0 ) )
	util.SpriteTrail( self, 0, self.TracerColor, false, self.TracerWidth, self.TracerWidth, 0.1, 1 / ( ( self.TracerWidth + self.TracerWidth ) * 0.5 ), "trails/laser.vmt" )
	
	local light = ents.Create( "env_sprite" )
	light:SetKeyValue( "model", "sprites/glow1.spr" )
	light:SetKeyValue( "rendercolor", "200 200 200" )
	light:SetKeyValue( "scale", "0.15" )
	light:SetKeyValue( "rendermode", "9" )
	light:SetPos( self:GetPos() )
	light:SetParent( self, 0 )
	light:Spawn()
	self:DeleteOnRemove( light )
	
	timer.Simple( 4, function ()
		if not IsValid( self ) then return end
		self:Remove()
	end )
end

function ENT:CustomOnDoDamage_Direct( data, phys, hitEnt )
	if hitEnt:IsNPC() then
		local damagecode = DamageInfo()
		damagecode:SetDamage( self.DirectDamage / 2 )
		damagecode:SetDamageType( self.DirectDamageType )
		damagecode:SetAttacker( self )
		damagecode:SetInflictor( self )
		damagecode:SetDamagePosition( self:GetPos() )
		hitEnt:TakeDamageInfo( damagecode, self )
	end

	if self.Weaken then
		hitEnt:Horde_AddWeaken( self, 3, 1 )
	elseif self.Hinder then
		hitEnt:Horde_AddHinder( self, 3, 1 )
	end
end
