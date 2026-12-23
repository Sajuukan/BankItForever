-- ============================================================================
-- Bank-it Forever
-- OptionsCategory.lua
--
-- Registers Bank-it Forever in the game's Options > AddOns section:
--
--   Bank-it Forever              (about, how to use, panel settings)
--     Style                      (skin, when SkinItForever is installed)
--     Help & Overrides           (shared overrides + added items)
--
-- Page contents are built the first time each page is shown, after
-- SavedVariables have loaded.
--
-- Uses the Settings API (Options > AddOns). The old Interface Options API
-- is removed on WoW Forever, so there is no fallback; if Settings is
-- missing, ns.Options:Open() returns false.
--
-- ============================================================================

local addonName, ns = ...
local L = ns.L

ns.Options = {}

local ADDON_TITLE = "Bank-it Forever"
local STYLE_TITLE = L["Style"]
local HELP_TITLE  = L["Help & Overrides"]

-- ============================================================================
-- Page Frames
-- ============================================================================

local function CreatePage(
    name,
    onFirstShow,
    refresh
)

    local page =
        CreateFrame(
            "Frame",
            name
        )

    page:Hide()

    page:SetScript(
        "OnShow",
        function(self)

            onFirstShow(
                self
            )

            refresh()

        end
    )

    return page

end

local settingsPage =
    CreatePage(
        "BankItForeverOptionsSettings",
        ns.BuildEmbeddedSettings,
        ns.RefreshSettingsPanel
    )

local stylePage =
    CreatePage(
        "BankItForeverOptionsStyle",
        ns.BuildEmbeddedStyle,
        ns.RefreshStylePanel
    )

local helpPage =
    CreatePage(
        "BankItForeverOptionsHelp",
        ns.BuildEmbeddedHelp,
        ns.RefreshHelpPanel
    )

-- ============================================================================
-- Registration
-- ============================================================================

local openers = nil

local function RegisterModernSettings()

    local category =
        Settings.RegisterCanvasLayoutCategory(
            settingsPage,
            ADDON_TITLE
        )

    -- Style is registered first so it is listed before Help & Overrides.

    local styleCategory =
        Settings.RegisterCanvasLayoutSubcategory(
            category,
            stylePage,
            STYLE_TITLE
        )

    local helpCategory =
        Settings.RegisterCanvasLayoutSubcategory(
            category,
            helpPage,
            HELP_TITLE
        )

    Settings.RegisterAddOnCategory(
        category
    )

    openers = {

        settings = function()
            Settings.OpenToCategory(
                category:GetID()
            )
        end,

        style = function()
            Settings.OpenToCategory(
                styleCategory:GetID()
            )
        end,

        help = function()
            Settings.OpenToCategory(
                helpCategory:GetID()
            )
        end,

    }

end

if Settings and
   Settings.RegisterCanvasLayoutCategory and
   Settings.RegisterCanvasLayoutSubcategory and
   Settings.RegisterAddOnCategory and
   Settings.OpenToCategory then

    RegisterModernSettings()

end

-- ============================================================================
-- Public API
-- ============================================================================

-- which: "settings" or "help". Returns true if the Options page opened.

function ns.Options:Open(
    which
)

    if not openers or
       not openers[which] then

        return false

    end

    openers[which]()

    return true

end
