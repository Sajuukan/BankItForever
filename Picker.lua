-- ============================================================================
-- Bank-it Forever
-- Picker.lua
--
-- Advanced mode (Settings, off by default): a material button (Cloth,
-- Bolts, Reagents ...) opens this panel instead of moving everything.
-- Left-click lists the matching items in your bags (to put in), right-click
-- those in the bank or the guild bank tab you're viewing (to take out).
-- Only items you have are listed. Tick the ones to move ("All" at the top
-- ticks every one), then press the button at the bottom. Nothing is ticked
-- when it opens; it stays open after a move, with the counts updated.
-- All Categories and each profession's All button are unchanged.
--
-- Public (ns): Picker.Open, Picker.Hide, Picker.Refresh, PickerFrame
-- ============================================================================

local addonName, ns = ...

local L = ns.L

local Picker = {}

ns.Picker = Picker

local Containers = ns.Containers

local WIDTH       = 300
local ROW_HEIGHT  = 24
local MAX_ROWS    = 12
local TOP_SPACE   = 34
local ALL_SPACE   = 30
local FOOTER      = 44

local frame
local rows = {}
local shown = {}          -- itemIDs listed now, in order
local selected = {}       -- itemID -> true
local source              -- the button that opened it
local mode                -- "deposit" | "withdraw"

-- ============================================================================
-- What's There
-- ============================================================================

-- itemID -> count of the button's items on the side being moved from.

local function Collect(
    matcher,
    fromMode
)

    local counts = {}

    local function Add(
        itemID,
        count
    )

        if itemID and
           matcher(itemID) then

            counts[itemID] =
                (counts[itemID] or 0) + (count or 1)

        end

    end

    if fromMode == "deposit" or
       ns.context == "bank" then

        local containers =
            fromMode == "deposit" and
            ns.BagContainers() or
            ns.BankContainers()

        for _, bag in ipairs(
            containers
        ) do

            for slot = 1, Containers.NumSlots(bag) do

                local info =
                    Containers.SlotInfo(
                        bag,
                        slot
                    )

                if info then

                    Add(
                        info.itemID,
                        info.stackCount
                    )

                end

            end

        end

    elseif ns.context == "guild" then

        local tab =
            Containers.GuildTab()

        for slot = 1, Containers.GUILD_SLOTS do

            local texture,
                  count =
                GetGuildBankItemInfo(
                    tab,
                    slot
                )

            if texture then

                Add(
                    Containers.GuildSlotItemID(
                        tab,
                        slot
                    ),
                    count
                )

            end

        end

    end

    return counts

end

local function PlaceName()

    if mode == "deposit" then
        return L["your bags"]
    end

    if ns.context == "guild" then
        return L["this guild bank tab"]
    end

    return L["the bank"]

end

-- ============================================================================
-- Rows
-- ============================================================================

local function AnySelected()

    for _, itemID in ipairs(
        shown
    ) do

        if selected[itemID] then
            return true
        end

    end

    return false

end

local function UpdateControls()

    if not frame then
        return
    end

    local all = #shown > 0

    for _, itemID in ipairs(
        shown
    ) do

        if not selected[itemID] then
            all = false
        end

    end

    frame.allBox:SetChecked(
        all
    )

    frame.allBox:SetShown(
        #shown > 0
    )

    if AnySelected() and
       not ns.IsBusy() then

        frame.action:Enable()

    else

        frame.action:Disable()

    end

end

local function GetRow(index)

    local row = rows[index]

    if row then
        return row
    end

    row =
        CreateFrame(
            "Frame",
            nil,
            frame.content
        )

    row:SetSize(
        WIDTH - 40,
        ROW_HEIGHT
    )

    row:SetPoint(
        "TOPLEFT",
        frame.content,
        "TOPLEFT",
        0,
        -(index - 1) * ROW_HEIGHT
    )

    local box =
        ns.UIHelpers:CreateCheckbox(
            row,
            "",
            nil,
            function(checked)

                if row.itemID then

                    selected[row.itemID] =
                        checked or nil

                end

                UpdateControls()

            end
        )

    box:SetPoint(
        "LEFT",
        row,
        "LEFT",
        0,
        0
    )

    row.box = box

    local icon =
        row:CreateTexture(
            nil,
            "ARTWORK"
        )

    icon:SetSize(
        18,
        18
    )

    icon:SetPoint(
        "LEFT",
        box,
        "RIGHT",
        4,
        0
    )

    row.icon = icon

    local count =
        row:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    count:SetPoint(
        "RIGHT",
        row,
        "RIGHT",
        -4,
        0
    )

    count:SetJustifyH(
        "RIGHT"
    )

    row.count = count

    local name =
        row:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    name:SetPoint(
        "LEFT",
        icon,
        "RIGHT",
        6,
        0
    )

    name:SetPoint(
        "RIGHT",
        count,
        "LEFT",
        -6,
        0
    )

    name:SetJustifyH(
        "LEFT"
    )

    name:SetWordWrap(
        false
    )

    row.name = name

    rows[index] = row

    return row

