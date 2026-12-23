-- ============================================================================
-- Bank-it Forever
-- UIHelpers.lua
--
-- Shared UI helper functions. Most are copied from Mailbox Forever's
-- UIHelpers.lua (same names and behavior); Checkbox and Slider are
-- Bank-it's own. See UPKEEP.md (ForeverCategories folder) for the list.
-- ============================================================================

local addonName, ns = ...
local L = ns.L

ns.UIHelpers = {}

-- ============================================================================
-- Divider
-- ============================================================================

--
-- inset  : left/right padding from frame edges (default 10)
-- alpha  : line opacity (default 0.5)
--

function ns.UIHelpers:CreateDivider(
    frame,
    offsetY,
    inset,
    alpha
)

    inset = inset or 10

    local divider =
        frame:CreateTexture(
            nil,
            "ARTWORK"
        )

    divider:SetHeight(1)

    divider:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        inset,
        offsetY
    )

    divider:SetPoint(
        "TOPRIGHT",
        frame,
        "TOPRIGHT",
        -inset,
        offsetY
    )

    divider:SetTexture(
        "Interface\\Tooltips\\UI-Tooltip-Background"
    )

    divider:SetVertexColor(
        1,
        1,
        1,
        alpha or 0.5
    )

    return divider

end

-- ============================================================================
-- Button
-- ============================================================================

function ns.UIHelpers:CreateButton(
    parent,
    width,
    height,
    text
)

    local button =
        CreateFrame(
            "Button",
            nil,
            parent,
            "UIPanelButtonTemplate"
        )

    button:SetWidth(
        width
    )

    button:SetHeight(
        height
    )

    button:SetText(
        text or ""
    )

    return button

end

-- ============================================================================
-- Tooltip
-- ============================================================================

function ns.UIHelpers:ShowTooltip(
    owner,
    title,
    lines
)

    GameTooltip:SetOwner(
        owner,
        "ANCHOR_RIGHT"
    )

    GameTooltip:SetText(
        title or ""
    )

    if lines then

        for _, line in ipairs(lines) do

            GameTooltip:AddLine(
                line.text or "",
                line.red or 1,
                line.green or 1,
                line.blue or 1
            )

        end

    end

    GameTooltip:Show()

end

function ns.UIHelpers:HideTooltip()

    GameTooltip:Hide()

end

-- ============================================================================
-- Tooltip Binding
-- ============================================================================

function ns.UIHelpers:BindTooltip(
    frame,
    title,
    lines
)

    frame:SetScript(
        "OnEnter",
        function(self)

            ns.UIHelpers:ShowTooltip(
                self,
                title,
                lines
            )

        end
    )

    frame:SetScript(
        "OnLeave",
        function()

            ns.UIHelpers:HideTooltip()

        end
    )

end

-- ============================================================================
-- Logo Header
-- ============================================================================
--
-- The addon logo in place of a section header title, with the same divider
-- underneath. Same height and position as CreateSectionHeader, so page
-- layouts don't move.
--
--   logo   = { path = "Interface\\AddOns\\...\\Media\\Logo", width = 0.75 }
--            Media\Logo.tga is 512x64 with the art at the left; width is
--            the used part (0-1). Shown 32 pixels high.
--   suffix = optional text beside the logo (e.g. "- Help"); logo and
--            text are centred together.
--
-- ============================================================================

function ns.UIHelpers:CreateLogoHeader(
    frame,
    logo,
    yOffset,
    suffix
)

    local logoWidth =
        256 * logo.width

    local texture =
        frame:CreateTexture(
            nil,
            "ARTWORK"
        )

    texture:SetTexture(
        logo.path
    )

    texture:SetTexCoord(
        0,
        logo.width,
        0,
        1
    )

    texture:SetWidth(logoWidth)

    texture:SetHeight(32)

    local shift = 0

    if suffix then

        local suffixText =
            frame:CreateFontString(
                nil,
                "OVERLAY",
                "GameFontNormalLarge"
            )

        suffixText:SetPoint(
            "LEFT",
            texture,
            "RIGHT",
            6,
            0
        )

        suffixText:SetText(
            suffix
        )

        shift =
            (suffixText:GetStringWidth() + 6) / 2

    end

    texture:SetPoint(
        "TOP",
        frame,
        "TOP",
        -shift,
        yOffset + 14
    )

    self:CreateDivider(
        frame,
        yOffset - 20
    )

    return texture

end

