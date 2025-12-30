local QBCore = exports['qb-core']:GetCoreObject()

-- Generate a random license plate: 3 letters + space + 3 numbers (e.g., ABC 123)
local function GeneratePlate()
    local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local numbers = "0123456789"
    local plate = ""

    for i = 1, 3 do
        plate = plate .. letters:sub(math.random(1, #letters), math.random(1, #letters)):sub(1,1)
    end

    plate = plate .. " "

    for i = 1, 3 do
        plate = plate .. numbers:sub(math.random(1, #numbers), math.random(1, #numbers)):sub(1,1)
    end

    return plate
end

-- Ensure `joaat` is available (if not, use `GetHashKey`)
joaat = joaat or GetHashKey

-- /givecar [citizenid] [vehiclemodel]
RegisterCommand("givecar", function(source, args)
    local src = source
    if src > 0 and not QBCore.Functions.HasPermission(src, "admin") then
        TriggerClientEvent('QBCore:Notify', src, "You don’t have permission.", "error")
        return
    end

    local citizenid = args[1]
    local model = args[2] and string.lower(args[2])

    if not citizenid or not model then
        local usage = "Usage: /givecar [citizenid] [vehiclemodel]"
        if src > 0 then
            TriggerClientEvent('QBCore:Notify', src, usage, "error")
        else
            print(usage)
        end
        return
    end

    if not QBCore.Shared.Vehicles or not QBCore.Shared.Vehicles[model] then
        local msg = "Invalid vehicle model."
        if src > 0 then
            TriggerClientEvent('QBCore:Notify', src, msg, "error")
        else
            print(msg)
        end
        return
    end

    -- Use oxmysql to fetch the player's license
    exports.oxmysql:scalar('SELECT license FROM players WHERE citizenid = ?', { citizenid }, function(license)
        if not license then
            local msg = "Citizen ID not found."
            if src > 0 then
                TriggerClientEvent('QBCore:Notify', src, msg, "error")
            else
                print(msg)
            end
            return
        end

        local plate = GeneratePlate()
        local vehicleProps = {
            model = model,
            plate = plate
        }

        -- Insert the new vehicle into the player_vehicles table in the database
        exports.oxmysql:insert('INSERT INTO player_vehicles (license, citizenid, vehicle, hash, mods, plate, garage, state) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
            license,
            citizenid,
            model,
            joaat(model),  -- Use `joaat` function for hash
            json.encode(vehicleProps),  -- Store vehicle properties as a JSON string
            plate,
            "pillboxgarage",  -- You can change this to any other default garage
            0  -- State (can be used for vehicle condition or other states)
        }, function()
            if src > 0 then
                TriggerClientEvent('QBCore:Notify', src, "Vehicle added successfully!", "success")
            end
            -- Log the vehicle addition for the admin
            print(("[GIVECAR] Vehicle %s (%s) given to %s. Plate: %s"):format(model, joaat(model), citizenid, plate))
        end)
    end)
end, true)
