-- ============================================================================
-- Bank-it Forever
-- HelpPanel.lua
--
-- Help & Overrides page (Options > AddOns > Bank-it Forever > Help &
-- Overrides).
--
-- Responsible for:
--   - Explaining overrides and added items
--   - Left half:  shared item overrides (click to remove, Clear All)
--   - Right half: items added to buttons (click to remove)
--
-- ============================================================================

local addonName, ns = ...
local L = ns.L

local Print = ns.Print

ns.HelpPanel = nil

-- ============================================================================
-- Layout and Text
-- ============================================================================

local COLUMN_LEFT  = 20    -- x of the left half
local COLUMN_GAP   = 290   -- left half to right half
local LIST_WIDTH   = 250
local LIST_HEIGHT  = 160

local HELP_TEXT = L["HELP_TEXT"]

-- ============================================================================
-- Row Click Actions
-- ============================================================================

local function RemoveOverride(
    itemID,
    text
)

    -- The library's data-changed callback refreshes this page.

    ns.ClearTypeOverride(
        itemID
    )

    Print(
        string.format(
            L["Override removed: %s"],
            tostring(text)
        )
    )

end

-- key: "CATEGORY|SUB|itemID"

local function RemoveAddedItem(
    key,
    text
)

    local categoryKey,
          subKey,
          itemID =
        key:match("^([^|]+)|([^|]+)|(%d+)$")

    if not itemID then
        return
    end

    ns.RemoveCustomItem(
        categoryKey,
        subKey,
        tonumber(itemID)
    )

    Print(
        string.format(
            L["Removed: %s"],
            tostring(text)
        )
    )

end

-- ============================================================================
-- Clear All Button
-- ============================================================================
--
-- Two clicks to confirm: the first click changes the label, the second
-- clears. Closing the page resets it.
--
-- ============================================================================

local CLEAR_ALL_TEXT = L["Clear All Overrides"]
local CLEAR_CONFIRM  = L["Click again to confirm"]

local function CreateClearAllButton(
    frame,
    anchor
)

    local button =
        ns.UIHelpers:CreateButton(
            frame,
            170,
            24,
            CLEAR_ALL_TEXT
        )

    button:SetPoint(
        "TOPLEFT",
        anchor,
        "BOTTOMLEFT",
        0,
        -12
    )

    button:SetScript(
        "OnClick",
        function(self)

            if self:GetText() ~= CLEAR_CONFIRM then

                self:SetText(
                    CLEAR_CONFIRM
                )

                return

            end

            local count =
                ns.ClearAllTypeOverrides()

            Print(
                string.format(
                    L["%d override(s) removed (Bank-it and Mailbox Forever)."],
                    count
                )
            )

            self:SetText(
                CLEAR_ALL_TEXT
            )

        end
    )

    frame:HookScript(
        "OnHide",
        function()

            button:SetText(
                CLEAR_ALL_TEXT
            )

        end
    )

    return button

end

-- ============================================================================
-- Column
-- ============================================================================
--
-- Title, scroll list and a hint line under the list.
--
-- ============================================================================

local function CreateColumn(
    frame,
    title,
    titleAnchor,
    titleRelativePoint,
    titleX,
    titleY,
    listName,
    listOptions,
    hintText
)

    local titleText =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    titleText:SetPoint(
        "TOPLEFT",
        titleAnchor,
        titleRelativePoint,
        titleX,
        titleY
    )

    titleText:SetText(
        title
    )

    local list =
        ns.UIHelpers:CreateScrollList(
            frame,
            listName,
            LIST_WIDTH,
            LIST_HEIGHT,
            listOptions
        )

    list:SetPoint(
        "TOPLEFT",
        titleText,
        "BOTTOMLEFT",
        0,
        -6
    )

    local hint =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontDisableSmall"
        )

    hint:SetPoint(
        "TOPLEFT",
        list,
        "BOTTOMLEFT",
        0,
        -6
    )

    hint:SetWidth(
        LIST_WIDTH
    )

    hint:SetJustifyH(
        "LEFT"
    )

    hint:SetText(
        hintText
    )

    return titleText, list, hint

