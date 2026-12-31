-- ============================================================================
-- Bank-it Forever
-- Commands.lua
--
-- Slash commands: /bif and /bankit.
-- ============================================================================

local addonName, ns = ...
local L = ns.L

local Print = ns.Print

-- ============================================================================
-- Help
-- ============================================================================

-- Command words stay English; descriptions are translated.

local HELP_LINES = {

    { "/bif",                                              "show/hide the panel (bank must be open to move items)" },
    { "/bif add <profession> <sub> <item link or ID>",    "add an item to a button" },
    { "/bif remove <profession> <sub> <item link or ID>", "remove an added item" },
    { "/bif list",                                         "list profession and sub keys" },
    { "/bif type <item>",                                  "show an item's type and which buttons move it" },
    { "/bif type <type> <item>",                           "always treat the item as that type (shared with Mailbox Forever)" },
    { "/bif type clear <item>",                            "remove that override" },
    { "/bif types",                                        "list type keys" },
    { "/bif options",                                      "open the settings page" },
    { "/bif help",                                         "open the Help & Overrides page" },
    { "/bif stop",                                         "stop moving items" },
    { "/bif scale <0.5-2>",                                "resize the panel" },
    { "/bif reset",                                        "reset panel position" },
    { "/bif report",                                       "show the address for reporting a problem" },

}

local function Help()

    Print(L["Commands:"])

    for _, line in ipairs(
        HELP_LINES
    ) do

        print(
            "  " ..
            line[1] ..
            " - " ..
            L[line[2]]
        )

    end

end

-- ============================================================================
-- /bif add, /bif remove
-- ============================================================================

local function AddOrRemove(
    command,
    rest
)

    local categoryKey,
          subKey,
          itemText =
        rest:match("^(%S+)%s+(%S+)%s+(.+)$")

    local category =
        categoryKey and
        ns.FindCategory(
            categoryKey
        )

    local sub =
        category and
        ns.FindSub(
            category,
            subKey
        )

    local itemID =
        ns.ParseItem(
            itemText
        )

    if not (category and sub and itemID) then

        Print(
            string.format(
                L["Usage: /bif %s <profession> <sub> <item link or ID>  (see /bif list)"],
                command
            )
        )

        return

    end

    if command == "add" then

        ns.AddCustomItem(
            category.key,
            sub.key,
            itemID
        )

        Print(
            string.format(
                L["Added item %d to %s: %s."],
                itemID,
                category.name,
                sub.name
            )
        )

    else

        ns.RemoveCustomItem(
            category.key,
            sub.key,
            itemID
        )

        Print(
            string.format(
                L["Removed item %d from %s: %s (custom list)."],
                itemID,
                category.name,
                sub.name
            )
        )

    end

end

-- ============================================================================
-- /bif type
-- ============================================================================

local function ShowItemInfo(itemID)

    -- Bank-it's own view (its overrides when not sharing).
    local FC = ns.FCView or ns.FC

    local typeID =
        FC:GetItemType(
            itemID
        )

    local subtypeID =
        FC:GetItemSubtype(
            itemID
        )

    local override =
        FC:GetItemOverride(
            itemID
        )

    Print(
        string.format(
            L["%s (item %d)"],
            ns.GetItemName(itemID),
            itemID
        )
    )

    print(
        "  " .. L["Type:"] .. " " ..
        (typeID and ns.GetTypeName(typeID) or L["unknown"]) ..
        (override and ("  |cffffd100" .. L["(override)"] .. "|r") or "")
    )

    if subtypeID then

        print(
            "  " .. L["Subtype:"] .. " " ..
            subtypeID:lower()
        )

    end

    local labels =
        ns.GetButtonsForItem(
            itemID
        )

    print(
        "  " .. L["Buttons:"] .. " " ..
        (#labels > 0 and table.concat(labels, ", ") or L["none"])
    )

end

local function TypeCommand(rest)

    local first,
          itemText =
        rest:match("^(%S+)%s*(.-)$")

    -- /bif type <item>

    local typeID =
        ns.ParseTypeKey(
            first
        )

    if not (first and (typeID or first:lower() == "clear") and itemText ~= "") then

        local itemID =
            ns.ParseItem(
                rest
            )

        if itemID then

            ShowItemInfo(
                itemID
            )

        else

            Print(L["Usage: /bif type <item>  |  /bif type <type> <item>  |  /bif type clear <item>"])

        end

        return

    end

    local itemID =
        ns.ParseItem(
            itemText
        )

    if not itemID then

        Print(L["Usage: /bif type <type|clear> <item link or ID>  (see /bif types)"])

        return

    end

    if not typeID then

        if ns.ClearTypeOverride(itemID) then

            Print(
                string.format(
                    L["Override removed: %s."],
                    ns.GetItemName(itemID)
                )
            )

        else

            Print(
                string.format(
                    L["%s has no override."],
                    ns.GetItemName(itemID)
                )
            )

        end

        return

    end

    ns.SetTypeOverride(
        itemID,
        typeID
    )

    Print(
        string.format(
            L["%s is now always %s (Bank-it and Mailbox Forever)."],
            ns.GetItemName(itemID),
            ns.GetTypeName(typeID)
        )
    )

end

-- ============================================================================
-- Dispatcher
-- ============================================================================

SLASH_BANKITFOREVER1 = "/bif"
SLASH_BANKITFOREVER2 = "/bankit"

SlashCmdList.BANKITFOREVER = function(message)

    message = message or ""

    local command,
          rest =
        message:match("^(%S*)%s*(.-)$")

    command = (command or ""):lower()

    if command == "" then

        ns.TogglePanel()

    elseif command == "stop" then

        ns.StopJob(L["Stopped."])

    elseif command == "reset" then

        ns.ResetPanelPosition()

        Print(L["Position reset."])

    elseif command == "scale" then

        local scale = tonumber(rest)

        if scale and
           scale >= 0.5 and
           scale <= 2 then

            ns.SetPanelScale(scale)

        else

            Print(L["Usage: /bif scale 0.5-2"])

        end

    elseif command == "list" then

        for _, category in ipairs(
            ns.Categories
        ) do

            local subs = {}

            for _, sub in ipairs(
                category.subs
            ) do

                subs[#subs + 1] = sub.key:lower()

            end

            print(
                string.format(
                    "  %s: %s",
                    category.key:lower(),
                    table.concat(
                        subs,
                        ", "
                    )
                )
            )

        end

    elseif command == "add" or
           command == "remove" then

        AddOrRemove(
            command,
            rest
        )

    elseif command == "type" then

        TypeCommand(rest)

    elseif command == "types" then

        Print(L["Types:"] .. " " .. table.concat(ns.GetTypeKeys(), ", "))

    elseif command == "options" or
           command == "settings" or
           command == "config" then

        ns.ShowSettingsPanel()

    elseif command == "report" then

        ns.ShowReportProblem()

    elseif command == "help" and
           rest == "" then

        ns.ShowHelpPanel()

    else

        Help()

    end

end
