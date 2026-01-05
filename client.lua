-- client.lua
local ESX = exports['es_extended']:getSharedObject()

local wearing = false
local saved = { drawable = nil, texture = nil }

-- Component = 9 (bulletproof/vest slot)
local VEST_COMPONENT = 9
local VEST_DRAWABLE_MALE   = 87
local VEST_DRAWABLE_FEMALE = 147

-- Priority order: highest wins
local VestByLicense = {
    { license = 'aw_inhaber',  texture = 0 },
    { license = 'aw_pl',       texture = 1 },
    { license = 'aw_leitung',  texture = 2 },
    { license = 'aw_admin',    texture = 3 },
    { license = 'aw_cm',       texture = 4 },
    { license = 'aw_mentor',   texture = 5 },
    { license = 'aw_moderator',texture = 6 },
    { license = 'aw_supporter',texture = 7 },
    { license = 'aw_developer',texture = 8 },
    { license = 'aw_social',   texture = 9 },
}

local function getVestDrawable(ped)
    local model = GetEntityModel(ped)
    if model == GetHashKey('mp_f_freemode_01') then
        return VEST_DRAWABLE_FEMALE
    end
    return VEST_DRAWABLE_MALE
end

local function notify(msg)
    -- ESX notify (fallback GTA)
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification(msg)
    else
        SetNotificationTextEntry('STRING')
        AddTextComponentString(msg)
        DrawNotification(false, false)
    end
end

local function putOnVest(texture)
    local ped = PlayerPedId()

    saved.drawable = GetPedDrawableVariation(ped, VEST_COMPONENT)
    saved.texture  = GetPedTextureVariation(ped, VEST_COMPONENT)

    SetPedComponentVariation(ped, VEST_COMPONENT, getVestDrawable(ped), texture, 2)
    wearing = true
end

local function takeOffVest()
    local ped = PlayerPedId()

    if saved.drawable ~= nil and saved.texture ~= nil then
        SetPedComponentVariation(ped, VEST_COMPONENT, saved.drawable, saved.texture, 2)
    end

    saved.drawable = nil
    saved.texture  = nil
    wearing = false
end

RegisterCommand('aw', function()
    if wearing then
        takeOffVest()
        notify('Adminweste: ~r~ausgezogen~s~.')
        return
    end

    ESX.TriggerServerCallback('moritz_adminweste:getLicenses', function(licenses)
        local chosenTexture = nil
        for i = 1, #VestByLicense do
            local entry = VestByLicense[i]
            if licenses[entry.license] then
                chosenTexture = entry.texture
                break
            end
        end

        if chosenTexture == nil then
            notify('Adminweste: ~r~keine Berechtigung~s~ (keine passende License).')
            return
        end

        putOnVest(chosenTexture)
        notify('Adminweste: ~g~angezogen~s~.')
    end)
end, false)

-- Optional: wenn du willst, dass es im Chat nicht als Vorschlag nervt:
-- TriggerEvent('chat:removeSuggestion', '/aw')  -- falls du chat suggestions nutzt
