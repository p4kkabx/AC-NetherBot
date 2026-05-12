-- test/RunTests.lua

-- 1. CONFIGURACIÓN DE RUTAS
-- Añadimos la raíz de AC-NetherBot para encontrar netherbot.lua y locale.lua
package.path = package.path .. ";../?.lua;./?.lua;../scripts/?.lua"

-- 2. MOCKS DE LA API DE WORLD OF WARCRAFT
_G.print = function(...) 
    local args = {...}
    io.write("[LUA DEBUG] ")
    for i, v in ipairs(args) do
        io.write(tostring(v) .. (i < #args and "\t" or ""))
    end
    io.write("\n")
end

-- Funciones de tiempo y sistema
_G.GetTime = function() return os.clock() end
_G.GetTickCount = function() return os.clock() * 1000 end
_G.GetLocale = function() return "esES" end

-- Funciones de unidades
_G.UnitName = function(u) return u or "TestBot" end
_G.UnitLevel = function() return 80 end

-- SIMULACIÓN AVANZADA DE FRAMES (Interfaz Gráfica)
-- Como no tenemos motor gráfico, creamos objetos que aceptan los comandos de WoW
local function CreateEmptyFrame(name, fType)
    local f = {
        name = name or "UnnamedFrame",
        fType = fType or "Frame",
        isShown = false
    }
    
    -- Métodos comunes de la UI de WoW
    -- Retornamos 'f' (self) para permitir encadenamiento de métodos: f:SetSize(x):SetPoint(y)
    f.SetSize = function(self, w, h) 
        self.width, self.height = w, h
        print("  [UI LOG] " .. self.name .. ": SetSize(" .. tostring(w) .. ", " .. tostring(h) .. ")")
        return self 
    end
    
    f.SetPoint = function(self, point, rel, relPoint, x, y) 
        print("  [UI LOG] " .. self.name .. ": SetPoint(" .. point .. ")")
        return self 
    end

    f.Show = function(self) self.isShown = true; return self end
    f.Hide = function(self) self.isShown = false; return self end
    f.SetScript = function(self, event, func) self[event] = func; return self end
    f.RegisterEvent = function(self, event) return self end
    f.UnregisterEvent = function(self, event) return self end
    f.SetText = function(self, text) self.text = text; return self end
    f.SetNormalTexture = function(self) return self end
    f.SetPushedTexture = function(self) return self end
    f.SetHighlightTexture = function(self) return self end
    
    return f
end

_G.CreateFrame = function(fType, name, parent) 
    return CreateEmptyFrame(name, fType) 
end

-- Mock de objetos globales de UI
_G.UIParent = CreateEmptyFrame("UIParent")

print("--- Iniciando entorno de depuración para AC-NetherBot ---")

-- 3. CARGA DE MÓDULOS
-- Cargamos locale.lua (traducciones)
local locale_ok, locale_err = pcall(function() require("locale") end)
if locale_ok then 
    print("[INFO] Locale cargado correctamente.") 
else
    print("[!] ERROR en locale.lua: " .. tostring(locale_err))
end

-- Cargamos el script principal (netherbot.lua)
-- Usamos el binario /usr/bin/lua-5.1 definido en launch.json
local status, err = pcall(function()
    require("netherbot") 
end)

if not status then
    print("\n[!] ERROR en netherbot.lua:")
    print(err)
else
    print("\n[OK] AC-NetherBot cargado con éxito.")
    print("Sugerencia: Pon un punto rojo (breakpoint) en netherbot.lua y pulsa F5.")
end