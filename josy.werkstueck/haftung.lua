-- Hohe, schmale Teile oder kleine Standflaeche: Brim und langsame erste Schicht.
-- Brim 8 mm wie Profil "0.32mm STRUCTURAL - JOSY".
info = {
    id = "haftung",
    type = "print.print_mode",
    title = "Haftung (hoch, wackelig)",
    params = {
        {name = "p1_brim", label = "Brim-Breite (mm)", type = "int", default = 8},
        {name = "p2_erste", label = "Tempo erste Schicht (mm/s)", type = "int", default = 20}
    }
}

function execute(opts)
    return {
        brim_type = "outer_only",
        brim_width = opts.p1_brim,
        first_layer_speed = opts.p2_erste,
        -- Sonst laeuft die Bodenflaeche der ersten Schicht mit 100 mm/s aus dem Systemprofil.
        first_layer_solid_infill_speed = opts.p2_erste
    }
end
