/*--------------------------------------------------
	*** Copyright (c) 2012-2023 by DrVrej, All rights reserved. ***
	No parts of this code or any of its contents may be reproduced, copied, modified or adapted,
	without the prior written consent of the author, unless otherwise indicated for stand-alone materials.
--------------------------------------------------*/
AddCSLuaFile()
if ( !file.Exists( "autorun/vj_base_autorun.lua", "LUA" ) ) then return end

ENT.Type 			= "anim"
ENT.Base 			= "obj_vj_projectile_base"
ENT.PrintName		= "Blaster Rod"
ENT.Author 			= "DrVrej"
ENT.Contact 		= "http://steamcommunity.com/groups/vrejgaming"
ENT.Information		= "Projectiles for my addons"
ENT.Category		= "Projectiles"
---------------------------------------------------------------------------------------------------------------------------------------------
if CLIENT then
	local Name = "Blaster Rod"
	local LangName = "obj_vj_blasterrod"
	language.Add( LangName, Name )
	killicon.Add( LangName, "HUD/killicons/default", Color( 255, 80, 0, 255 ) )
	language.Add( "#" .. LangName, Name )
	killicon.Add( "#" .. LangName, "HUD/killicons/default", Color( 255, 80, 0, 255 ) )
end
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
if !SERVER then return end

ENT.Model = { "models/items/AR2_Grenade.mdl" }
ENT.DoesDirectDamage = true
ENT.DirectDamage = 5
ENT.DirectDamageType = DMG_BULLET
ENT.TracerColor = Color( 255, 255, 128 )
ENT.TracerWidth = 5
ENT.Horde_Plague_Soldier = true
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:CustomOnInitialize()
	self:DrawShadow( false )
	self:SetRenderMode( RENDERMODE_TRANSCOLOR )
	self:SetColor( Color( 255, 255, 255, 0 ) )
	util.SpriteTrail( self, 0, self.TracerColor, false, 2, 20, 0.1, 1 / ( ( 8 + 8 ) * 0.5 ), "trails/laser.vmt" )
	local light = ents.Create( "env_sprite" )
	light:SetKeyValue( "model", "sprites/blueflare1.spr" )
	light:SetKeyValue( "rendercolor", "210 210 210" )
	light:SetPos( self:GetPos() )
	light:SetParent( self, 0 )
	light:SetKeyValue( "scale", "0.12" )
	light:SetKeyValue( "rendermode", "9" )
	light:Spawn()
	self:DeleteOnRemove(light)


	timer.Simple( 4, function ()
		if !IsValid( self ) then return end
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
