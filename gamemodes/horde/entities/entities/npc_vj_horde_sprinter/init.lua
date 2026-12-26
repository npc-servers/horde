AddCSLuaFile("shared.lua")
include('shared.lua')

ENT.Model = {
	"models/blacktea/zpszombie1.mdl",
	"models/blacktea/zpszombie2.mdl",
	"models/blacktea/zpszombie3.mdl",
	"models/blacktea/zpszombie5.mdl"
}
ENT.StartHealth = 90
ENT.NextProcessTime = 2.5

ENT.VJ_NPC_Class = { "CLASS_ZOMBIE", "CLASS_XEN" }

ENT.BloodColor = "Red"
ENT.MeleeAttackDamage = 15
ENT.AnimTbl_MeleeAttack = { "vjseq_weapon_attack1", "vjseq_weapon_attack2" }
ENT.MeleeAttackDistance = 32
ENT.MeleeAttackDamageDistance = 65

ENT.FootStepTimeRun = 0.5
---------------------------------------------------------------------------------------------------------------------------------------------
ENT.SoundTbl_FootStep = {
	")zsszombie/foot1.wav",
	")zsszombie/foot2.wav",
	")zsszombie/foot3.wav",
	")zsszombie/foot4.wav"
}
ENT.SoundTbl_Idle = {
	")vj_horde/sprinter/idle1.wav",
	")vj_horde/sprinter/idle2.wav",
	")vj_horde/sprinter/idle3.wav",
	")vj_horde/sprinter/idle4.wav",
	")vj_horde/sprinter/idle5.wav",
	")vj_horde/sprinter/idle6.wav",
	")vj_horde/sprinter/idle7.wav",
	")vj_horde/sprinter/idle8.wav"
}
ENT.SoundTbl_Alert = {
	")vj_horde/sprinter/alert1.wav",
	")vj_horde/sprinter/alert2.wav",
	")vj_horde/sprinter/alert3.wav"
}
ENT.SoundTbl_BeforeMeleeAttack = {
	")vj_horde/sprinter/attack1.wav",
	")vj_horde/sprinter/attack2.wav"
}
ENT.SoundTbl_MeleeAttack = {
	")npc/zombie/claw_strike1.wav",
	")npc/zombie/claw_strike2.wav",
	")npc/zombie/claw_strike3.wav"
}
ENT.SoundTbl_MeleeAttackMiss = {
	"zsszombie/miss1.wav",
	"zsszombie/miss2.wav",
	"zsszombie/miss3.wav",
	"zsszombie/miss4.wav"
}
ENT.SoundTbl_Pain = {
	")vj_horde/sprinter/pain1.wav",
	")vj_horde/sprinter/pain2.wav",
	")vj_horde/sprinter/pain3.wav",
	")vj_horde/sprinter/pain4.wav",
	")vj_horde/sprinter/pain5.wav",
	")vj_horde/sprinter/pain6.wav"
}
ENT.SoundTbl_Death = {
	")vj_horde/sprinter/die1.wav",
	")vj_horde/sprinter/die2.wav"
}

ENT.FootStepSoundLevel = 65

ENT.GeneralSoundPitch1 = 100