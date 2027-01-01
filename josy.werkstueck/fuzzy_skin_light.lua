-- Leichte Fuzzy Skin: nur Aussenwaende, feine matte Oberflaeche statt grober Textur.
-- Werte aus Josys Screenshot (2027-01-01): Punktabstand 0,6 mm, Staerke 0,03 mm.
-- Zum Vergleich: Slicer-Default ist 0,8 / 0,3 mm, das hier ist zehnmal flacher.
-- Im Dialog gehen nur Ganzzahlen, darum stehen die mm-Werte mal 100 auf der Karte.
info = {
    id = "fuzzy_skin_light",
    type = "print.print_mode",
    title = "Fuzzy skin preset - light",
    params = {
        {name = "p1_waende", label = "Waende (0 = aussen, 1 = alle)", type = "int", default = 0},
        {name = "p2_punktabstand", label = "Punktabstand (mm x100)", type = "int", default = 60},
        {name = "p3_staerke", label = "Staerke (mm x100)", type = "int", default = 3}
    }
}

function execute(opts)
    return {
        fuzzy_skin = (opts.p1_waende == 1) and "all" or "external",
        -- Mindestens 0,01 mm Abstand, sonst teilt der Slicer durch null.
        fuzzy_skin_point_dist = math.max(opts.p2_punktabstand, 1) / 100,
        fuzzy_skin_thickness = math.max(opts.p3_staerke, 0) / 100
    }
end
