# Bank-it Forever

Moves profession materials between your bags (including the reagent bag, bag 5) and your **bank** or **guild bank** with one click.

## Install
The CurseForge app installs everything for you. By hand: copy `BankItForever` into `World of Warcraft\_forever_\Interface\AddOns\`, together with **Forever Categories** (`ForeverCategories`, the shared sorting library, also used by Mailbox Forever; its own download). **Skin-it Forever** (`SkinItForever`) is optional and adds skins. Restart the game client if a new addon folder doesn't appear in the AddOns list. TOC Interface is `16001` (Forever 1.60.1).

## Use
Open your bank or guild bank and the panel appears beside it (you can drag it anywhere).

* **Left-click** a button to put matching items from your bags **into** the bank.
* **Right-click** a button to take matching items **out** to your bags.
* Each profession has sub-buttons (e.g. Tailoring → Cloth, Bolts, Reagents, All).
* **All Categories** at the bottom moves everything in every category.
* **Drop an item** from your bags on a sub-button to always include it there.
* Hover a button to see how many matching items are in your bags and bank.

Guild bank: works on the tab you're currently viewing. The game's own guild permissions and withdrawal limits still apply. Soulbound items are skipped.

## Options
**Options > AddOns > Bank-it Forever**: what the addon does, show the panel with the bank, panel scale, reset position, and **Category Order**: Customize... picks Default, A-Z or your own order (drag categories or use their arrows). The order is saved for the whole account.
**Advanced mode** (Settings, off by default): a material button opens a list of the matching items you have, so you can tick which ones to put in (left-click) or take out (right-click). All Categories and each profession's All button still move everything.
**Style** (sub-page): pick a skin (needs Skin-it Forever), or tick "Use this skin in all Profession Toolkit addons" to share one skin across them.
**Help & Overrides** (sub-page): shared item overrides and the items you added to buttons; click a row to remove it.

## Slash commands (`/bif` or `/bankit`)
* `/bif` - show/hide the panel
* `/bif add <profession> <sub> <item link or ID>` - add an item to a button, e.g. `/bif add tailoring reagents [Salt]`
* `/bif remove <profession> <sub> <item link or ID>` - remove an item you added
* `/bif list` - show profession/sub keys
* `/bif type <item>` - show an item's type and which buttons move it
* `/bif type <type> <item>` - always treat the item as that type (shared with Mailbox Forever)
* `/bif type clear <item>` - remove that override
* `/bif types` - list type keys
* `/bif options` / `/bif help` - open the settings / Help & Overrides page
* `/bif stop` - stop a move in progress
* `/bif scale 0.8` - resize the panel
* `/bif reset` - reset panel position

## How items are sorted
Bank-it uses the **ForeverCategories** library (its own addon folder), shared with Mailbox Forever. The library gives every item a material type (Cloth, Ore, Herb...) and, for many items, a finer subtype (Bolt, Hide, Dust...). `Data.lua` maps types and subtypes to Bank-it's buttons; one type can feed several buttons (Elemental feeds every profession's Reagents).

**Overrides are shared.** An override set in either addon changes the item in both. Each addon keeps its own copy, merged at login (newest change wins), so either addon works alone.

## Translating
All text goes through `Locale.lua`. To add a language, see the instructions at the top of that file.

## Feedback

Bugs and ideas: [open an issue on GitHub](https://github.com/Sajuukan/BankItForever/issues), or leave a comment on the CurseForge page.

## The Profession Toolkit

- [Profession Toolkit Forever](https://github.com/Sajuukan/ProfessionToolkitForever)
- [Mailbox Forever](https://github.com/Sajuukan/MailboxForever)
- [Bank-it Forever](https://github.com/Sajuukan/BankItForever)
- [Skin-it Forever](https://github.com/Sajuukan/SkinItForever)
- [Forever Categories](https://github.com/Sajuukan/ForeverCategories)

## Releasing

Releases are built and uploaded by GitHub Actions. Set `## Version:` in `BankItForever.toc`, write the notes for this version in `RELEASE_NOTES.md`, commit, then publish a release on GitHub with a new tag that is just the version (for example `1.2.3`). The shared tests run first, and nothing is uploaded if any fail. Betas stay as commits and are not published.

## License and credits

All rights reserved; see [LICENSE](LICENSE). The add-on is free to download and use, and its source is public, but please ask before copying or re-uploading it.

Item and recipe information comes from World of Warcraft (© Blizzard Entertainment), read with the help of [wago.tools](https://wago.tools) and [wow-forever-kb](https://github.com/gBlaku/wow-forever-kb).

*Developed by Sajuukan with the help of Claude AI.*