-- ============================================================================
-- Scroll Bar Visibility
-- ============================================================================
--
-- For a scroll frame from GetScrollFrameTemplate: show its scroll bar only when the
-- content is taller than the frame, like the game's own lists. When hidden,
-- the frame scrolls back to the top. (Same as Mailbox Forever's.)
--
-- ============================================================================

-- The game's thin Options scroll bar (ScrollFrameTemplate) where the client
-- has it, else the older UIPanelScrollFrameTemplate. (Same as Mailbox
-- Forever's.)

function ns.UIHelpers:GetScrollFrameTemplate()

    if C_XMLUtil and
       C_XMLUtil.GetTemplateInfo and
       C_XMLUtil.GetTemplateInfo("ScrollFrameTemplate") then

        return "ScrollFrameTemplate"

    end

    return "UIPanelScrollFrameTemplate"

end

function ns.UIHelpers:UpdateScrollBar(
    scrollFrame,
    contentHeight
)

    local name =
        scrollFrame:GetName()

    local bar =
        scrollFrame.ScrollBar

    if type(bar) ~= "table" then

        bar =
            name and
            _G[name .. "ScrollBar"]

    end

    if type(bar) ~= "table" then
        return
    end

    local frameHeight =
        scrollFrame:GetHeight() or 0

    if frameHeight > 0 and
       contentHeight <= frameHeight + 1 then

        scrollFrame:SetVerticalScroll(0)

        bar:Hide()

    else

        bar:Show()

    end

end

-- ============================================================================
-- Game Art Checks
-- ============================================================================
--
-- The game's own Options art is used where this client has it; each piece
-- is checked at run time and the older look is kept where it is missing.
--
-- ============================================================================

local function HasAtlas(
    atlas
)

    return C_Texture and
           C_Texture.GetAtlasInfo and
           C_Texture.GetAtlasInfo(atlas) ~= nil

end

local function HasTemplate(
    template
)

    return C_XMLUtil and
           C_XMLUtil.GetTemplateInfo and
           C_XMLUtil.GetTemplateInfo(template) ~= nil

end

-- ============================================================================
-- Scroll List
-- ============================================================================
--
-- Scrolling list of clickable text rows, with an "empty" message.
-- Used by the Help page for both item overrides and known characters.
--
--   options = {
--       emptyText    = "Nothing here.",
--       tooltipTitle = "Remove",
--       tooltipText  = "Click to remove.",
--       onRowClick   = function(key, text) ... end,
--   }
--
--   list:SetRows({ { key = ..., text = "..." }, ... })
--
-- The scroll frame needs a global name (Blizzard's scroll template
-- names its scroll bar after it).
--
-- ============================================================================

local SCROLL_LIST_ROW_HEIGHT = 18

local function CreateScrollListRow(
    list,
    index
)

    local row =
        CreateFrame(
            "Button",
            nil,
            list.Content
        )

    row:SetWidth(
        list.RowWidth
    )

    row:SetHeight(
        SCROLL_LIST_ROW_HEIGHT
    )

    row:SetPoint(
        "TOPLEFT",
        list.Content,
        "TOPLEFT",
        0,
        -((index - 1) * SCROLL_LIST_ROW_HEIGHT)
    )

    row:SetHighlightTexture(
        "Interface\\QuestFrame\\UI-QuestTitleHighlight",
        "ADD"
    )

    row.Label =
        row:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    row.Label:SetPoint(
        "LEFT",
        row,
        "LEFT",
        4,
        0
    )

    row.Label:SetWidth(
        list.RowWidth - 8
    )

    row.Label:SetJustifyH(
        "LEFT"
    )

    if row.Label.SetWordWrap then
        row.Label:SetWordWrap(false)
    end

    row:SetScript(
        "OnClick",
        function(self)

            if self.key ~= nil and
               list.OnRowClick then

                list.OnRowClick(
                    self.key,
                    self.Label:GetText()
                )

            end

        end
    )

    ns.UIHelpers:BindTooltip(
        row,
        list.TooltipTitle,
        {
            {
                text = list.TooltipText
            }
        }
    )

    return row

end

function ns.UIHelpers:CreateScrollList(
    parent,
    name,
    width,
    height,
    options
)

    options = options or {}

    local scrollFrame =
        CreateFrame(
            "ScrollFrame",
            name,
            parent,
            ns.UIHelpers:GetScrollFrameTemplate()
        )

    scrollFrame:SetWidth(
        width
    )

    scrollFrame:SetHeight(
        height
    )

    local content =
        CreateFrame(
            "Frame",
            nil,
            scrollFrame
        )

    content:SetWidth(
        width
    )

    content:SetHeight(
        height
    )

    scrollFrame:SetScrollChild(
        content
    )

    local emptyLabel =
        content:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontDisableSmall"
        )

    emptyLabel:SetPoint(
        "TOPLEFT",
        content,
        "TOPLEFT",
        4,
        -4
    )

    emptyLabel:SetText(
        options.emptyText or L["Nothing here."]
    )

    scrollFrame.Content      = content
    scrollFrame.EmptyLabel   = emptyLabel
    scrollFrame.Rows         = {}
    scrollFrame.RowWidth     = width
    scrollFrame.ListHeight   = height
    scrollFrame.OnRowClick   = options.onRowClick
    scrollFrame.TooltipTitle = options.tooltipTitle or ""
    scrollFrame.TooltipText  = options.tooltipText or ""

    function scrollFrame:SetRows(
        rows
    )

        for index, data in ipairs(
            rows
        ) do

            local row =
                self.Rows[index]

            if not row then

                row =
                    CreateScrollListRow(
                        self,
                        index
                    )

                self.Rows[index] =
                    row

            end

            row.key =
                data.key

            row.Label:SetText(
                data.text
            )

            row:Show()

        end

        for index = #rows + 1, #self.Rows do

            self.Rows[index].key = nil

            self.Rows[index]:Hide()

        end

        self.Content:SetHeight(
            math.max(
                self.ListHeight,
                #rows * SCROLL_LIST_ROW_HEIGHT
            )
        )

        if #rows == 0 then
            self.EmptyLabel:Show()
        else
            self.EmptyLabel:Hide()
        end

        ns.UIHelpers:UpdateScrollBar(
            self,
            #rows * SCROLL_LIST_ROW_HEIGHT
        )

    end

    return scrollFrame

end

-- ============================================================================
-- Checkbox
-- ============================================================================
--
-- onClick(checked) runs when the player clicks it (not on SetChecked).
-- The label is the checkbox's own font string, so it works on clients
-- whose template has no .Text.
--
-- ============================================================================

function ns.UIHelpers:CreateCheckbox(
    parent,
    text,
    tooltipText,
    onClick
)

    local checkbox =
        CreateFrame(
            "CheckButton",
            nil,
            parent,
            "UICheckButtonTemplate"
        )

    checkbox:SetWidth(24)

    checkbox:SetHeight(24)

    -- The game's Options checkbox: a dark square with a gold tick.

    if HasAtlas("checkbox-minimal") and
       HasAtlas("checkmark-minimal") then

        checkbox:SetSize(
            28,
            28
        )

        checkbox:GetNormalTexture():SetAtlas(
            "checkbox-minimal"
        )

        checkbox:GetPushedTexture():SetAtlas(
            "checkbox-minimal"
        )

        checkbox:GetCheckedTexture():SetAtlas(
            "checkmark-minimal"
        )

        checkbox:GetHighlightTexture():SetAtlas(
            "checkbox-minimal"
        )

        checkbox:GetHighlightTexture():SetAlpha(
            0.3
        )

        if HasAtlas("checkmark-minimal-disabled") then

            checkbox:GetDisabledCheckedTexture():SetAtlas(
                "checkmark-minimal-disabled"
            )

        end

    end

    checkbox.Label =
        checkbox:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    checkbox.Label:SetPoint(
        "LEFT",
        checkbox,
        "RIGHT",
        4,
        1
    )

    checkbox.Label:SetText(
        text or ""
    )

    checkbox:SetScript(
        "OnClick",
        function(self)

            if onClick then

                onClick(
                    self:GetChecked() and true or false
                )

            end

        end
    )

    if tooltipText then

        self:BindTooltip(
            checkbox,
            text,
            {
                {
                    text = tooltipText
                }
            }
        )

    end

    return checkbox

end

-- ============================================================================
-- Slider
-- ============================================================================
--
-- Horizontal slider with a title above and the current value beside it.
-- Built by hand (no Blizzard slider template, whose name changes between
-- clients).
--
--   options = {
--       minValue, maxValue, step,
--       format   = "%.2f",              -- value text
--       onChange = function(value) end, -- not called by SetDisplayValue
--   }
--
-- ============================================================================

local SLIDER_BACKDROP = {

    bgFile   = "Interface\\Buttons\\UI-SliderBar-Background",
    edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
    tile     = true,
    tileSize = 8,
    edgeSize = 8,
    insets   = { left = 3, right = 3, top = 6, bottom = 6 },

}

-- ----------------------------------------------------------------------------
-- Game Slider
-- ----------------------------------------------------------------------------
--
-- The game's Options slider (thin bar, diamond handle, arrows at each end)
-- from its MinimalSliderWithSteppersTemplate. Returns nil if this client
-- lacks it or it does not set up as expected; the caller then builds the
-- older slider.
--
-- ----------------------------------------------------------------------------

local function CreateGameSlider(
    parent,
    title,
    width,
    options
)

    if not HasTemplate("MinimalSliderWithSteppersTemplate") or
       not MinimalSliderWithSteppersMixin or
       not MinimalSliderWithSteppersMixin.Event or
       not MinimalSliderWithSteppersMixin.Label then

        return nil

    end

    local valueFormat =
        options.format or "%.2f"

    local holder =
        CreateFrame(
            "Frame",
            nil,
            parent,
            "MinimalSliderWithSteppersTemplate"
        )

    holder:SetWidth(
        width
    )

    local steps =
        math.floor(
            (options.maxValue - options.minValue) / options.step + 0.5
        )

    local formatters = {

        [MinimalSliderWithSteppersMixin.Label.Right] = function(value)

            return string.format(
                valueFormat,
                value
            )

        end,

    }

    local ok =
        pcall(
            holder.Init,
            holder,
            options.minValue,
            options.minValue,
            options.maxValue,
            steps,
            formatters
        )

    if not ok or
       not holder.SetValue then

        holder:Hide()

        return nil

    end

    holder:RegisterCallback(
        MinimalSliderWithSteppersMixin.Event.OnValueChanged,
        function(_, value)

            if not holder.isUpdating and
               options.onChange then

                options.onChange(
                    math.floor(value / options.step + 0.5) * options.step
                )

            end

        end,
        holder
    )

    holder.Title =
        holder:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    holder.Title:SetPoint(
        "BOTTOMLEFT",
        holder,
        "TOPLEFT",
        0,
        4
    )

    holder.Title:SetText(
        title or ""
    )

    -- Sets the value without calling onChange (for refreshing the page).

    function holder:SetDisplayValue(
        value
    )

        self.isUpdating = true

        self:SetValue(
            value
        )

        self.isUpdating = false

    end

    return holder

end

function ns.UIHelpers:CreateSlider(
    parent,
    title,
    width,
    options
)

    local gameSlider =
        CreateGameSlider(
            parent,
            title,
            width,
            options
        )

    if gameSlider then
        return gameSlider
    end

    local slider =
        CreateFrame(
            "Slider",
            nil,
            parent,
            BackdropTemplateMixin and "BackdropTemplate" or nil
        )

    slider:SetOrientation(
        "HORIZONTAL"
    )

    slider:SetWidth(
        width
    )

    slider:SetHeight(
        17
    )

    if slider.SetBackdrop then

        slider:SetBackdrop(
            SLIDER_BACKDROP
        )

    end

    slider:SetThumbTexture(
        "Interface\\Buttons\\UI-SliderBar-Button-Horizontal"
    )

    slider:SetMinMaxValues(
        options.minValue,
        options.maxValue
    )

    slider:SetValueStep(
        options.step
    )

    if slider.SetObeyStepOnDrag then

        slider:SetObeyStepOnDrag(
            true
        )

    end

    slider.Title =
        slider:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    slider.Title:SetPoint(
        "BOTTOMLEFT",
        slider,
        "TOPLEFT",
        0,
        4
    )

    slider.Title:SetText(
        title or ""
    )

    slider.ValueText =
        slider:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    slider.ValueText:SetPoint(
        "LEFT",
        slider,
        "RIGHT",
        8,
        0
    )

    local valueFormat =
        options.format or "%.2f"

    slider:SetScript(
        "OnValueChanged",
        function(self, value)

            -- Snap to the step (older clients ignore SetObeyStepOnDrag).

            value =
                math.floor(value / options.step + 0.5) * options.step

            self.ValueText:SetText(
                string.format(
                    valueFormat,
                    value
                )
            )

            if not self.isUpdating and
               options.onChange then

                options.onChange(
                    value
                )

            end

        end
    )

    -- Sets the value without calling onChange (for refreshing the page).

    function slider:SetDisplayValue(
        value
    )

        self.isUpdating = true

        self:SetValue(
            value
        )

        self.isUpdating = false

    end

    return slider

end


-- ============================================================================
-- Dropdown
-- ============================================================================
--
-- The same control as Mailbox Forever's settings pages: the game's Options
-- dropdown box with gold arrows each side. In its own block so its names
-- don't clash with this file's.
--
-- ============================================================================

do

-- ============================================================================
-- Dropdown
-- ============================================================================
--
-- Lightweight dropdown that does not depend on Blizzard's dropdown menu
-- system, styled like the game's Options dropdowns. A box shows the current
-- value; clicking it opens a list. Gold arrows on each side step to the
-- previous / next option (greyed out at either end). One shared list frame
-- is reused, so only one dropdown is open at a time.
--
-- `width` covers the whole control, arrows included.
--
--   getOptions()               returns { { value = ..., text = "..." }, ... }
--                              (value = nil means "nothing selected")
--   onSelect(dropdown, value)  optional, called after a pick
--   emptyText                  shown when nothing is selected (default "None")
--
--   dropdown:SetSelectedValue(value [, text])
--   dropdown:GetSelectedValue()
--   dropdown:PickValue(value)   select and call onSelect (list / arrows)
--
-- ============================================================================

local DROPDOWN_ROW_HEIGHT = 20

-- Look of the game's own Options dropdowns: the game's box and arrow art
-- where the client has it (checked at run time), otherwise a drawn,
-- bevelled box and arrows in the same style.

-- Sizes measured from the game's own Options dropdown (box 220 x 25,
-- arrows 26 x 25).

