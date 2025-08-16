local playerInstances = {}
local activeInstances = {}

RegisterNetEvent("instance:tryEnter", function(instanceId)
    local src = source
    if activeInstances[instanceId] then
        TriggerClientEvent("instance:locked", src)
        return
    end
    local bucket = src + 1000
    SetPlayerRoutingBucket(src, bucket)
    playerInstances[src] = instanceId
    activeInstances[instanceId] = src
    for _, inst in ipairs(Config.Instances) do
        if inst.id == instanceId then
            TriggerClientEvent("instance:teleport", src, inst.interior.x, inst.interior.y, inst.interior.z, inst.interior.w, instanceId)
            break
        end
    end
end)

RegisterNetEvent("instance:leave", function(instanceId)
    local src = source
    if playerInstances[src] ~= instanceId then return end
    SetPlayerRoutingBucket(src, 0)
    playerInstances[src] = nil
    activeInstances[instanceId] = nil
    for _, inst in ipairs(Config.Instances) do
        if inst.id == instanceId then
            TriggerClientEvent("instance:reset", src, inst.entry.x, inst.entry.y, inst.entry.z, inst.entry.w)
            break
        end
    end
end)

AddEventHandler("playerDropped", function()
    local src = source
    local inst = playerInstances[src]
    if inst then
        activeInstances[inst] = nil
        playerInstances[src] = nil
    end
end)

RegisterCommand("checkinstance", function(source)
    local src = source
    local bucket = GetPlayerRoutingBucket(src)
    TriggerClientEvent("chat:addMessage", src, {
        args = {"Instance", "You are currently in instance number: " .. bucket}
    })
end)