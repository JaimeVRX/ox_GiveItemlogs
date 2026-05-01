ESX = exports.es_extended:getSharedObject()

local CONFIG = {
    discordWebhook = GetConvar('discord_webhook_giveitem', ''),
    logPrefix = "[Jaime's GiveItem] ",
    embedColor = 10181046,
    systemColor = {155, 0, 120}
}

if CONFIG.discordWebhook == '' then
    print((CONFIG.logPrefix .. " WARNING: Discord webhook URL is not configured. Discord logging is disabled."))
end

local function SendToDiscord(message, adminName, adminId, targetName, targetId, itemName, itemCount)
    if CONFIG.discordWebhook == '' then return end 

    local embed = {
        {
            ["color"] = CONFIG.embedColor,
            ["title"] = "/giveitem",
            ["url"] = "https://github.com/JaimeVRX",
            ["description"] = message,
            ["fields"] = {
                {["name"] = "Admin", ["value"] = string.format("%s (ID: %d)", adminName, adminId), ["inline"] = true},
                {["name"] = "Player", ["value"] = string.format("%s (ID: %d)", targetName, targetId), ["inline"] = true},
                {["name"] = "Item", ["value"] = string.format("%dx %s", itemCount, itemName), ["inline"] = false}
            },
            ["footer"] = {
                ["text"] = "GiveItem Logs • " .. os.date("%Y-%m-%d %H:%M:%S", os.time()) 
            }
        }
    }

    local payload = {
        username = "GiveItem Logs", 
        embeds = embed
    }

    local jsonData = json.encode(payload)
    if not jsonData then
        print((CONFIG.logPrefix .. " Error encoding JSON for Discord webhook."))
        return 
    end

    PerformHttpRequest(CONFIG.discordWebhook, function(err, text, headers)
        if err ~= 200 and err ~= 204 then
            print((CONFIG.logPrefix .. " Error sending log to Discord: [%s] (HTTP Status: %s)"):format(text or "No response", err or "Unknown ERROR"))
        end
    end, 'POST', jsonData, { ['Content-Type'] = 'application/json' })
end

local function SendSystemMessage(playerId, message)
    TriggerClientEvent('chat:addMessage', playerId, { color = CONFIG.systemColor, args = {"[System]", message} })
end

RegisterCommand('giveitem', function(source, args, rawCommand)
    local adminId = source
    local adminName = GetPlayerName(adminId) or "Onbekend"

    if #args ~= 3 then
        SendSystemMessage(adminId, "Usage: /giveitem [ID] [Item] [Amount]")
        return
    end

    local targetPlayerId = tonumber(args[1])
    local itemName = string.lower(tostring(args[2]))
    local itemCount = tonumber(args[3])

    if not targetPlayerId or targetPlayerId <= 0 then
        SendSystemMessage(adminId, "Invalid player ID.")
        return
    end

    if not itemCount or itemCount <= 0 then
        SendSystemMessage(adminId, "Amount must be greater than 0.")
        return
    end

    if itemName == "" then
        SendSystemMessage(adminId, "Item name cannot be empty.")
        return
    end

    local targetName = GetPlayerName(targetPlayerId)
    if not targetName then
        SendSystemMessage(adminId, string.format("Player with ID %d does not exist.", targetPlayerId))
        return
    end

    local success, reason = exports.ox_inventory:AddItem(targetPlayerId, itemName, itemCount)

    if success then
        SendSystemMessage(adminId, string.format("You have successfully given %dx %s to %s (ID: %d).", itemCount, itemName, targetName, targetPlayerId))
        SendSystemMessage(targetPlayerId, string.format("%s gave you %dx %s.", adminName, itemCount, itemName))
        
        local logMessage = string.format("**Admin %s (ID: %d)** gaf **%dx %s** aan **%s (ID: %d)**",
                                        adminName, adminId, itemCount, itemName, targetName, targetPlayerId)
        SendToDiscord(logMessage, adminName, adminId, targetName, targetPlayerId, itemName, itemCount)
    else
        local failReason = reason or "Unknown reason"
        SendSystemMessage(adminId, string.format("Failed to give item to %s (ID: %d). Reason: %s", targetName, targetPlayerId, failReason))
        print((CONFIG.logPrefix .. " Failed to give %dx %s to %s (ID: %d) by admin %s (ID: %d). Reason: %s"):format(itemCount, itemName, targetName, targetPlayerId, adminName, adminId, failReason))
    end

end, true)

RegisterCommand('additem', function(source, args, rawCommand)
    lib.notify({
        title = 'Error',
        description = 'Only /giveitem works',
        type = 'error'
    })
end, true)