local DROPDOWN_HEIGHT = 25
local STEP_WIDTH      = 26

-- The game's atlas art has transparent padding round it (the box art is
-- 150 x 38, the arrows 38 x 38), so it is drawn larger than its frame,
-- as the game does: the visible box and arrows then match the game while
-- the frames (what you click, and the row layout) keep the sizes above.

local ART_HEIGHT     = 38
local STEP_ART_WIDTH = 38
local BOX_ART_OUTSET = 9   -- extra art width on each side of the box
local DROPDOWN_GAP    = 6

local DROPDOWN_BORDER       = { 0.55, 0.55, 0.55, 1 }
local DROPDOWN_BORDER_HOVER = { 1.00, 0.82, 0.00, 1 }

local BOX_LOOK = {

    top    = 0.32,
    bottom = 0.13,
    alpha  = 1,
    border = DROPDOWN_BORDER,

}

local STEP_LOOK = {

    top    = 0.20,
    bottom = 0.06,
    alpha  = 1,
    border = { 0.70, 0.55, 0.15, 1 },

}

local LIST_LOOK = {

    top    = 0.10,
    bottom = 0.03,
    alpha  = 0.97,
    border = { 0.60, 0.50, 0.25, 1 },

}

local SELECTED_TEXT = { 1.00, 0.82, 0.00 }

