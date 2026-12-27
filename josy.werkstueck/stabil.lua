-- Funktionsteile: Haken, Halter, Werkstatt. Werte wie Profil "Managed 0.25mm Stabil 6p". Waende bringen mehr als Infill.
info = {
    id = "stabil",
    type = "print.print_mode",
    title = "Stabil (Haken, Halter)",
    params = {
        {name = "p1_waende", label = "Perimeter", type = "int", default = 6},
        {name = "p2_infill", label = "Infill (%)", type = "int", default = 35},
        {name = "p3_boden_deckel", label = "Boden/Deckel mind. (0 = wie Profil)", type = "int", default = 0}
    }
}

-- Liest einen Wert aus dem aktiven Profil. Filamentwerte kommen als Liste pro Slot,
-- drucki hat nur einen Slot, also reicht der erste.
local function profil(key)
    local v = api.config:value(key)
    if type(v) == "table" then v = v[1] end
    return v
end

function execute(opts)
    return {
        -- Hat das Profil schon mehr, bleibt es beim Profil.
        perimeters = math.max(profil("perimeters"), opts.p1_waende),
        fill_density = math.max(profil("fill_density"), opts.p2_infill),
        fill_pattern = "gyroid",
        infill_every_layers = 2,
        avoid_crossing_perimeters = true,
        top_solid_layers = math.max(profil("top_solid_layers"), opts.p3_boden_deckel),
        bottom_solid_layers = math.max(profil("bottom_solid_layers"), opts.p3_boden_deckel)
    }
end
