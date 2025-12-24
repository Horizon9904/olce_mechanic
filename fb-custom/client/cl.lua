uishowed = false
AllVehBefore = {}
ESX = exports["es_extended"]:getSharedObject()

local lastMenuOpenTime = 0
local cooldownDuration = 5000

function GetNeonsState(veh, pos)
    return IsVehicleNeonLightEnabled(veh, pos)
end

if FBCustom.Debug.Enabled then
    RegisterCommand(FBCustom.Debug.CommandName, function()
        local currentTime = GetGameTimer()
        if uishowed then
            return FBCustom.Functions.Notification(_U("already_open"))
        end


        if currentTime - lastMenuOpenTime < cooldownDuration then
            return FBCustom.Functions.Notification("~r~Veuillez attendre avant de réessayer.")
        end

        if IsPedInAnyVehicle(GetPlayerPed(-1), false) then
            local car = GetVehiclePedIsIn(GetPlayerPed(-1), false)

            AllVehBefore = ESX.Game.GetVehicleProperties(car)
            local primaryColor, secondaryColor = GetVehicleColours(car)
            local wheelType = GetVehicleWheelType(car)
            local wheelIndex = GetVehicleMod(car, 23)

            AllVehBefore.colors = { primary = primaryColor, secondary = secondaryColor }
            AllVehBefore.wheelType = wheelType
            AllVehBefore.wheelIndex = wheelIndex

            print("Captured Wheel Type:", AllVehBefore.wheelType)
            print("Captured Wheel Index:", AllVehBefore.wheelIndex)

            local availableWheels = {}
            local wheelCategories = {
                [0] = "Sport",
                [1] = "Muscle",
                [2] = "Lowrider",
                [3] = "SUV",
                [4] = "Offroad",
                [5] = "Tuner",
                [6] = "Bike Wheels",
                [7] = "High End",
                [8] = "Benny's Originals",
                [9] = "Benny's Bespoke",
                [10] = "Open Wheel",
                [11] = "Street",
                [12] = "Track"
            }

            for category = 0, 12 do
                if IsThisModelABike(GetEntityModel(car)) and category ~= 6 and category ~= 0 then
                    goto continue
                end

                availableWheels[category + 1] = {
                    name = wheelCategories[category] or "Catégorie " .. category,
                    wheels = {}
                }

                if GetNumVehicleMods(car, 23) > 0 then
                    SetVehicleWheelType(car, category)

                    for i = 0, GetNumVehicleMods(car, 23) - 1 do
                        local wheelName = GetLabelText(GetModTextLabel(car, 23, i))
                        table.insert(availableWheels[category + 1].wheels, {
                            index = i,
                            name = wheelName ~= "NULL" and wheelName or "Roue " .. i
                        })
                    end
                end

                ::continue::
            end

            GetVehicleClass(car)

            local mods = {
                engineModCount = GetNumVehicleMods(car, 11),
                brakeModCount = GetNumVehicleMods(car, 12),
                transmissionModCount = GetNumVehicleMods(car, 13),
                suspensionModCount = GetNumVehicleMods(car, 15),
                turbo = IsToggleModOn(car, 18),
                currentEngineMod = GetVehicleMod(car, 11),
                currentBrakeMod = GetVehicleMod(car, 12),
                currentTransmissionMod = GetVehicleMod(car, 13),
                currentSuspensionMod = GetVehicleMod(car, 15),
                currentNeons = {
                    back = IsVehicleNeonLightEnabled(car, 0),
                    front = IsVehicleNeonLightEnabled(car, 3),
                    left = IsVehicleNeonLightEnabled(car, 2),
                    right = IsVehicleNeonLightEnabled(car, 1)
                },
                window = GetVehicleWindowTint(car),
                MaxWindow = GetNumVehicleWindowTints(),
                currentCategoryWheel = GetVehicleWheelType(car),
                totalWheels = availableWheels,
                carrosserie = {
                    MaxRoof = GetNumVehicleMods(car, 10),
                    currentRoof = GetVehicleMod(car, 10),
                    MaxExaust = GetNumVehicleMods(car, 4),
                    currentExaust = GetVehicleMod(car, 4),
                    MaxSpoiler = GetNumVehicleMods(car, 0),
                    currentSpoiler = GetVehicleMod(car, 0),

                    MaxCapot = GetNumVehicleMods(car, 7),
                    currentCapot = GetVehicleMod(car, 7),
                    MaxHorn = GetNumVehicleMods(car, 14),
                    currentHorn = GetVehicleMod(car, 14),

                    MaxFrontBumper = GetNumVehicleMods(car, 1),
                    currentFrontBumper = GetVehicleMod(car, 1),
                    MaxBackBumper = GetNumVehicleMods(car, 2),
                    currentBackBumper = GetVehicleMod(car, 2),
                    MaxSideskirt = GetNumVehicleMods(car, 3),
                    currentSideskirt = GetVehicleMod(car, 3),

                    currentPlate = GetVehicleNumberPlateTextIndex(car),
                    MaxPlate = GetNumberOfVehicleNumberPlates()
                }
            }

            local prices = {
                performances = FBCustom.Debug.PricePerfomances,
                allPrice = FBCustom.Debug.PricesAlls,
            }

            FreezeEntityPosition(car, true)
            SetEntityCollision(car, false, false)

            SetNuiFocus(true, true)
            SendNUIMessage({
                type = "showMenu",
                mods = mods,
                price = prices,
                logoShow = FBCustom.UI.ShowLogo
            })
            uishowed = true

            lastMenuOpenTime = currentTime
        else
            FBCustom.Functions.Notification("~r~" .. _U("be_in_car"))
        end
    end, false)
end

Citizen.CreateThread(function()
    while true do
        Wait(0)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        for k, coords in pairs(FBCustom.Position) do
            if #(playerCoords - coords) < FBCustom.MarkerConfig.ShowDistance and IsPedInAnyVehicle(playerPed, false) then
                if FBCustom.MarkerConfig.ShowMarker then
                    DrawMarker(FBCustom.MarkerConfig.Type, coords.x, coords.y, coords.z - 0.98, 0.0, 0.0, 0.0, 270.0, 0.0,
                        0.0,
                        FBCustom.MarkerConfig.Size, FBCustom.MarkerConfig.Size, FBCustom.MarkerConfig.Size,
                        FBCustom.MarkerConfig.Color.r, FBCustom.MarkerConfig.Color.g, FBCustom.MarkerConfig.Color.b,
                        FBCustom.MarkerConfig.Color.a,
                        false, false, 2, false, nil, nil, false)
                end

                if FBCustom.MarkerConfig.ShowHelpNotification.Enabled then
                    if #(playerCoords - coords) < FBCustom.MarkerConfig.ShowHelpNotification.AffichageDistance and GetPedInVehicleSeat(GetVehiclePedIsIn(playerPed, false), -1) then
                        FBCustom.Functions.HelpNotification(FBCustom.MarkerConfig.ShowHelpNotification.Text)
                    end
                end

                if IsControlJustReleased(0, FBCustom.MarkerConfig.Interaction.key) and IsPedInAnyVehicle(playerPed, false) and #(playerCoords - coords) < FBCustom.MarkerConfig.Interaction.distance and GetPedInVehicleSeat(GetVehiclePedIsIn(playerPed, false), -1) then -- E
                    if (GetPedInVehicleSeat(GetVehiclePedIsIn(playerPed, false), -1) == playerPed) then
                        ExecuteCommand("fb-custom")
                    else
                        FBCustom.Functions.Notification("~r~" .. _U("be_in_car"))
                    end
                end
            end
        end
    end
end)
