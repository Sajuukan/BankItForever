-- ============================================================================
-- Bank-it Forever
-- Categories.lua
--
-- Connects Bank-it Forever to the shared ForeverCategories library (its
-- own addon folder, a required dependency) and
-- turns the button definitions (Data.lua) into item matchers.
--
-- Responsible for:
--   - Library setup (BankItForeverDB holds Bank-it's copy of the shared
--     overrides and its own category cache; no unknown-item tracking)
--   - Matchers for buttons
--   - Items you added to buttons (/bif add, or dropped on a button)
--   - Shared type overrides (/bif type, Help & Overrides page)
-- ============================================================================

local addonName, ns = ...
local L = ns.L

local FC = LibStub("ForeverCategories-1.0")

ns.FC = FC

local CACHE_MAX_AGE_DAYS = 90

-- Oldest ForeverCategories library MINOR this version works with
-- (library version 1.0.<MINOR>). Raise it when Bank-it starts using
-- something newer from the library.
local FC_MIN_MINOR = 5

-- Display names for type IDs (same English names Mailbox Forever uses).
local TYPE_NAMES = {

    CLOTH      = L["Cloth"],
    LEATHER    = L["Leather"],
    HERB       = L["Herb"],
    ENCHANT    = L["Enchant"],
    DISENCHANT = L["Disenchant"],
    PARTS      = L["Parts"],
    ORE        = L["Ore"],
    BARS       = L["Bars"],
    STONE      = L["Stone"],
    GEMS       = L["Gems"],
    ELEMENTAL  = L["Elemental"],
    COOKING    = L["Cooking"],
    FISHING    = L["Fishing"],
    REPUTATION = L["Reputation"],
    WAYLAID    = L["Waylaid"],
    MISC       = L["Misc Trade Goods"],
    FIRST_AID  = L["First Aid"],
    NEVER      = L["Never (mail or bank)"],

}

-- ============================================================================
-- Item Helpers
-- ============================================================================

-- The global GetItemInfo is removed on WoW Forever; C_Item returns the
-- same values (nil until the client has the item cached).
local GetItemInfo =
    C_Item.GetItemInfo

function ns.ItemIDFromLink(link)

    if type(link) ~= "string" then
        return nil
    end

    return tonumber(
        link:match("item:(%d+)")
    )

end

-- Item link or ID text -> itemID.

function ns.ParseItem(text)

    if not text then
        return nil
    end

    return ns.ItemIDFromLink(text) or
           tonumber(text)

end

-- Item name, or "Item 1234" before the client has the item cached.

function ns.GetItemName(itemID)

    return GetItemInfo(itemID) or
           string.format(
               L["Item %d"],
               itemID
           )

end

-- ============================================================================
-- Library Setup
-- ============================================================================
--
-- Called from Core.lua on ADDON_LOADED, after ns.db exists.
-- Any override or cache change (here or in Mailbox Forever) drops the
-- matcher caches and refreshes the Help page.
--
-- ============================================================================

local matcherGeneration = 0

