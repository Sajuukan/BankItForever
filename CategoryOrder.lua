-- ============================================================================
-- Bank-it Forever
-- CategoryOrder.lua
--
-- The order of the profession groups on the panel:
--   Default  the order Bank-it ships with
--   A-Z      alphabetical, in the game's language
--   Custom   the player's own order, set by dragging in the
--            Customize window (opened from the Settings page)
--
-- Saved for the whole account:
--   BankItForeverDB.categoryOrderMode  "default" | "az" | "custom"
--   BankItForeverDB.categoryOrder      list of category keys (Custom)
--
-- Picking Default or A-Z keeps the custom list; Reset to default
-- clears it. A category added in a later version goes at the end.
-- ============================================================================

local addonName, ns = ...
local L = ns.L

-- ============================================================================
-- Constants
-- ============================================================================

local WIDTH      = 300
local ROW_HEIGHT = 26
local ROW_GAP    = 2
local PAD        = 12
local TITLE_H    = 30
local ARROW      = "Interface\\ChatFrame\\ChatFrameExpandArrow"
local WHITE      = "Interface\\Buttons\\WHITE8x8"
local SIDE_GAP   = 6

-- The window's own look (Forever Dark, like the skin editor).

local LOOK = {
    window    = { 0.078, 0.067, 0.051, 0.97 },
    border    = { 0.353, 0.290, 0.196, 1 },
    row       = { 0.090, 0.075, 0.059, 1 },
    rowBorder = { 0.290, 0.235, 0.157, 1 },
    dragging  = { 0.30, 0.22, 0.08, 1 },
}

local MODES = {
    "default",
    "az",
    "custom",
}

local window

-- ============================================================================
-- Order
-- ============================================================================

local function ModeText(mode)

    if mode == "az" then
        return L["A-Z"]
    elseif mode == "custom" then
        return L["Custom"]
    end

    return L["Default"]

end

ns.CategoryOrderModeText = ModeText

function ns.GetCategoryOrderMode()

    local mode =
        ns.db and ns.db.categoryOrderMode

    if mode == "az" or
       mode == "custom" then
        return mode
    end

    return "default"

end

-- Saved custom keys: unknown ones dropped, missing ones added at the end.