end

-- ============================================================================
-- Fill
-- ============================================================================

local function ItemIcon(itemID)

    if C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    end

    return nil

end

function Picker.Refresh()

    if not frame or
       not frame:IsShown() or
       not source then

        return

    end

    local counts =
        Collect(
            source.matcher,
            mode
        )

    wipe(shown)

    for itemID in pairs(
        counts
    ) do

        shown[#shown + 1] = itemID

    end

    table.sort(
        shown,
        function(a, b)

            local nameA = ns.GetItemName(a)
            local nameB = ns.GetItemName(b)

            if nameA ~= nameB then
                return nameA < nameB
            end

            return a < b

        end
    )

    -- Ticks only for items still listed.

    for itemID in pairs(
        selected
    ) do

        if not counts[itemID] then
            selected[itemID] = nil
        end

    end

    for index, itemID in ipairs(
        shown
    ) do

        local row =
            GetRow(index)

        row.itemID = itemID

        row.box:SetChecked(
            selected[itemID] == true
        )

        row.icon:SetTexture(
            ItemIcon(itemID)
        )

        row.name:SetText(
            ns.GetItemName(itemID)
        )

        row.count:SetText(
            counts[itemID]
        )

        row:Show()

    end

    for index = #shown + 1, #rows do

        rows[index].itemID = nil

        rows[index]:Hide()

    end

    frame.empty:SetShown(
        #shown == 0
    )

    frame.empty:SetText(
        string.format(
            L["No %s in %s."],
            source.label or L["items"],
            PlaceName()
        )
    )

    -- Height: up to MAX_ROWS rows, then it scrolls.

    local visible =
        math.max(
            1,
            math.min(
                #shown,
                MAX_ROWS
            )
        )

    local listHeight =
        visible * ROW_HEIGHT

    frame.scroll:SetHeight(
        listHeight
    )

    frame.content:SetHeight(
        math.max(
            #shown * ROW_HEIGHT,
            1
        )
    )

    ns.UIHelpers:UpdateScrollBar(
        frame.scroll,
        #shown * ROW_HEIGHT
    )

    frame:SetHeight(
        TOP_SPACE + ALL_SPACE + listHeight + FOOTER
    )

    UpdateControls()

end

-- ============================================================================
-- Move
-- ============================================================================

local function MoveSelected()

    if not source then
        return
    end

    local picked = {}

    local any = false

    for _, itemID in ipairs(
        shown
    ) do

        if selected[itemID] then

            picked[itemID] = true

            any = true

        end

    end

    if not any then
        return
    end

    ns.StartJob(
        mode,
        function(itemID)

            return picked[itemID] == true

        end,
        source.label
    )

    UpdateControls()

end

-- ============================================================================
-- Frame
-- ============================================================================

local function Build()

    local ok, created =
        pcall(
            CreateFrame,
            "Frame",
            "BankItForeverPicker",
            UIParent,
            "BasicFrameTemplateWithInset"
        )

    if not ok then

        created =
            CreateFrame(
                "Frame",
                "BankItForeverPicker",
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

    end

    frame = created

    -- The template's own art, kept so a skin can hide it (Skin.lua).

    frame.templateTextures = {}

    for _, region in ipairs({ frame:GetRegions() }) do

        if region:GetObjectType() == "Texture" then

            frame.templateTextures[#frame.templateTextures + 1] = region

        end

    end

    frame.templateFrames = {}

    for _, child in ipairs({ frame:GetChildren() }) do

        if child ~= rawget(frame, "CloseButton") then

            frame.templateFrames[#frame.templateFrames + 1] = child

        end

    end

    frame:SetWidth(
        WIDTH
    )

    frame:SetFrameStrata(
        "MEDIUM"
    )

    frame:SetToplevel(
        true
    )

    frame:SetClampedToScreen(
        true
    )

    frame:EnableMouse(
        true
    )

    frame:Hide()

    -- Esc closes it.

    tinsert(
        UISpecialFrames,
        "BankItForeverPicker"
    )

    local title =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightLarge"
        )

    title:SetPoint(
        "LEFT",
        frame,
        "TOPLEFT",
        12,
        -12
    )

    title:SetPoint(
        "RIGHT",
        frame,
        "TOPRIGHT",
        -32,
        -12
    )

    title:SetJustifyH(
        "LEFT"
    )

    title:SetWordWrap(
        false
    )

    frame.title = title

    -- "All": ticks or clears every item. It selects; it doesn't move.

    local allBox =
        ns.UIHelpers:CreateCheckbox(
            frame,
            L["All"],
            nil,
            function(checked)

                for _, itemID in ipairs(
                    shown
                ) do

                    selected[itemID] =
                        checked or nil

                end

                for _, row in ipairs(
                    rows
                ) do

                    if row.itemID then

                        row.box:SetChecked(
                            checked and true or false
                        )

                    end

                end

                UpdateControls()

            end
        )

    allBox:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        14,
        -TOP_SPACE
    )

    frame.allBox = allBox

    local scroll =
        CreateFrame(
            "ScrollFrame",
            "BankItForeverPickerScroll",
            frame,
            ns.UIHelpers:GetScrollFrameTemplate()
        )

    scroll:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        14,
        -(TOP_SPACE + ALL_SPACE)
    )

    scroll:SetWidth(
        WIDTH - 40
    )

    scroll:SetHeight(
        ROW_HEIGHT
    )

    local content =
        CreateFrame(
            "Frame",
            nil,
            scroll
        )

    content:SetWidth(
        WIDTH - 40
    )

    content:SetHeight(
        1
    )

    scroll:SetScrollChild(
        content
    )

    frame.scroll = scroll
    frame.content = content

    local empty =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontDisable"
        )

    empty:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        18,
        -(TOP_SPACE + 6)
    )

    empty:SetWidth(
        WIDTH - 36
    )

    empty:SetJustifyH(
        "LEFT"
    )

    frame.empty = empty

    local action =
        ns.UIHelpers:CreateButton(
            frame,
            WIDTH - 28,
            24,
            L["Put in"]
        )

    action:SetPoint(
        "BOTTOM",
        frame,
        "BOTTOM",
        0,
        12
    )

    action:SetScript(
        "OnClick",
        MoveSelected
    )

    frame.action = action

    if ns.Skin and
       ns.Skin.ApplyToPicker then

        ns.Skin.ApplyToPicker()

    end

