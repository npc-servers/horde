AddCSLuaFile("shared.lua")
include('shared.lua')
ENT.Model = {"models/zombie/zombiecop.mdl"} -- The game will pick a random model from the table when the SNPC is spawned | Add as many as you want
ENT.StartHealth = 85
---------------------------------------------------------------------------------------------------------------------------------------------
ENT.VJ_NPC_Class = {"CLASS_ZOMBIE", "CLASS_XEN"}
ENT.BloodColor = "Red" -- The blood type, this will determine what it should use (decal, particle, etc.)
ENT.HasMeleeAttack = true -- Should the SNPC have a melee attack?
ENT.AnimTbl_MeleeAttack = {"vjseq_fastattack"} -- Melee Attack Animations
ENT.MeleeAttackDistance = 40 -- How close does it have to be until it attacks?
ENT.MeleeAttackDamageDistance = 60 -- How far does the damage go?
ENT.TimeUntilMeleeAttackDamage = 0.3 -- This counted in seconds | This calculates the time until it hits something
ENT.MeleeAttackDamage = 15
ENT.FootStepTimeRun = 0.5 -- Next foot step sound when it is running
ENT.FootStepTimeWalk = 1 -- Next foot step sound when it is walking
ENT.HasExtraMeleeAttackSounds = true -- Set to true to use the extra melee attack sounds
ENT.HasEntitiesToNoCollide = true -- If set to false, it won't run the EntitiesToNoCollide code
ENT.MeleeAttackDamageType = DMG_SLASH -- Type of Damage
ENT.EntitiesToNoCollide = {"npc_manhack"}
	-- ====== Flinching Code ====== --
ENT.CanFlinch = 1 -- 0 = Don't flinch | 1 = Flinch at any damage | 2 = Flinch only from certain damages
ENT.FlinchChance = 1
ENT.AnimTbl_Flinch = {"vjges_flinch1","vjges_flinch2","vjges_flinch3"}
	-- ====== Sound File Paths ====== --
-- Leave blank if you don't want any sounds to play
ENT.SoundTbl_FootStep = {"npc/zombie/foot1.wav","npc/zombie/foot2.wav","npc/zombie/foot3.wav"}
ENT.SoundTbl_Idle = {"vj_horde/zombie_cop/idle1.wav","vj_horde/zombie_cop/idle2.wav","vj_horde/zombie_cop/idle3.wav","vj_horde/zombie_cop/idle4.wav"}
ENT.SoundTbl_Alert = {"vj_horde/zombie_cop/alert1.wav","vj_horde/zombie_cop/alert2.wav","vj_horde/zombie_cop/alert3.wav"}
ENT.SoundTbl_MeleeAttackMiss = {"npc/zombie/claw_miss1.wav","npc/zombie/claw_miss2.wav"}
ENT.SoundTbl_Pain = {"npc/zombine/zombine_pain1.wav","npc/zombine/zombine_pain2.wav","npc/zombine/zombine_pain3.wav","npc/zombine/zombine_pain4.wav"}
ENT.SoundTbl_Death = {"npc/zombine/zombine_die1.wav","npc/zombine/zombine_die2.wav"}
ENT.Manhack = NULL
ENT.ManhackPullT = 0
ENT.hasmanhack = false
ENT.canhavemanhack = true
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:CustomOnInitialize()
	self:SetBodygroup(1,1)
	self.ManhackPullT = 1
	self:AddRelationship("npc_headcrab_poison D_LI 99")
	self:AddRelationship("npc_headcrab_fast D_LI 99")
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:CustomOnFlinch_BeforeFlinch(dmginfo, hitgroup)
	if hitgroup == HITGROUP_LEFTARM && not IsValid(self.Manhack) then
		self.AnimTbl_Flinch = {"vjseq_flinch_leftarm"}
	elseif hitgroup == HITGROUP_RIGHTARM && not IsValid(self.Manhack) then
		self.AnimTbl_Flinch = {"vjseq_flinch_rightarm"}
	elseif hitgroup == HITGROUP_LEFTLEG then
		self.AnimTbl_Flinch = {"vjseq_flinch_leftleg"}
	elseif hitgroup == HITGROUP_RIGHTLEG then
		self.AnimTbl_Flinch = {"vjseq_flinch_rightleg"}
	elseif hitgroup == HITGROUP_HEAD && not IsValid(self.Manhack)  then
		self.AnimTbl_Flinch = {"vjseq_flinch_head"}
	elseif IsValid(self.Manhack) && hitgroup ~= HITGROUP_LEFTLEG and hitgroup ~= HITGROUP_RIGHTLEG then
		self.AnimTbl_Flinch = {"vjges_flinch_grenade_east","vjges_flinch_grenade_west","vjges_flinch_grenade_back","vjges_flinch_grenade_front"}
	end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:CustomOnThink()
	if self.canhavemanhack && CurTime() > self.ManhackPullT && IsValid(self) && IsValid(self:GetEnemy()) && not IsValid(self.Manhack) && self.NearestPointToEnemyDistance < 200 && self.hasmanhack == false then
		self:VJ_ACT_PLAYACTIVITY("pullgrenade",true,1,true)
		self.Manhack = ents.Create("npc_manhack")
		self.Manhack:SetPos(self:GetAttachment(self:LookupAttachment("lhand")).Pos)
		self.Manhack:SetAngles(self:GetAttachment(self:LookupAttachment("lhand")).Ang +Angle(0,0,0))
		self:AddEntityRelationship(self.Manhack, D_LI, 0)
		self.Manhack:SetOwner(self)
		self.Manhack:SetParent(self)
		self.Manhack:Fire("SetParentAttachment","lhand")
		self.Manhack:Spawn()
		self.Manhack.Owner = self
		self.Manhack:Activate()
		self.Manhack:SetMoveType(MOVETYPE_NONE)
		self.Manhack:SetSolid(SOLID_BBOX)
		self.Manhack.Behavior = VJ_BEHAVIOR_PASSIVE_NATURE
		self.Manhack.VJ_NPC_Class = {"CLASS_ZOMBIE", "CLASS_XEN"}
		self.Manhack:AddRelationship("npc_headcrab_poison D_LI 99")
		self.Manhack:AddRelationship("npc_headcrab_fast D_LI 99")
		self.hasmanhack = true
	end
	if IsValid(self.Manhack) then
		self.AnimTbl_Run = {VJ_SequenceToActivity(self,"run_all_grenade")}
		self.AnimTbl_Walk = {VJ_SequenceToActivity(self,"walk_all_grenade")}
		self.AnimTbl_IdleStand = {VJ_SequenceToActivity(self,"idle_grenade")}
	else
		self.AnimTbl_Run = {ACT_RUN}
		self.AnimTbl_Walk = {ACT_WALK}
		self.AnimTbl_IdleStand = {ACT_IDLE}
	end
end
---------------------------------------------------------------------------------------------------------------------------------------------
function ENT:CustomOnKilled(dmginfo,hitgroup)
	if IsValid(self.Manhack) then
		self.lion = ents.Create("npc_manhack")
		self.lion:SetPos(self:GetAttachment(self:LookupAttachment("lhand")).Pos)
		self.lion:SetAngles(self:GetAngles())
		self.lion:Spawn()
		self.lion:Activate()
		self.lion:SetOwner(self)
		self.lion:SetHealth(self.Manhack:Health())
	end
end
