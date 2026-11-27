-- Advanced Trade Skill Window v0.7.0 (WoW 12.x Port)
-- original copyright 2006 by Rene Schneider (Slarti on EU-Blackhand)

-- Modern Blizzard API abstraction layer (C_TradeSkillUI / C_Item / C_Container)

ATSW_API = {};

-- Internal recipe/item mapping caches
atsw_recipeIDs = {};
atsw_itemToRecipeID = {};
atsw_recipeToOutputItemID = {};
atsw_selectedRecipeID = nil;

local DIFFICULTY_MAP = {
	[0] = "optimal", -- Enum.TradeskillRelativeDifficulty.Optimal
	[1] = "medium",  -- Enum.TradeskillRelativeDifficulty.Medium
	[2] = "easy",    -- Enum.TradeskillRelativeDifficulty.Easy
	[3] = "trivial", -- Enum.TradeskillRelativeDifficulty.Trivial
};

if Enum and Enum.TradeskillRelativeDifficulty then
	DIFFICULTY_MAP[Enum.TradeskillRelativeDifficulty.Optimal] = "optimal";
	DIFFICULTY_MAP[Enum.TradeskillRelativeDifficulty.Medium] = "medium";
	DIFFICULTY_MAP[Enum.TradeskillRelativeDifficulty.Easy] = "easy";
	DIFFICULTY_MAP[Enum.TradeskillRelativeDifficulty.Trivial] = "trivial";
end

function ATSW_API.GetDifficultyString(relativeDifficulty)
	if type(relativeDifficulty) == "string" then
		return relativeDifficulty;
	end
	return DIFFICULTY_MAP[relativeDifficulty] or "trivial";
end

-- Item API wrappers (C_Item with legacy fallbacks)
function ATSW_API.GetItemInfo(item)
	if C_Item and C_Item.GetItemInfo then
		return C_Item.GetItemInfo(item);
	elseif GetItemInfo then
		return GetItemInfo(item);
	end
end

function ATSW_API.GetItemCount(item, includeBank, includeUses, includeReagentBank, includeAccountBank)
	if C_Item and C_Item.GetItemCount then
		return C_Item.GetItemCount(item, includeBank, includeUses, includeReagentBank, includeAccountBank) or 0;
	elseif GetItemCount then
		return GetItemCount(item, includeBank) or 0;
	end
	return 0;
end

function ATSW_API.GetItemIconByID(itemID)
	if not itemID then return nil; end
	if C_Item and C_Item.GetItemIconByID then
		return C_Item.GetItemIconByID(itemID);
	elseif GetItemIcon then
		return GetItemIcon(itemID);
	end
	return nil;
end

function ATSW_API.GetItemNameByID(itemID)
	if not itemID then return nil; end
	if C_Item and C_Item.GetItemNameByID then
		return C_Item.GetItemNameByID(itemID);
	end
	local name = ATSW_API.GetItemInfo(itemID);
	return name;
end

-- Container API wrappers (C_Container with legacy fallbacks)
function ATSW_API.GetContainerNumSlots(bag)
	if C_Container and C_Container.GetContainerNumSlots then
		return C_Container.GetContainerNumSlots(bag) or 0;
	elseif GetContainerNumSlots then
		return GetContainerNumSlots(bag) or 0;
	end
	return 0;
end

function ATSW_API.GetContainerItemLink(bag, slot)
	if C_Container and C_Container.GetContainerItemLink then
		return C_Container.GetContainerItemLink(bag, slot);
	elseif GetContainerItemLink then
		return GetContainerItemLink(bag, slot);
	end
	return nil;
end

function ATSW_API.GetContainerItemInfo(bag, slot)
	if C_Container and C_Container.GetContainerItemInfo then
		local info = C_Container.GetContainerItemInfo(bag, slot);
		if info then
			return info.iconFileID, info.stackCount or 1, info.isLocked, info.hyperlink, info.itemID;
		end
		return nil;
	elseif GetContainerItemInfo then
		local icon, count, locked = GetContainerItemInfo(bag, slot);
		local link = GetContainerItemLink(bag, slot);
		local itemID = ATSW_GetItemID(link);
		return icon, count or 1, locked, link, itemID;
	end
	return nil;
end

