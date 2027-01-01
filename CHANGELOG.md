# Changelog

## 1.4.0 (2027-01-01)

* Neu: "Fuzzy skin preset - light" als Print goal: Fuzzy Skin nur Außenwände, Punktabstand 0,6 mm, Stärke 0,03 mm (Werte auf der Karte mal 100, Dialog kann nur Ganzzahlen).
* Neu: `tools/save_3mf.ps1` und `tools/save_3mf.lua` kopieren ein gespeichertes Projekt als `YYYY-MM-DD-<name>.3mf` nach `$env:OneDrive\3dp` (Ziel per Parameter oder .env-Config, Vorlage `tools/.env.example`, echte Config in `$env:APPDATA\prusaslicer-lua\.env`). Im Slicer geht das nicht, Sandbox ohne Save-API.

## 1.3.0 (2026-12-27)

* Neu: "Filigran mit Überhang" für Gitter, Kugeln und schräge Streben. Werte wie Filigran, dazu langsamer an den Überhängen und 5 mm Brim. Die Überhang-Tempos sind noch nicht erprobt.
* Filigran bleibt unverändert.

## 1.2.0 (2026-12-27)

* Filigran: wieder 15 s Mindestschichtzeit und 5 mm/s Mindesttempo, dazu Gyroid. Das sind die Werte aus dem gelungenen Druck. Die 8 s und 15 mm/s aus 1.0.1 waren nur eine Annahme.

## 1.1.0 (2026-12-27)

An die eigenen Profile angeglichen ("Managed 0.25mm ...", "0.32mm STRUCTURAL - JOSY"):

* Stabil: 6 Perimeter, 35 % Infill, Infill jede 2. Schicht, Umfänge meiden. Boden/Deckel bleiben wie im Profil.
* Filigran: Außenwand max. 70 statt 40 mm/s, Innenwand max. 100 mm/s
* Gelenke: Spülwand ist jetzt nur eine Schicht hoch, vorher so hoch wie das Teil. Außenwand max. 70 mm/s.
* Haftung: Brim 8 statt 5 mm, langsame erste Schicht gilt auch für die Bodenfläche

## 1.0.1 (2026-12-25)

* Filigran: 8 s Mindestschichtzeit und 15 mm/s Mindesttempo statt 15 s und 5 mm/s. Der Wert gilt jetzt auch, wenn das Filament-Profil mehr verlangt.

## 1.0.0 (2026-12-25)

* Fünf Modi: Filigran, Stabil, Gelenke, Haftung, Favoriten