function ns.InitializeCategories()

    --------------------------------------------------------------------------
    -- Library Version Check
    --
    -- Warns (once, at login) if the installed ForeverCategories is older
    -- than this version of Bank-it Forever needs, for example after an
    -- older addon zip was unzipped over a newer one. Keeps running.
    --------------------------------------------------------------------------

    local _, libraryMinor =
        LibStub(
            "ForeverCategories-1.0"
        )

    if libraryMinor < FC_MIN_MINOR then

        ns.Print(
            string.format(
                L["Bank-it Forever needs ForeverCategories 1.0.%d or newer (found 1.0.%d). Install the ForeverCategories folder from the latest Mailbox Forever or Bank-it Forever download."],
                FC_MIN_MINOR,
                libraryMinor
            )
        )

    end

    ns.db.custom =
        ns.db.custom or {}

    FC:RegisterCallback(
        ns,
        function()

            matcherGeneration =
                matcherGeneration + 1

            if ns.RefreshHelpPanel then
                ns.RefreshHelpPanel()
            end

        end
    )

    FC:Initialize(
        ns.db,
        {
            trackUnknown = false,
        }
    )

    -- Bank-it's own view: its overrides, shared with Mailbox Forever or
    -- kept separate (the Help page's checkbox). An older library has no
    -- views; then the library's own calls are used.

    ns.FCView =
        FC.GetView and
        FC:GetView(ns.db) or
        FC

    FC:TrimCache(
        CACHE_MAX_AGE_DAYS
    )

end

-- ============================================================================
-- Category Lookup
-- ============================================================================

-- key or display name, any case.

function ns.FindCategory(key)

    key = key and key:upper()

    for _, category in ipairs(
        ns.Categories
    ) do

        if category.key == key or
           category.name:upper() == key then

            return category

        end

    end

end

function ns.FindSub(
    category,
    key
)

    key = key and key:upper()

    for _, sub in ipairs(
        category.subs
    ) do

        if sub.key == key or
           sub.name:upper() == key then

            return sub

        end

    end

end

-- ============================================================================
-- Added Items (/bif add)
-- ============================================================================
--
-- ns.db.custom[categoryKey][subKey][itemID] = true
-- Bank-it's own; not shared with Mailbox Forever.
--
-- ============================================================================

local function CustomHas(
    categoryKey,
    subKey,
    itemID
)

    local custom =
        ns.db and
        ns.db.custom and
        ns.db.custom[categoryKey]

    if not custom then
        return false
    end

    if subKey then
        return custom[subKey] and custom[subKey][itemID] or false
    end

    for _, ids in pairs(
        custom
    ) do

        if ids[itemID] then
            return true
        end

    end

    return false

end

function ns.AddCustomItem(
    categoryKey,
    subKey,
    itemID
)

    ns.db.custom[categoryKey] =
        ns.db.custom[categoryKey] or {}

    ns.db.custom[categoryKey][subKey] =
        ns.db.custom[categoryKey][subKey] or {}

    ns.db.custom[categoryKey][subKey][itemID] = true

    if ns.RefreshHelpPanel then
        ns.RefreshHelpPanel()
    end

end

function ns.RemoveCustomItem(
    categoryKey,
    subKey,
    itemID
)

    ns.db.custom[categoryKey] =
        ns.db.custom[categoryKey] or {}

    ns.db.custom[categoryKey][subKey] =
        ns.db.custom[categoryKey][subKey] or {}

    ns.db.custom[categoryKey][subKey][itemID] = nil

    if ns.RefreshHelpPanel then
        ns.RefreshHelpPanel()
    end

end

-- ----------------------------------------------------------------------------
-- Added Item Rows
-- ----------------------------------------------------------------------------
--
-- For the Help page list: { key = "CATEGORY|SUB|itemID", text = "..." }.
-- Entries for buttons that no longer exist are skipped.
--
-- ----------------------------------------------------------------------------

function ns.GetCustomItemRows()

    local rows = {}

    for categoryKey, subs in pairs(
        ns.db.custom
    ) do

        local category =
            ns.FindCategory(
                categoryKey
            )

        for subKey, ids in pairs(
            subs
        ) do

            local sub =
                category and
                ns.FindSub(
                    category,
                    subKey
                )

            if sub then

                for itemID in pairs(
                    ids
                ) do

                    table.insert(
                        rows,
                        {
                            key =
                                categoryKey .. "|" ..
                                subKey .. "|" ..
                                itemID,

                            text =
                                "[" ..
                                category.name .. ": " .. sub.name ..
                                "] " ..
                                ns.GetItemName(
                                    itemID
                                ),
                        }
                    )

                end

            end

        end

    end

    table.sort(
        rows,
        function(a, b)
            return a.text < b.text
        end
    )

    return rows

end

-- ============================================================================
-- Shared Type Overrides
-- ============================================================================
--
-- Stored by the library in BankItForeverDB and (when loaded) Mailbox
-- Forever's SavedVariables; both copies stay in sync.
--
-- ============================================================================

function ns.GetTypeName(typeID)

    return TYPE_NAMES[typeID] or
           tostring(typeID)

end

-- Type keys for /bif type, sorted, with "never" last.

function ns.GetTypeKeys()

    local keys = {}

    for typeID in pairs(
        FC.TYPE
    ) do

        if typeID ~= FC.TYPE.NEVER then

            table.insert(
                keys,
                typeID:lower()
            )

        end

    end

    table.sort(
        keys
    )

    table.insert(
        keys,
        "never"
    )

    return keys

end

-- "herb", "HERB" -> "HERB"; nil if not a type.

function ns.ParseTypeKey(text)

    local typeID =
        text and
        text:upper()

    if typeID and
       FC.TYPE[typeID] then

        return FC.TYPE[typeID]

    end

end

function ns.SetTypeOverride(
    itemID,
    typeID
)

    ns.FCView:SetItemOverride(
        itemID,
        typeID
    )

end

function ns.ClearTypeOverride(itemID)

    return ns.FCView:ClearItemOverride(
        itemID
    )

end

function ns.ClearAllTypeOverrides()

    return ns.FCView:ClearAllItemOverrides()

end

-- Share overrides with Mailbox Forever (on by default). Turning it off
-- keeps the current list and separates from then on. Saved by the library
-- in BankItForeverDB.ShareOverrides.

function ns.IsSharingOverrides()

    local view = ns.FCView

    return not (view and view.IsSharingOverrides) or
           view:IsSharingOverrides()

end

function ns.SetShareOverrides(share)

    local view = ns.FCView

    if view and view.SetShareOverrides then

        view:SetShareOverrides(
            share
        )

    end

end

-- For the Help page list: { key = itemID, text = "[Type] Item" }.

function ns.GetOverrideRows()

    local rows = {}

    for itemID, typeID in pairs(
        ns.db.Overrides or {}
    ) do

        table.insert(
            rows,
            {
                key = itemID,

                text =
                    "[" ..
                    ns.GetTypeName(
                        typeID
                    ) ..
                    "] " ..
                    ns.GetItemName(
                        itemID
                    ),
            }
        )

    end

    table.sort(
        rows,
        function(a, b)
            return a.text < b.text
        end
    )

    return rows

end

-- ============================================================================
-- Matchers
-- ============================================================================

local function AddToSet(
    list,
    set
)

    if list then

        for _, value in ipairs(
            list
        ) do

            set[value] = true

        end

    end

end

-- ----------------------------------------------------------------------------
-- Classify
-- ----------------------------------------------------------------------------
--
-- The library part of a match (steps 2-4 in Data.lua's header).
-- Returns match, cacheable (false only for unknown items).
--
-- ----------------------------------------------------------------------------

-- True when the item is a profession reagent that one of `professions`
-- uses in at least one recipe, and no other button of the same profession
-- claims it by subtype (powders stay on Powders, vials on Vials).

local function UsedByProfession(
    itemID,
    professions,
    siblingSubtypes
)

    if not next(professions) or
       not FC.GetItemTier or
       FC:GetItemTier(itemID) ~= FC.TIER.REAGENT then

        return false

    end

    local subtypeID =
        FC:GetItemSubtype(
            itemID
        )

    if subtypeID and
       siblingSubtypes[subtypeID] then

        return false

    end

    local uses =
        FC:GetItemUses(
            itemID
        )

    for profession in pairs(
        uses or {}
    ) do

        if professions[profession] then
            return true
        end

    end

    return false

end

local function MatchesRules(
    itemID,
    ids,
    subtypes,
    types,
    professions,
    siblingSubtypes
)

    local view = ns.FCView or FC

    local overridden =
        view:IsTypeOverridden(
            itemID
        )

    if not overridden and
       UsedByProfession(
           itemID,
           professions,
           siblingSubtypes
       ) then

        return true

    end

    if not overridden and
       ids[itemID] then

        return true

    end

    -- nil when overridden
    local subtypeID =
        view:GetItemSubtype(
            itemID
        )

    -- A subtype claims the item: types don't apply.

    if subtypeID then
        return subtypes[subtypeID] or false
    end

    local typeID =
        view:GetItemType(
            itemID
        )

    -- Unknown may only mean the client hasn't loaded the item's name yet
    -- (name rules need it), so that answer is not cached.

    if not typeID then
        return false, false
    end

    return types[typeID] or false

end

-- ----------------------------------------------------------------------------
-- Build Matcher
-- ----------------------------------------------------------------------------
--
-- Returns function(itemID) -> true/false.
--
--   category, sub  that sub-button
--   category, nil  the profession's "All" button
--   nil, nil       "All Categories"
--
-- ----------------------------------------------------------------------------

function ns.BuildMatcher(
    category,
    sub
)

    local ids         = {}
    local subtypes    = {}
    local types       = {}
    local professions = {}

    -- Subtypes claimed by the other buttons of the same profession (only
    -- for a single button; "All" buttons hold every subtype anyway).
    local siblingSubtypes = {}

    local customKeys = {}

    local categories =
        category and { category } or ns.Categories

    for _, current in ipairs(
        categories
    ) do

        if sub then

            AddToSet(
                sub.ids,
                ids
            )

            AddToSet(
                sub.subtypes,
                subtypes
            )

            AddToSet(
                sub.types,
                types
            )

            if sub.uses then
                professions[sub.uses] = true
            end

            for _, sibling in ipairs(
                current.subs
            ) do

                if sibling ~= sub then

                    AddToSet(
                        sibling.subtypes,
                        siblingSubtypes
                    )

                end

            end

            -- A subtype this button lists itself is never a sibling's.
            for _, own in ipairs(
                sub.subtypes or {}
            ) do

                siblingSubtypes[own] = nil

            end

            customKeys[#customKeys + 1] = {
                current.key,
                sub.key,
            }

        else

            for _, each in ipairs(
                current.subs
            ) do

                AddToSet(
                    each.ids,
                    ids
                )

                AddToSet(
                    each.subtypes,
                    subtypes
                )

                AddToSet(
                    each.types,
                    types
                )

                if each.uses then
                    professions[each.uses] = true
                end

            end

            AddToSet(
                current.allTypes,
                types
            )

            customKeys[#customKeys + 1] = {
                current.key,
                nil,
            }

        end

    end

    local cache = {}

    local cacheGeneration = matcherGeneration

    return function(itemID)

        if not itemID then
            return false
        end

        for _, keys in ipairs(
            customKeys
        ) do

            if CustomHas(
                keys[1],
                keys[2],
                itemID
            ) then

                return true

            end

        end

        if cacheGeneration ~= matcherGeneration then

            cache = {}

            cacheGeneration = matcherGeneration

        end

        local result = cache[itemID]

        if result == nil then

            local cacheable

            result,
            cacheable =
                MatchesRules(
                    itemID,
                    ids,
                    subtypes,
                    types,
                    professions,
                    siblingSubtypes
                )

            if cacheable ~= false then
                cache[itemID] = result
            end

        end

        return result

    end

end