function ATSW_API.PickupContainerItem(bag, slot)
	if C_Container and C_Container.PickupContainerItem then
		return C_Container.PickupContainerItem(bag, slot);
	elseif PickupContainerItem then
		return PickupContainerItem(bag, slot);
	end
end

function ATSW_API.SplitContainerItem(bag, slot, count)
	if C_Container and C_Container.SplitContainerItem then
		return C_Container.SplitContainerItem(bag, slot, count);
	elseif SplitContainerItem then
		return SplitContainerItem(bag, slot, count);
	end
end

-- Profession & Recipe API wrappers (C_TradeSkillUI)
function ATSW_API.IsTradeSkillReady()
	if C_TradeSkillUI and C_TradeSkillUI.IsTradeSkillReady then
		return C_TradeSkillUI.IsTradeSkillReady();
	end
	return true;
end

function ATSW_API.GetProfessionInfo()
	if C_TradeSkillUI then
		local info = nil;
		if C_TradeSkillUI.GetChildProfessionInfo then
			info = C_TradeSkillUI.GetChildProfessionInfo();
		end
		if (not info or not info.professionName or info.professionName == "") and C_TradeSkillUI.GetBaseProfessionInfo then
			info = C_TradeSkillUI.GetBaseProfessionInfo();
		end
		if info and info.professionName and info.professionName ~= "" then
			return info.professionName, info.skillLevel or 0, info.maxSkillLevel or 0, info.professionID;
		end
	end
	return "", 0, 0, nil;
end

function ATSW_API.GetAllRecipeIDs()
	if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs then
		local ids = C_TradeSkillUI.GetAllRecipeIDs();
		if ids then
			return ids;
		end
	end
	return {};
end

function ATSW_API.GetFilteredRecipeIDs()
	if C_TradeSkillUI and C_TradeSkillUI.GetFilteredRecipeIDs then
		local ids = C_TradeSkillUI.GetFilteredRecipeIDs();
		if ids then
			return ids;
		end
	end
	return ATSW_API.GetAllRecipeIDs();
end

function ATSW_API.GetRecipeInfo(recipeID)
	if not recipeID then return nil; end
	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo then
		return C_TradeSkillUI.GetRecipeInfo(recipeID);
	end
	return nil;
end

function ATSW_API.GetCategoryInfo(categoryID)
	if not categoryID then return nil; end
	if C_TradeSkillUI and C_TradeSkillUI.GetCategoryInfo then
		return C_TradeSkillUI.GetCategoryInfo(categoryID);
	end
	return nil;
end

function ATSW_API.GetCategories()
	if C_TradeSkillUI and C_TradeSkillUI.GetCategories then
		return { C_TradeSkillUI.GetCategories() };
	end
	return {};
end

function ATSW_API.GetRecipeOutputInfo(recipeID)
	if not recipeID then return nil, nil, 1, 1; end
	local outputItemID, outputLink, minMade, maxMade = nil, nil, 1, 1;

	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic then
		local schematic = C_TradeSkillUI.GetRecipeSchematic(recipeID, false);
		if schematic then
			outputItemID = schematic.outputItemID;
			minMade = schematic.quantityMin or 1;
			maxMade = schematic.quantityMax or minMade;
		end
	end

	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeOutputItemData then
		local outputData = C_TradeSkillUI.GetRecipeOutputItemData(recipeID);
		if outputData then
			outputItemID = outputData.itemID or outputItemID;
			outputLink = outputData.hyperlink or outputLink;
		end
	end

	if not outputLink and outputItemID then
		local _, itemLink = ATSW_API.GetItemInfo(outputItemID);
		outputLink = itemLink;
	end

	if not outputLink and C_TradeSkillUI and C_TradeSkillUI.GetRecipeItemLink then
		outputLink = C_TradeSkillUI.GetRecipeItemLink(recipeID);
		if outputLink and not outputItemID then
			outputItemID = ATSW_GetItemID(outputLink);
		end
	end

	if not outputLink and C_TradeSkillUI and C_TradeSkillUI.GetRecipeLink then
		outputLink = C_TradeSkillUI.GetRecipeLink(recipeID);
	end

	return outputItemID, outputLink, minMade, maxMade;
end

