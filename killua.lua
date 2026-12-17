-- killua hub — loader
local REPO = "killuascripts/killua-hub"
local REF  = "main"
local STAMP = "?v=" .. tostring(os.time())

local BASES = {
    ("https://cdn.jsdelivr.net/gh/%s@%s/"):format(REPO, REF),
    ("https://raw.githubusercontent.com/%s/%s/"):format(REPO, REF),
}

local genv = (function()
    local ok, g = pcall(getgenv)
    return ok and g or _G
end)()

if genv.KilluaRunning then
    if genv.KilluaToggle then genv.KilluaToggle() end
    return
end
genv.KilluaRunning = true

local env = setmetatable({}, { __index = getfenv(0) })
env.genv = genv

local function fetch(path)
    local err
    for _, base in ipairs(BASES) do
        local ok, src = pcall(function() return game:HttpGet(base .. path .. STAMP) end)
        if ok and type(src) == "string" and #src > 0 then
            local fn, perr = loadstring(src, "=killua:" .. path)
            if fn then
                setfenv(fn, env)
                return fn()
            end
            err = perr
        else
            err = src
        end
    end
    error("[killua] falha ao carregar " .. path .. ": " .. tostring(err))
end

local Compat = fetch("src/compat.lua")
Compat.debug = true

local Ui = fetch("src/ui.lua")
local Config = fetch("src/config.lua")(Compat)

local win, screen = Ui.createWindow({ title = "killua hub", subtitle = Compat.identify })
Compat.protect(screen)
screen.Parent = Compat.hui()

genv.KilluaToggle = function()
    screen.Enabled = not screen.Enabled
end

local saved = Config.load() or {}

local main = win:addTab("principal")
main:section("estado")
main:label("executor: " .. Compat.identify)
main:label("mobile: " .. tostring(Compat.isMobile))

main:toggle("exemplo de toggle", saved.exemplo or false, function(v)
    saved.exemplo = v
    Config.save(saved)
    Compat.notify("killua", v and "ativado" or "desativado")
end)

main:slider("exemplo de slider", 0, 100, saved.valor or 50, function(v)
    saved.valor = v
    Config.save(saved)
end)

main:button("fechar", function()
    win:destroy()
    genv.KilluaRunning = false
end)

fetch("src/features/exemplo.lua")({ Ui = Ui, win = win, Compat = Compat, Config = Config })

Compat.notify("killua hub", "carregado em " .. Compat.identify)
