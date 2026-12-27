-- Filigrane Teile mit steilen Ueberhaengen: Gitter, Kugeln, schraege Streben ohne Stuetzen.
-- Basis sind die Werte aus filigran.lua. Dazu bremst der Slicer dort, wo die Wand uebersteht,
-- und ein Brim haelt das Teil fest. Die Ueberhang-Tempos sind Startwerte, noch nicht gedruckt.
info = {
    id = "filigran_ueberhang",
    type = "print.print_mode",
    title = "Filigran mit Ueberhang",
    params = {
        {name = "p1_leicht", label = "Leichter Ueberhang max. (mm/s)", type = "int", default = 45},
        {name = "p2_stark", label = "Starker Ueberhang max. (mm/s)", type = "int", default = 30},
        {name = "p3_wand", label = "Aussenwand max. (mm/s)", type = "int", default = 70},
        {name = "p4_innen", label = "Innenwand max. (mm/s)", type = "int", default = 100},
        {name = "p5_schichtzeit", label = "Mindestzeit pro Schicht (s)", type = "int", default = 15},
        {name = "p6_minspeed", label = "Mindesttempo (mm/s)", type = "int", default = 5},
        {name = "p7_brim", label = "Brim-Breite (mm), 0 = wie Profil", type = "int", default = 5}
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
    -- Starker Ueberhang darf nie schneller laufen als leichter.
    local stark = math.min(opts.p1_leicht, opts.p2_stark)
    local r = {
        slowdown_below_layer_time = opts.p5_schichtzeit,
        min_print_speed = opts.p6_minspeed,
        external_perimeter_speed = hoechstens("external_perimeter_speed", opts.p3_wand),
        perimeter_speed = hoechstens("perimeter_speed", opts.p4_innen),
        small_perimeter_speed = hoechstens("small_perimeter_speed", opts.p3_wand),
        fill_pattern = "gyroid",
        avoid_crossing_perimeters = true,
        -- Beide Umfahr-Optionen zusammen lehnt der Slicer ab.
        avoid_crossing_curled_overhangs = false,
        travel_lift_before_obstacle = true,
        -- Die Zahl hinten ist die Auflage auf der Schicht darunter: 3 = 75 %, 2 = 50 %, 1 = 25 %, 0 = Luft.
        -- 3 fest setzen: im Profil steht oft ein Prozentwert, und der kommt hier ohne Prozentzeichen an.
        enable_dynamic_overhang_speeds = true,
        overhang_speed_3 = opts.p1_leicht,
        overhang_speed_2 = stark,
        overhang_speed_1 = hoechstens("overhang_speed_1", stark),
        overhang_speed_0 = hoechstens("overhang_speed_0", stark)
    }
    if opts.p7_brim > 0 then
        r.brim_type = "outer_only"
        r.brim_width = opts.p7_brim
    end
    return r
end
