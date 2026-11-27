-- Advanced Trade Skill Window v0.7.0 (WoW 12.x Port)
-- original copyright 2006 by Rene Schneider (Slarti on EU-Blackhand)

-- main script file

ATSW_TRADE_SKILLS_DISPLAYED = 23;
ATSW_MAX_TRADE_SKILL_REAGENTS = 8;
ATSW_TRADE_SKILL_HEIGHT = 16;
ATSW_MAX_DELAY = 4.0;
ATSW_MAX_RETRIES = 5;

ATSWTypeColor = {};
ATSWTypeColor["optimal"] = { r = 1.00, g = 0.50, b = 0.25 };
ATSWTypeColor["medium"]  = { r = 1.00, g = 1.00, b = 0.00 };
ATSWTypeColor["easy"]    = { r = 0.25, g = 0.75, b = 0.25 };
ATSWTypeColor["trivial"] = { r = 0.50, g = 0.50, b = 0.50 };
ATSWTypeColor["header"]  = { r = 1.00, g = 0.82, b = 0 };

ATSWRarityColor = {};
ATSWRarityColor[5] = { r = 0.64, g = 0.21, b = 0.93 };
ATSWRarityColor[4] = { r = 0.00, g = 0.44, b = 0.87 };
ATSWRarityColor[3] = { r = 0.12, g = 1.00, b = 0.00 };
ATSWRarityColor[2] = { r = 1.00, g = 1.00, b = 1.00 };
ATSWRarityColor[1] = { r = 0.62, g = 0.62, b = 0.62 };

ATSWRarityNames = {};
ATSWRarityNames["purple"] = 5;
ATSWRarityNames["blue"]   = 4;
ATSWRarityNames["green"]  = 3;
ATSWRarityNames["white"]  = 2;
ATSWRarityNames["grey"]   = 1;

atsw_tradeskilllist = {};
atsw_tradeskillByRecipeID = {};
atsw_tradeskillheaders = {};
atsw_skilllisting = {};
atsw_tradeskillcounter = {};
atsw_tradeskillinvcounter = {};
atsw_selectedskill = "";
atsw_displayedgroup = "";
atsw_retries = 0;
atsw_retrydelay = 0;
atsw_retry = false;
atsw_working = false;
atsw_processingtimeout = 0;
atsw_scans = 0;
atsw_updatedelay = 0;
atsw_uncategorizedexpanded = true;
atsw_tradeskillid = {};
atsw_orderby = {};
atsw_updating = false;
atsw_incombat = false;
atsw_bankopened = false;
atsw_disabled = {};
atsw_savedqueue = {};
atsw_savednecessaryitems = {};
atsw_is_sorted = false;
atsw_prescanned = {};
atsw_newrecipelinks = true;
atsw_itemlist_ids = {};
atsw_bankitemlist_ids = {};
atsw_merchantlist_ids = {};

atsw_pending_tradeskill_open = false;
atsw_embeddedmode = true;
atsw_professions_hooked = false;
atsw_native_badge_frame = nil;
atsw_native_schematic_badge = nil;
atsw_native_overlay_container = nil;
atsw_native_row_overlays = setmetatable({}, { __mode = "k" });
atsw_native_onlycraftable = false;

-- Built-in fallback table of standard vendor-sold crafting reagents by itemID
-- (augmented dynamically whenever MERCHANT_SHOW scans any merchant)
atsw_default_merchant_ids = {
	-- Threads & Tailoring dyes/bleach
	[2320] = true,  -- Coarse Thread
	[2321] = true,  -- Fine Thread
	[4291] = true,  -- Silken Thread
	[8343] = true,  -- Heavy Silken Thread
	[14341] = true, -- Rune Thread
	[2324] = true,  -- Bleach
	[2325] = true,  -- Black Dye
	[2604] = true,  -- Red Dye
	[2605] = true,  -- Green Dye
	[4340] = true,  -- Gray Dye
	[4341] = true,  -- Yellow Dye
	[4342] = true,  -- Purple Dye
	[6260] = true,  -- Blue Dye
	[6261] = true,  -- Orange Dye
	[10290] = true, -- Pink Dye
	-- Leatherworking / Blacksmithing / Engineering vendor mats
	[4289] = true,  -- Salt
	[2880] = true,  -- Weak Flux
	[3466] = true,  -- Strong Flux
	[18567] = true, -- Elemental Flux
	[3857] = true,  -- Coal
	[4399] = true,  -- Wooden Stock
	[4400] = true,  -- Heavy Stock
	-- Alchemy / Cooking vendor vials & staples
	[3371] = true,  -- Empty Vial
	[3372] = true,  -- Leaded Vial
	[8925] = true,  -- Crystal Vial
	[18256] = true, -- Imbued Vial
	[159] = true,   -- Refreshing Spring Water
	[1179] = true,  -- Ice Cold Milk
	[1708] = true,  -- Sweet Nectar
	[2678] = true,  -- Mild Spices
	[2692] = true,  -- Hot Spices
	[3713] = true,  -- Soothing Spices
	[17194] = true, -- Holiday Spices
	[2665] = true,  -- Stormwind Seasoning Herbs
	[30817] = true, -- Simple Flour
	[2596] = true,  -- Skin of Dwarven Stout
	[2894] = true,  -- Rhapsody Malt
	[4600] = true,  -- Cherry Grog
	-- Enchanting / Inscription / Jewelcrafting vendor mats
	[4470] = true,  -- Simple Wood
	[11291] = true, -- Star Wood
	[6217] = true,  -- Copper Rod
	[38682] = true, -- Enchanting Vellum
	[39350] = true, -- Weapon Vellum
	[39354] = true, -- Light Parchment
	[39501] = true, -- Heavy Parchment
	[39502] = true, -- Resilient Parchment
	[20815] = true, -- Jeweler's Kit
};

function ATSW_ApplyPanelBackdrop(frame)
	if not frame or not frame.SetBackdrop then return; end
	frame:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true,
		tileSize = 32,
		edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	});
	frame:SetBackdropColor(0.05, 0.06, 0.09, 0.92);
end

-- Self-contained scroll frame helpers (zero reliance on deprecated FauxScrollFrameTemplate globals)
function ATSW_FauxScrollFrame_GetOffset(frame)
	if not frame then return 0; end
	return frame.offset or 0;
end

function ATSW_FauxScrollFrame_SetOffset(frame, offset)
	if not frame then return; end
	frame.offset = math.max(0, offset or 0);
end

function ATSW_FauxScrollFrame_Update(frame, numItems, numToDisplay, valueStep, button, smallWidth, bigWidth, highlightFrame, smallHighlightWidth, bigHighlightWidth)
	if not frame then return false; end
	local sb = _G[frame:GetName() .. "ScrollBar"];
	local maxOffset = math.max(0, (numItems or 0) - (numToDisplay or 1));
	local step = valueStep or 16;
	local currentOffset = math.min(frame.offset or 0, maxOffset);
	frame.offset = currentOffset;

	if sb then
		sb.scrollStep = step;
		sb:SetMinMaxValues(0, maxOffset * step);
		sb:SetValueStep(step);
		local desired = currentOffset * step;
		if math.abs((sb:GetValue() or 0) - desired) > 0.5 then
			sb:SetValue(desired);
		end
	end

	local showScrollBar = numItems > numToDisplay;
	if showScrollBar then
		frame:Show();
		if sb then sb:Show(); end
	else
		frame:Hide();
		if sb then sb:Hide(); end
	end

	if highlightFrame and smallHighlightWidth and bigHighlightWidth then
		if showScrollBar then
			highlightFrame:SetWidth(smallHighlightWidth);
		else
			highlightFrame:SetWidth(bigHighlightWidth);
		end
	end

	return showScrollBar;
end

function ATSW_FauxScrollFrame_OnVerticalScroll(frame, value, itemHeight, updateFunction)
	if not frame then return; end
	local step = itemHeight or 16;
	local newOffset = math.max(0, math.floor((value / step) + 0.5));
	if frame.offset ~= newOffset then
		frame.offset = newOffset;
		if updateFunction then
			updateFunction();
		end
	end
end

-- Self-contained dropdown menu helpers (zero reliance on deprecated UIDropDownMenuTemplate)
local atsw_activeDropDownMenuItems = {};
local atsw_activeDropDownFrame = nil;

function ATSW_DropDown_CreateInfo()
	return {};
end

function ATSW_DropDown_AddButton(info)
	if info then
		table.insert(atsw_activeDropDownMenuItems, info);
	end
end

function ATSW_DropDown_Initialize(frame, initFunc)
	if not frame then return; end
	frame.initialize = initFunc;
end

function ATSW_DropDown_SetWidth(frame, width)
	if not frame then return; end
	frame:SetWidth((width or 120) + 20);
end

function ATSW_DropDown_SetText(frame, text)
	if not frame then return; end
	local fs = _G[frame:GetName() .. "Text"];
	if fs then
		fs:SetText(text or "");
	end
end

function ATSW_DropDown_GetText(frame)
	if not frame then return ""; end
	local fs = _G[frame:GetName() .. "Text"];
	return (fs and fs:GetText()) or "";
end

function ATSW_DropDown_SetSelectedID(frame, id)
	if not frame then return; end
	frame.selectedID = id;
	if frame.initialize then
		atsw_activeDropDownMenuItems = {};
		frame.initialize(frame);
		local item = atsw_activeDropDownMenuItems[id];
		if item and item.text then
			ATSW_DropDown_SetText(frame, item.text);
		end
	end
end

function ATSW_DropDown_ToggleMenu(frame)
	if not frame or not ATSWDropDownMenuFrame then return; end
	if ATSWDropDownMenuFrame:IsShown() and atsw_activeDropDownFrame == frame then
		ATSWDropDownMenuFrame:Hide();
		atsw_activeDropDownFrame = nil;
		return;
	end
	if not frame.initialize then return; end

	atsw_activeDropDownFrame = frame;
	atsw_activeDropDownMenuItems = {};
	frame.initialize(frame);

	local count = #atsw_activeDropDownMenuItems;
	if count == 0 then
		ATSWDropDownMenuFrame:Hide();
		return;
	end

	local maxWidth = math.max(140, frame:GetWidth());
	ATSWDropDownMenuFrame.buttons = ATSWDropDownMenuFrame.buttons or {};
	for _, b in ipairs(ATSWDropDownMenuFrame.buttons) do
		b:Hide();
	end

	for i = 1, count, 1 do
		local info = atsw_activeDropDownMenuItems[i];
		local btn = ATSWDropDownMenuFrame.buttons[i];
		if not btn then
			btn = CreateFrame("Button", "ATSWDropDownMenuButton" .. i, ATSWDropDownMenuFrame);
			btn:SetHeight(18);
			btn:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD");
			local txt = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
			txt:SetPoint("LEFT", btn, "LEFT", 16, 0);
			txt:SetPoint("RIGHT", btn, "RIGHT", -6, 0);
			txt:SetJustifyH("LEFT");
			btn.label = txt;
			local chk = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall");
			chk:SetPoint("LEFT", btn, "LEFT", 4, 0);
			chk:SetText(">");
			btn.checkMark = chk;
			ATSWDropDownMenuFrame.buttons[i] = btn;
		end
		btn:SetID(i);
		btn:ClearAllPoints();
		btn:SetPoint("TOPLEFT", ATSWDropDownMenuFrame, "TOPLEFT", 8, -8 - ((i - 1) * 18));
		btn:SetPoint("RIGHT", ATSWDropDownMenuFrame, "RIGHT", -8, 0);
		btn.label:SetText(info.text or "");
		if info.checked then
			btn.checkMark:Show();
		else
			btn.checkMark:Hide();
		end
		btn.GetText = function(self)
			return self.label:GetText();
		end
		btn:SetScript("OnClick", function(self)
			ATSWDropDownMenuFrame:Hide();
			if info.func then
				info.func(self);
			end
		end);
		btn:Show();
		local strWidth = (btn.label:GetStringWidth() or 80) + 34;
		if strWidth > maxWidth then
			maxWidth = strWidth;
		end
	end

	ATSWDropDownMenuFrame:SetWidth(maxWidth + 16);
	ATSWDropDownMenuFrame:SetHeight(16 + (count * 18));
	ATSWDropDownMenuFrame:ClearAllPoints();
	ATSWDropDownMenuFrame:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -2);
	ATSWDropDownMenuFrame:Show();
end

-- Utility helper to safely color button FontStrings in modern WoW
function ATSW_SetButtonTextColor(button, r, g, b)
	if not button then return; end
	local fs = button:GetFontString();
	if fs then
		fs:SetTextColor(r, g, b);
	end
end

function ATSW_PlaySound(soundKitID)
	if PlaySound and soundKitID then
		PlaySound(soundKitID);
	end
end

function ATSW_EnsureSavedVariables()
	if type(atsw_orderby) ~= "table" then atsw_orderby = {}; end
	if type(atsw_disabled) ~= "table" then atsw_disabled = {}; end
	if type(atsw_savedqueue) ~= "table" then atsw_savedqueue = {}; end
	if type(atsw_savednecessaryitems) ~= "table" then atsw_savednecessaryitems = {}; end
	if type(atsw_customsorting) ~= "table" then atsw_customsorting = {}; end
	if type(atsw_customheaders) ~= "table" then atsw_customheaders = {}; end
	if type(atsw_itemlist) ~= "table" then atsw_itemlist = {}; end
	if type(atsw_bankitemlist) ~= "table" then atsw_bankitemlist = {}; end
	if type(atsw_merchantlist) ~= "table" then atsw_merchantlist = {}; end
	if type(atsw_merchantlist_ids) ~= "table" then atsw_merchantlist_ids = {}; end
	if type(atsw_prescanned) ~= "table" then atsw_prescanned = {}; end
	if atsw_embeddedmode == nil then atsw_embeddedmode = true; end
	if atsw_native_onlycraftable == nil then atsw_native_onlycraftable = false; end
	atsw_consideralts = false;
end

function ATSW_SafeRegisterEvent(frame, event)
	if frame and frame.RegisterEvent and event then
		pcall(frame.RegisterEvent, frame, event);
	end
end

function ATSW_SafeRegisterUnitEvent(frame, event, unit1, unit2)
	if frame and frame.RegisterUnitEvent and event then
		pcall(frame.RegisterUnitEvent, frame, event, unit1, unit2);
	end
end

function ATSW_UnregisterCastEvents()
	if not ATSWFrame then return; end
	pcall(ATSWFrame.UnregisterEvent, ATSWFrame, "UNIT_SPELLCAST_STOP");
	pcall(ATSWFrame.UnregisterEvent, ATSWFrame, "UNIT_SPELLCAST_CHANNEL_STOP");
	pcall(ATSWFrame.UnregisterEvent, ATSWFrame, "UNIT_SPELLCAST_START");
	pcall(ATSWFrame.UnregisterEvent, ATSWFrame, "UNIT_SPELLCAST_INTERRUPTED");
end

function ATSW_OnLoad(self)
	SLASH_ATSW1 = "/atsw";
	SlashCmdList["ATSW"] = ATSW_Command;

	ATSW_SafeRegisterEvent(self, "ADDON_LOADED");
	ATSW_SafeRegisterEvent(self, "TRADE_SKILL_LIST_UPDATE");
	ATSW_SafeRegisterEvent(self, "TRADE_SKILL_DATA_SOURCE_CHANGED");
	ATSW_SafeRegisterEvent(self, "TRADE_SKILL_DETAILS_UPDATE");
	ATSW_SafeRegisterEvent(self, "TRADE_SKILL_CLOSE");
	ATSW_SafeRegisterEvent(self, "TRADE_SKILL_SHOW");
	ATSW_SafeRegisterEvent(self, "UNIT_PORTRAIT_UPDATE");
	ATSW_SafeRegisterEvent(self, "BANKFRAME_OPENED");
	ATSW_SafeRegisterEvent(self, "BANKFRAME_CLOSED");
	ATSW_SafeRegisterEvent(self, "PLAYERBANKSLOTS_CHANGED");
	ATSW_SafeRegisterEvent(self, "MERCHANT_SHOW");
	ATSW_SafeRegisterEvent(self, "MERCHANT_UPDATE");
	ATSW_SafeRegisterEvent(self, "MERCHANT_CLOSED");
	ATSW_SafeRegisterEvent(self, "BAG_UPDATE");
	ATSW_SafeRegisterEvent(self, "BAG_UPDATE_DELAYED");
	ATSW_SafeRegisterEvent(self, "TRAINER_CLOSED");
	ATSW_SafeRegisterEvent(self, "PLAYER_REGEN_DISABLED");
	ATSW_SafeRegisterEvent(self, "PLAYER_REGEN_ENABLED");
	ATSW_SafeRegisterEvent(self, "AUCTION_HOUSE_CLOSED");
	ATSW_SafeRegisterEvent(self, "AUCTION_HOUSE_SHOW");
	ATSW_SafeRegisterEvent(self, "PLAYER_LOGOUT");
	ATSW_SafeRegisterEvent(self, "UI_ERROR_MESSAGE");
	ATSW_SafeRegisterEvent(self, "ADDON_ACTION_FAILED");

	if ATSWInvSlotDropDown then ATSWInvSlotDropDown_OnLoad(ATSWInvSlotDropDown); end
	if ATSWSubClassDropDown then ATSWSubClassDropDown_OnLoad(ATSWSubClassDropDown); end
	if ATSWAllReagentListCharDropDown then ATSWAllReagentListCharDropDown_OnLoad(ATSWAllReagentListCharDropDown); end
	ATSW_HookProfessionsFrame();
end

function ATSW_AnchorToProfessionsFrame()
	if not ATSWFrame then return; end
	if ProfessionsFrame and ProfessionsFrame:IsShown() then
		ATSWFrame:ClearAllPoints();
		ATSWFrame:SetPoint("TOPLEFT", ProfessionsFrame, "TOPRIGHT", 6, 0);
	else
		if not ATSWFrame:GetPoint() then
			ATSWFrame:ClearAllPoints();
			ATSWFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -104);
		end
		if C_Timer and C_Timer.After then
			C_Timer.After(0, function()
				if ProfessionsFrame and ProfessionsFrame:IsShown() and ATSWFrame and ATSWFrame:IsShown() then
					ATSWFrame:ClearAllPoints();
					ATSWFrame:SetPoint("TOPLEFT", ProfessionsFrame, "TOPRIGHT", 6, 0);
				end
			end);
		end
	end
end

function ATSW_FormatWindowTitle(titleName)
	local cleanName = (titleName and titleName ~= "") and titleName or (PROFESSIONS_CRAFTING or "Trade Skills");
	if TRADE_SKILL_TITLE and string.find(TRADE_SKILL_TITLE, "%%s") then
		return string.format(TRADE_SKILL_TITLE, cleanName) .. " - " .. ATSW_VERSION;
	end
	return cleanName .. " - " .. ATSW_VERSION;
end

function ATSW_ShowWindow()
	ATSW_EnsureSavedVariables();
	local playerName = UnitName("player") or "Player";
	if not atsw_orderby[playerName] then atsw_orderby[playerName] = {}; end
	if not atsw_orderby[playerName][atsw_selectedskill] then
		atsw_orderby[playerName][atsw_selectedskill] = "nothing";
	end

	atsw_is_sorted = false;
	if atsw_subclassfiltered[atsw_selectedskill] == nil then atsw_subclassfiltered[atsw_selectedskill] = {}; end
	if atsw_invslotfiltered[atsw_selectedskill] == nil then atsw_invslotfiltered[atsw_selectedskill] = {}; end

	if ATSWNativePanel and ATSWNativePanel:IsShown() then
		ATSWNativePanel:Hide();
	end
	if atsw_native_badge_frame then
		atsw_native_badge_frame:Hide();
	end
	if atsw_native_overlay_container then
		atsw_native_overlay_container:Hide();
	end

	ATSW_AnchorToProfessionsFrame();
	ATSWCheckerFrame:Show();
	ATSWFrame:Show();
	SetPortraitTexture(ATSWFramePortrait, "player");

	ATSW_RebuildRecipeItemMap();
	ATSW_CreateTradeSkillList();

	local selID = ATSW_GetTradeSkillSelectionIndex();
	if selID and selID > 0 and atsw_tradeskillByRecipeID[selID] then
		ATSWFrame_SetSelection(selID);
	else
		local firstID = ATSW_GetFirstTradeSkill();
		if firstID and firstID > 0 then
			ATSWFrame_SetSelection(firstID);
			ATSW_FauxScrollFrame_SetOffset(ATSWListScrollFrame, 0);
		end
		if ATSWListScrollFrameScrollBar then
			ATSWListScrollFrameScrollBar:SetValue(0);
		end
	end

	local titleName = ATSW_GetTradeSkillLine();
	ATSWFrameTitleText:SetText(ATSW_FormatWindowTitle(titleName));
	ATSW_AdjustFrame();
	ATSW_ResetPossibleItemCounts();
	ATSW_CreateSkillListing();
	ATSWInv_UpdateItemList();
	ATSWFrame_UpdateQueue();
	ATSWInv_UpdateQueuedItemList();
	ATSWFrame_Update();
	ATSWInputBox:SetText("1");
	atsw_updatedelay = 0.5;