local function CustomKeys()

    local known = {}

    for _, category in ipairs(
        ns.Categories
    ) do

        known[category.key] = true

    end

    local keys = {}
    local seen = {}

    for _, key in ipairs(
        (ns.db and ns.db.categoryOrder) or {}
    ) do

        if known[key] and
           not seen[key] then

            keys[#keys + 1] = key
            seen[key] = true

        end

    end

    for _, category in ipairs(
        ns.Categories
    ) do

        if not seen[category.key] then

            keys[#keys + 1] = category.key

        end

    end

    return keys

end

-- The categories in the given (or active) order.

function ns.GetOrderedCategories(mode)

    mode =
        mode or ns.GetCategoryOrderMode()

    local list = {}

    if mode == "custom" then

        local byKey = {}

        for _, category in ipairs(
            ns.Categories
        ) do

            byKey[category.key] = category

        end

        for _, key in ipairs(
            CustomKeys()
        ) do

            list[#list + 1] = byKey[key]

        end

        return list

    end

    for _, category in ipairs(
        ns.Categories
    ) do

        list[#list + 1] = category

    end

    if mode == "az" then

        table.sort(
            list,
            function(a, b)
                return tostring(a.name):lower() < tostring(b.name):lower()
            end
        )

    end

    return list

end

local function KeysOf(categories)

    local keys = {}

    for _, category in ipairs(
        categories
    ) do

        keys[#keys + 1] = category.key

    end

    return keys

end

local RefreshWindow

local function Changed()

    if ns.LayoutCategoryRows then
        ns.LayoutCategoryRows()
    end

    if ns.RefreshSettingsPanel then
        ns.RefreshSettingsPanel()
    end

    if RefreshWindow then
        RefreshWindow()
    end

end

-- mode: "default" | "az" | "custom"; keys (optional) saves a custom order.

function ns.SetCategoryOrder(
    mode,
    keys
)

    ns.db.categoryOrderMode =
        mode

    if keys then

        ns.db.categoryOrder =
            keys

    end

    Changed()

end

function ns.ResetCategoryOrder()

    ns.db.categoryOrderMode =
        "default"

    ns.db.categoryOrder =
        nil

    Changed()

end

-- Moves one category to a new place. On Default or A-Z the order you
-- were looking at becomes your custom order.

function ns.MoveCategory(
    fromIndex,
    toIndex
)

    local keys =
        KeysOf(
            ns.GetOrderedCategories()
        )

    if not keys[fromIndex] or
       toIndex < 1 or
       toIndex > #keys or
       fromIndex == toIndex then
        return
    end

    local key =
        table.remove(
            keys,
            fromIndex
        )

    table.insert(
        keys,
        toIndex,
        key
    )

    ns.SetCategoryOrder(
        "custom",
        keys
    )

end

-- ============================================================================
-- Window: small builders
-- ============================================================================

local function Backdrop(
    frame,
    background,
    border
)

    frame:SetBackdrop({
        bgFile   = WHITE,
        edgeFile = WHITE,
        edgeSize = 1,
    })

    frame:SetBackdropColor(
        unpack(background)
    )

    frame:SetBackdropBorderColor(
        unpack(border)
    )

end

-- A small gold arrow button pointing "up" or "down".

local function ArrowButton(
    parent,
    direction,
    onClick
)

    local button =
        CreateFrame(
            "Button",
            nil,
            parent
        )

    button:SetSize(
        18,
        18
    )

    local texture =
        button:CreateTexture(
            nil,
            "ARTWORK"
        )

    texture:SetTexture(ARROW)
    texture:SetSize(14, 14)
    texture:SetPoint("CENTER")
    texture:SetVertexColor(1, 0.82, 0)

    -- The art points right: a quarter turn up or down.

    texture:SetRotation(
        direction == "up" and (math.pi / 2) or (-math.pi / 2)
    )

    button.texture = texture

    button:SetScript(
        "OnEnter",
        function()
            texture:SetVertexColor(1, 1, 1)
        end
    )

    button:SetScript(
        "OnLeave",
        function()
            texture:SetVertexColor(1, 0.82, 0)
        end
    )

    button:SetScript(
        "OnClick",
        function()
            onClick()
        end
    )

    return button

end

-- Three short lines: the drag grip.

local function Grip(row)

    for line = 1, 3 do

        local bar =
            row:CreateTexture(
                nil,
                "ARTWORK"
            )

        bar:SetTexture(WHITE)
        bar:SetVertexColor(0.75, 0.62, 0.35, 0.9)
        bar:SetSize(10, 2)

        bar:SetPoint(
            "LEFT",
            row,
            "LEFT",
            8,
            5 - (line - 1) * 5
        )

    end

end

-- ============================================================================
-- Window: rows and dragging
-- ============================================================================

local dragRow
local dragIndex

local function RowTop(index)

    return -((index - 1) * (ROW_HEIGHT + ROW_GAP))

end

local function PlaceRows()

    local categories =
        ns.GetOrderedCategories()

    -- One row per category, so a dragged row keeps its name.

    for index, category in ipairs(
        categories
    ) do

        local row =
            window.rowsByKey[category.key]

        if row then

            row.index = index
            row.label:SetText(category.name)

            row.up:SetShown(index > 1)
            row.down:SetShown(index < #categories)

            if row ~= dragRow then

                row:ClearAllPoints()

                row:SetPoint(
                    "TOPLEFT",
                    window.list,
                    "TOPLEFT",
                    0,
                    RowTop(index)
                )

                Backdrop(
                    row,
                    LOOK.row,
                    LOOK.rowBorder
                )

            end

            row:Show()

        end

    end

end

-- Cursor height inside the list, from its top (positive downwards).

local function CursorDepth()

    local _, cursorY =
        GetCursorPosition()

    local scale =
        window.list:GetEffectiveScale()

    local top =
        window.list:GetTop() or 0

    return top - (cursorY / scale)

end

local function IndexAtDepth(depth)

    local index =
        math.floor(depth / (ROW_HEIGHT + ROW_GAP)) + 1

    return math.max(
        1,
        math.min(
            #window.rows,
            index
        )
    )

end

local function OnDragUpdate()

    if not dragRow then
        return
    end

    local depth =
        CursorDepth()

    -- The dragged row follows the cursor.

    dragRow:ClearAllPoints()

    dragRow:SetPoint(
        "TOPLEFT",
        window.list,
        "TOPLEFT",
        0,
        -math.max(
            0,
            math.min(
                depth - ROW_HEIGHT / 2,
                (#window.rows - 1) * (ROW_HEIGHT + ROW_GAP)
            )
        )
    )

    -- The others move out of its way as it passes them.

    local target =
        IndexAtDepth(depth)

    if target ~= dragIndex then

        ns.MoveCategory(
            dragIndex,
            target
        )

        dragIndex = target

    end

end

local function StartDrag(row)

    dragRow = row
    dragIndex = row.index

    row:SetFrameLevel(
        window.list:GetFrameLevel() + 10
    )

    Backdrop(
        row,
        LOOK.dragging,
        LOOK.border
    )

    -- Only while a row is being dragged (no event reports the cursor).

    window.list:SetScript(
        "OnUpdate",
        OnDragUpdate
    )

end

local function StopDrag()

    if not dragRow then
        return
    end

    window.list:SetScript(
        "OnUpdate",
        nil
    )

    dragRow:SetFrameLevel(
        window.list:GetFrameLevel() + 1
    )

    dragRow = nil
    dragIndex = nil

    PlaceRows()

end

local function CreateRow(index)

    local row =
        CreateFrame(
            "Button",
            nil,
            window.list,
            "BackdropTemplate"
        )

    row:SetSize(
        WIDTH - PAD * 2,
        ROW_HEIGHT
    )

    row:RegisterForDrag("LeftButton")

    row:SetScript(
        "OnDragStart",
        StartDrag
    )

    row:SetScript(
        "OnDragStop",
        StopDrag
    )

    row:SetScript(
        "OnHide",
        StopDrag
    )

    Grip(row)

    local label =
        row:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    label:SetPoint(
        "LEFT",
        row,
        "LEFT",
        26,
        0
    )

    label:SetJustifyH("LEFT")

    row.label = label

    row.down =
        ArrowButton(
            row,
            "down",
            function()

                ns.MoveCategory(
                    row.index,
                    row.index + 1
                )

            end
        )

    row.down:SetPoint(
        "RIGHT",
        row,
        "RIGHT",
        -4,
        0
    )

    row.up =
        ArrowButton(
            row,
            "up",
            function()

                ns.MoveCategory(
                    row.index,
                    row.index - 1
                )

            end
        )

    row.up:SetPoint(
        "RIGHT",
        row.down,
        "LEFT",
        -2,
        0
    )

    return row

end

-- ============================================================================
-- Window
-- ============================================================================

RefreshWindow = function()

    if not window or
       not window:IsShown() then
        return
    end

    window.dropdown:SetSelectedValue(
        ns.GetCategoryOrderMode(),
        ModeText(ns.GetCategoryOrderMode())
    )

    PlaceRows()

end

local function GetModeOptions()

    local options = {}

    for _, mode in ipairs(
        MODES
    ) do

        options[#options + 1] = {
            value = mode,
            text  = ModeText(mode),
        }

    end

    return options

end

local function BuildWindow()

    if window then
        return
    end

    window =
        CreateFrame(
            "Frame",
            "BankItForeverCategoryOrderWindow",
            UIParent,
            "BackdropTemplate"
        )

    local rowCount = #ns.Categories

    window:SetSize(
        WIDTH,
        TITLE_H + 40 + rowCount * (ROW_HEIGHT + ROW_GAP) + 46
    )

    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")

    window:SetScript(
        "OnDragStart",
        window.StartMoving
    )

    window:SetScript(
        "OnDragStop",
        window.StopMovingOrSizing
    )

    Backdrop(
        window,
        LOOK.window,
        LOOK.border
    )

    table.insert(
        UISpecialFrames,
        window:GetName()
    )

    local title =
        window:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    title:SetPoint(
        "TOPLEFT",
        window,
        "TOPLEFT",
        PAD,
        -10
    )

    title:SetText(
        L["Category Order"]
    )

    local close =
        CreateFrame(
            "Button",
            nil,
            window,
            "UIPanelCloseButton"
        )

    close:SetSize(24, 24)

    close:SetPoint(
        "TOPRIGHT",
        window,
        "TOPRIGHT",
        -2,
        -2
    )

    close:SetScript(
        "OnClick",
        function()
            window:Hide()
        end
    )

    -- Order dropdown.

    local dropdown =
        ns.UIHelpers:CreateDropdown(
            window,
            WIDTH - PAD * 2,
            GetModeOptions,
            function(_, value)

                ns.SetCategoryOrder(
                    value
                )

            end
        )

    dropdown:SetPoint(
        "TOPLEFT",
        window,
        "TOPLEFT",
        PAD,
        -TITLE_H - 4
    )

    window.dropdown = dropdown

    local hint =
        window:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontDisableSmall"
        )

    hint:SetPoint(
        "TOPLEFT",
        window,
        "TOPLEFT",
        PAD,
        -TITLE_H - 32
    )

    hint:SetText(
        L["Drag a category, or use its arrows."]
    )

    -- Category rows.

    local list =
        CreateFrame(
            "Frame",
            nil,
            window
        )

    list:SetPoint(
        "TOPLEFT",
        window,
        "TOPLEFT",
        PAD,
        -TITLE_H - 50
    )

    list:SetSize(
        WIDTH - PAD * 2,
        rowCount * (ROW_HEIGHT + ROW_GAP)
    )

    window.list = list
    window.rows = {}
    window.rowsByKey = {}

    for index, category in ipairs(
        ns.Categories
    ) do

        local row =
            CreateRow(index)

        row.key = category.key

        window.rows[index] = row
        window.rowsByKey[category.key] = row

    end

    -- Buttons.

    local done =
        ns.UIHelpers:CreateButton(
            window,
            80,
            22,
            L["Done"]
        )

    done:SetPoint(
        "BOTTOMRIGHT",
        window,
        "BOTTOMRIGHT",
        -PAD,
        PAD
    )

    done:SetScript(
        "OnClick",
        function()
            window:Hide()
        end
    )

    local reset =
        ns.UIHelpers:CreateButton(
            window,
            130,
            22,
            L["Reset to default"]
        )

    reset:SetPoint(
        "BOTTOMLEFT",
        window,
        "BOTTOMLEFT",
        PAD,
        PAD
    )

    reset:SetScript(
        "OnClick",
        function()
            ns.ResetCategoryOrder()
        end
    )

    window:SetScript(
        "OnShow",
        RefreshWindow
    )

    window:Hide()

end

-- Beside the Options window: on its right, or on its left when the
-- right side has no room; centred if there is no Options window.

local function PlaceWindow()

    window:ClearAllPoints()

    local options =
        SettingsPanel

    if options and
       options.IsShown and
       options:IsShown() and
       options:GetRight() then

        local screenRight =
            UIParent:GetRight() or 0

        if options:GetRight() + SIDE_GAP + WIDTH <= screenRight then

            window:SetPoint(
                "TOPLEFT",
                options,
                "TOPRIGHT",
                SIDE_GAP,
                0
            )

            return

        end

        if (options:GetLeft() or 0) - SIDE_GAP - WIDTH >= 0 then

            window:SetPoint(
                "TOPRIGHT",
                options,
                "TOPLEFT",
                -SIDE_GAP,
                0
            )

            return

        end

    end

    window:SetPoint("CENTER")

end

function ns.ShowCategoryOrderWindow()

    BuildWindow()

    PlaceWindow()

    window:Show()

    RefreshWindow()

end
