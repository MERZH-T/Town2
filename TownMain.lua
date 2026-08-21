local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local LocalPlayer = Players.LocalPlayer

local API_URL = "http://fi15.bot-hosting.net:25660/api/script"

local KEY =
    getgenv().Key
    or _G.Key
    or "PUT-KEY-HERE"

local Request =
    request
    or http_request
    or (syn and syn.request)

if not Request then
    error(
        "This environment does not provide an HTTP request function."
    )
end

local ok, ClientId = pcall(function()
    return RbxAnalyticsService:GetClientId()
end)

if not ok or not ClientId then
    error("Could not obtain client identifier.")
end

local Response = Request({
    Url = API_URL,
    Method = "POST",

    Headers = {
        ["Content-Type"] = "application/json"
    },

    Body = HttpService:JSONEncode({
        key = KEY,
        userId = tostring(LocalPlayer.UserId),
        hwid = tostring(ClientId),
        placeId = tostring(game.PlaceId),
        jobId = tostring(game.JobId)
    })
})

if Response.StatusCode ~= 200 then

    local message =
        "Authentication failed"

    pcall(function()

        local decoded =
            HttpService:JSONDecode(
                Response.Body
            )

        message =
            decoded.message
            or decoded.code
            or message
    end)

    error(message)
end

local chunk, loadError =
    loadstring(Response.Body)

if not chunk then
    error(
        "Server returned invalid Lua: "
        .. tostring(loadError)
    )
end

chunk()
