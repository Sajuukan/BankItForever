-- ============================================================================
-- Bank-it Forever
-- Core.lua
--
-- Addon startup and bank events.
--
-- Responsible for:
--   - Version, chat output (ns.Print), the open bank (ns.context)
--   - ADDON_LOADED: SavedVariables, library setup, building the panel
--   - Tracking which bank is open (character bank or guild bank)
--
-- Containers.lua has the bag / bank / guild bank helpers; Mover.lua moves
-- the items; Categories.lua decides which items a button moves.
-- ============================================================================

local addonName, ns = ...
local L = ns.L

ns.VERSION = "2.4.2-beta-1"

-- Addon logo (Media folder): see UIHelpers:CreateLogoHeader.
ns.LOGO = {

    path  = "Interface\\AddOns\\BankItForever\\Media\\Logo",

    width = 0.729,

}

-- "bank" | "guild" | nil
ns.context = nil

function ns.Print(...)

    print(
        "|cff33ff99Bank-it Forever|r:",
        ...
    )

end

-- ============================================================================
-- Bank Context
-- ============================================================================
--
-- Closing the bank stops a move in progress.
--
-- ============================================================================

local function SetContext(context)

    ns.context = context

    if not context and
       ns.IsBusy() then

        ns.StopJob(
            L["Bank closed - stopped."]
        )

    end

    if ns.OnContextChanged then
        ns.OnContextChanged(context)
    end

end

-- ============================================================================
-- Addon Loaded
-- ============================================================================

local function OnAddonLoaded()

    BankItForeverDB =
        BankItForeverDB or {}

    ns.db =
        BankItForeverDB

    -- Always the version that last loaded; the one before is kept in
    -- ns.PreviousVersion (nil on a fresh install) for upgrade steps.

    ns.PreviousVersion =
        ns.db.Version

    ns.db.Version =
        ns.VERSION

    -- "Default" is Bank-it Forever's own look (Skin.lua).

    ns.db.skin =
        ns.db.skin or "Default"

    ns.InitializeCategories()

    if ns.OnLoaded then
        ns.OnLoaded()
    end

end

-- ============================================================================
-- Events
-- ============================================================================
--
-- One frame for the whole addon, with one handler per event keyed by event
-- name. Other files add handlers with ns.SetEventHandler (Mover.lua uses
-- it for bag and bank updates).
--
-- ============================================================================

local eventFrame =
    CreateFrame(
        "Frame"
    )

local eventHandlers = {}

eventFrame:SetScript(
    "OnEvent",
    function(_, event, ...)

        local handler =
            eventHandlers[event]

        if handler then
            handler(...)
        end

    end
)

-- C_EventUtils.IsEventValid skips an event this client doesn't have
-- (RegisterEvent would throw).

function ns.SetEventHandler(
    event,
    handler
)

    eventHandlers[event] = handler

    if not C_EventUtils or
       not C_EventUtils.IsEventValid or
       C_EventUtils.IsEventValid(event) then

        eventFrame:RegisterEvent(
            event
        )

    end

end

-- ----------------------------------------------------------------------------
-- Bank Opened / Closed
-- ----------------------------------------------------------------------------

local PIT =
    Enum and
    Enum.PlayerInteractionType or
    {}

local CORE_HANDLERS = {

    ADDON_LOADED = function(loadedName)

        if loadedName == addonName then
            OnAddonLoaded()
        end

    end,

    -- Modern interaction manager

    PLAYER_INTERACTION_MANAGER_FRAME_SHOW = function(interactionType)

        if interactionType == PIT.Banker then
            SetContext("bank")
        elseif interactionType == PIT.GuildBanker then
            SetContext("guild")
        end

    end,

    PLAYER_INTERACTION_MANAGER_FRAME_HIDE = function(interactionType)

        if (interactionType == PIT.Banker and ns.context == "bank") or
           (interactionType == PIT.GuildBanker and ns.context == "guild") then

            SetContext(nil)

        end

    end,

    -- Older bank events

    BANKFRAME_OPENED = function()

        SetContext("bank")

    end,

    BANKFRAME_CLOSED = function()

        if ns.context == "bank" then
            SetContext(nil)
        end

    end,

    GUILDBANKFRAME_OPENED = function()

        SetContext("guild")

    end,

    GUILDBANKFRAME_CLOSED = function()

        if ns.context == "guild" then
            SetContext(nil)
        end

    end,

    -- Combat stops a move in progress.

    PLAYER_REGEN_DISABLED = function()

        if ns.IsBusy() then

            ns.StopJob(
                L["Entered combat - stopped."]
            )

        end

    end,

}

for event, handler in pairs(
    CORE_HANDLERS
) do

    ns.SetEventHandler(
        event,
        handler
    )

end
