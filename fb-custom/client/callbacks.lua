local isCameraActive = false
local lastX = 0
local cameraAngle = 0.0
local camHandle = nil
local cameraDistance = 5.0
local minDistance = 5.0
local maxDistance = 4.0
local hornActive = false

RegisterNUICallback("doors", function(data, cb)
    local doorsOpened = data.doorsOpened

    if doorsOpened == nil then
        cb({ status = "error", message = "Invalid door state" })
        return
    end

    local playerPed = GetPlayerPed(-1)
    local car = GetVehiclePedIsIn(playerPed, false)

    if car and car ~= 0 then
        if doorsOpened then
            for doorIndex = 0, 5 do
                SetVehicleDoorOpen(car, doorIndex, false, false)
            end
            cb({ status = "success", message = "All doors opened" })
        else
            for doorIndex = 0, 5 do
                SetVehicleDoorShut(car, doorIndex, false)
            end
            cb({ status = "success", message = "All doors closed" })
        end
    else
        cb({ status = "error", message = "Player is not in a vehicle" })
    end
end)

RegisterNUICallback("log", function(data, cb)
    if FBCustom.Debug.Enabled then
        print("^1========================================^0")
        print("^1|               FB-Custom              |^0")
        print("^1========================================^0")

        print("^3| Status:       ^2UI Loaded Successfully ^3|^0")
        print("^3| Issues:       ^2None Detected          ^3|^0")
        print("^3| Message:      ^2Welcome! Feel free to  ^3|^0")
        print("^3|               ^2customize your vehicle.^3|^0")

        print("^1========================================^0")
    end
    cb("ok")
end)

RegisterNuiCallback('setCustom', function(data, cb)
    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
    if DoesEntityExist(vehicle) then
        if data.type == 'turbo' then
            ToggleVehicleMod(vehicle, 18, data.state)
        elseif data.type == 'suspension' then
            SetVehicleMod(vehicle, 15, data.level, false)
        elseif data.type == "transmission" then
            print(data.level)
            SetVehicleMod(vehicle, 13, data.level, false)
        elseif data.type == "freins" then
            print(data.level)
            SetVehicleMod(vehicle, 12, data.level, false)
        elseif data.type == "engine" then
            SetVehicleMod(vehicle, 11, data.level, false)
        elseif data.type == "window" then
            local windowLevel = math.floor(data.level + 1)
            SetVehicleWindowTint(vehicle, windowLevel)
        elseif data.type == "types" then
            SetVehicleWheelType(vehicle, data.level)
            SetVehicleMod(vehicle, 23, 0, false)
        elseif data.type == "wheel" then
            local wheelType = GetVehicleWheelType(vehicle)
            if data.level == -1 then
                SetVehicleWheelType(vehicle, wheelType)
            else
                SetVehicleMod(vehicle, 23, data.level, false)
            end
        elseif data.type == "roof" then
            SetVehicleMod(vehicle, 10, data.level, false)
        elseif data.type == "pot" then
            SetVehicleMod(vehicle, 4, data.level, false)
        elseif data.type == "spoiler" then
            SetVehicleMod(vehicle, 0, data.level, false)
        elseif data.type == "capot" then
            SetVehicleMod(vehicle, 7, data.level, false)
        elseif data.type == "horn" then
            SetVehicleMod(vehicle, 14, data.level, false)
        elseif data.type == "hornSound" then
            vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
            if data.action == "start" then
                hornActive = true
                if DoesEntityExist(vehicle) then
                    SoundVehicleHornThisFrame(vehicle)
                end
            elseif data.action == "stop" then
                hornActive = false
            end
        elseif data.type == "frontBumper" then
            SetVehicleMod(vehicle, 1, data.level, false)
        elseif data.type == "backBumper" then
            SetVehicleMod(vehicle, 2, data.level, false)
        elseif data.type == "BasCaisse" then
            SetVehicleMod(vehicle, 3, data.level, false)
        elseif data.type == "plaque" then
            SetVehicleNumberPlateTextIndex(vehicle, data.level)
        elseif data.type == "light" then
            local _, lightsOn, highbeamsOn = GetVehicleLightsState(vehicle)
            if lightsOn == 1 then
                SetVehicleLights(vehicle, 1)
            else
                SetVehicleLights(vehicle, 2)
            end
            Citizen.Wait(100)
            GetVehicleLightsState(vehicle)
        end
        cb('ok')
    else
        cb('error', 'Vehicle does not exist')
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if hornActive then
            if DoesEntityExist(vehicle) then
                SetVehicleHornActive(vehicle, true)
            end
        else
            if DoesEntityExist(vehicle) then
                SetVehicleHornActive(vehicle, false)
            end
        end
    end
end)

