-- weather class
local Weather = {}
Weather.__index = Weather

-- constructor
function Weather.new(location, temperature, cloudiness)
    local self = setmetatable({}, Weather)

    self.location = location or ""
    self.temperature = temperature or 0.0
    self.cloudiness = cloudiness or "-"
    return self
end

-- return attributes as a string for printing
function Weather:get_display()
    local display_string =

        "-------------------------------------------\n" ..
        string.format(
            "%s:\n%.1f°C\n%s",
            self.location:sub(1, 1):upper() .. self.location:sub(2),
            self.temperature,
            self.cloudiness
        ).. "\n"

    return display_string
end

return Weather