local WHITE_TEXTURE =
    "Interface\\Buttons\\WHITE8X8"

-- Arrow art. The character-creation arrows match the Options window; they
-- are atlases, so check the client has them (C_Texture.GetAtlasInfo) and
-- otherwise draw a bevelled square holding the gold chevron from the
-- spellbook page arrows, which every client has.

local STEP_ATLAS = {

    back = "charactercreate-customize-backbutton",
    next = "charactercreate-customize-nextbutton",

}

-- The box's own art (normal, hover, list open), from the same set. Checked
-- the same way; without it the box is drawn (DrawDropdownFrame).

local BOX_ATLAS = {

    normal = "charactercreate-customize-dropdownbox",
    hover  = "charactercreate-customize-dropdownbox-hover",
    open   = "charactercreate-customize-dropdownbox-open",

}

local STEP_TEXTURE = {

    back = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage",
    next = "Interface\\Buttons\\UI-SpellbookIcon-NextPage",

}

local function HasAtlas(
    atlas
)

    return C_Texture and
           C_Texture.GetAtlasInfo and
           C_Texture.GetAtlasInfo(atlas) ~= nil

end

-- ----------------------------------------------------------------------------
-- Drawn Frame (box, arrows and list)
-- ----------------------------------------------------------------------------
--
-- A bevelled panel like the Options window's: a dark outer line, a coloured
-- inner line, a fill that runs from lighter at the top to darker at the
-- bottom, and a faint highlight along the top edge. Returns the inner line's
-- textures so the caller can recolour them (hover).
--
--   look = { top = 0.30, bottom = 0.12, alpha = 1, border = { r, g, b, a } }
--
-- ----------------------------------------------------------------------------

