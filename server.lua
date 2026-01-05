-- server.lua
local ESX = exports['es_extended']:getSharedObject()

ESX.RegisterServerCallback('moritz_adminweste:getLicenses', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb({}) end

    -- oxmysql: user_licenses(type, owner)
    local rows = MySQL.query.await('SELECT type FROM user_licenses WHERE owner = ?', { xPlayer.identifier })
    local have = {}

    for i = 1, #rows do
        have[rows[i].type] = true
    end

    cb(have)
end)
