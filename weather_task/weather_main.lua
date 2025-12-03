require("http_getter")
require("menu_methods")

local success, err = pcall(Check_api)
if not success then
    print(err)
    return
end

success, err = pcall(Start_menu_loop)
if not success then
    print(err)
    return
end