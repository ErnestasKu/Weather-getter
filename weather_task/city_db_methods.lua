local sqlite3 = require("lsqlite3")
local db_path = "favorite_cities"
local db

-- connnects to database
local function connect_to_db()
    local success, result = pcall(sqlite3.open, db_path)
    if not success then
        error("Failed to connect to database. Error: " .. result)
    end

    db = result
    if not db then
        error("Failed to connect to database")
    end
    return db
end

-- disconnects from database
local function disconnect_from_db()
    if db then
        local success, err = pcall(db.close, db)

        if not success then
            print("Failed to disconnect from database. Error: " .. err)
        end
        db = nil
    end
end

-- adds a city (string) to db
function Add_favorite_city(city)
    if not city or #city <= 0 then
        print("Empty city cannot be added")
        return nil
    end

    connect_to_db()
    -- error handling with prepared statement
    local success, result = pcall(function()
        local stmt = db:prepare("INSERT INTO city (city_name) VALUES (?)")
        stmt:bind(1, city:lower())
        stmt:step()
    end)
    if not success then
        print("Failed to add city to database: " .. result)
    end

    disconnect_from_db()
    return success
end

-- removes a city (string) from db
function Remove_favorite_city(city)
    if not city or #city <= 0 then
        print("Empty city cannot be removed")
        return nil
    end

    connect_to_db()

    -- error handling with prepared statement
    local success, result = pcall(function()
        local stmt = db:prepare("DELETE FROM city WHERE city_name = (?)")
        stmt:bind(1, city:lower())
        stmt:step()
    end)
    if not success then
        print("Failed to remove city from database: " .. result)
    end

    disconnect_from_db()
    return success
end

-- returns a list of every favorite saved city
function Get_favorite_city_list()
    connect_to_db()

    local query = "SELECT city_name FROM city ORDER BY city_name ASC"
    local city_list = {}

    -- error handling
    local success, result = pcall(function()
        for row in db:rows(query) do
            for key, value in pairs(row) do
                table.insert(city_list, value)
            end
        end
    end)

    -- failure
    if not success then
        print("Failed to get city list from database: " .. result)
        disconnect_from_db()
        return {}
    end

    -- success
    disconnect_from_db()
    return city_list
end
