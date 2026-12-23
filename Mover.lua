-- ============================================================================
-- Bank-it Forever
-- Mover.lua
--
-- Moves matching items between bags and bank, one stack at a time so the
-- server can keep up.
--
-- Event-driven: after each move the mover waits for the game to report the
-- result (bag, bank, guild bank or item-lock events), then makes the next
-- move after a short pause. If no event arrives, a fallback timer moves on
-- anyway, so a lost event can't stall a job.
--
-- Public (ns): StartJob(mode, matcher, label), StopJob(reason), IsBusy()
--   mode: "deposit" (bags -> bank) or "withdraw" (bank -> bags)
--
-- Calls ns.OnJobChanged() (UI.lua) when a job starts or ends.
-- ============================================================================

local addonName, ns = ...
local L = ns.L

local Print = ns.Print

local C_Container = C_Container

local Containers = ns.Containers

local NumSlots        = Containers.NumSlots
local SlotInfo        = Containers.SlotInfo
local HasRoom         = Containers.HasRoom
local GuildTab        = Containers.GuildTab
local GuildSlotItemID = Containers.GuildSlotItemID
local GuildTabRights  = Containers.GuildTabRights
local GuildFindDest   = Containers.GuildFindDest

local GUILD_SLOTS = Containers.GUILD_SLOTS

-- Pause after the game reports a move, before the next one (seconds).
local INTERVAL = {

    bank  = 0.08,
    guild = 0.4,

}

-- Move on anyway if no event arrives within this many seconds.
local FALLBACK = {

    bank  = 1,
    guild = 2,

}

-- Give up waiting for locked items after this many seconds.
local MAX_WAIT_SECONDS = {

    bank  = 4,
    guild = 16,

}

-- Tries per slot before skipping it.
local MAX_ATTEMPTS = 3

local job

-- ============================================================================
-- Move Primitives
-- ============================================================================

local function UseToBank(
    bag,
    slot
)

    local bankType =
        Enum and
        Enum.BankType and
        Enum.BankType.Character

    if bankType then

        local ok =
            pcall(
                C_Container.UseContainerItem,
                bag,
                slot,
                nil,
                bankType
            )

        if ok then
            return
        end

    end

    C_Container.UseContainerItem(
        bag,
        slot
    )

end

local function UseToBags(
    bag,
    slot
)

    C_Container.UseContainerItem(
        bag,
        slot
    )

end

-- ============================================================================
-- Job State
-- ============================================================================

function ns.IsBusy()

    return job ~= nil

end

-- ----------------------------------------------------------------------------
-- Finish
-- ----------------------------------------------------------------------------
--
-- Ends the job and reports how many items moved. reason (optional) is
-- printed first; if nothing moved, the count line is skipped.
--
-- ----------------------------------------------------------------------------

local function Finish(reason)

    if not job then
        return
    end

    local finished = job

    job = nil

    local after =
        ns.CountIn(
            ns.BagContainers(),
            finished.matcher
        )

    local moved =
        math.abs(after - finished.bagsBefore)

    local guild =
        (finished.context == "guild")

    if reason then
        Print(reason)
    end

    if reason and
       moved == 0 then

        if ns.OnJobChanged then
            ns.OnJobChanged()
        end

        return

    end

    local doneText

    if finished.mode == "deposit" then

        doneText =
            guild and L["Deposited %d item(s) [%s] into guild bank."] or
            L["Deposited %d item(s) [%s] into bank."]

    else

        doneText =
            guild and L["Withdrew %d item(s) [%s] from guild bank."] or
            L["Withdrew %d item(s) [%s] from bank."]

    end

    Print(
        string.format(
            doneText,
            moved,
            finished.label
        )
    )

    if finished.noRoom then

        if finished.mode == "deposit" then

            Print(
                guild and L["Some items didn't fit - the guild bank is full."] or
                L["Some items didn't fit - the bank is full."]
            )

        else

            Print(
                L["Some items didn't fit - your bags are full."]
            )

        end

    end

    if ns.OnJobChanged then
        ns.OnJobChanged()
    end

end

ns.StopJob = Finish

