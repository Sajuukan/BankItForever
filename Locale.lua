-- ============================================================================
-- Bank-it Forever
-- Locale.lua
--
-- Text the player reads, with English as the default and the fallback.
-- Same system as Mailbox Forever's Locale.lua.
--
-- How it works:
--
--   Code writes  L["Tailoring"]  instead of  "Tailoring".
--   If a translation exists for the client's language, L returns it.
--   If not, L returns the English text itself, so nothing is ever blank.
--
-- Most keys ARE the English text. A few long paragraphs use short keys
-- (PANEL_HELP, SETTINGS_ABOUT, SETTINGS_HOW_TO, HELP_TEXT) with their
-- English text below.
--
-- Text containing values uses string.format placeholders:
--
--   string.format(L["Added item %d to %s: %s."], itemID, categoryName, subName)
--
-- NOT translated (saved data and commands must stay stable):
--   category / sub keys, type and subtype IDs, /bif command words and
--   their arguments, the addon name.
--
-- ----------------------------------------------------------------------------
-- Adding a translation later
-- ----------------------------------------------------------------------------
--
-- 1. Create Locales\deDE.lua (use the client's GetLocale() code):
--
--      local addonName, ns = ...
--
--      if ns.LOCALE ~= "deDE" then return end
--
--      local L = ns.L
--
--      L["Tailoring"] = "Schneiderei"
--      L["HELP_TEXT"] = "..."
--
-- 2. Add it to BankItForever.toc directly after Locale.lua.
--
-- Only translate what you want; everything else stays English.
--
-- ============================================================================

local addonName, ns = ...

ns.LOCALE =
    (GetLocale and GetLocale()) or
    "enUS"

local L =
    setmetatable(
        {},
        {
            __index = function(_, key)
                return key
            end,
        }
    )

ns.L = L

-- ============================================================================
-- Long Text (English defaults for short keys)
-- ============================================================================

-- Bank panel, under the title.

L["PANEL_HELP"] =
    "|cff00ff00Left-click|r a button to put those items from your bags into the bank. " ..
    "|cff00ff00Right-click|r to take them out of the bank into your bags. " ..
    "Hover a button to see counts."

-- Settings page.

L["SETTINGS_ABOUT"] =
    "Bank-it Forever moves profession materials between your bags " ..
    "(including the reagent bag) and your bank or guild bank with one " ..
    "click. Materials are sorted into nine professions, each with its own " ..
    "buttons, using the same material lists as Mailbox Forever."

L["SETTINGS_HOW_TO"] =
    "|cffffd100Left-click|r a button to put matching items into the bank.\n" ..
    "|cffffd100Right-click|r a button to take them out to your bags.\n" ..
    "|cffffd100All|r moves every item for that profession; " ..
    "|cffffd100All Categories|r moves everything.\n" ..
    "|cffffd100Drop an item|r from your bags on a button to always include it there.\n" ..
    "Hover a button to see how many matching items are in your bags and bank.\n\n" ..
    "Guild bank: works on the tab you are viewing. Guild permissions and " ..
    "withdrawal limits still apply. Soulbound items are skipped.\n\n" ..
    "Type |cffffd100/bif|r to show or hide the panel, or " ..
    "|cffffd100/bif ?|r for all commands."

-- Help & Overrides page.

L["HELP_TEXT"] =
    "|cffffd100Item overrides|r are shared with Mailbox Forever unless you " ..
    "turn sharing off below: an override set in either addon then changes " ..
    "the item's type in both, and each addon keeps a copy so it works on " ..
    "its own. Set one with " ..
    "|cffffd100/bif type <type> <item>|r (see |cffffd100/bif types|r), or by " ..
    "dropping an item on a Mailbox Forever category button. A " ..
    "|cffffd100never|r override keeps the item off every Bank-it button " ..
    "except ones you added it to.\n\n" ..

    "|cffffd100Added items|r belong to Bank-it only. Drop an item from your " ..
    "bags on a button (or use |cffffd100/bif add|r) to always include it " ..
    "on that button.\n\n" ..

    "Check any item with |cffffd100/bif type <item>|r to see its type and " ..
    "which buttons move it."

-- ----------------------------------------------------------------------------
-- Style page (needs the Skin-it Forever library)
-- ----------------------------------------------------------------------------
--
-- Short strings on this page use their English text as the key:
--   "Style", "Skin", "Default (own look)", "Use this skin in all Forever
--   addons", "Edit skins...", "Preview",
--   "Copy a skin, change its colours, or share it as text (/fskins)."
-- Skin names are not translated (they are saved as the player's choice).

L["STYLE_DESCRIPTION"] =
    "Choose how the Bank-it Forever window looks. " ..
    "|cffffd100Default|r is Bank-it Forever's own look. " ..
    "Profession Toolkit Forever and Mailbox Forever have Style pages of their own."

L["STYLE_MISSING"] =
    "Skins need |cffffd100Skin-it Forever|r. The CurseForge app installs it " ..
    "for you; if you install by hand, put the SkinItForever folder in your " ..
    "AddOns folder next to BankItForever, then restart the game."

L["STYLE_UNIFY_NOTE"] =
    "Profession Toolkit Forever and Mailbox Forever switch to it too. " ..
    "Turn it off and they go back to their own skins."
