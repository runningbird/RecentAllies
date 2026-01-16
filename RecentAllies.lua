-- RecentAllies: Track and add notes to your recent allies
local addonName, addon = ...

-- Initialize saved variables
RecentAlliesDB = RecentAlliesDB or {
    allies = {},  -- Table to store ally data: {name, realm, class, note, lastSeen}
    settings = {
        maxEntries = 50,  -- Maximum number of allies to track
    }
}

-- Local references
local db = RecentAlliesDB
local frame = CreateFrame("Frame", "RecentAlliesFrame", UIParent)

-- Minimap button
local minimapButton = CreateFrame("Button", "RecentAlliesMinimapButton", Minimap)
minimapButton:SetSize(32, 32)
minimapButton:SetFrameStrata("MEDIUM")
minimapButton:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -15, -15)
minimapButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")

-- Create minimap icon
local icon = minimapButton:CreateTexture(nil, "BACKGROUND")
icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
icon:SetSize(20, 20)
icon:SetPoint("CENTER", 0, 0)

local overlay = minimapButton:CreateTexture(nil, "OVERLAY")
overlay:SetSize(53, 53)
overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
overlay:SetPoint("TOPLEFT")

minimapButton:SetScript("OnClick", function(self, button)
    if button == "LeftButton" then
        RecentAlliesMainFrame:Show()
        RecentAllies_UpdateList()
    end
end)

minimapButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Recent Allies", 1, 1, 1)
    GameTooltip:AddLine("Left-click to open", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)

minimapButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- Helper function to get full player name with realm
local function GetFullPlayerName(name)
    if not name then return nil end
    if name:find("-") then
        return name
    else
        local realm = GetRealmName()
        return name .. "-" .. realm
    end
end

-- Helper function to track a player
local function TrackPlayer(name, class)
    if not name or name == UnitName("player") then return end
    
    local fullName = GetFullPlayerName(name)
    local timestamp = time()
    
    -- Check if player already exists
    local found = false
    for i, ally in ipairs(db.allies) do
        if ally.name == fullName then
            ally.lastSeen = timestamp
            ally.class = class or ally.class
            found = true
            break
        end
    end
    
    -- Add new entry if not found
    if not found then
        table.insert(db.allies, 1, {
            name = fullName,
            class = class or "UNKNOWN",
            note = "",
            lastSeen = timestamp
        })
        
        -- Trim list if it exceeds max entries
        while #db.allies > db.settings.maxEntries do
            table.remove(db.allies)
        end
    end
end

-- Scan party members
local function ScanParty()
    for i = 1, GetNumGroupMembers() do
        local unit = IsInRaid() and "raid" .. i or "party" .. i
        if UnitExists(unit) and UnitIsPlayer(unit) then
            local name = UnitName(unit)
            local _, class = UnitClass(unit)
            TrackPlayer(name, class)
        end
    end
end

-- Scan nearby players
local function ScanNearby()
    local numNearby = C_FriendList.GetNumWhoResults()
    for i = 1, numNearby do
        local info = C_FriendList.GetWhoInfo(i)
        if info then
            TrackPlayer(info.fullName, info.filename)
        end
    end
end

-- Event handler
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("CHAT_MSG_SYSTEM")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local loadedAddon = ...
        if loadedAddon == addonName then
            print("|cff00ff00RecentAllies loaded!|r Type /ra to open.")
            db = RecentAlliesDB
        end
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1, ScanParty)
    elseif event == "PLAYER_TARGET_CHANGED" then
        if UnitExists("target") and UnitIsPlayer("target") and UnitIsFriend("player", "target") then
            local name = UnitName("target")
            local _, class = UnitClass("target")
            TrackPlayer(name, class)
        end
    end
end)

-- Slash command
SLASH_RECENTALLIES1 = "/ra"
SLASH_RECENTALLIES2 = "/recentallies"
SlashCmdList["RECENTALLIES"] = function(msg)
    RecentAlliesMainFrame:Show()
    RecentAllies_UpdateList()
end

-- Update the allies list UI
function RecentAllies_UpdateList()
    if not RecentAlliesMainFrame or not RecentAlliesMainFrame:IsVisible() then return end
    
    local scrollFrame = RecentAlliesScrollFrame
    local buttons = scrollFrame.buttons
    local offset = HybridScrollFrame_GetOffset(scrollFrame)
    
    -- Sort allies by last seen (most recent first)
    local sortedAllies = {}
    for i, ally in ipairs(db.allies) do
        table.insert(sortedAllies, ally)
    end
    table.sort(sortedAllies, function(a, b) return a.lastSeen > b.lastSeen end)
    
    for i = 1, #buttons do
        local button = buttons[i]
        local index = offset + i
        
        if index <= #sortedAllies then
            local ally = sortedAllies[index]
            
            -- Set class color
            local classColor = RAID_CLASS_COLORS[ally.class] or {r=1, g=1, b=1}
            button.name:SetText(ally.name)
            button.name:SetTextColor(classColor.r, classColor.g, classColor.b)
            
            -- Set note
            button.note:SetText(ally.note or "")
            
            -- Set last seen
            local timeDiff = time() - ally.lastSeen
            local timeStr
            if timeDiff < 60 then
                timeStr = "Just now"
            elseif timeDiff < 3600 then
                timeStr = math.floor(timeDiff / 60) .. "m ago"
            elseif timeDiff < 86400 then
                timeStr = math.floor(timeDiff / 3600) .. "h ago"
            else
                timeStr = math.floor(timeDiff / 86400) .. "d ago"
            end
            button.lastSeen:SetText(timeStr)
            
            button.data = ally
            button:Show()
        else
            button:Hide()
        end
    end
    
    local totalHeight = #sortedAllies * 40
    HybridScrollFrame_Update(scrollFrame, totalHeight, scrollFrame:GetHeight())
end

-- Function to show edit dialog
function RecentAllies_ShowEditDialog(ally)
    local editFrame = RecentAlliesEditFrame
    editFrame.currentAlly = ally
    editFrame.nameText:SetText(ally.name)
    editFrame.noteEditBox:SetText(ally.note or "")
    editFrame:Show()
end

-- Function to save note
function RecentAllies_SaveNote()
    local editFrame = RecentAlliesEditFrame
    local ally = editFrame.currentAlly
    if ally then
        ally.note = editFrame.noteEditBox:GetText()
        RecentAllies_UpdateList()
        editFrame:Hide()
    end
end

-- Function to delete ally
function RecentAllies_DeleteAlly(ally)
    for i, a in ipairs(db.allies) do
        if a.name == ally.name then
            table.remove(db.allies, i)
            RecentAllies_UpdateList()
            if RecentAlliesEditFrame.currentAlly == ally then
                RecentAlliesEditFrame:Hide()
            end
            break
        end
    end
end