local function SetDropdownBorderColor(
    border,
    color
)

    for _, edge in ipairs(
        border
    ) do

        edge:SetVertexColor(
            color[1],
            color[2],
            color[3],
            color[4]
        )

    end

end

-- Four 1-pixel lines just inside the frame's edge (inset pixels in).

local function DrawEdges(
    frame,
    inset,
    layer,
    color
)

    local edges = {

        { "TOPLEFT",    inset,  -inset, "TOPRIGHT",    -inset, -inset, "h" },
        { "BOTTOMLEFT", inset,  inset,  "BOTTOMRIGHT", -inset, inset,  "h" },
        { "TOPLEFT",    inset,  -inset, "BOTTOMLEFT",  inset,  inset,  "v" },
        { "TOPRIGHT",   -inset, -inset, "BOTTOMRIGHT", -inset, inset,  "v" },

    }

    local lines = {}

    for _, edge in ipairs(
        edges
    ) do

        local line =
            frame:CreateTexture(
                nil,
                layer
            )

        line:SetTexture(
            WHITE_TEXTURE
        )

        line:SetPoint(
            edge[1],
            frame,
            edge[1],
            edge[2],
            edge[3]
        )

        line:SetPoint(
            edge[4],
            frame,
            edge[4],
            edge[5],
            edge[6]
        )

        if edge[7] == "h" then

            line:SetHeight(1)

        else

            line:SetWidth(1)

        end

        table.insert(
            lines,
            line
        )

    end

    SetDropdownBorderColor(
        lines,
        color
    )

    return lines

end

-- Fill from `top` shade to `bottom` shade. Uses a smooth gradient where the
-- client's SetGradient takes colour objects; otherwise two bands.

local function DrawShadedFill(
    frame,
    look
)

    local fill =
        frame:CreateTexture(
            nil,
            "BACKGROUND"
        )

    fill:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        2,
        -2
    )

    fill:SetPoint(
        "BOTTOMRIGHT",
        frame,
        "BOTTOMRIGHT",
        -2,
        2
    )

    fill:SetTexture(
        WHITE_TEXTURE
    )

    local smooth =
        CreateColor and
        pcall(
            fill.SetGradient,
            fill,
            "VERTICAL",
            CreateColor(
                look.bottom,
                look.bottom,
                look.bottom,
                look.alpha
            ),
            CreateColor(
                look.top,
                look.top,
                look.top,
                look.alpha
            )
        )

    if smooth then
        return
    end

    -- Two bands: the lower half darker.

    fill:SetVertexColor(
        look.top,
        look.top,
        look.top,
        look.alpha
    )

    local lower =
        frame:CreateTexture(
            nil,
            "BACKGROUND",
            nil,
            1
        )

    lower:SetTexture(
        WHITE_TEXTURE
    )

    lower:SetPoint(
        "TOPLEFT",
        frame,
        "LEFT",
        2,
        0
    )

    lower:SetPoint(
        "BOTTOMRIGHT",
        frame,
        "BOTTOMRIGHT",
        -2,
        2
    )

    lower:SetVertexColor(
        look.bottom,
        look.bottom,
        look.bottom,
        look.alpha
    )

