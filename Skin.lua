-- ============================================================================
-- Bank-it Forever
-- Skin.lua
--
-- Skins from the Skin-it Forever library (its own addon; the
-- CurseForge app installs it). Without that folder nothing here changes anything.
--
-- "Default" is Bank-it Forever's own look (the game's framed window and red
-- buttons) and where every player starts. The skin only changes when the
-- player picks one on the Style page, or turns on "use this skin in all
-- Forever addons" on any addon's Style page.
--
-- Painted by a skin:
--   window        background and border (the template's frame art is hidden)
--   title bar     30 high: title on the left in the larger font, close
--                 button at the right (same layout as the other Forever
--                 addons)
--   help text     body text, with "Left-click" / "Right-click" in the
--                 skin's highlight colour
--   headings      profession names
--   buttons       category buttons, "All Categories" (main button), Stop
--   status line   "Bank" / "Guild bank" under the buttons
--
-- ============================================================================

local addonName, ns = ...

local L = ns.L

ns.Skin = {
    name    = "Default",
    current = nil,
}

local Skin = ns.Skin

local WHITE_TEXTURE =
    "Interface\\Buttons\\WHITE8X8"

local TITLE_BAR_HEIGHT = 30

-- ============================================================================
-- Library
-- ============================================================================

function Skin.HasLibrary()

    return type(SkinItForever) == "table" and
           SkinItForever.Resolve ~= nil

end

local function Resolve()

    Skin.name    = "Default"
    Skin.current = nil

    if not Skin.HasLibrary() or
       not ns.db then

        return

    end

    Skin.name,
    Skin.current =
        SkinItForever:Resolve(
            ns.db.skin or "Default"
        )

end

local function Color(
    token
)

    return SkinItForever:GetColor(
        Skin.current,
        token
    )

end

-- Bank-it Forever's own look, shaped like a skin, for the Style page
-- preview when "Default" is chosen (the game's dark framed window).

function Skin.DefaultLook()

    local gold  = { 1, 0.82, 0, 1 }
    local white = { 1, 1, 1, 1 }
    local grey  = { 0.6, 0.6, 0.6, 1 }
    local panel = { 0.06, 0.06, 0.06, 0.95 }

    return {
        isDefaultLook = true,
        gameButtons   = true,
        colors        = {
            windowBg         = panel,
            windowBorder     = grey,
            titleBg          = { 0.16, 0.16, 0.16, 1 },
            titleLine        = { 0.35, 0.35, 0.35, 1 },
            titleText        = white,
            footerBg         = panel,
            line             = { 0.35, 0.35, 0.35, 1 },
            helpDivider      = { 1, 1, 1, 0.25 },
            text             = white,
            mutedText        = { 0.75, 0.75, 0.75, 1 },
            sectionText      = gold,
            accent           = { 0, 1, 0, 1 },
            countText        = white,
            good             = { 0.3, 1, 0.3, 1 },
            warn             = { 1, 0.6, 0.2, 1 },
            bad              = { 1, 0.3, 0.3, 1 },
            tileBg           = { 0.1, 0.1, 0.1, 1 },
            tileBorder       = { 0.3, 0.3, 0.3, 1 },
            tileActiveBg     = { 0.12, 0.1, 0.05, 1 },
            tileActiveBorder = gold,
            tileBar          = { 0, 0, 0, 0 },
            boxBg            = { 0.1, 0.1, 0.1, 1 },
            boxBorder        = { 0.3, 0.3, 0.3, 1 },
            boxTitleBg       = { 0.16, 0.16, 0.16, 1 },
            iconFrame        = grey,
        },
    }

end

-- ============================================================================
-- Text
-- ============================================================================

local function PaintText(
    fontString,
    color
)

    if not fontString then
        return
    end

    if Skin.HasLibrary() and
       SkinItForever.PaintText then

        -- Colour plus the skin's text shadow (SkinItForever 1.2.0+).

        SkinItForever:PaintText(
            fontString,
            color,
            Skin.current
        )

    elseif color then

        fontString:SetTextColor(
            color[1],
            color[2],
            color[3],
            color[4] or 1
        )

    end

end

local function Code(
    color
)

    return "|cff" ..
           SkinItForever.ToHex(color):sub(1, 6)

end

-- ============================================================================
-- Window Art
-- ============================================================================
--
-- Under a skin the template's art is hidden and plain textures take its
-- place: background, four 1-pixel edges, title bar and the line under it.
--
-- ============================================================================

local function GetArt(
    f
)

    local art =
        rawget(f, "skinArt")

    if art then
        return art
    end

    local function Fill(
        layer,
        sublevel
    )

        local texture =
            f:CreateTexture(
                nil,
                layer,
                nil,
                sublevel
            )

        texture:SetTexture(
            WHITE_TEXTURE
        )

        texture:Hide()

        return texture

    end

    art = {}

    art.bg =
        Fill(
            "BACKGROUND",
            -8
        )

    art.bg:SetAllPoints(
        f
    )

    art.edges = {}

    local sides = {
        { "TOPLEFT",    "TOPRIGHT",    true  },
        { "BOTTOMLEFT", "BOTTOMRIGHT", true  },
        { "TOPLEFT",    "BOTTOMLEFT",  false },
        { "TOPRIGHT",   "BOTTOMRIGHT", false },
    }

    for index, side in ipairs(
        sides
    ) do

        local edge =
            Fill(
                "BORDER",
                -8
            )

        edge:SetPoint(
            side[1],
            f,
            side[1],
            0,
            0
        )

        edge:SetPoint(
            side[2],
            f,
            side[2],
            0,
            0
        )

        if side[3] then

            edge:SetHeight(
                1
            )

        else

            edge:SetWidth(
                1
            )

        end

        art.edges[index] = edge

    end

    art.strip =
        Fill(
            "BACKGROUND",
            -7
        )

    art.strip:SetPoint(
        "TOPLEFT",
        f,
        "TOPLEFT",
        1,
        -1
    )

    art.strip:SetPoint(
        "TOPRIGHT",
        f,
        "TOPRIGHT",
        -1,
        -1
    )

    art.strip:SetHeight(
        TITLE_BAR_HEIGHT
    )

    art.stripLine =
        Fill(
            "BORDER",
            -7
        )

    art.stripLine:SetPoint(
        "TOPLEFT",
        art.strip,
        "BOTTOMLEFT",
        0,
        0
    )

    art.stripLine:SetPoint(
        "TOPRIGHT",
        art.strip,
        "BOTTOMRIGHT",
        0,
        0
    )

    art.stripLine:SetHeight(
        1
    )

    f.skinArt = art

    return art

end

local function SetColor(
    texture,
    color
)

    if color then

        texture:SetVertexColor(
            color[1],
            color[2],
            color[3],
            color[4] or 1
        )

    end

end

local function ShowTemplate(
    f,
    shown
)

    for _, texture in ipairs(
        f.templateTextures or {}
    ) do

        texture:SetShown(
            shown
        )

    end

    for _, child in ipairs(
        f.templateFrames or {}
    ) do

        child:SetShown(
            shown
        )

    end

end

-- ============================================================================
-- Title
-- ============================================================================
--
-- On the left in the larger font, like the other Forever addons: under a
-- skin in its 30-high title bar and title colour, in Default in the
-- template's own title bar, white as the game draws it.
--
-- ============================================================================

local function PaintTitle(
    f
)

    local title =
        f.title

    if not title then
        return
    end

    title:ClearAllPoints()

    if Skin.current then

        title:SetFontObject(
            GameFontNormalLarge
        )

        title:SetPoint(
            "LEFT",
            f,
            "TOPLEFT",
            12,
            -(1 + TITLE_BAR_HEIGHT / 2)
        )

        PaintText(
            title,
            Color("titleText")
        )

    else

        -- Same layout in the template's own title bar (about 22 high).

        title:SetFontObject(
            GameFontHighlightLarge
        )

        title:SetPoint(
            "LEFT",
            f,
            "TOPLEFT",
            12,
            -12
        )

        PaintText(
            title,
            {
                1,
                1,
                1,
                1,
            }
        )

    end

end

-- ============================================================================
-- Close Button
-- ============================================================================
--
-- Under a skin it is centred in the 30-high title bar with the same space
-- above it as to its right (as in Profession Toolkit). Default puts it back
-- where the window template had it.
--
-- ============================================================================

local CLOSE_SIZE = 26

local function PlaceClose(
    f,
    close
)

    if not rawget(close, "bifPoints") then

        local points = {}

        for index = 1, close:GetNumPoints() do

            points[index] = { close:GetPoint(index) }

        end

        close.bifPoints = points

        close.bifSize = {
            close:GetWidth(),
            close:GetHeight(),
        }

    end

    close:ClearAllPoints()

    if Skin.current then

        close:SetSize(
            CLOSE_SIZE,
            CLOSE_SIZE
        )

        -- The drawn square is 3 in from each side of the button, so this
        -- leaves 6 above and 6 to the right.

        close:SetPoint(
            "RIGHT",
            f,
            "TOPRIGHT",
            -3,
            -(1 + TITLE_BAR_HEIGHT / 2)
        )

    else

        close:SetSize(
            close.bifSize[1],
            close.bifSize[2]
        )

        for _, point in ipairs(
            close.bifPoints
        ) do

            close:SetPoint(
                unpack(point)
            )

        end

    end

end

-- ============================================================================
-- Apply To Window
-- ============================================================================

-- The window itself: frame art, title and close button. Shared by the
-- panel and the advanced-mode item list (Picker.lua).

local function PaintFrame(
    f
)

    local skin =
        Skin.current

    local art =
        GetArt(
            f
        )

    -- Frame art: the template's in Default, plain colours under a skin.

    ShowTemplate(
        f,
        skin == nil
    )

    art.bg:SetShown(skin ~= nil)
    art.strip:SetShown(skin ~= nil)
    art.stripLine:SetShown(skin ~= nil)

    for _, edge in ipairs(
        art.edges
    ) do

        edge:SetShown(
            skin ~= nil
        )

    end

    if skin then

        SetColor(art.bg, Color("windowBg"))
        SetColor(art.strip, Color("titleBg"))
        SetColor(art.stripLine, Color("titleLine"))

        for _, edge in ipairs(
            art.edges
        ) do

            SetColor(
                edge,
                Color("windowBorder")
            )

        end

    end

    PaintTitle(
        f
    )

    -- The template's close button (the backup window style has none).

    local close =
        rawget(f, "CloseButton")

    if type(close) == "table" then

        PlaceClose(
            f,
            close
        )

        SkinItForever:SkinClose(
            close,
            skin
        )

    end

end

function Skin.ApplyToWindow()

    local f =
        ns.MainFrame

    if not f then
        return
    end

    local skin =
        Skin.current

    PaintFrame(
        f
    )

    -- Help text: "Left-click" / "Right-click" in the skin's highlight
    -- colour, the rest in its muted colour. Default: the original text.

    if f.help then

        if skin then

            local accent =
                Code(Color("accent"))

            local text =
                L["PANEL_HELP"]:gsub(
                    "|c%x%x%x%x%x%x%x%x",
                    accent
                )

            f.help:SetText(
                text
            )

            -- Help text has its own colour (Muted text until the skin
            -- sets it; older SkinItForever versions only have Muted text).
            PaintText(
                f.help,
                Color("hintText") or Color("mutedText")
            )

        else

            f.help:SetText(
                L["PANEL_HELP"]
            )

            PaintText(
                f.help,
                {
                    1,
                    1,
                    1,
                    1,
                }
            )

        end

    end

    -- The line under the help text: its own colour under a skin (Mailbox
    -- Forever's divider colour on older SkinItForever versions).

    if f.helpDivider then

        SetColor(
            f.helpDivider,
            skin and (Color("helpDivider") or Color("line")) or {
                1,
                1,
                1,
                0.25,
            }
        )

    end

    for _, header in ipairs(
        f.headers or {}
    ) do

        PaintText(
            header,
            skin and (Color("professionHeading") or Color("sectionText")) or {
                1,
                0.82,
                0,
                1,
            }
        )

    end

    -- The status line has its own colour (Text until a skin sets it;
    -- older SkinItForever versions only have Text).
    PaintText(
        f.status,
        skin and (Color("bankStatusText") or Color("text")) or {
            1,
            1,
            1,
            1,
        }
    )

    -- Buttons: Default and Blizzard keep the game's red buttons.

    for _, button in ipairs(
        ns.MainButtons or {}
    ) do

        SkinItForever:SkinButton(
            button,
            skin,
            button == f.allButton and "primary" or "normal",
            addonName
        )

    end

    SkinItForever:SkinButton(
        f.stop,
        skin,
        "normal",
        addonName
    )

    Skin.ApplyToPicker()

end

-- The advanced-mode item list (Picker.lua), once it's built.

function Skin.ApplyToPicker()

    if not Skin.HasLibrary() or
       not ns.PickerFrame then

        return

    end

    local f =
        ns.PickerFrame()

    if not f then
        return
    end

    local skin =
        Skin.current

    PaintFrame(
        f
    )

    PaintText(
        f.empty,
        skin and (Color("mutedText") or Color("text")) or {
            0.5,
            0.5,
            0.5,
            1,
        }
    )

    SkinItForever:SkinButton(
        f.action,
        skin,
        "primary",
        addonName
    )

end

-- ============================================================================
-- Apply / Register
-- ============================================================================

function Skin.Apply()

    Resolve()

    if Skin.HasLibrary() then

        Skin.ApplyToWindow()

    end

    if ns.RefreshStylePanel then

        ns.RefreshStylePanel()

    end

end

-- Called once the window is built (UI.lua).

function Skin.Register()

    if not Skin.HasLibrary() then
        return
    end

    SkinItForever:RegisterAddon(
        addonName,
        "Bank-it Forever",
        function()

            Skin.Apply()

        end,
        function(
            oldName,
            newName
        )

            if ns.db.skin == oldName then

                ns.db.skin =
                    newName

            end

        end
    )

    Skin.Apply()

end
