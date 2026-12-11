# Rallye 3D – Schotterpiste

Rallye 3D setzt dich ans Steuer eines Gruppe-B-Allradlers oder eines kompakten Fronttrieblers. Jage auf dem Waldkurs deinen eigenen Geist, lerne auf den Maryhill Loops die Asphaltkehren kennen oder nimm die knapp 20 Kilometer Schotter bis zum Gipfel des Pikes Peak in Angriff.

**[Spiel für macOS und Windows herunterladen](https://github.com/turboturke/rallye-spiel/releases/latest)** · [Steuerung](#steuerung) · [Mit Godot starten](#mit-godot-starten)

![Der weiß-gelbe Gruppe-B-Wagen driftet durch eine Schotterkehre und zieht eine lange Staubfahne hinter sich her.](docs/spielbilder/schieferkehre.jpg)

*Die Schieferkehre im Hauptmenü. Auch in der Zeitlupe entstehen Drift und Gegenlenken aus derselben Fahrphysik wie im Rennen.* [Den Drift in Bewegung ansehen](docs/menue-schieferkehre.webp)

## Losfahren

1. Lade das ZIP für dein System aus den [GitHub Releases](https://github.com/turboturke/rallye-spiel/releases/latest) und entpacke es in einen beschreibbaren Ordner.
2. Starte unter **Windows x64** die Datei `Rallye3D.exe`, auf dem **Mac mit Apple Silicon oder Intel** die App `Rallye3D.app`.
3. Öffne **Streckenauswahl** und wähle deine erste Prüfung. **Fahren** startet später direkt die zuletzt gewählte Strecke. Das Auto wechselst du in der **Garage**.

Version 0.1.0 ist auf dem Mac ad hoc signiert und ohne Apple-Notarisierung veröffentlicht. Falls macOS deshalb den ersten Start des offiziellen Downloads blockiert, findest du nach dem Öffnungsversuch unter **Systemeinstellungen → Datenschutz & Sicherheit** die Freigabe **Dennoch öffnen**. Der Windows-Ausgabe fehlt ebenfalls eine Herausgebersignatur. [Apples Anleitung zum ersten Start](https://support.apple.com/de-de/102445)

Zum Spielen brauchst du keine Internetverbindung. **Nach Updates suchen** prüft auf Wunsch die stabilen GitHub-Releases. Bei einem Treffer kannst du das Paket herunterladen und das Spiel neu starten. Vor dem Austausch prüft es die SHA-256-Prüfsumme. Rekorde, Abstimmungen und Einstellungen bleiben im lokalen Spielstand.

## Drei Strecken

| Strecke | Distanz und Belag | Was dich erwartet |
| --- | --- | --- |
| **Schotterpiste** | 3 Runden · Schotter und Asphalt | Kuppen, Waldpassagen und schnelle Richtungswechsel. Eine Runde zählt, wenn du alle Checkpoints in der richtigen Reihenfolge passiert hast. |
| **Maryhill Loops** · Washington | 2,75 km · Asphalt · 135 m Anstieg | Ein kurzer Sprint auf dem oberen Teil der historischen Loops Road. Die engen Kehren liegen im offenen Grasland über dem Columbia River. |
| **Pikes Peak · Klassik** · Colorado | 19,68 km · Schotter · 1.433 m Anstieg | Vom Fahrerlager durch den Bergwald bis ins offene Granitgelände. Die kartierte Passstraße trägt im Spiel den Schotterbelag der klassischen Bergprüfung. |

| Maryhill vor dem Start | Pikes Peak oberhalb der Baumgrenze |
| --- | --- |
| [![Streckenauswahl für Maryhill mit Karte, Luftbild und Höhenprofil von 266 bis 401 Metern.](docs/spielbilder/maryhill.jpg)](docs/spielbilder/maryhill.jpg) | [![Blick über das Heck des Gruppe-B-Wagens auf die ansteigende Schotterstraße und den kahlen Berghang am Pikes Peak.](docs/spielbilder/pikes-peak.jpg)](docs/spielbilder/pikes-peak.jpg) |

Die Mittellinien und Höhenprofile der Bergprüfungen beruhen auf öffentlichen US-Geodaten. Wie aus Straßenverlauf, Höhenraster und Luftbild eine fahrbare Prüfung wird, zeigt die [Anleitung zum Streckenbau](docs/streckenbau.md).

## Zwei Autos, zwei Fahrstile

Der **Gruppe-B-Wagen** bringt mit seinem 2,1-Liter-Fünfzylinder-Turbo rund 350 kW über alle vier Räder auf die Straße. Am Kurvenausgang schiebt die Hinterachse mit. Beim **Kompakt 16V** teilen sich die Vorderräder die Arbeit beim Lenken und Beschleunigen. Gibst du in einer engen Kehre früh Gas, kann das entlastete innere Rad durchdrehen. Auch akustisch unterscheiden sich der Turbo und der 1,6-Liter-Sauger. [Beide Motoren anhören](docs/motorklang.md)

![Der rote Kompakt 16V beschleunigt auf dem Waldkurs an Zuschauern vorbei. Im Bild stehen Rundenzeit, Gang, Tempo und Minikarte.](docs/spielbilder/schotterpiste.jpg)

Jedes Rad tastet Höhe, Neigung und Belag einzeln ab. Ziehen die linken Räder beim Bremsen auf das lose Bankett, kann sich der Wagen eindrehen. An einer Kuppe kann er ganz abheben. Ein versetzter Treffer staucht die getroffene Karosseriezone und kann Spur, Bremswirkung oder Motorleistung verändern. **R** setzt dich mit dem vorhandenen Schaden zum letzten Checkpoint zurück. Ein neues Rennen beginnt mit repariertem Auto. [Karosserien vor und nach einem Aufprall](docs/aufprallvergleich.webp)

## In der Garage

Auf der Scherenhebebühne kannst du Federn, Dämpfer, Spur, Bremsbalance und Antrieb abstimmen. **Übernehmen** speichert das Setup für das gewählte Auto. Auf dem **Leistungsprüfstand** misst du anschließend, was bei Volllast an den Rollen ankommt. Die Kurven zeigen Leistung und Drehmoment **an der Rolle** über der Motordrehzahl. Beim nächsten Lauf bleibt die vorige Messung zum Vergleich sichtbar. [Abstimmparameter und Messverfahren](docs/fahrzeugabstimmung.md)

![Gruppe-B-Wagen auf dem Rollenprüfstand in der Werkstatt. Links zeigt das Spiel die Leistungs- und Drehmomentkurven eines abgeschlossenen Laufs im vierten Gang.](docs/spielbilder/rollenpruefstand.jpg)

## Steuerung

| Aktion | Tastatur | Gamepad |
| --- | --- | --- |
| Gas / Bremse und Rückwärtsgang | W / S oder ↑ / ↓ | Rechter / linker Trigger |
| Lenken | A / D oder ← / → | Linker Stick |
| Handbremse | Leertaste | A / ✕ |
| Herunter- / hochschalten (manuell) | Q / E | Linke / rechte Schultertaste |
| Kamera wechseln / zurückschauen | C / V halten | Steuerkreuz ← oder → / ↓ halten |
| Zum letzten Checkpoint | R | Y / △ |
| Pause | P oder Esc | Start / Options |
| Ton ein- oder ausschalten | M | Back / Share |

In der Garage wechselst du mit **← →** das Auto. Ziehe mit der Maus, um es von allen Seiten zu betrachten. Unter **Einstellungen** findest du die vier Reiter **Gameplay**, **Grafik**, **Sound** und **Eingabe**. Dort kannst du unter anderem die Lenkhilfe abschalten, den Geist einblenden, die Reichweite der detaillierten Bäume ändern oder deine Fahrtasten neu belegen.

## Mit Godot starten

Öffne `godot/project.godot` in **Godot 4.7.2** und drücke **F5**. Mit Godot im Suchpfad genügen diese Befehle.

```sh
git clone https://github.com/turboturke/rallye-spiel.git
cd rallye-spiel
godot --path godot
```

Wer mitbauen möchte, findet die Ziele in der [Roadmap](ROADMAP.md) und den Ablauf im [Leitfaden für Mitwirkende](AGENTS.md). Die [technische Dokumentation](docs/technik.md) enthält Fahrzeugdaten, Modellannahmen, Grafikpipeline, Tests sowie die Schritte zum Erzeugen von Assets und Desktop-Paketen.

## Quellen und Lizenzen

Die Fahrzeugmodelle stehen unter [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Für das Spiel wurden die Dreieckszahlen reduziert, Räder und Lenkräder getrennt und Marken- und Sponsorenlogos entfernt. Die Gruppe-B-Lackierung wurde von Orange und Rot auf Gelb umgefärbt, Kennzeichen und Startnummern wurden ersetzt.

| Fahrzeug | Modell und Urheber |
| --- | --- |
| **Gruppe B** | *Audi Quattro Race Car* von [Nieve5677](https://sketchfab.com/iori308408) laut Modellmetadaten, als *Audi Sport Quattro S1 Group B* von [Mona x Supercars](https://sketchfab.com/Car2022) hochgeladen. [Originalmodell](https://sketchfab.com/3d-models/audi-quattro-race-car-2242b1502ab6476f8a7df89b2b09d715) · [Verwendete Fassung](https://sketchfab.com/3d-models/audi-sport-quattro-s1-group-b-2c3209a22a274cc389ce3b0c77caed6a) |
| **Kompakt 16V** | *Opel Corsa B 3door 1998* von [Nieve5677](https://sketchfab.com/niev). [Modell auf Sketchfab](https://sketchfab.com/3d-models/opel-corsa-b-3door-1998-e79106fd735340a8a295f381ce58e7c8) |

Straßendaten stammen vom US Census Bureau (TIGER/Line), Höhenraster vom USGS (3DEP), Orthofotos vom USDA (NAIP). Das Maryhill-Menübild und die Startkarte verwenden einen bearbeiteten NAIP-Ausschnitt. Das Pikes-Peak-Menübild verwendet eine verkleinerte Landsat-7-Aufnahme des NASA/GSFC Scientific Visualization Studio. Beide Bildvorlagen sind in den USA gemeinfrei. Werkstatt, Motorraum, Vegetation und Streckenmaterialien entstehen prozedural im Projekt. Die Screenshots oben zeigen das laufende Spiel. [NAIP-Daten](https://catalog.data.gov/dataset/national-agriculture-imagery-program-naip-imagery) · [NASA-Bildquelle](https://svs.gsfc.nasa.gov/2095/) · [NASA-Medienrichtlinien](https://www.nasa.gov/nasa-brand-center/images-and-media/)
