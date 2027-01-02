# Bank-it Forever Changelog

## 2.5.0

- **Advanced mode** (Settings, off by default): clicking a material button
  (Cloth, Bolts, Reagents ...) opens a list of the matching items you have,
  instead of moving all of them. Left-click lists what's in your bags (to
  put in), right-click what's in the bank or the guild bank tab you're
  viewing (to take out). Tick the items to move ("All" at the top ticks
  every one) and press Put in / Take out. Nothing is ticked when it opens,
  and it stays open after a move with the counts updated. All Categories
  and each profession's All button still move everything. It follows your
  skin.
- **Report a problem:** a button at the top right of the Help page (and
  /bif report) shows the GitHub Issues address, selected and ready to copy.

## 2.4.2

- The Style page checkbox now reads "Use this skin in all Profession Toolkit
  addons" (was "all Forever addons"). Your setting is unchanged.

## 2.4.1

- Skins now come from **Skin-it Forever** (folder `SkinItForever`), the
  new name of the Forever Skins library. Another author's addon uses the
  old `ForeverSkins` folder name, so the two could overwrite each other.
  Your skin choice is kept.

## 2.4.0

- Category order: a new section on the Settings page shows the order in
  use, and Customize... opens a window to change it.
- The window's dropdown picks Default, A-Z (alphabetical, in the game's
  language) or Custom. Drag a category, or use its arrows, to make your
  own order; dragging while on Default or A-Z switches to Custom from the
  order you were looking at.
- Default and A-Z keep your custom order saved for later; Reset to
  default clears it. The order is saved for the whole account, and the
  Bank-it panel follows it straight away.

## 2.3.2

- Window Scale no longer moves the panel: the 64-pixel gap beside the bank
  stays 64 pixels on screen at any scale, and a panel you dragged stays
  where you put it when you change the scale.

## 2.3.1

- The help text sits centred between the title bar and its divider, with
  the same gap above and below.

## 2.3.0

- A thin line under the help text, like Mailbox Forever's under its
  instructions; the profession rows sit a few pixels lower. Under a skin it
  uses the new Help text divider colour (ForeverSkins 1.11.0).

## 2.2.5

- Under a skin, profession headings and the status line use Bank-it's own
  colours (ForeverSkins 1.7.0), so they no longer change other addons.

## 2.2.4

- Under a skin, the status line uses the new Status line colour
  (ForeverSkins 1.6.0).

## 2.2.3

- Under a skin, the help line uses the new Help text colour (ForeverSkins
  1.5.0), so it can be coloured apart from disabled buttons.
- Style page: Edit skins and the preview open the skin editor on Bank-it's
  sample.

## 2.2.2

- Bank-it tab always keeps its own gap below the last page tab, so it stays
  set apart from the bank's pages.

## 2.2.1

- Bank-it tab: the chest is centred in the tab, and the icon's own border is
  trimmed so it isn't cut on one side.

## 2.2.0

- New Bank-it tab on the side of the bank window, under the bank's own page
  tabs (and below any new pages). Click it to show or hide the panel for this
  visit; it shows as selected while the panel is open. Handy when the panel
  is set not to open with the bank. The "Open with the bank" setting is left
  as it is.

## 2.1.2

Includes ForeverCategories 1.0.5 (unchanged).

- The Style page's text is in Locale.lua with the rest, ready for
  translation.
- Text shadows under skins use ForeverSkins' shared helper (falls back on
  its own with an older ForeverSkins).
- The Style dropdown's list is named after Bank-it Forever, so it doesn't
  clash with the same control in the other Forever addons.

## 2.1.1

Includes ForeverCategories 1.0.5 (unchanged).

- Under a skin the close button is centred in the title bar, with the same
  space above it as to its right (it touched the top edge). Default keeps
  the game frame's own position.
- The version Bank-it records for itself now matches the release (it still
  said 2.0.0).

## 2.1.0

Includes ForeverCategories 1.0.5 (unchanged).