end

local function DrawDropdownFrame(
    frame,
    look
)

    DrawShadedFill(
        frame,
        look
    )

    -- Dark outer line.

    DrawEdges(
        frame,
        0,
        "BORDER",
        { 0, 0, 0, 0.9 }
    )

    -- Faint highlight along the top, inside the coloured line.

    local shine =
        frame:CreateTexture(
            nil,
            "ARTWORK"
        )

    shine:SetTexture(
        WHITE_TEXTURE
    )

    shine:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        2,
        -2
    )

    shine:SetPoint(
        "TOPRIGHT",
        frame,
        "TOPRIGHT",
        -2,
        -2
    )

    shine:SetHeight(1)

    shine:SetVertexColor(
        1,
        1,
        1,
        0.18
    )

    -- Coloured inner line.

    return DrawEdges(
        frame,
        1,
        "BORDER",
        look.border
    )

end

-- ----------------------------------------------------------------------------
-- Step Button (gold arrow, "back" or "next")
-- ----------------------------------------------------------------------------

local function CreateStepButton(
    parent,
    direction
)

    local button =
        CreateFrame(
            "Button",
            nil,
            parent
        )

    button:SetSize(
        STEP_WIDTH,
        DROPDOWN_HEIGHT
    )

    local atlas =
        STEP_ATLAS[direction]

    if HasAtlas(atlas) then

        button:SetNormalAtlas(
            atlas
        )

        if HasAtlas(atlas .. "-down") then

            button:SetPushedAtlas(
                atlas .. "-down"
            )

        end

        if HasAtlas(atlas .. "-disabled") then

            button:SetDisabledAtlas(
                atlas .. "-disabled"
            )

        end

        button:SetHighlightAtlas(
            atlas,
            "ADD"
        )

        -- Draw the art at its own size, centred on the smaller button.

        for _, art in ipairs({
            button:GetNormalTexture(),
            button:GetPushedTexture(),
            button:GetDisabledTexture(),
            button:GetHighlightTexture(),
        }) do

            if art then

                art:ClearAllPoints()

                art:SetPoint(
                    "CENTER",
                    button,
                    "CENTER",
                    0,
                    0
                )

                art:SetSize(
                    STEP_ART_WIDTH,
                    ART_HEIGHT
                )

            end

        end

    else

        -- Bevelled square with the page arrow's middle (its gold
        -- chevron) cut out of the spellbook button art.

        DrawDropdownFrame(
            button,
            STEP_LOOK
        )

        local path =
            STEP_TEXTURE[direction]

        button:SetNormalTexture(
            path .. "-Up"
        )

        button:SetPushedTexture(
            path .. "-Down"
        )

        for _, art in ipairs({
            button:GetNormalTexture(),
            button:GetPushedTexture(),
        }) do

            art:ClearAllPoints()

            art:SetPoint(
                "TOPLEFT",
                button,
                "TOPLEFT",
                2,
                -2
            )

            art:SetPoint(
                "BOTTOMRIGHT",
                button,
                "BOTTOMRIGHT",
                -2,
                2
            )

            art:SetTexCoord(
                0.22,
                0.78,
                0.22,
                0.78
            )

        end

        button:SetHighlightTexture(
            WHITE_TEXTURE,
            "ADD"
        )

        button:GetHighlightTexture():SetVertexColor(
            1,
            1,
            1,
            0.12
        )

    end

    -- Without disabled art, grey the arrow out when it can't step further.

    button:HookScript(
        "OnDisable",
        function(self)

            self:GetNormalTexture():SetDesaturated(
                true
            )

            self:GetNormalTexture():SetAlpha(
                0.5
            )

        end
    )

    button:HookScript(
        "OnEnable",
        function(self)

            self:GetNormalTexture():SetDesaturated(
                false
            )

            self:GetNormalTexture():SetAlpha(
                1
            )

        end
    )

    return button

end

local dropdownList = nil

-- Show the box as normal, hovered or open (list showing).

local function UpdateBoxLook(
    box
)

    local open =
        dropdownList and
        dropdownList:IsShown() and
        dropdownList.Owner == box.Owner

    if box.boxArt then

        local state =
            (open and "open") or
            (box.isHovered and "hover") or
            "normal"

        box.boxArt:SetAtlas(
            BOX_ATLAS[state]
        )

    else

        SetDropdownBorderColor(
            box.boxBorder,
            (open or box.isHovered) and
            DROPDOWN_BORDER_HOVER or
            DROPDOWN_BORDER
        )

    end

