local Compat = {}

local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

function Compat.attempt(fn, ...)
    local r = table.pack(pcall(fn, ...))
    if not r[1] then
        if Compat.debug then warn("[killua] " .. tostring(r[2])) end
        return nil
    end
    return table.unpack(r, 2, r.n)
end

Compat.identify = Compat.attempt(function() return identifyexecutor() end) or "Unknown"
local low = string.lower(Compat.identify)
Compat.isMobile  = UIS.TouchEnabled
Compat.isDelta   = string.find(low, "delta") ~= nil
Compat.isFluxo   = string.find(low, "flux") ~= nil
Compat.isGucci   = Compat.isDelta or Compat.isFluxo

function Compat.genv()
    return Compat.attempt(getgenv) or _G
end

-- três níveis: gethui -> CoreGui -> PlayerGui
function Compat.hui()
    local hui = Compat.attempt(function() return gethui() end)
    if hui then return hui end
    local cg = Compat.attempt(function() return game:GetService("CoreGui") end)
    if cg and Compat.attempt(function() return #cg:GetChildren() end) then
        return cg
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

function Compat.protect(gui)
    Compat.attempt(function() syn.protect_gui(gui) end)
    Compat.attempt(function() protect_gui(gui) end)
end

function Compat.notify(title, text, duration)
    Compat.attempt(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration or 4,
        })
    end)
end

function Compat.http(opts)
    if syn and syn.request then return Compat.attempt(syn.request, opts) end
    if http_request then return Compat.attempt(http_request, opts) end
    if request then return Compat.attempt(request, opts) end
    return nil
end

function Compat.writefile(p, d) return Compat.attempt(writefile, p, d) end
function Compat.readfile(p) return Compat.attempt(readfile, p) end
function Compat.isfile(p) return Compat.attempt(isfile, p) == true end
function Compat.makefolder(p) return Compat.attempt(makefolder, p) end
function Compat.clipboard(s) return Compat.attempt(setclipboard, s) end
function Compat.fpscap(n) return Compat.attempt(setfpscap, n) end
function Compat.teleport(q) return Compat.attempt(queue_on_teleport, q) end

-- toque em partes (Delta e Fluxo suportam, mas nunca direto)
function Compat.touch(part)
    Compat.attempt(function() firetouchinterest(part, part, 0) end)
    task.wait()
    Compat.attempt(function() firetouchinterest(part, part, 1) end)
end

return Compat
