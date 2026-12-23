-- ============================================================================
-- Bank-it Forever
-- Containers.lua
--
-- Bags, character bank and guild bank: which containers exist, what is in
-- them, whether an item fits, and how many matching items they hold.
--
-- Public (ns):    BagContainers, BankContainers, CountIn, CountInGuildTab
-- For Mover.lua:  ns.Containers (slot, room and guild bank helpers)
-- ============================================================================

local addonName, ns = ...

local C_Container = C_Container

local GUILD_SLOTS =
    MAX_GUILDBANK_SLOTS_PER_TAB or 98

local Containers = {}

ns.Containers = Containers

Containers.GUILD_SLOTS = GUILD_SLOTS

-- ============================================================================
-- Item Helpers
-- ============================================================================

-- The global GetItemInfo is removed on WoW Forever; C_Item returns the
-- same values (nil until the client has the item cached).
local GetItemInfo =
    C_Item.GetItemInfo

local function MaxStack(itemID)

    if C_Item and
       C_Item.GetItemMaxStackSizeByID then

        local stackSize =
            C_Item.GetItemMaxStackSizeByID(
                itemID
            )

        if stackSize then
            return stackSize
        end

    end

    return select(
        8,
        GetItemInfo(itemID)
    ) or 1

end

local function IsCraftingReagent(itemID)

    return select(
        17,
        GetItemInfo(itemID)
    ) and true or false

end

-- ============================================================================
-- Slots
-- ============================================================================

function Containers.NumSlots(bag)

    local ok, count =
        pcall(
            C_Container.GetContainerNumSlots,
            bag
        )

    return (ok and count) or 0

end

function Containers.SlotInfo(
    bag,
    slot
)

    return C_Container.GetContainerItemInfo(
        bag,
        slot
    )

end

local NumSlots = Containers.NumSlots
local SlotInfo = Containers.SlotInfo

-- ============================================================================
-- Container Lists
-- ============================================================================

local BI =
    Enum and
    Enum.BagIndex or
    {}

local REAGENT_BAG =
    BI.ReagentBag or 5

local REAGENT_BANK =
    BI.Reagentbank or
    BI.ReagentBank or
    -3

local function IsReagentOnly(bag)

    return bag == REAGENT_BAG or
           bag == REAGENT_BANK

end

-- Backpack + 4 bags + reagent bag (bag 5)

function ns.BagContainers()

    local list = {}

    local last =
        math.max(
            NUM_TOTAL_EQUIPPED_BAG_SLOTS or 0,
            REAGENT_BAG,
            4
        )

    for bag = 0, last do

        if NumSlots(bag) > 0 then
            list[#list + 1] = bag
        end

    end

    return list

end

-- Character bank containers (handles both tabbed and classic bank layouts)

function ns.BankContainers()

    local list = {}
    local seen = {}

    local function Add(bag)

        if bag and
           not seen[bag] and
           NumSlots(bag) > 0 then

            seen[bag] = true

            list[#list + 1] = bag

        end

    end

    Add(BI.Bank)

    for index = 1, 12 do
        Add(BI["CharacterBankTab_" .. index])
    end

    for index = 1, 12 do
        Add(BI["BankBag_" .. index])
    end

    Add(REAGENT_BANK)

    if #list == 0 then

        -- Classic main bank, then its bank bags

        Add(-1)

        local first =
            (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4) + 1

        for bag = first, first + (NUM_BANKBAGSLOTS or 7) - 1 do
            Add(bag)
        end

    end

    return list

end

-- ============================================================================
-- Room and Counts
-- ============================================================================

-- True if itemID fits in containers (an empty slot, or a stack with room).
-- Reagent-only bags take crafting reagents only.

function Containers.HasRoom(
    containers,
    itemID
)

    local maxStack =
        MaxStack(itemID)

    local isReagent

    for _, bag in ipairs(
        containers
    ) do

        local usable = true

        if IsReagentOnly(bag) then

            if isReagent == nil then
                isReagent = IsCraftingReagent(itemID)
            end

            usable = isReagent

        end

        if usable then

            for slot = 1, NumSlots(bag) do

                local info =
                    SlotInfo(
                        bag,
                        slot
                    )

                if not info then
                    return true
                end

                if info.itemID == itemID and
                   maxStack > 1 and
                   (info.stackCount or 0) < maxStack then

                    return true

                end

            end

        end

    end

    return false

end

function ns.CountIn(
    containers,
    matcher
)

    local count = 0

    for _, bag in ipairs(
        containers
    ) do

        for slot = 1, NumSlots(bag) do

            local info =
                SlotInfo(
                    bag,
                    slot
                )

            if info and
               matcher(info.itemID) then

                count = count + (info.stackCount or 1)

            end

        end

    end

    return count

end

-- ============================================================================
-- Guild Bank
-- ============================================================================

function Containers.GuildTab()

    return GetCurrentGuildBankTab and
           GetCurrentGuildBankTab() or
           1

end

function Containers.GuildSlotItemID(
    tab,
    slot
)

    return ns.ItemIDFromLink(
        GetGuildBankItemLink(
            tab,
            slot
        )
    )

end

local GuildTab        = Containers.GuildTab
local GuildSlotItemID = Containers.GuildSlotItemID

-- Returns isViewable, canDeposit, remainingWithdrawals (-1 = unlimited).

function Containers.GuildTabRights(tab)

    if not GetGuildBankTabInfo then
        return true, true, -1
    end

    local ok, _, _,
          isViewable,
          canDeposit,
          _,
          remaining =
        pcall(
            GetGuildBankTabInfo,
            tab
        )

    if not ok then
        return true, true, -1
    end

    return isViewable,
           canDeposit,
           remaining

end

-- A slot on tab that can take count of itemID: a stack with room first,
-- otherwise the first empty slot. nil when the tab is full.

function Containers.GuildFindDest(
    tab,
    itemID,
    count
)

    local maxStack =
        MaxStack(itemID)

    local empty

    for slot = 1, GUILD_SLOTS do

        local texture,
              slotCount,
              locked =
            GetGuildBankItemInfo(
                tab,
                slot
            )

        if not texture then

            empty = empty or slot

        elseif not locked and
               maxStack > 1 and
               (slotCount + count) <= maxStack and
               GuildSlotItemID(tab, slot) == itemID then

            return slot

        end

    end

    return empty

end

function ns.CountInGuildTab(matcher)

    local tab = GuildTab()

    local count = 0

    for slot = 1, GUILD_SLOTS do

        local texture,
              slotCount =
            GetGuildBankItemInfo(
                tab,
                slot
            )

        if texture and
           matcher(GuildSlotItemID(tab, slot)) then

            count = count + (slotCount or 1)

        end

    end

    return count

end
