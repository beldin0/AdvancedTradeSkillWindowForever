Advanced Trade Skill Window v0.7.2 (WoW: Forever 16001 / 12.x Engine Port)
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

2. What Changed in v0.7.2
- Updated `AdvancedTradeSkillWindow.toc` to target WoW:Forever's actual
  client interface (`## Interface: 16001`, plus `## Interface-Camelot: 16001`
  and `## Interface-Forever: 16001`) instead of future/retail `120200` numbers
  that cause the client to mark the addon Outdated or Incompatible.
- Guarded all event registrations in `ATSW_OnLoad` and XML with `pcall` so a
  client build difference never interrupts initialization.
- Replaced deprecated Blizzard XML templates (`QuestItemTemplate`,
  `UIDropDownMenuTemplate`, `FauxScrollFrameTemplate`, `UIPanelScrollUpButtonTemplate`,
  `UIPanelScrollDownButtonTemplate`, and `<TitleRegion>`) with self-contained
  12.x-safe XML frames and Lua helpers so the addon loads cleanly without
  `Blizzard_Deprecated` or template errors.
- Replaced legacy 2.4.3 TradeSkill / CraftFrame APIs with `ATSW_API` wrapping
  `C_TradeSkillUI` (`GetAllRecipeIDs`, `GetRecipeInfo`, `GetRecipeSchematic` /
  `GetRecipeReagents`, `GetRecipeOutputItemData`, `CraftRecipe`, `GetRecipeLink`).
- Implemented `ATSW_FindRecipeIDByItemID(itemID)` so multi-step crafting trees
  resolve intermediate reagents by `itemID` and `recipeID` rather than strings.
- Replaced `GetContainer*` and `GetItemCount`/`GetItemInfo` calls with
  `C_Container` and `C_Item` equivalents (including Reagent Bag and Bank support).
- Removed `HideBlizzardTradeSkillFrame` / `CraftFrame` alpha/reparenting hacks
  that cause UI taint in modern clients; ATSW anchors cleanly next to
  `ProfessionsFrame`.
- Migrated Auction House shopping list integration to `AuctionHouseFrame`.
- Updated XML frames for `BackdropTemplate`, `style` font attributes,
  `SOUNDKIT`, and modern `(self, ...)` event/script signatures.

3. Commands
/atsw           - Open/show the ATSW window
/atsw disable   - Disable ATSW for the currently active profession
/atsw enable    - Enable ATSW for the currently active profession
/atsw reagents  - Open the cross-character queue reagent summary
/atsw deletequeues - Clear all saved crafting queues
