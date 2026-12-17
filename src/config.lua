local HttpService = game:GetService("HttpService")

return function(Compat)
    local Config = {}
    local DIR = "killua"
    local FILE = DIR .. "/config.json"

    function Config.save(tbl)
        Compat.makefolder(DIR)
        return Compat.writefile(FILE, HttpService:JSONEncode(tbl)) ~= nil
    end

    function Config.load()
        if not Compat.isfile(FILE) then return nil end
        local raw = Compat.readfile(FILE)
        if not raw then return nil end
        return Compat.attempt(function() return HttpService:JSONDecode(raw) end)
    end

    return Config
end