RegisterNUICallback("setColor", function(data, cb)
    local car = GetVehiclePedIsIn(GetPlayerPed(-1), false)

    if data.type == 1 then
        local r, g, b = ExtractRGBFromString(data.color)
        SetVehicleCustomPrimaryColour(car, r, g, b)
    elseif data.type == 2 then
        local r, g, b = ExtractRGBFromString(data.color)
        SetVehicleCustomSecondaryColour(car, r, g, b)
    elseif data.type == "principal" then
        local r, g, b = ExtractRGBFromString(data.color)
        SetVehicleCustomPrimaryColour(car, r, g, b)
    elseif data.type == "secondary" then
        local r, g, b = ExtractRGBFromString(data.color)
        SetVehicleCustomSecondaryColour(car, r, g, b)
    elseif data.type == "nacrage" then
        local r, g, b = ExtractRGBFromString(data.color)
        if r == nil or g == nil or b == nil then
            SetVehicleExtraColours(car, 0, 0)
        else
            local _, wheelColor = GetVehicleExtraColours(car)
            local pearlColor = GetPearlColorFromRGB(r, g, b)
            SetVehicleExtraColours(car, pearlColor, wheelColor)
        end
    elseif data.type == "checkboxXenonLight" then
        ToggleVehicleMod(car, 22, data.state)
    elseif data.type == "XenonLightColor" then
        local r, g, b = ExtractRGBFromString(data.color)
        SetVehicleXenonLightsCustomColor(car, r, g, b)
    elseif data.type == "NeonsPos" then
        if data.position == "pos1" then
            SetVehicleNeonLightEnabled(car, 2, data.state)
        elseif data.position == "pos4" then
            SetVehicleNeonLightEnabled(car, 3, data.state)
        elseif data.position == "pos2" then
            SetVehicleNeonLightEnabled(car, 0, data.state)
        elseif data.position == "pos3" then
            SetVehicleNeonLightEnabled(car, 1, data.state)
        end
    elseif data.type == "NeonsColor" then
        local r, g, b = ExtractRGBFromString(data.color)
        if IsVehicleNeonLightEnabled(car, 0) or IsVehicleNeonLightEnabled(car, 1) or IsVehicleNeonLightEnabled(car, 2) or IsVehicleNeonLightEnabled(car, 3) then
            SetVehicleNeonLightsColour(car, r, g, b)
        end
    elseif data.type == "WheelColor" then
        local r, g, b = ExtractRGBFromString(data.color)
        local wheelColor = GetPearlColorFromRGB(r, g, b)
        local pearlColor, _ = GetVehicleExtraColours(car)
        SetVehicleExtraColours(car, pearlColor, wheelColor)
    end

    cb("ok")
end)

RegisterNUICallback("hideMenu", function(data, cb)
    SetNuiFocus(false, false)
    uishowed = false
    if camHandle ~= nil and DoesCamExist(camHandle) then
        RenderScriptCams(false, false, 0, true, false)
        DestroyCam(camHandle, false)
        camHandle = nil
    end
    local car = GetVehiclePedIsIn(GetPlayerPed(-1), false)
    if car then
        FreezeEntityPosition(car, false)
        SetEntityCollision(car, true, true)
    end
    print("AllVehBefore", json.encode(AllVehBefore))

    ESX.Game.SetVehicleProperties(car, AllVehBefore)
    SetVehicleWheelType(car, AllVehBefore.wheelType)
    SetVehicleMod(car, 23, AllVehBefore.wheelIndex, false)
    SetVehicleColours(car, AllVehBefore.colors.primary, AllVehBefore.colors.secondary)

    local restoredWheelType = GetVehicleWheelType(car)
    local restoredWheelIndex = GetVehicleMod(car, 23)
    print("Restored Wheel Type:", restoredWheelType)
    print("Restored Wheel Index:", restoredWheelIndex)

    cb("ok")
end)