end

function ATSW_IsEmbeddedVisible()
	return ATSWNativePanel and ATSWNativePanel:IsVisible() or false;
end

function ATSW_IsAnyUIVisible()
	return (ATSWFrame and ATSWFrame:IsVisible()) or ATSW_IsEmbeddedVisible();
end

function ATSW_SafeSetQueueButtons(enabled, text)
	local label = text or ATSW_STARTQUEUE;
	local hasQueue = #atsw_queue > 0;
	if ATSWQueueStartStopButton then
		if enabled and hasQueue then ATSWQueueStartStopButton:Enable(); else ATSWQueueStartStopButton:Disable(); end
		ATSWQueueStartStopButton:SetText(label);
	end
	if ATSWQueueDeleteButton then
		if enabled and hasQueue then ATSWQueueDeleteButton:Enable(); else ATSWQueueDeleteButton:Disable(); end
	end
	if ATSWNativeStartStopButton then
		if enabled and hasQueue then
			ATSWNativeStartStopButton:Enable();
		else
			ATSWNativeStartStopButton:Disable();
		end
		ATSWNativeStartStopButton:SetText(label);
	end
	if ATSWNativeDeleteButton then
		if enabled and hasQueue then
			ATSWNativeDeleteButton:Enable();
		else
			ATSWNativeDeleteButton:Disable();
		end
	end
end

function ATSW_StartOrContinueProcessing()
	if InCombatLockdown and InCombatLockdown() then
		ATSW_DisplayMessage("ATSW: Cannot process crafting queue while in combat.");
		return;
	end
	local btnText = (ATSWNativeStartStopButton and ATSWNativeStartStopButton:GetText())
		or (ATSWQueueStartStopButton and ATSWQueueStartStopButton:GetText());
	if btnText == ATSW_CONTINUEQUEUE then
		if #atsw_queue > 0 then
			ATSW_ProcessIt();
			if atsw_processing then
				ATSW_SafeSetQueueButtons(true, ATSW_STOPQUEUE);
			end
		else
			ATSW_StartStopProcessing();
		end
	else
		ATSW_StartStopProcessing();
	end
end

function ATSW_GetNativeSelectedRecipeID()
	if not ProfessionsFrame or not ProfessionsFrame.CraftingPage then return nil; end
	local page = ProfessionsFrame.CraftingPage;
	if page.SchematicForm and page.SchematicForm.GetRecipeInfo then
		local ok, info = pcall(page.SchematicForm.GetRecipeInfo, page.SchematicForm);
		if ok and info and info.recipeID then
			return info.recipeID;
		end
	end
	if page.GetCurrentRecipeInfo then
		local ok, info = pcall(page.GetCurrentRecipeInfo, page);
		if ok and info and info.recipeID then
			return info.recipeID;
		end
	end
	return atsw_selectedRecipeID;
end

function ATSW_SyncSelectedRecipeFromNative()
	local recipeID = ATSW_GetNativeSelectedRecipeID();
	if recipeID and recipeID > 0 then
		atsw_selectedRecipeID = recipeID;
	end
	return atsw_selectedRecipeID;
end

function ATSW_FormatCountNumber(n)
	if not n then return "0"; end
	if n >= 99 then return "99+"; end
	return tostring(n);
end

function ATSW_EnsureNativeOverlayContainer()
	if not atsw_native_overlay_container then
		atsw_native_overlay_container = CreateFrame("Frame", "ATSWNativeOverlayContainer", UIParent);
		atsw_native_overlay_container:SetFrameStrata("HIGH");
		atsw_native_overlay_container:EnableMouse(false);
		atsw_native_overlay_container:SetAllPoints(UIParent);
	end
	return atsw_native_overlay_container;
end

function ATSW_GetOrCreateNativeRowOverlay(rowFrame)
	local overlay = atsw_native_row_overlays[rowFrame];
	if not overlay then
		local container = ATSW_EnsureNativeOverlayContainer();
		overlay = CreateFrame("Frame", nil, container);
		overlay:EnableMouse(false);
		overlay.countText = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall");
		overlay.countText:SetPoint("RIGHT", overlay, "RIGHT", -28, 0);
		overlay.countText:SetJustifyH("RIGHT");
		overlay.dimTex = overlay:CreateTexture(nil, "BACKGROUND");
		overlay.dimTex:SetAllPoints(overlay);
		overlay.dimTex:SetColorTexture(0.04, 0.04, 0.06, 0.62);
		overlay.dimTex:Hide();
		atsw_native_row_overlays[rowFrame] = overlay;
	end
	overlay:ClearAllPoints();
	overlay:SetPoint("TOPLEFT", rowFrame, "TOPLEFT", 0, 0);
	overlay:SetPoint("BOTTOMRIGHT", rowFrame, "BOTTOMRIGHT", 0, 0);
	local ok, lvl = pcall(rowFrame.GetFrameLevel, rowFrame);
	if ok and type(lvl) == "number" then
		overlay:SetFrameLevel(math.max(1, lvl + 3));
	end
	return overlay;
end

function ATSW_HideAllNativeRowOverlays()
	for _, overlay in pairs(atsw_native_row_overlays) do
		if overlay then
			overlay:Hide();
		end
	end
end

function ATSW_UpdateNativeRecipeRow(rowFrame)
	if not rowFrame or not rowFrame.GetElementData then return; end
	local elementData = rowFrame:GetElementData();
	local data = elementData and ((elementData.GetData and elementData:GetData()) or elementData.data or elementData);
	local recipeInfo = data and data.recipeInfo;
	if not recipeInfo or not recipeInfo.recipeID then
		local existing = atsw_native_row_overlays[rowFrame];
		if existing then existing:Hide(); end
		return;
	end

	local recipeID = recipeInfo.recipeID;
	local totalPossible, bagsPossible;
	if atsw_tradeskillByRecipeID[recipeID] then
		totalPossible = ATSW_GetNumItemsPossible(recipeID);
		bagsPossible = ATSW_GetNumItemsPossibleWithInventory(recipeID);
	else
		totalPossible = recipeInfo.numAvailable or 0;
		bagsPossible = totalPossible;
	end

	local shouldDim = (atsw_native_onlycraftable == true and totalPossible <= 0);
	if totalPossible <= 0 and not shouldDim then
		local existing = atsw_native_row_overlays[rowFrame];
		if existing then existing:Hide(); end
		return;
	end

	local overlay = ATSW_GetOrCreateNativeRowOverlay(rowFrame);
	if shouldDim then
		overlay.dimTex:Show();
	else
		overlay.dimTex:Hide();
	end

	if totalPossible > 0 then
		local totalStr = ATSW_FormatCountNumber(totalPossible);
		if atsw_multicount == true then
			overlay.countText:SetText("[" .. totalStr .. "]");
		else
			overlay.countText:SetText("[" .. bagsPossible .. "/" .. totalStr .. "]");
		end
		if bagsPossible > 0 then
			overlay.countText:SetTextColor(0.35, 0.95, 0.45);
		elseif atsw_considermerchants == true then
			overlay.countText:SetTextColor(0.35, 0.85, 1.00);
		else
			overlay.countText:SetTextColor(0.98, 0.78, 0.25);
		end
		overlay.countText:Show();
	else
		overlay.countText:Hide();
	end
	overlay:Show();
end

function ATSW_UpdateNativeRecipeListCounts()
	if not ProfessionsFrame or not ProfessionsFrame.CraftingPage or not ProfessionsFrame.CraftingPage:IsShown() then
		ATSW_HideAllNativeRowOverlays();
		if atsw_native_overlay_container then atsw_native_overlay_container:Hide(); end
		return;
	end
	if atsw_embeddedmode == false then
		ATSW_HideAllNativeRowOverlays();
		if atsw_native_overlay_container then atsw_native_overlay_container:Hide(); end
		return;
	end
	ATSW_EnsureNativeOverlayContainer();
	if ProfessionsFrame.GetScale then
		atsw_native_overlay_container:SetScale(ProfessionsFrame:GetScale() or 1);
	end
	atsw_native_overlay_container:Show();
	ATSW_HideAllNativeRowOverlays();
	local recipeList = ProfessionsFrame.CraftingPage.RecipeList;
	local scrollBox = recipeList and recipeList.ScrollBox;
	if scrollBox and scrollBox.ForEachFrame then
		pcall(scrollBox.ForEachFrame, scrollBox, ATSW_UpdateNativeRecipeRow);
	end
end

