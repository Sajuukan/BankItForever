-- ============================================================================
-- Bank-it Forever
-- Data.lua
--
-- Button definitions: 9 professions, each with sub-buttons and an "All"
-- button. Which items a button moves comes from the shared
-- ForeverCategories library (the ForeverCategories addon folder).
--
-- A sub-button matches an item when (checked in Categories.lua):
--
--   1. you added it to that button (/bif add, or drop it on the button)
--   2. it is a profession reagent (vials, thread, dyes, flux...) that the
--      button's `uses` profession needs in at least one recipe (from the
--      game's recipe tables via ForeverCategories), so a shared reagent
--      shows under every profession that uses it
--   3. its itemID is in the button's `ids`
--   4. its subtype is in the button's `subtypes`
--   5. its type is in the button's `types` and it has no subtype
--      (a subtype "claims" the item, so Bolts don't also land in Cloth)
--
-- A profession's "All" button is every sub-button plus `allTypes`
-- (unclaimed items of those types).
--
-- An override that changes an item's type (set in Bank-it with /bif type,
-- or in Mailbox Forever) replaces steps 2 to 4: only `types` apply.
-- A "never" override keeps the item off every button except ones you
-- added it to.
--
-- Item lists live in the library (ItemLists.lua). `ids` here are only for
-- items one profession list can't hold (materials shared by several
-- professions, or items the library types for Mailbox Forever's routing),
-- plus safety-net lists (herbs, elementals) that the game's item types
-- already cover.
-- ============================================================================

local addonName, ns = ...
local L = ns.L

local FC = LibStub("ForeverCategories-1.0")

local T = FC.TYPE
local S = FC.SUBTYPE

-- ============================================================================
-- Shared Items
-- ============================================================================

