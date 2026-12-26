local settings = {}

local BOOLEAN = 1

local function createHordeConVar( name, default, helptext, min, max )
    return CreateClientConVar( "horde_" .. name, default, true, true, helptext, min, max )
end

local function addChangeCallback( name, callback )
    cvars.AddChangeCallback( "horde_" .. name, function( _, _, newValue )
        callback( newValue )
    end )
end

local function createBoolConVar( category, name, var, default, helptext )
    HORDE[var] = createHordeConVar( name, default, helptext, 0, 1 ):GetBool()

    addChangeCallback( name, function( newValue )
        HORDE[var] = tonumber( newValue ) == 1
    end )

    if not settings[category] then
        settings[category] = {}
    end

    table.insert( settings[category], {
        text = helptext,
        conVar = name,
        type = BOOLEAN
    } )
end

--[[
    ConVars
]]

createBoolConVar( "Hitmarkers", "enable_hit_sounds", "HitSoundsEnabled", "1", "Enable Hit Sounds" )
createBoolConVar( "Hitmarkers", "enable_damage_numbers", "HitNumbersEnabled", "1", "Enable Hit Numbers" )
createBoolConVar( "Hitmarkers", "enable_debuff_text", "DebuffTextEnabled", "1", "Enable displaying of debuffs done to enemies" )

--[[
    Settings Menu
]]

surface.CreateFont( "HordeSettingsTitle", {
    font = "arial",
    size = 20
} )

function HORDE:OpenSettings()
    local w = math.min( ScrW(), 500 )
    local h = math.min( ScrH(), 800 )

    local frame = vgui.Create( "DFrame" )
    frame:SetSize( w, h )
    frame:SetTitle( "Settings" )
    frame:Center()
    frame:MakePopup()

    local list = vgui.Create( "DPanelList", frame )
    list:EnableVerticalScrollbar()
    list:EnableHorizontal( false )
    list:SetSize( w - 24, h - 20 )
    list:SetPos( 12, 22 )
    list:SetPadding( 8 )
    list:SetSpacing( 4 )

    for category, categorySettings in pairs( settings ) do
        local title = vgui.Create( "DLabel", frame )
        title:SetText( category )
        title:SetFont( "HordeSettingsTitle" )
        title:SetTextColor( color_white )
        title:SizeToContents()

        list:AddItem( title )

        for i = 1, #categorySettings do
            local setting = categorySettings[i]

            if setting.type == BOOLEAN then
                local checkbox = vgui.Create( "DCheckBoxLabel", frame )
                checkbox:SetText( setting.text )
                checkbox:SetConVar( setting.conVar )

                list:AddItem( checkbox )
            end
        end
    end
end