end

local function CloseDropdownList()

    if dropdownList then

        local owner =
            dropdownList.Owner

        dropdownList.Owner = nil

        dropdownList:Hide()

        if owner then

            UpdateBoxLook(
                owner.Box
            )

        end

    end

end

local function OnDropdownRowClick(
    row
)

    local dropdown =
        dropdownList.Owner

    CloseDropdownList()

    if not dropdown then
        return
    end

    dropdown:PickValue(
        row.value
    )

end

local function CreateDropdownRow(
    list,
    index
)

    local row =
        CreateFrame(
            "Button",
            nil,
            list
        )

    row:SetHeight(
        DROPDOWN_ROW_HEIGHT
    )

    row:SetPoint(
        "TOPLEFT",
        list,
        "TOPLEFT",
        4,
        -4 - ((index - 1) * DROPDOWN_ROW_HEIGHT)
    )

    row:SetPoint(
        "RIGHT",
        list,
        "RIGHT",
        -4,
        0
    )

    row:SetHighlightTexture(
        "Interface\\QuestFrame\\UI-QuestTitleHighlight",
        "ADD"
    )

    row.Label =
        row:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    row.Label:SetPoint(
        "LEFT",
        row,
        "LEFT",
        6,
        0
    )

    row:SetScript(
        "OnClick",
        OnDropdownRowClick
    )

    return row

end

local function GetDropdownList()

    if dropdownList then
        return dropdownList
    end

    local list =
        CreateFrame(
            "Frame",
            addonName .. "DropdownList",
            UIParent
        )

    list:SetFrameStrata(
        "FULLSCREEN_DIALOG"
    )

    list:EnableMouse(
        true
    )

    DrawDropdownFrame(
        list,
        LIST_LOOK
    )

    list.Rows = {}

    list:Hide()

    dropdownList = list

    return list

end

