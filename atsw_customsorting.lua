-- Advanced Trade Skill Window v0.7.0 (WoW 12.x Port)
-- original copyright 2006 by Rene Schneider (Slarti on EU-Blackhand)

-- custom sorting options script file

atsw_customsorting = {};
atsw_customheaders = {};
atsw_uncategorized = {};
atsw_opencategory = 0;

function ATSWCS_EnsureTables()
	local player = UnitName("player");
	if atsw_customsorting[player] == nil then
		atsw_customsorting[player] = {};
	end
	if atsw_customsorting[player][atsw_selectedskill] == nil then
		atsw_customsorting[player][atsw_selectedskill] = {};
	end
	if atsw_customheaders[player] == nil then
		atsw_customheaders[player] = {};
	end
	if atsw_customheaders[player][atsw_selectedskill] == nil then
		atsw_customheaders[player][atsw_selectedskill] = {};
	end
end

function ATSWCS_OnLoad()
	ATSWCS_EnsureTables();
	ATSW_FauxScrollFrame_SetOffset(ATSWCSUListScrollFrame, 0);
	ATSW_FauxScrollFrame_SetOffset(ATSWCSSListScrollFrame, 0);
	ATSWCS_UpdateUncategorizedList();
	ATSWCS_UpdateSkillList();
end

function ATSWCS_OnHide()
end

function ATSWCSFrame_OnEvent()
end

function ATSWCS_HideWindow()
	ATSWCSFrame:Hide();
end

function ATSWCS_Update()
	ATSWCS_UpdateSkillList();
end

function ATSWCS_UpdateSkillList()
	ATSWCS_EnsureTables();
	local player = UnitName("player");
	local headers = atsw_customheaders[player][atsw_selectedskill];
	local sorting = atsw_customsorting[player][atsw_selectedskill];

	local totalcount = #atsw_uncategorized;
	local offset = ATSW_FauxScrollFrame_GetOffset(ATSWCSUListScrollFrame);
	for i = 1, 23, 1 do
		local skillbutton = _G["ATSWCSSkill" .. i];
		local uncat = atsw_uncategorized[offset + i];
		if uncat then
			skillbutton:SetText(uncat.name);
			skillbutton:Show();
			skillbutton.skillname = uncat.name;
			skillbutton.recipeID = uncat.recipeID;
			local color = ATSWTypeColor[uncat.type];
			if color then
				ATSW_SetButtonTextColor(skillbutton, color.r, color.g, color.b);
			end
		else
			skillbutton:Hide();
		end
	end

	offset = ATSW_FauxScrollFrame_GetOffset(ATSWCSSListScrollFrame);
	local header = 1;
	local skill = 0;
	local i = 1 - offset;
	repeat
		local skillbutton = nil;
		local skillframe = nil;
		if i >= 1 and i <= 17 then
			skillbutton = _G["ATSWCSCSkill" .. i .. "SkillButton"];
			skillframe = _G["ATSWCSCSkill" .. i];
		end
		if headers[header] and skill == 0 then
			if i >= 1 and i <= 17 then
				skillbutton:SetText(headers[header].name);
				ATSW_SetButtonTextColor(skillbutton, ATSWTypeColor.header.r, ATSWTypeColor.header.g, ATSWTypeColor.header.b);
				skillframe.skillname = headers[header].name;
				skillframe.btype = "header";
			end
			if header == atsw_opencategory then
				if i >= 1 and i <= 17 then skillbutton:SetNormalTexture("Interface\\Buttons\\UI-MinusButton-Up"); end
				skill = 1;
			else
				if i >= 1 and i <= 17 then skillbutton:SetNormalTexture("Interface\\Buttons\\UI-PlusButton-Up"); end
				header = header + 1;
			end
			if i >= 1 and i <= 17 then
				_G["ATSWCSCSkill" .. i .. "SkillButtonHighlight"]:SetTexture("Interface\\Buttons\\UI-PlusButton-Hilight");
				skillbutton:UnlockHighlight();
				skillframe:Show();
				skillbutton:Show();
				_G["ATSWCSCSkill" .. i .. "MoveUp"]:Show();
				_G["ATSWCSCSkill" .. i .. "MoveDown"]:Show();
				_G["ATSWCSCSkill" .. i .. "Delete"]:Show();
			end
		elseif atsw_opencategory == header and headers[header] then
			local catList = sorting and sorting[headers[header].name];
			if catList and catList[skill] then
				if i >= 1 and i <= 17 then
					local entry = catList[skill];
					skillbutton:SetText(entry.name);
					skillframe.skillname = entry.name;
					local color = ATSWTypeColor[entry.type] or ATSWTypeColor["trivial"];
					ATSW_SetButtonTextColor(skillbutton, color.r, color.g, color.b);
					skillframe:Show();
					skillbutton:Show();
					skillbutton:SetNormalTexture("");
					_G["ATSWCSCSkill" .. i .. "MoveUp"]:Show();
					_G["ATSWCSCSkill" .. i .. "MoveDown"]:Show();
					_G["ATSWCSCSkill" .. i .. "Delete"]:Show();
					_G["ATSWCSCSkill" .. i .. "SkillButtonHighlight"]:SetTexture("");
					skillframe.btype = "recipe";
				end
				skill = skill + 1;
			else
				if skill == 1 then
					if i >= 1 and i <= 17 then
						skillbutton:SetText(ATSWCS_NOTHINGINCATEGORY);
						skillframe.skillname = ATSWCS_NOTHINGINCATEGORY;
						ATSW_SetButtonTextColor(skillbutton, 0.6, 0.6, 0.6);
						skillframe:Show();
						skillbutton:Show();
						skillbutton:SetNormalTexture("");
						_G["ATSWCSCSkill" .. i .. "SkillButtonHighlight"]:SetTexture("");
						_G["ATSWCSCSkill" .. i .. "MoveUp"]:Hide();
						_G["ATSWCSCSkill" .. i .. "MoveDown"]:Hide();
						_G["ATSWCSCSkill" .. i .. "Delete"]:Hide();
					end
				else
					i = i - 1;
				end
				skill = 0;
				header = header + 1;
			end
		else
			if i >= 1 and i <= 17 then
				skillbutton:Show();
				skillframe:Hide();
				skillframe.skillname = nil;
			end
		end
		i = i + 1;
	until (i > 17);

	local totalcount2 = 0;
	if headers then
		totalcount2 = totalcount2 + #headers;
		if atsw_opencategory ~= 0 and headers[atsw_opencategory] then
			local catList = sorting[headers[atsw_opencategory].name];
			if catList and #catList > 0 then
				totalcount2 = totalcount2 + #catList;
			else
				totalcount2 = totalcount2 + 1;
			end
		end
	end
	ATSW_FauxScrollFrame_Update(ATSWCSUListScrollFrame, totalcount, 23, 16);
	ATSW_FauxScrollFrame_Update(ATSWCSSListScrollFrame, totalcount2, 17, 16);
	ATSW_CreateSkillListing();
	ATSWFrame_Update();