function ATSW_UpdateEmbeddedUI()
	ATSW_UpdateNativeRecipeListCounts();
	if not ATSWNativePanel then return; end

	if ATSWNativeStatusText and ATSWNativeDecrementButton then
		ATSWNativeStatusText:ClearAllPoints();
		ATSWNativeStatusText:SetPoint("TOPLEFT", ATSWNativePanel, "TOPLEFT", 12, -11);
		ATSWNativeStatusText:SetPoint("RIGHT", ATSWNativeDecrementButton, "LEFT", -8, 0);
	end

	ATSW_SyncSelectedRecipeFromNative();
	local recipeID = atsw_selectedRecipeID;
	local entry = recipeID and atsw_tradeskillByRecipeID[recipeID];
	local bagsPossible = 0;
	local totalPossible = 0;
	local canSelectCraft = false;

	if entry then
		bagsPossible = ATSW_GetNumItemsPossibleWithInventory(recipeID);
		totalPossible = ATSW_GetNumItemsPossible(recipeID);
		local totalStr = ATSW_FormatCountNumber(totalPossible);
		canSelectCraft = true;
		if ATSWNativeStatusText then
			local displayName = entry.name or "";
			ATSWNativeStatusText:SetText(string.format("|cffffd100%s|r  |cff9ca3af(|rBags: |cff59f273%d|r  Total: |cffffc840%s|r|cff9ca3af)|r", displayName, bagsPossible, totalStr));
		end
		if atsw_native_badge_frame and atsw_native_schematic_badge then
			atsw_native_schematic_badge:SetText(string.format("ATSW Bags: %d  |  Total: %s", bagsPossible, totalStr));
			if bagsPossible > 0 then
				atsw_native_schematic_badge:SetTextColor(0.35, 0.95, 0.45);
			elseif totalPossible > 0 and atsw_considermerchants == true then
				atsw_native_schematic_badge:SetTextColor(0.35, 0.85, 1.00);
			elseif totalPossible > 0 then
				atsw_native_schematic_badge:SetTextColor(0.98, 0.78, 0.25);
			else
				atsw_native_schematic_badge:SetTextColor(0.65, 0.65, 0.68);
			end
			if ProfessionsFrame and ProfessionsFrame.GetScale then
				atsw_native_badge_frame:SetScale(ProfessionsFrame:GetScale() or 1);
			end
			atsw_native_badge_frame:Show();
		end
	else
		if ATSWNativeStatusText then
			ATSWNativeStatusText:SetText("|cff9ca3afSelect a recipe to queue|r");
		end
		if atsw_native_badge_frame then
			atsw_native_badge_frame:Hide();
		end
	end

	if ATSWNativeQueueButton then
		if canSelectCraft then ATSWNativeQueueButton:Enable(); else ATSWNativeQueueButton:Disable(); end
	end
	if ATSWNativeQueueAllButton then
		if canSelectCraft and totalPossible > 0 then ATSWNativeQueueAllButton:Enable(); else ATSWNativeQueueAllButton:Disable(); end
	end
	if ATSWNativeBankCheck then ATSWNativeBankCheck:SetChecked(atsw_considerbank == true); end
	if ATSWNativeVendorCheck then ATSWNativeVendorCheck:SetChecked(atsw_considermerchants == true); end
	if ATSWNativeSeparateCheck then ATSWNativeSeparateCheck:SetChecked(atsw_multicount ~= true); end
	if ATSWNativeOnlyCraftableCheck then ATSWNativeOnlyCraftableCheck:SetChecked(atsw_native_onlycraftable == true); end

	local currentLabel = (ATSWNativeStartStopButton and ATSWNativeStartStopButton:GetText())
		or (ATSWQueueStartStopButton and ATSWQueueStartStopButton:GetText())
		or ATSW_STARTQUEUE;
	local desiredLabel = ATSW_STARTQUEUE;
	if atsw_processing then
		desiredLabel = (currentLabel == ATSW_CONTINUEQUEUE) and ATSW_CONTINUEQUEUE or ATSW_STOPQUEUE;
	elseif currentLabel == ATSW_CONTINUEQUEUE then
		desiredLabel = ATSW_CONTINUEQUEUE;
	end
	ATSW_SafeSetQueueButtons(true, desiredLabel);

	if #atsw_queue > 0 then
		ATSWNativePanel:SetHeight(174);
		if ATSWNativeQueueHeaderText then
			ATSWNativeQueueHeaderText:SetText(string.format("Crafting Queue (%d step%s)", #atsw_queue, #atsw_queue == 1 and "" or "s"));
			ATSWNativeQueueHeaderText:Show();
		end
	else
		ATSWNativePanel:SetHeight(66);
		if ATSWNativeQueueHeaderText then
			ATSWNativeQueueHeaderText:Hide();
		end
	end
end

function ATSW_UpdateAllUIs()
	if ATSWFrame and ATSWFrame:IsVisible() then
		ATSWFrame_Update();
	end
	if ATSW_IsEmbeddedVisible() or (ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage:IsShown()) then
		ATSW_UpdateEmbeddedUI();
	end
	ATSWFrame_UpdateQueue();
end

function ATSW_NativeIncrement_OnClick()
	if not ATSWNativeInputBox then return; end
	local val = ATSWNativeInputBox:GetNumber() or 1;
	if val < 200 then
		ATSWNativeInputBox:SetNumber(val + 1);
	end
	ATSWNativeInputBox:ClearFocus();
end

function ATSW_NativeDecrement_OnClick()
	if not ATSWNativeInputBox then return; end
	local val = ATSWNativeInputBox:GetNumber() or 1;
	if val > 1 then
		ATSWNativeInputBox:SetNumber(val - 1);
	end
	ATSWNativeInputBox:ClearFocus();
end

function ATSW_NativeQueueSelected()
	ATSW_SyncSelectedRecipeFromNative();
	if not atsw_selectedRecipeID or not atsw_tradeskillByRecipeID[atsw_selectedRecipeID] then return; end
	local qty = (ATSWNativeInputBox and ATSWNativeInputBox:GetNumber()) or 1;
	if qty < 1 then qty = 1; end
	if ATSWNativeInputBox then ATSWNativeInputBox:ClearFocus(); end
	ATSW_AddJob(atsw_selectedRecipeID, qty);
	ATSW_UpdateAllUIs();
end

function ATSW_NativeQueueAll()
	ATSW_SyncSelectedRecipeFromNative();
	if not atsw_selectedRecipeID or not atsw_tradeskillByRecipeID[atsw_selectedRecipeID] then return; end
	local possible = ATSW_GetNumItemsPossible(atsw_selectedRecipeID);
	if possible and possible > 0 then
		if possible >= 99 and ATSW_CheckIfCreatedOnlyWithVendorStuff(atsw_selectedRecipeID) then
			local boxQty = (ATSWNativeInputBox and ATSWNativeInputBox:GetNumber()) or 1;
			possible = (boxQty > 1) and boxQty or 10;
		end
		ATSW_AddJob(atsw_selectedRecipeID, possible);
		ATSW_UpdateAllUIs();
	end
end

function ATSW_NativeToggleReagents()
	ATSW_ToggleReagentFrame();
	if ATSWReagentFrame and ATSWReagentFrame:IsVisible() and ProfessionsFrame and ProfessionsFrame:IsVisible() then
		ATSWReagentFrame:ClearAllPoints();
		ATSWReagentFrame:SetPoint("TOPLEFT", ProfessionsFrame, "TOPRIGHT", 6, 0);
	end
end

function ATSW_ShowEmbedded()
	ATSW_EnsureSavedVariables();
	ATSW_HookProfessionsFrame();
	if not ProfessionsFrame or not ProfessionsFrame.CraftingPage then
		ATSW_ShowWindow();
		return;
	end
	if ATSWFrame and ATSWFrame:IsVisible() then
		ATSWFrame:Hide();
	end

	local playerName = UnitName("player") or "Player";
	ATSW_GetSelectedSkill();
	if not atsw_orderby[playerName] then atsw_orderby[playerName] = {}; end
	if not atsw_orderby[playerName][atsw_selectedskill] then
		atsw_orderby[playerName][atsw_selectedskill] = "nothing";
	end
	atsw_displayedgroup = atsw_selectedskill;

	if ATSWNativePanel then
		if ProfessionsFrame.GetScale then
			ATSWNativePanel:SetScale(ProfessionsFrame:GetScale() or 1);
		end
		ATSWNativePanel:ClearAllPoints();
		ATSWNativePanel:SetPoint("TOPLEFT", ProfessionsFrame, "BOTTOMLEFT", 0, 2);
		ATSWNativePanel:SetPoint("TOPRIGHT", ProfessionsFrame, "BOTTOMRIGHT", 0, 2);
		ATSWNativePanel:Show();
	end
	ATSWCheckerFrame:Show();

	ATSW_RebuildRecipeItemMap();
	ATSW_CreateTradeSkillList();
	ATSW_RestoreQueue();
	ATSW_ResetPossibleItemCounts();
	ATSWInv_UpdateItemList();
	ATSW_SyncSelectedRecipeFromNative();
	ATSW_UpdateAllUIs();
end

function ATSW_HideEmbedded()
	if ATSW_IsEmbeddedVisible() then
		ATSW_SaveQueue(false);
	end
	if ATSWNativePanel then
		ATSWNativePanel:Hide();
	end
	if atsw_native_badge_frame then
		atsw_native_badge_frame:Hide();
	end
	ATSW_HideAllNativeRowOverlays();
	if atsw_native_overlay_container then
		atsw_native_overlay_container:Hide();
	end
	if not (ATSWFrame and ATSWFrame:IsVisible()) then
		ATSWCheckerFrame:Hide();
		ATSWReagentFrame:Hide();
	end
end

function ATSW_OpenActiveUI()
	if atsw_embeddedmode ~= false and ProfessionsFrame and ProfessionsFrame.CraftingPage then
		ATSW_ShowEmbedded();
	else
		ATSW_ShowWindow();
	end
end

function ATSW_OnNativeCraftingPageShow()
	if atsw_embeddedmode == false then return; end
	if ATSW_API.IsTradeSkillReady() and ATSW_GetTradeSkillLine() ~= "" then
		ATSW_ShowEmbedded();
	else
		atsw_pending_tradeskill_open = true;
	end
end

function ATSW_OnNativeCraftingPageHide()
	ATSW_HideEmbedded();
end

function ATSW_HookProfessionsFrame()
	if atsw_professions_hooked or not ProfessionsFrame or not ProfessionsFrame.CraftingPage then
		return;
	end
	atsw_professions_hooked = true;
	local page = ProfessionsFrame.CraftingPage;

	if page.SchematicForm and not atsw_native_badge_frame then
		atsw_native_badge_frame = CreateFrame("Frame", "ATSWNativeBadgeFrame", UIParent);
		atsw_native_badge_frame:SetSize(220, 18);
		atsw_native_badge_frame:SetFrameStrata("HIGH");
		atsw_native_badge_frame:EnableMouse(false);
		atsw_native_badge_frame:SetPoint("TOPRIGHT", page.SchematicForm, "TOPRIGHT", -18, -10);
		atsw_native_badge_frame:Hide();

		atsw_native_schematic_badge = atsw_native_badge_frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall");
		atsw_native_schematic_badge:SetAllPoints(atsw_native_badge_frame);
		atsw_native_schematic_badge:SetJustifyH("RIGHT");
	end

	page:HookScript("OnShow", ATSW_OnNativeCraftingPageShow);
	page:HookScript("OnHide", ATSW_OnNativeCraftingPageHide);
	ProfessionsFrame:HookScript("OnHide", ATSW_OnNativeCraftingPageHide);

	if page.RecipeList and page.RecipeList.ScrollBox and page.RecipeList.ScrollBox.Update then
		hooksecurefunc(page.RecipeList.ScrollBox, "Update", ATSW_UpdateNativeRecipeListCounts);
	end
	if page.SelectRecipe then
		hooksecurefunc(page, "SelectRecipe", function()
			ATSW_SyncSelectedRecipeFromNative();
			ATSW_UpdateEmbeddedUI();
		end);
	end
	if page.SchematicForm and page.SchematicForm.Init then
		hooksecurefunc(page.SchematicForm, "Init", function()
			ATSW_SyncSelectedRecipeFromNative();
			ATSW_UpdateEmbeddedUI();
		end);
	end
end

function ATSW_HideWindow()
	ATSW_SaveQueue(false);
	atsw_processing = false;
	ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
	ATSWFrame:Hide();
	ATSW_HideEmbedded();
end

function ATSW_GetSelectedSkill()
	atsw_selectedskill = ATSW_GetTradeSkillLine();
	local playerName = UnitName("player");
	if not atsw_disabled[playerName] then
		atsw_disabled[playerName] = {};
	end
	if not atsw_disabled[playerName][atsw_selectedskill] then
		atsw_disabled[playerName][atsw_selectedskill] = 0;
	end
end

function ATSW_CheckForRescan()
	atsw_scans = 0;
	local skillname = ATSW_GetTradeSkillLine();
	if skillname and skillname ~= "" then
		if skillname ~= atsw_displayedgroup then
			if atsw_displayedgroup ~= "" then
				ATSW_SaveQueue(false);
			end
			atsw_displayedgroup = skillname;
			atsw_selectedskill = skillname;
			ATSW_RestoreQueue();
			ATSW_RebuildRecipeItemMap();
			ATSW_CreateTradeSkillList();
			ATSW_NoteNecessaryItemsForQueue();
			ATSW_UpdateEmbeddedUI();
		end
	end
end

function ATSW_OnHide()
	if not ATSW_IsEmbeddedVisible() then
		ATSWCheckerFrame:Hide();
		ATSWReagentFrame:Hide();
		atsw_displayedgroup = "";
		atsw_selectedskill = "";
	end
	if ATSWCSFrame then ATSWCSFrame:Hide(); end
	if ATSWDropDownMenuFrame then ATSWDropDownMenuFrame:Hide(); end
end

function ATSW_Command(cmd)
	if cmd == "show" then
		ATSW_GetSelectedSkill();
		ATSW_ShowWindow();
	elseif cmd == "embedded" then
		atsw_embeddedmode = true;
		ATSW_DisplayMessage("ATSW: Embedded native crafting pane mode enabled.");
		if ProfessionsFrame and ProfessionsFrame:IsShown() then
			ATSW_ShowEmbedded();
		elseif ATSWFrame and ATSWFrame:IsVisible() then
			ATSWFrame:Hide();
		end
	elseif cmd == "window" then
		atsw_embeddedmode = false;
		ATSW_DisplayMessage("ATSW: Standalone ATSW window mode enabled.");
		ATSW_HideEmbedded();
		ATSW_GetSelectedSkill();
		ATSW_ShowWindow();
	elseif cmd == "disable" then
		ATSW_DisableForActiveTradeskill();
	elseif cmd == "enable" then
		ATSW_EnableForActiveTradeskill();
	elseif cmd == "reagents" then
		ATSWAllReagentListFrame:Show();
	elseif cmd == "deletequeues" then
		atsw_savedqueue = {};
		atsw_savednecessaryitems = {};
		ATSW_DisplayMessage(ATSW_QUEUESDELETED);
	else
		ATSW_GetSelectedSkill();
		ATSW_OpenActiveUI();
	end
end

function ATSW_DisableForActiveTradeskill()
	if atsw_selectedskill ~= "" then
		atsw_disabled[UnitName("player")][atsw_selectedskill] = 1;
		ATSW_IsEnabled();
		ATSW_HideWindow();
		ATSW_DisplayMessage(ATSW_ACTIVATIONMESSAGE .. " " .. ATSW_DEACTIVATED);
	end
end

function ATSW_EnableForActiveTradeskill()
	if atsw_selectedskill ~= "" then
		atsw_disabled[UnitName("player")][atsw_selectedskill] = 0;
		ATSW_IsEnabled();
		ATSW_ShowWindow();
		ATSW_DisplayMessage(ATSW_ACTIVATIONMESSAGE .. " " .. ATSW_ACTIVATED);
	end
end

function ATSWFrame_Show()
	ATSW_ShowWindow();
end

function ATSW_CheckForTradeSkillWindow(self, elapsed)
	if not elapsed then return; end
	if ATSW_IsEmbeddedVisible() and (not ProfessionsFrame or not ProfessionsFrame:IsVisible()) then
		ATSW_HideEmbedded();
	end
	if ATSW_IsAnyUIVisible() then
		if atsw_updatedelay > 0 then
			atsw_updatedelay = atsw_updatedelay - elapsed;
			if atsw_updatedelay <= 0 then
				ATSW_UpdateAllUIs();
				atsw_updatedelay = 0;
			end
		end
		ATSW_CheckForRescan();
	end
	if atsw_processnext == true then
		atsw_processnext = false;
		ATSW_ProcessNextQueueItem();
	end
	if atsw_processing == true then
		if atsw_processingtimeout ~= 0 then
			if atsw_processingtimeout > 0 then
				atsw_processingtimeout = atsw_processingtimeout - elapsed;
			else
				atsw_processingtimeout = 0;
				atsw_processing = false;
				ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
				ATSW_UnregisterCastEvents();
			end
		end
		if atsw_retry == true then
			if atsw_retrydelay < ATSW_MAX_DELAY then
				atsw_retrydelay = atsw_retrydelay + elapsed;
			else
				atsw_retrydelay = 0;
				ATSW_ProcessNextQueueItem();
			end
		end
	end
end

atsw_iscurrentlyenabled = false;

function ATSW_IsEnabled()
	local playerName = UnitName("player");
	local disabledFlag = atsw_disabled[playerName] and atsw_disabled[playerName][atsw_selectedskill] or 0;
	if (disabledFlag == 0 and not IsShiftKeyDown()) or (disabledFlag == 1 and IsShiftKeyDown()) then
		atsw_iscurrentlyenabled = true;
		return true;
	else
		atsw_iscurrentlyenabled = false;
		return false;
	end
end

function ATSW_IsCurrentlyEnabled()
	return atsw_iscurrentlyenabled;
end

function ATSW_OpenTradeSkillWindow()
	ATSW_HookProfessionsFrame();
	ATSW_GetSelectedSkill();
	if ATSW_IsEnabled() then
		local _, build = GetBuildInfo();
		local locale = GetLocale();
		if atsw_prescanned[atsw_selectedskill] == (build .. locale) and not IsAltKeyDown() then
			ATSW_OpenActiveUI();
		else
			ATSW_InitSlowScan();
		end
	else
		ATSW_HideWindow();
	end
end

function ATSWFrame_OnEvent(self, event, ...)
	if event == "ADDON_LOADED" then
		local addonName = ...;
		if addonName == "AdvancedTradeSkillWindow" then
			ATSW_EnsureSavedVariables();
			ATSW_HookProfessionsFrame();
		elseif addonName == "Blizzard_Professions" then
			ATSW_HookProfessionsFrame();
		end
		return;
	elseif event == "TRADE_SKILL_SHOW" then
		ATSW_HookProfessionsFrame();
		if not ATSW_API.IsTradeSkillReady() or ATSW_GetTradeSkillLine() == "" then
			atsw_pending_tradeskill_open = true;
			return;
		end
		atsw_pending_tradeskill_open = false;
		ATSW_OpenTradeSkillWindow();
	elseif event == "TRADE_SKILL_CLOSE" then
		atsw_pending_tradeskill_open = false;
		ATSW_HideWindow();
	elseif event == "BANKFRAME_OPENED" then
		atsw_bankopened = true;
		ATSWBank_UpdateBankList();
		if atsw_displayreagentlist == true then
			ATSWAllReagentList_OpenBankFrame();
		end
		if ATSWAllReagentListFrame:IsVisible() then
			ATSWARLFGetFromBankButton:Enable();
		end
	elseif event == "BANKFRAME_CLOSED" then
		atsw_bankopened = false;
		if ATSWAllReagentListFrame:IsVisible() then
			ATSWARLFGetFromBankButton:Disable();
		end
		if atsw_displayreagentlist == true then
			ATSWAllReagentList_CloseBankFrame();
		end
	elseif event == "PLAYERBANKSLOTS_CHANGED" then
		ATSWBank_UpdateBankList();
	elseif event == "MERCHANT_SHOW" then
		ATSWMerchant_InsertAutoBuyButton();
		ATSWMerchant_UpdateMerchantList();
		ATSWMerchant_AutoBuy();
	elseif event == "MERCHANT_CLOSED" then
		ATSWMerchant_RemoveAutoBuyButton();
	elseif event == "MERCHANT_UPDATE" then
		ATSWMerchant_UpdateMerchantList();
	elseif event == "AUCTION_HOUSE_SHOW" then
		ATSWAuction_ShowShoppingList();
	elseif event == "AUCTION_HOUSE_CLOSED" then
		ATSWAuction_HideShoppingList();
	elseif event == "BAG_UPDATE" or event == "BAG_UPDATE_DELAYED" then
		if ATSW_IsAnyUIVisible() then
			if atsw_processing == true then
				if #atsw_queue == 0 then
					atsw_processingtimeout = -1;
				end
			end
			atsw_retries = 0;
			atsw_retrydelay = ATSW_MAX_DELAY;
		end
		ATSW_ResetPossibleItemCounts();
		ATSWInv_UpdateItemList();
		ATSWBank_UpdateBankList();
		if ATSW_GetTradeSkillSelectionIndex() > 0 and ATSWFrame:IsVisible() then
			ATSWFrame_SetSelection(ATSW_GetTradeSkillSelectionIndex());
		end
		if ATSW_IsEmbeddedVisible() then
			ATSW_UpdateEmbeddedUI();
		end
	end

	if event == "TRADE_SKILL_LIST_UPDATE" or event == "TRADE_SKILL_DATA_SOURCE_CHANGED" or event == "TRADE_SKILL_DETAILS_UPDATE" then
		if atsw_pending_tradeskill_open and ATSW_API.IsTradeSkillReady() and ATSW_GetTradeSkillLine() ~= "" then
			atsw_pending_tradeskill_open = false;
			ATSW_OpenTradeSkillWindow();
			return;
		end
		if not ATSW_IsAnyUIVisible() then
			return;
		end
		if event == "TRADE_SKILL_DATA_SOURCE_CHANGED" then
			ATSW_CheckForRescan();
		end
		if ATSW_IsEmbeddedVisible() then
			if atsw_scans < 2 or #atsw_tradeskilllist == 0 then
				atsw_scans = atsw_scans + 1;
				ATSW_RebuildRecipeItemMap();
				ATSW_CreateTradeSkillList();
				ATSW_ResetPossibleItemCounts();
			end
			ATSW_SyncSelectedRecipeFromNative();
			ATSW_UpdateEmbeddedUI();
			return;
		end
		if atsw_scans < 2 or #atsw_tradeskilllist == 0 then
			atsw_scans = atsw_scans + 1;
			ATSW_RebuildRecipeItemMap();
			ATSW_CreateTradeSkillList();
			ATSWCreateButton:Disable();
			ATSWQueueButton:Disable();
			ATSWCreateAllButton:Disable();
			ATSWQueueAllButton:Disable();
			ATSWHighlightFrame:Hide();

			local selID = ATSW_GetTradeSkillSelectionIndex();
			if selID and selID > 0 and atsw_tradeskillByRecipeID[selID] then
				ATSWFrame_SetSelection(selID);
			else
				local firstID = ATSW_GetFirstTradeSkill();
				if firstID and firstID > 0 then
					ATSWFrame_SetSelection(firstID);
					ATSW_FauxScrollFrame_SetOffset(ATSWListScrollFrame, 0);
				end
				if ATSWListScrollFrameScrollBar then
					ATSWListScrollFrameScrollBar:SetValue(0);
				end
			end
			if atsw_updating == false then
				ATSW_ResetPossibleItemCounts();
				ATSW_CreateSkillListing();
				ATSWFrame_Update();
			end
		end
		return;
	end

	if event == "PLAYER_LOGOUT" then
		ATSW_SaveQueue(false);
		return;
	end

	if not ATSW_IsAnyUIVisible() and not atsw_processing then
		return;
	end

	if event == "UNIT_PORTRAIT_UPDATE" then
		local unit = ...;
		if unit == "player" then
			SetPortraitTexture(ATSWFramePortrait, "player");
		end
	elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
		local unit = ...;
		if unit == "player" then ATSW_SpellcastStop(); end
	elseif event == "UNIT_SPELLCAST_START" then
		local unit = ...;
		if unit == "player" then ATSW_SpellcastStart(); end
	elseif event == "UNIT_SPELLCAST_INTERRUPTED" then
		local unit = ...;
		if unit == "player" then ATSW_SpellcastInterrupted(); end
	elseif event == "TRAINER_CLOSED" then
		ATSW_ResetPossibleItemCounts();
		ATSW_RebuildRecipeItemMap();
		ATSW_CreateTradeSkillList();
		ATSW_CreateSkillListing();
		ATSW_UpdateAllUIs();
	elseif event == "PLAYER_REGEN_ENABLED" then
		atsw_incombat = false;
	elseif event == "PLAYER_REGEN_DISABLED" then
		atsw_incombat = true;
	elseif event == "ADDON_ACTION_FAILED" then
		if atsw_working or atsw_processing then
			atsw_working = false;
			atsw_retry = false;
			atsw_processnext = false;
			atsw_processing = false;
			ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
			ATSW_UnregisterCastEvents();
		end
	elseif event == "UI_ERROR_MESSAGE" then
		if ATSW_IsAnyUIVisible() or atsw_processing then
			local _, msg = ...;
			if msg then
				if msg == ERR_INV_FULL or msg == INVENTORY_FULL then
					ATSW_SpellcastStop();
					ATSW_SpellcastInterrupted();
				elseif SPELL_FAILED_REAGENTS and string.find(msg, string.sub(SPELL_FAILED_REAGENTS, 1, math.max(1, string.len(SPELL_FAILED_REAGENTS) - 2)), 1, true) then
					ATSW_SpellcastStop();
					ATSW_SpellcastInterrupted();
				elseif SPELL_FAILED_REQUIRES_SPELL_FOCUS and string.find(msg, string.sub(SPELL_FAILED_REQUIRES_SPELL_FOCUS, 1, math.max(1, string.len(SPELL_FAILED_REQUIRES_SPELL_FOCUS) - 4)), 1, true) then
					ATSW_SpellcastStop();
					ATSW_SpellcastInterrupted();
				end
			end
		end
	end
end

function ATSW_AdjustFrame()
	ATSWHeaderSortButton:Show();
	ATSWInvSlotDropDown:Show();
	ATSWSubClassDropDown:Show();
	ATSWExpandButtonFrame:Show();
	ATSWCreateButton:Show();
	ATSWQueueButton:Show();
	ATSWCreateAllButton:Show();
	ATSWQueueAllButton:Show();
	ATSWDecrementButton:Show();
	ATSWInputBox:Show();
	ATSWIncrementButton:Show();
	ATSWQueueStartStopButton:Show();
	ATSWQueueDeleteButton:Show();
	ATSWReagentsButton:Show();
	ATSWHorizontalBarLeft:Show();
	ATSWHorizontalBarLeft2:Show();
	ATSWHorizontalBarLeftAddon:Show();
	ATSWHorizontalBarLeft2Addon:Show();

	ATSWEnchantButton:Hide();
	ATSWReagentLabel:SetPoint("TOPLEFT", ATSWFrame, "TOPLEFT", 380, -136);
	ATSWCraftDescription:Hide();
end

function ATSW_SortTradeSkills()
	local tradeskills = {};
	for i = 1, #atsw_tradeskilllist, 1 do
		local entry = atsw_tradeskilllist[i];
		local skillTypeNumber = 0;
		if entry.type == "easy" then skillTypeNumber = 1; end
		if entry.type == "medium" then skillTypeNumber = 2; end
		if entry.type == "optimal" then skillTypeNumber = 3; end
		table.insert(tradeskills, { name = entry.name, id = entry.recipeID, skilltype = skillTypeNumber });
	end

	atsw_tradeskillid = {};
	local playerName = UnitName("player");
	if atsw_orderby[playerName][atsw_selectedskill] == "name" then
		table.sort(tradeskills, ATSW_CompareName);
		for i = 1, #tradeskills, 1 do
			table.insert(atsw_tradeskillid, tradeskills[i].id);
		end
	elseif atsw_orderby[playerName][atsw_selectedskill] == "difficulty" then
		table.sort(tradeskills, ATSW_CompareDifficulty);
		for i = 1, #tradeskills, 1 do
			table.insert(atsw_tradeskillid, tradeskills[i].id);
		end
	end
	atsw_is_sorted = true;
end

function ATSW_CompareName(i, j)
	return string.lower(i.name) < string.lower(j.name);
end

function ATSW_CompareDifficulty(i, j)
	if i.skilltype == j.skilltype then
		return string.lower(i.name) < string.lower(j.name);
	end
	return i.skilltype > j.skilltype;
end

function ATSW_OrderBy(order)
	atsw_orderby[UnitName("player")][atsw_selectedskill] = order;
	atsw_is_sorted = false;
	ATSW_CreateSkillListing();
	ATSWFrame_Update();
end

function ATSWFrame_Update()
	if not ATSWFrame:IsVisible() then return; end
	local playerName = UnitName("player");
	if type(atsw_orderby) ~= "table" then atsw_orderby = {}; end
	if not atsw_orderby[playerName] then atsw_orderby[playerName] = {}; end
	if not atsw_orderby[playerName][atsw_selectedskill] then
		atsw_orderby[playerName][atsw_selectedskill] = "nothing";
	end

	local sortMode = atsw_orderby[playerName][atsw_selectedskill];
	ATSWHeaderSortButton:SetChecked(sortMode == "nothing");
	ATSWNameSortButton:SetChecked(sortMode == "name");
	ATSWDifficultySortButton:SetChecked(sortMode == "difficulty");
	ATSWCustomSortButton:SetChecked(sortMode == "custom");

	for i = 1, ATSW_TRADE_SKILLS_DISPLAYED, 1 do
		_G["ATSWSkill" .. i]:Hide();
	end

	if sortMode == "nothing" or sortMode == "custom" then
		ATSWExpandButtonFrame:Show();
		local numTradeSkills = #atsw_skilllisting;
		local skillOffset = ATSW_FauxScrollFrame_GetOffset(ATSWListScrollFrame);

		if numTradeSkills == 0 then
			ATSWFrameTitleText:SetText(ATSW_FormatWindowTitle(ATSW_GetTradeSkillLine()));
			ATSWSkillName:Hide();
			ATSWSkillIcon:Hide();
			ATSWRequirementLabel:Hide();
			ATSWCollapseAllButton:Disable();
			for i = 1, ATSW_MAX_TRADE_SKILL_REAGENTS, 1 do
				_G["ATSWReagent" .. i]:Hide();
			end
		else
			ATSWSkillName:Show();
			ATSWSkillIcon:Show();
			ATSWCollapseAllButton:Enable();
		end

		ATSW_FauxScrollFrame_Update(ATSWListScrollFrame, numTradeSkills, ATSW_TRADE_SKILLS_DISPLAYED, ATSW_TRADE_SKILL_HEIGHT, nil, nil, nil, ATSWHighlightFrame, 293, 316);
		ATSWHighlightFrame:Hide();

		local jumped = 1;
		for i = 1, ATSW_TRADE_SKILLS_DISPLAYED, 1 do
			local skillName, skillType, numAvailable, isExpanded, recipeID;
			local skillIndex;
			repeat
				skillIndex = skillOffset + jumped;
				if skillIndex > numTradeSkills then
					skillName = nil;
				else
					local row = atsw_skilllisting[skillIndex];
					skillName = row.name;
					skillType = row.type;
					isExpanded = row.expanded;
					recipeID = row.recipeID or row.id;
				end
				jumped = jumped + 1;
			until ((skillName and ATSW_Filter(skillName, recipeID) == true and ATSW_FilterInvSlot(skillName) and ATSW_FilterSubClass(skillName)) or skillIndex > numTradeSkills or skillType == "header");

			if skillName and skillType ~= "header" then
				numAvailable = ATSW_GetNumItemsPossible(recipeID or skillName);
			else
				numAvailable = 0;
			end

			local skillButton = _G["ATSWSkill" .. i];
			if skillIndex <= numTradeSkills then
				if ATSWListScrollFrame:IsVisible() then
					skillButton:SetWidth(293);
				else
					skillButton:SetWidth(323);
				end
				local color = ATSWTypeColor[skillType];
				if color then
					ATSW_SetButtonTextColor(skillButton, color.r, color.g, color.b);
				end

				if atsw_skilllisting[skillIndex] and recipeID then
					skillButton:SetID(recipeID);
					skillButton.recipeID = recipeID;
					skillButton.skillType = skillType;
					skillButton:Enable();
				else
					skillButton:SetDisabledTexture("");
					skillButton:Disable();
					skillButton:SetText("DELETED: " .. (skillName or ""));
					skillType = "notfound";
				end

				skillButton:Show();
				if skillType == "header" then
					skillButton:SetText(skillName);
					if isExpanded then
						skillButton:SetNormalTexture("Interface\\Buttons\\UI-MinusButton-Up");
					else
						skillButton:SetNormalTexture("Interface\\Buttons\\UI-PlusButton-Up");
					end
					_G["ATSWSkill" .. i .. "Highlight"]:SetTexture("Interface\\Buttons\\UI-PlusButton-Hilight");
					skillButton:UnlockHighlight();
				elseif skillType ~= "notfound" then
					if not skillName then return; end
					skillButton:SetNormalTexture("");
					_G["ATSWSkill" .. i .. "Highlight"]:SetTexture("");
					if atsw_multicount == true then
						if numAvailable == 0 then
							skillButton:SetText(" " .. skillName);
						else
							skillButton:SetText(" " .. skillName .. " [" .. numAvailable .. "]");
						end
					else
						local numAvailableString = ATSW_GetNumItemsPossibleWithInventory(recipeID or skillName) .. "/" .. numAvailable;
						if numAvailableString == "0/0" then
							skillButton:SetText(" " .. skillName);
						else
							skillButton:SetText(" " .. skillName .. " [" .. numAvailableString .. "]");
						end
					end

					if ATSW_GetTradeSkillSelectionIndex() == recipeID then
						ATSWHighlightFrame:SetPoint("TOPLEFT", skillButton, "TOPLEFT", 0, 0);
						ATSWHighlightFrame:Show();
						ATSWFrame.numAvailable = numAvailable;
						skillButton:LockHighlight();
					else
						skillButton:UnlockHighlight();
					end
				end
			else
				skillButton:Hide();
			end
		end
	else
		ATSWExpandButtonFrame:Hide();
		atsw_updating = true;
		if atsw_is_sorted == false then ATSW_SortTradeSkills(); end
		local numTradeSkills = #atsw_tradeskillid;
		local skillOffset = ATSW_FauxScrollFrame_GetOffset(ATSWListScrollFrame);

		if numTradeSkills == 0 then
			ATSWFrameTitleText:SetText(ATSW_FormatWindowTitle(ATSW_GetTradeSkillLine()));
			ATSWSkillName:Hide();
			ATSWSkillIcon:Hide();
			ATSWRequirementLabel:Hide();
			ATSWCollapseAllButton:Disable();
			for i = 1, ATSW_MAX_TRADE_SKILL_REAGENTS, 1 do
				_G["ATSWReagent" .. i]:Hide();
			end
		else
			ATSWSkillName:Show();
			ATSWSkillIcon:Show();
			ATSWCollapseAllButton:Enable();
		end

		ATSW_FauxScrollFrame_Update(ATSWListScrollFrame, numTradeSkills, ATSW_TRADE_SKILLS_DISPLAYED, ATSW_TRADE_SKILL_HEIGHT, nil, nil, nil, ATSWHighlightFrame, 293, 316);
		ATSWHighlightFrame:Hide();

		local jumped = 1;
		for i = 1, ATSW_TRADE_SKILLS_DISPLAYED, 1 do
			local skillName, skillType, numAvailable;
			local recipeID;
			repeat
				recipeID = atsw_tradeskillid[skillOffset + jumped];
				if recipeID == nil then
					skillName = nil;
				else
					skillName, skillType = ATSW_GetTradeSkillInfo(recipeID);
				end
				jumped = jumped + 1;
			until (((skillName and ATSW_Filter(skillName, recipeID) == true and ATSW_FilterInvSlot(skillName) and ATSW_FilterSubClass(skillName)) or recipeID == nil) and skillType ~= "header");

			if recipeID then
				skillName, skillType = ATSW_GetTradeSkillInfo(recipeID);
				if skillName then numAvailable = ATSW_GetNumItemsPossible(recipeID); else numAvailable = 0; end
				local skillButton = _G["ATSWSkill" .. i];
				if ATSWListScrollFrame:IsVisible() then
					skillButton:SetWidth(293);
				else
					skillButton:SetWidth(323);
				end
				local color = ATSWTypeColor[skillType];
				if color then
					ATSW_SetButtonTextColor(skillButton, color.r, color.g, color.b);
				end

				skillButton:SetID(recipeID);
				skillButton.recipeID = recipeID;
				skillButton.skillType = skillType;
				skillButton:Show();

				if not skillName then return; end
				skillButton:SetNormalTexture("");
				_G["ATSWSkill" .. i .. "Highlight"]:SetTexture("");
				if atsw_multicount == true then
					if numAvailable == 0 then
						skillButton:SetText(" " .. skillName);
					else
						skillButton:SetText(" " .. skillName .. " [" .. numAvailable .. "]");
					end
				else
					local numAvailableString = ATSW_GetNumItemsPossibleWithInventory(recipeID) .. "/" .. numAvailable;
					if numAvailableString == "0/0" then
						skillButton:SetText(" " .. skillName);
					else
						skillButton:SetText(" " .. skillName .. " [" .. numAvailableString .. "]");
					end
				end

				if ATSW_GetTradeSkillSelectionIndex() == recipeID then
					ATSWHighlightFrame:SetPoint("TOPLEFT", skillButton, "TOPLEFT", 0, 0);
					ATSWHighlightFrame:Show();
					ATSWFrame.numAvailable = numAvailable;
					skillButton:LockHighlight();
				else
					skillButton:UnlockHighlight();
				end
			end
		end
		atsw_updating = false;
	end
end

function ATSWSkillButton_OnClick(self, button)
	if button == "LeftButton" then
		ATSWFrame_SetSelection(self:GetID(), true);
		ATSWFrame_Update();
	end
end

function ATSWFrame_SetSelection(id, wasClicked)
	local skillName, skillType;
	local listpos = ATSW_GetSkillListingPos(id);
	if listpos ~= -1 and atsw_skilllisting[listpos] then
		skillName = atsw_skilllisting[listpos].name;
		skillType = atsw_skilllisting[listpos].type;
	elseif atsw_tradeskillByRecipeID[id] then
		skillName = atsw_tradeskillByRecipeID[id].name;
		skillType = atsw_tradeskillByRecipeID[id].type;
	else
		skillName = nil;
	end

	if IsShiftKeyDown() and skillName ~= nil and wasClicked ~= nil then
		local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow();
		if (editBox and editBox:IsVisible()) or WIM_EditBoxInFocus ~= nil then
			ATSW_AddTradeSkillReagentLinksToChatFrame(id);
		end
	end

	ATSWHighlightFrame:Show();
	if skillType == "header" then
		ATSWHighlightFrame:Hide();
		if atsw_skilllisting[listpos] and atsw_skilllisting[listpos].expanded then
			ATSW_SetHeaderExpanded(id, false);
		else
			ATSW_SetHeaderExpanded(id, true);
		end
		ATSWFrame_Update();
		return;
	end

	if not atsw_tradeskillByRecipeID[id] then
		return;
	end

	ATSWFrame.selectedSkillName = skillName;
	ATSWFrame.selectedSkill = id;
	ATSWFrame.selectedRecipeID = id;
	ATSW_SelectTradeSkill(id);

	local color = ATSWTypeColor[skillType];
	if color then
		ATSWHighlight:SetVertexColor(color.r, color.g, color.b);
	end

	local skillLineName, skillLineRank, skillLineMaxRank = ATSW_GetTradeSkillLine();
	ATSWFrameTitleText:SetText(ATSW_FormatWindowTitle(skillLineName));
	ATSWRankFrameSkillName:SetText(skillLineName);
	ATSWRankFrame:SetStatusBarColor(0.0, 0.0, 1.0, 0.5);
	ATSWRankFrameBackground:SetVertexColor(0.0, 0.0, 0.75, 0.5);
	ATSWRankFrame:SetMinMaxValues(0, math.max(1, skillLineMaxRank));
	ATSWRankFrame:SetValue(skillLineRank);
	ATSWRankFrameSkillRank:SetText(skillLineRank .. "/" .. skillLineMaxRank);

	ATSWSkillName:SetText(skillName or "");
	local cd = ATSW_GetTradeSkillCooldown(id);
	if cd then
		ATSWSkillCooldown:SetText((COOLDOWN_REMAINING or "Cooldown:") .. " " .. SecondsToTime(cd));
	else
		ATSWSkillCooldown:SetText("");
	end

	ATSWSkillIcon:SetNormalTexture(ATSW_GetTradeSkillIcon(id));
	local minMade, maxMade = ATSW_GetTradeSkillNumMade(id);
	if maxMade > 1 then
		if minMade == maxMade then
			ATSWSkillIconCount:SetText(minMade);
		else
			ATSWSkillIconCount:SetText(minMade .. "-" .. maxMade);
		end
		if ATSWSkillIconCount:GetWidth() > 39 then
			ATSWSkillIconCount:SetText("~" .. math.floor((minMade + maxMade) / 2));
		end
	else
		ATSWSkillIconCount:SetText("");
	end

	local reagents = ATSW_API.GetRecipeReagents(id);
	local numReagents = #reagents;
	for i = 1, math.min(numReagents, ATSW_MAX_TRADE_SKILL_REAGENTS), 1 do
		local r = reagents[i];
		local reagent = _G["ATSWReagent" .. i];
		local icon = _G["ATSWReagent" .. i .. "IconTexture"];
		local name = _G["ATSWReagent" .. i .. "Name"];
		local count = _G["ATSWReagent" .. i .. "Count"];
		if not r or not r.name or not r.texture then
			reagent:Hide();
		else
			reagent:Show();
			reagent.itemID = r.itemID;
			reagent.link = r.link;
			if icon then
				icon:SetTexture(r.texture);
			end
			name:SetText(r.name);
			if r.playerCount < r.count then
				if icon then icon:SetVertexColor(0.5, 0.5, 0.5); end
				name:SetTextColor(GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b);
			else
				if icon then icon:SetVertexColor(1.0, 1.0, 1.0); end
				name:SetTextColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b);
			end
			local displayCount = r.playerCount;
			if displayCount >= 100 then
				displayCount = "*";
			end
			count:SetText(displayCount .. " /" .. r.count);
		end
	end

	for i = numReagents + 1, ATSW_MAX_TRADE_SKILL_REAGENTS, 1 do
		_G["ATSWReagent" .. i]:Hide();
	end

	local spellFocus = ATSW_GetTradeSkillTools(id);
	if spellFocus then
		ATSWRequirementLabel:Show();
		ATSWRequirementText:SetText(spellFocus);
	else
		ATSWRequirementLabel:Hide();
		ATSWRequirementText:SetText("");
	end

	ATSWCreateButton:Enable();
	ATSWQueueButton:Enable();
	ATSWCreateAllButton:Enable();
	ATSWQueueAllButton:Enable();
end

-- SubClass (Category) and InvSlot filters using scanned 12.x recipe data (no protected API calls)
atsw_currentinvslotfilter = {};
atsw_invslotfilter = {};
atsw_invslotfiltered = {};
atsw_currentsubclassfilter = {};
atsw_subclassfilter = {};
atsw_subclassfiltered = {};

function ATSW_GetCurrentSubClasses()
	local seen = {};
	local list = {};
	for _, header in ipairs(atsw_tradeskillheaders) do
		if header.name and not seen[header.name] then
			seen[header.name] = true;
			table.insert(list, header.name);
		end
	end
	return list;
end

function ATSW_GetCurrentInvSlots()
	local seen = {};
	local list = {};
	for _, entry in ipairs(atsw_tradeskilllist) do
		if entry.equipLoc and entry.equipLoc ~= "" then
			local label = _G[entry.equipLoc] or entry.equipLoc;
			if not seen[label] then
				seen[label] = true;
				table.insert(list, label);
			end
		end
	end
	table.sort(list);
	return list;
end

function ATSWSubClassDropDown_OnLoad(self)
	ATSW_DropDown_Initialize(self, ATSWSubClassDropDown_Initialize);
	ATSW_DropDown_SetWidth(self, 120);
	ATSW_DropDown_SetSelectedID(self, 1);
end

function ATSWSubClassDropDown_OnShow(self)
	ATSW_DropDown_Initialize(self, ATSWSubClassDropDown_Initialize);
	if atsw_currentsubclassfilter[atsw_selectedskill] == nil or atsw_currentsubclassfilter[atsw_selectedskill] == 0 then
		ATSW_DropDown_SetSelectedID(self, 1);
		ATSW_DropDown_SetText(self, ALL_SUBCLASSES or "All Subclasses");
	end
end

function ATSWSubClassDropDown_Initialize(self)
	local subClasses = ATSW_GetCurrentSubClasses();
	local info = ATSW_DropDown_CreateInfo();
	info.text = ALL_SUBCLASSES or "All Subclasses";
	info.func = ATSWSubClassDropDownButton_OnClick;
	info.checked = (not atsw_currentsubclassfilter[atsw_selectedskill] or atsw_currentsubclassfilter[atsw_selectedskill] == 0);
	ATSW_DropDown_AddButton(info);

	for i, name in ipairs(subClasses) do
		info = ATSW_DropDown_CreateInfo();
		info.text = name;
		info.func = ATSWSubClassDropDownButton_OnClick;
		info.checked = (atsw_currentsubclassfilter[atsw_selectedskill] == i);
		ATSW_DropDown_AddButton(info);
	end
end

function ATSWInvSlotDropDown_OnLoad(self)
	ATSW_DropDown_Initialize(self, ATSWInvSlotDropDown_Initialize);
	ATSW_DropDown_SetWidth(self, 120);
	ATSW_DropDown_SetSelectedID(self, 1);
end

function ATSWInvSlotDropDown_OnShow(self)
	ATSW_DropDown_Initialize(self, ATSWInvSlotDropDown_Initialize);
	if atsw_currentinvslotfilter[atsw_selectedskill] == nil or atsw_currentinvslotfilter[atsw_selectedskill] == 0 then
		ATSW_DropDown_SetSelectedID(self, 1);
		ATSW_DropDown_SetText(self, ALL_INVENTORY_SLOTS or "All Slots");
	end
end

function ATSWInvSlotDropDown_Initialize(self)
	local invSlots = ATSW_GetCurrentInvSlots();
	local info = ATSW_DropDown_CreateInfo();
	info.text = ALL_INVENTORY_SLOTS or "All Slots";
	info.func = ATSWInvSlotDropDownButton_OnClick;
	info.checked = (not atsw_currentinvslotfilter[atsw_selectedskill] or atsw_currentinvslotfilter[atsw_selectedskill] == 0);
	ATSW_DropDown_AddButton(info);

	for i, name in ipairs(invSlots) do
		info = ATSW_DropDown_CreateInfo();
		info.text = name;
		info.func = ATSWInvSlotDropDownButton_OnClick;
		info.checked = (atsw_currentinvslotfilter[atsw_selectedskill] == i);
		ATSW_DropDown_AddButton(info);
	end
end

function ATSWSubClassDropDownButton_OnClick(self)
	local id = self:GetID();
	ATSW_DropDown_SetSelectedID(ATSWSubClassDropDown, id);
	if id == 1 then
		atsw_subclassfilter[atsw_selectedskill] = nil;
		atsw_subclassfiltered[atsw_selectedskill] = {};
		atsw_currentsubclassfilter[atsw_selectedskill] = 0;
	else
		local subClasses = ATSW_GetCurrentSubClasses();
		local targetHeader = subClasses[id - 1];
		atsw_currentsubclassfilter[atsw_selectedskill] = id - 1;
		atsw_subclassfiltered[atsw_selectedskill] = {};
		for _, header in ipairs(atsw_tradeskillheaders) do
			if header.name == targetHeader then
				atsw_subclassfiltered[atsw_selectedskill][header.name] = 1;
				for _, listIdx in ipairs(header.list) do
					local entry = atsw_tradeskilllist[listIdx];
					if entry then
						atsw_subclassfiltered[atsw_selectedskill][entry.name] = 1;
					end
				end
			end
		end
	end
	ATSW_CreateSkillListing();
	ATSWFrame_Update();
end

function ATSWInvSlotDropDownButton_OnClick(self)
	local id = self:GetID();
	ATSW_DropDown_SetSelectedID(ATSWInvSlotDropDown, id);
	if id == 1 then
		atsw_invslotfilter[atsw_selectedskill] = nil;
		atsw_invslotfiltered[atsw_selectedskill] = {};
		atsw_currentinvslotfilter[atsw_selectedskill] = 0;
	else
		local invSlots = ATSW_GetCurrentInvSlots();
		local targetSlot = invSlots[id - 1];
		atsw_currentinvslotfilter[atsw_selectedskill] = id - 1;
		atsw_invslotfiltered[atsw_selectedskill] = {};
		for _, entry in ipairs(atsw_tradeskilllist) do
			local label = entry.equipLoc and (_G[entry.equipLoc] or entry.equipLoc);
			if label == targetSlot then
				atsw_invslotfiltered[atsw_selectedskill][entry.name] = 1;
			end
		end
	end
	ATSW_CreateSkillListing();
	ATSWFrame_Update();
end

function ATSW_FilterInvSlot(skillName)
	if atsw_currentinvslotfilter[atsw_selectedskill] == 0 or atsw_currentinvslotfilter[atsw_selectedskill] == nil then
		return true;
	end
	return atsw_invslotfiltered[atsw_selectedskill] and atsw_invslotfiltered[atsw_selectedskill][skillName] ~= nil;
end

function ATSW_FilterSubClass(skillName)
	if atsw_currentsubclassfilter[atsw_selectedskill] == 0 or atsw_currentsubclassfilter[atsw_selectedskill] == nil then
		return true;
	end
	return atsw_subclassfiltered[atsw_selectedskill] and atsw_subclassfiltered[atsw_selectedskill][skillName] ~= nil;
end

function ATSWCollapseAllButton_OnClick(self)
	local playerName = UnitName("player");
	if self.collapsed then
		self.collapsed = nil;
		if atsw_orderby[playerName][atsw_selectedskill] == "custom" then
			if atsw_customheaders[playerName] and atsw_customheaders[playerName][atsw_selectedskill] then
				for i = 1, #atsw_customheaders[playerName][atsw_selectedskill], 1 do
					atsw_customheaders[playerName][atsw_selectedskill][i].expanded = true;
				end
			end
			atsw_uncategorizedexpanded = true;
		else
			for i = 1, #atsw_tradeskillheaders, 1 do
				atsw_tradeskillheaders[i].expanded = true;
			end
		end
	else
		self.collapsed = 1;
		if ATSWListScrollFrameScrollBar then
			ATSWListScrollFrameScrollBar:SetValue(0);
		end
		if atsw_orderby[playerName][atsw_selectedskill] == "custom" then
			if atsw_customheaders[playerName] and atsw_customheaders[playerName][atsw_selectedskill] then
				for i = 1, #atsw_customheaders[playerName][atsw_selectedskill], 1 do
					atsw_customheaders[playerName][atsw_selectedskill][i].expanded = false;
				end
			end
			atsw_uncategorizedexpanded = false;
		else
			for i = 1, #atsw_tradeskillheaders, 1 do
				atsw_tradeskillheaders[i].expanded = false;
			end
		end
	end
	ATSW_CreateSkillListing();
	ATSWFrame_Update();
end

-- Queue system (ID-based with legacy name support)

atsw_queue = {};

function ATSWFrame_UpdateQueue()
	local jobs = #atsw_queue;
	local offset = ATSW_FauxScrollFrame_GetOffset(ATSWQueueScrollFrame);

	for i = 1, 4, 1 do
		local jobindex = i + offset;
		local queueCount = _G["ATSWQueueItem" .. i .. "CountText"];
		local queueName = _G["ATSWQueueItem" .. i .. "NameText"];
		local queueItem = _G["ATSWQueueItem" .. i];
		local queueButton = _G["ATSWQueueItem" .. i .. "DeleteButton"];
		if atsw_queue[jobindex] then
			queueCount:SetText(atsw_queue[jobindex].count .. "x");
			queueName:SetText(atsw_queue[jobindex].name);
			queueItem.jobindex = jobindex;
			queueButton.jobindex = jobindex;
			queueItem:Show();
			queueButton:Show();
		else
			queueButton:Hide();
			queueItem:Hide();
		end
	end

	ATSW_FauxScrollFrame_Update(ATSWQueueScrollFrame, jobs, 4, 22);

	if ATSWNativePanel then
		local nativeOffset = ATSW_FauxScrollFrame_GetOffset(ATSWNativeQueueScrollFrame);
		for i = 1, 4, 1 do
			local jobindex = i + nativeOffset;
			local row = _G["ATSWNativeQueueItem" .. i];
			local rowCount = _G["ATSWNativeQueueItem" .. i .. "CountText"];
			local rowName = _G["ATSWNativeQueueItem" .. i .. "NameText"];
			local rowDel = _G["ATSWNativeQueueItem" .. i .. "DeleteButton"];
			if row and atsw_queue[jobindex] then
				local job = atsw_queue[jobindex];
				if rowCount then rowCount:SetText(job.count .. "x"); end
				if rowName then
					local possible = ATSW_GetNumItemsPossibleWithInventory(job.recipeID or job.name);
					local statusTag = possible >= job.count and " |cff59f273(Ready)|r" or " |cffffc840(Craft/Gather)|r";
					rowName:SetText((job.name or "") .. statusTag);
				end
				row.jobindex = jobindex;
				if rowDel then rowDel.jobindex = jobindex; end
				row:Show();
			elseif row then
				row:Hide();
			end
		end
		if ATSWNativeQueueScrollFrame then
			ATSW_FauxScrollFrame_Update(ATSWNativeQueueScrollFrame, jobs, 4, 21);
		end
		ATSW_UpdateEmbeddedUI();
	end
end

atsw_preventupdate = false;

function ATSW_DeleteQueue()
	atsw_queue = {};
	atsw_processing = false;
	ATSW_ResetPossibleItemCounts();
	ATSWInv_UpdateQueuedItemList();
	ATSWFrame_UpdateQueue();
	ATSWFrame_Update();
	ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
end

function ATSW_SaveQueue(delete)
	if ATSW_IsAnyUIVisible() and atsw_displayedgroup and atsw_displayedgroup ~= "" then
		ATSW_NoteNecessaryItemsForQueue();
		local playerName = UnitName("player");
		if atsw_savedqueue[playerName] == nil then
			atsw_savedqueue[playerName] = {};
		end
		atsw_savedqueue[playerName][atsw_displayedgroup] = atsw_queue;
		if atsw_savednecessaryitems[playerName] == nil then
			atsw_savednecessaryitems[playerName] = {};
		end
		atsw_savednecessaryitems[playerName][atsw_displayedgroup] = atsw_necessaryitems;
		if delete == true then
			ATSW_DeleteQueue();
		end
	end
end

function ATSW_RestoreQueue()
	if ATSW_IsAnyUIVisible() then
		local playerName = UnitName("player");
		if atsw_savedqueue[playerName] ~= nil and atsw_savedqueue[playerName][atsw_selectedskill] ~= nil then
			atsw_queue = atsw_savedqueue[playerName][atsw_displayedgroup];
			ATSW_ResetPossibleItemCounts();
			ATSWInv_UpdateQueuedItemList();
			ATSWFrame_UpdateQueue();
			ATSWFrame_Update();
			return;
		end
		ATSW_DeleteQueue();
	end
end

function ATSW_DeleteJob(jobindex)
	if atsw_queue[jobindex] then
		table.remove(atsw_queue, jobindex);
		local offset = ATSW_FauxScrollFrame_GetOffset(ATSWQueueScrollFrame);
		if offset > 0 and offset + 4 > #atsw_queue then
			ATSW_FauxScrollFrame_SetOffset(ATSWQueueScrollFrame, offset - 1);
		end
		if ATSWNativeQueueScrollFrame then
			local nOffset = ATSW_FauxScrollFrame_GetOffset(ATSWNativeQueueScrollFrame);
			if nOffset > 0 and nOffset + 4 > #atsw_queue then
				ATSW_FauxScrollFrame_SetOffset(ATSWNativeQueueScrollFrame, nOffset - 1);
			end
		end
		if atsw_preventupdate == false then
			ATSW_ResetPossibleItemCounts();
			ATSWInv_UpdateQueuedItemList();
			ATSWFrame_UpdateQueue();
			ATSWFrame_Update();
		end
	end
end

function ATSW_ResolveRecipeEntry(recipeOrName)
	if type(recipeOrName) == "number" then
		return atsw_tradeskillByRecipeID[recipeOrName];
	elseif type(recipeOrName) == "string" then
		local pos = ATSW_GetTradeSkillListPosByName(recipeOrName);
		if pos ~= -1 then
			return atsw_tradeskilllist[pos];
		end
	end
	return nil;
end

function ATSW_AddJobLL(recipeOrName, num)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	local recipeID = entry and entry.recipeID or (type(recipeOrName) == "number" and recipeOrName or ATSW_GetTradeSkillID(recipeOrName));
	local skillname = entry and entry.name or tostring(recipeOrName);
	local itemlink = entry and entry.link or ATSW_GetLinkForSkill(recipeID);
	local outputItemID = entry and entry.outputItemID;

	for i = 1, #atsw_queue, 1 do
		if (recipeID and recipeID > 0 and atsw_queue[i].recipeID == recipeID) or atsw_queue[i].name == skillname then
			atsw_queue[i].count = atsw_queue[i].count + num;
			if atsw_preventupdate == false then
				ATSW_ResetPossibleItemCounts();
				ATSWInv_UpdateQueuedItemList();
				ATSWFrame_UpdateQueue();
				ATSWFrame_Update();
			end
			return;
		end
	end

	table.insert(atsw_queue, {
		recipeID = recipeID,
		name = skillname,
		count = num,
		link = itemlink,
		outputItemID = outputItemID,
	});
	if atsw_preventupdate == false then
		ATSW_ResetPossibleItemCounts();
		ATSWInv_UpdateQueuedItemList();
		ATSWFrame_UpdateQueue();
		ATSWFrame_Update();
	end
end

function ATSW_GetLinkForSkill(recipeOrName)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	if entry then
		return entry.link;
	end
	return nil;
end

function ATSW_AddJobFirst(recipeOrName, num)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	local recipeID = entry and entry.recipeID or (type(recipeOrName) == "number" and recipeOrName or ATSW_GetTradeSkillID(recipeOrName));
	local skillname = entry and entry.name or tostring(recipeOrName);

	for i = 1, #atsw_queue, 1 do
		if (recipeID and recipeID > 0 and atsw_queue[i].recipeID == recipeID) or atsw_queue[i].name == skillname then
			atsw_queue[i].count = atsw_queue[i].count + num;
			if atsw_preventupdate == false then
				ATSW_ResetPossibleItemCounts();
				ATSWInv_UpdateQueuedItemList();
				ATSWFrame_UpdateQueue();
				ATSWFrame_Update();
			end
			return;
		end
	end
	table.insert(atsw_queue, 1, {
		recipeID = recipeID,
		name = skillname,
		count = num,
		link = entry and entry.link,
		outputItemID = entry and entry.outputItemID,
	});
	if atsw_preventupdate == false then
		ATSW_ResetPossibleItemCounts();
		ATSWInv_UpdateQueuedItemList();
		ATSWFrame_UpdateQueue();
		ATSWFrame_Update();
	end
end

function ATSW_DeleteJobPartial(recipeOrName, num)
	for i = 1, #atsw_queue, 1 do
		if (type(recipeOrName) == "number" and atsw_queue[i].recipeID == recipeOrName) or atsw_queue[i].name == recipeOrName then
			atsw_queue[i].count = atsw_queue[i].count - num;
			if atsw_queue[i].count <= 0 then
				ATSW_DeleteJob(i);
			end
			if atsw_preventupdate == false then
				ATSW_ResetPossibleItemCounts();
				ATSWInv_UpdateQueuedItemList();
				ATSWFrame_UpdateQueue();
				ATSWFrame_Update();
			end
			return;
		end
	end
end

function ATSW_StartStopProcessing()
	if atsw_processing == true then
		atsw_processing = false;
		atsw_working = false;
		atsw_retry = false;
		atsw_processnext = false;
		ATSW_UnregisterCastEvents();
		ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
	else
		if #atsw_queue == 0 then return; end
		if InCombatLockdown and InCombatLockdown() then
			ATSW_DisplayMessage("ATSW: Cannot process crafting queue while in combat.");
			return;
		end
		atsw_processing = true;
		ATSW_StartProcessing();
		if atsw_processing then
			ATSW_SafeSetQueueButtons(true, ATSW_STOPQUEUE);
		end
	end
end

function ATSW_SetColumnWidth(width, frame)
	if not frame then return; end
	frame:SetWidth(width);
	_G[frame:GetName() .. "Middle"]:SetWidth(width - 9);
	frame:Disable();
end

atsw_processingname = "";
atsw_processingrecipeID = nil;
atsw_processing = false;
atsw_processnext = false;
atsw_lastremoved = "";
atsw_lastremovedrecipeID = nil;

function ATSW_StartProcessing()
	atsw_retries = 0;
	atsw_retry = false;
	ATSW_SafeRegisterUnitEvent(ATSWFrame, "UNIT_SPELLCAST_STOP", "player");
	ATSW_SafeRegisterUnitEvent(ATSWFrame, "UNIT_SPELLCAST_START", "player");
	ATSW_SafeRegisterUnitEvent(ATSWFrame, "UNIT_SPELLCAST_CHANNEL_STOP", "player");
	ATSW_SafeRegisterUnitEvent(ATSWFrame, "UNIT_SPELLCAST_INTERRUPTED", "player");
	ATSW_ProcessNextQueueItem(true);
end

function ATSW_ProcessNextQueueItem(directClick)
	if #atsw_queue > 0 and atsw_retries < ATSW_MAX_RETRIES then
		if directClick ~= nil and directClick == true then
			ATSW_ProcessIt();
		else
			ATSW_SafeSetQueueButtons(true, ATSW_CONTINUEQUEUE);
		end
	else
		atsw_processingtimeout = 5;
	end
end

function ATSW_ProcessIt()
	local job = atsw_queue[1];
	if not job then return; end
	if InCombatLockdown and InCombatLockdown() then
		ATSW_DisplayMessage("ATSW: Cannot craft items while in combat.");
		atsw_processing = false;
		ATSW_UnregisterCastEvents();
		ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
		return;
	end
	local recipeID = job.recipeID or ATSW_GetTradeSkillID(job.name);
	if not recipeID or type(recipeID) ~= "number" or recipeID <= 0 then
		atsw_processing = false;
		ATSW_UnregisterCastEvents();
		ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
		return;
	end
	atsw_processingname = job.name;
	atsw_processingrecipeID = recipeID;
	atsw_working = true;
	atsw_retries = atsw_retries + 1;
	atsw_retry = true;
	atsw_processnext = false;
	atsw_retrydelay = 0;
	local started = ATSW_API.CraftRecipe(recipeID, job.count);
	if not started then
		atsw_working = false;
		atsw_retry = false;
		atsw_processing = false;
		ATSW_UnregisterCastEvents();
		ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
	end
end

function ATSW_SpellcastStop()
	atsw_working = false;
	if atsw_queue[1] then
		atsw_lastremoved = atsw_processingname;
		atsw_lastremovedrecipeID = atsw_processingrecipeID;
		ATSW_DeleteJobPartial(atsw_processingrecipeID or atsw_processingname, 1);
		ATSWFrame_UpdateQueue();
	end
	if atsw_processing == true then
		if atsw_queue[1] ~= nil and atsw_queue[1].recipeID ~= atsw_processingrecipeID and atsw_queue[1].name ~= atsw_processingname then
			atsw_processnext = true;
		elseif #atsw_queue == 0 then
			atsw_processing = false;
			ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
			ATSW_UnregisterCastEvents();
		end
	else
		ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
		ATSW_UnregisterCastEvents();
	end
end

function ATSW_SpellcastInterrupted()
	if atsw_processing == true then
		atsw_working = false;
		if atsw_lastremovedrecipeID or (atsw_lastremoved and atsw_lastremoved ~= "") then
			ATSW_AddJobFirst(atsw_lastremovedrecipeID or atsw_lastremoved, 1);
		end
		ATSWFrame_UpdateQueue();
		atsw_processing = false;
		atsw_interrupted = true;
		ATSW_SafeSetQueueButtons(true, ATSW_STARTQUEUE);
		ATSW_UnregisterCastEvents();
	end
end

function ATSW_SpellcastStart()
	atsw_retry = false;
	atsw_retrydelay = 0;
	atsw_processingtimeout = 0;
end

function ATSWDBF_OnOK()
	if #atsw_queue > 0 then
		ATSW_ProcessIt();
	end
end

function ATSWDBF_OnAbort()
	ATSW_StartStopProcessing();
end

function ATSW_GetTradeSkillID(skillName)
	for i = 1, #atsw_tradeskilllist, 1 do
		if atsw_tradeskilllist[i].name == skillName then
			return atsw_tradeskilllist[i].recipeID;
		end
	end
	return 0;
end

function ATSW_GetTradeSkillListPos(recipeID)
	for i = 1, #atsw_tradeskilllist, 1 do
		if atsw_tradeskilllist[i].recipeID == recipeID then
			return i;
		end
	end
	return -1;
end

function ATSW_GetTradeSkillListPosByName(name)
	for i = 1, #atsw_tradeskilllist, 1 do
		if atsw_tradeskilllist[i].name == name then
			return i;
		end
	end
	return -1;
end

-- Modern iterator-based recipe list builder using C_TradeSkillUI
function ATSW_CreateTradeSkillList()
	local oldHeaders = atsw_tradeskillheaders;
	local oldExpandedByID = {};
	local oldExpandedByName = {};
	for _, h in ipairs(oldHeaders) do
		if h.categoryID then oldExpandedByID[h.categoryID] = h.expanded; end
		if h.name then oldExpandedByName[h.name] = h.expanded; end
	end

	atsw_tradeskilllist = {};
	atsw_tradeskillByRecipeID = {};
	atsw_tradeskillheaders = {};

	local headerMap = {};
	local allRecipeIDs = ATSW_API.GetAllRecipeIDs();
	if #allRecipeIDs == 0 then
		allRecipeIDs = ATSW_API.GetFilteredRecipeIDs();
	end

	for _, recipeID in ipairs(allRecipeIDs) do
		local info = ATSW_API.GetRecipeInfo(recipeID);
		if info and info.learned and info.name then
			local categoryID = info.categoryID or 0;
			local catInfo = categoryID > 0 and ATSW_API.GetCategoryInfo(categoryID) or nil;
			local headerName = (catInfo and catInfo.name) or (ATSWCS_UNCATEGORIZED or "General");

			local headerIndex = headerMap[categoryID];
			if not headerIndex then
				local expanded = true;
				if oldExpandedByID[categoryID] ~= nil then
					expanded = oldExpandedByID[categoryID];
				elseif oldExpandedByName[headerName] ~= nil then
					expanded = oldExpandedByName[headerName];
				end
				table.insert(atsw_tradeskillheaders, {
					name = headerName,
					id = -1000 - (#atsw_tradeskillheaders + 1),
					categoryID = categoryID,
					list = {},
					expanded = expanded,
				});
				headerIndex = #atsw_tradeskillheaders;
				headerMap[categoryID] = headerIndex;
			end

			local reagents = ATSW_API.GetRecipeReagents(recipeID);
			local outputItemID, skillLink, minMade = ATSW_API.GetRecipeOutputInfo(recipeID);
			local recipeLink = ATSW_API.GetRecipeLink(recipeID);
			local skillType = ATSW_API.GetDifficultyString(info.relativeDifficulty);

			local equipLoc = nil;
			local itemMinLevel = 0;
			local itemRarity = 0;
			if outputItemID then
				local _, _, quality, _, minLevel, _, _, _, eqLoc = ATSW_API.GetItemInfo(outputItemID);
				equipLoc = eqLoc;
				itemMinLevel = minLevel or 0;
				itemRarity = quality or 0;
			end

			local entry = {
				recipeID = recipeID,
				id = recipeID,
				name = info.name,
				reagents = reagents,
				link = skillLink,
				outputItemID = outputItemID,
				type = skillType,
				num = minMade or 1,
				recipelink = recipeLink,
				categoryID = categoryID,
				equipLoc = equipLoc,
				minLevel = itemMinLevel,
				rarity = itemRarity,
			};

			table.insert(atsw_tradeskilllist, entry);
			atsw_tradeskillByRecipeID[recipeID] = entry;
			table.insert(atsw_tradeskillheaders[headerIndex].list, #atsw_tradeskilllist);
		end
	end

	ATSW_CreateSkillListing();
end

function ATSW_GetSkillListingPos(id)
	for i = 1, #atsw_skilllisting, 1 do
		if (atsw_skilllisting[i].recipeID or atsw_skilllisting[i].id) == id then
			return i;
		end
	end
	return -1;
end

function ATSW_CreateSkillListing()
	atsw_skilllisting = {};
	local playerName = UnitName("player");
	local sortMode = atsw_orderby[playerName] and atsw_orderby[playerName][atsw_selectedskill] or "nothing";

	if sortMode ~= "custom" then
		for i = 1, #atsw_tradeskillheaders, 1 do
			local h = atsw_tradeskillheaders[i];
			table.insert(atsw_skilllisting, {
				type = "header",
				name = h.name,
				expanded = h.expanded,
				id = h.id,
			});
			if h.expanded == true then
				for j = 1, #h.list, 1 do
					local entry = atsw_tradeskilllist[h.list[j]];
					if entry then
						table.insert(atsw_skilllisting, {
							type = entry.type,
							name = entry.name,
							id = entry.recipeID,
							recipeID = entry.recipeID,
							num = entry.num,
							link = entry.link,
							recipelink = entry.recipelink,
						});
					end
				end
			end
		end
	else
		local atsw_allskills = {};
		for i = 1, #atsw_tradeskillheaders, 1 do
			for j = 1, #atsw_tradeskillheaders[i].list, 1 do
				local entry = atsw_tradeskilllist[atsw_tradeskillheaders[i].list[j]];
				if entry then
					table.insert(atsw_allskills, entry);
				end
			end
		end

		if atsw_customheaders[playerName] and atsw_customheaders[playerName][atsw_selectedskill] then
			local headers = atsw_customheaders[playerName][atsw_selectedskill];
			for i = 1, #headers, 1 do
				table.insert(atsw_skilllisting, {
					type = "header",
					name = headers[i].name,
					expanded = headers[i].expanded,
					id = -2000 - i,
					customIndex = i,
				});
				if atsw_customsorting[playerName] and atsw_customsorting[playerName][atsw_selectedskill] and atsw_customsorting[playerName][atsw_selectedskill][headers[i].name] then
					local catSkills = atsw_customsorting[playerName][atsw_selectedskill][headers[i].name];
					for j = 1, #catSkills, 1 do
						local saved = catSkills[j];
						local skillID, skillType, numMade, skillLink, recipeLink = ATSW_GetSkillDataFromSkillList(saved.recipeID or saved.name);
						if headers[i].expanded == true then
							table.insert(atsw_skilllisting, {
								type = skillType,
								name = saved.name,
								id = skillID,
								recipeID = skillID,
								num = numMade,
								link = skillLink,
								recipelink = recipeLink,
							});
						end
						for k = #atsw_allskills, 1, -1 do
							if (saved.recipeID and atsw_allskills[k].recipeID == saved.recipeID) or atsw_allskills[k].name == saved.name then
								table.remove(atsw_allskills, k);
							end
						end
					end
				end
			end
		end

		if #atsw_allskills > 0 then
			table.insert(atsw_skilllisting, {
				type = "header",
				name = ATSWCS_UNCATEGORIZED,
				expanded = atsw_uncategorizedexpanded,
				id = -2000,
			});
			if atsw_uncategorizedexpanded == true then
				for i = 1, #atsw_allskills, 1 do
					local entry = atsw_allskills[i];
					table.insert(atsw_skilllisting, {
						type = entry.type,
						name = entry.name,
						id = entry.recipeID,
						recipeID = entry.recipeID,
						num = entry.num,
						link = entry.link,
						recipelink = entry.recipelink,
					});
				end
			end
		end
	end
end

function ATSW_GetSkillDataFromSkillList(recipeOrName)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	if entry then
		return entry.recipeID, entry.type, entry.num, entry.link, entry.recipelink;
	end
	return nil;
end

function ATSW_SetHeaderExpanded(id, value)
	local playerName = UnitName("player");
	if atsw_orderby[playerName][atsw_selectedskill] ~= "custom" then
		for i = 1, #atsw_tradeskillheaders, 1 do
			if atsw_tradeskillheaders[i].id == id then
				atsw_tradeskillheaders[i].expanded = value;
			end
		end
	else
		if id == -2000 then
			atsw_uncategorizedexpanded = value;
		else
			local idx = -id - 2000;
			if atsw_customheaders[playerName] and atsw_customheaders[playerName][atsw_selectedskill] and atsw_customheaders[playerName][atsw_selectedskill][idx] then
				atsw_customheaders[playerName][atsw_selectedskill][idx].expanded = value;
			end
		end
	end
	ATSW_CreateSkillListing();
end

function ATSW_AddTradeSkillReagentLinksToChatFrame(recipeOrName)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	if not entry then return; end

	local channel, chatnumber;
	local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow();
	if WIM_EditBoxInFocus ~= nil then
		channel = "WHISPER";
		chatnumber = WIM_EditBoxInFocus:GetParent().theUser;
	elseif editBox then
		channel = editBox:GetAttribute("chatType");
		if channel == "WHISPER" then
			chatnumber = editBox:GetAttribute("tellTarget");
		elseif channel == "CHANNEL" then
			chatnumber = editBox:GetAttribute("channelTarget");
		end
	end

	if atsw_newrecipelinks == true and entry.recipelink then
		ChatEdit_InsertLink(entry.recipelink);
	elseif channel then
		local headerLink = entry.link or entry.name;
		SendChatMessage(ATSW_REAGENTLIST1 .. headerLink .. ATSW_REAGENTLIST2, channel, nil, chatnumber);
		for j = 1, #entry.reagents, 1 do
			local r = entry.reagents[j];
			local chatline = r.count .. "x " .. (r.link or r.name);
			SendChatMessage(chatline, channel, nil, chatnumber);
		end
	end
end

function ATSWFrameIncrement_OnClick()
	if ATSWInputBox:GetNumber() < 100 then
		ATSWInputBox:SetNumber(ATSWInputBox:GetNumber() + 1);
	end
end

function ATSWFrameDecrement_OnClick()
	if ATSWInputBox:GetNumber() > 0 then
		ATSWInputBox:SetNumber(ATSWInputBox:GetNumber() - 1);
	end
end

-- Crafting Tree & Possibility Calculation (ID-based)

function ATSW_GetNumItemsPossible(recipeOrName)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	local key = entry and entry.recipeID or recipeOrName;
	if atsw_tradeskillcounter[key] then
		return atsw_tradeskillcounter[key];
	end
	return ATSW_GetNumItemsPossibleNoCache(key, true);
end

function ATSW_GetNumItemsPossibleNoCache(recipeOrName, writeCache)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	if not entry then return 0; end
	local recipeID = entry.recipeID;

	local maxCheck = 99;
	for i = 1, maxCheck, 1 do
		atsw_temporaryitemlist = {};
		if ATSW_CheckIfPossible(recipeID, i) == false then
			atsw_temporaryitemlist = {};
			if writeCache == true then atsw_tradeskillcounter[recipeID] = (i - 1); end
			return (i - 1);
		end
	end
	atsw_temporaryitemlist = {};
	if writeCache == true then atsw_tradeskillcounter[recipeID] = maxCheck; end
	return maxCheck;
end

function ATSW_GetNumItemsPossibleWithInventory(recipeOrName)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	local key = entry and entry.recipeID or recipeOrName;
	if key and atsw_tradeskillinvcounter[key] then
		return atsw_tradeskillinvcounter[key];
	end
	local atsw_considerbank_backup = atsw_considerbank;
	local atsw_consideralts_backup = atsw_consideralts;
	local atsw_considermerchants_backup = atsw_considermerchants;
	atsw_considerbank = false;
	atsw_consideralts = false;
	atsw_considermerchants = false;
	local count = ATSW_GetNumItemsPossibleNoCache(recipeOrName, false);
	atsw_considerbank = atsw_considerbank_backup;
	atsw_consideralts = atsw_consideralts_backup;
	atsw_considermerchants = atsw_considermerchants_backup;
	if key then
		atsw_tradeskillinvcounter[key] = count;
	end
	return count;
end

function ATSW_ToggleReagentFrame()
	if ATSWReagentFrame:IsVisible() then
		ATSWReagentFrame:Hide();
	else
		ATSW_ShowNecessaryReagents();
	end
end

function ATSW_ResetPossibleItemCounts()
	atsw_tradeskillcounter = {};
	atsw_tradeskillinvcounter = {};
end

function ATSW_AddJob(recipeOrName, count)
	atsw_temporaryitemlist = {};
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	if not entry then return; end
	local numMade = entry.num or 1;
	ATSW_AddJobRecursive(entry.recipeID, count * numMade, true);
end

function ATSW_AddJobRecursive(recipeID, count, firstcall, depth, previousRecipeID)
	if depth == nil then
		depth = 10;
	else
		if depth <= 0 then return; end
	end

	local entry = atsw_tradeskillByRecipeID[recipeID];
	if not entry then return; end

	if ATSW_CheckBlacklist(entry.outputItemID, entry.name) == false or firstcall == true then
		local usagecount = math.ceil(count / (entry.num or 1));
		for j = 1, #entry.reagents, 1 do
			local reagent = entry.reagents[j];
			local itemcount = ATSW_GetItemCountMinusQueued(reagent.itemID or reagent.name, reagent.name);
			if itemcount < 0 then itemcount = 0; end
			local necessary = reagent.count * usagecount;
			if itemcount < necessary then
				local subRecipeID = reagent.itemID and ATSW_FindRecipeIDByItemID(reagent.itemID);
				if not subRecipeID then
					local fallbackPos = ATSW_GetTradeSkillListPosByName(reagent.name);
					if fallbackPos ~= -1 then
						subRecipeID = atsw_tradeskilllist[fallbackPos].recipeID;
					end
				end
				if subRecipeID and subRecipeID ~= previousRecipeID and subRecipeID ~= recipeID then
					local missing = necessary - itemcount;
					ATSW_AddJobRecursive(subRecipeID, missing, false, depth - 1, recipeID);
				end
			end
		end
		ATSW_AddJobLL(recipeID, usagecount);
	end
end

function ATSW_CheckIfPossible(recipeID, count, depth, previousRecipeID)
	if depth == nil then
		depth = 10;
	else
		if depth <= 0 then return false; end
	end

	local entry = atsw_tradeskillByRecipeID[recipeID];
	if not entry then return false; end

	for j = 1, #entry.reagents, 1 do
		local reagent = entry.reagents[j];
		local subRecipeID = reagent.itemID and ATSW_FindRecipeIDByItemID(reagent.itemID);
		if not subRecipeID then
			local fallbackPos = ATSW_GetTradeSkillListPosByName(reagent.name);
			if fallbackPos ~= -1 then
				subRecipeID = atsw_tradeskilllist[fallbackPos].recipeID;
			end
		end

		local usagecount = count;
		local key = reagent.itemID or reagent.name;
		local itemcount = ATSW_GetItemCountMinusQueuedAndTemporary(key, reagent.name);
		local necessary = reagent.count * usagecount;

		if itemcount >= necessary then
			ATSW_TemporaryUseItem(key, necessary);
		else
			if subRecipeID and subRecipeID ~= previousRecipeID and subRecipeID ~= recipeID then
				local missing = necessary - itemcount;
				local subEntry = atsw_tradeskillByRecipeID[subRecipeID];
				local craftsNeeded = math.ceil(missing / ((subEntry and subEntry.num) or 1));
				local response = ATSW_CheckIfPossible(subRecipeID, craftsNeeded, depth - 1, recipeID);
				if response == false then return false; end
				if itemcount > 0 then
					ATSW_TemporaryUseItem(key, itemcount);
				end
			else
				return false;
			end
		end
	end
	return true;
end

function ATSW_CheckIfCreatedOnlyWithVendorStuff(recipeID, depth, previousRecipeID)
	if depth == nil then
		depth = 10;
	else
		if depth <= 0 then return false; end
	end

	local entry = atsw_tradeskillByRecipeID[recipeID];
	if not entry then return false; end

	for j = 1, #entry.reagents, 1 do
		local reagent = entry.reagents[j];
		local subRecipeID = reagent.itemID and ATSW_FindRecipeIDByItemID(reagent.itemID);
		if subRecipeID and subRecipeID ~= previousRecipeID and subRecipeID ~= recipeID then
			local response = ATSW_CheckIfCreatedOnlyWithVendorStuff(subRecipeID, depth - 1, recipeID);
			if response == false then return false; end
		else
			if not ATSWMerchant_CheckIfAvailable(reagent.name, reagent.itemID) then
				return false;
			end
		end
	end
	return true;
end

atsw_missingitems = {};

function ATSW_NoteMissingItems(recipeID, count, depth, previousRecipeID)
	if depth == nil then
		depth = 10;
	else
		if depth <= 0 then return; end
	end

	local entry = atsw_tradeskillByRecipeID[recipeID];
	if entry and ATSW_CheckBlacklist(entry.outputItemID, entry.name) == false then
		for j = 1, #entry.reagents, 1 do
			local reagent = entry.reagents[j];
			local key = reagent.itemID or reagent.name;
			local itemcount = ATSW_GetItemCountMinusQueuedAndTemporary(key, reagent.name);
			local necessary = reagent.count * count;
			if itemcount >= necessary then
				ATSW_TemporaryUseItem(key, necessary);
			else
				local missing = necessary - itemcount;
				local subRecipeID = reagent.itemID and ATSW_FindRecipeIDByItemID(reagent.itemID);
				if subRecipeID and subRecipeID ~= previousRecipeID and subRecipeID ~= recipeID then
					ATSW_NoteMissingItems(subRecipeID, missing, depth - 1, recipeID);
				else
					ATSW_RecordMissingItem(reagent.name, reagent.itemID, missing);
				end
			end
		end
		return;
	end
end

function ATSW_RecordMissingItem(itemName, itemID, count)
	for i = 1, #atsw_missingitems, 1 do
		if atsw_missingitems[i] and ((itemID and atsw_missingitems[i].itemID == itemID) or atsw_missingitems[i].name == itemName) then
			atsw_missingitems[i].cnt = atsw_missingitems[i].cnt + count;
			return;
		end
	end
	table.insert(atsw_missingitems, { name = itemName, itemID = itemID, cnt = count });
end

function ATSW_OutputMissingItems(skillName, count)
	ATSW_DisplayMessage(ATSW_ITEMSMISSING1 .. count .. "x '" .. skillName .. "'" .. ATSW_ITEMSMISSING2);
	for i = 1, #atsw_missingitems, 1 do
		ATSW_DisplayMessage(atsw_missingitems[i].cnt .. "x '" .. atsw_missingitems[i].name .. "'");
	end
end

atsw_necessaryitems = {};

function ATSW_NoteNecessaryItems(recipeOrName, count)
	local entry = ATSW_ResolveRecipeEntry(recipeOrName);
	if not entry then return; end

	for j = 1, #entry.reagents, 1 do
		local reagent = entry.reagents[j];
		local necessary = reagent.count * count;
		local found = false;
		for x = 1, #atsw_necessaryitems, 1 do
			local existing = atsw_necessaryitems[x];
			if existing and ((reagent.itemID and existing.itemID == reagent.itemID) or existing.name == reagent.name) then
				existing.cnt = existing.cnt + necessary;
				found = true;
				break;
			end
		end
		if found == false then
			table.insert(atsw_necessaryitems, {
				itemID = reagent.itemID,
				name = reagent.name,
				cnt = necessary,
				link = reagent.link,
			});
		end
	end
end

function ATSW_NoteNecessaryItemsForQueue()
	atsw_necessaryitems = {};
	for i = 1, #atsw_queue, 1 do
		local job = atsw_queue[i];
		ATSW_NoteNecessaryItems(job.recipeID or job.name, job.count);
	end
	ATSW_FilterNecessaryItems();
end

function ATSW_FilterNecessaryItems()
	for i = 1, #atsw_necessaryitems, 1 do
		local item = atsw_necessaryitems[i];
		for k = 1, #atsw_queue, 1 do
			local job = atsw_queue[k];
			local entry = ATSW_ResolveRecipeEntry(job.recipeID or job.name);
			local producedItemID = job.outputItemID or (entry and entry.outputItemID);
			local numMade = (entry and entry.num) or 1;
			if (item.itemID and producedItemID and item.itemID == producedItemID) or item.name == job.name then
				item.cnt = item.cnt - (job.count * numMade);
			end
		end
	end
	for i = #atsw_necessaryitems, 1, -1 do
		if atsw_necessaryitems[i].cnt <= 0 then
			table.remove(atsw_necessaryitems, i);
		end
	end
end

function ATSW_NoteNecessaryItemsForTradeskill(recipeOrName, skillCount)
	local atsw_queue_backup = atsw_queue;
	atsw_preventupdate = true;
	atsw_queue = {};
	ATSW_AddJob(recipeOrName, skillCount);
	ATSW_NoteNecessaryItemsForQueue();
	atsw_queue = atsw_queue_backup;
	atsw_preventupdate = false;
end

function ATSW_ShowNecessaryReagents()
	ATSW_NoteNecessaryItemsForQueue();
	for i = 1, 20, 1 do
		local count = _G["ATSWRFReagent" .. i .. "Count"];
		local item = _G["ATSWRFReagent" .. i .. "Item"];
		local inv = _G["ATSWRFReagent" .. i .. "Inventory"];
		local bank = _G["ATSWRFReagent" .. i .. "Bank"];
		local merchant = _G["ATSWRFReagent" .. i .. "Merchant"];
		local alt = _G["ATSWRFReagent" .. i .. "Alt"];
		local missing = _G["ATSWRFReagent" .. i .. "Missing"];
		local nec = atsw_necessaryitems[i];
		if nec then
			local items_inventory = ATSWInv_GetItemCount(nec.name, nec.itemID);
			local items_bank = ATSWBank_GetItemCount(nec.name, nec.itemID);
			local items_alt = ATSWAlt_GetItemCount(nec.name, nil, nec.itemID);
			local items_missing = items_inventory + items_bank + items_alt - nec.cnt;
			local items_merchant = ATSWMerchant_CheckIfAvailable(nec.name, nec.itemID);

			count:SetText(nec.cnt .. "x");
			count:Disable();
			count:Show();
			item:SetText("[" .. nec.name .. "]");
			item.link = nec.link;
			item.itemID = nec.itemID;
			item:Show();

			inv:SetText(items_inventory);
			inv:Disable();
			inv:Show();
			ATSW_SetButtonTextColor(inv, items_inventory >= nec.cnt and 0 or 1, items_inventory >= nec.cnt and 1 or 0, 0);

			bank:SetText(items_bank);
			bank:Disable();
			bank:Show();
			ATSW_SetButtonTextColor(bank, items_bank >= nec.cnt and 0 or 1, items_bank >= nec.cnt and 1 or 0, 0);

			merchant:SetText("X");
			merchant:Disable();
			if items_merchant == true then
				merchant:Show();
			else
				merchant:Hide();
			end

			alt:SetText(items_alt);
			if items_alt > 0 then
				alt:Enable();
				alt.itemname = nec.name;
			else
				alt:Disable();
			end
			alt:Show();
			ATSW_SetButtonTextColor(alt, items_alt >= nec.cnt and 0 or 1, items_alt >= nec.cnt and 1 or 0, 0);

			if items_missing >= 0 then
				missing:SetText("+" .. items_missing);
				ATSW_SetButtonTextColor(missing, 0, 1, 0);
			else
				missing:SetText(items_missing);
				ATSW_SetButtonTextColor(missing, 1, 0, 0);
			end
			missing:Disable();
			missing:Show();
		else
			count:Hide();
			item:Hide();
			inv:Hide();
			bank:Hide();
			merchant:Hide();
			alt:Hide();
			missing:Hide();
		end
	end
	ATSWReagentFrame:Show();
end

function ATSWItemButton_OnEnter(self)
	if self and (self.link or self.itemID) then
		GameTooltip:SetOwner(self, "ANCHOR_NONE");
		GameTooltip:SetPoint("BOTTOMLEFT", self, "TOPLEFT");
		if self.link then
			GameTooltip:SetHyperlink(self.link);
		elseif self.itemID then
			GameTooltip:SetItemByID(self.itemID);
		end
		GameTooltip:Show();
	end
end

function ATSWItemButton_OnLeave()
	GameTooltip:Hide();
end

function ATSW_TemporaryUseItem(key, count)
	if atsw_temporaryitemlist[key] then
		atsw_temporaryitemlist[key] = atsw_temporaryitemlist[key] + count;
	else
		atsw_temporaryitemlist[key] = count;
	end
end

function ATSW_CheckBlacklist(itemID, itemname)
	if itemID and atsw_blacklist_ids and atsw_blacklist_ids[itemID] then
		return true;
	end
	if itemname and atsw_blacklist then
		for i = 1, #atsw_blacklist, 1 do
			if atsw_blacklist[i] == itemname then
				return true;
			end
		end
	end
	return false;
end

atsw_filter = "";

function ATSW_UpdateFilter(filtertext)
	atsw_filter = filtertext or "";
	ATSWFrame_Update();
end

function ATSW_Filter(skillname, recipeID)
	if skillname == nil then return false; end
	if atsw_filter == "" then return true; end

	local parameters = {};
	for w in string.gmatch(atsw_filter, ":[^:]*") do
		local _, _, param_name, param_value = string.find(w, ":(%a+)%s([^:]*)");
		if param_name ~= nil then _, _, param_name = string.find(param_name, "^%s*(.-)%s*$"); end
		if param_value ~= nil then _, _, param_value = string.find(param_value, "^%s*(.-)%s*$"); end
		if param_name ~= nil then
			table.insert(parameters, { name = param_name, value = param_value or "" });
		end
	end
	local _, _, searchstring = string.find(atsw_filter, "^([^:]*):?");
	if searchstring ~= nil then
		_, _, searchstring = string.find(searchstring, "^%s*(.-)%s*$");
		if searchstring ~= "" then
			table.insert(parameters, 1, { name = "name", value = searchstring });
		end
	end

	local entry = recipeID and atsw_tradeskillByRecipeID[recipeID] or ATSW_ResolveRecipeEntry(skillname);

	for i = 1, #parameters, 1 do
		local p = parameters[i];
		if p.name == "name" then
			if string.find(string.lower(skillname), string.lower(p.value), 1, true) == nil then
				return false;
			end
		elseif p.name == "reagent" then
			if entry then
				local found = false;
				for j = 1, #entry.reagents, 1 do
					if string.find(string.lower(entry.reagents[j].name), string.lower(p.value), 1, true) ~= nil then
						found = true;
						break;
					end
				end
				if found == false then return false; end
			else
				return false;
			end
		elseif p.name == "minlevel" then
			local level = entry and entry.minLevel or 0;
			local val = tonumber(p.value, 10);
			if val == nil or level == 0 or level < val then
				return false;
			end
		elseif p.name == "maxlevel" then
			local level = entry and entry.minLevel or 0;
			local val = tonumber(p.value, 10);
			if val == nil or level == 0 or level > val then
				return false;
			end
		elseif p.name == "minrarity" then
			local rarity = entry and entry.rarity or 0;
			local reference = ATSWRarityNames[p.value];
			if reference == nil or rarity == 0 or rarity < reference then
				return false;
			end
		elseif p.name == "maxrarity" then
			local rarity = entry and entry.rarity or 0;
			local reference = ATSWRarityNames[p.value];
			if reference == nil or rarity == 0 or rarity > reference then
				return false;
			end
		elseif p.name == "minpossible" then
			local possible = ATSW_GetNumItemsPossibleWithInventory(recipeID or skillname);
			local val = tonumber(p.value, 10);
			if val == nil or possible < val then
				return false;
			end
		elseif p.name == "maxpossible" then
			local possible = ATSW_GetNumItemsPossibleWithInventory(recipeID or skillname);
			local val = tonumber(p.value, 10);
			if val == nil or possible > val then
				return false;
			end
		elseif p.name == "minpossibletotal" then
			local possible = ATSW_GetNumItemsPossible(recipeID or skillname);
			local val = tonumber(p.value, 10);
			if val == nil or possible < val then
				return false;
			end
		elseif p.name == "maxpossibletotal" then
			local possible = ATSW_GetNumItemsPossible(recipeID or skillname);
			local val = tonumber(p.value, 10);
			if val == nil or possible > val then
				return false;
			end
		end
	end
	return true;
end

function ATSW_ToggleOptionsFrame()
	if ATSWOptionsFrame:IsVisible() then
		ATSWOptionsFrame:Hide();
	else
		ATSWOFUnifiedCounterButton:SetChecked(atsw_multicount == true);
		ATSWOFSeparateCounterButton:SetChecked(atsw_multicount ~= true);
		ATSWOFIncludeBankButton:SetChecked(atsw_considerbank == true);
		if ATSWOFIncludeAltsButton then
			ATSWOFIncludeAltsButton:SetChecked(atsw_consideralts == true);
		end
		ATSWOFIncludeMerchantsButton:SetChecked(atsw_considermerchants == true);
		ATSWOFAutoBuyButton:SetChecked(atsw_autobuy == true);
		ATSWOFTooltipButton:SetChecked(atsw_recipetooltip == true);
		ATSWOFShoppingListButton:SetChecked(atsw_displayshoppinglist == true);
		ATSWOFReagentListButton:SetChecked(atsw_displayreagentlist == true);
		ATSWOFNewRecipeLinkButton:SetChecked(atsw_newrecipelinks == true);
		ATSWOptionsFrame:Show();
	end
end

function ATSW_ToggleCSFrame()
	if ATSWCSFrame:IsVisible() then
		ATSWCSFrame:Hide();
	else
		ATSWCSFrame:Show();
	end
end

-- tooltip functions

atsw_recipetooltip = true;

function ATSW_DisplayTradeskillTooltip(self)
	if atsw_recipetooltip == false then return; end
	ATSWTradeskillTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", -300, 0);
	if ATSWTradeskillTooltip.SetBackdropColor then
		ATSWTradeskillTooltip:SetBackdropColor(0, 0, 0, 1);
	end

	local recipeID = self:GetID();
	local skillName, skillType;
	local listpos = ATSW_GetSkillListingPos(recipeID);
	if listpos ~= -1 and atsw_skilllisting[listpos] then
		skillName = atsw_skilllisting[listpos].name;
		skillType = atsw_skilllisting[listpos].type;
	elseif atsw_tradeskillByRecipeID[recipeID] then
		skillName = atsw_tradeskillByRecipeID[recipeID].name;
		skillType = atsw_tradeskillByRecipeID[recipeID].type;
	end

	if skillName and skillType ~= "header" then
		ATSWTradeskillTooltip:ClearLines();
		ATSWTradeskillTooltip:AddLine(skillName);
		local color = ATSWTypeColor[skillType];
		if color and ATSWTradeskillTooltipTextLeft1 then
			ATSWTradeskillTooltipTextLeft1:SetVertexColor(color.r, color.g, color.b);
		end
		ATSWTradeskillTooltip:AddLine(ATSW_GetNumItemsPossibleWithInventory(recipeID) .. ATSW_TOOLTIP_PRODUCABLE);
		if ATSWTradeskillTooltipTextLeft2 then
			ATSWTradeskillTooltipTextLeft2:SetVertexColor(1, 1, 1);
		end
		ATSWTradeskillTooltip:AddLine(" ");
		ATSWTradeskillTooltip:AddLine(ATSW_TOOLTIP_NECESSARY);

		ATSW_NoteNecessaryItemsForTradeskill(recipeID, 1);
		for i = 1, 20, 1 do
			local nec = atsw_necessaryitems[i];
			if nec then
				local items_inventory = ATSWInv_GetItemCount(nec.name, nec.itemID);
				local items_bank = ATSWBank_GetItemCount(nec.name, nec.itemID);
				local items_alt = ATSWAlt_GetItemCount(nec.name, nil, nec.itemID);
				local items_merchant = "";
				if ATSWMerchant_CheckIfAvailable(nec.name, nec.itemID) == true then
					items_merchant = ATSW_TOOLTIP_BUYABLE;
				end
				ATSWTradeskillTooltip:AddLine(nec.cnt .. "x " .. nec.name .. " (" .. items_inventory .. " / " .. items_bank .. " / " .. items_alt .. ")" .. items_merchant);
				local r, g, b = ATSW_GetLinkColorRGB(nec.link);
				local line = _G["ATSWTradeskillTooltipTextLeft" .. (4 + i)];
				if line and (r > 0 or g > 0 or b > 0) then
					line:SetVertexColor(r / 255, g / 255, b / 255);
				end
			end
		end
		ATSWTradeskillTooltip:AddLine(ATSW_TOOLTIP_LEGEND);
		ATSWTradeskillTooltip:Show();
	end
end

function ATSW_GetLinkColor(link)
	if link then
		local _, _, color = string.find(link, "^.*|cff(.-)|.*$");
		return color;
	end
	return nil;
end

function ATSW_GetLinkColorRGB(link)
	if link then
		local hex = ATSW_GetLinkColor(link);
		if hex then
			local color = ATSW_HexToDec(hex);
			local r = math.floor(color / 65536);
			local g = math.floor((color - r * 65536) / 256);
			local b = math.floor(color - r * 65536 - g * 256);
			return r, g, b;
		end
	end
	return 255, 255, 255;
end

-- item count functions

atsw_considerbank = false;
atsw_consideralts = false;
atsw_considermerchants = false;
atsw_multicount = true;

function ATSW_GetItemCountMinusQueuedAndTemporary(key, fallbackName)
	local temp = atsw_temporaryitemlist[key] or 0;
	return ATSW_GetItemCountMinusQueued(key, fallbackName) - temp;
end

function ATSW_GetItemCountMinusQueued(key, fallbackName)
	local itemID = type(key) == "number" and key or nil;
	local itemname = fallbackName or (type(key) == "string" and key) or (itemID and ATSW_API.GetItemNameByID(itemID));

	local getitemcount = 0;
	if itemID and C_Item and C_Item.GetItemCount then
		getitemcount = ATSW_API.GetItemCount(itemID, atsw_considerbank == true, false, atsw_considerbank == true, atsw_considerbank == true);
	else
		getitemcount = ATSWInv_GetItemCount(itemname, itemID);
		if atsw_considerbank == true then
			getitemcount = getitemcount + ATSWBank_GetItemCount(itemname, itemID);
		end
	end

	if atsw_considermerchants == true then
		if ATSWMerchant_CheckIfAvailable(itemname, itemID) then
			getitemcount = getitemcount + 99999;
		end
	end
	if atsw_consideralts == true then
		getitemcount = getitemcount + ATSWAlt_GetItemCount(itemname, nil, itemID);
	end

	local queued = (itemID and atsw_queueditemlist[itemID]) or (itemname and atsw_queueditemlist[itemname]) or 0;
	return getitemcount - queued;
end

-- inventory functions (C_Container & C_Item)

function ATSWInv_GetItemName(bag, slot)
	local link = ATSW_API.GetContainerItemLink(bag, slot);
	if link then
		local _, _, name = string.find(link, "^.*%[(.*)%].*$");
		return name;
	end
	return nil;
end

atsw_itemlist = {};
atsw_queueditemlist = {};
atsw_temporaryitemlist = {};

function ATSWInv_UpdateItemList()
	if atsw_incombat == true then return; end
	local realm = GetRealmName();
	local player = UnitName("player");
	if not atsw_itemlist[realm] then atsw_itemlist[realm] = {}; end
	if not atsw_itemlist_ids[realm] then atsw_itemlist_ids[realm] = {}; end
	atsw_itemlist[realm][player] = {};
	atsw_itemlist_ids[realm][player] = {};

	local maxBag = NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5;
	for container = 0, maxBag, 1 do
		local numSlots = ATSW_API.GetContainerNumSlots(container);
		for slot = 1, numSlots, 1 do
			local _, itemcount, _, link, itemID = ATSW_API.GetContainerItemInfo(container, slot);
			if link then
				local _, _, itemname = string.find(link, "^.*%[(.*)%].*$");
				if itemname then
					atsw_itemlist[realm][player][itemname] = (atsw_itemlist[realm][player][itemname] or 0) + (itemcount or 1);
				end
				if itemID then
					atsw_itemlist_ids[realm][player][itemID] = (atsw_itemlist_ids[realm][player][itemID] or 0) + (itemcount or 1);
				end
			end
		end
	end
	if ATSWFrame:IsVisible() then ATSWFrame_Update(); end
	if ATSW_IsEmbeddedVisible() then ATSW_UpdateEmbeddedUI(); end
end

function ATSWInv_GetItemCount(itemname, itemID)
	if itemID and C_Item and C_Item.GetItemCount then
		return ATSW_API.GetItemCount(itemID, false, false, false, false);
	end
	local realm = GetRealmName();
	local player = UnitName("player");
	if itemID and atsw_itemlist_ids[realm] and atsw_itemlist_ids[realm][player] and atsw_itemlist_ids[realm][player][itemID] then
		return atsw_itemlist_ids[realm][player][itemID];
	end
	if itemname and atsw_itemlist[realm] and atsw_itemlist[realm][player] and atsw_itemlist[realm][player][itemname] then
		return atsw_itemlist[realm][player][itemname];
	end
	return 0;
end

function ATSWInv_UpdateQueuedItemList()
	atsw_queueditemlist = {};
	for i = 1, #atsw_queue, 1 do
		local job = atsw_queue[i];
		local entry = ATSW_ResolveRecipeEntry(job.recipeID or job.name);
		if entry then
			for k = 1, #entry.reagents, 1 do
				local r = entry.reagents[k];
				if r then
					local amount = r.count * job.count;
					if r.itemID then
						atsw_queueditemlist[r.itemID] = (atsw_queueditemlist[r.itemID] or 0) + amount;
					end
					if r.name then
						atsw_queueditemlist[r.name] = (atsw_queueditemlist[r.name] or 0) + amount;
					end
				end
			end
		end
	end
end

function ATSWInv_FindBagForItem(name, count)
	local itemName, _, _, _, _, _, _, itemStackCount = ATSW_API.GetItemInfo(name);
	if itemName == nil then return nil; end
	local possiblecontainer = nil;
	local maxBag = NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5;
	for container = 0, maxBag, 1 do
		for slot = 1, ATSW_API.GetContainerNumSlots(container), 1 do
			local _, itemcount, locked, link = ATSW_API.GetContainerItemInfo(container, slot);
			if link then
				local _, _, bagitemname = string.find(link, "^.*%[(.*)%].*$");
				if bagitemname == name then
					local freeslots = (itemStackCount or 1) - (itemcount or 1);
					if freeslots >= count and not locked then
						return container;
					end
				end
			else
				if possiblecontainer == nil then
					possiblecontainer = container;
				end
			end
		end
	end
	return possiblecontainer;
end

-- bank functions

atsw_bankitemlist = {};

function ATSWBank_UpdateBankList()
	if atsw_bankopened == true then
		local realm = GetRealmName();
		local player = UnitName("player");
		if not atsw_bankitemlist[realm] then atsw_bankitemlist[realm] = {}; end
		if not atsw_bankitemlist_ids[realm] then atsw_bankitemlist_ids[realm] = {}; end
		atsw_bankitemlist[realm][player] = {};
		atsw_bankitemlist_ids[realm][player] = {};

		local bankContainers = {};
		if Enum and Enum.BagIndex then
			if Enum.BagIndex.Bank then table.insert(bankContainers, Enum.BagIndex.Bank); end
			if Enum.BagIndex.Reagentbank then table.insert(bankContainers, Enum.BagIndex.Reagentbank); end
		elseif BANK_CONTAINER then
			table.insert(bankContainers, BANK_CONTAINER);
		end

		local firstBankBag = (NUM_TOTAL_EQUIPPED_BAG_SLOTS or 4) + 1;
		local lastBankBag = firstBankBag + (NUM_BANKBAGSLOTS or 7) - 1;
		for bag = firstBankBag, lastBankBag do
			table.insert(bankContainers, bag);
		end

		for _, container in ipairs(bankContainers) do
			local numSlots = ATSW_API.GetContainerNumSlots(container);
			for slot = 1, numSlots, 1 do
				local _, count, _, link, itemID = ATSW_API.GetContainerItemInfo(container, slot);
				if link then
					local _, _, name = string.find(link, "^.*%[(.*)%].*$");
					if name then
						ATSWBank_AddToBankList(name, count or 1, itemID);
					end
				end
			end
		end
	end
end

function ATSWBank_AddToBankList(name, count, itemID)
	local realm = GetRealmName();
	local player = UnitName("player");
	if not atsw_bankitemlist[realm] then atsw_bankitemlist[realm] = {}; end
	if not atsw_bankitemlist[realm][player] then atsw_bankitemlist[realm][player] = {}; end
	atsw_bankitemlist[realm][player][name] = (atsw_bankitemlist[realm][player][name] or 0) + count;
	if itemID then
		if not atsw_bankitemlist_ids[realm] then atsw_bankitemlist_ids[realm] = {}; end
		if not atsw_bankitemlist_ids[realm][player] then atsw_bankitemlist_ids[realm][player] = {}; end
		atsw_bankitemlist_ids[realm][player][itemID] = (atsw_bankitemlist_ids[realm][player][itemID] or 0) + count;
	end
end

function ATSWBank_GetItemCount(name, itemID)
	if itemID and C_Item and C_Item.GetItemCount then
		local total = ATSW_API.GetItemCount(itemID, true, false, true, true);
		local inv = ATSW_API.GetItemCount(itemID, false, false, false, false);
		return math.max(0, total - inv);
	end
	local realm = GetRealmName();
	local player = UnitName("player");
	if atsw_bankitemlist[realm] and atsw_bankitemlist[realm][player] and atsw_bankitemlist[realm][player][name] then
		return atsw_bankitemlist[realm][player][name];
	end
	return 0;
end

function ATSWBank_FetchItemsFromBank(reqname, reqcount)
	if atsw_bankopened == true then
		local bankContainers = {};
		if Enum and Enum.BagIndex and Enum.BagIndex.Bank then
			table.insert(bankContainers, Enum.BagIndex.Bank);
		elseif BANK_CONTAINER then
			table.insert(bankContainers, BANK_CONTAINER);
		end
		local firstBankBag = (NUM_TOTAL_EQUIPPED_BAG_SLOTS or 4) + 1;
		local lastBankBag = firstBankBag + (NUM_BANKBAGSLOTS or 7) - 1;
		for bag = firstBankBag, lastBankBag do
			table.insert(bankContainers, bag);
		end

		for _, container in ipairs(bankContainers) do
			for slot = 1, ATSW_API.GetContainerNumSlots(container), 1 do
				local _, count, _, link = ATSW_API.GetContainerItemInfo(container, slot);
				if link then
					local _, _, name = string.find(link, "^.*%[(.*)%].*$");
					if name and name == reqname then
						local fetchcount = math.min(reqcount, count or 1);
						if fetchcount > 0 then
							ATSWBankFetchItem(name, container, slot, fetchcount, count or 1);
							reqcount = reqcount - fetchcount;
							if reqcount <= 0 then return; end
						end
					end
				end
			end
		end
	end
end

function ATSWBankFetchItem(name, bag, slot, reqcount, totalcount)
	ClearCursor();
	if totalcount == 1 or reqcount == totalcount then
		ATSW_API.PickupContainerItem(bag, slot);
	else
		ATSW_API.SplitContainerItem(bag, slot, reqcount);
	end
	local container = ATSWInv_FindBagForItem(name, reqcount);
	if container == nil or container == 0 then
		PutItemInBackpack();
	elseif C_Container and C_Container.ContainerIDToInventoryID then
		PutItemInBag(C_Container.ContainerIDToInventoryID(container));
	end
end

-- alternative character functions

function ATSWAlt_GetItemCount(name, player, itemID)
	return ATSWAlt_GetItemCountInInventory(name, player, itemID) + ATSWAlt_GetItemCountInBank(name, player, itemID);
end

function ATSWAlt_GetItemCountInInventory(name, player, itemID)
	local itemcount = 0;
	local realm = GetRealmName();
	local current = UnitName("player");
	if atsw_itemlist[realm] then
		for altName, inv in pairs(atsw_itemlist[realm]) do
			if altName ~= current and (player == nil or player == altName) then
				if itemID and atsw_itemlist_ids[realm] and atsw_itemlist_ids[realm][altName] and atsw_itemlist_ids[realm][altName][itemID] then
					itemcount = itemcount + atsw_itemlist_ids[realm][altName][itemID];
				elseif inv and inv[name] then
					itemcount = itemcount + inv[name];
				end
			end
		end
	end
	return itemcount;
end

function ATSWAlt_GetItemCountInBank(name, player, itemID)
	local itemcount = 0;
	local realm = GetRealmName();
	local current = UnitName("player");
	if atsw_bankitemlist[realm] then
		for altName, bank in pairs(atsw_bankitemlist[realm]) do
			if altName ~= current and (player == nil or player == altName) then
				if itemID and atsw_bankitemlist_ids[realm] and atsw_bankitemlist_ids[realm][altName] and atsw_bankitemlist_ids[realm][altName][itemID] then
					itemcount = itemcount + atsw_bankitemlist_ids[realm][altName][itemID];
				elseif bank and bank[name] then
					itemcount = itemcount + bank[name];
				end
			end
		end
	end
	return itemcount;
end

function ATSWAlt_GetItemLocation(name)
	ATSW_DisplayMessage(ATSW_ALTLIST1 .. name .. ATSW_ALTLIST2);
	local realm = GetRealmName();
	local current = UnitName("player");
	if atsw_itemlist[realm] then
		for altName, inv in pairs(atsw_itemlist[realm]) do
			if altName ~= current and inv[name] then
				ATSW_DisplayMessage(inv[name] .. "x " .. ATSW_ALTLIST3 .. altName);
			end
		end
	end
	if atsw_bankitemlist[realm] then
		for altName, bank in pairs(atsw_bankitemlist[realm]) do
			if altName ~= current and bank[name] then
				ATSW_DisplayMessage(bank[name] .. "x " .. ATSW_ALTLIST4 .. altName);
			end
		end
	end
end

-- auction house functions (updated for AuctionHouseFrame in 12.x)

atsw_displayshoppinglist = true;

function ATSWAuction_ShowShoppingList()
	local ahFrame = AuctionHouseFrame or AuctionFrame;
	if ahFrame and ahFrame:IsVisible() and ATSWAuction_UpdateReagentList() > 0 and atsw_displayshoppinglist then
		ATSWShoppingListFrame:Show();
		ATSWShoppingListFrame:ClearAllPoints();
		ATSWShoppingListFrame:SetPoint("TOPLEFT", ahFrame, "TOPRIGHT", 8, 0);
		ATSW_NoteNecessaryItemsForQueue();
		ATSWAuction_UpdateReagentList();
	end
end

function ATSWAuction_HideShoppingList()
	ATSWShoppingListFrame:Hide();
end

function ATSWAuction_UpdateReagentList()
	local necessary = {};
	if atsw_savednecessaryitems then
		for _, skillarrays in pairs(atsw_savednecessaryitems) do
			if skillarrays then
				for _, necessaryitems in pairs(skillarrays) do
					for _, v in pairs(necessaryitems) do
						table.insert(necessary, { name = v.name, count = v.cnt, link = v.link, itemID = v.itemID });
					end
				end
			end
		end
	end
	local reagents = #necessary;
	local offset = ATSW_FauxScrollFrame_GetOffset(ATSWSLScrollFrame);
	for i = 1, 5, 1 do
		local count = _G["ATSWSLFReagent" .. i .. "Count"];
		local item = _G["ATSWSLFReagent" .. i .. "Item"];
		local inv = _G["ATSWSLFReagent" .. i .. "Inventory"];
		local bank = _G["ATSWSLFReagent" .. i .. "Bank"];
		local merchant = _G["ATSWSLFReagent" .. i .. "Merchant"];
		local alt = _G["ATSWSLFReagent" .. i .. "Alt"];
		local missing = _G["ATSWSLFReagent" .. i .. "Missing"];
		local nec = necessary[offset + i];
		if nec then
			local items_inventory = ATSWInv_GetItemCount(nec.name, nec.itemID);
			local items_bank = ATSWBank_GetItemCount(nec.name, nec.itemID);
			local items_alt = ATSWAlt_GetItemCount(nec.name, nil, nec.itemID);
			local items_missing = items_inventory + items_bank + items_alt - nec.count;
			local items_merchant = ATSWMerchant_CheckIfAvailable(nec.name, nec.itemID);

			count:SetText(nec.count .. "x");
			count:Disable();
			count:Show();
			item:SetText("[" .. nec.name .. "]");
			item.link = nec.link;
			item.itemID = nec.itemID;
			item.itemname = nec.name;
			item:Show();

			inv:SetText(items_inventory);
			inv:Disable();
			inv:Show();
			ATSW_SetButtonTextColor(inv, items_inventory >= nec.count and 0 or 1, items_inventory >= nec.count and 1 or 0, 0);

			bank:SetText(items_bank);
			bank:Disable();
			bank:Show();
			ATSW_SetButtonTextColor(bank, items_bank >= nec.count and 0 or 1, items_bank >= nec.count and 1 or 0, 0);

			merchant:SetText("X");
			merchant:Disable();
			if items_merchant == true then merchant:Show(); else merchant:Hide(); end

			alt:SetText(items_alt);
			if items_alt > 0 then
				alt:Enable();
				alt.itemname = nec.name;
			else
				alt:Disable();
			end
			alt:Show();
			ATSW_SetButtonTextColor(alt, items_alt >= nec.count and 0 or 1, items_alt >= nec.count and 1 or 0, 0);

			if items_missing >= 0 then
				missing:SetText("+" .. items_missing);
				ATSW_SetButtonTextColor(missing, 0, 1, 0);
			else
				missing:SetText(items_missing);
				ATSW_SetButtonTextColor(missing, 1, 0, 0);
			end
			missing:Disable();
			missing:Show();
		else
			count:Hide();
			item:Hide();
			inv:Hide();
			bank:Hide();
			merchant:Hide();
			alt:Hide();
			missing:Hide();
		end
	end
	ATSW_FauxScrollFrame_Update(ATSWSLScrollFrame, reagents, 5, 5);
	return reagents;
end

function ATSWAuction_SearchForItem(itemname)
	if not itemname then return; end
	if AuctionHouseFrame and AuctionHouseFrame.SearchBar and AuctionHouseFrame:IsVisible() then
		AuctionHouseFrame.SearchBar.SearchBox:SetText(itemname);
		AuctionHouseFrame.SearchBar:StartSearch();
	end
end

-- merchant functions

atsw_autobuy = false;
atsw_merchantlist = {};

function ATSWMerchant_GetItemInfo(slot)
	if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
		local info = C_MerchantFrame.GetItemInfo(slot);
		if info then
			return info.name, info.texture, info.price, info.stackCount, info.numAvailable, info.isUsable;
		end
	elseif GetMerchantItemInfo then
		return GetMerchantItemInfo(slot);
	end
	return nil;
end

function ATSWMerchant_InsertAutoBuyButton()
	if #atsw_queue == 0 then return; end
	if ATSWMerchant_Buy(true) == false then return; end
	ATSWAutoBuyButtonFrame:Show();
	ATSWAutoBuyButtonFrame:ClearAllPoints();
	ATSWAutoBuyButtonFrame:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 60, -28);
	ATSWAutoBuyButtonFrame:SetFrameStrata("HIGH");
end

function ATSWMerchant_RemoveAutoBuyButton()
	ATSWAutoBuyButtonFrame:Hide();
end

function ATSWMerchant_ExecuteAutoBuy()
	ATSWMerchant_RemoveAutoBuyButton();
	ATSWMerchant_Buy();
end

function ATSWMerchant_UpdateMerchantList()
	if MerchantFrame and MerchantFrame:IsVisible() then
		local numitems = GetMerchantNumItems();
		if numitems == 148 then numitems = 0; end
		for i = 1, numitems, 1 do
			local link = GetMerchantItemLink(i);
			local itemID = ATSW_GetItemID(link);
			local itemname = ATSWMerchant_GetItemName(i);
			if itemname then
				local _, _, _, _, numAvailable = ATSWMerchant_GetItemInfo(i);
				if numAvailable == -1 then
					atsw_merchantlist[itemname] = true;
					if itemID then
						atsw_merchantlist_ids[itemID] = true;
					end
				end
			end
		end
	end
end

function ATSWMerchant_GetItemName(slot)
	local link = GetMerchantItemLink(slot);
	if link then
		local _, _, name = string.find(link, "^.*%[(.*)%].*$");
		return name;
	end
	return nil;
end

function ATSWMerchant_CheckIfAvailable(itemname, itemID)
	if itemID and (atsw_merchantlist_ids[itemID] or (atsw_default_merchant_ids and atsw_default_merchant_ids[itemID])) then
		return true;
	end
	if itemname and atsw_merchantlist[itemname] then
		return true;
	end
	return false;
end

function ATSWMerchant_AutoBuy()
	if atsw_autobuy == true then
		ATSWMerchant_Buy();
	end
end

function ATSWMerchant_Buy(onlyCheck)
	local needtobuy = false;
	if #atsw_queue > 0 and MerchantFrame and MerchantFrame:IsVisible() then
		ATSW_NoteNecessaryItemsForQueue();
		local autobuymessage = false;
		local numitems = GetMerchantNumItems();
		if numitems == 148 then numitems = 0; end
		for i = 1, numitems, 1 do
			local link = GetMerchantItemLink(i);
			local itemID = ATSW_GetItemID(link);
			local itemname = ATSWMerchant_GetItemName(i);
			if itemname then
				for k = 1, #atsw_necessaryitems, 1 do
					local nec = atsw_necessaryitems[k];
					if nec and ((itemID and nec.itemID == itemID) or nec.name == itemname) then
						local stilltobuy = nec.cnt - ATSWInv_GetItemCount(itemname, itemID);
						if stilltobuy > 0 then
							local _, _, price, quantity = ATSWMerchant_GetItemInfo(i);
							quantity = quantity or 1;
							local _, _, _, _, _, _, _, iCount = ATSW_API.GetItemInfo(link);
							local itemstobuy = math.ceil(stilltobuy / quantity);
							if not onlyCheck then
								if iCount == nil then
									for _ = 1, itemstobuy, 1 do
										BuyMerchantItem(i, 1);
									end
								else
									local fullstackstobuy = math.floor(stilltobuy / iCount);
									local fullstackitemcount = math.floor(iCount / quantity);
									local resttobuy = math.ceil((stilltobuy - (fullstackstobuy * iCount)) / quantity);
									if fullstackstobuy > 0 then
										for _ = 1, fullstackstobuy, 1 do
											BuyMerchantItem(i, fullstackitemcount);
										end
									end
									if resttobuy > 0 then
										BuyMerchantItem(i, resttobuy);
									end
								end
								if autobuymessage == false then
									ATSW_DisplayMessage(ATSW_AUTOBUYMESSAGE);
									autobuymessage = true;
								end
								local totalprice = (price or 0) * itemstobuy;
								local gold = math.floor(totalprice / 10000);
								local silver = math.floor((totalprice - gold * 10000) / 100);
								local copper = math.fmod(totalprice, 100);
								local moneystring = copper .. "c";
								if gold > 0 then
									moneystring = gold .. "g " .. silver .. "s " .. copper .. "c";
								elseif silver > 0 then
									moneystring = silver .. "s " .. copper .. "c";
								end
								ATSW_DisplayMessage((itemstobuy * quantity) .. "x " .. (link or itemname) .. " (" .. moneystring .. ")");
							else
								needtobuy = true;
							end
						end
					end
				end
			end
		end
	end
	return needtobuy;
end

-- all reagents for all queues frame functions

atsw_displayreagentlist = false;

function ATSWAllReagentListCharDropDown_OnLoad(self)
	ATSW_DropDown_Initialize(self, ATSWAllReagentListCharDropDown_Initialize);
	ATSW_DropDown_SetWidth(self, 400);
	ATSW_DropDown_SetSelectedID(self, 1);
end

function ATSWAllReagentListCharDropDown_OnShow(self)
	ATSW_DropDown_Initialize(self, ATSWAllReagentListCharDropDown_Initialize);
	ATSW_DropDown_SetSelectedID(self, 1);
	ATSW_FauxScrollFrame_SetOffset(ATSWARLFScrollFrame, 0);
	ATSWAllReagentList_ScrollUpdate();
end

function ATSWAllReagentList_OpenBankFrame()
	if atsw_savednecessaryitems then
		for _, v in pairs(atsw_savednecessaryitems) do
			for _, v2 in pairs(v) do
				if #v2 > 0 then
					ATSWAllReagentListFrame:Show();
					return;
				end
			end
		end
	end
end

function ATSWAllReagentList_CloseBankFrame()
	ATSWAllReagentListFrame:Hide();
end

function ATSWAllReagentListCharDropDown_Initialize(self)
	local info = {};
	local count = 0;
	if atsw_savednecessaryitems then
		for k, v in pairs(atsw_savednecessaryitems) do
			for k2, v2 in pairs(v) do
				if #v2 > 0 then
					info = ATSW_DropDown_CreateInfo();
					info.text = k .. " - " .. k2;
					info.func = ATSWAllReagentListCharDropDownButton_OnClick;
					info.checked = false;
					ATSW_DropDown_AddButton(info);
					count = count + 1;
				end
			end
		end
	end
	if count == 0 then
		info = ATSW_DropDown_CreateInfo();
		info.text = ATSW_ALLREAGENTLISTCHARDROPDOWNEMPTY;
		info.func = nil;
		info.checked = false;
		ATSW_DropDown_AddButton(info);
	end
end

function ATSWAllReagentListCharDropDownButton_OnClick(self)
	ATSW_DropDown_SetSelectedID(ATSWAllReagentListCharDropDown, self:GetID());
	local charname, skillname = string.match(self:GetText() or "", "(.-) %- (.+)");
	ATSWAllReagentList_Update(charname, skillname);
	ATSW_FauxScrollFrame_SetOffset(ATSWARLFScrollFrame, 0);
end

function ATSWAllReagentList_ScrollUpdate()
	local text = ATSW_DropDown_GetText(ATSWAllReagentListCharDropDown) or "";
	local charname, skillname = string.match(text, "(.-) %- (.+)");
	ATSWAllReagentList_Update(charname, skillname);
end

function ATSWAllReagentList_Update(charname, skillname)
	local offset = ATSW_FauxScrollFrame_GetOffset(ATSWARLFScrollFrame);
	local necessary = {};
	if charname then
		ATSWAllReagentListFrameHeader1:SetText(ATSW_ALLREAGENTLISTFRAME_CH1 .. charname);
		ATSWAllReagentListFrameHeader2:SetText(ATSW_ALLREAGENTLISTFRAME_CH1 .. UnitName("player"));
		if atsw_savednecessaryitems[charname] and atsw_savednecessaryitems[charname][skillname] then
			for _, v in pairs(atsw_savednecessaryitems[charname][skillname]) do
				table.insert(necessary, { name = v.name, count = v.cnt, link = v.link, itemID = v.itemID });
			end
		end
	end
	for i = 1 + offset, 7 + offset, 1 do
		local rowIdx = i - offset;
		local lcount = _G["ATSWARLFReagent" .. rowIdx .. "Count"];
		local lname = _G["ATSWARLFReagent" .. rowIdx .. "Item"];
		local lorigcount = _G["ATSWARLFReagent" .. rowIdx .. "OrigCount"];
		local llocalcount = _G["ATSWARLFReagent" .. rowIdx .. "LocalCount"];
		local laltcount = _G["ATSWARLFReagent" .. rowIdx .. "AltCount"];
		local lmerchant = _G["ATSWARLFReagent" .. rowIdx .. "Merchant"];
		local nec = necessary[i];
		if nec then
			local localcount = ATSWInv_GetItemCount(nec.name, nec.itemID) + ATSWBank_GetItemCount(nec.name, nec.itemID);
			local origcount = ATSWAlt_GetItemCount(nec.name, charname, nec.itemID);
			local altcount = ATSWAlt_GetItemCount(nec.name, nil, nec.itemID);
			local merchant = ATSWMerchant_CheckIfAvailable(nec.name, nec.itemID);
			if UnitName("player") ~= charname then
				altcount = altcount - origcount;
			end
			lcount:SetText(nec.count);
			lname:SetText("[" .. nec.name .. "]");
			lname.link = nec.link;
			lname.itemID = nec.itemID;
			lname.itemname = nec.name;
			lorigcount:SetText(origcount);
			llocalcount:SetText(localcount);
			laltcount:SetText(altcount);
			laltcount.itemname = nec.name;
			lmerchant:SetText(merchant == true and "X" or "");
		else
			lcount:SetText("");
			lname:SetText("");
			lname.link = nil;
			lname.itemID = nil;
			lorigcount:SetText("");
			llocalcount:SetText("");
			laltcount:SetText("");
			lmerchant:SetText("");
		end
		lmerchant:Disable();
		llocalcount:Disable();
		lorigcount:Disable();
	end
	ATSW_FauxScrollFrame_Update(ATSWARLFScrollFrame, #necessary, 7, 22);
end

function ATSWAllReagentList_FetchItemsFromBank(itemname)
	if atsw_bankopened == false then return; end
	local text = ATSW_DropDown_GetText(ATSWAllReagentListCharDropDown) or "";
	local charname, skillname = string.match(text, "(.-) %- (.+)");
	local necessary = {};
	if charname and atsw_savednecessaryitems[charname] and atsw_savednecessaryitems[charname][skillname] then
		for _, v in pairs(atsw_savednecessaryitems[charname][skillname]) do
			table.insert(necessary, { name = v.name, count = v.cnt, link = v.link, itemID = v.itemID });
		end
	end
	for i = 1, #necessary, 1 do
		local nec = necessary[i];
		local itemstofetch = 0;
		if UnitName("player") == charname then
			itemstofetch = nec.count - ATSWInv_GetItemCount(nec.name, nec.itemID);
		else
			itemstofetch = nec.count - ATSWAlt_GetItemCount(nec.name, charname, nec.itemID) - ATSWInv_GetItemCount(nec.name, nec.itemID);
		end
		if itemstofetch > 0 and (itemname == nil or itemname == nec.name) then
			ATSWBank_FetchItemsFromBank(nec.name, itemstofetch);
		end
	end
end

-- slow scanning mechanism (cache warmer for C_TradeSkillUI / C_Item)

atsw_scan_timeout = 0;
atsw_scan_state = 0;
atsw_scan_delay = 0.05;
atsw_scan_recipeIDs = {};
atsw_scan_numtradeskills = 0;
atsw_scan_nextskill = 0;

function ATSW_InitSlowScan()
	ATSW_RebuildRecipeItemMap();
	atsw_scan_recipeIDs = atsw_recipeIDs;
	atsw_scan_timeout = 0.2;
	atsw_scan_state = 1;
	ATSWScanDelayFrame:Show();
	ATSWScanDelayFrameBar:SetMinMaxValues(0, 1);
	ATSWScanDelayFrameBar:SetValue(0);
	ATSWScanDelayFrameBarText:SetText(ATSW_SCAN_DELAY_FRAME_INITIALIZING);
end

function ATSW_FinalizeSlowScan()
	atsw_scan_state = 0;
	ATSWScanDelayFrame:Hide();
	if atsw_selectedskill and atsw_selectedskill ~= "" and atsw_scan_numtradeskills > 0 then
		local _, build = GetBuildInfo();
		local locale = GetLocale();
		atsw_prescanned[atsw_selectedskill] = build .. locale;
	end
	ATSW_OpenActiveUI();
end

function ATSW_AbortSlowScan()
	atsw_scan_state = 0;
	ATSWScanDelayFrame:Hide();
	ATSW_HideWindow();
end

function ATSW_SkipSlowScan()
	ATSW_FinalizeSlowScan();
end

function ATSWScanDelayFrame_OnUpdate(self, elapsed)
	if not elapsed then return; end
	atsw_scan_timeout = atsw_scan_timeout - elapsed;
	if atsw_scan_timeout <= 0 then
		atsw_scan_timeout = atsw_scan_delay;
		if atsw_scan_state == 1 then
			atsw_scan_state = 2;
			ATSW_RebuildRecipeItemMap();
			atsw_scan_recipeIDs = atsw_recipeIDs;
			atsw_scan_numtradeskills = #atsw_scan_recipeIDs;
			atsw_scan_nextskill = 1;
			ATSWScanDelayFrameBar:SetMinMaxValues(0, math.max(1, atsw_scan_numtradeskills));
		end
		ATSW_ContinueSlowScan();
	end
end

function ATSW_ContinueSlowScan()
	if atsw_scan_nextskill > atsw_scan_numtradeskills then
		ATSW_FinalizeSlowScan();
	else
		local recipeID = atsw_scan_recipeIDs[atsw_scan_nextskill];
		if recipeID then
			ATSW_API.GetRecipeInfo(recipeID);
			ATSW_API.GetRecipeOutputInfo(recipeID);
			ATSW_API.GetRecipeReagents(recipeID);
		end
		ATSWScanDelayFrameBar:SetValue(atsw_scan_nextskill);
		ATSWScanDelayFrameBarText:SetText(atsw_scan_nextskill .. " / " .. atsw_scan_numtradeskills);
		atsw_scan_nextskill = atsw_scan_nextskill + 1;
	end
end

-- general utility functions

function ATSW_DisplayMessage(msg)
	if DEFAULT_CHAT_FRAME then
		DEFAULT_CHAT_FRAME:AddMessage(msg);
	end
end

function ATSW_HexToDec(hex)
	hex = string.upper(hex);
	local total = 0;
	local len = string.len(hex);
	for i = 1, len, 1 do
		local char = string.byte(hex, i);
		local numeric;
		if char > 64 then
			numeric = char - 55;
		else
			numeric = char - 48;
		end
		total = total + numeric * (16 ^ (len - i));
	end
	return total;
end

function ATSW_GetItemID(link)
	if link then
		local _, _, id = string.find(link, "|Hitem:(%d+)");
		if id then
			return tonumber(id);
		end
	end
	return nil;
end

function ATSW_Round(number, decimals)
	local mult = 10 ^ decimals;
	return math.floor(number * mult + 0.5) / mult;
end

function ATSW_NOP()
	-- do nothing!
end

SLASH_ATSW1 = "/atsw";
SlashCmdList["ATSW"] = ATSW_Command;