local function OpenDropdownList(
    dropdown
)

    local list =
        GetDropdownList()

    -- Clicking the same dropdown again closes it.

    if list:IsShown() and
       list.Owner == dropdown then

        CloseDropdownList()

        return

    end

    local options =
        dropdown.GetOptions() or {}

    for index, option in ipairs(
        options
    ) do

        local row =
            list.Rows[index]

        if not row then

            row =
                CreateDropdownRow(
                    list,
                    index
                )

            list.Rows[index] =
                row

        end

        row.value =
            option.value

        row.Label:SetText(
            option.text
        )

        -- The current choice in gold, the rest in white.

        if option.value == dropdown.selectedValue then

            row.Label:SetTextColor(
                SELECTED_TEXT[1],
                SELECTED_TEXT[2],
                SELECTED_TEXT[3]
            )

        else

            row.Label:SetTextColor(
                1,
                1,
                1
            )

        end

        row:Show()

    end

    for index = #options + 1, #list.Rows do

        list.Rows[index]:Hide()

    end

    list:SetWidth(
        dropdown.Box:GetWidth()
    )

    list:SetHeight(
        (#options * DROPDOWN_ROW_HEIGHT) + 8
    )

    list:ClearAllPoints()

    list:SetPoint(
        "TOPLEFT",
        dropdown.Box,
        "BOTTOMLEFT",
        0,
        -2
    )

    list.Owner =
        dropdown

    list:Show()

    UpdateBoxLook(
        dropdown.Box
    )

end

-- Forever dropdown version: 1.1 (keep the copies in Mailbox Forever,
-- Bank-it Forever and Profession Toolkit Forever identical; the offline
-- test checks this line).

function ns.UIHelpers:CreateDropdown(
    parent,
    width,
    getOptions,
    onSelect,
    emptyText
)

    -- The whole control (arrows included) fits in `width`.

    local holder =
        CreateFrame(
            "Frame",
            nil,
            parent
        )

    holder:SetWidth(
        width
    )

    holder:SetHeight(
        DROPDOWN_HEIGHT
    )

    local back =
        CreateStepButton(
            holder,
            "back"
        )

    back:SetPoint(
        "LEFT",
        holder,
        "LEFT",
        0,
        0
    )

    local nextButton =
        CreateStepButton(
            holder,
            "next"
        )

    nextButton:SetPoint(
        "RIGHT",
        holder,
        "RIGHT",
        0,
        0
    )

    -- -----------------------------------------------------------------------
    -- Box (click to open the list)
    -- -----------------------------------------------------------------------

    local dropdown =
        CreateFrame(
            "Button",
            nil,
            holder
        )

    dropdown:SetPoint(
        "TOPLEFT",
        back,
        "TOPRIGHT",
        DROPDOWN_GAP,
        0
    )

    dropdown:SetPoint(
        "BOTTOMRIGHT",
        nextButton,
        "BOTTOMLEFT",
        -DROPDOWN_GAP,
        0
    )

    -- The game's own box art where the client has it, else drawn.

    if HasAtlas(BOX_ATLAS.normal) and
       HasAtlas(BOX_ATLAS.hover) and
       HasAtlas(BOX_ATLAS.open) then

        dropdown.boxArt =
            dropdown:CreateTexture(
                nil,
                "BACKGROUND"
            )

        -- Larger than the box, as for the arrows (see ART_HEIGHT).

        local outsetY =
            (ART_HEIGHT - DROPDOWN_HEIGHT) / 2

        dropdown.boxArt:SetPoint(
            "TOPLEFT",
            dropdown,
            "TOPLEFT",
            -BOX_ART_OUTSET,
            outsetY
        )

        dropdown.boxArt:SetPoint(
            "BOTTOMRIGHT",
            dropdown,
            "BOTTOMRIGHT",
            BOX_ART_OUTSET,
            -outsetY
        )

        dropdown.boxArt:SetAtlas(
            BOX_ATLAS.normal
        )

    else

        dropdown.boxBorder =
            DrawDropdownFrame(
                dropdown,
                BOX_LOOK
            )

    end

    local label =
        dropdown:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    label:SetPoint(
        "LEFT",
        dropdown,
        "LEFT",
        6,
        0
    )

    label:SetPoint(
        "RIGHT",
        dropdown,
        "RIGHT",
        -6,
        0
    )

    label:SetJustifyH(
        "CENTER"
    )

    label:SetTextColor(
        1.00,
        0.96,
        0.82
    )

    label:SetWordWrap(
        false
    )

    dropdown:SetFontString(
        label
    )

    dropdown:SetScript(
        "OnEnter",
        function(self)

            self.isHovered = true

            UpdateBoxLook(
                self
            )

        end
    )

    dropdown:SetScript(
        "OnLeave",
        function(self)

            self.isHovered = false

            UpdateBoxLook(
                self
            )

        end
    )

    -- -----------------------------------------------------------------------
    -- Public API (on the holder, which callers position)
    -- -----------------------------------------------------------------------

    holder.Box        = dropdown
    holder.BackButton = back
    holder.NextButton = nextButton
    holder.GetOptions = getOptions
    holder.OnSelect   = onSelect
    holder.EmptyText  = emptyText or "None"

    dropdown.Owner = holder

    -- Position of the current value in the option list (nil if not listed).

    local function FindSelectedIndex(
        options
    )

        for index, option in ipairs(
            options
        ) do

            if option.value == holder.selectedValue then

                return index

            end

        end

        return nil

    end

    local function UpdateStepButtons()

        local options =
            holder.GetOptions() or {}

        local index =
            FindSelectedIndex(
                options
            )

        back:SetEnabled(
            index ~= nil and
            index > 1
        )

        nextButton:SetEnabled(
            #options > 0 and
            (index == nil or index < #options)
        )

    end

    function holder:SetSelectedValue(
        value,
        text
    )

        if value == "" then
            value = nil
        end

        self.selectedValue =
            value

        if value == nil then

            dropdown:SetText(
                "|cff808080" ..
                self.EmptyText ..
                "|r"
            )

        else

            -- No text given: use the matching option's text, if any.

            if not text and
               self.GetOptions then

                for _, option in ipairs(
                    self.GetOptions() or {}
                ) do

                    if option.value == value then

                        text = option.text

                        break

                    end

                end

            end

            dropdown:SetText(
                text or
                tostring(value)
            )

        end

        UpdateStepButtons()

    end

    function holder:GetSelectedValue()

        return self.selectedValue

    end

    -- Pick a value the way a list click does (updates, then OnSelect).

    function holder:PickValue(
        value
    )

        self:SetSelectedValue(
            value
        )

        if self.OnSelect then

            self.OnSelect(
                self,
                value
            )

        end

    end

    -- -----------------------------------------------------------------------
    -- Arrows step through the options in list order
    -- -----------------------------------------------------------------------

    local function Step(
        direction
    )

        CloseDropdownList()

        local options =
            holder.GetOptions() or {}

        local index =
            FindSelectedIndex(
                options
            )

        if index then

            index = index + direction

        else

            index = 1

        end

        local option =
            options[index]

        if option then

            holder:PickValue(
                option.value
            )

        end

    end

    back:SetScript(
        "OnClick",
        function()

            Step(
                -1
            )

        end
    )

    nextButton:SetScript(
        "OnClick",
        function()

            Step(
                1
            )

        end
    )

    dropdown:SetScript(
        "OnClick",
        function()

            OpenDropdownList(
                holder
            )

        end
    )

    -- Never leave the list floating when the dropdown's window closes.

    holder:SetScript(
        "OnHide",
        function(self)

            if dropdownList and
               dropdownList.Owner == self then

                CloseDropdownList()

            end

        end
    )

    -- Starting state. Callers set the real value with SetSelectedValue
    -- (getOptions may not be ready to call until this returns).

    dropdown:SetText(
        "|cff808080" ..
        holder.EmptyText ..
        "|r"
    )

    back:SetEnabled(
        false
    )

    return holder

end


end
