# Motorakustik

In **Garage → Motorwechsel** kannst du den Entwurf über **Klangprobe** oder **K** hören. Das geht auch unter **Motorkennlinie**. Erst **Übernehmen** speichert den Umbau. Der Menüfilm bleibt stumm.

![Motorwechsel mit Crossplane-Kurbelwelle, Zündfolge und Klangprobe](spielbilder/zuendfolge.jpg)

## Hörvergleich aus dem Spiel

Beim [NEBULA XR-4000 im Futuro 2000 GLX](audio/nebula-xr-4000.m4a) hörst du neben der Zündfolge des V12 zwei leicht gegeneinander verstimmte Verdichterwellen und ein gefiltertes Strömungsgeräusch. Drehzahl und Ladedruck bestimmen die Tonhöhe. Wenn du das Gas wegnimmst, läuft die Turbine nach. Der Lautstärkeregler für die Aufladung erfasst auch diese Stimme. Die Schleife entsteht offline mit `godot --headless --path godot --script ../tools/godot/bake_nebula.gd`.

Wähle acht Zylinder, fünf Liter Hubraum und einen Saugmotor. Schalte zwischen **Crossplane** und **Flatplane** um. Achte beim gleichmäßig gehaltenen Gas auf das tiefe Pulsieren unter dem höheren Motorton. Wähle dann den Roots-Kompressor und vergleiche sein drehzahlgebundenes Singen mit dem Auslaufen des Turbos beim Lupfen.

| Vergleich | Aus dem Godot-Mixer aufgenommen |
|---|---|
| Gleicher V8, andere Kurbelwelle | [Crossplane](audio/v8-crossplane.m4a) · [Flatplane](audio/v8-flatplane.m4a) |
| Gleicher Crossplane-V8, andere Aufladung | [Sauger](audio/v8-crossplane.m4a) · [Roots](audio/v8-roots.m4a) · [Turbo](audio/v8-turbo.m4a) |
| Weitere Zündmuster | [R2](audio/r2.m4a) · [R5 Turbo](audio/r5-turbo.m4a) · [V10 Twincharger](audio/v10-twincharger.m4a) · [V12](audio/v12.m4a) · [V16 Quad-Turbo](audio/v16-quad.m4a) |
| Beschleunigung auf Schotter mit Automatik | [Gruppe B](audio/gruppe-b.m4a) · [Kompakt 16V](audio/kompakt-16v.m4a) · [WRC 2017](audio/wrc-2017.m4a) · [WRC 27](audio/wrc-27.m4a) |

Die neun Umbauproben verwenden denselben vorgegebenen Verlauf mit der Prüfstandsperspektive. Nach 1,35 Sekunden bei 3.000 U/min steigt die Drehzahl bis 6.000 U/min. Bei 3,86 Sekunden schließt die Drosselklappe. Bei den vier Fahrten bestimmt die Fahrzeugphysik Drehzahl, Last und Schaltzeitpunkte. Die Dateien sind AAC-Kopien der originalen Mischerausgabe ohne nachträgliche Pegelanpassung.

## Warum der V8 blubbert

