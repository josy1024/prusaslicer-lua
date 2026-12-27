-- Filigrane Teile: ruhige Aussenwand, weniger Faeden, aber nicht kriechen (z. B. mini-13).
-- Tempo der Waende wie Profil "Managed 0.25mm Kleinteile".
info = {
    id = "filigran",
    type = "print.print_mode",
    title = "Filigran (wenig Faeden)",
    params = {
        {name = "p1_schichtzeit", label = "Mindestzeit pro Schicht (s)", type = "int", default = 8},
        {name = "p2_minspeed", label = "Mindesttempo (mm/s)", type = "int", default = 15},
        {name = "p3_wand", label = "Aussenwand max. (mm/s)", type = "int", default = 70},
        {name = "p4_innen", label = "Innenwand max. (mm/s)", type = "int", default = 100}
    }
}

-- Liest einen Wert aus dem aktiven Profil. Filamentwerte kommen als Liste pro Slot,
-- drucki hat nur einen Slot, also reicht der erste.
local function profil(key)
    local v = api.config:value(key)
    if type(v) == "table" then v = v[1] end
    return v
end

-- Tempo nur bremsen, nie schneller machen als das Profil. 0 heisst im Profil "automatisch".
local function hoechstens(key, limit)
    local v = profil(key)
    if v == nil or v <= 0 then return limit end
    return math.min(v, limit)
end

function execute(opts)
    return {
        -- Direkt setzen: ein Profil mit 15 s (z. B. "Langsamer") soll hier nicht gewinnen.
        slowdown_below_layer_time = opts.p1_schichtzeit,
        min_print_speed = opts.p2_minspeed,
        external_perimeter_speed = hoechstens("external_perimeter_speed", opts.p3_wand),
        perimeter_speed = hoechstens("perimeter_speed", opts.p4_innen),
        small_perimeter_speed = hoechstens("small_perimeter_speed", opts.p3_wand),
        avoid_crossing_perimeters = true,
        travel_lift_before_obstacle = true
    }
end
