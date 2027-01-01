-- save_3mf.lua -- gespeichertes PrusaSlicer-Projekt (.3mf) mit Datums-Praefix
-- in einen Zielordner kopieren:  YYYY-MM-DD-<name>.3mf
--
-- WICHTIG: Das ist KEIN PrusaSlicer-Plugin. Die Lua-Plugins im Slicer laufen
-- in einer Sandbox ohne os/io und ohne Dateizugriff ausserhalb des eigenen
-- Bundle-Ordners, sie koennen das offene Projekt nicht speichern.
-- Dieses Skript laeuft ausserhalb, mit einem normalen Lua-Interpreter:
--
--   lua tools/save_3mf.lua "C:\pfad\zum\projekt.3mf"
--   lua tools/save_3mf.lua --folder="D:\anderer\ordner" "C:\pfad\projekt.3mf"
--   lua tools/save_3mf.lua --name="haken-v10" "C:\pfad\projekt.3mf"
--
-- Default-Zielordner: $env:OneDrive\3dp (kein hartcodierter Benutzerpfad).
-- Config (.env, Vorlage tools/.env.example) liegt NICHT im Repo, sondern in
-- $env:APPDATA\prusaslicer-lua\.env mit SAVE_3MF_FOLDER=...
-- Reihenfolge: --folder= > $env:SAVE_3MF_FOLDER > .env > Default.
--
-- Ablauf: erst im Slicer "Save Project as" (damit der aktuelle Stand in der
-- Datei steht), dann dieses Skript auf die Datei loslassen.
-- Ueberschrieben wird nie: existiert das Ziel schon, kommt -2, -3, ... dran.
-- Ein vorhandenes Datums-Praefix im Namen wird ersetzt, nicht gestapelt.

local sep = package.config:sub(1, 1) -- "\" auf Windows, "/" sonst

-- Default: $env:OneDrive\3dp, ohne hartcodierten Benutzerpfad.
local function default_folder()
    local root = os.getenv("OneDrive") or os.getenv("ONEDRIVE")
        or os.getenv("onedrive")
    if root and root ~= "" then
        return (root:gsub("[/\\]+$", "")) .. sep .. "3dp"
    end
    return nil
end

local function fail(msg)
    io.stderr:write("save_3mf: " .. msg .. "\n")
    os.exit(1)
end

local function usage()
    io.stderr:write(
        "Usage: lua save_3mf.lua [--folder=<ordner>] [--name=<name>] " ..
        "[--env=<pfad>] <projekt.3mf>\n" ..
        "Default folder: $env:OneDrive" .. sep .. "3dp\n" ..
        "Config: $env:APPDATA" .. sep .. "prusaslicer-lua" .. sep .. ".env\n")
    os.exit(2)
end

-- .env lesen: KEY=value, # ist Kommentar, Anfuehrungszeichen optional.
-- Variablen im Wert werden expandiert: $env:OneDrive, ${OneDrive}, %OneDrive%.
local function expand_vars(value, where)
    local function lookup(name)
        local v = os.getenv(name)
        if v == nil then
            fail("environment variable not set: " .. name .. " (in " .. where .. ")")
        end
        return v
    end
    value = value:gsub("%$env:([%w_]+)", lookup)
    value = value:gsub("%${([%w_]+)}", lookup)
    value = value:gsub("%%([%w_]+)%%", lookup)
    return value
end

local function config_path(explicit)
    if explicit then return explicit end
    local appdata = os.getenv("APPDATA")
    if appdata and appdata ~= "" then
        return appdata .. sep .. "prusaslicer-lua" .. sep .. ".env"
    end
    local xdg = os.getenv("XDG_CONFIG_HOME")
    if xdg and xdg ~= "" then
        return xdg .. sep .. "prusaslicer-lua" .. sep .. ".env"
    end
    local home = os.getenv("HOME")
    if home and home ~= "" then
        return home .. sep .. ".config" .. sep .. "prusaslicer-lua" .. sep .. ".env"
    end
    return nil
end

