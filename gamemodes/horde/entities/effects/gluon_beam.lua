function EFFECT:Init( data )
    self.texcoord = math.Rand( 0, 20 ) / 3
    self.Position = data:GetStart()
    self.WeaponEnt = data:GetEntity()
    local owner = IsValid( self.WeaponEnt ) and self.WeaponEnt.Owner
	self.has_burner = nil
	if IsValid( owner ) and owner:Horde_GetGadget() == "gadget_hydrogen_burner" then
		self.has_burner = true
	end
    self.Attachment = data:GetAttachment()
    self.StartPos = self:GetTracerShootPos( self.Position, self.WeaponEnt, self.Attachment )
    self.EndPos = data:GetOrigin()
    self.Entity:SetCollisionBounds( self.StartPos -  self.EndPos, Vector( 100, 100, 100 ) )
    self.Entity:SetRenderBoundsWS( self.StartPos, self.EndPos, Vector() * 1 )
    self.Alpha = 255
    self.FlashA = 255
end

function EFFECT:Think()
    -- The weapon can be removed while the beam is still fading out
    if IsValid( self.WeaponEnt ) then
        local owner = self.WeaponEnt.Owner
        if IsValid( owner ) then
            self.EndPos = owner:GetEyeTrace().HitPos
        end
        self.StartPos = self:GetTracerShootPos( self.Position, self.WeaponEnt, self.Attachment )
    end
    self.FlashA = self.FlashA - 2000 * FrameTime()
    if self.FlashA < 0 then
        self.FlashA = 0 end
        self.Alpha = self.Alpha - 2000 * FrameTime()
        if self.Alpha < 0 then
            return false
        end
    return true
end

local mat = Material( "effects/zbeam4" )
function EFFECT:Render()
    self.Length = ( self.StartPos - self.EndPos ):Length()
    local texcoord = self.texcoord
    render.SetMaterial( mat )
    if self.has_burner then
        render.DrawBeam( self.StartPos, self.EndPos, 10, texcoord, texcoord + self.Length / 1024, Color( 0, 150, 255, math.Clamp( self.Alpha, 0, 255 ) ) )
    else
        render.DrawBeam( self.StartPos, self.EndPos, 10, texcoord, texcoord + self.Length / 1024, Color( 255, 150, 0, math.Clamp( self.Alpha, 0, 255 ) ) )
    end
end