-- ----------------------------------------------------------------------------
-- Attempts
-- ----------------------------------------------------------------------------
--
-- Counts a try on a slot. Returns false (and skips the slot from now on)
-- after MAX_ATTEMPTS.
--
-- ----------------------------------------------------------------------------

local function TryAttempt(key)

    job.attempts[key] =
        (job.attempts[key] or 0) + 1

    if job.attempts[key] > MAX_ATTEMPTS then

        job.skip[key] = true

        return false

    end

    return true

end

-- ============================================================================
-- Steps
-- ============================================================================
--
-- Each step tries one move. Returns "moved", "wait" (items still locked),
-- "done" (the step finished the job) or nil (nothing left).
--
-- ============================================================================

local function StepBank()

    local pending = false

    local fromList,
          toList

    if job.mode == "deposit" then

        fromList = ns.BagContainers()
        toList   = ns.BankContainers()

    else

        fromList = ns.BankContainers()
        toList   = ns.BagContainers()

    end

    for _, bag in ipairs(
        fromList
    ) do

        for slot = 1, NumSlots(bag) do

            local key = bag .. ":" .. slot

            if not job.skip[key] then

                local info =
                    SlotInfo(
                        bag,
                        slot
                    )

                if info and
                   job.matcher(info.itemID) then

                    if info.isLocked then

                        pending = true

                    elseif not HasRoom(toList, info.itemID) then

                        job.skip[key] = true

                        job.noRoom = true

                    elseif TryAttempt(key) then

                        if job.mode == "deposit" then

                            UseToBank(
                                bag,
                                slot
                            )

                        else

                            UseToBags(
                                bag,
                                slot
                            )

                        end

                        return "moved"

                    end

                end

            end

        end

    end

    return pending and "wait" or nil

end

-- ----------------------------------------------------------------------------
-- Guild Deposit
-- ----------------------------------------------------------------------------
--
-- Soulbound items are skipped. If the item is still on the cursor after
-- the drop, the slot is skipped.
--
-- ----------------------------------------------------------------------------

local function StepGuildDeposit(tab)

    local pending = false

    for _, bag in ipairs(
        ns.BagContainers()
    ) do

        for slot = 1, NumSlots(bag) do

            local key = bag .. ":" .. slot

            if not job.skip[key] then

                local info =
                    SlotInfo(
                        bag,
                        slot
                    )

                if info and
                   job.matcher(info.itemID) then

                    if info.isBound then

                        job.skip[key] = true

                    elseif info.isLocked then

                        pending = true

                    else

                        local dest =
                            GuildFindDest(
                                tab,
                                info.itemID,
                                info.stackCount or 1
                            )

                        if not dest then

                            job.skip[key] = true

                            job.noRoom = true

                        elseif TryAttempt(key) then

                            C_Container.PickupContainerItem(
                                bag,
                                slot
                            )

                            PickupGuildBankItem(
                                tab,
                                dest
                            )

                            if CursorHasItem() then

                                ClearCursor()

                                job.skip[key] = true

                            end

                            return "moved"

                        end

                    end

                end

            end

        end

    end

    return pending and "wait" or nil

end

-- ----------------------------------------------------------------------------
-- Guild Withdraw
-- ----------------------------------------------------------------------------

local function StepGuildWithdraw(tab)

    local pending = false

    local bags =
        ns.BagContainers()

    for slot = 1, GUILD_SLOTS do

        local key = "g" .. tab .. ":" .. slot

        if not job.skip[key] then

            local texture, _,
                  locked =
                GetGuildBankItemInfo(
                    tab,
                    slot
                )

            if texture then

                local itemID =
                    GuildSlotItemID(
                        tab,
                        slot
                    )

                if itemID and
                   job.matcher(itemID) then

                    if locked then

                        pending = true

                    elseif not HasRoom(bags, itemID) then

                        job.skip[key] = true

                        job.noRoom = true

                    elseif TryAttempt(key) then

                        AutoStoreGuildBankItem(
                            tab,
                            slot
                        )

                        return "moved"

                    end

                end

            end

        end

    end

    return pending and "wait" or nil

end

-- ----------------------------------------------------------------------------
-- Guild Step (checks tab rights first)
-- ----------------------------------------------------------------------------