- **Style** page (Options > AddOns > Bank-it Forever > Style), listed before
  Help & Overrides. Needs the ForeverSkins folder, which comes with
  Profession Toolkit Forever.
  - **Skin**: Default (Bank-it Forever's own look, where everyone starts),
    Blizzard, Forever Dark, Gilded Night, Flat, Parchment, Graphite, or a
    custom skin. A skin recolours the window, title bar, help text,
    profession headings, all the buttons and the status line.
  - **Use this skin in all Forever addons**: shares the skin with Profession
    Toolkit Forever and Mailbox Forever. Turn it off and they go back to
    their own skins.
  - **Edit skins...** opens the skin editor (also /fskins).
  - **Preview**: a small sample window in the chosen skin, so it can be
    seen without closing Settings. Click it to open the skin editor.
- Title bar laid out like the other Forever addons': the title on the left
  in a larger font.

## 2.0.1

Includes ForeverCategories 1.0.5 (unchanged).

- The panel no longer stays on top of every window. It is on the same layer
  as the bank and comes to the front when clicked, so the bank window (and
  other addons' windows) can be brought in front of it again.
- It now opens 64 pixels to the right of the bank (was 4). A position you
  dragged it to is kept; Reset Position uses the new spot.
- After Reset Position it lines up beside the bank again. It was placed a
  moment before the bank window showed, so it fell back to the left edge
  of the screen.

## 2.0.0

Includes ForeverCategories 1.0.5 (needed: copy the new ForeverCategories folder too).

- **Reagents buttons know every profession's recipes.** Each profession's
  Reagents button now also moves every reagent that profession uses, from
  the game's own recipe data, so a shared reagent shows under every
  profession that uses it (Sulfuric Acid under Blacksmithing,
  Leatherworking, Enchanting and Engineering). Items another button of the
  same profession already holds stay there (powders on Powders, vials on
  Vials). Cooking's Ingredients and the First Aid button work the same way.
- **All comes first** in each profession's row of buttons.
- **Share overrides with Mailbox Forever** (Help & Overrides page, on by
  default). Turn it off to keep Bank-it's overrides separate, starting from
  the current list.
- Mining is shown as **Mining & Smelting**.
- Gear, potions, food and quest items used in recipes are never moved by
  the new rules.

## 1.3.3

Includes ForeverCategories 1.0.4 (unchanged).

- Help & Overrides lists use the game's thin Options scroll bar where the
  client has it.

## 1.3.2

Includes ForeverCategories 1.0.4 (unchanged).

- Settings page uses the game's own Options checkbox and slider (thin bar,
  diamond handle, arrows at each end) where the client has them; the older
  look stays on clients without them.
- Help & Overrides lists only show a scroll bar when they are long enough
  to scroll.

## 1.3.1

Includes ForeverCategories 1.0.4 (unchanged).

- **Item moving is now event-driven.** Instead of checking every frame, the
  mover waits for the game to report each move (bag, bank and guild bank
  events), then makes the next move after a short pause. A fallback timer
  keeps a job going if an event is missed. Speed should feel the same;
  please report any job that stalls or stops early.
- Options and Help open only in the game's Settings panel (Options >
  AddOns). The old fallback window and the Interface Options code are
  removed; WoW Forever doesn't have that API.
- Uses `C_Item.GetItemInfo` (the old global is removed on WoW Forever).
- Event handling cleaned up: one handler table, and events the client
  doesn't have are skipped.
- Install path in the README corrected to
  `World of Warcraft\_forever_\Interface\AddOns\`.

## 1.3.0

Includes ForeverCategories 1.0.4.

- **New required folder: ForeverCategories.** The shared sorting library is
  now its own addon folder (also used by Mailbox Forever). Copy both
  `BankItForever` and `ForeverCategories` from the zip into your AddOns
  folder. The old `BankItForever\Libs` folder can be deleted.
- Sharpening stones, weightstones and other finished products no longer
  land on the Stone or Bars buttons.
- All text can now be translated (see `Locale.lua`).
- New addon icon (AddOns list), and the logo at the top of the settings and
  Help & Overrides pages.
- Warns at login if the installed ForeverCategories folder is older than
  this version needs (for example after unzipping an older download).
- Code cleanup: the move engine and bag/bank helpers are now in their own
  files. No change in how anything works.

## 1.2.0

### Shared sorting with Mailbox Forever
- Items are now sorted by the **ForeverCategories** library, shared with
  Mailbox Forever. Item lists are maintained in one place.
- **Item overrides are shared.** Set one with `/bif type <type> <item>` or in
  Mailbox Forever; it applies in both addons. Each addon keeps a copy, so
  either works alone. A "never" override keeps an item off every Bank-it
  button except ones you added it to.
- `/bif type <item>` shows an item's type and which buttons move it.
  `/bif types` lists the type keys.

### Options pages
- New **Options > AddOns > Bank-it Forever** page: what the addon does, how
  to use it, show the panel with the bank, panel scale and reset position.
- New **Help & Overrides** page: shared item overrides (click to remove,
  Clear All) and items you added to buttons (click to remove).
- `/bif options` and `/bif help` open them.

### Buttons
- **Drop an item** on a sub-button to always include it there (same as
  `/bif add`).
- Obsidian Shards moved from Mining Gems to Blacksmithing Reagents.
- Guardian Stone also in Tailoring, Leatherworking and Enchanting Reagents.
- Sharp Claw moved from Other to Blacksmithing and Alchemy Reagents.
- Small Venom Sac moved to First Aid; Large Venom Sac also in First Aid.
- Elemental materials also in Tailoring and Enchanting Reagents.
- Powders are only on the Powders button (no longer also on Parts).
- From the shared lists: Blacksteel Bar, Eye of Sulfuras and Shattered
  Atal'ai Spear on Bars; Blank Parchment also on Engineering Parts; Crate of
  Tainted Gniodine Solution on Alchemy Reagents; Refreshing Spring Water,
  Winter Squid and Flint and Tinder on Cooking Ingredients; three new
  Waylaid Crates on Supplies.