local function read_env_value(path, key)
    if not path then return nil end
    local fh = io.open(path, "r")
    if not fh then return nil end
    local found = nil
    for raw_line in fh:lines() do
        local line = raw_line:gsub("\r$", "")
        local k, v = line:match("^%s*export%s+([%w_]+)%s*=%s*(.-)%s*$")
        if not k then
            k, v = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        end
        if k == key then
            v = v:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1")
            found = v
        end
    end
    fh:close()
    if found == nil or found == "" then return nil end
    return expand_vars(found, path)
end

-- Argumente: --folder=..., --name=..., --env=..., sonst genau eine Quelldatei.
local folder, name_override, env_file, source = nil, nil, nil, nil
for i = 1, #arg do
    local a = arg[i]
    local f = a:match("^%-%-folder=(.+)$")
    local n = a:match("^%-%-name=(.+)$")
    local e = a:match("^%-%-env=(.+)$")
    if f then
        folder = f
    elseif n then
        name_override = n
    elseif e then
        env_file = e
    elseif a == "-h" or a == "--help" then
        usage()
    elseif source == nil then
        source = a
    else
        usage()
    end
end
if source == nil then usage() end
-- Reihenfolge: --folder= > $env:SAVE_3MF_FOLDER > .env > $env:OneDrive\3dp
if folder == nil then
    local from_env = os.getenv("SAVE_3MF_FOLDER")
    if from_env and from_env ~= "" then
        folder = expand_vars(from_env, "SAVE_3MF_FOLDER")
    end
end
if folder == nil then
    folder = read_env_value(config_path(env_file), "SAVE_3MF_FOLDER")
end
if folder == nil then folder = default_folder() end
if folder == nil then
    fail("no --folder given, no SAVE_3MF_FOLDER in config, " ..
        "and the OneDrive environment variable is not set")
end
if folder:find('"', 1, true) then fail("folder must not contain a quote") end

if not source:lower():match("%.3mf$") then
    fail("source is not a .3mf file: " .. source)
end

-- Basisname: Pfad und Endung weg, altes Datums-Praefix weg, Windows-ungueltige
-- Zeichen raus.
local function clean_name(raw)
    local base = raw:gsub("\\", "/"):match("([^/]+)$") or raw
    base = base:gsub("%.[3][mM][fF]$", "")
    base = base:gsub("^%d%d%d%d%-%d%d%-%d%d[-_ ]*", "")
    base = base:gsub('[<>:"/\\|%?%*]', "-")
    base = base:gsub("[%z\1-\31]", "-")
    base = base:gsub("^[-_ .]+", ""):gsub("[-_ .]+$", "")
    if base == "" then base = "projekt" end
    return base
end

folder = folder:gsub("[/\\]+$", "")
local stem = os.date("%Y-%m-%d") .. "-" .. clean_name(name_override or source)

-- Zielordner anlegen, falls er fehlt. Reines Lua kann kein mkdir, darum
-- ueber die Shell; der Ordner darf kein Anfuehrungszeichen enthalten (oben
-- geprueft).
if sep == "\\" then
    os.execute('if not exist "' .. folder .. '" mkdir "' .. folder .. '"')
else
    os.execute('mkdir -p "' .. folder .. '"')
end

local function exists(path)
    local fh = io.open(path, "rb")
    if fh then fh:close() return true end
    return false
end

local target = folder .. sep .. stem .. ".3mf"
local counter = 1
while exists(target) do
    counter = counter + 1
    target = folder .. sep .. stem .. "-" .. counter .. ".3mf"
end

local input, ierr = io.open(source, "rb")
if not input then fail("cannot open source: " .. tostring(ierr)) end
local output, oerr = io.open(target, "wb")
if not output then
    input:close()
    fail("cannot create target (folder ok?): " .. tostring(oerr))
end

local bytes = 0
while true do
    local chunk = input:read(65536)
    if not chunk then break end
    if not output:write(chunk) then
        input:close() output:close() os.remove(target)
        fail("write failed, partial file removed: " .. target)
    end
    bytes = bytes + #chunk
end
input:close()
if not output:close() then
    os.remove(target)
    fail("close failed, partial file removed: " .. target)
end
if bytes == 0 then
    os.remove(target)
    fail("source is empty, nothing copied: " .. source)
end

print(target .. "  (" .. bytes .. " bytes)")