local function StepGuild()

    local tab = GuildTab()

    local viewable,
          canDeposit,
          remaining =
        GuildTabRights(tab)

    if not viewable then

        Finish(
            L["You can't view this guild bank tab."]
        )

        return "done"

    end

    if job.mode == "deposit" then

        if not canDeposit then

            Finish(
                L["You don't have deposit rights on this guild bank tab."]
            )

            return "done"

        end

        return StepGuildDeposit(tab)

    end

    if remaining == 0 then

        Finish(
            L["No guild bank withdrawals remaining today for this tab."]
        )

        return "done"

    end

    return StepGuildWithdraw(tab)

end

-- ============================================================================
-- Scheduling
-- ============================================================================
--
-- ScheduleStep runs the next step after a delay. Scheduling again replaces
-- the pending step (each one carries a token), and a step scheduled for a
-- job that has ended does nothing.
--
-- ============================================================================

local RunStep

local function ScheduleStep(delay)

    if not job then
        return
    end

    job.token = job.token + 1

    local current = job
    local token   = job.token

    C_Timer.After(
        delay,
        function()

            if job == current and
               job.token == token then

                RunStep()

            end

        end
    )

end

-- Wait for a bag / bank event (or the fallback timer) before the next step.

local function AwaitEvent()

    job.awaiting = true

    ScheduleStep(
        FALLBACK[job.context]
    )

end

-- ----------------------------------------------------------------------------
-- Run Step
-- ----------------------------------------------------------------------------

RunStep = function()

    if not job then
        return
    end

    job.awaiting = false

    if ns.context ~= job.context then

        Finish(
            L["Bank closed - stopped."]
        )

        return

    end

    if InCombatLockdown() then

        Finish(
            L["Entered combat - stopped."]
        )

        return

    end

    -- Something on the cursor; wait for it to clear.

    if GetCursorInfo() then

        AwaitEvent()

        return

    end

    local result =
        (job.context == "guild") and
        StepGuild() or
        StepBank()

    -- Finished inside the step.

    if not job then
        return
    end

    if result == "moved" then

        job.waitStarted = nil

        AwaitEvent()

    elseif result == "wait" then

        local now = GetTime()

        job.waitStarted =
            job.waitStarted or now

        if now - job.waitStarted > MAX_WAIT_SECONDS[job.context] then

            Finish()

            return

        end

        AwaitEvent()

    else

        Finish()

    end

end

-- ----------------------------------------------------------------------------
-- Move Events
-- ----------------------------------------------------------------------------
--
-- Any of these while a job is waiting means the last move (or a lock or
-- the cursor) changed: make the next move after the short pause.
--
-- ----------------------------------------------------------------------------

local function OnMoveEvent()

    if job and
       job.awaiting then

        job.awaiting = false

        ScheduleStep(
            INTERVAL[job.context]
        )

    end

end

local MOVE_EVENTS = {

    "BAG_UPDATE_DELAYED",
    "ITEM_LOCK_CHANGED",
    "PLAYERBANKSLOTS_CHANGED",
    "GUILDBANKBAGSLOTS_CHANGED",
    "GUILDBANK_ITEM_LOCK_CHANGED",
    "CURSOR_CHANGED",

}

for _, event in ipairs(
    MOVE_EVENTS
) do

    ns.SetEventHandler(
        event,
        OnMoveEvent
    )

end

-- ============================================================================
-- Start
-- ============================================================================

function ns.StartJob(
    mode,
    matcher,
    label
)

    if job then

        Print(
            L["Already moving items. Click Stop or type /bif stop."]
        )

        return

    end

    if not ns.context then

        Print(
            L["Open your bank or guild bank first."]
        )

        return

    end

    if InCombatLockdown() then

        Print(
            L["Can't move items in combat."]
        )

        return

    end

    job = {

        mode     = mode,
        matcher  = matcher,
        label    = label or L["items"],
        context  = ns.context,

        skip     = {},
        attempts = {},
        token    = 0,
        awaiting = false,

        bagsBefore =
            ns.CountIn(
                ns.BagContainers(),
                matcher
            ),

    }

    ScheduleStep(
        INTERVAL[job.context]
    )

    if ns.OnJobChanged then
        ns.OnJobChanged()
    end

end
