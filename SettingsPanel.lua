-- ============================================================================
-- Bank-it Forever
-- SettingsPanel.lua
--
-- Settings page (Options > AddOns > Bank-it Forever):
--   - What the addon is and how to use it
--   - Show the panel with the bank (checkbox)
--   - Panel scale (slider)
--   - Reset panel position, open Help & Overrides
--   - Category order (Customize... opens CategoryOrder.lua's window)
--
-- Changes apply at once (no Save button).
-- ============================================================================

local addonName, ns = ...
local L = ns.L

local Print = ns.Print

ns.SettingsPanel = nil

-- ============================================================================
-- Layout and Text
-- ============================================================================

local TEXT_X     = 25
local TEXT_WIDTH = 540

local ABOUT_TEXT  = L["SETTINGS_ABOUT"]
local HOW_TO_TEXT = L["SETTINGS_HOW_TO"]

-- ============================================================================
-- Refresh
-- ============================================================================

function ns.RefreshSettingsPanel()

    local frame =
        ns.SettingsPanel

    if not frame then
        return
    end

    frame.ShowCheckbox:SetChecked(
        not ns.db.hidden
    )

    frame.AdvancedCheckbox:SetChecked(
        ns.db.advancedMode == true
    )

    frame.ScaleSlider:SetDisplayValue(
        ns.db.scale or 1
    )

    if frame.OrderText then

        frame.OrderText:SetText(
            L["Order:"] .. " " .. ns.CategoryOrderModeText(
                ns.GetCategoryOrderMode()
            )
        )

    end

end

-- ============================================================================
-- Text Block
-- ============================================================================

local function CreateText(
    frame,
    text,
    fontObject,
    anchor,
    offsetY
)

    local fontString =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            fontObject
        )

    if anchor then

        fontString:SetPoint(
            "TOPLEFT",
            anchor,
            "BOTTOMLEFT",
            0,
            offsetY
        )

    else

        fontString:SetPoint(
            "TOPLEFT",
            frame,
            "TOPLEFT",
            TEXT_X,
            offsetY
        )

    end

    fontString:SetWidth(
        TEXT_WIDTH
    )

    fontString:SetJustifyH(
        "LEFT"
    )

    fontString:SetText(
        text
    )

    return fontString

end

-- ============================================================================
-- Panel Options
-- ============================================================================

local function CreatePanelOptions(
    frame,
    anchor
)

    local header =
        CreateText(
            frame,
            L["Panel"],
            "GameFontNormalLarge",
            anchor,
            -20
        )

    -- -----------------------------------------------------------------------
    -- Show With Bank
    -- -----------------------------------------------------------------------

    local checkbox =
        ns.UIHelpers:CreateCheckbox(
            frame,
            L["Show the panel when the bank or guild bank opens"],
            L["Unchecked: open it yourself with /bif."],
            function(checked)

                ns.SetShowWithBank(
                    checked
                )

            end
        )

    checkbox:SetPoint(
        "TOPLEFT",
        header,
        "BOTTOMLEFT",
        -4,
        -8
    )

    frame.ShowCheckbox =
        checkbox

    -- -----------------------------------------------------------------------
    -- Advanced Mode
    -- -----------------------------------------------------------------------

    local advanced =
        ns.UIHelpers:CreateCheckbox(
            frame,
            L["Advanced mode: choose which items to move"],
            L["Clicking a material button (Cloth, Bolts, Reagents ...) opens a list of the matching items you have. Tick the ones to move: left-click to put in, right-click to take out. All Categories and each profession's All button still move everything."],
            function(checked)

                ns.SetAdvancedMode(
                    checked
                )

            end
        )

    advanced:SetPoint(
        "TOPLEFT",
        checkbox,
        "BOTTOMLEFT",
        0,
        -4
    )

    frame.AdvancedCheckbox =
        advanced

    -- -----------------------------------------------------------------------
    -- Scale
    -- -----------------------------------------------------------------------

    local slider =
        ns.UIHelpers:CreateSlider(
            frame,
            L["Panel Scale"],
            250,
            {
                minValue = 0.5,
                maxValue = 2,
                step     = 0.05,
                format   = "%.2f",
                onChange = function(value)

                    ns.SetPanelScale(
                        value
                    )

                end,
            }
        )

    slider:SetPoint(
        "TOPLEFT",
        advanced,
        "BOTTOMLEFT",
        4,
        -28
    )

    frame.ScaleSlider =
        slider

    -- -----------------------------------------------------------------------
    -- Buttons
    -- -----------------------------------------------------------------------

    local reset =
        ns.UIHelpers:CreateButton(
            frame,
            150,
            24,
            L["Reset Position"]
        )

    reset:SetPoint(
        "TOPLEFT",
        slider,
        "BOTTOMLEFT",
        0,
        -24
    )

    reset:SetScript(
        "OnClick",
        function()

            ns.ResetPanelPosition()

            Print(L["Position reset."])

        end
    )

    local help =
        ns.UIHelpers:CreateButton(
            frame,
            150,
            24,
            L["Help & Overrides"]
        )

    help:SetPoint(
        "LEFT",
        reset,
        "RIGHT",
        10,
        0
    )

    help:SetScript(
        "OnClick",
        function()

            ns.ShowHelpPanel()

        end
    )

    return reset

