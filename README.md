# Rallye 3D – Schotterpiste

**[Rallye 3D 0.2.4 für macOS, Windows und Browser herunterladen](https://github.com/turboturke/rallye-spiel/releases/tag/v0.2.4)** · [Changelog](CHANGELOG.md) · [Steuerung](#steuerung) · [Mit Godot starten](#mit-godot-starten) · [Roadmap](ROADMAP.md)

![Der schwarze Futuro 2000 GLX zieht beim Drift durch die Schieferkehre eine breite Staubfahne hinter sich her.](docs/spielbilder/futuro-drift.jpg)

Vier Strecken, fünf Autos und eine Werkstatt, in der du von der Reifenwahl bis zum Motorwechsel selbst entscheidest. Fahre im Regen durch die Eifel, nimm die Serpentinen von Maryhill oder arbeite dich im Schnee auf den Pikes Peak hinauf.

## Neu in 0.2.4

Der **[Futuro 2000 GLX](#futuro-2000-glx)** bringt 4.000 PS auf alle vier Räder. Unter der Haube sitzt der NEBULA XR-4000, ein V12 mit vier Turboladern. [Hör dir das Hochlaufen der Turbinen an](docs/audio/nebula-xr-4000.m4a) oder öffne **Garage → Motorwechsel** und drücke **K**.

| [Unter der Haube](docs/spielbilder/futuro-motorwechsel.jpg) | [Im Windkanal bei 240 km/h](docs/spielbilder/futuro-windkanal.jpg) |
|---|---|
| ![Der NEBULA XR-4000 mit geöffneter Motorhaube und Leistungskurve](docs/spielbilder/futuro-motorwechsel.jpg) | ![Rauchbahnen über dem Futuro und Anzeige des Abtriebs an den vier Rädern](docs/spielbilder/futuro-windkanal.jpg) |
| **[Hinterachslenkung](docs/fahrzeugabstimmung.md#hinterachslenkung-im-futuro-2000-glx)** | **[Der Fahrer im Servicepark](docs/spielbilder/rennfahrer-garage.jpg)** |
| ![In der Achsgeometrie ist die Hinterachse auf vier Prozent Mitlenken eingestellt](docs/spielbilder/futuro-lenkung.jpg) | ![Der Fahrer geht an der Hebebühne und am Reifenregal vorbei](docs/spielbilder/rennfahrer-garage.jpg) |

- **[Werkstatt](#werkstatt-in-godot)** · Bau einen Motor mit 2 bis 16 Zylindern ein. Vergleiche seine Leistung auf dem Prüfstand, passe das Getriebe an und teste die Beschleunigung auf Asphalt und Schotter.
- **[Windkanal](#windkanal-und-fahrleistungen)** · Verändere Heckflügel, Splitter und Diffusor. Beobachte bei bis zu 400 km/h, wie sich der Abtrieb auf die Räder verteilt.
- **[Motorakustik](docs/motorklang.md)** · Zündfolge, Kurbelwelle und Aufladung bestimmen den Klang. Vergleiche zwei V8 mit Crossplane und Flatplane bei gleicher Drehzahl.
- **[Fahrer](#rennfahrer-im-s1-im-futuro-und-in-der-garage)** · Im S1 und im Futuro lenkt der Fahrer sichtbar mit. Im Menüfilm fährt er dein abgestimmtes Auto und passt die Bremspunkte an Leistung, Übersetzung und Grip an.

## Losfahren

**Im Browser spielen** · Das [Web-ZIP](https://github.com/turboturke/rallye-spiel/releases/download/v0.2.4/Rallye3D-0.2.4-web.zip) vollständig entpacken. Im entpackten Ordner mit Python 3 einen lokalen Webserver starten und [das Spiel öffnen](http://127.0.0.1:8000/). Unter Windows kannst du `python3` durch `py` ersetzen.

```sh
python3 -m http.server 8000 --bind 127.0.0.1
```

Der Browser benötigt WebGL 2 und WebAssembly. Das Spiel läuft über den lokalen Server auch ohne Internet. Ein Doppelklick auf `index.html` reicht nicht aus. Spielstände liegen im Browserprofil und sind an die Webadresse gebunden.

**Desktop bereits installiert?** Öffne im Hauptmenü **Updates**. Alternativ kannst du die neue Version direkt herunterladen. Die gespeicherten Rekorde, Abstimmungen und Einstellungen bleiben erhalten.

1. Lade das ZIP für dein System aus den [GitHub Releases](https://github.com/turboturke/rallye-spiel/releases/latest) und entpacke es in einen beschreibbaren Ordner.
2. Starte unter **Windows x64** die Datei `Rallye3D.exe`, auf dem **Mac mit Apple Silicon oder Intel** die App `Rallye3D.app`.
3. Bestätige die Strecke in der **Streckenauswahl** mit Enter oder per Klick. Stelle Tageszeit, Wetter und bei Rundkursen 1 bis 99 Runden ein. Wähle **Rennen starten**. **Fahren** startet später direkt die zuletzt gewählte Strecke. Das Auto wechselst du in der **Garage**.

Version 0.2.4 ist auf dem Mac ad hoc signiert und ohne Apple-Notarisierung veröffentlicht. Falls macOS deshalb den ersten Start des offiziellen Downloads blockiert, findest du nach dem Öffnungsversuch unter **Systemeinstellungen → Datenschutz & Sicherheit** die Freigabe **Dennoch öffnen**. Der Windows-Ausgabe fehlt ebenfalls eine Herausgebersignatur. [Apples Anleitung zum ersten Start](https://support.apple.com/de-de/102445)

Zum Spielen brauchst du keine Internetverbindung. Unter **Updates** prüft das Spiel auf Wunsch die stabilen GitHub-Releases. Bei einem Treffer kannst du das Paket herunterladen und das Spiel neu starten. Vor dem Austausch prüft es die SHA-256-Prüfsumme. Rekorde, Abstimmungen und Einstellungen bleiben im lokalen Spielstand.

Der [Schriftzug](godot/menu/rallye.svg) und die [Menüsymbole](godot/menu/main_navigation.gd) sind Eigenarbeiten des Rallye-3D-Projekts unter der Lizenz des Projektcodes.

## Vier Strecken

| Strecke | Distanz und Belag | Was dich erwartet |
| --- | --- | --- |
| **Schotterpiste** | 1–99 Runden · Schotter und Asphalt | Kuppen, Waldpassagen und schnelle Richtungswechsel. Eine Runde zählt, wenn du alle Checkpoints in der richtigen Reihenfolge passiert hast. |
| **Maryhill Loops** · Washington | 2,75 km · Asphalt · 135 m Anstieg | Ein kurzer Sprint auf dem oberen Teil der historischen Loops Road. Die engen Kehren liegen im offenen Grasland über dem Columbia River. |
| **Pikes Peak · Klassik** · Colorado | 19,68 km · Schotter · 1.433 m Anstieg | Vom Fahrerlager durch den Bergwald bis ins offene Granitgelände. Die kartierte Passstraße trägt im Spiel den Schotterbelag der klassischen Bergprüfung. |
| **Eifel · Mühlenbach** · Deutschland | 5,20 km je Runde · Schotter und Asphalt | Über die Feldkuppe ins Dorf, an der Kapelle rechts und nach der Ortsausfahrt wieder auf Schotter durch den Mischwald. Die Südschleife führt zurück zum Start. |

| Maryhill vor dem Start | Pikes Peak oberhalb der Baumgrenze |
| --- | --- |
| [![Streckenauswahl für Maryhill mit Karte, Luftbild und Höhenprofil von 266 bis 401 Metern.](docs/spielbilder/maryhill.jpg)](docs/spielbilder/maryhill.jpg) | [![Blick über das Heck des WRC 27 auf die ansteigende Schotterstraße und den kahlen Berghang am Pikes Peak.](docs/spielbilder/pikes-peak.jpg)](docs/spielbilder/pikes-peak.jpg) |

Die Mittellinien und Höhenprofile der Bergprüfungen beruhen auf öffentlichen US-Geodaten. Wie aus Straßenverlauf, Höhenraster und Luftbild eine fahrbare Prüfung wird, zeigt die [Anleitung zum Streckenbau](docs/streckenbau.md).

### Eifel-Rundkurs bei Mühlenbach

Der neue Rundkurs ist ein eigener Entwurf. Auf dem Feldweg zwischen den Äckern hast du Platz für einen weiten Drift. Am Ortsschild wechselt der Belag auf Asphalt. Achte vor der Kapelle auf den Bordstein und halte beim Herausbeschleunigen Abstand zu den Schildern. Ein leichter Treffer knickt sie um, bei hohem Tempo fliegen sie über den Wagen.

| Feldweg vor Mühlenbach | Ortseingang | An der Kapelle | Mischwald |
| --- | --- | --- | --- |
| [![Schotterweg zwischen Getreidefeld und Rundballen.](docs/spielbilder/eifel-feldweg.jpg)](docs/spielbilder/eifel-feldweg.jpg) | [![Gelbe Ortstafel am Wechsel auf Asphalt.](docs/spielbilder/eifel-ort.jpg)](docs/spielbilder/eifel-ort.jpg) | [![Gepflasterte Bürgersteige und Richtungstafeln im Dorf.](docs/spielbilder/eifel-dorf.jpg)](docs/spielbilder/eifel-dorf.jpg) | [![Schotter im Mischwald der Eifel.](docs/spielbilder/eifel-wald.jpg)](docs/spielbilder/eifel-wald.jpg) |

| Treffer am Ortseingang | Die Kirchenkurve im Winter |
| --- | --- |
| [![Die gelbe Ortstafel fliegt mit beiden Pfosten über den Gruppe-B-Wagen.](docs/spielbilder/eifel-ortsschild.jpg)](docs/spielbilder/eifel-ortsschild.jpg) | [![Reifenspuren führen auf der verschneiten Dorfstraße an der Kapelle vorbei.](docs/spielbilder/eifel-winter.jpg)](docs/spielbilder/eifel-winter.jpg) |

### Vom Start bis ins Ziel

Mit **Enter** wählst du die Strecke aus. Jetzt kannst du Wetter und Tageszeit ändern und auf beiden Rundkursen unter **Distanz** zwischen 1 und 99 Runden wählen. Erst **Rennen starten** bringt dich an die Startlinie unter dem neuen Banner.

| Zwei Runden durch die Eifel | Start zwischen Getreidefeldern |
| --- | --- |
| [![Streckenauswahl mit Karte, Höhenprofil und eingestellter Distanz von zwei Runden.](docs/spielbilder/rennwahl.jpg)](docs/spielbilder/rennwahl.jpg) | [![Der Gruppe-B-Wagen wartet am rot-schwarzen Start- und Zielbogen.](docs/spielbilder/eifel-start.jpg)](docs/spielbilder/eifel-start.jpg) |

In beiden Verfolgeransichten und auf der Motorhaube zeigen die Instrumente Tempo, Gang und Drehzahl. Die Schaltleuchten und der rote Bereich passen sich dem jeweiligen Motor an. Im Cockpit bleibt die kompakte Anzeige.

Im Ziel hält der Wagen an. Die Auswertung zeigt Gesamtzeit, Rundenzeiten, Durchschnitts- und Höchsttempo. Mit ← und → blätterst du durch die Runden und Checkpoints. Jede Seite zeigt die Abschnittszeit und die Zeit seit Rundenstart. Der Schnitt ergibt sich aus dem gefahrenen Weg und der gesamten Rennzeit. Der Abstand bezieht sich auf die bisherige Bestzeit für Fahrzeug, Strecke, Wetter und Renndistanz. Die schnellste Runde und der Geist gelten für alle Rundenzahlen. Voreingestellt sind drei Runden.

| Tacho und Drehzahlmesser | Testfahrt mit hinterlegter Vergleichszeit |
| --- | --- |
| [![Analoge Instrumente in der Verfolgeransicht vor der Rechtskurve an der Kapelle.](docs/spielbilder/instrumente.jpg)](docs/spielbilder/instrumente.jpg) | [![Die Zieltafel zeigt zwei Runden, die einzelnen Zwischenzeiten und 4,233 Sekunden Vorsprung.](docs/spielbilder/auswertung.jpg)](docs/spielbilder/auswertung.jpg) |

## Publikum am Streckenrand

Auf der Schotterpiste stehen 457 Zuschauer. Einzelne wagen sich bis auf die Fahrbahn. Im Normalfall laufen sie zur Seite und springen bei Bedarf über das Absperrband. Bleiben bei einer plötzlichen Annäherung weniger als 0,77 Sekunden, können sie sich mit einem Hechtsprung aus deiner Fahrlinie retten. Sie fangen sich mit den Händen ab und kommen über die Knie wieder auf die Beine. Auch am Streckenrand reagieren sie auf einen ausschwenkenden Wagen. Wenn du wieder weit genug weg bist, kehren sie zu ihren Plätzen zurück.

In der Schieferkehre im Hauptmenü verfolgen acht Gruppen den Drift in Zeitlupe. [Zwölf weitere Zuschauer stehen direkt auf dem Schotter](docs/spielbilder/menue-zuschauer.jpg). Sie weichen dem Wagen aus und kehren nach der Vorbeifahrt zurück.

| Regenschirme am Streckenrand | Die Fahrbahn wird frei |
| --- | --- |
| [![Zuschauer in bunten Jacken halten blaue und grüne Regenschirme am Streckenrand.](docs/spielbilder/zuschauer.jpg)](docs/spielbilder/zuschauer.jpg) | [![Ein Zuschauer hechtet vor dem Gruppe-B-Wagen ins Gras.](docs/spielbilder/seitensprung.jpg)](docs/spielbilder/hechtsprung.webp) |

[Hechtsprung und Aufstehen in halber Geschwindigkeit ansehen](docs/spielbilder/hechtsprung.webp)

## Fahren bei Dämmerung

Öffne **Streckenauswahl → Tageszeit** und wechsle mit **← / →**, **Enter** oder einem Klick zwischen **Tag** und **Dämmerung**. Mit dem Gamepad funktionieren Steuerkreuz und Bestätigungstaste. Wähle anschließend **Rennen starten** oder gehe mit **Zurück** zum Menüfilm. Die Tageszeit gilt für alle vier Strecken und bleibt nach dem Neustart gespeichert.

| Wetter und Tageszeit kombinieren | Gruppe B in der Schieferkehre |
| --- | --- |
| [![Drei Runden in der Eifel bei Dämmerung und Regen.](docs/spielbilder/tageszeit.jpg)](docs/spielbilder/tageszeit.jpg) | [![Die Zusatzscheinwerfer des Gruppe-B-Wagens spiegeln sich in der Pfütze vor der Kurve.](docs/spielbilder/abenddrift.jpg)](docs/spielbilder/abenddrift.jpg) |

Alle fünf Autos schalten bei Dämmerung automatisch das Licht ein. Beim Anbremsen leuchten die Rücklichter heller. Am Ausgang einer Kurve siehst du, wie die Scheinwerfer dem Wagen folgen und die Schatten von Pfosten über die Strecke wandern. [Lichtverteilung und weitere Fahraufnahmen](docs/technik.md#abenddaemmerung)

## Fahren im Regen

Unter **Streckenauswahl → Wetter** wechselst du mit **← / →**, **Enter** oder einem Klick zwischen **Trocken**, **Regen** und **Schnee**. Die Auswahl bleibt gespeichert und lässt sich mit der Dämmerung kombinieren. Über **Zurück** siehst du das Wetter auch in der [Schieferkehre im Hauptmenü](docs/spielbilder/schieferkehre.jpg). Bestzeiten und Geister werden für alle drei Wetterlagen getrennt geführt.

| Schotterpiste | Maryhill Loops |
| --- | --- |
| [![Wasser und Schlamm spritzen zur Seite. Am Hang stehen Zuschauer unter Schirmen.](docs/spielbilder/regen-schotter.jpg)](docs/spielbilder/regen-schotter.jpg) | [![Zwei feine Gischtfahnen auf nassem Asphalt unter einer grauen Wolkendecke.](docs/spielbilder/regen-asphalt.jpg)](docs/spielbilder/regen-asphalt.jpg) |

Bremse vor schnellen Kurven früher. Wenn nur die linken Räder eine Pfütze durchfahren, können sie weniger Seitenkraft übertragen und werden stärker abgebremst. Auf weichem Schotter kostet dich der höhere Rollwiderstand zusätzlich Tempo. Mit **Grafik → Lichteffekte → Hoch** spiegelt die Fahrbahn in Forward+ auch sichtbare Fahrzeuge und Zuschauer. Außerhalb des Bilds bleibt die Himmelsreflexion. [So funktionieren die Spiegelungen in Godot](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html#screen-space-reflections-ssr)

### Wie sich der Wagen im Regen verändert

Auf Schotter werfen die Räder schwere Klumpen nach hinten. Ein heller Wasserfächer schießt zur Seite, wenn ein Rad durch eine Pfütze fährt. Auf nassem Asphalt zieht der Wagen eine feinere Gischt hinter sich her. Zum Vergleich dienten die Fotos von [Red Bull aus Wales](https://www.redbull.com/pt-pt/tudo-sobre-wrc-wales-rally-gb-2018) und [Toyota vom Rally Japan](https://toyotagazooracing.com/wrc/report/2023/13/gallery/). Im Spiel entstehen alle Effekte prozedural.

Die Radlast, das Tempo, der Schlupf und die Wassertiefe beeinflussen, wie viel Schmutz an jedem Rad haften bleibt. Der Lack verliert an Glanz, Spritzer ziehen sich von den Radkästen über Türen und Heck. Auch die Felgen werden schmutzig. **R** versetzt dich mit dem verschmutzten Auto zum Checkpoint. Ein neues Rennen beginnt mit einem sauberen Wagen.

| Ohne Schmutzschicht | Nach der Fahrt auf nassem Schotter |
| --- | --- |
| ![WRC 2017 mit sauberen Türen und Felgen](docs/spielbilder/sauber.jpg) | ![Schlammspritzer auf den Türen und rund um die Radkästen](docs/spielbilder/spritzschmutz.jpg) |

## Fahren im Schnee

Wähle eine Strecke und stelle **Wetter** auf **Schnee**. Auch in der Schieferkehre im Hauptmenü schneit es dann. Die dunkleren Rinnen zeigen die festgefahrene Linie. Wo der Schnee tiefer liegt, verzögert er den Wagen und die Räder schleudern mehr Pulver zur Seite. Bremse vor der Kurve und gib beim Herausbeschleunigen behutsam Gas.

| Pikes Peak im Pulverschnee | Die Schieferkehre bei Dämmerung |
| --- | --- |
| [![Der WRC zieht zwischen zwei Schneewällen eine Schneefahne hinter sich her.](docs/spielbilder/schnee-pikes-peak.jpg)](docs/spielbilder/schnee-pikes-peak.jpg) | [![Im Schneefall leuchten die Scheinwerfer die Kehre aus.](docs/spielbilder/schnee-abend.jpg)](docs/spielbilder/schnee-abend.jpg) |

Die verschneiten Zweige, Schneewälle und Pulverwolken orientieren sich an [Aufnahmen der Rallye Schweden bei der FIA](https://www.fia.com/news/wrc-swedens-winter-wonderland-next-wrc-stars). Die Reifen hinterlassen eigene Profilspuren mit erhöhten Rändern. Die Schneedecke bleibt während der Fahrt gleich tief. Die Wälle liegen auf dem weichen Bankett und sind keine festen Hindernisse.

### Wenn der Wagen einen Baum trifft

Bei Regen prasselt kurz Wasser aus der Krone auf den Wagen. Im Winter lösen sich Pulverschnee und schwere Schneeklumpen von den Ästen. Wie viel fällt, hängt von der Stärke des Stoßes und vom verbliebenen Schnee ab. Der getroffene Baum bleibt auch aus der Ferne und nach einem Checkpoint-Reset erkennbar. Beim Rennneustart sind die Äste wieder bedeckt.

| Schnee fällt aus der Krone | Derselbe Standort im Regen |
| --- | --- |
| ![Die getroffene Kiefer verliert Schnee.](docs/spielbilder/baum-schnee.jpg) | ![Ein kurzer Schauer aus der Kiefer im Regen.](docs/spielbilder/baum-regen.jpg) |

[Schneedecke vor dem Treffer](docs/spielbilder/baum-vorher.jpg) · [Die Kiefer nach dem Abschütteln](docs/spielbilder/baum-nachher.jpg)

## Steuerung

| Taste            | Aktion                          |
|------------------|---------------------------------|
| ↑ / W            | Gas                             |
| ↓ / S            | Bremsen / Rückwärts             |
| ← → / A D        | Lenken                          |
| Leertaste        | Handbremse (Drift)              |
| C                | Kamera wechseln (Verfolger, weit, Cockpit, Motorhaube) |
| V (halten)       | Nach hinten schauen (in jeder Kameraperspektive) |
| R                | Zurück zum letzten Checkpoint   |
| P / Esc          | Pause                           |
| M                | Ton an/aus                      |
| ← → oder A / D im Hauptmenü | Menüpunkt wählen |
| F1 im Hauptmenü | Steuerungshilfe ein- oder ausblenden |
| ↑ ↓ und Enter in Menüs | Menüpunkt wählen und bestätigen |
| ← → (in der Garage) | Auto wählen                  |
| Maus ziehen (in der Garage) | Um das Auto drehen     |
| Q / E  | Herunter- / Hochschalten (Einstellung „Schaltung: Manuell“) |

**Gamepad (Xbox- oder PlayStation-Belegung):**

| Gamepad | Aktion |
|---|---|
| Linker Stick | Lenken (stufenlos) |
| R2 / L2 (Pedale) | Gas / Bremse (stufenlos, auch gleichzeitig; L2 progressiv) |
| R1 / L1 (Schultertasten) | Hoch- / Herunterschalten (Einstellung „Schaltung: Manuell“) |
| A bzw. ✕ (unten) | Handbremse |
| Kreuz ← → | Kamera wechseln |
| Kreuz ↓ (halten) | Nach hinten schauen |
| Kreuz ↑ | Einstellungen (pausiert das Rennen) |
| Y bzw. △ (oben) | Zurück zum letzten Checkpoint |
| Start / Options | Pause |
| Back / Share | Ton an/aus |
| In Menüs | Kreuz oder Stick wählt, A bzw. ✕ bestätigt, B bzw. ○ zurück |
| Esc (in der Garage) | Eine Ebene zurück |
| Tab / Umschalt+Tab, Q / E oder LB / RB | Einstellungsreiter wechseln |
| ↑ ↓, ← →, Enter (in den Einstellungen) | Zeile wählen, Wert ändern, Auswahl bestätigen |

**Touch (nur Godot, Handy und Tablet):** Die Steuerung erscheint im Rennen auf Geräten mit Touchscreen bzw. nach der ersten Berührung.

| Touch | Aktion |
|---|---|
| Linke Bildhälfte: Finger auflegen und seitlich ziehen | Lenken (stufenlos) |
| GAS / BREMSE (rechts unten) | Gas / Bremse; ein Finger kann zwischen beiden rutschen |
| HAND | Handbremse |
| + / − | Schalten (Einstellung „Schaltung: Manuell“) |
| II · KAM · CP (rechts oben) | Pause · Kamera wechseln · Zurück zum Checkpoint |
| Menüs | Antippen; in der Garage zum Drehen über das Bild wischen |

## Beifahrer in Godot

Der Beifahrer sagt die Strecke an: Kurven mit Richtung und Schwierigkeit von **1** (eng, unter ca. 45 km/h) bis **6** (schnell), „Haarnadel“, „lang“, Kuppen und Sprünge sowie Wechsel auf Asphalt oder Schotter. Liegen zwei Stellen dicht hintereinander, verbindet er sie mit „in“, sonst nennt er den Abstand in Metern („Rechts 2, 60“). Er spricht so früh, dass bei jedem Tempo etwa drei Sekunden bleiben.

Der Aufschrieb entsteht beim Laden einer Strecke aus der Streckengeometrie, auf dem Rundkurs wie auf den Bergprüfungen (`godot/scripts/pacenotes.gd`): Kurvenradius aus den Stützpunkten, Kuppen aus der Krümmung des Höhenprofils mit derselben Abhebebedingung wie die Fahrphysik. Die Ansage erscheint oben im Bild und wird mit der Sprachausgabe des Betriebssystems gesprochen (deutsche Stimme nötig, offline, z. B. „Anna“ unter macOS). In den **Einstellungen** (Reiter **Gameplay**) unter **Beifahrer**: „Stimme und Text“, „Nur Text“ oder „Aus“. **M** schaltet auch die Stimme stumm.

## Wertungsprüfungen in Godot

**Maryhill Loops** führt auf 2,75 km Asphalt durch die engen Kehren der historischen Straße in Washington. **Pikes Peak · Klassik** verbindet auf 19,68 km den Start beim Fahrerlager mit dem Gipfel, auf Schotter und mit 1.433 m Höhenunterschied. Beide Prüfungen haben einen eigenen Start, ein Ziel und Zwischenzeiten. [Recherche, Datenquellen und Anleitung für weitere Strecken](docs/streckenbau.md)

Im Wald säumen Gräser und Unterholz die Piste. Auf den Maryhill Loops dominieren trockene Büschelgräser und niedrige Sträucher. Am Pikes Peak gehen die Fichtenbestände in alpine Matten und Granitschutt über. Die Farben der beiden Berghänge stammen aus NAIP-Orthofotos, die Fernsicht aus dem Höhenraster. [Vier Fahraussichten vor und nach der Überarbeitung](docs/landschaft-vergleich.jpg)

| Pikes Peak · Bergwald | Maryhill Loops · Grasland |
| --- | --- |
| [![Der WRC 27 fährt auf Schotter durch den lichten Bergwald am Pikes Peak.](docs/spielbilder/bergwald.jpg)](docs/spielbilder/bergwald.jpg) | [![Der weiß-gelbe Gruppe-B-Wagen vor einer Linkskurve im trockenen Grasland von Maryhill.](docs/spielbilder/maryhill-loops.jpg)](docs/spielbilder/maryhill-loops.jpg) |

[Wald und Wiesen im Vergleich zu Version 0.2.0](docs/spielbilder/wald-und-wiesen.jpg)

Die Zweigtexturen und die acht Fernansichten je Baumart sind Eigenarbeiten des Rallye-3D-Projekts unter denselben Lizenzbedingungen wie der Projektcode. Die [Zweige](tools/godot/bake_sprays.gd) und [Baumansichten](tools/godot/bake_forest_lod.gd) lassen sich [direkt in Godot erzeugen](docs/technik.md#wald-und-fernansichten).

Die fünf Zuschauermodelle samt Kleidung und Zubehör, die prozeduralen Regenschirme und die Wettereffekte in `godot/weather/` sind Eigenarbeiten des Rallye-3D-Projekts unter denselben Lizenzbedingungen wie der Projektcode. Der [Godot-Generator](tools/godot/bake_spectators.gd) erzeugt für jede Figur eine Nah- und eine Fernansicht. Das gemeinsame [Godot-Skelett](tools/godot/spectator_rig.gd) hat 15 Knochen. Der Generator speichert neun Bewegungsabläufe mit je 97 Posen in `fan_poses.res`. Der [Shader](godot/landscape/spectator.gdshader) interpoliert die Posen und gewichtet an den Gelenken jeweils zwei Knochen. Die Schritte richten sich nach dem zurückgelegten Weg. Mit `godot --headless --path godot --script ../tools/godot/bake_spectators.gd` lassen sich die Modelle neu erzeugen.

**Start- und Zielbögen** in `godot/stages/gantry.gd` sind prozedurale Eigenarbeiten des Rallye-3D-Projekts unter der Lizenz des Projektcodes. Als visuelle Orientierung dienten das [Startfoto der Osterrallye Zerf](https://presse.adac.de/regionalclubs/saarland/saarlaendische-adac-rallye-meisterschaft-2024-dennis-rostek-bei-der-osterrallye-nicht-zu-stoppen.html) und [Beispiele für Aluminiumtraversen im Veranstaltungsbau](https://taisei-pro.net/event.html?no=190). Die Konstruktion mit Schutzmanschetten, Fachwerk und gespannten Bannern hat eigene Farben und Grafiken.

**Eifel · Mühlenbach** ist ein fiktiver Rundkurs. Streckenverlauf und Geländehöhen, Getreidetextur, Verwitterungsmasken, Hofmodelle, Kapelle, Einfriedungen, Rundballen, Laternen, Ortstafeln, Verkehrszeichen und Materialien sind prozedurale Eigenarbeiten des Rallye-3D-Projekts unter denselben Lizenzbedingungen wie der Projektcode. Das Vorschaubild und die vier Fahraussichten stammen aus dem Spiel. Die [Bauanleitung](docs/streckenbau.md#eifel-rundkurs-bei-mühlenbach) beschreibt die Bildvorlagen, den Generator und die Übergänge zwischen Asphalt und Schotter.

Die Mittellinien und Geländemodelle der beiden US-Prüfungen beruhen auf öffentlichen US-Bundesdaten von Census (TIGER/Line), USDA (NAIP) und USGS (3DEP). Das Menübild von Maryhill ist ein bearbeiteter NAIP-Ausschnitt, das Pikes-Peak-Bild eine verkleinerte Landsat-7-Aufnahme von NASA/Goddard Space Flight Center Scientific Visualization Studio. Beide sind US-Bundeswerke (Public Domain in den USA). Die Streckenmaterialien und die Landschaftsausstattung entstehen prozedural. [NAIP-Daten und Nutzungsrechte](https://catalog.data.gov/dataset/national-agriculture-imagery-program-naip-imagery), [NASA-Bildquelle](https://svs.gsfc.nasa.gov/2095/), [NASA-Medienrichtlinien](https://www.nasa.gov/nasa-brand-center/images-and-media/)

## Grafikpipeline und Farbabstimmung

Auf allen Strecken und im Menüfilm verlieren entfernte Bäume und Hügel im Dunst an Kontrast. Wie weit du ins Tal sehen kannst, hängt vom Wetter und der Tageszeit ab. [Luftperspektive im Bildvergleich](docs/technik.md#luftperspektive)

Wenn die Fahrt ruckelt, wähle im Hauptmenü oder in der Rennpause **Einstellungen → Grafik → Grafikprofil → Leistung**. Das Profil **Ausgewogen** bietet mehr Details und glattere Kanten. **Hoch** entspricht der bisherigen Standardgrafik. Du kannst Grasdichte, Sichtweite, Schatten und weitere Effekte auch einzeln ändern. [Profile und gemessene Bildzeiten vergleichen](docs/technik.md#grafikprofile)

[![Im Grafikmenü ist das Profil Leistung mit 70 % 3D-Auflösung und 25 % Grasdichte ausgewählt.](docs/spielbilder/grafikprofile.jpg)](docs/spielbilder/grafikprofile.jpg)

Auf dem Desktop rendert Godot 4.7.2 mit Forward+. Temporale Kantenglättung (TAA) beruhigt feine Konturen während der Fahrt. SSAO betont den Kontakt zwischen Fahrzeug, Bühne und Boden. Screen-Space-Reflexionen ergänzen die Spiegelungen auf Lack und Metall. Bloom lässt helle Lichtquellen leicht überstrahlen. Auf der Strecke ergänzt dünner volumetrischer Nebel den Tiefennebel in der Ferne. Der Webexport und die Mobilkonfiguration nutzen Compatibility mit 2× MSAA. [Dieselben Kamerapositionen in beiden Renderern](docs/forward-plus.jpg)

Die LUT verstärkt vor allem gedeckte Farbtöne und erhöht den Mitteltonkontrast leicht. Grau bleibt neutral. Die Farbanpassung erfolgt nach dem Tonemapping der 3D-Szene. HUD und Menüs liegen darüber. Das RGB-Raster mit 33 × 33 × 33 Einträgen ist als verlustfreie Texture3D eingebunden und lässt sich mit `python tools/godot/bake_color_lut.py` (Pillow) neu erzeugen. [Vergleichsbilder aus dem Spiel](docs/farbabstimmung.jpg)

Das indirekte Werkstattlicht ist mit drei Lichtreflexionen vorberechnet. Boden, Decke, Wände und Bühnenbleche haben eigene UV2-Koordinaten für den Lichtatlas. Lichtproben entlang der Bühne beleuchten das Fahrzeug beim Wechsel. Direkte Beleuchtung und lokale Reflexionssonde bleiben dynamisch.

Nach einem Umbau erzeugt `godot --path godot --script ../tools/godot/bake_workshop_gi.gd` die temporäre Szene `res://workshop/gi_backszene.tscn`. Im Godot-Editor diese Szene öffnen, den Knoten **Raumlicht** auswählen und **Lightmaps backen** anklicken. Das Spiel lädt den aktualisierten Atlas aus `workshop/raumlicht.exr` und die Flächenzuordnung und Lichtproben aus `workshop/raumlicht.lmbake`. Beide Dateien gehören mit den Import-Einstellungen ins Repository.

## Werkstatt in Godot

In der Garage kannst du alle fünf Autos umbauen. Öffne **Motorwechsel** für einen neuen Motor oder wähle **Motorkennlinie**, wenn du den vorhandenen Motor abstimmen möchtest. Die Kamera fährt unter die geöffnete Haube. In der Vorschau siehst du sofort, wo Drehmoment und Leistung gegenüber dem Werkszustand steigen oder fallen.

| Motorwechsel im WRC 2017 | Gruppe B mit 5-Liter-V8 auf dem Prüfstand |
|---|---|
| [![V12 mit zwei Turbos und Kennlinien](docs/spielbilder/motorwechsel.jpg)](docs/spielbilder/motorwechsel.jpg) | [![Volllastlauf mit Motor- und Rollenwerten](docs/rollenpruefstand.jpg)](docs/rollenpruefstand.jpg) |

- **Motor** · 2 bis 16 Zylinder, 0,5 bis 10 Liter, Sauger oder 17 Aufladungsvarianten. Ladedruck, Nockenwelle, Zündung und Begrenzer wirken im Rennen.
- **Räder und Reifen** · Vier neue Felgendesigns, 15 bis 18 Zoll und sechs Reifenvarianten für wechselnde Bedingungen.
- **Dämpfer und Höhe** · Bei abgenommenem Rad siehst du Federbein und Bremse. Stelle Druck- und Zugstufe je Achse sowie die Fahrzeughöhe ein.

**Klangprobe** · Drücke beim Motorwechsel **K**, um den Entwurf zu hören. Beim V8 kannst du die Kurbelwelle umschalten. Vergleiche den [Crossplane-V8](docs/audio/v8-crossplane.m4a) mit dem [Flatplane-V8](docs/audio/v8-flatplane.m4a) oder höre den Unterschied zwischen [Roots-Kompressor](docs/audio/v8-roots.m4a) und [Turbo](docs/audio/v8-turbo.m4a). Alle Klangbänke, Ladergeräusche und Auspuffstöße sind prozedurale Eigenarbeiten des Rallye-3D-Projekts unter der Lizenz des Projektcodes. [Hörproben, Messverfahren und Quellen](docs/motorklang.md)

Ändere Werte mit **← / →**, dem Steuerkreuz oder **− / +**. Über **Zur Abstimmung** kombinierst du mehrere Änderungen. Einen Motorentwurf kannst du vor dem Speichern auf dem **Leistungsprüfstand** testen. **Übernehmen** speichert alle Änderungen für das gewählte Auto. [Bedienung, Kennlinien, Messwerte und Quellen](docs/fahrzeugabstimmung.md)

### Windkanal und Fahrleistungen

| Gruppe B bei 200 km/h | Beschleunigung auf Asphalt |
|---|---|
| [![Strömung und Abtrieb pro Rad](docs/spielbilder/windkanal.jpg)](docs/spielbilder/windkanal.jpg) | [![Geschwindigkeit und Motorleistung über die Zeit](docs/spielbilder/beschleunigung.jpg)](docs/spielbilder/beschleunigung.jpg) |

- **Windkanal** · Wähle 0 bis 400 km/h und ändere Heckflügel, Frontsplitter und Diffusor. Ziehe mit der Maus über das Bild, um die Strömung von der Seite oder von hinten zu betrachten. Die Werte in Newton zeigen die zusätzliche aerodynamische Last je Rad. Bei der Gruppe B wirken bei 200 km/h in Werkseinstellung vorn je 168 N und hinten je 599 N nach unten.
- **Getriebe und Traktion** · Ändere einzelne Gänge und die Achsübersetzung oder wähle **Automatisch auslegen** für die aktuelle Motorkennlinie. Die km/h neben dem Gang zeigen das rechnerische Tempo am Begrenzer. Die Traktionskontrolle ist ab Werk aus und hat zehn Eingriffsstufen.
- **Beschleunigungstest** · Vergleiche Vollgasfahrten auf Asphalt und Schotter. Direkt aus dem Getriebemenü kannst du auch einen ungespeicherten Entwurf messen. Für eine Kombination aus Aero- und Getriebeänderungen führt **Zur Abstimmung** zum gemeinsamen Entwurf.

Das Spiel schätzt die Kräfte aus Staudruck und fahrzeugspezifischen Kennwerten. Die graue Landschaft und die GPU-Strömungsbahnen sind prozedurale Eigenarbeiten des Rallye-3D-Projekts unter der Lizenz des Projektcodes. [Annahmen, Grenzen und Messwerte](docs/fahrzeugabstimmung.md#windkanal-und-fahrleistungen)

**Messbeispiel im Spiel** · Beim Gruppe-B-Wagen hebt eine Einstellung von +30 mm den Schwerpunkt von 450 auf 480 mm. Ein- und Ausfederweg ändern sich von 115/105 auf 145/75 mm. Bei 0,15 m/s Ausfedergeschwindigkeit senken 125 % Zugstufe vorne die Radlast vorne rechts von 2.710 auf 2.584 N. Bei gleicher Einfedergeschwindigkeit senken 75 % Druckstufe hinten die Radlast hinten links von 2.989 auf 2.874 N. Der Abrollumfang bleibt bei Felgenwechseln gleich. Das Modell multipliziert die lokale Haftung zum Beispiel auf trockenem Asphalt mit 1,15 für Asphaltreifen und auf nassem Asphalt mit 1,20 für Regenreifen. Reproduzierbar mit [check_tuning.gd](tools/godot/check_tuning.gd).

Motorraum, Haubenmechanik, Federbein, Bremsanlage und Radsätze sind prozedurale Eigenarbeiten des Rallye-3D-Projekts unter der Lizenz des Projektcodes. Die Motorraumansicht nutzt die Geometrie aus dem Einstellungsmenü als Grundlage.

## Features

- Prozeduraler Mischwald aus Fichten, Kiefern und Birken. Wind bewegt die Wipfel und Zweige. Das Gras am Straßenrand biegt sich unter dem Auto und richtet sich danach wieder auf.
- 3D-Grafik mit Echtzeit-Schatten, Nebel und Bergpanorama
- Hügeliges Gelände mit Kuppen, über die das Auto springt
- Umfahrbare Leitpfosten und Verkehrsschilder
- Auf der Schotterpiste jubeln die Zuschauer an Start, Checkpoints und engen Kurven. Wer in deiner Fahrlinie steht, weicht aus. Richtungstafeln, Strohballen und Pavillons markieren die Zuschauerplätze.
- Rallyeauto mit lenkenden, drehenden Rädern, das in Kurven wankt und beim Bremsen nickt
- Geisterauto: Ein durchsichtiges Auto fährt die eigene Bestrunde mit dem gewählten Auto nach (auch auf der Minikarte); jede schnellere Runde ersetzt es. Abschaltbar in den Einstellungen
- Auskuppeln beim Bremsen (Einstellungen, Gameplay): An (Standard) wie bisher, blockierende Räder lassen den Motor in den Leerlauf fallen. Aus: Bei Bremse oder Handbremse bleibt die Drehzahl beim Tempo des Wagens, mit Gas dreht der Motor bis zur Schaltdrehzahl hoch und schiebt über die schleifende Kupplung mit (`Car.holding_revs`)
- Bremstrigger · Kennlinie (Einstellungen, Eingabe): Der linke Trigger bremst standardmäßig progressiv (Triggerweg²), halb gedrückt also mit einem Viertel der Bremskraft. So kannst du bis in die Kurve hinein dosiert weiterbremsen und schon Gas geben (Trailbraking). Gemessen ab 100 km/h blockieren die Räder bei Gruppe B, WRC und WRC 27 ab 79 % Triggerweg auf Asphalt und 70 % auf Schotter, beim Kompakt 16V ab 84 / 73 %, beim Futuro 2000 GLX ab 82 / 73 %. Linear (wie bisher, Blockieren ab 49–70 %) und „Stark progressiv“ (Triggerweg³) sind wählbar. Tastatur und Touch bremsen unverändert
- Schadensmodell (Einstellungen, Gameplay): Aus: Zusammenstöße prallen weiter ab, verformen aber nichts und schwächen weder Spur, Bremsen noch Motor; harte Landungen nutzen die Reifen nicht ab. Beim Ausschalten wird vorhandener Schaden repariert
- Hauptmenü mit Fahren, Garage, Einstellungen, Streckenauswahl und Beenden. Im Desktop-Paket kannst du zusätzlich nach Updates suchen.
- Fünf Fahrzeuge in der Garage. Der Kompakt 16V hat Frontantrieb. Der Gruppe-B-Wagen, beide WRC und der Futuro 2000 GLX haben Allradantrieb.
- Realistische Fahrphysik mit vier Rädern, Federung und Reifenschlupf (siehe unten)
- Der Gruppe-B-Wagen fährt in Weiß, Gelb und Grau. Beim WRC 2017 und WRC 27 kannst du die Lackierung in der Garage wechseln.
- Vier Untergründe mit unterschiedlicher Haftung. Auf Schotter liegen lose Steine zwischen den verdichteten Radspuren. Asphalt zeigt feine Körnung und abgeriebene Markierungen, am Bankett geht der Splitt in Gras über.
- Die prozeduralen Pistentexturen verwenden ein gemeinsames Höhenfeld für Relief und Tangentenraum-Normalen. Godot nutzt zusätzlich die Höhe für Parallax-Mapping auf Schotter, Bankett und Asphalt. Eine Rauheitskarte bestimmt, wie die einzelnen Stellen Licht reflektieren.
- Reifenspuren und bodennahe Staubwolken, die sich gegenseitig abschatten und weiche Schatten auf die Strecke werfen. Die räumliche Dichtetextur wird mit einem eigenen prozeduralen Generator gebacken. [Generator](tools/godot/bake_dust_cells.gd) · [Selbstverschattung](docs/spielbilder/staub-eigenverschattung.jpg) · [Staubschatten ein und aus](docs/spielbilder/staubschatten.jpg)
- Start-/Zielbogen, Checkpoint-Tore, Leitpfosten und Wald
- Vier Kameraperspektiven, darunter eine Cockpit-Ansicht (First Person) mit Armaturenbrett, mitdrehendem Lenkrad, Drehzahlmesser, Tacho und Überrollkäfig
- Runden- und Zwischenzeiten, Bestzeitvergleich, Falschfahr-Warnung und Minikarte
- Eigene Motorakustik für 2 bis 16 Zylinder mit individuellen Zündfolgen, Ladergeräuschen und Anti-Lag beim WRC 27. Lastwechsel und Schaltpausen folgen dem Antrieb, die Kameraperspektive verändert die Mischung aus Auspuff und Ansaugung. [Hörbeispiele, Recherche und Klangmodell](docs/motorklang.md)
- Getrennte Bestzeiten und Geister je Auto, Strecke und Wetter im lokalen Spielstand

## Fahrzeuge und Physik

Im Spiel tragen die Autos neutrale Namen, ohne Marken und Logos.

### Gruppe B (Vorbild: S1 E2, Gruppe B 1985)

| Wert | Im Spiel |
|---|---|
| Gewicht | 1090 kg + Fahrer |
| Motor | 2,1-l-Fünfzylinder-Turbo, ca. 350 kW (≈ 480 PS) bei 8000/min, ca. 480 Nm |
| Antrieb | Allrad (38 % vorne / 62 % hinten, Mittel- und Achsdifferentiale mit Sperre), 6 Gänge, automatisch geschaltet |
| Radstand | 2224 mm |
| 0–100 km/h | ca. 3,1 s auf Asphalt (Werksangabe), im Spiel ca. 3,5 s auf Asphalt und 4,2 s auf Schotter |
| Höchstgeschwindigkeit | ca. 215 km/h (Rallye-Übersetzung) |
| Bremsen | 5500 Nm gesamt, 74 % vorne; von 100 km/h ca. 44 m auf Asphalt (0,89 g) und 52 m auf Schotter (0,75 g) |

### Kompakt 16V (Vorbild: Corsa B GSi 16V, 1993–1994, mit Rallyefahrwerk)

| Wert | Im Spiel |
|---|---|
| Gewicht | 975 kg + Fahrer + Überrollkäfig (1085 kg) |
| Motor | 1,6-l-Vierzylinder-Sauger, 16 Ventile, 80 kW (109 PS) bei 6000/min, 150 Nm bei 3800/min |
| Antrieb | Frontantrieb, offenes Differential, 5 Gänge (Übersetzungen des Seriengetriebes), automatisch geschaltet |
| Radstand | 2443 mm, Länge 3,73 m, Breite 1,61 m |
| Fahrwerk | Rallyefahrwerk: straffere Federn und Dämpfer, ca. 30 mm höher, Schotterreifen 185/65 R14 |
| 0–100 km/h | Serie 9,5 s; im Spiel ca. 9,8 s auf Asphalt (schwerer durch Käfig) und 11 s auf Schotter |
| Höchstgeschwindigkeit | Serie 195 km/h, im Spiel ca. 194 km/h |
| Bremsen | 4000 Nm gesamt, 80 % vorne; von 100 km/h ca. 46 m auf Asphalt und 54 m auf Schotter |

Typisch Fronttriebler: Mit Gas schiebt er über die Vorderräder, beim Gaswegnehmen in der Kurve dreht das Heck leicht ein, und das kurveninnere Hinterrad wird in schnellen Kurven fast entlastet. Aus engen Kehren dreht das entlastete innere Vorderrad durch (offenes Differential).

Quellen der Seriendaten: [auto-data.net](https://www.auto-data.net/en/opel-corsa-b-1.6i-16v-gsi-109hp-2120), [ultimatespecs.com](https://www.ultimatespecs.com/car-specs/Opel/3339/Opel-Corsa-B-16-GSi-16v.html). Getriebe: Übersetzungen des F13 laut [gearboxlist.com](https://gearboxlist.com/opel/f13/) (Werte eines 1,4-l-Corsa, für den GSi nicht bestätigt).

### WRC 2017 (Vorbild: World Rally Car nach dem Reglement 2017–2021, z. B. Fiesta WRC)

| Wert | Im Spiel |
|---|---|
| Gewicht | 1190 kg Mindestgewicht + Fahrer (1270 kg) |
| Motor | 1,6-l-Vierzylinder-Turbo mit 36-mm-Luftmengenbegrenzer, ca. 280 kW (380 PS), 450 Nm |
| Antrieb | Allrad, mechanische Sperrdifferentiale vorne und hinten, Mitteldifferential mit Sperre, sequenzielles 6-Gang-Getriebe |
| Radstand | 2620 mm, Länge 4,30 m, Breite 1,87 m, Spur 1620 mm (Maße des Modells nach dem Rally1-Reglement ab 2027) |
| Fahrwerk | Schotterabstimmung mit 27 cm Federweg (15 cm Einfedern, 12 cm Ausfedern) und hoher Bodenfreiheit: Sprünge landet er weicher als die anderen Autos |
| 0–100 km/h | im Spiel ca. 3,6 s auf Asphalt und 4,2 s auf Schotter (die Reifenhaftung begrenzt) |
| Motorklang | eigenes Profil in `godot/audio/engines.json` (Zündfolge 1–3–4–2, gleich lange Krümmerrohre) |
| Höchstgeschwindigkeit | ca. 200 km/h (Schotter-Übersetzung) |
| Bremsen | 6000 Nm gesamt, 73 % vorne, Scheiben 300 mm (Schotter) |

Quellen: Wikipedia [„Ford Fiesta WRC“](https://en.wikipedia.org/wiki/Ford_Fiesta_WRC), [juwra.com](https://www.juwra.com/). Übersetzungen, Schwerpunkt, Fahrwerk und Reifen sind plausible Schätzungen.

### WRC 27 (Vorbild: Rally1-Wagen nach dem Reglement ab 2027)

| Wert | Im Spiel |
|---|---|
| Gewicht | 1230 kg Mindestgewicht ohne Besatzung + Fahrer (1310 kg), 55 % vorne |
| Motor | 1,6-l-Vierzylinder-Turbo (Rally2-Basis) mit 33-mm-Luftmengenbegrenzer, ca. 226 kW (307 PS) bei 5500/min, 450 Nm von 3500 bis 4500/min |
| Antrieb | Allrad ohne Mitteldifferential (Achsen starr verbunden), mechanische Sperrdifferentiale vorne und hinten, sequenzielles 5-Gang-Getriebe mit einer Übersetzung |
| Radstand | 2630 mm, Länge 4,10 m, Breite 1,875 m, Spur 1660 mm (Maße des Modells) |
| Fahrwerk | Doppelquerlenker, 30 cm Federweg (16,5 cm Einfedern, 13,5 cm Ausfedern), Schotterreifen 650 mm Durchmesser auf 15-Zoll-Felgen |
| 0–100 km/h | im Spiel ca. 4,2 s auf Asphalt und 4,7 s auf Schotter |
| Höchstgeschwindigkeit | ca. 189 km/h (Schotter-Übersetzung) |
| Bremsen | 6200 Nm gesamt, 72 % vorne, Scheiben 300 mm (Schotter); von 100 km/h ca. 44 m auf Asphalt und 52 m auf Schotter |
| Motorklang | eigenes Profil `wrc27` in `godot/audio/engines.json` |

Aus dem Reglement übernommen: Mindestgewicht 1230 kg ohne Besatzung, 33-mm-Begrenzer und etwa 4 kg je PS, fünf Gänge mit nur einer homologierten Übersetzung, Doppelquerlenker mit höchstens 300 mm Federweg, Fahrzeug 20 mm höher als die bisherigen Rally1-Wagen, kein Mitteldifferential. Die Fahrdaten des Wagens selbst sind noch nicht veröffentlicht. Geschätzt sind deshalb Drehmomentkurve und Drehzahlen (Rally2-Motor mit etwa 6 % mehr Luftmenge), Übersetzungen, Schwerpunkt, Trägheiten, Federn, Stabilisatoren, Dämpfung, Reifen, Bremsmoment, Luftwiderstand und Sperrwerte. Radstand und Spur kommen aus dem Modell; das Reglement nennt 2600 mm Radstand.

Quellen: [WRCWings: What the 2027 Technical Regulations tell us about the WRC27 cars](https://www.wrcwings.tech/2026/10/27/what-the-2027-technical-regulations-tell-us-about-the-wrc27-cars/) (Zusammenfassung von Anhang J, Artikel 262), [WRCWings: Details des 2027er Testwagens](https://www.wrcwings.tech/2026/11/11/2027-toyota-gr-yaris-rally1-details/), [Grande Prêmio](https://grandepremio.com/en/rally/fia-overhauls-wrc-for-2027-with-new-titles-cheaper-rally1-cars-and-more-power/), [RTR Sports: Rally1 cars](https://rtrsports.com/en/blog/rally1-cars-2025/), Wikipedia [„Group Rally1“](https://en.wikipedia.org/wiki/Group_Rally1).

### Futuro 2000 GLX

| Futuro 2000 GLX auf Schotter | NEBULA XR-4000 unter der geöffneten Haube |
|---|---|
| ![Keilförmige Karosserie in schwarzem Metallic mit pinken Leuchtstreifen und Turbinenfelgen](docs/spielbilder/futuro-field.jpg) | ![Beleuchteter V12 mit zwölf Ansaugkanälen und vier Turboladern](docs/spielbilder/futuro-nebula.jpg) |
| ![Fahrer hinter der getönten Seitenscheibe](docs/spielbilder/futuro-pilot.jpg) | ![Digitales Instrument für Geschwindigkeit, Gang und Drehzahl im Cockpit](docs/spielbilder/futuro-digital.jpg) |

Der Futuro ist ein fiktiver Kompaktwagen im Stil der Achtzigerjahre. Sein [Turbinenklang beim Beschleunigen und Schalten](docs/audio/nebula-xr-4000.m4a) kommt direkt aus dem Audiomixer des Spiels. Unter **Garage → Abstimmung → Achsgeometrie → Hinterachslenkung** wählst du in Zweierschritten zwischen 10 % Gegenlenken, Aus und 10 % Mitlenken. **Übernehmen** speichert die Einstellung für Rennen und Menüfilm. Ab Werk lenken die Hinterräder mit 4 % des vorderen Lenkwinkels mit.

| Werksabstimmung | Annahmen und Messwerte im Spiel |
|---|---|
| Motor | 9,6-l-V12 mit vier Turboladern, 4.000 PS (2.942 kW) bei 8.000 U/min, 3.840 Nm bei 6.900 U/min |
| Antrieb | Sechs Gänge, Allrad mit 42 % vorn und 58 % hinten, Traktionskontrolle 70 % |
| Fahrwerk | 1.490 kg, Radstand 2,42 m, Spur 1,52 m, Schwerpunkt 0,445 m hoch, Reifenradius 0,346 m |
| Federung | 49,4 kN/m vorn, 47,6 kN/m hinten, 98 mm Einfederweg und 88 mm Ausfederweg |
| 0–100 km/h | 3,25 s auf Asphalt und 3,80 s auf Schotter |
| Bremsweg ab 100 km/h | 43,5 m auf Asphalt und 51,7 m auf Schotter |
| Höchstgeschwindigkeit | 431,8 km/h bei einer simulierten Geradeausfahrt auf ebenem Asphalt |

Die technische Auslegung ist frei gewählt. Die Messwerte stammen aus `tools/godot/check_physics.gd` und `tools/godot/check_futuro.gd`. Der zweite Test prüft auch den Rundlauf der Räder, die Lenkreaktion und das Speichern der Abstimmung.

### Rechte an Futuro und Rennfahrer

Die beiden mit Meshy erstellten Modelle des Futuro 2000 GLX und des Rennfahrers sind eigene Werke des Projektmitwirkenden, der sie bereitgestellt hat. Er hat die Veröffentlichung im Rahmen von Rallye 3D 0.2.4 freigegeben. **Jede weitere Verwendung der beiden Modelle bedarf der vorherigen Zustimmung des Urhebers.** Das gilt auch für die bearbeiteten Spieldateien `godot/assets/futuro.scn` und `godot/assets/racing_driver.scn`. Die Lizenz des Projektcodes gilt für diese Modelle nicht.

### Rennfahrer im S1, im Futuro und in der Garage

| Am Steuer des Gruppe-B-Wagens | Beim Rundgang durch die Garage |
|---|---|
| ![Fahrer am Steuer des S1, durch das Seitenfenster gesehen](docs/spielbilder/rennfahrer-s1.jpg) | ![Fahrer auf dem Weg am Reifenregal vorbei](docs/spielbilder/rennfahrer-garage.jpg) |

Im Rennen und im Menüfilm bewegt der Fahrer die Arme mit dem Lenkeinschlag und dreht den Kopf in die Kurve. In der Cockpitansicht bleiben die Handschuhe sichtbar. In der Garage ist der Fahrersitz leer. Dort geht der Fahrer zwischen Hebebühne, Werkzeugwagen und Werkbank um das Auto herum.

Modell, Skelett, Texturen und Gehbewegung stammen aus der für das Projekt bereitgestellten Datei `Meshy_AI_racing_driver_rigged_20261214_animate.glb`. Die Sitzhaltung, die Armbewegungen und der Rundgang entstehen in `godot/scripts/racing_driver.gd`.

Das Spiel lädt die gepackte Szene `godot/assets/racing_driver.scn` mit verkleinerten Texturen. Für einen erneuten Import die Originaldatei lokal als `models/rennfahrer.glb` ablegen und `godot --headless --path godot --script ../tools/godot/import_driver.gd` ausführen.

### Fahrzeugmodelle

Die Vorlage für den Futuro ist die bereitgestellte Datei `Meshy_AI_retro_80s_scifi_hot_hatch_car_20261214_texture.glb`. Der Import glättet Türen, Haube und Dach, trennt die Scheiben aus der Außenhaut und erzeugt Radhäuser, Reifen, Turbinenfelgen und Innenraum neu. Das Spiel ergänzt Rauchglas, Metallic-Lack, Lichtbänder und den Motorraum. Zum Neubau die Quelle als `models/futuro.glb` ablegen und `godot --headless --path godot --script ../tools/godot/import_futuro.gd` ausführen. Für das Spiel genügen die gepackten Ressourcen.

Gruppe B und Kompakt 16V verwenden fertige 3D-Modelle. Die Originaldateien liegen nicht im Repository (siehe `.gitignore`), sondern in `models/`. Das WRC-Modell entsteht ohne Vorlage aus dem Blender-Generator `tools/wrc27/rally_car_wrc27.py` (fiktiver Dreitürer nach den Eckmaßen des Rally1-Reglements ab 2027: Länge 4,30 m, Breite 1,87 m, Radstand 2,62 m; eingeformte Verbreiterungen, Heckflügel, Innenraum mit Käfig, sichtbares Fahrwerk). Der Generator wurde vom Projekt bereitgestellt und steht unter derselben Lizenz wie der übrige Code. `tools/convert_wrc27.py` übernimmt ihn unverändert und bereitet ihn für das Spiel auf: ein Rad als Vorlage, das Lenkrad als eigenes Teil mit Drehpunkt und Lenkachse aus dem Generator, Lackfelder für die Lackierungen, Fahrer und Beifahrer auf den Schalensitzen, Kennzeichen- und Startnummernflächen statt der Platzhalter-Decals, Dreiecke von rund 280 000 auf 100 000 reduziert. Das Reserverad unter dem Kofferraumboden, die Kollisionshülle und die Radträger entfallen.

| Auto | Vorlage | Urheber | Lizenz |
|---|---|---|---|
| Gruppe B | [„Audi Sport Quattro S1 Group B“](https://sketchfab.com/3d-models/audi-sport-quattro-s1-group-b-2c3209a22a274cc389ce3b0c77caed6a) von [Mona x Supercars](https://sketchfab.com/Car2022) (`models/audi_quattro_race_car.glb`). Laut den Metadaten der Datei stammt das Modell ursprünglich aus [„Audi Quattro Race Car“](https://sketchfab.com/3d-models/audi-quattro-race-car-2242b1502ab6476f8a7df89b2b09d715) | [Nieve5677](https://sketchfab.com/iori308408) (Urheber laut Datei), hochgeladen von [Mona x Supercars](https://sketchfab.com/Car2022) | [CC BY 4.0](http://creativecommons.org/licenses/by/4.0/) |
| Kompakt 16V | [„Opel Corsa B 3door 1998“](https://sketchfab.com/3d-models/opel-corsa-b-3door-1998-e79106fd735340a8a295f381ce58e7c8) (`models/Opel_Corsa_(Mk2)_(B)_3door_1998.obj`) | [Nieve5677](https://sketchfab.com/niev) | [CC BY 4.0](http://creativecommons.org/licenses/by/4.0/) |

Änderungen für das Spiel (Pflichtangabe nach CC BY): Dreiecke stark reduziert, Räder und Lenkrad als eigene Teile, alle Marken- und Sponsorenlogos aus Textur und Geometrie entfernt, Lackierung des Gruppe-B-Autos von Orange und Rot auf Gelb umgefärbt, Kennzeichen und Startnummern ersetzt.

Im Spiel werden die fertigen Godot-Szenen `groupB.scn` und `compact.scn` geladen. Für einen Neuimport wandeln die Blender-Skripte in `tools/` die Vorlagen in Zwischendateien um (`js/model<Name>Data.js`). Farben, Kennzeichen (Kompakt: K XU 400) und Startnummern setzen `js/bodyGroupB.js` und `js/bodyCompact.js`. Neu erzeugen (Blender 4.x):

```
Blender -b --factory-startup -P tools/convert_groupb.py -- models/audi_quattro_race_car.glb js/modelGroupBData.js
Blender -b --factory-startup -P tools/convert_compact.py -- "models/Opel_Corsa_(Mk2)_(B)_3door_1998.obj" js/modelCompactData.js
Blender -b --factory-startup -P tools/convert_wrc27.py -- js/modelWrcData.js [vorschau.png]
```

Das Modell des WRC 27 entsteht aus dem Blender-Generator `tools/rally27/rally27.py` (Rally1-Wagen nach dem Reglement ab 2027 mit Bodykit, Heckflügel, Lichtleiste auf der Haube, Innenraum mit Käfig, Schalensitzen und Gurten; rund 61 000 Dreiecke, ohne Logos und Schriftzüge). Der Generator wurde vom Projekt bereitgestellt und steht unter derselben Lizenz wie der übrige Code; für das Repository wurden nur Markennamen aus Kommentaren und Objektnamen entfernt. `tools/convert_rally27.py` übernimmt ihn für das Spiel: ein Rad als Vorlage, das Lenkrad als eigenes Teil mit Drehpunkt und Lenkachse aus dem Generator, Fahrer und Beifahrer auf den Sitzen, Kennzeichen im Kennzeichenfeld vorne und auf der Heckklappe, Startnummern an den Türen. Die Tarnfolie erzeugt der Generator selbst (Zufallsdreiecke mit festem Startwert); sie liegt als Textur auf dem Lack. Lack und Innenverkleidung sind einseitig, damit von außen der Lack und von innen die schwarze Verkleidung zu sehen ist.

```
Blender -b --factory-startup -P tools/convert_rally27.py -- js/modelWrc27Data.js [vorschau.png]
```

Die Lackierungen des WRC 27 stehen unter `wrc27.liveries`: „Hellgrau“ (`texture: false`, die Folie ist ausgeblendet) und „Tarnfolie“ (`texture: true`).

Die Lackierungen des WRC stehen unter `wrc.liveries` in `godot/assets/vehicles.json`: Farbe je Lackfeld des Modells (`carpaint`, `livery1` bis `livery3`, `flare`). Godot färbt diese Materialien beim Wechsel um.

Die Godot-Modelle des WRC 2017 und WRC 27 erhalten in einem [zweiten Arbeitsschritt](tools/godot/refine_wrc.gd) eigene Leuchten, Kühlergitter, Karosseriefugen, Radhausverkleidungen, Radnaben und Anbauteile. Diese Ergänzungen und die prozedurale Wabentextur sind Eigenarbeiten des Rallye-3D-Projekts unter denselben Lizenzbedingungen wie der Projektcode. [Vorher und nachher aus vier Richtungen, Werkstattfotos und Bauanleitung](docs/wrc-modelle.md)

### Physikmodell

Alle fünf Fahrzeuge haben eigene Motor-, Reifen- und Fahrwerksdaten in [vehicles.json](godot/assets/vehicles.json). Die Fahrphysik läuft in GDScript.

Der **Gruppe-B-Wagen** bringt mit seinem 2,1-Liter-Fünfzylinder-Turbo rund 350 kW über alle vier Räder auf die Straße. Am Kurvenausgang schiebt die Hinterachse mit. Beim **Kompakt 16V** teilen sich die Vorderräder die Arbeit beim Lenken und Beschleunigen. Gibst du in einer engen Kehre früh Gas, kann das entlastete innere Rad durchdrehen. Auch akustisch unterscheiden sich der Turbo und der 1,6-Liter-Sauger. [Motoren anhören](docs/motorklang.md)

![Der rote Kompakt 16V beschleunigt auf dem Waldkurs an Zuschauern vorbei. Im Bild stehen Rundenzeit, Gang, Tempo und Minikarte.](docs/spielbilder/schotterpiste.jpg)

Jedes Rad tastet Höhe, Neigung und Belag einzeln ab. Ziehen die linken Räder beim Bremsen auf das lose Bankett, kann sich der Wagen eindrehen. An einer Kuppe kann er ganz abheben. Ein versetzter Treffer staucht die getroffene Karosseriezone und kann Spur, Bremswirkung oder Motorleistung verändern. **R** setzt dich mit dem vorhandenen Schaden zum letzten Checkpoint zurück. Ein neues Rennen beginnt mit repariertem Auto. [Karosserien vor und nach einem Aufprall](docs/aufprallvergleich.webp)

**Nässe im Reifenmodell.** Der Einfluss des Wasserfilms wächst mit dem Tempo, wie die [FHWA für nasse Fahrbahnen beschreibt](https://highways.fhwa.dot.gov/safety/speed-management/guidelines-use-variable-speed-limit-systems-wet-weather/chapter-2-driver). Für den wechselnden Grip auf aufgeweichten Waldwegen diente der [Reifenbericht zur Rally GB](https://press.pirelli.com/pirelli-scorpion-k-to-provide-grip-in-all-conditions-on-rally-gb/) als Orientierung.

Die Reifen und die Bodenmaterialien lesen dieselbe prozedurale Karte mit 54 m Kantenlänge. Die relative Wassertiefe reicht von 0 bis 1. Zwischen 6 und 32 m/s sinkt der Faktor für die kombinierte Längs- und Seitenhaftung auf nassem Asphalt von 0,86 auf 0,74. In der tiefsten Pfütze sinkt er von 0,80 auf 0,30. Auf nassem Schotter liegen die entsprechenden Bereiche bei 0,86 bis 0,79 und 0,75 bis 0,58. Das sind empirische Spielwerte. Die Karte bleibt während der Fahrt konstant. Wasserabfluss und die Strömung unter dem Reifen werden nicht simuliert.

**Schnee im Reifenmodell.** Dieselbe Karte beschreibt im Winter, wo mehr lockerer Schnee liegt. Für die Simulation nehmen wir auf festgefahrenem Schnee einen Reibwert von 0,50 über Asphalt und 0,54 über Schotter an. In den tiefsten Senken sinkt er um 0,085. Der zusätzliche Rollwiderstandsbeiwert steigt von 0,014 auf 0,044. Abseits der Fahrbahn gelten 0,35 für die Haftung und 0,074 für den zusätzlichen Rollwiderstand. Jeder Radkontakt wird einzeln ausgewertet. Das sind Spielannahmen für die vorhandenen Reifen ohne gesondertes Spikemodell.

| Vollbremsung im Spiel von 80 auf 5 km/h | Trocken | Regen | Schnee |
| --- | ---: | ---: | ---: |
| Asphalt | 28,53 m | 34,53 m | 51,41 m |
| Schotter | 33,81 m | 39,25 m | 46,76 m |

Messfahrt mit dem Gruppe-B-Wagen in Grundabstimmung auf ebener Fahrbahn, vierter Gang, 60 Physiktakte pro Sekunde. Reproduzierbar mit `godot --headless --path godot --script ../tools/godot/check_rain.gd`.

## Mit Godot starten

Öffne [godot/project.godot](godot/project.godot) in Godot 4.7.2 und starte das Projekt mit **F5**. Alternativ kannst du im Repository-Verzeichnis den folgenden Befehl ausführen.

```sh
godot --path godot
```

Beim ersten Öffnen importiert Godot die Spieldaten. Hinweise zur Mitarbeit und zu den Testfahrten findest du in [AGENTS.md](AGENTS.md).
