# Fahrzeugabstimmung in der Rallye-Werkstatt

## Umbauen und ausprobieren

Wähle in der Garage **Motorwechsel**. Mit **Nächstes Paket** schaltest du durch neun Vorschläge vom 0,5-Liter-Zweizylinder bis zum 10-Liter-V16. Du kannst jede Zylinderzahl von 2 bis 16 und jeden Hubraum zwischen 0,5 und 10,0 Litern in 0,1-Liter-Schritten kombinieren. **Umschalt + ← / →** springt um einen Liter. Die Paketwahl behält Aufladung und Feinabstimmung bei. Für einen Sauger wählst du ausdrücklich **Saugmotor**.

![Ein 6,5-Liter-V12 mit zwei Turbos im WRC 2017](spielbilder/motorwechsel.jpg)

Für einen ersten Vergleich nimm den Gruppe-B-Wagen und wähle **Motorkennlinie**. Teste den unveränderten Entwurf auf dem Prüfstand, starte den Volllastlauf und warte bis zum Ende. Gehe zurück und stelle die Einlassnockenwelle versuchsweise auf +10°. Die türkise Drehmomentkurve steigt unten und fällt oben. Starte den zweiten Lauf. Wechsle bei **Diagramm** zwischen Motor und Rolle. **Esc** führt zum Entwurf zurück.

Die blassen Linien im Editor zeigen die Werkskurven, auf dem Prüfstand den letzten vollständigen Lauf dieses Fahrzeugs. Gelb steht für Leistung in kW, Türkis für Drehmoment in Nm. Der Vergleich oben rechts bezieht sich auf die Spitzenwerte ab Werk. Die Drehzahlen beider Spitzen können sich unterscheiden.

Über **Zur Abstimmung** kannst du weitere Baugruppen im selben Entwurf bearbeiten. **Übernehmen** speichert alle Änderungen dieses Autos. **Verwerfen und zurück** entfernt den Entwurf. Für den Serienzustand wähle **Abstimmung → Werkswerte laden → Übernehmen**. Alte Spielstände verwenden die Werkswerte für fehlende Einstellungen. Rekorde werden weiterhin je Fahrzeug, Strecke und Bedingungen gewertet. Ein Umbau legt keine eigene Bestenliste an. Bestehende Geister behalten ihre aufgezeichnete Fahrt und tragen die aktuell gewählten Räder.

## Was die Motoreinstellungen bewirken

![Vorschau der Kennlinie eines 5-Liter-V8 im Vergleich zum Serienmotor](spielbilder/motorkennlinie.jpg)

| Einstellung | Bereich | Wirkung im Spiel |
|---|---|---|
| Ladedruck | 0 bis 2,5 bar Überdruck | Der Lader bestimmt, wie früh und wie lange dieser Druck zur Verfügung steht. Beim Sauger ist der Regler gesperrt. |
| Einlassnockenwelle | −10 bis +10° | Früheres Öffnen verlagert das Drehmoment in Richtung niedriger Drehzahlen, späteres in Richtung hoher Drehzahlen. |
| Zündwinkel | −6 bis +6° Versatz | Der günstigste Winkel hängt im Modell von Drehzahl und Ladedruck ab. Zu viel Vorzündung kostet ebenso Drehmoment wie zu wenig. |
| Drehzahlgrenze | −800 bis +800 1/min | Verändert Begrenzer, Anfahrdrehzahl und automatische Schaltpunkte. Ein längeres Drehzahlband kann vor einer Kurve einen Schaltvorgang sparen. |