end

-- ============================================================================
-- Category Order
-- ============================================================================
--
-- Shows the order in use; Customize... opens the window to change it
-- (CategoryOrder.lua).
--
-- ============================================================================

local function CreateOrderOptions(
    frame,
    anchor
)

    local header =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormalLarge"
        )

    header:SetPoint(
        "TOPLEFT",
        anchor,
        "BOTTOMLEFT",
        0,
        -28
    )

    header:SetText(
        L["Category Order"]
    )

    local current =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    current:SetPoint(
        "TOPLEFT",
        header,
        "BOTTOMLEFT",
        0,
        -10
    )

    frame.OrderText =
        current

    current:SetText(
        L["Order:"] .. " " .. ns.CategoryOrderModeText(
            ns.GetCategoryOrderMode()
        )
    )

    local customize =
        ns.UIHelpers:CreateButton(
            frame,
            150,
            24,
            L["Customize..."]
        )

    customize:SetPoint(
        "TOPLEFT",
        current,
        "BOTTOMLEFT",
        0,
        -10
    )

    customize:SetScript(
        "OnClick",
        function()

            ns.ShowCategoryOrderWindow()

        end
    )

end

-- ============================================================================
-- Build Settings Window
-- ============================================================================
--
-- Built inside the game's Options > AddOns page (the Options window
-- handles closing).
--
-- ============================================================================

local function BuildSettingsWindow(frame)

    ns.UIHelpers:CreateLogoHeader(
        frame,
        ns.LOGO,
        -20
    )

    local about =
        CreateText(
            frame,
            ABOUT_TEXT,
            "GameFontHighlight",
            nil,
            -52
        )

    local howTo =
        CreateText(
            frame,
            HOW_TO_TEXT,
            "GameFontHighlight",
            about,
            -14
        )

    local lastRow =
        CreatePanelOptions(
            frame,
            howTo
        )

    CreateOrderOptions(
        frame,
        lastRow
    )

end

-- ============================================================================
-- Embedded Settings (Options > AddOns > Bank-it Forever)
-- ============================================================================
--
-- Called by OptionsCategory.lua the first time the page is shown.
--
-- ============================================================================

function ns.BuildEmbeddedSettings(frame)

    if frame.isBuilt then
        return
    end

    BuildSettingsWindow(
        frame
    )

    frame.isBuilt = true

    ns.SettingsPanel =
        frame

end

-- ============================================================================
-- Show Settings Panel
-- ============================================================================
--
-- Opens the Options > AddOns page. WoW Forever always has the Settings
-- panel; the message is only for a client without it.
--
-- ============================================================================

function ns.ShowSettingsPanel()

    if not ns.Options:Open(
        "settings"
    ) then

        Print(
            L["The options pages need the game's Settings panel, which this client doesn't have."]
        )

    end

end