-- Normalizes reagent lists across C_TradeSkillUI.GetRecipeReagents and GetRecipeSchematic
function ATSW_API.GetRecipeReagents(recipeID)
	local reagents = {};
	if not recipeID then return reagents; end

	-- Primary 10.x-12.x Schematic API
	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic then
		local schematic = C_TradeSkillUI.GetRecipeSchematic(recipeID, false);
		if schematic and schematic.reagentSlotSchematics then
			local basicType = (Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic) or 1;
			for _, slot in ipairs(schematic.reagentSlotSchematics) do
				if (slot.reagentType == basicType or slot.required) and slot.reagents and #slot.reagents > 0 then
					local firstReagent = slot.reagents[1];
					local itemID = firstReagent and firstReagent.itemID;
					local quantityRequired = slot.quantityRequired or 1;
					if itemID then
						local itemName, itemLink, _, _, _, _, _, _, _, itemTexture = ATSW_API.GetItemInfo(itemID);
						itemName = itemName or ATSW_API.GetItemNameByID(itemID) or ("Item #" .. itemID);
						itemTexture = itemTexture or ATSW_API.GetItemIconByID(itemID);
						local playerCount = ATSW_API.GetItemCount(itemID, true, false, true, true);
						table.insert(reagents, {
							itemID = itemID,
							name = itemName,
							texture = itemTexture,
							count = quantityRequired,
							playerCount = playerCount,
							link = itemLink,
						});
					end
				end
			end
			return reagents;
		end
	end

	-- Fallback if C_TradeSkillUI.GetRecipeReagents is directly exposed
	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeReagents then
		local rawReagents = C_TradeSkillUI.GetRecipeReagents(recipeID);
		if rawReagents then
			for _, r in ipairs(rawReagents) do
				local itemID = r.itemID;
				local itemName = r.name or (itemID and ATSW_API.GetItemNameByID(itemID));
				local _, itemLink, _, _, _, _, _, _, _, itemTexture = ATSW_API.GetItemInfo(itemID or itemName);
				itemTexture = r.icon or itemTexture or (itemID and ATSW_API.GetItemIconByID(itemID));
				local countRequired = r.quantityRequired or r.count or 1;
				local playerCount = itemID and ATSW_API.GetItemCount(itemID, true, false, true, true) or 0;
				if itemName then
					table.insert(reagents, {
						itemID = itemID,
						name = itemName,
						texture = itemTexture,
						count = countRequired,
						playerCount = playerCount,
						link = itemLink,
					});
				end
			end
		end
	end

	return reagents;
end

function ATSW_API.GetRecipeCooldown(recipeID)
	if not recipeID then return nil; end
	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeCooldown then
		local cooldown = C_TradeSkillUI.GetRecipeCooldown(recipeID);
		if cooldown and cooldown > 0 then
			return cooldown;
		end
	end
	return nil;
end

function ATSW_API.GetRecipeLink(recipeID)
	if not recipeID then return nil; end
	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeLink then
		return C_TradeSkillUI.GetRecipeLink(recipeID);
	end
	return nil;
end

function ATSW_API.GetRecipeRequirements(recipeID)
	if not recipeID then return nil; end
	if C_TradeSkillUI and C_TradeSkillUI.GetRecipeRequirements then
		local reqs = C_TradeSkillUI.GetRecipeRequirements(recipeID);
		if reqs and #reqs > 0 then
			local parts = {};
			for _, req in ipairs(reqs) do
				if req.name then
					if req.met then
						table.insert(parts, "|cffffffff" .. req.name .. "|r");
					else
						table.insert(parts, "|cffff2020" .. req.name .. "|r");
					end
				end
			end
			if #parts > 0 then
				return table.concat(parts, ", ");
			end
		end
	end
	return nil;
end

function ATSW_API.CraftRecipe(recipeID, count)
	if not recipeID then return; end
	if C_TradeSkillUI and C_TradeSkillUI.CraftRecipe then
		C_TradeSkillUI.CraftRecipe(recipeID, count or 1);
	end
end

