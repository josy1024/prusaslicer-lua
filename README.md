# prusaslicer-lua

Lua-Modi ("Print goals") für PrusaSlicer 3.0, je Werkstück-Typ ein paar Settings auf Knopfdruck. Gleiche Technik wie der mitgelieferte Vasenmodus.

Die Startwerte sind für den Prusa CORE One mit 0,5er Düse und PETG gedacht. Geprüft sind sie gegen den Quellcode der 3.0.0-beta1, mit den Modi selbst wurde noch nicht gedruckt. Die Filigran-Werte stammen aus einem gelungenen Druck, der über ein normales Druckprofil lief.

## Modi

| Datei | Wofür | Was es ändert |
|---|---|---|
| `filigran.lua` | dünne, feine Teile | Mindestschichtzeit 15 s, Mindesttempo 5, Außenwand max. 70, Innenwand max. 100 mm/s, Gyroid, weniger Fäden |
| `filigran_ueberhang.lua` | Gitter, Kugeln, schräge Streben | wie Filigran, dazu leichter Überhang max. 45, starker max. 30 mm/s, Brim 5 mm |
| `stabil.lua` | Haken, Halter | 6 Perimeter, 35 % Gyroid, Infill nur jede 2. Schicht (dafür dicker) |
| `gelenke.lua` | Print-in-place | kein Brim, keine Stützen, Spülwand mit 20 mm Abstand (eine Schicht hoch), Außenwand max. 70 mm/s |
| `haftung.lua` | hoch, wackelig | Brim 8 mm, erste Schicht 20 mm/s inkl. Bodenfläche |
| `fuzzy_skin_light.lua` | matte Oberfläche, leicht | Fuzzy Skin nur Außenwände, Punktabstand 0,6 mm, Stärke 0,03 mm, Werte auf der Karte mal 100 |
| `z_favoriten.lua` | alles auf einer Karte | -1 heißt: wie im Profil |

Bei "Filigran mit Überhang" sind die Überhang-Tempos noch nicht erprobt, das sind Startwerte. Gebremst wird nur, wo die Wand über die Schicht darunter hinausragt. Der Lüfter bleibt wie im Profil.

## Installieren

Aus dem Repo-Ordner in PowerShell:

```powershell
Copy-Item .\josy.werkstueck "$env:APPDATA\PrusaSlicer3-dev\lua\" -Recurse -Force
```

Danach den Slicer neu starten. Die Modi stehen rechts unter "Print goals".

## Projekt mit Datum speichern (tools/)

Das offene Projekt kann kein Lua-Plugin speichern: Sandbox ohne os/io, keine Save-API. Darum erst im Slicer "Save Project as", dann:

```powershell
.\tools\save_3mf.ps1 "C:\pfad\zum\projekt.3mf"
```

* Kopiert als `YYYY-MM-DD-<name>.3mf`, Default-Ziel `$env:OneDrive\3dp`, nie überschreiben (Kollision: `-2`, `-3`)
* `tools/save_3mf.lua` macht dasselbe mit Lua-Interpreter (`--folder=...`)
* Config: Vorlage `tools/.env.example` nach `$env:APPDATA\prusaslicer-lua\.env` kopieren, dort `SAVE_3MF_FOLDER` setzen. Config nie ins Repo oder in den Programmordner
* Reihenfolge: `-Folder` / `--folder=` > `$env:SAVE_3MF_FOLDER` > `.env` > Default

## Grenzen (Stand 3.0.0-beta1)

* Das offene Projekt per Lua speichern geht nicht: Sandbox ohne os/io, kein Dateizugriff außerhalb des Bundles, keine Save-API. Workaround außerhalb: `tools/save_3mf.ps1` (siehe oben), kopiert nur den gespeicherten Stand.
* Schichthöhe geht nicht per Print goal, die bleibt Handarbeit. Elefantenfuß-Kompensation auch nicht, die steht im CORE-One-Systemprofil aber schon auf 0,2.
* "Nacheinander drucken" geht auch nicht. Bei filigranen Teilen von Hand ausschalten, dann haben die Schichten mehr Zeit zum Abkühlen.
* Ein Modus gilt fürs ganze Projekt, nicht für ein einzelnes Objekt.
* Im Dialog sind nur Ganzzahlen editierbar.
* Sind mehrere Modi aktiv, gewinnt bei gleichen Settings die alphabetisch letzte ID. Darum heißt der Favoriten-Modus `z_favoriten`.
* Unbekannte Settings meldet der Slicer nur im Log.
* Die Lua-API ist experimentell. Nach einem Slicer-Update kurz prüfen, ob die Modi noch laden.

## Lizenz

AGPL-3.0, siehe [LICENSE](LICENSE).