Beide V8 zünden insgesamt alle 90° Kurbelwinkel. Der Unterschied entsteht beim Aufteilen auf die beiden Abgasstränge. Beim Crossplane-Motor liegen zwischen zwei Pulsen derselben Bank mal nur 90°, mal 270°. Damit trifft der nächste Impuls auf einen unterschiedlich stark abgeklungenen Druck im Sammler. Die [GM-Spezifikation des 5,7-Liter-V8](https://www.gm.com/content/dam/company/no_search/heritage-archive-docs/vehicle-information-kits/chevrolet-trucks/1983-Chevrolet-Truck.pdf#page=87) liefert die gewählte Zündfolge. Es gibt auch [andere Crossplane-Zündfolgen](https://poweredsolutions.gm.com/products/engines/l84-engine). Die [Abgasführung](https://www.caranddriver.com/features/a15107374/this-is-why-various-engine-types-sound-so-different-feature/) entscheidet mit darüber, wie stark die Pulsgruppen am Auspuff hörbar bleiben.

| Kurbelwinkel | 0° | 90° | 180° | 270° | 360° | 450° | 540° | 630° |
|---|---|---|---|---|---|---|---|---|
| Crossplane | 1 L | 8 R | 4 R | 3 L | 6 R | 5 L | 7 L | 2 R |
| Flatplane | 1 L | 6 R | 3 L | 8 R | 7 L | 4 R | 5 L | 2 R |

Beim Flatplane folgen die Pulse pro Bank gleichmäßig alle 180°. Beim Crossplane verstärken sich unter anderem die 1,5- und 2,5-fache Kurbelwellenfrequenz. Bei 3.000 U/min dreht die Kurbelwelle 50-mal pro Sekunde. Im unkomprimierten Monomittel der beiden Stereokanäle ergibt sich zwischen 0,48 und 1,28 Sekunden mit Hann-Fenster folgender Vergleich.

| Frequenz | Crossplane | Flatplane |
|---|---:|---:|
| 75 Hz | −25,6 dBFS | −45,7 dBFS |
| 125 Hz | −26,0 dBFS | −35,8 dBFS |
| 200 Hz, mittlere Zündfrequenz | −20,2 dBFS | −21,0 dBFS |

## Zündfolgen von zwei bis sechzehn Zylindern

Jeder Zylinder zündet beim Viertakter einmal pro 720°. Die mittlere Zündfrequenz in Hz beträgt Drehzahl in U/min mal Zylinderzahl geteilt durch 120. Welcher Ton am lautesten ist, hängt auch von den einzelnen Abständen und den Resonanzen ab. Der V16 erreicht bei 3.000 U/min 400 Zündungen pro Sekunde, der V8 200. Die vorherige Oktavierung des V16 entfällt.

Die [Profiltabelle](../godot/audio/engines.json) enthält für jede Zylinderzahl eine vollständige Reihenfolge. Die Buchstaben der Bankzuordnung beziehen sich auf die Zylindernummer, beginnend mit Zylinder 1. Die Nummerierung entspricht beim V8 ungeraden und geraden Nummern, bei den anderen V-Motoren jeweils fortlaufenden Nummern pro Bank. Ohne abweichendes Intervall verteilen sich die Zündungen gleichmäßig über den Zyklus.

- Der Zweizylinder hat eine 270°-Kurbelwelle und abwechselnd 270° und 450° Zündabstand. [Honda Technical Review](https://global.honda/jp/technical-review/PDF/010/Vol.10.pdf#page=53)
- Beim Fünfzylinder folgt die Zündung 1–2–4–5–3. Unterschiedliche Krümmerlängen färben den gemeinsamen Auslass. [Audi zum Fünfzylinder](https://www.audi-mediacenter.com/en/press-releases/25-tfsi-audis-most-powerful-series-five-cylinder-14229/download)
- R6 und V12 orientieren sich an den [Zündfolgen im BMW-Schulungshandbuch](https://bmwtechinfo.bmwgroup.com/tech_training_manual/ST501%20Engine%20Technology.pdf#page=41). Beim V10 wechseln wie beim [Audi R8 V10](https://www.audi-mediacenter.com/de/pressemitteilungen/hommage-an-zehn-jahre-v10-motorder-audi-r8-v10-decennium-11338/download#page=3) 54° und 90° ab.
- Die übrigen Profile sind Modellannahmen. Das gilt insbesondere für V7, V9, V11, V13, V14, V15 und V16. Bei ungerader Zylinderzahl hat die linke Bank einen Zylinder mehr. Die Profile sind keine Aussage zur mechanischen Auswuchtung oder Baubarkeit dieser Motoren.

## Abgleich mit realen Aufnahmen

Sieben fremde Aufnahmen dienten ausschließlich zur Spektralanalyse. Kein Ausschnitt daraus steckt im Spiel oder in den Hörbeispielen. Die Tabelle zeigt den medianen Anteil der Energie zwischen 50 und 300 Hz an der Gesamtenergie von 50 bis 9.000 Hz. Grundlage sind die lautesten 20 % aller vollständigen, nicht überlappenden 200-ms-Fenster im Monomittel. Die Messung erfolgt vor der AAC-Konvertierung.

| Referenzaufnahme | Anteil | Ähnliche Klangprobe im Spiel | Anteil |
|---|---:|---|---:|
| [Maserati GranTurismo S](https://commons.wikimedia.org/wiki/File:Maserati_GranTurismo_S_Exhaust.ogg) | 38 % | V8 Crossplane | 53 % |
| [Lexus GS F](https://commons.wikimedia.org/wiki/File:Lexus_GS_F_-_engine_and_exhaust_sound_(YouTube_AP2aZpKx2Fw).opus) | 38 % | V8 Crossplane | 53 % |
| [Dodge Challenger Hellcat](https://commons.wikimedia.org/wiki/File:Launching_sound_Challenger.ogg) | 75 % | V8 Roots | 49 % |
| [Jaguar F-Type R](https://commons.wikimedia.org/wiki/File:Jaguar_F-Type_R_-_engine_and_exhaust_sound_(YouTube_Z31qQ7ptmsA).opus) | 27 % | V8 Roots | 49 % |
| [Maserati Levante](https://commons.wikimedia.org/wiki/File:Maserati_Levante_-_engine_and_exhaust_sound_(YouTube_2MR1MRSSZ7A).opus) | 94 % | V8 Turbo | 49 % |
| [Audi RS3](https://commons.wikimedia.org/wiki/File:Audi_RS3_-_engine_and_exhaust_sound_(YouTube_uuEytKIzqeY).opus) | 77 % | R5 Turbo | 73 % |
| [Ferrari F12](https://commons.wikimedia.org/wiki/File:Ferrari_F12_berlinetta_-_engine_and_exhaust_sound_(YouTube_YGefdcd6d80).opus) | 79 % | V12 | 41 % |

Der bisherige V8-Sauger im Spiel kam beim gleichen Testverlauf auf rund 4 %. Das motivierte die stärkere tiefe Resonanz des ersten Auslasses und eine weichere Höhenabstimmung. Die große Streuung der realen Aufnahmen zeigt die Grenzen des Vergleichs. Mikrofonposition, Last, Abgasanlage, Fahrgeräusch und Drehzahlverlauf unterscheiden sich. Besonders bei V12 und Turbo-V8 bleibt der Spielklang heller als die jeweilige Referenz. Es gibt keine synchronen Drehzahlmessungen der Referenzautos.

## Aufladung und Schub

Der Druckverlauf folgt den [Kennfeldern der Werkstatt](../godot/workshop/power_unit.gd). Bei Turbos steuert der Druckaufbau eine Mischung aus Laufradton und Luftgeräusch. Das Laufrad läuft beim Lupfen hörbar nach. Erst nach ausreichendem Druckaufbau öffnet das Ventil kurz beim Lastwechsel. Mehrstufige Systeme blenden eine zweite Turbinengruppe hinzu. Tri- und Quad-Turbos sind akustisch zu zwei Gruppen zusammengefasst. [Untersuchung von Verdichtergeräuschen auf dem Prüfstand](https://mae.osu.edu/media/document/2021-12-03/j91.pdf)

Beim Roots-, Schrauben-, Radial- und G-Lader folgt die Tonhöhe dem Antrieb. Elektrische Lader folgen dem Druckbedarf. Twincharger und E-Booster nehmen den Zusatzverdichter beim Übergang zum Abgasturbo zurück. Der Druckwellenlader besitzt ein eigenes Pulsgeräusch. Der Regler **Aufladung** steuert die Lader getrennt vom Motor.

Beim WRC 27 mit aktivem Abgasturbo löst Lupfen unter hoher Last und bei hoher Drehzahl kurze, zeitlich variierende Auspuffstöße aus. Gasgeben beendet sie. Die Anti-Lag-Option ist ein akustisches Fahrzeugmerkmal. Die Drehmomentkennlinie und die Leistung bleiben bei einem Wechsel der V8-Kurbelwelle gleich.

## Klangmodell und Kameraperspektive

Baldan und Kollegen zerlegen den Verbrennungsmotor akustisch in Zylinder, Ansaugung und Abgastrakt. Ihre Simulation regt Rohrmodelle mit Druckverläufen und Strömungsrauschen an. Doerfler und Wyse kombinieren in einem neueren Forschungsmodell zeitlich ausgerichtete Zündimpulse mit Abgasresonatoren und unterscheiden Last- und Schubbetrieb. Für das Spiel übernehmen wir die getrennte Anregung von Auspuff und Ansaugung. Die Resonanzen berechnen wir vorab. Kleine Abweichungen zwischen den Arbeitsspielen und moduliertes Strömungsrauschen bleiben als Teil des Signals erhalten. [Baldan et al., *Physically informed car engine sound synthesis for virtual and augmented environments*](https://air.iuav.it/retrieve/de164c2a-5461-60ee-e053-3a05fe0a7787/SIVE15_submission_4.pdf) · [Doerfler und Wyse, *Physics-Informed Neural Engine Sound Modeling with Differentiable Pulse-Train Synthesis*](https://arxiv.org/abs/2603.09391)

Greg Hill beschreibt für Rennspiele das Überblenden von Drehzahlaufnahmen und die Granularsynthese aus aufgenommenen Drehzahlfahrten. Beim schnellen Gasstoß müssen sich Tonhöhe und Klangfarbe lückenlos verändern. Turn 10 beschreibt zudem, wie die Motorlast Ansaugung und Auspuff bei gleicher Drehzahl unterschiedlich färbt. Für Rallye 3D verwenden wir fünf Drehzahlstützstellen je Motor mit synchron laufenden Spuren für Schub, Auspuff unter Last und Ansaugung. Das Kurbelwellenmoment aus der Fahrphysik steuert ihre Mischung. Beim Hochschalten fällt dieses Moment ab, auch wenn der Fahrer auf dem Gas bleibt. [Greg Hill über Fahrzeugakustik in Project CARS und Forza](https://designingsound.org/2014/08/11/vehicle-engine-design-project-cars-forza-motorsport-5-and-rev/) · [Turn 10 über die Kopplung an die Fahrphysik](https://forza.net/news/in-the-garage-audio-discord-ama)

Playground Games beschreibt für die Cockpitansicht von Forza Horizon 5 eine eigene räumliche Innenraumantwort. Bei uns dämpft das Cockpit hohe Frequenzen, verändert das Verhältnis zwischen Auspuff und Ansaugung und fügt zwei kurze, seitlich versetzte Reflexionen hinzu. Auf der Motorhaube ist die Ansaugung präsenter, in der Verfolgerkamera der Auspuff. Der Driftfilm im Hauptmenü läuft stumm. [Playground Games im Interview mit Dolby](https://professional.dolby.com/gaming/gaming-blog/forza-horizon-5/)

## Erzeugung und Tests

[Der Generator](../tools/godot/bake_engine_audio.py) ordnet jedem Zylinder seinen Zündwinkel, Sammler und die seit dem letzten Ausstoß dieser Bank verstrichene Zeit zu. Die Restdruckannahme verwendet eine Abklingzeit von 6 ms. V-Motoren haben zwei getrennte Resonanzantworten mit Übersprechen. Die Zündimpulse werden auf einem feinen Winkelraster erzeugt, unabhängig vom 240-Hz-Takt der Fahrphysik. Das Getriebe erhält weiter das mittlere Kurbelwellenmoment.

- Mit Python und NumPy im Projektverzeichnis `python3 tools/godot/bake_engine_audio.py` ausführen und die Ressourcen in Godot importieren. Jede Schleife umfasst 24 vollständige Arbeitsspiele. Reihenmotoren verwenden 16-Bit-Mono-PCM, V-Motoren Stereo-PCM. Die WAV-Importe müssen ohne Normalisierung, Beschnitt und Kompression erfolgen.
- Das Spiel lädt nur die gewählte Motorbank. [AudioStreamSynchronized](https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html) hält die fünf Drehzahlstützstellen mit je drei Spuren synchron. Die Abspielgeschwindigkeit folgt dem Verhältnis zur Referenzdrehzahl von 2.400 U/min. Das Spiel funktioniert offline.
- `godot --headless --path godot --script ../tools/godot/check_engine_audio.gd` prüft alle Zylinderzahlen, die beiden V8-Varianten, Aufladungen, Anti-Lag, Schub, Stummschaltung und Cockpitfilter. Mit `-- /vorhandener/ordner` am Ende werden zusätzlich Fahrten der vier Autos aufgezeichnet. Mit `-- /vorhandener/ordner umbau` entstehen die neun Stereo-Vergleiche im WAV-Format.
- Mit NumPy und SoundFile misst `python3 tools/godot/analyze_engine_audio.py --swaps /vorhandener/ordner/*.wav` die Bandanteile und Motorordnungen der Umbauproben. Bei realen Vergleichsdateien entfällt `--swaps`. Die Option setzt die konstante Drehzahl zu Beginn der Spielprobe voraus.
