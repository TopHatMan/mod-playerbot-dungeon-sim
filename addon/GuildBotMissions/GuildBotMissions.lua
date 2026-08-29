local GBM = CreateFrame("Frame", "GuildBotMissionsFrame", UIParent)
GBM:SetSize(650, 460)
GBM:SetPoint("CENTER")
GBM:SetFrameStrata("DIALOG")
GBM:SetMovable(true)
GBM:EnableMouse(true)
GBM:RegisterForDrag("LeftButton")
GBM:SetScript("OnDragStart", GBM.StartMoving)
GBM:SetScript("OnDragStop", GBM.StopMovingOrSizing)
GBM:Hide()

GBM:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 }
})

local title = GBM:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -18)
title:SetText("Guild Bot Missions")

local close = CreateFrame("Button", nil, GBM, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -6, -6)

local dungeonLabel = GBM:CreateFontString(nil, "OVERLAY", "GameFontNormal")
dungeonLabel:SetPoint("TOPLEFT", 24, -55)
dungeonLabel:SetText("Mission:")

local dropdown = CreateFrame("Frame", "GuildBotMissionsDungeonDropDown", GBM, "UIDropDownMenuTemplate")
dropdown:SetPoint("TOPLEFT", 78, -43)
UIDropDownMenu_SetWidth(dropdown, 230)

local dungeons = {
    {18, "Blackrock Depths"}, {19, "Lower Blackrock Spire"},
    {20, "Upper Blackrock Spire"}, {21, "Dire Maul East"},
    {22, "Dire Maul West"}, {23, "Dire Maul North"},
    {24, "Scholomance"}, {25, "Stratholme"},
}
local selectedId = 25

UIDropDownMenu_Initialize(dropdown, function()
    for _, dungeon in ipairs(dungeons) do
        local info = UIDropDownMenu_CreateInfo()
        info.text = dungeon[2]
        info.value = dungeon[1]
        info.func = function(self)
            selectedId = self.value
            UIDropDownMenu_SetSelectedValue(dropdown, self.value)
            UIDropDownMenu_SetText(dropdown, self:GetText())
        end
        UIDropDownMenu_AddButton(info)
    end
end)
UIDropDownMenu_SetSelectedValue(dropdown, selectedId)
UIDropDownMenu_SetText(dropdown, "Stratholme")

local dispatch = CreateFrame("Button", nil, GBM, "UIPanelButtonTemplate")
dispatch:SetSize(120, 24)
dispatch:SetPoint("TOPRIGHT", -25, -53)
dispatch:SetText("Dispatch Party")
dispatch:SetScript("OnClick", function()
    SendChatMessage(".dngsim mission send " .. selectedId, "SAY")
end)

local refresh = CreateFrame("Button", nil, GBM, "UIPanelButtonTemplate")
refresh:SetSize(80, 22)
refresh:SetPoint("TOPLEFT", 24, -87)
refresh:SetText("Refresh")
refresh:SetScript("OnClick", function()
    SendChatMessage(".dngsim mission roster", "SAY")
    SendChatMessage(".dngsim mission status", "SAY")
end)

local status = GBM:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
status:SetPoint("LEFT", refresh, "RIGHT", 12, 0)
status:SetText("Open the board and refresh your guild roster.")

local rosterTitle = GBM:CreateFontString(nil, "OVERLAY", "GameFontNormal")
rosterTitle:SetPoint("TOPLEFT", 25, -125)
rosterTitle:SetText("Party Readiness")

local rosterText = GBM:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
rosterText:SetPoint("TOPLEFT", 30, -150)
rosterText:SetPoint("RIGHT", -335, 0)
rosterText:SetJustifyH("LEFT")
rosterText:SetJustifyV("TOP")

local missionTitle = GBM:CreateFontString(nil, "OVERLAY", "GameFontNormal")
missionTitle:SetPoint("TOPLEFT", 335, -125)
missionTitle:SetText("Active Missions")

local missionText = GBM:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
missionText:SetPoint("TOPLEFT", 340, -150)
missionText:SetPoint("RIGHT", -25, 0)
missionText:SetJustifyH("LEFT")
missionText:SetJustifyV("TOP")

local rosterLines, missionLines = {}, {}
local readyTank, readyHealer, readyDps, busyBots = 0, 0, 0, 0
local function RefreshText()
    rosterText:SetText(table.concat(rosterLines, "\n"))
    missionText:SetText(table.concat(missionLines, "\n"))
end

local function Split(message)
    local fields = {}
    for value in string.gmatch(message, "([^|]+)") do table.insert(fields, value) end
    return fields
end

local function SystemFilter(_, _, message)
    if string.sub(message or "", 1, 4) ~= "GBM|" then return false end
    local f = Split(message)
    if f[2] == "ROSTER_BEGIN" then
        rosterLines = {}
        readyTank, readyHealer, readyDps, busyBots = 0, 0, 0, 0
        RefreshText()
    elseif f[2] == "MISSION_BEGIN" then
        missionLines = {}
        RefreshText()
    elseif f[2] == "ROSTER" then
        if f[6] == "ready" then
            if f[5] == "tank" then readyTank = readyTank + 1
            elseif f[5] == "healer" then readyHealer = readyHealer + 1
            else readyDps = readyDps + 1 end
        else
            busyBots = busyBots + 1
        end
    elseif f[2] == "ROSTER_END" then
        rosterLines = {
            string.format("|cffffffffTank|r     %d ready", readyTank),
            string.format("|cffffffffHealer|r   %d ready", readyHealer),
            string.format("|cffffffffDPS|r      %d ready", readyDps),
            "",
            string.format("|cffaaaaaa%d bots currently busy|r", busyBots),
            "",
            "The server automatically chooses",
            "1 tank, 1 healer, and 3 DPS."
        }
        if readyTank >= 1 and readyHealer >= 1 and readyDps >= 3 then
            status:SetText("|cff55ff55Party ready. Choose a mission and dispatch.|r")
            dispatch:Enable()
        else
            status:SetText("|cffffaa00Need 1 tank, 1 healer, and 3 ready DPS.|r")
            dispatch:Disable()
        end
        RefreshText()
    elseif f[2] == "MISSION" then
        table.insert(missionLines, string.format("%s\n  %ss remaining  rewards %s/%s", f[4], f[5], f[6], f[7]))
    elseif f[2] == "MISSION_END" then
        if #missionLines == 0 then missionLines[1] = "No active missions." end
        RefreshText()
    elseif f[2] == "DISPATCHED" then
        status:SetText("|cff55ff55Dispatched " .. (f[6] or "5") .. " bots to " .. f[4] .. ".|r")
        dispatch:Enable()
        missionLines = {}
        SendChatMessage(".dngsim mission status", "SAY")
        SendChatMessage(".dngsim mission roster", "SAY")
    elseif f[2] == "ERROR" then
        status:SetText("|cffff5555" .. (f[3] or "Mission failed.") .. "|r")
        dispatch:Enable()
    end
    return true
end
ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", SystemFilter)

GBM:SetScript("OnShow", function()
    rosterLines, missionLines = {}, {}
    dispatch:Disable()
    RefreshText()
    SendChatMessage(".dngsim mission roster", "SAY")
    SendChatMessage(".dngsim mission status", "SAY")
end)

SLASH_GUILDBOTMISSIONS1 = "/gbm"
SLASH_GUILDBOTMISSIONS2 = "/botmissions"
SlashCmdList.GUILDBOTMISSIONS = function()
    if GBM:IsShown() then GBM:Hide() else GBM:Show() end
end