end

function ATSWCS_UpdateUncategorizedList()
	atsw_uncategorized = {};
	for i = 1, #atsw_tradeskilllist, 1 do
		local entry = atsw_tradeskilllist[i];
		if ATSWCS_CheckIfCategorized(entry.name, entry.recipeID) == false then
			table.insert(atsw_uncategorized, { name = entry.name, type = entry.type, recipeID = entry.recipeID });
		end
	end
	table.sort(atsw_uncategorized, ATSWCS_SortUncategorizedList);
end

function ATSWCS_SortUncategorizedList(i, j)
	return string.lower(i.name) < string.lower(j.name);
end

function ATSWCS_CheckIfCategorized(skillName, recipeID)
	local player = UnitName("player");
	local headers = atsw_customheaders[player] and atsw_customheaders[player][atsw_selectedskill];
	local sorting = atsw_customsorting[player] and atsw_customsorting[player][atsw_selectedskill];
	if sorting and headers then
		for i = 1, #headers, 1 do
			local catList = sorting[headers[i].name];
			if catList then
				for k = 1, #catList, 1 do
					if (recipeID and catList[k].recipeID == recipeID) or catList[k].name == skillName then
						return true;
					end
				end
			end
		end
	end
	return false;
end

function ATSWCS_AddCategory(categoryName)
	if not categoryName or categoryName == "" then return; end
	ATSWCS_EnsureTables();
	local headers = atsw_customheaders[UnitName("player")][atsw_selectedskill];
	for i = 1, #headers, 1 do
		if headers[i].name == categoryName then return; end
	end
	table.insert(headers, { name = categoryName, expanded = false });
	ATSWCS_UpdateSkillList();
end

