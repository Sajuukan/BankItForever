-- ============================================================================
-- Bank-it Forever
-- UI.lua
--
-- The bank panel: one button per profession sub-category, an "All"
-- button per profession, "All Categories", Stop and a status line.
--
-- Left-click deposits, right-click withdraws. Dropping an item on a
-- sub-button adds it to that button (same as /bif add).
--
-- Slash commands are in Commands.lua; options pages in SettingsPanel.lua
-- and HelpPanel.lua.
-- ============================================================================

local addonName, ns = ...
local L = ns.L

local Print = ns.Print

-- ============================================================================
-- Layout
-- ============================================================================

local PAD     = 12
local BTN_W   = 84
local BTN_H   = 22
local GAP     = 4
local PER_ROW = 4
local HEADER_HEIGHT = 30   -- title bar (skins draw it; Default keeps the template's)
local HELP_GAP = 5         -- above and below the help text (to the divider)

local WIDTH = PAD * 2 + PER_ROW * BTN_W + (PER_ROW - 1) * GAP

local frame
local buttons = {}

-- ============================================================================
-- Tooltip
-- ============================================================================

local function ShowTooltip(button)

    GameTooltip:SetOwner(
        button,
        "ANCHOR_RIGHT"
    )

    GameTooltip:AddLine(
        button.label,
        1,
        1,
        1
    )

    GameTooltip:AddDoubleLine(
        L["In bags:"],
        ns.CountIn(
            ns.BagContainers(),
            button.matcher
        ),
        0.8,
        0.8,
        0.8,
        1,
        1,
        1
    )

    if ns.context == "bank" then

        GameTooltip:AddDoubleLine(
            L["In bank:"],
            ns.CountIn(
                ns.BankContainers(),
                button.matcher
            ),
            0.8,
            0.8,
            0.8,
            1,
            1,
            1
        )

    elseif ns.context == "guild" then

        GameTooltip:AddDoubleLine(
            L["In this guild tab:"],
            ns.CountInGuildTab(button.matcher),
            0.8,
            0.8,
            0.8,
            1,
            1,
            1
        )

    end

    GameTooltip:AddLine(" ")

    GameTooltip:AddLine(
        "|cff00ff00" .. L["Left-click:"] .. "|r " .. L["put into bank"],
        1,
        1,
        1
    )

    GameTooltip:AddLine(
        "|cff00ff00" .. L["Right-click:"] .. "|r " .. L["take out to bags"],
        1,
        1,
        1
    )

    if button.sub then

        GameTooltip:AddLine(
            "|cff00ff00" .. L["Drop an item:"] .. "|r " .. L["always include it here"],
            1,
            1,
            1
        )

    end

    if ns.context == "guild" then

        GameTooltip:AddLine(
            L["Guild bank: uses the tab you are viewing."],
            0.6,
            0.6,
            0.6,
            true
        )

    end

    GameTooltip:Show()

end

-- ============================================================================
-- Drop an Item on a Button
-- ============================================================================
--
-- If the cursor holds an item, add it to the button's sub-category and put
-- it back. Returns true if the cursor held an item.
--
-- ============================================================================

local function AssignCursorItem(button)

    local kind,
          itemID,
          itemLink =
        GetCursorInfo()

    if kind ~= "item" or
       not itemID then

        return false

    end

    ClearCursor()

    if not button.sub then

        Print(
            L["Drop items on a specific button, not an All button."]
        )

        return true

    end

    ns.AddCustomItem(
        button.category.key,
        button.sub.key,
        itemID
    )

    Print(
        string.format(
            L["%s added to %s: %s."],
            itemLink or ns.GetItemName(itemID),
            button.category.name,
            button.sub.name
        )
    )

    return true

end

-- ============================================================================
-- Buttons
-- ============================================================================

local function OnClick(
    button,
    mouse
)

    if AssignCursorItem(button) then
        return
    end

    -- Advanced mode: a material button opens the item list instead
    -- (Picker.lua). All buttons (button.sub nil) still move everything.

    if ns.db.advancedMode and
       button.sub and
       ns.Picker then

        ns.Picker.Open(
            button,
            mouse == "RightButton" and "withdraw" or "deposit"
        )

        return

    end

    if mouse == "RightButton" then

        ns.StartJob(
            "withdraw",
            button.matcher,
            button.label
        )

    else

        ns.StartJob(
            "deposit",
            button.matcher,
            button.label
        )

    end

end

-- category / sub: what the button moves (sub nil = an "All" button).

local function MakeButton(
    parent,
    text,
    label,
    category,
    sub,
    width
)

    local button =
        CreateFrame(
            "Button",
            nil,
            parent,
            "UIPanelButtonTemplate"
        )

    button:SetSize(
        width or BTN_W,
        BTN_H
    )

    button:SetText(
        text
    )

    -- Shrink the label font if the text doesn't fit the button.

    local fontString =
        button:GetFontString()

    if fontString and
       fontString:GetStringWidth() > (width or BTN_W) - 12 then

        button:SetNormalFontObject("GameFontNormalSmall")
        button:SetHighlightFontObject("GameFontHighlightSmall")
        button:SetDisabledFontObject("GameFontDisableSmall")

    end

    button:RegisterForClicks(
        "LeftButtonUp",
        "RightButtonUp"
    )

    button.label    = label
    button.category = category
    button.sub      = sub

    button.matcher =
        ns.BuildMatcher(
            category,
            sub
        )

    button:SetScript(
        "OnClick",
        OnClick
    )

    button:SetScript(
        "OnReceiveDrag",
        AssignCursorItem
    )

    button:SetScript(
        "OnEnter",
        ShowTooltip
    )

    button:SetScript(
        "OnLeave",
        GameTooltip_Hide
    )

    buttons[#buttons + 1] = button

    return button

end

-- ============================================================================
-- Frame
-- ============================================================================

local function SavePosition()

    local point, _,
          relativePoint,
          x,
          y =
        frame:GetPoint(1)

    ns.db.pos = {
        point,
        relativePoint,
        x,
        y,
    }

end

local PlaceFrame

-- The panel is placed when you start talking to the banker, a moment
-- before the game shows the bank window. Place it again once that
-- window shows, so it lines up beside it (unless you dragged it).

local hookedAnchors = {}

local function HookAnchor(
    anchor
)

    if not anchor or
       hookedAnchors[anchor] then

        return

    end

    hookedAnchors[anchor] = true

    anchor:HookScript(
        "OnShow",
        function()

            if frame and
               frame:IsShown() and
               not (ns.db and ns.db.pos) then

                PlaceFrame()

            end

        end
    )

end

PlaceFrame = function()

    frame:ClearAllPoints()

    local pos =
        ns.db and
        ns.db.pos

    if pos then

        frame:SetPoint(
            pos[1],
            UIParent,
            pos[2],
            pos[3],
            pos[4]
        )

        return

    end

    local anchor =
        (ns.context == "guild" and GuildBankFrame) or
        (ns.context == "bank" and BankFrame)

    HookAnchor(
        anchor
    )

    -- Offsets are in the panel's own (scaled) units: divide by its
    -- scale so the gaps stay the same on screen at any Window Scale.

    local scale =
        frame:GetScale() or 1

    if anchor and
       anchor:IsShown() then

        frame:SetPoint(
            "TOPLEFT",
            anchor,
            "TOPRIGHT",
            64 / scale,
            0
        )

    else

        frame:SetPoint(
            "LEFT",
            UIParent,
            "LEFT",
            40 / scale,
            0
        )

    end

end

-- ----------------------------------------------------------------------------
-- Build
-- ----------------------------------------------------------------------------

local function CreateMainFrame()

    local ok, created =
        pcall(
            CreateFrame,
            "Frame",
            "BankItForeverFrame",
            UIParent,
            "BasicFrameTemplateWithInset"
        )

    if ok then
        return created
    end

    created =
        CreateFrame(
            "Frame",
            "BankItForeverFrame",
            UIParent,
            "BackdropTemplate"
        )

    created:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile     = true,
        tileSize = 32,
        edgeSize = 24,
        insets   = { left = 6, right = 6, top = 6, bottom = 6 },
    })

    return created