end

-- ============================================================================
-- Report A Problem
-- ============================================================================
--
-- A small window holding the GitHub Issues address, selected and ready to
-- copy (links can't be clicked in game). Typing doesn't change it. Its own
-- window, not a StaticPopup: writing to Blizzard's popup table taints it.
--
-- ============================================================================

local ISSUES_URL =
    "https://github.com/Sajuukan/BankItForever/issues"

local REPORT_DIALOG_NAME =
    "BankItForeverReportDialog"

local reportDialog

local function BuildReportDialog()

    local dialog =
        CreateFrame(
            "Frame",
            REPORT_DIALOG_NAME,
            UIParent,
            "BackdropTemplate"
        )

    dialog:SetSize(
        420,
        118
    )

    dialog:SetPoint(
        "CENTER",
        UIParent,
        "CENTER",
        0,
        120
    )

    dialog:SetFrameStrata(
        "FULLSCREEN_DIALOG"
    )

    dialog:SetToplevel(
        true
    )

    dialog:EnableMouse(
        true
    )

    dialog:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile     = true,
        tileSize = 32,
        edgeSize = 32,
        insets   = { left = 11, right = 12, top = 12, bottom = 11 },
    })

    dialog:Hide()

    table.insert(
        UISpecialFrames,
        REPORT_DIALOG_NAME
    )

    local title =
        dialog:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    title:SetPoint(
        "TOP",
        dialog,
        "TOP",
        0,
        -18
    )

    title:SetText(
        L["Report a problem"]
    )

    local hint =
        dialog:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    hint:SetPoint(
        "TOP",
        title,
        "BOTTOM",
        0,
        -6
    )

    hint:SetText(
        L["Press Ctrl+C to copy, then paste it into your browser."]
    )

    local box =
        CreateFrame(
            "EditBox",
            nil,
            dialog,
            "InputBoxTemplate"
        )

    box:SetSize(
        360,
        22
    )

    box:SetPoint(
        "TOP",
        hint,
        "BOTTOM",
        0,
        -10
    )

    box:SetAutoFocus(
        false
    )

    box:SetFontObject(
        "GameFontHighlightSmall"
    )

    box:SetScript(
        "OnTextChanged",
        function(self, userInput)

            if userInput then

                self:SetText(
                    ISSUES_URL
                )

                self:HighlightText()

            end

        end
    )

    box:SetScript(
        "OnEditFocusGained",
        function(self)

            self:HighlightText()

        end
    )

    box:SetScript(
        "OnEscapePressed",
        function()

            dialog:Hide()

        end
    )

    box:SetScript(
        "OnEnterPressed",
        function()

            dialog:Hide()

        end
    )

    local close =
        CreateFrame(
            "Button",
            nil,
            dialog,
            "UIPanelCloseButton"
        )

    close:SetPoint(
        "TOPRIGHT",
        dialog,
        "TOPRIGHT",
        -4,
        -4
    )

    dialog:SetScript(
        "OnShow",
        function()

            box:SetText(
                ISSUES_URL
            )

            box:SetCursorPosition(
                0
            )

            box:SetFocus()

            box:HighlightText()

        end
    )

    dialog.box =
        box

    return dialog

end

function ns.ShowReportProblem()

    reportDialog =
        reportDialog or
        BuildReportDialog()

    reportDialog:Show()

end

-- The button at the top right of the Help page, beside the logo.
local function CreateReportButton(
    frame
)

    local button =
        ns.UIHelpers:CreateButton(
            frame,
            130,
            22,
            L["Report a problem"]
        )

    button:SetPoint(
        "TOPRIGHT",
        frame,
        "TOPRIGHT",
        -12,
        -9
    )

    button:SetScript(
        "OnClick",
        function()

            ns.ShowReportProblem()

        end
    )

    return button

end

-- ============================================================================
-- Build Help Window
-- ============================================================================
--
-- Built inside the game's Options > AddOns page (the Options window
-- handles closing).
--
-- ============================================================================