local function List(...)

    local list = {}

    for index = 1, select("#", ...) do

        for _, itemID in ipairs(
            select(index, ...)
        ) do

            list[#list + 1] = itemID

        end

    end

    return list

end

-- Elemental materials. Most are Trade Goods / Elemental (type ELEMENTAL,
-- caught by `types`); listed too in case one is typed otherwise.

local ELEMENTALS = {

    7067, 7068, 7069, 7070,                         -- Elemental Earth / Fire / Air / Water
    7075, 7076, 7077, 7078, 7079, 7080, 7081, 7082, -- Cores / Hearts / Globes / Breaths, Essences
    7972, 10286, 12803, 12808,                      -- Ichor of Undeath, Heart of the Wild, Living Essence, Essence of Undeath

}

-- Herbs. Trade Goods / Herb (type HERB) catches these and any new herb;
-- listed too in case one is typed otherwise.

local HERBS = {

    765, 785, 2447, 2449, 2450, 2452, 2453, 3355, 3356, 3357,
    3358, 3369, 3818, 3819, 3820, 3821, 4625, 8153, 8831, 8836,
    8838, 8839, 8845, 8846, 13463, 13464, 13465, 13466, 13467, 13468,
    19726, 19727, 234012,                           -- Bloodvine, Blood Scythe, Hive Thistle
    248821, 248822, 248823, 249274, 249399, 249424, -- Demonsage, Death Lotus, Marefoil, Stranglevine, Frilled Lichen, Rosecap

}

local GUARDIAN_STONE  = 12809 -- Blacksmithing, Tailoring, Leatherworking, Enchanting
local SHARP_CLAW      = 5635  -- Blacksmithing, Alchemy
local SMALL_VENOM_SAC = 1475  -- First Aid
local LARGE_VENOM_SAC = 1288  -- First Aid, Alchemy

-- ============================================================================
-- Categories
-- ============================================================================

ns.Categories = {

    -- ------------------------------------------------------------------------
    -- Tailoring
    -- ------------------------------------------------------------------------

    {
        key      = "TAILORING",
        name     = L["Tailoring"],
        allTypes = { T.CLOTH },

        subs = {

            { key = "CLOTH", name = L["Cloth"],
              subtypes = { S.RAW_CLOTH } },

            { key = "BOLTS", name = L["Bolts"],
              subtypes = { S.BOLT } },

            { key = "REAGENTS", name = L["Reagents"],
              uses     = "Tailoring",
              subtypes = { S.THREAD, S.DYE, S.SPIDERSILK },
              types    = { T.ELEMENTAL },
              ids      = List(ELEMENTALS, {
                  213378, 213379,   -- Unstable Microfilament, Hyperconductive Arcano-Filament
                  22682,            -- Frozen Rune
                  GUARDIAN_STONE,
              }) },

        },
    },

    -- ------------------------------------------------------------------------
    -- Leatherworking
    -- ------------------------------------------------------------------------

    {
        key      = "LEATHERWORKING",
        name     = L["Leatherworking"],
        allTypes = { T.LEATHER },

        subs = {

            { key = "LEATHER", name = L["Leather"],
              subtypes = { S.RAW_LEATHER } },

            { key = "HIDES", name = L["Hides"],
              subtypes = { S.HIDE } },

            { key = "SPECIAL", name = L["Special"],
              subtypes = { S.LEATHER_SPECIAL } },

            { key = "REAGENTS", name = L["Reagents"],
              uses     = "Leatherworking",
              subtypes = { S.SALT, S.THREAD, S.DYE },
              types    = { T.ELEMENTAL },
              ids      = List(ELEMENTALS, {
                  7071,             -- Iron Buckle
                  18240,            -- Ogre Tannin
                  GUARDIAN_STONE,
              }) },

        },
    },

    -- ------------------------------------------------------------------------
    -- Mining
    -- ------------------------------------------------------------------------
    --
    -- allTypes: Ore, Bars and Stone share one item type (Metal & Stone), so
    -- Mining All and Blacksmithing All both catch all three, as before.
    --
    -- ------------------------------------------------------------------------

    {
        key      = "MINING",
        name     = L["Mining & Smelting"],
        allTypes = { T.ORE, T.BARS, T.STONE },

        subs = {

            { key = "ORE", name = L["Ore"],
              types = { T.ORE },
              ids   = {
                  248820,           -- Torbernite
              } },

            { key = "STONE", name = L["Stone"],
              types = { T.STONE } },

            { key = "GEMS", name = L["Gems"],
              types    = { T.GEMS },
              subtypes = { S.GEM } },

        },
    },

    -- ------------------------------------------------------------------------
    -- Blacksmithing
    -- ------------------------------------------------------------------------

    {
        key      = "BLACKSMITHING",
        name     = L["Blacksmithing"],
        allTypes = { T.ORE, T.BARS, T.STONE },

        subs = {

            { key = "BARS", name = L["Bars"],
              types = { T.BARS } },

            { key = "GRINDING", name = L["Grinding"],
              subtypes = { S.GRINDING } },

            { key = "REAGENTS", name = L["Reagents"],
              uses     = "Blacksmithing",
              subtypes = { S.SMITHING_REAGENT },
              types    = { T.ELEMENTAL },
              ids      = List(ELEMENTALS, {
                  GUARDIAN_STONE,
                  SHARP_CLAW,
              }) },

        },
    },

    -- ------------------------------------------------------------------------
    -- Engineering
    -- ------------------------------------------------------------------------

    {
        key      = "ENGINEERING",
        name     = L["Engineering"],
        allTypes = { T.PARTS },

        subs = {

            { key = "PARTS", name = L["Parts"],
              types    = { T.PARTS },
              subtypes = { S.ENGINEERING_PART } },

            { key = "POWDERS", name = L["Powders"],
              subtypes = { S.POWDER } },

            { key = "EXPLOSIVES", name = L["Explosives"],
              subtypes = { S.EXPLOSIVE } },

            { key = "REAGENTS", name = L["Reagents"],
              uses     = "Engineering",
              types = { T.ELEMENTAL },
              ids   = ELEMENTALS },

        },
    },

    -- ------------------------------------------------------------------------
    -- Alchemy
    -- ------------------------------------------------------------------------

    {
        key      = "ALCHEMY",
        name     = L["Alchemy & Herbs"],
        allTypes = { T.HERB },

        subs = {

            { key = "HERBS", name = L["Herbs"],
              types = { T.HERB },
              ids   = List(HERBS, {
                  2929, 2932,                     -- Tomb Rot, Torment Vine (rogue poisons)
                  268415, 268416, 268417, 268418, -- Herb Seeds
              }) },

            { key = "VIALS", name = L["Vials"],
              subtypes = { S.VIAL } },

            { key = "REAGENTS", name = L["Reagents"],
              uses     = "Alchemy",
              subtypes = { S.ALCHEMY_REAGENT },
              types    = { T.ELEMENTAL },
              ids      = List(ELEMENTALS, {
                  LARGE_VENOM_SAC,
                  19441,            -- Huge Venom Sac
                  255645,           -- Swollen Venom Sac
                  SHARP_CLAW,
              }) },

        },
    },

    -- ------------------------------------------------------------------------
    -- Enchanting
    -- ------------------------------------------------------------------------

    {
        key      = "ENCHANTING",
        name     = L["Enchanting"],
        allTypes = { T.ENCHANT },

        subs = {

            { key = "DUST", name = L["Dust"],
              subtypes = { S.DUST } },

            { key = "ESSENCES", name = L["Essences"],
              subtypes = { S.ESSENCE } },

            { key = "SHARDS", name = L["Shards"],
              subtypes = { S.SHARD } },

            { key = "RODS", name = L["Rods"],
              subtypes = { S.ROD } },

            { key = "REAGENTS", name = L["Reagents"],
              uses     = "Enchanting",
              subtypes = { S.ENCHANTING_REAGENT },
              types    = { T.ELEMENTAL },
              ids      = List(ELEMENTALS, {
                  12811,            -- Righteous Orb
                  4470, 11291,      -- Simple Wood, Star Wood
                  GUARDIAN_STONE,
              }) },

        },
    },

    -- ------------------------------------------------------------------------
    -- Cooking
    -- ------------------------------------------------------------------------

    {
        key      = "COOKING",
        name     = L["Cooking"],
        allTypes = { T.COOKING },

        subs = {

            { key = "MEAT", name = L["Meat & Fish"],
              subtypes = { S.MEAT } },

            { key = "SPICES", name = L["Spices"],
              subtypes = { S.SPICE } },

            { key = "INGREDIENTS", name = L["Ingredients"],
              uses  = "Cooking",
              types = { T.COOKING } },

        },
    },

    -- ------------------------------------------------------------------------
    -- Miscellaneous
    -- ------------------------------------------------------------------------

    {
        key  = "MISC",
        name = L["Miscellaneous"],

        subs = {

            { key = "WOOD", name = L["Wood"],
              subtypes = { S.WOOD } },

            { key = "FIRSTAID", name = L["First Aid"],
              uses     = "First Aid",
              subtypes = { S.FIRST_AID },
              ids      = {
                  SMALL_VENOM_SAC,
                  LARGE_VENOM_SAC,
              } },

            { key = "SUPPLIES", name = L["Supplies"],
              types = { T.WAYLAID } },

            { key = "OTHER", name = L["Other"],
              ids = {
                  878,              -- Fist-sized Spinneret
                  5637,             -- Large Fang
                  8146,             -- Wicked Claw
                  10648,            -- Blank Parchment
                  20423,            -- Sandy Scorpid Claw
              } },

        },
    },

}