end

local function Build()

    local f = CreateMainFrame()

    frame = f

    -- The window template's own art (frame, title bar, inset), kept so a
    -- skin can hide it and Default can show it again (Skin.lua). Taken
    -- before anything of ours is added.

    f.templateTextures = {}

    for _, region in ipairs({ f:GetRegions() }) do

        if region:GetObjectType() == "Texture" then

            f.templateTextures[#f.templateTextures + 1] = region

        end

    end

    f.templateFrames = {}

    for _, child in ipairs({ f:GetChildren() }) do

        if child ~= f.CloseButton then

            f.templateFrames[#f.templateFrames + 1] = child

        end

    end

    ns.MainFrame = f
    ns.MainButtons = buttons

    -- Same layer as the bank and other windows; Toplevel brings it to
    -- the front when clicked, so it no longer covers everything.

    f:SetFrameStrata("MEDIUM")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")

    f:SetScript(
        "OnDragStart",
        f.StartMoving
    )

    f:SetScript(
        "OnDragStop",
        function(self)

            self:StopMovingOrSizing()

            SavePosition()

        end
    )

    f:Hide()

    -- The item list (advanced mode) goes with the panel.

    f:HookScript(
        "OnHide",
        function()

            if ns.Picker then
                ns.Picker.Hide()
            end

        end
    )

    -- Esc closes it.

    tinsert(
        UISpecialFrames,
        "BankItForeverFrame"
    )

    -- -----------------------------------------------------------------------
    -- Title and Help
    -- -----------------------------------------------------------------------

    -- On the left in the larger font, centred in the title bar (same
    -- layout as the other Forever addons).

    local title =
        f:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightLarge"
        )

    title:SetPoint(
        "LEFT",
        f,
        "TOPLEFT",
        12,
        -12
    )

    title:SetText("Bank-it Forever")

    f.title = title

    local help =
        f:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    -- Below the title bar (30 high, the same as the other Forever addons').

    help:SetPoint(
        "TOPLEFT",
        PAD,
        -HEADER_HEIGHT - HELP_GAP - 2
    )

    help:SetWidth(WIDTH - PAD * 2)

    help:SetJustifyH("LEFT")

    help:SetText(
        L["PANEL_HELP"]
    )

    local helpHeight =
        math.ceil(help:GetStringHeight() or 30)

    f.help = help

    -- A thin line under the help text, like Mailbox Forever's under its
    -- instructions, as far below the text as the text is below the title
    -- bar. Skins colour it (Help text divider).

    local helpBottom = -HEADER_HEIGHT - HELP_GAP - 2 - helpHeight

    local divider =
        f:CreateTexture(
            nil,
            "ARTWORK"
        )

    divider:SetTexture(
        "Interface\\Buttons\\WHITE8x8"
    )

    divider:SetVertexColor(
        1,
        1,
        1,
        0.25
    )

    divider:SetHeight(1)

    divider:SetPoint(
        "TOPLEFT",
        PAD,
        helpBottom - HELP_GAP
    )

    divider:SetPoint(
        "TOPRIGHT",
        -PAD,
        helpBottom - HELP_GAP
    )

    f.helpDivider = divider

    f.headers = {}

    local y = helpBottom - HELP_GAP - 9

    -- -----------------------------------------------------------------------
    -- Profession Rows
    -- -----------------------------------------------------------------------
    --
    -- Each profession is a group (heading plus its buttons) laid out
    -- relative to the group's top, so ns.LayoutCategoryRows can put the
    -- groups in any order (Default, A-Z or the player's own).

    f.categoryGroups = {}

    local groupsHeight = 0

    for _, category in ipairs(
        ns.Categories
    ) do

        local group = {
            key     = category.key,
            buttons = {},
        }

        local header =
            f:CreateFontString(
                nil,
                "OVERLAY",
                "GameFontNormal"
            )

        header:SetText(category.name)

        group.header = header

        f.headers[#f.headers + 1] = header

        local rel = -16

        -- { button text, label, sub } (sub nil = the "All" button, first)

        local entries = {

            {
                L["All"],
                category.name .. ": " .. L["All"],
                nil,
            },

        }

        for _, sub in ipairs(
            category.subs
        ) do

            entries[#entries + 1] = {
                sub.name,
                category.name .. ": " .. sub.name,
                sub,
            }

        end

        for index, entry in ipairs(
            entries
        ) do

            local column = (index - 1) % PER_ROW

            if index > 1 and
               column == 0 then

                rel = rel - (BTN_H + GAP)

            end

            local button =
                MakeButton(
                    f,
                    entry[1],
                    entry[2],
                    category,
                    entry[3]
                )

            group.buttons[#group.buttons + 1] = {
                button = button,
                x      = PAD + column * (BTN_W + GAP),
                y      = rel,
            }

        end

        rel = rel - (BTN_H + 8)

        group.height = -rel

        groupsHeight = groupsHeight + group.height

        f.categoryGroups[category.key] = group

    end

    f.categoryTop = y

    ns.LayoutCategoryRows()

    y = y - groupsHeight

    -- -----------------------------------------------------------------------
    -- All Categories
    -- -----------------------------------------------------------------------

    y = y - 4

    local all =
        MakeButton(
            f,
            L["All Categories"],
            L["All Categories"],
            nil,
            nil,
            WIDTH - PAD * 2
        )

    all:SetPoint(
        "TOPLEFT",
        PAD,
        y
    )

    f.allButton = all

    y = y - (BTN_H + 6)

    -- -----------------------------------------------------------------------
    -- Stop and Status
    -- -----------------------------------------------------------------------

    local stop =
        CreateFrame(
            "Button",
            nil,
            f,
            "UIPanelButtonTemplate"
        )

    stop:SetSize(
        60,
        BTN_H
    )

    stop:SetText(L["Stop"])

    stop:SetPoint(
        "TOPRIGHT",
        -PAD,
        y
    )

    stop:SetScript(
        "OnClick",
        function()

            ns.StopJob(
                L["Stopped."]
            )

        end
    )

    f.stop = stop

    local status =
        f:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    status:SetPoint(
        "LEFT",
        f,
        "TOPLEFT",
        PAD,
        y - BTN_H / 2
    )

    status:SetPoint(
        "RIGHT",
        stop,
        "LEFT",
        -6,
        0
    )

    status:SetJustifyH("LEFT")

    f.status = status

    y = y - (BTN_H + PAD)

    f:SetSize(
        WIDTH,
        -y
    )

    f:SetScale(ns.db.scale or 1)

end

-- ============================================================================
-- Category Order
-- ============================================================================
--
-- Puts the profession groups in the active order (CategoryOrder.lua).
-- Every group keeps its own height, so the panel's size never changes.
--
-- ============================================================================

function ns.LayoutCategoryRows()

    local f = frame

    if not f or
       not f.categoryGroups then
        return
    end

    local y = f.categoryTop

    for _, category in ipairs(
        ns.GetOrderedCategories()
    ) do

        local group =
            f.categoryGroups[category.key]

        if group then

            group.header:ClearAllPoints()

            group.header:SetPoint(
                "TOPLEFT",
                PAD,
                y
            )

            for _, placed in ipairs(
                group.buttons
            ) do

                placed.button:ClearAllPoints()

                placed.button:SetPoint(
                    "TOPLEFT",
                    placed.x,
                    y + placed.y
                )

            end

            y = y - group.height

        end

    end

end

-- ============================================================================
-- State
-- ============================================================================

local function RefreshState()

    if not frame then
        return
    end

    local busy = ns.IsBusy()

    for _, button in ipairs(
        buttons
    ) do

        button:SetEnabled(not busy)

    end

    frame.stop:SetEnabled(busy)

    if busy then
        frame.status:SetText("|cffffd100" .. L["Moving items..."] .. "|r")
    elseif ns.context == "guild" then
        frame.status:SetText(L["Guild bank (current tab)"])
    elseif ns.context == "bank" then
        frame.status:SetText(L["Bank"])
    else
        frame.status:SetText("|cff888888" .. L["Open a bank to use"] .. "|r")
    end

end

ns.OnJobChanged = function()

    RefreshState()

    if ns.Picker then
        ns.Picker.Refresh()
    end

end

ns.OnContextChanged = function(context)

    if not frame then
        return
    end

    if context and
       not ns.db.hidden then

        PlaceFrame()

        frame:Show()

    elseif not context then

        frame:Hide()

    end

    if ns.Picker then
        ns.Picker.Hide()
    end

    RefreshState()

end

ns.OnLoaded = function()

    Build()

    RefreshState()

    -- Skins (only when the Skin-it Forever library is installed).

    if ns.Skin then

        ns.Skin.Register()

    end

end

-- ============================================================================
-- Panel API (used by Commands.lua and SettingsPanel.lua)
-- ============================================================================

-- /bif: hide (and stop showing with the bank), or show.

function ns.TogglePanel()

    if not frame then
        return
    end

    if frame:IsShown() then

        frame:Hide()

        ns.db.hidden = true

    else

        ns.db.hidden = nil

        PlaceFrame()

        frame:Show()

        RefreshState()

    end

end

-- Settings checkbox: open the panel with the bank or not.

-- Advanced mode: material buttons open a list to pick items from.

function ns.SetAdvancedMode(on)

    ns.db.advancedMode =
        on or nil

    if not on and
       ns.Picker then

        ns.Picker.Hide()

    end

end

function ns.SetShowWithBank(show)

    ns.db.hidden =
        (not show) or nil

    ns.SetPanelShownForVisit(show)

end

-- Bank tab: show or hide the panel for this visit only. The
-- "Open with the bank" setting stays as it is.

function ns.SetPanelShownForVisit(show)

    if not frame then
        return
    end

    if show and
       ns.context then

        PlaceFrame()

        frame:Show()

        RefreshState()

    elseif not show then

        frame:Hide()

    end

end

function ns.IsPanelShown()

    return frame ~= nil and
        frame:IsShown()

end

function ns.SetPanelScale(scale)

    ns.db.scale = scale

    if not frame then
        return
    end

    -- A dragged position is saved in the panel's own (scaled) units:
    -- convert it so the panel stays where it is on screen.

    local oldScale =
        frame:GetScale() or 1

    local pos =
        ns.db.pos

    if pos and
       oldScale > 0 then

        pos[3] = pos[3] * oldScale / scale
        pos[4] = pos[4] * oldScale / scale

    end

    frame:SetScale(scale)

    if frame:IsShown() then
        PlaceFrame()
    end

end

function ns.ResetPanelPosition()

    ns.db.pos = nil

    if frame then
        PlaceFrame()
    end

end

-- Labels of the sub-buttons that move itemID (for /bif type <item>).

function ns.GetButtonsForItem(itemID)

    local labels = {}

    for _, button in ipairs(
        buttons
    ) do

        if button.sub and
           button.matcher(itemID) then

            labels[#labels + 1] = button.label

        end

    end

    return labels

end
