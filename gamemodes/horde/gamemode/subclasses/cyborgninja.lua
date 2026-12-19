SUBCLASS.PrintName = "cyborg_ninja_test" -- Required
SUBCLASS.UnlockCost = 100 -- How many skull tokens are required to unlock this class
SUBCLASS.ParentClass = HORDE.Class_Berserker -- Required for any new classes
SUBCLASS.Icon = "subclasses/cyborg_ninja.png" -- Required, Subclass Icon
SUBCLASS.Description = [[
Berserker subclass.
Deals high single target melee damage using a blade mode that drains armor while active ]] -- Required
SUBCLASS.BasePerk = "cyborg_ninja_base"
SUBCLASS.PerkFolder = "cyborgninja"
SUBCLASS.Perks = { -- 
    [1] = {title = "Filtering", choices = {"cyborg_ninja_nanodetoxifiers", "cyborg_ninja_inhuman"}},
    [2] = {title = "Mobility", choices = {"cyborg_ninja_respirocytes", "cyborg_ninja_agility"}},
    [3] = {title = "Defense", choices = {"cyborg_ninja_reinforcement", "cyborg_ninja_grit"}},
    [4] = {title = "Philosophy", choices = {"cyborg_ninja_machine", "cyborg_ninja_man"}},
} -- Required



-- whoever originally made these filenames for the baseperk and perks needs to be shot, why were they named totikfr????