Die Abstimmung orientiert sich an den Zusammenhängen zwischen [Ventilsteuerung und Zylinderfüllung](https://www.hpacademy.com/courses/efi-tuning-fundamentals/engine-management-system-tables-continuously-variable-valve-timing/) und dem [Zündwinkel für das maximale Drehmoment](https://www.hpacademy.com/courses/practical-standalone-tuning/step-8-steady-state-ignition-tuning-mbt-tuning-technique/). Die Zahlen und Druckverläufe sind Spielparameter. Sie eignen sich nicht für die Einstellung eines realen Motors.

### Aufladung

**Werk** behält das serienmäßige Aufladungsprinzip bei. Dazu kommen der Saugmotor und 17 Varianten mit Aufladung. Wechselt ein serienmäßiger Sauger auf einen Lader, setzt die Werkstatt zunächst 0,8 bar an.

| Prinzip | Auswahl | Unterschied beim Fahren |
|---|---|---|
| Abgasturbine | Abgasturbo, Twin-Scroll, VTG | Unterschiedlicher Drehzahlbereich für den Druckaufbau und unterschiedliche Verzögerung beim Gasgeben. [Garrett zu Verdichterkennfeldern](https://www.garrettmotion.com/de/turbocharger-technology/how-a-turbo-works/expert/) |
| Mehrere Turbos | Biturbo parallel oder sequenziell, zweistufig in Reihe, Tri- und Quad-Turbo | Parallele Lader teilen den Durchsatz. Bei gestaffeltem Betrieb setzen weitere Lader später ein. [BorgWarner zur zweistufigen Aufladung](https://www.borgwarner.com/docs/default-source/press-release-downloads/bw-00368_de_borgwarner_r2s_bi-vtg_turbocharger_bmw.pdf) |
| Mechanischer Antrieb | Roots-, Schrauben-, Radialkompressor, G-Lader | Wenig Verzögerung, dafür Antriebsarbeit. Beim Radialverdichter steigt der Druck besonders stark mit der Drehzahl. [Eaton TVS](https://automotive.eaton.com/gb/en-gb/products/engine-solutions/superchargers/TVS-technology-applications/tvs-performance-automotive.html) · [Rotrex C38R](https://www.rotrex.com/wp-content/uploads/2024/10/Rotrex-Technical-Datasheet-C38R-Rev2.5.pdf) |
| Kombiniert und elektrisch | Twincharger, Turbo mit E-Booster, E-Turbo, E-Kompressor | Ein mechanischer oder elektrischer Helfer überbrückt den langsamen Druckaufbau. Dem rein elektrischen Lader geht bei hohen Drehzahlen früher der Durchsatz aus. [BorgWarner zu elektrischer Aufladung](https://www.borgwarner.com/technologies/electric-boosting-technologies) |
| Druckwellen | Druckwellenlader | Direkte Druckübertragung durch Abgaspulse, im Spiel mit kräftiger Mitte und abnehmendem Druck oben. |

### Rechenmodell und Grenzen

Ohne Motoränderung bleibt die hinterlegte Drehmomentkurve erhalten. Beim Tuning des Serienmotors skaliert das Verhältnis von neuer und ursprünglicher Zylinderfüllung diese Kurve. Bei geändertem Hubraum oder geänderter Zylinderzahl erzeugt [power_unit.gd](../godot/workshop/power_unit.gd) in Schritten von 100 1/min eine neue Volllastkurve. Für den Viertakter gilt mit dem [effektiven Mitteldruck](https://x-engineer.org/mean-effective-pressure-mep/) in bar und dem Hubraum in Litern `M = p_me · V · 100 / (4π)`. Die [Leistung](https://x-engineer.org/power-vs-torque/) folgt aus `P [kW] = M [Nm] · n [1/min] · 2π / 60000`. Die Simulation interpoliert dazwischen und berücksichtigt beim Fahren den zeitlichen Druckaufbau.

Die Grundfüllung ist auf ungefähr 12 bar Mitteldruck beim Sauger ausgelegt. Der Einzelhubraum bestimmt über die angenommene Hublänge die Nenndrehzahl. Pro Liter Differenz zum Serienmotor rechnet das Modell mit 23 kg, pro Zylinder mit 4,5 kg. Motorträgheit, Motorbremse, Nick- und Gierträgheit ändern sich ebenfalls. Die statische Achslastverteilung bleibt gleich. Die Werkstatt erlaubt auch extreme Kombinationen ohne Bauraum- oder Reglementprüfung. Klopfen, thermische Grenzen, Kraftstoffqualität, elektrische Energiereserven und detaillierte Verdichterkennfelder werden vereinfacht oder ausgelassen.

Die Motorraumansicht steht stellvertretend für den Umbau. Bis sechs Zylinder zeigt sie eine Reihe, darüber zwei Bänke. Sie variiert Zündanschlüsse und Laderbaugruppen. Unter **Motorwechsel** und **Motorkennlinie** spielt **K** den Entwurf vor. Jede Zylinderzahl hat eine eigene Zündfolge. Beim V8 kannst du zusätzlich zwischen Crossplane und Flatplane wählen. [Hörvergleich und Messwerte](motorklang.md) Die Ansichten sind keine maßhaltigen Konstruktionszeichnungen.

### Räder, Höhe und Dämpfer

| Räder und Reifen | Dämpfer und Höhe |
|---|---|
| ![Bronzefarbene 18-Zoll-Felge auf einem Asphaltreifen](spielbilder/radsatz.jpg) | ![Freigestelltes Federbein, Bremsscheibe und Radnabe](spielbilder/federbein.jpg) |

Zur Serienfelge kommen vier Designs und Größen von 15 bis 18 Zoll. Die Radträgheit variiert je nach Ausführung. Größere Felgen lassen bei gleichem Abrollumfang weniger Reifenflanke und verringern im Modell den Schräglaufwinkel bei maximaler Seitenkraft. Die Auswahl der Reifen orientiert sich an [Michelins Rallye-Sortiment](https://www.michelinmotorsport.com/en/motorsport/browse-tyres/by-category/rally). Allround ist die bisherige Abstimmung. Schotter, Asphalt, Regen, Schnee und Schlamm verändern die Haftung je Kontaktpunkt. Bei Mischbelägen können die Räder unterschiedlich reagieren.

Die Kamera schwenkt beim Wechsel der Achse zum jeweiligen Federbein. Die Druckstufe bremst das Einfedern, die Zugstufe das Ausfedern. Beide sind vorne und hinten von 60 bis 150 % des aus Feder und Aufbaudämpfung berechneten Werts einstellbar. Die Höhe ist in 5-mm-Schritten von −30 bis +40 mm wählbar. Das Modell verschiebt die Ruhelage im vorhandenen Gesamtfederweg. Eine höhere Karosserie hat mehr Einfederweg und weniger Ausfederweg. Die Zusammenhänge orientieren sich an der [Öhlins-Anleitung für verstellbare Federbeine](https://ohlins.com/storage/D5DE4F08CD203D98DDE70D7254535CD2EC967D4FDEFB866B8F91CE702E1B7170/688dda9c8332466583dab2eb1982cee1/pdf/media/2b7eb76094ce4f78b698946141e1ff39/MI_MEV%20MX00.pdf).

## Hinterachslenkung im Futuro 2000 GLX

Öffne **Garage → Abstimmung → Achsgeometrie → Hinterachslenkung**. Ab Werk lenkt die Hinterachse mit 4 % des vorderen Lenkwinkels mit. Bei 20° vorn sind das 0,8° hinten, jeweils bezogen auf die Achsmitte. Die beiden Räder einer Achse erhalten leicht unterschiedliche Winkel, damit sie um denselben Kurvenmittelpunkt rollen. Die Vorspur lässt sich davon unabhängig einstellen.

Mit **←** kommst du über **Aus** bis zu **10 % Gegenlenken** für engere Kurven. Mit **→** erreichst du bis zu **10 % Mitlenken** für ruhigere Richtungswechsel. Bestätige mit **Übernehmen**. Der Menüfahrer verwendet anschließend dieselbe Einstellung.

## Vergleichsmessungen im Spiel

Gruppe B mit Werksgetriebe und Allroundreifen. Die letzte Spalte stammt aus einer separaten Fahrt aus dem Stand mit Vollgas auf ebenem trockenem Asphalt. Die Traktion begrenzt, wie viel der Mehrleistung der Wagen beim Start nutzen kann.

| Motor | Motorleistung | Motormoment | Rollenleistung | Tempo nach 5 s |
|---|---:|---:|---:|---:|
| R2, 0,5 l, Sauger | 37,4 kW | 49 Nm | 30,1 kW | 35,1 km/h |
| R5, 2,1 l, Werk | 351,9 kW | 480 Nm | 279,1 kW | 132,7 km/h |
| V16, 10,0 l, Quad-Turbo, 2,5 bar | 1.518,2 kW | 2.662 Nm | 1.108,2 kW | 144,7 km/h |

Reproduzierbar aus dem Projektverzeichnis mit `godot --headless --path godot --script ../tools/godot/check_tuning.gd`.

## Windkanal und Fahrleistungen

**Windkanal.** Der Schieberegler wählt ganze km/h, die Pfeile ändern das Tempo in 5-km/h-Schritten. Unter **Strömung** lassen sich Rauch und Linien zusammen oder einzeln anzeigen. Bei Windstille verschwinden beide. Blau steht für Abtrieb und Gelb für Auftrieb. VL, VR, HL und HR bezeichnen die vier Räder in Fahrtrichtung. Bei gerader Anströmung ist die Verteilung pro Achse symmetrisch. **Übernehmen** speichert alle Änderungen am Entwurf. Mit **Zur Abstimmung** kannst du weiterarbeiten oder verwerfen.

**Kräfte.** [Das Modell](../godot/workshop/aerodynamics.gd) multipliziert die wirksamen Flächen mit dem Staudruck `q = ½ ρ v²` bei 1,225 kg/m³ Luftdichte. Im Rennen bestimmt die vorwärts gerichtete Geschwindigkeitskomponente den Abtrieb. Der Widerstand folgt dem gesamten horizontalen Geschwindigkeitsvektor. Die Serienwerte für den Luftwiderstand enthalten die werksseitigen Anbauten bereits. Der Flügel ändert den Widerstand um den Unterschied zur Werkseinstellung. Der induzierte Anteil folgt [NASA Glenn, Induced Drag Coefficient](https://www1.grc.nasa.gov/beginners-guide-to-aeronautics/induced-drag-coefficient/) mit einem angenommenen Wirkungsgrad von 0,78.

Die [Fahrzeugdaten](../godot/assets/vehicles.json) enthalten geschätzte Abmessungen und Winkel. Die Modellgrenzen für beginnende Ablösung liegen bei 17° am Heckflügel und 11° am Diffusor. Der Splitter ragt bis zu 180 mm vor. Für die Hebelarme greifen die Kräfte 42 cm vor der Vorderachse, 27 cm hinter der Hinterachse sowie unter dem Fahrzeug zwischen Schwerpunkt und Hinterachse an. Die eingestellte Fahrhöhe beeinflusst Splitter und Unterboden. Die Werte sind Spielannahmen. Die Grafik behält das lackierte Fahrzeugmodell bei, die Einsteller ändern Kräfte und Strömung. Die beiden GPU-Bändergruppen folgen einer angenäherten Hüllkurve aus den gemessenen Fahrzeugprofilen. Die Bewegung läuft zur besseren Lesbarkeit verlangsamt. Wirbel, Rauch und Ablösung sind eine Visualisierung. Eine räumlich aufgelöste CFD-Berechnung, Seitenwind und Windschatten sind nicht enthalten.

Die Anzeige isoliert den aerodynamischen Anteil der Radlast. Im Rennen greifen die Kraft und ihr Nickmoment am gefederten Aufbau an. Beschleunigung, Federung, Bodenwellen und Kurvenfahrt verändern die tatsächlichen Radlasten zusätzlich. In der Luft bleibt die Reifenlast null.

**Getriebe.** Die automatische Auslegung sucht die Geschwindigkeit, bei der verfügbare Spitzenleistung am Rad und Fahrwiderstände auf trockenem Asphalt im Gleichgewicht liegen. Sie legt den höchsten Gang auf die Drehzahl dieser Leistung aus. Für den ersten Gang zählen auch Masse und maximales Drehmoment. Der Abstand der Gänge sinkt nach oben. Der vorletzte Gang muss rechtzeitig den Schaltpunkt erreichen. Das ist eine Auslegung für lange Geraden. Auf engen Prüfungen kann die kürzere Werksübersetzung günstiger sein. Nach einer Motoränderung lässt sich die Auslegung erneut auslösen. Umschalt vergrößert die Schrittweite der einzelnen Gänge von 0,01 auf 0,1. Die Reihenfolge bleibt auch an den Einstellgrenzen erhalten.

**Traktion.** Die Regelung wertet den höchsten positiven Antriebsschlupf der belasteten Antriebsräder aus und reduziert das Motormoment. Stufe 10 zielt auf 84 % des Schlupfs bei maximaler Längskraft. Im dreisekündigen Schotterstart der Gruppe B sank der gemittelte positive Schlupf der beiden linken Räder von 1,37 auf 0,09. Der Wagen erreichte dabei 74,2 statt 73,4 km/h.

**Beschleunigungstest.** Eine eigene Instanz des Rennwagens fährt mit Allroundreifen oder dem gewählten Reifensatz auf einer ebenen, trockenen Geraden mit Vollgas und Automatik. Die Simulation läuft im achtfachen Zeitraffer mit 240 Teilschritten je simulierter Sekunde. Die gelbe Kurve mittelt die Kurbelwellenleistung über 50 ms, die blaue zeigt das Tempo. Der Lauf endet nach einer Tempoänderung unter 0,15 km/h über fünf Sekunden oder spätestens nach 180 Sekunden. Ein Strich bedeutet, dass die Schwelle noch nicht erreicht wurde.

| Fahrzeug mit Allroundreifen | Werk, km/h | Automatisch ausgelegt, km/h |
|---|---:|---:|
| Gruppe B | 214,2 | 299,6 |
| Kompakt 16V | 193,5 | 193,4 |
| WRC 2017 | 200,2 | 264,3 |
| WRC 27 | 188,3 | 245,7 |

Die sehr hohen Geschwindigkeiten extremer Umbauten sind Extrapolationen. Das Modell enthält keine Festigkeitsgrenzen für Reifen und Antriebsstrang. Reproduzierbar mit `godot --headless --path godot --script ../tools/godot/check_wind_tunnel.gd` und `godot --headless --path godot --script ../tools/godot/check_physics.gd`.

## Vom Servicepark ins Spiel

Peugeot Sport liefert für den 208 Rally4 unterschiedliche Asphalt- und Schotterkits. Dazu gehören Federn, Stabilisatoren für beide Achsen und Räder. Das Werkstatthandbuch führt für die hinteren Stabilisatoren Steifigkeiten in Nm/rad auf. Im Spiel werden deshalb die Radfederrate in N/mm und die zusätzliche Wanksteifigkeit des Stabilisators in kNm/rad getrennt eingestellt. Die Ausgangswerte stammen aus den jeweiligen Spielfahrzeugen. [Peugeot Sport, technische Spezifikation](https://www.media.stellantis.com/em-en/peugeot-sport/press/100th-delivery-the-peugeot-208-rally4-an-ongoing-international-success) · [208 Rally4 User Guide, Abschnitt 8.2](https://www.manualslib.com/manual/2872833/Peugeot-208-Rally-4-2021.html)

| Baugruppe | Übliche Vorbereitung und Zweck | Umsetzung in der Werkstatt |
|---|---|---|
| Federung | Federn, Stabilisatoren und Fahrzeughöhe auf Belag, Bodenfreiheit und Lastwechsel abstimmen | Radfederrate und Wankstabilisator je Achse, gemeinsame Fahrzeughöhe |
| Dämpfer | Zug- und Druckstufe auf Aufbau- und Radbewegung abstimmen | Gemeinsames Dämpfungsmaß mit getrennter Druck- und Zugstufe pro Achse |
| Achsgeometrie | Spur und Sturz beeinflussen Einlenken, Seitenführung und Reifenbelastung | Spur je Achse in Grad je Rad, positive Werte bedeuten Vorspur |
| Bremsen | Bremsbalance an Haftung und dynamische Achslasten anpassen | Vorderachsanteil in Prozent, restliches Moment an der Hinterachse |
| Kraftübertragung | Übersetzung je nach Beschleunigungsbedarf und längster Geraden wählen. Differenziale bestimmen, wie viel Drehzahlausgleich möglich ist | Achsübersetzung und Sperrwirkung an den angetriebenen Achsen, beim Allradler zusätzlich zwischen den Achsen |
| Reifen | Druck, Mischung und Temperaturfenster auf Untergrund und erwartete Belastung abstimmen | Sechs Reifenvarianten, kombinierter Schlupf und lastabhängige Haftung. Temperatur, Druck und Sturzschub bleiben außen vor |

Welche Einstellungen bei einem echten Auto verfügbar sind, hängt von Hardware und Reglement ab. Beim virtuellen Kompaktwagen lässt sich die serienmäßig offene Vorderachse innerhalb des Spielmodells sperren. [Peugeot Rally Cup, Technisches Reglement](https://www.peugeotrallycupiberia.com/wp-content/uploads/2020/08/Regulamento-Tecnico-Peugeot-Rally-Cup-Iberica-2020-EN.pdf) · [iRacing, FIA Cross Car Manual](https://s100.iracing.com/wp-content/uploads/2026/01/FIA-Cross-Car-V1.pdf)

## Bedienung und Vergleich

iRacing empfiehlt, zuerst mit der Grundabstimmung zu fahren und jeweils nur einen Parameter zu verändern. Gran Turismo 7 organisiert Änderungen auf fahrzeugspezifischen Einstellungsseiten, die separat angewendet werden können. In Rallye 3D zeigt die Auswahl deshalb den Werkswert und die Wirkung des Parameters an. Änderungen bleiben bis **Übernehmen** ein Entwurf. **Werkswerte laden** lässt sich ebenso verwerfen. Jeder Wagen behält seine eigene Abstimmung über Spielstarts hinweg. [iRacing, Setup-Leitfaden](https://support.iracing.com/support/solutions/articles/31000168572-iracing-setup-a-beginner-s-guide-on-how-to-get-started) · [Gran Turismo 7, Fahrzeugeinstellungen](https://www.gran-turismo.com/de/gt7/manual/carsettings/02)

Für einen Vergleich zuerst mit der Werksübersetzung messen, dann die Achsübersetzung um zwei Schritte erhöhen, übernehmen und noch einmal messen. Die blassen Kurven zeigen den vorigen abgeschlossenen Lauf desselben Autos während dieser Spielsitzung. Der kürzere Antrieb erhöht das Rollenmoment und verkürzt den Hochlauf. Um Stabilisatoren oder Bremsbalance zu vergleichen, dieselbe Kurve oder Bremszone mit möglichst gleicher Eingangsgeschwindigkeit fahren.

## Physikalische Grundlagen

Hulme et al. untersuchen, wie Spieler Fahrzeugdynamik durch interaktive Fahrversuche lernen. Eines ihrer Beispiele variiert die Verteilung der Wanksteifigkeit zur Untersuchung des Eigenlenkverhaltens. Unser Vierradmodell berechnet die elastische Wanksteifigkeit jeder Achse aus Radfederrate, Spurweite und Stabilisator. Steifere Vorderfedern erhöhen bei gleichem Wankwinkel die Radlastdifferenz vorne. Die Lastempfindlichkeit der Reifen verbindet das mit der verfügbaren Seitenkraft. Die Vorspur dreht das lokale Koordinatensystem jedes Rades und geht damit in Längs- und Querschlupf ein. [Hulme et al., *Experiential Learning in Vehicle Dynamics Education via Motion Simulation and Interactive Gaming* (2009)](https://doi.org/10.1155/2009/952524)

Tremlett et al. vergleichen offene, gesperrte und geregelte Differenziale in Kurvenmanövern. Im Spiel arbeitet eine passive, drehzahlsensitive Sperre. Ihr Ausgleichsmoment wird durch den gewählten Anteil am anliegenden Antriebsmoment begrenzt. Die Einstellung ist ein dimensionsloser Modellparameter. Die Optimierung und die geregelten Differenziale der Publikation gehen über das Spielmodell hinaus. [Tremlett et al., *Optimal control of motorsport differentials* (2015)](https://doi.org/10.1080/00423114.2015.1093150)

## Was der Prüfstand misst

![Gruppe-B-Auto auf der Werkstattbühne mit abgeschlossenen Leistungskurven](rollenpruefstand.jpg)

Ein Volllastlauf beginnt 500 1/min über Leerlauf im vierten Gang bei aufgebautem Ladedruck und endet am Drehzahlbegrenzer. Eine eigene Instanz des Rennantriebs liefert das Moment einschließlich Getriebeverlusten. Die gekoppelten Rollen laufen mit der Umfangsgeschwindigkeit der Reifen. Das auf die Räder bezogene Trägheitsmoment beträgt

`J_eff = Σ J_Rad+Antrieb + J_Rollen · (r_Reifen / r_Rolle)²`.

Das Radmoment beschleunigt diese Trägheit in Schritten von 1/240 s. An den Rollen ergeben sich `M = J_Rollen · α_Rolle` und `P = M · ω_Rolle`. Das Diagramm zeigt wahlweise kW und Nm an den Rollen oder an der Kurbelwelle über der Motordrehzahl. Die Motorwerte stammen direkt aus dem simulierten Antrieb. Die beiden Spitzen können bei unterschiedlichen Drehzahlen liegen. Das feste Lastmodell verwendet 0,15 m Rollenradius und 29 kg·m² gemeinsame Rollen- und Schwungmassenträgheit. Es setzt schlupffreien Kontakt voraus und enthält keine Schleppleistungsmessung oder atmosphärische Korrektur zur Rückrechnung auf Motorleistung.

Auch bei realen Rollenprüfständen beeinflussen die eingestellte Last und die Drehzahlrampe den gemessenen Verlauf. Reproduzierbare Startbedingungen machen die Läufe innerhalb des Spiels vergleichbar. [*Influence of the Working Parameters of the Chassis Dynamometer on the Assessment of Tuning of Dual-Fuel Systems* (2022)](https://doi.org/10.3390/en15134869)
