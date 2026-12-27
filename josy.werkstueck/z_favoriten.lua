-- Alle Favoriten auf einer Karte. -1 heisst: Wert aus dem Profil lassen.
-- Die Datei heisst z_..., weil bei mehreren aktiven Modi der alphabetisch letzte gewinnt.
info = {
    id = "z_favoriten",
    type = "print.print_mode",
    title = "Favoriten (-1 = wie Profil)",
    params = {
        {name = "p1_waende", label = "Perimeter", type = "int", default = -1},
        {name = "p2_infill", label = "Infill (%)", type = "int", default = -1},
        {name = "p3_deckel", label = "Deckschichten oben", type = "int", default = -1},
        {name = "p4_boden", label = "Bodenschichten", type = "int", default = -1},
        {name = "p5_brim", label = "Brim (mm, 0 = aus)", type = "int", default = -1},
        {name = "p6_stuetzen", label = "Stuetzen (0 aus, 1 manuell, 2 auto)", type = "int", default = -1},
        {name = "p7_naht", label = "Naht (0 naechste, 1 ausgerichtet, 2 hinten)", type = "int", default = -1},
        {name = "p8_schichtzeit", label = "Mindestzeit pro Schicht (s)", type = "int", default = -1},
        {name = "p9_minspeed", label = "Mindesttempo (mm/s)", type = "int", default = -1}
    }
}

local STUETZEN = {[0] = "none", [1] = "enforcers_only", [2] = "everywhere"}
local NAHT = {[0] = "nearest", [1] = "aligned", [2] = "rear"}

function execute(opts)
    local r = {}
    local function setze(key, wert)
        if wert >= 0 then r[key] = wert end
    end
    setze("perimeters", opts.p1_waende)
    setze("fill_density", math.min(opts.p2_infill, 100))
    setze("top_solid_layers", opts.p3_deckel)
    setze("bottom_solid_layers", opts.p4_boden)
    if opts.p5_brim == 0 then
        r.brim_type = "no_brim"
    elseif opts.p5_brim > 0 then
        r.brim_type = "outer_only"
        r.brim_width = opts.p5_brim
    end
    r.support_material = STUETZEN[opts.p6_stuetzen]
    r.seam_position = NAHT[opts.p7_naht]
    setze("slowdown_below_layer_time", opts.p8_schichtzeit)
    setze("min_print_speed", opts.p9_minspeed)
    return r
end
