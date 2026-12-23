local addonName, ns = ...

local L = ns.L

-- ============================================================================
-- Bank Tab
-- A side tab on the bank window, under the bank's own page tabs ("Page 1",
-- and any pages added later). Clicking it shows or hides the Bank-it panel
-- for this visit; the "Open with the bank" setting is left as it is.
-- ============================================================================

local SIDE_TAB_ATLAS = "common-sidetab"

local TAB_SIZE = 55
local ART_WIDTH = 55
local ART_HEIGHT = 60
local ICON_SIZE = 50

-- The window cut into the tab art sits a little left of the tab's
-- middle; these move the icon onto the window's centre.
local ICON_OFFSET_X = -3
local ICON_OFFSET_Y = 1

-- Trims the icon's own gold border, which the tab art already draws.
local ICON_TRIM = 0.07

-- Gap under the last page tab. Kept apart from the bank's own spacing on
-- purpose, so the Bank-it tab stands out from the page tabs.
local TAB_GAP = 10

-- Where the tab goes if the bank shows no page tabs at all.
local DEFAULT_TOP = -60

local ICON = "Interface\\AddOns\\BankItForever\\Media\\Icon"

local tab

-- ============================================================================
-- Finding the bank's page tabs
-- ============================================================================

local function HasSideTabArt(frame)

    for _, region in ipairs({ frame:GetRegions() }) do

        if region.GetAtlas and
           region:GetAtlas() == SIDE_TAB_ATLAS then
            return true
        end

    end

    return false

end

-- The bank's own side tabs that are showing, top to bottom.

local function FindPageTabs()

    local found = {}

    for _, child in ipairs({ BankFrame:GetChildren() }) do

        if child ~= tab and
           child:IsShown() and
           HasSideTabArt(child) then

            found[#found + 1] = child

        end

    end

    table.sort(
        found,
        function(a, b)
            return (a:GetTop() or 0) > (b:GetTop() or 0)
        end
    )

    return found

end

-- ============================================================================
-- Placing and state
-- ============================================================================

local function PlaceTab()

    local pages = FindPageTabs()
    local last = pages[#pages]

    tab:ClearAllPoints()

    if not last then

        tab:SetPoint(
            "TOPLEFT",
            BankFrame,
            "TOPRIGHT",
            0,
            DEFAULT_TOP
        )

        return

    end

    tab:SetPoint(
        "TOP",
        last,
        "BOTTOM",
        0,
        -TAB_GAP
    )

end

local function RefreshSelected()

    if tab then
        tab.selected:SetShown(ns.IsPanelShown())
    end

end

-- ============================================================================
-- Building the tab
-- ============================================================================

local function ShowTooltip(self)

    GameTooltip:SetOwner(
        self,
        "ANCHOR_RIGHT"
    )

    GameTooltip:SetText(L["Bank-it Forever"])

    GameTooltip:AddLine(
        L["Click to show or hide the Bank-it panel."],
        1,
        1,
        1,
        true
    )

    GameTooltip:Show()

end

local function OnClick()

    ns.SetPanelShownForVisit(
        not ns.IsPanelShown()
    )

    if PlaySound and SOUNDKIT then
        PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    end

    RefreshSelected()

end

local function AddArt(
    layer,
    atlas
)

    local texture = tab:CreateTexture(
        nil,
        layer
    )

    texture:SetAtlas(
        atlas,
        false
    )

    texture:SetSize(
        ART_WIDTH,
        ART_HEIGHT
    )

    texture:SetPoint("CENTER")

    return texture

end

local function BuildTab()

    tab = CreateFrame(
        "Button",
        addonName .. "BankTab",
        BankFrame
    )

    tab:SetSize(
        TAB_SIZE,
        TAB_SIZE
    )

    AddArt(
        "BACKGROUND",
        SIDE_TAB_ATLAS
    )

    -- The icon, cut to the tab's shape like the bank's own tabs.
    tab.icon = tab:CreateTexture(
        nil,
        "ARTWORK"
    )

    tab.icon:SetTexture(ICON)

    tab.icon:SetTexCoord(
        ICON_TRIM,
        1 - ICON_TRIM,
        ICON_TRIM,
        1 - ICON_TRIM
    )

    tab.icon:SetSize(
        ICON_SIZE,
        ICON_SIZE
    )

    tab.icon:SetPoint(
        "CENTER",
        ICON_OFFSET_X,
        ICON_OFFSET_Y
    )

    if tab.CreateMaskTexture then

        local mask = tab:CreateMaskTexture()

        mask:SetAtlas(
            "common-sidetab-mask",
            false
        )

        mask:SetSize(
            ART_WIDTH,
            ART_HEIGHT
        )

        mask:SetPoint("CENTER")

        tab.icon:AddMaskTexture(mask)

    end

    tab.selected = AddArt(
        "OVERLAY",
        "common-sidetab-selected"
    )

    AddArt(
        "HIGHLIGHT",
        "common-sidetab-hover"
    )

    tab:RegisterForClicks("LeftButtonUp")

    tab:SetScript(
        "OnClick",
        OnClick
    )

    tab:SetScript(
        "OnEnter",
        ShowTooltip
    )

    tab:SetScript(
        "OnLeave",
        function()
            GameTooltip:Hide()
        end
    )

    -- Keep the selected look in step with the panel, however it opens.
    if ns.MainFrame then

        ns.MainFrame:HookScript(
            "OnShow",
            RefreshSelected
        )

        ns.MainFrame:HookScript(
            "OnHide",
            RefreshSelected
        )

    end

end

-- ============================================================================
-- Bank window hook
-- ============================================================================

local function OnBankShown()

    if not tab then
        BuildTab()
    end

    PlaceTab()

    RefreshSelected()

    -- Page tabs may be laid out a frame later; place again then.
    if C_Timer and C_Timer.After then

        C_Timer.After(
            0,
            function()
                if tab and BankFrame:IsShown() then
                    PlaceTab()
                end
            end
        )

    end

end

if BankFrame then

    BankFrame:HookScript(
        "OnShow",
        OnBankShown
    )

end
