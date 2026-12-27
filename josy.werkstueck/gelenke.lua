-- Print-in-place, z. B. Fidget Flexy Ring: kein Brim, keine Stuetzen, Spuelwand mit Abstand.
-- Werte wie Profil "Managed 0.25mm Fidget". Die Spuelwand ist nur eine Schicht hoch.
-- Schichthoehe 0,15 bitte im Slicer setzen, das darf ein Print goal nicht.
info = {
    id = "gelenke",
    type = "print.print_mode",
    title = "Print-in-place (Gelenke)",
    params = {
        {name = "p1_spuelwand", label = "Spuelwand (0 = aus, 1 = an)", type = "int", default = 1},
        {name = "p2_abstand", label = "Abstand Spuelwand (mm)", type = "int", default = 20},
        {name = "p3_wand", label = "Aussenwand max. (mm/s)", type = "int", default = 70}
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
    local r = {
        brim_type = "no_brim",
        support_material = "none",
        avoid_crossing_perimeters = true,
        external_perimeter_speed = hoechstens("external_perimeter_speed", opts.p3_wand)
    }
    if opts.p1_spuelwand ~= 0 then
        r.skirts = 1
        r.skirt_distance = opts.p2_abstand
        r.min_skirt_length = 0
        r.draft_shield = "limited"
        r.skirt_height = 1
    end
    return r
end
