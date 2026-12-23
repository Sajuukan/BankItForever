-- ============================================================================
-- Bank-it Forever
-- StylePanel.lua
--
-- Options > AddOns > Bank-it Forever > Style
--
--   Skin                 Default (Bank-it Forever's own look), the built-in
--                        skins and any custom skins
--   Use this skin in     shares the skin with Profession Toolkit Forever
--   all Forever addons   and Mailbox Forever; turning it off sends them back
--                        to their own skins
--   Edit skins...        opens the Skin-it Forever editor (/fskins)
--
-- Skins need the Skin-it Forever library (its own addon; the
-- CurseForge app installs it). Without it the page says so and changes nothing.
--
-- ============================================================================

local addonName, ns = ...

local L = ns.L

local COLUMN_LEFT   = 25
local CONTROL_X     = 175
local DROPDOWN_WIDTH = 300

-- ============================================================================
-- Shown Skin
-- ============================================================================
--
-- The shared skin while "all Forever addons" is on, otherwise Bank-it
-- Forever's own choice.
--
-- ============================================================================

local function ShownSkinName()

    local FS =
        SkinItForever

    if FS:IsUnified() then

        return FS:GetUnifiedSkin()

    end

    local own =
        ns.db.skin or FS.DEFAULT

    if not FS:Exists(own) then

        return FS.DEFAULT

    end

    return own

end

local function SkinText(
    name
)

    if name == SkinItForever.DEFAULT then

        -- Short, so it fits the dropdown box; the page text explains it.

        return L["Default (own look)"]

    end

    return name

end

local function GetSkinOptions()

    local options = {}

    for _, name in ipairs(
        SkinItForever:GetSkinNames()
    ) do

        table.insert(
            options,
            {
                value = name,
                text  = SkinText(name),
            }
        )

    end

    return options

end

local function ChooseSkin(
    name
)

    local FS =
        SkinItForever

    if FS:IsUnified() then

        -- Changes the shared skin; every addon follows.

        FS:SetUnified(
            true,
            name
        )

        return

    end

    ns.db.skin =
        name

    ns.Skin.Apply()

end

-- ============================================================================
-- Build
-- ============================================================================

local function CreateSkinRow(
    frame,
    anchor
)

    local label =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    label:SetPoint(
        "TOPLEFT",
        anchor,
        "BOTTOMLEFT",
        0,
        -28
    )

    label:SetText(
        L["Skin"]
    )

    local dropdown =
        ns.UIHelpers:CreateDropdown(
            frame,
            DROPDOWN_WIDTH,
            GetSkinOptions,
            function(_, value)

                ChooseSkin(
                    value
                )

            end
        )

    -- Same column as the dropdowns on the settings page.

    dropdown:SetPoint(
        "LEFT",
        label,
        "LEFT",
        CONTROL_X - COLUMN_LEFT,
        0
    )

    frame.SkinDropdown =
        dropdown

    return label

end

local function CreateUnifyRow(
    frame,
    anchor
)

    local checkbox =
        ns.UIHelpers:CreateCheckbox(
            frame,
            L["Use this skin in all Profession Toolkit addons"],
            L["STYLE_UNIFY_NOTE"],
            function(checked)

                local FS =
                    SkinItForever

                if checked then

                    -- The other addons take this page's skin.

                    FS:SetUnified(
                        true,
                        ShownSkinName()
                    )

                else

                    -- Keep this skin here; the others go back to theirs.

                    ns.db.skin =
                        FS:GetUnifiedSkin()

                    FS:SetUnified(
                        false
                    )

                end

            end
        )

    checkbox:SetPoint(
        "TOPLEFT",
        anchor,
        "BOTTOMLEFT",
        -4,
        -24
    )

    frame.UnifyCheckbox =
        checkbox

    local note =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    note:SetPoint(
        "TOPLEFT",
        checkbox,
        "BOTTOMLEFT",
        28,
        -2
    )

    note:SetWidth(
        520
    )

    note:SetJustifyH(
        "LEFT"
    )

    note:SetText(
        L["STYLE_UNIFY_NOTE"]
    )

    return note

end

local function CreateEditRow(
    frame,
    anchor
)

    local button =
        ns.UIHelpers:CreateButton(
            frame,
            140,
            22,
            L["Edit skins..."]
        )

    button:SetPoint(
        "TOPLEFT",
        anchor,
        "BOTTOMLEFT",
        -24,
        -26
    )

    button:SetScript(
        "OnClick",
        function()

            SkinItForever:OpenEditor(
                ShownSkinName(),
                addonName
            )

        end
    )

    local note =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    note:SetPoint(
        "LEFT",
        button,
        "RIGHT",
        10,
        0
    )

    note:SetText(
        L["Copy a skin, change its colours, or share it as text (/fskins)."]
    )

    return button

end

-- The game closes other windows while Settings is open, so the chosen
-- skin is shown here on a small sample window.

local function CreatePreviewRow(
    frame,
    anchor
)

    if not SkinItForever.CreatePreview then
        return
    end

    local label =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    label:SetPoint(
        "TOPLEFT",
        anchor,
        "BOTTOMLEFT",
        0,
        -28
    )

    label:SetText(
        L["Preview"]
    )

    local preview =
        SkinItForever:CreatePreview(
            frame,
            "Bank-it Forever",
            addonName
        )

    preview:SetPoint(
        "TOPLEFT",
        label,
        "BOTTOMLEFT",
        0,
        -8
    )

    -- Click it to change the skin's colours in the skin editor.

    preview:SetClickToOpen(
        function()

            SkinItForever:OpenEditor(
                ShownSkinName(),
                addonName
            )

        end
    )

    frame.Preview =
        preview

end

local function BuildStyleWindow(
    frame
)

    ns.UIHelpers:CreateLogoHeader(
        frame,
        ns.LOGO,
        -20,
        "- " .. L["Style"]
    )

    local description =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    description:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        COLUMN_LEFT,
        -52
    )

    description:SetWidth(
        580
    )

    description:SetJustifyH(
        "LEFT"
    )

    if not ns.Skin.HasLibrary() then

        description:SetText(
            L["STYLE_MISSING"]
        )

        return

    end

    description:SetText(
        L["STYLE_DESCRIPTION"]
    )

    local skinLabel =
        CreateSkinRow(
            frame,
            description
        )

    local unifyNote =
        CreateUnifyRow(
            frame,
            skinLabel
        )

    local editButton =
        CreateEditRow(
            frame,
            unifyNote
        )

    CreatePreviewRow(
        frame,
        editButton
    )

end

-- ============================================================================
-- Public
-- ============================================================================

function ns.BuildEmbeddedStyle(
    frame
)

    if frame.isBuilt then
        return
    end

    BuildStyleWindow(
        frame
    )

    frame.isBuilt = true

    ns.StylePanel =
        frame

end

function ns.RefreshStylePanel()

    local panel =
        ns.StylePanel

    if not panel or
       not panel.SkinDropdown or
       not ns.Skin.HasLibrary() then

        return

    end

    local name =
        ShownSkinName()

    panel.SkinDropdown:SetSelectedValue(
        name,
        SkinText(name)
    )

    panel.UnifyCheckbox:SetChecked(
        SkinItForever:IsUnified()
    )

    if panel.Preview then

        panel.Preview:SetLook(
            SkinItForever:GetSkin(name) or
            ns.Skin.DefaultLook()
        )

    end

end
