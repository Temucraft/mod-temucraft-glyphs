-- Temucraft Glyphs: a small window to choose the look of each pet, summon and form (mod-temucraft-glyphs).
-- Talks to the server with addon messages, prefix TGL (see the module's README).
local PREFIX = "TGL"
local ROW_HEIGHT = 26
local me = UnitName("player")

local order = {}      -- slots in the order the server sent them
local building        -- slots while a list arrives

local function Send(text)
    SendAddonMessage(PREFIX, text, "WHISPER", me)
end

local frame = CreateFrame("Frame", "TemucraftGlyphsFrame", UIParent)
frame:SetWidth(380)
frame:SetHeight(80)
frame:SetPoint("CENTER")
frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
})
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:Hide()
tinsert(UISpecialFrames, "TemucraftGlyphsFrame")

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -16)
title:SetText("Glyphs of Look")

local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -6, -6)

local empty = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
empty:SetPoint("TOP", 0, -46)
empty:SetText("No glyphs of look for this character yet.")

local rows = {}

local function LookName(slot, id)
    for _, look in ipairs(slot.looks) do
        if look.id == id then return look.name end
    end
    return "Default"
end

-- step through Default and the slot's looks
local function Step(slot, dir)
    local list = { 0 }
    for _, look in ipairs(slot.looks) do list[#list + 1] = look.id end
    local at = 1
    for i, id in ipairs(list) do
        if id == slot.chosen then at = i end
    end
    local pick = list[(at - 1 + dir) % #list + 1]
    if pick == 0 then
        Send("RESET~" .. slot.kind .. "~" .. slot.target)
    else
        Send("APPLY~" .. pick)
    end
end

local function GetRow(i)
    if rows[i] then return rows[i] end
    local row = CreateFrame("Frame", nil, frame)
    row:SetWidth(340)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 20, -40 - (i - 1) * ROW_HEIGHT)
    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.label:SetPoint("LEFT")
    row.label:SetWidth(130)
    row.label:SetJustifyH("LEFT")
    row.prev = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.prev:SetWidth(24)
    row.prev:SetHeight(22)
    row.prev:SetPoint("LEFT", 134, 0)
    row.prev:SetText("<")
    row.prev:SetScript("OnClick", function(self) Step(self:GetParent().slot, -1) end)
    row.value = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.value:SetPoint("LEFT", row.prev, "RIGHT", 4, 0)
    row.value:SetWidth(150)
    row.next = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.next:SetWidth(24)
    row.next:SetHeight(22)
    row.next:SetPoint("LEFT", row.value, "RIGHT", 4, 0)
    row.next:SetText(">")
    row.next:SetScript("OnClick", function(self) Step(self:GetParent().slot, 1) end)
    rows[i] = row
    return row
end

local function Refresh()
    for _, row in ipairs(rows) do row:Hide() end
    for i, slot in ipairs(order) do
        local row = GetRow(i)
        row.slot = slot
        row.label:SetText(slot.name)
        row.value:SetText(LookName(slot, slot.chosen))
        row:Show()
    end
    if #order == 0 then empty:Show() else empty:Hide() end
    frame:SetHeight(64 + math.max(1, #order) * ROW_HEIGHT)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("CHAT_MSG_ADDON")
events:SetScript("OnEvent", function(_, event, prefix, text, _, sender)
    if event == "PLAYER_LOGIN" then
        me = UnitName("player")
        Send("HELLO")
        return
    end
    if prefix ~= PREFIX or sender ~= me then return end
    local kind, a, b, c, d = strsplit("~", text)
    if kind == "OPEN" then
        Send("LIST")
        frame:Show()
    elseif kind == "BEGIN" then
        building = {}
    elseif kind == "SLOT" and building then
        building[#building + 1] = { kind = a, target = b, chosen = tonumber(c) or 0, name = d or "?", looks = {} }
    elseif kind == "LOOK" and building then
        local slot = building[#building]
        if slot then slot.looks[#slot.looks + 1] = { id = tonumber(a), name = d or "?" } end
    elseif kind == "END" and building then
        order = building
        building = nil
        Refresh()
    elseif kind == "NEW" and frame:IsShown() then
        Send("LIST")
    end
end)

SLASH_TEMUCRAFTGLYPHS1 = "/glyphs"
SlashCmdList["TEMUCRAFTGLYPHS"] = function()
    Send("LIST")
    frame:Show()
end