-- Mapping function: ItemID -> RecipeID (essential for ID-based Crafting Tree)
function ATSW_RebuildRecipeItemMap()
	atsw_itemToRecipeID = {};
	atsw_recipeToOutputItemID = {};
	local allRecipes = ATSW_API.GetAllRecipeIDs();
	atsw_recipeIDs = {};
	for _, recipeID in ipairs(allRecipes) do
		local info = ATSW_API.GetRecipeInfo(recipeID);
		if info and info.learned then
			table.insert(atsw_recipeIDs, recipeID);
			local outputItemID = ATSW_API.GetRecipeOutputInfo(recipeID);
			if outputItemID then
				atsw_recipeToOutputItemID[recipeID] = outputItemID;
				if not atsw_itemToRecipeID[outputItemID] then
					atsw_itemToRecipeID[outputItemID] = recipeID;
				end
			end
		end
	end
end

function ATSW_FindRecipeIDByItemID(itemID)
	if not itemID then return nil; end
	local numericID = tonumber(itemID);
	if not numericID then return nil; end
	return atsw_itemToRecipeID[numericID];
end

-- Legacy compatibility wrappers mapped to C_TradeSkillUI / ATSW_API
function ATSW_GetTradeSkillSelectionIndex()
	return atsw_selectedRecipeID or 0;
end

function ATSW_GetNumTradeSkills()
	return #atsw_recipeIDs;
end

function ATSW_GetTradeSkillLine()
	local tradeskillName, currentLevel, maxLevel = ATSW_API.GetProfessionInfo();
	return tradeskillName or "", currentLevel or 0, maxLevel or 0;
end

function ATSW_GetFirstTradeSkill()
	if #atsw_recipeIDs > 0 then
		return atsw_recipeIDs[1];
	end
	return 0;
end

function ATSW_GetTradeSkillInfo(recipeID)
	local info = ATSW_API.GetRecipeInfo(recipeID);
	if not info then
		return nil, nil, 0, false;
	end
	local skillType = ATSW_API.GetDifficultyString(info.relativeDifficulty);
	return info.name, skillType, info.numAvailable or 0, true, info;
end

function ATSW_SelectTradeSkill(recipeID)
	atsw_selectedRecipeID = recipeID;
	if ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SelectRecipe then
		-- Only sync if safe and not in combat; do not taint protected frames
		if not InCombatLockdown() and ProfessionsFrame:IsVisible() then
			local info = ATSW_API.GetRecipeInfo(recipeID);
			if info then
				pcall(ProfessionsFrame.CraftingPage.SelectRecipe, ProfessionsFrame.CraftingPage, info);
			end
		end
	end
end

function ATSW_GetTradeSkillCooldown(recipeID)
	return ATSW_API.GetRecipeCooldown(recipeID);
end

function ATSW_GetTradeSkillNumMade(recipeID)
	local _, _, minMade, maxMade = ATSW_API.GetRecipeOutputInfo(recipeID);
	return minMade, maxMade;
end

function ATSW_GetTradeSkillIcon(recipeID)
	local info = ATSW_API.GetRecipeInfo(recipeID);
	if info and info.icon then
		return info.icon;
	end
	local outputItemID = ATSW_API.GetRecipeOutputInfo(recipeID);
	return ATSW_API.GetItemIconByID(outputItemID);
end

function ATSW_GetTradeSkillNumReagents(recipeID)
	local reagents = ATSW_API.GetRecipeReagents(recipeID);
	return #reagents;
end

function ATSW_GetTradeSkillReagentInfo(recipeID, reagentIndex)
	local reagents = ATSW_API.GetRecipeReagents(recipeID);
	local r = reagents[reagentIndex];
	if not r then
		return nil, nil, 0, 0, nil;
	end
	return r.name, r.texture, r.count, r.playerCount, r.itemID;
end

function ATSW_GetTradeSkillReagentItemLink(recipeID, reagentIndex)
	local reagents = ATSW_API.GetRecipeReagents(recipeID);
	local r = reagents[reagentIndex];
	if r then
		return r.link;
	end
	return nil;
end

function ATSW_GetTradeSkillItemLink(recipeID)
	local _, outputLink = ATSW_API.GetRecipeOutputInfo(recipeID);
	return outputLink;
end

function ATSW_GetTradeSkillTools(recipeID)
	return ATSW_API.GetRecipeRequirements(recipeID);
end

function ATSW_GetTradeSkillRecipeLink(recipeID)
	return ATSW_API.GetRecipeLink(recipeID);
end