end

-- ============================================================================
-- Open / Hide
-- ============================================================================

function Picker.Open(
    button,
    openMode
)

    if not ns.context then

        ns.Print(
            L["Open your bank or guild bank first."]
        )

        return

    end

    if not frame then
        Build()
    end

    -- Another button or direction starts fresh: nothing ticked.

    if source ~= button or
       mode ~= openMode or
       not frame:IsShown() then

        wipe(selected)

    end

    source = button
    mode = openMode

    frame.title:SetText(
        string.format(
            openMode == "deposit" and L["%s: put in"] or L["%s: take out"],
            button.label or L["items"]
        )
    )

    frame.action:SetText(
        openMode == "deposit" and L["Put in"] or L["Take out"]
    )

    local main = ns.MainFrame

    if main then

        frame:SetScale(
            main:GetScale()
        )

        frame:ClearAllPoints()

        frame:SetPoint(
            "TOPLEFT",
            main,
            "TOPRIGHT",
            4,
            0
        )

    end

    frame:Show()

    Picker.Refresh()

end

function Picker.Hide()

    if frame then
        frame:Hide()
    end

end

function Picker.IsShown()

    return frame ~= nil and frame:IsShown()

end

-- For the tests: the rows and what's listed.

function Picker.RowsForTests()

    return rows, shown

end

ns.PickerFrame = function()

    return frame

end

-- ============================================================================
-- Events
-- ============================================================================
--
-- Counts follow the bags, bank and guild bank while it's open.
--
-- ============================================================================

local events =
    CreateFrame(
        "Frame"
    )

for _, event in ipairs({
    "BAG_UPDATE_DELAYED",
    "PLAYERBANKSLOTS_CHANGED",
    "GUILDBANKBAGSLOTS_CHANGED",
    "ITEM_DATA_LOAD_RESULT",
}) do

    if not C_EventUtils or
       not C_EventUtils.IsEventValid or
       C_EventUtils.IsEventValid(event) then

        events:RegisterEvent(
            event
        )

    end

end

events:SetScript(
    "OnEvent",
    function()

        Picker.Refresh()

    end
)
