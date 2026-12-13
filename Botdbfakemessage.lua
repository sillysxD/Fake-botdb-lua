--[[
botdb.lua
Toggle: type "botdb" in console
Sends the message only when you or a party member starts a votekick
]]

local enabled = true

-- Toggle command
local function onStringCmd(cmd)
local text = cmd:Get():lower()
if text == "botdb" then
    enabled = not enabled
    print(enabled and "[botdb] Enabled" or "[botdb] Disabled")
    client.ChatPrintf(enabled and "\x04[botdb] Enabled" or "\x07FF0000[botdb] Disabled")
    cmd:Set("")
    end
    end
    callbacks.Register("SendStringCmd", "botdb_toggle", onStringCmd)

    -- Helper: is this SteamID in our party?
    local function isPartyMember(steamid)
    if not steamid then return false end
        local members = party.GetMembers()
        if not members then return false end
            for _, id in ipairs(members) do
                if id == steamid then
                    return true
                    end
                    end
                    return false
                    end

                    -- Detect when a votekick is started
                    local function onUserMessage(msg)
                    if not enabled then return end
                        if msg:GetID() ~= VoteStart then return end

                            -- Parse VoteStart message
                            local team      = msg:ReadByte()
                            local voteidx   = msg:ReadInt(32)
                            local initiator = msg:ReadByte()          -- entity index of who started the vote
                            local disp_str  = msg:ReadString(64)       -- vote type string
                            local details   = msg:ReadString(64)       -- usually the target name
                            local target    = msg:ReadByte() >> 1      -- target entity index

                            -- Only care about kick votes
                            if not disp_str:lower():find("kick") then
                                return
                                end

                                local me = entities.GetLocalPlayer()
                                if not me then return end

                                    -- Who started the vote?
                                    local starter = entities.GetByIndex(initiator)
                                    if not starter or not starter:IsValid() then return end

                                        local starterInfo = client.GetPlayerInfo(starter:GetIndex())
                                        if not starterInfo then return end

                                            local isUs   = (starter:GetIndex() == me:GetIndex())
                                            local isParty  = isPartyMember(starterInfo.SteamID)

                                            if not (isUser or isParty) then
                                                return -- only react to our own / party votes
                                                end

                                                -- Get target name and team
                                                local targetEnt = entities.GetByIndex(target)
                                                local name = details
                                                if targetEnt and targetEnt:IsValid() then
                                                    name = targetEnt:GetName() or details
                                                    end
                                                    if not name or name == "" then
                                                        name = "Unknown"
                                                        end

                                                        local isSameTeam = false
                                                        if targetEnt and targetEnt:IsValid() then
                                                            isSameTeam = (targetEnt:GetTeamNumber() == me:GetTeamNumber())
                                                            end

                                                            local msgText
                                                            if isSameTeam then
                                                                msgText = "Attention! There is a cheater on are team named " .. name .. " Please kick them"
                                                                else
                                                                    msgText = "Attention! There is a cheater on are team named " .. name .. " Please kick them"
                                                                    end

                                                                    client.ChatSay(msgText)
                                                                    end
                                                                    callbacks.Register("DispatchUserMessage", "botdb_vote", onUserMessage)

                                                                    print("[botdb] Loaded. Type 'botdb' in console to toggle.")
