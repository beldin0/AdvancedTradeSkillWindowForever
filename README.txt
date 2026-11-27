Advanced Trade Skill Window v0.7.5 (WoW: Forever 16001 / 12.x Engine Port)
Original v0.6.10 by Rene Schneider (Slarti on EU-Blackhand)
Ported to WoW:Forever (Interface 16001 / C_TradeSkillUI / ProfessionsFrame / C_Item / C_Container)
----------------------------------------------------------------

1. Installation
Copy the `AdvancedTradeSkillWindow` folder into your World of Warcraft
`_forever_/Interface/AddOns/` directory.
If migrating from v0.6.10, keep your original `.blp`/`.tga` texture assets
(`UI-TaxiFrame-*`, `BarTexture.blp`) inside the folder alongside the ported
`.toc`, `.lua`, and `.xml` files. (Built-in BackdropTemplate fallbacks are
included if the legacy textures are not present.)

2. What Changed in v0.7.5
- Fixed "Interface action has failed due to an addon" (`ADDON_ACTION_FAILED`)
  when clicking Process Queue by eliminating `ProfessionsFrame` UI taint:
  * Removed `ATSWNativePanel:SetParent(ProfessionsFrame)`, `SchematicForm`
    child FontStrings, `ScrollBox` row mutations, and `CraftingPage:SelectRecipe`
    calls — all overlays now live on isolated `UIParent` containers.
  * Fixed Process Queue click flow so `C_TradeSkillUI.CraftRecipe` runs inside
    the active hardware click event prior to updating button labels/states.
- Clean 2-Row Embedded Dock (`ATSWNativePanel`):
  * Row 1 places quantity controls, Queue, Queue all, Process Queue, Clear,
    Reagents, and Full UI cleanly right-anchored with zero overlap against
    the selected recipe status label.
  * Row 2 provides properly spaced, full-label clickable options: Include Bank,
    Include Buyable Components, Show Bags/Total, and Craftable Only (which
    highlights recipes craftable with your selected options and dims others).
  * Removed Alts tracking from the embedded option bar and fixed button
    label keys (`Clear` / `Reagents`).
- Pre-seeded common vendor crafting reagents (fluxes, threads, dyes, vials,
  salt, spices, wood, parchment) and fixed pure-vendor / hybrid buyable count
  calculation so toggling "Include Buyable Components" immediately displays
  craftable recipes and counts without suppressing vendor-reagent crafts.
- Updated `AdvancedTradeSkillWindow.toc` to target WoW:Forever's client
  interface (`## Interface: 16001`, plus `## Interface-Camelot: 16001`
  and `## Interface-Forever: 16001`).
- Guarded all event registrations in `ATSW_OnLoad` and XML with `pcall` and
  replaced deprecated Blizzard XML templates (`QuestItemTemplate`,
  `UIDropDownMenuTemplate`, `FauxScrollFrameTemplate`, `UIPanelScroll*`,
  and `<TitleRegion>`) with self-contained 12.x-safe frames.
- Replaced legacy 2.4.3 TradeSkill / CraftFrame APIs with `ATSW_API` wrapping
  `C_TradeSkillUI`, `C_Item`, and `C_Container`, plus `ATSW_FindRecipeIDByItemID`
  for ID-based multi-step crafting trees and `AuctionHouseFrame` shopping lists.

3. Commands
/atsw           - Toggle/open the active ATSW UI
/atsw embedded  - Embed counts and queue controls into native ProfessionsFrame (default)
/atsw window    - Switch default mode to the standalone ATSW window
/atsw show      - Pop open the full standalone ATSW window
/atsw disable   - Disable ATSW for the currently active profession
/atsw enable    - Enable ATSW for the currently active profession
/atsw reagents  - Open the cross-character queue reagent summary
/atsw deletequeues - Clear all saved crafting queues