function ATSWCS_MoveUp(skillName)
	local player = UnitName("player");
	local headers = atsw_customheaders[player][atsw_selectedskill];
	local sorting = atsw_customsorting[player] and atsw_customsorting[player][atsw_selectedskill];

	for i = 1, #headers, 1 do
		if headers[i].name == skillName then
			if i > 1 then
				headers[i - 1], headers[i] = headers[i], headers[i - 1];
				break;
			end
		end
	end
	if sorting then
		for i = 1, #headers, 1 do
			local catList = sorting[headers[i].name];
			if catList then
				for k = 1, #catList, 1 do
					if catList[k].name == skillName then
						if k > 1 then
							catList[k - 1], catList[k] = catList[k], catList[k - 1];
							break;
						end
					end
				end
			end
		end
	end
	ATSWCS_UpdateSkillList();
end

function ATSWCS_MoveDown(skillName)
	local player = UnitName("player");
	local headers = atsw_customheaders[player][atsw_selectedskill];
	local sorting = atsw_customsorting[player] and atsw_customsorting[player][atsw_selectedskill];

	for i = 1, #headers, 1 do
		if headers[i].name == skillName then
			if i < #headers then
				headers[i + 1], headers[i] = headers[i], headers[i + 1];
				break;
			end
		end
	end
	if sorting then
		for i = 1, #headers, 1 do
			local catList = sorting[headers[i].name];
			if catList then
				for k = 1, #catList, 1 do
					if catList[k].name == skillName then
						if k < #catList then
							catList[k + 1], catList[k] = catList[k], catList[k + 1];
							break;
						end
					end
				end
			end
		end
	end
	ATSWCS_UpdateSkillList();
end

function ATSWCS_Delete(self, skillName, onlySkill)
	local player = UnitName("player");
	local headers = atsw_customheaders[player][atsw_selectedskill];
	local sorting = atsw_customsorting[player] and atsw_customsorting[player][atsw_selectedskill];

	if self and self:GetParent().btype == "header" and onlySkill == nil then
		for i = #headers, 1, -1 do
			if headers[i].name == skillName then
				if sorting and sorting[headers[i].name] then
					local catList = sorting[headers[i].name];
					for j = #catList, 1, -1 do
						ATSWCS_Delete(self, catList[j].name, true);
					end
				end
				table.remove(headers, i);
				if atsw_opencategory == i then atsw_opencategory = 0; end
			end
		end
	end
	if sorting then
		for i = 1, #headers, 1 do
			local catList = sorting[headers[i].name];
			if catList then
				for k = #catList, 1, -1 do
					if catList[k].name == skillName then
						table.remove(catList, k);
						break;
					end
				end
			end
		end
	end
	ATSWCS_UpdateUncategorizedList();
	ATSWCS_UpdateSkillList();
end

function ATSWCSCSkillButton_OnClick(self, skillName)
	local player = UnitName("player");
	local headers = atsw_customheaders[player][atsw_selectedskill];
	local sorting = atsw_customsorting[player] and atsw_customsorting[player][atsw_selectedskill];

	if self:GetParent().btype == "header" then
		for i = 1, #headers, 1 do
			if headers[i].name == skillName then
				if atsw_opencategory == i then
					atsw_opencategory = 0;
				else
					atsw_opencategory = i;
				end
				ATSWCS_UpdateUncategorizedList();
				ATSWCS_UpdateSkillList();
				return;
			end
		end
	end
	if sorting then
		for i = 1, #headers, 1 do
			local catList = sorting[headers[i].name];
			if catList then
				for k = #catList, 1, -1 do
					if catList[k].name == skillName then
						table.remove(catList, k);
						break;
					end
				end
			end
		end
	end
	ATSWCS_UpdateUncategorizedList();
	ATSWCS_UpdateSkillList();
end

function ATSWCSSkillButton_OnClick(skillName, recipeID)
	if atsw_opencategory == 0 then return; end
	local player = UnitName("player");
	local headers = atsw_customheaders[player][atsw_selectedskill];
	local headerName = headers[atsw_opencategory] and headers[atsw_opencategory].name;
	if not headerName then return; end

	for i = 1, #atsw_uncategorized, 1 do
		local entry = atsw_uncategorized[i];
		if (recipeID and entry.recipeID == recipeID) or entry.name == skillName then
			if atsw_customsorting[player][atsw_selectedskill] == nil then
				atsw_customsorting[player][atsw_selectedskill] = {};
			end
			if atsw_customsorting[player][atsw_selectedskill][headerName] == nil then
				atsw_customsorting[player][atsw_selectedskill][headerName] = {};
			end
			table.insert(atsw_customsorting[player][atsw_selectedskill][headerName], {
				name = entry.name,
				type = entry.type,
				recipeID = entry.recipeID,
			});
			break;
		end
	end
	ATSWCS_UpdateUncategorizedList();
	ATSWCS_UpdateSkillList();
end
