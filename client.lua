local currentInstance = nil

local function Draw3DText(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

CreateThread(function()
    while true do
        Wait(0)
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        for _, inst in ipairs(Config.Instances) do
            if not currentInstance then
                if #(coords - vector3(inst.entry.x, inst.entry.y, inst.entry.z)) < 2.0 then
                    Draw3DText(inst.entry.x, inst.entry.y, inst.entry.z+0.5, "[E] Enter")
                    if IsControlJustReleased(0, 38) then
                        TriggerServerEvent("instance:tryEnter", inst.id)
                    end
                end
            elseif currentInstance == inst.id then
                if #(coords - vector3(inst.interior.x, inst.interior.y, inst.interior.z)) < 2.0 then
                    Draw3DText(inst.interior.x, inst.interior.y, inst.interior.z+0.5, "[E] Leave")
                    if IsControlJustReleased(0, 38) then
                        TriggerServerEvent("instance:leave", inst.id)
                    end
                end
            end
        end
    end
end)

RegisterNetEvent("instance:teleport", function(x, y, z, h, instanceId)
    local ped = PlayerPedId()
    SetEntityCoords(ped, x, y, z, false, false, false, true)
    SetEntityHeading(ped, h)
    currentInstance = instanceId
end)

RegisterNetEvent("instance:reset", function(x, y, z, h)
    local ped = PlayerPedId()
    SetEntityCoords(ped, x, y, z, false, false, false, true)
    SetEntityHeading(ped, h)
    currentInstance = nil
end)

RegisterNetEvent("instance:locked", function()
    TriggerEvent("chat:addMessage", { args = {"Instance", "Someone is already inside this instance."} })
end)
