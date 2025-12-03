require("city_db_methods")
require("weather_class")

-- menu option 0
local function show_menu()
    print("===========================================")
    print("              Weather menu")
    print("===========================================")
    print("0. Show menu")
    print("1. Get weather by city name")
    print("2. Get weather by city code")
    print("3. Get weather by city coordinates")
    print("4. Show weather of favorite cities")
    print("5. Add a new city to favorites")
    print("6. Remove a new city from favorites")
    print("7. Show favorite city list")
    print("8. Exit program")
    print("===========================================")
end

-- splits string by separator
local function split_string(raw_string, separator)
    local table_thing = {}

    -- cut white space
    raw_string = string.match(raw_string, "^%s*(.-)%s*$")

    -- split by separator
    for word in string.gmatch(raw_string, "([^" .. separator .. "]+)") do
        local cut_word = string.match(word, "^%s*(.-)%s*$")
        table.insert(table_thing, cut_word)
    end

    return table_thing
end

-- menu option 1 and 2
local function menu_get_weather_by_name()
    local city_string = io.read()
    local weather

    if not city_string or string.len(city_string) <= 0 then
        -- base values
        weather = Get_weather()
        if weather then
            print(weather:get_display())
        end
    else
        -- input values
        local cities = split_string(city_string, ",")
        for i, city in pairs(cities) do
            weather = Get_weather(city)
            if weather then
                print(weather:get_display())
            else
                print("'" .. city .. "'" .. " is not a valid city")
            end
        end
    end
end

-- menu option 3
local function menu_get_weather_by_coords()
    local coord_string = io.read()
    local weather

    if not coord_string or string.len(coord_string) <= 0 then
        -- base values
        weather = Get_weather()
        if weather then
            print(weather:get_display())
        end
    else
        -- input values
        local coords = split_string(coord_string, ",")
        for i, cord_pair in pairs(coords) do
            local coord_array = split_string(cord_pair, " ")

            local lat = tonumber(coord_array[1])
            local lon = tonumber(coord_array[2])

            if #coord_array ~= 2 then
                print("-------------------------------------------")
                print("Incorrect number of arguments for '" .. cord_pair .. "'")
            elseif lat == nil or lon == nil then
                print("-------------------------------------------")
                print("Not all rguments for '" .. cord_pair .. "' are numerical")
            else
                weather = Get_weather(lat, lon)
                if weather then
                    print(weather:get_display())
                else
                    print("'" .. cord_pair .. "'" .. " is invalid")
                end
            end
        end
    end
end

-- menu option 4
local function menu_show_favorite_weather()
    local list = Get_favorite_city_list()

    if not list or #list == 0 then
        print("List is empty")
        return
    end

    print("Weather for each favorite city: ")
    for i, city in pairs(list) do
        local weather = Get_weather(city)
        if weather then
            print(weather:get_display())
        else
            print("'" .. city .. "'" .. " is not a valid city")
        end
    end
end

-- menu option  5
local function menu_add_favorite()
    print("Type the city you wish to add to favorites: \n")
    local city = io.read()

    if Add_favorite_city(city) then
        print("-------------------------------------------\n" ..
            "Successfully added " .. city .. " to favorites")
    end
end

-- menu option  6
local function menu_remove_favorite()
    print("Type the city you wish to remove from favorites: \n")
    local city = io.read()

    -- check if empty
    if not city or #city <= 0 then
        print("Empty city cannot be removed")
        return nil
    end

    -- check if city is in list
    local check = false
    local list = Get_favorite_city_list()

    for i, city_name in pairs(list) do
        if city_name:lower() == city:lower() then
            check = true
        end
    end

    if not check then
        print("No such city is listed in the table")
        return
    end

    -- remove if in list
    if Remove_favorite_city(city) then
        print("-------------------------------------------\n" ..
            "Successfully removed " .. city .. " from favorites")
    end
end

-- menu option 7
local function menu_get_city_list()
    local list = Get_favorite_city_list()
    if not list or #list == 0 then
        print("List is empty")
    else
        print("Favorite city list:")
        for i, city in ipairs(list) do
            print(i .. " " .. city:sub(1, 1):upper() .. city:sub(2))
        end
    end
end

-- selects menu action from number
local function select_menu(number)
    -- in case user adds fractions
    number = math.floor(number)

    if number == 0 then
        show_menu()
    elseif number == 1 then
        print("Type which city's weather you wish to view \n" ..
            "or write multiple (separate by comma (,))\n" ..
            "or leave empty for base city: \n")
        menu_get_weather_by_name()
    elseif number == 2 then
        print("Type the zip code of city to view its weather \n" ..
            "or write multiple (separate by comma (,))\n" ..
            "or leave empty for base city: \n")
        menu_get_weather_by_name()
    elseif number == 3 then
        print("Type the coordinates of city to view its weather (separate them by space ' ') \n" ..
            "or write multiple (separate each pair by comma ',')\n" ..
            "or leave empty for base city: \n")
        menu_get_weather_by_coords()
    elseif number == 4 then
        menu_show_favorite_weather()
    elseif number == 5 then
        menu_add_favorite()
    elseif number == 6 then
        menu_remove_favorite()
    elseif number == 7 then
        menu_get_city_list()
    else
        print("Exiting program")
        os.exit()
    end
end

-- checks if use selceted number is valid
local function valid_answer(answer)
    answer = tonumber(answer)
    if answer ~= nil then
        if answer >= 0 and answer <= 8 then
            return true
        end
        return false
    end
end

-- program start
function Start_menu_loop()
    show_menu()
    while true do
        local answer = io.read()
        if (valid_answer(answer)) then
            select_menu(answer)
        else
            print("'" .. tostring(answer) .. "' is not a valid menu option")
            show_menu()
        end
    end
end