RegisterNUICallback("confirm", function(data, cb)
    SetNuiFocus(false, false)
    uishowed = false
    FBCustom.Functions.Validation(data.price)
    if camHandle ~= nil and DoesCamExist(camHandle) then
        RenderScriptCams(false, false, 0, true, false)
        DestroyCam(camHandle, false)
        camHandle = nil
    end
    local car = GetVehiclePedIsIn(GetPlayerPed(-1), false)
    if car then
        FreezeEntityPosition(car, false)
        SetEntityCollision(car, true, true)
    end
    cb('ok')
end)

function EnsureCameraExists()
    if camHandle == nil or not DoesCamExist(camHandle) then
        camHandle = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)

        if vehicle ~= 0 then
            local vehicleCoords = GetEntityCoords(vehicle)
            local vehicleHeading = GetEntityHeading(vehicle)

            local headingRad = math.rad(vehicleHeading + 90.0)
            cameraAngle = headingRad

            local height = 1.0

            local cameraX = vehicleCoords.x + cameraDistance * math.cos(headingRad)
            local cameraY = vehicleCoords.y + cameraDistance * math.sin(headingRad)
            local cameraZ = vehicleCoords.z + height

            SetCamCoord(camHandle, cameraX, cameraY, cameraZ)
            PointCamAtCoord(camHandle, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
            SetCamActive(camHandle, true)
            RenderScriptCams(true, false, 0, true, false)
        end
    end

    return camHandle
end

RegisterNUICallback('startCameraControl', function(data, cb)
    isCameraActive = true
    lastX = data.x
    EnsureCameraExists()
    cb({})
end)

RegisterNUICallback('stopCameraControl', function(data, cb)
    isCameraActive = false
    cb({})
end)

RegisterNUICallback('updateCameraPosition', function(data, cb)
    if isCameraActive then
        local deltaX = data.deltaX

        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)

        if vehicle ~= 0 and camHandle ~= nil and DoesCamExist(camHandle) then
            local vehicleCoords = GetEntityCoords(vehicle)
            cameraAngle = cameraAngle - (deltaX * 0.01)
            local height = 1.0

            local cameraX = vehicleCoords.x + cameraDistance * math.cos(cameraAngle)
            local cameraY = vehicleCoords.y + cameraDistance * math.sin(cameraAngle)
            local cameraZ = vehicleCoords.z + height

            SetCamCoord(camHandle, cameraX, cameraY, cameraZ)
            PointCamAtCoord(camHandle, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
        end
    end

    cb({})
end)

function UpdateCameraPosition()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if vehicle ~= 0 and camHandle ~= nil and DoesCamExist(camHandle) then
        local vehicleCoords = GetEntityCoords(vehicle)
        local height = 1.0

        local cameraX = vehicleCoords.x + cameraDistance * math.cos(cameraAngle)
        local cameraY = vehicleCoords.y + cameraDistance * math.sin(cameraAngle)
        local cameraZ = vehicleCoords.z + height

        SetCamCoord(camHandle, cameraX, cameraY, cameraZ)
        PointCamAtCoord(camHandle, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
    end
end

RegisterNUICallback('updateCameraZoom', function(data, cb)
    if isCameraActive then
        local delta = data.delta
        cameraDistance = cameraDistance - (delta * 0.1)

        if cameraDistance < minDistance then
            cameraDistance = minDistance
        elseif cameraDistance > maxDistance then
            cameraDistance = maxDistance
        end

        UpdateCameraPosition()
    end
    cb({})
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if camHandle ~= nil and DoesCamExist(camHandle) then
            RenderScriptCams(false, false, 0, true, false)
            DestroyCam(camHandle, false)
            camHandle = nil
        end
    end
end)
