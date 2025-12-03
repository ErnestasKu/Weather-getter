-- external libraries
local cjson = require("cjson")

-- files
local weather_class = require("weather_class")

-- returns latitude and longitude from json file string
function Parse_location_json(raw_data)
    -- error handling ----------
    if not raw_data then
        return nil, nil
    end

    local success, data = pcall(cjson.decode, raw_data)
    if not success then
        print("Error decoding geolocation: " .. data)
        return nil, nil
    end

    if #data == 0 or not data[1] then
        print("Geolocation not found")
        return nil, nil
    end
    ----------------------------
    local lat = data[1].lat
    local lon = data[1].lon

    return lat, lon
end

-- returns a Weather type object from json file string
function Parse_weather_json(raw_data)
    -- error handling ----------
    if not raw_data then
        return nil
    end

    local success, data = pcall(cjson.decode, raw_data)
    if not success then
        print("Error decoding geolocation: " .. data)
        return nil
    end
    ----------------------------
    local weather = weather_class.new(data.name, data.main.temp, data.weather[1].description)

    return weather
end