local function BuildHelpWindow(frame)

    ns.UIHelpers:CreateLogoHeader(
        frame,
        ns.LOGO,
        -20,
        "- " .. L["Help"]
    )

    CreateReportButton(
        frame
    )

    -- -----------------------------------------------------------------------
    -- Overrides and Added Items
    -- -----------------------------------------------------------------------

    local helpText =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    helpText:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        COLUMN_LEFT,
        -52
    )

    helpText:SetWidth(
        COLUMN_GAP + LIST_WIDTH
    )

    helpText:SetJustifyH(
        "LEFT"
    )

    helpText:SetText(
        HELP_TEXT
    )

    -- -----------------------------------------------------------------------
    -- Left Half: Item Overrides (shared)
    -- -----------------------------------------------------------------------

    local overrideTitle,
          overrideList,
          overrideHint =
        CreateColumn(
            frame,
            L["Item Overrides"],
            helpText,
            "BOTTOMLEFT",
            0,
            -20,
            "BankItForeverOverrideScroll",
            {
                emptyText    = L["No overrides yet."],
                tooltipTitle = L["Remove Override"],
                tooltipText  = L["Click to return this item to normal sorting."],
                onRowClick   = RemoveOverride,
            },
            L["Click an override to remove it."]
        )

    frame.OverrideList =
        overrideList

    local clearAll =
        CreateClearAllButton(
            frame,
            overrideHint
        )

    -- Share overrides with Mailbox Forever (on by default).

    local share =
        ns.UIHelpers:CreateCheckbox(
            frame,
            L["Share overrides with Mailbox Forever"],
            L["On: an override set in either addon applies to both. Off: Bank-it Forever keeps its own, starting from the current list, so an item can bank one way and mail another."],
            function(checked)

                ns.SetShareOverrides(
                    checked
                )

                ns.RefreshHelpPanel()

            end
        )

    share:SetPoint(
        "TOPLEFT",
        clearAll,
        "BOTTOMLEFT",
        -4,
        -8
    )

    frame.ShareCheckbox =
        share

    -- -----------------------------------------------------------------------
    -- Right Half: Added Items (Bank-it only)
    -- -----------------------------------------------------------------------

    local _, addedList =
        CreateColumn(
            frame,
            L["Added to Buttons"],
            overrideTitle,
            "TOPLEFT",
            COLUMN_GAP,
            0,
            "BankItForeverAddedScroll",
            {
                emptyText    = L["No added items yet."],
                tooltipTitle = L["Remove Item"],
                tooltipText  = L["Click to remove this item from the button."],
                onRowClick   = RemoveAddedItem,
            },
            L["Click an item to remove it from its button."]
        )

    frame.AddedList =
        addedList

end

-- ============================================================================
-- Refresh
-- ============================================================================

function ns.RefreshHelpPanel()

    local frame =
        ns.HelpPanel

    if not frame or
       not frame:IsShown() then

        return

    end

    frame.OverrideList:SetRows(
        ns.GetOverrideRows()
    )

    frame.AddedList:SetRows(
        ns.GetCustomItemRows()
    )

    frame.ShareCheckbox:SetChecked(
        ns.IsSharingOverrides()
    )

end

-- ============================================================================
-- Embedded Help (Options > AddOns > Bank-it Forever > Help & Overrides)
-- ============================================================================
--
-- Called by OptionsCategory.lua the first time the page is shown.
--
-- ============================================================================

function ns.BuildEmbeddedHelp(frame)

    if frame.isBuilt then
        return
    end

    BuildHelpWindow(
        frame
    )

    frame.isBuilt = true

    ns.HelpPanel =
        frame

end

-- ============================================================================
-- Show Help Panel
-- ============================================================================
--
-- Opens the Options > AddOns page. WoW Forever always has the Settings
-- panel; the message is only for a client without it.
--
-- ============================================================================

function ns.ShowHelpPanel()

    if not ns.Options:Open(
        "help"
    ) then

        Print(
            L["The options pages need the game's Settings panel, which this client doesn't have."]
        )

    end

end
