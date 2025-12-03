-- external libraries
local http_request = require "http.request"

-- files
local config = require("config")
require("parser")

local location_link = "http://api.openweathermap.org/geo/1.0/direct?q=%s&limit=%d&appid=%s"
local weather_link = "https://api.openweathermap.org/data/2.5/weather?lat=%f&lon=%f&appid=%s&mode=%s&lang=%s&units=%s"

-- base values
local limit = 1
local units = "metric"
local latitude = 54.8982139
local longitude = 23.9044817

local key = "-"
local lang = "en"
local format = "json"

-- apikey check
function Check_api()
    if not config.apikey or #config.apikey <= 0 then
        error("API key is not set in config.lua!")
    end
end

-- gets http link for geolocation
local function get_coordinate_link(city_name)
    return string.format(
        location_link,
        string.gsub(city_name, " ", "+"),
        limit,
        config.apikey or key
    )
end

-- gets http link for weather info
local function get_weather_link(lat, lon)
    return string.format(
        weather_link,
        lat,
        lon,
        config.apikey or key,
        config.format or format,
        config.lang or lang,
        units
    )
end

-- gets coordinates based on saved city
local function get_coordinates(city_name)
    local headers, stream = assert(http_request.new_from_uri(get_coordinate_link(city_name)):go())
    local data = assert(stream:get_body_as_string())

    if headers:get ":status" ~= "200" then
        print("Could not successfully obtain coordinates for given city")
        return nil, nil
    end

    local lat, lon = Parse_location_json(data)
    return lat, lon
end

-- gets weather data from saved coordinates
local function get_weather_from_coords(lat, lon)
    local headers, stream = assert(http_request.new_from_uri(get_weather_link(lat, lon)):go())
    local data = assert(stream:get_body_as_string())

    if headers:get ":status" ~= "200" then
        print("Could not successfully obtain weather for given city")
        return nil
    end

    return Parse_weather_json(data)
end

-- gets weather info
function Get_weather(...)
    local args = { ... }
    local arg_num = #args

    if (config.format == "xml" or config.format == "html") then
        print("Only json format supported")
        return nil
    end

    local lat
    local lon

    if arg_num == 0 then
        --base values
        lat = latitude
        lon = longitude
    elseif arg_num == 1 then
        -- city name/code chosen
        lat, lon = get_coordinates(args[1])
        if lat == nil or lon == nil then
            return nil
        end
    elseif arg_num == 2 then
        -- coordinates given
        lat = args[1]
        lon = args[2]
    else
        -- incorrect arguments
        error("Incorrect number of arguments")
        return nil
    end
    return get_weather_from_coords(lat, lon)
end
