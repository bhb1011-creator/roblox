# Handoff – Horror-Spiel „Guesthouse“ (Roblox)

Stand: 4. Dezember 2026, Branch `claude/optimistic-bardeen-4tmohk`, Version `K2-2026-12-04a` (neueste Abschnitte ganz unten: K2-2026-12-…).
Ganz oben stehen die neuesten Abschnitte (0000 = 10. Nov., 000 = realistische Familie, 00 = 9. Nov., 0 = Kapitel 3 + Audio);
Abschnitte 2–8 beschreiben Kapitel 2 (Stand 6. Nov.).
Diese Datei ist für einen **neuen Chat** gedacht: erst den Prompt unten kopieren, der Rest ist Nachschlagewerk.

---

## Stand K2-2026-11-25b (25. Nov.)
- Haus heller (`Scene.lua` → `updateHouseLight`): Grundlicht, Belichtung und weniger Kontrast nur im Haus (nicht draußen,
  nicht in Kapitel 3), dazu schwaches kühles Licht um einen selbst, wenn die Kerze aus/weg ist.
- Sarp im Haus: rote Aura (`SarpStage2.lua` → `addAura`: Licht, Umriss nur bei Sichtkontakt, roter Rauch). Auch in Kapitel 3.
- Verstecke: feste Kamera je Versteck (`view`/`pitch` am Versteck in `Mansion.lua`, `setHideView` in `Scene.lua`),
  eigene Figur unsichtbar. Sarp bleibt etwas weiter weg stehen (`search`), sonst steckte die Kamera in ihm.
- Tür zum Ritualraum: PivotOffset an der Angel (WorldPivot wirkt nicht mit PrimaryPart).
- Keine Spinnweben mehr; Wäsche im Keller ohne Strickmuster.
- Schlucht (Blick zurück auf die Brücke): Ufer mit 173 Tannen, Hügel, Felswände an den Enden, dunkler Fels.
- Leistung: `src/shared/TreeCulling.lua` blendet Tannen im Wald von Kapitel 3 ab 210 Studs aus. Dreiecke an der Brücke
  4,0 Mio. → 2,3 Mio. (trotz mehr Bäumen). Bildrate in Studio nicht aussagekräftig (Fenster im Hintergrund gebremst).

## Stand K2-2026-11-25a (25. Nov.)
- Auto in Kapitel 1 (`CutsceneCar.lua`): alle Scheiben weg (spiegelten seltsam), Spiegel matt.
- Sofas/Sessel neu (keine deckungsgleichen Flächen mehr), Badewanne hohl (Oval aus Einzelflächen, Armatur).
- Versteck-Schränke sind zu. Wer drin ist, sieht den Raum von davor: `Furniture.HIDE_VIEW` → Feld `outside` am
  Versteck → Nachricht "hidden" → `setHideView` in `Scene.lua` (Humanoid.CameraOffset).
- Spielfiguren: PivotOffset der Wurzel auf 0 (`PlayerFigure.load`) – vorher stand man im Versteck 2,8 Studs zu hoch.
- Haus: fehlende Wand hinter dem Herd, Holz in Türlaibungen, Eckleisten an der Kellertreppe, Wandenden verkleidet,
  Ecksäulen nach außen gerückt, Spinnweben im Keller entfernt, Waschbecken im Bad vorgerückt.
- Teile in Studio („Haus besichtigen“): 17.619 → ca. 18.100. Nicht gespielt: Bett, Abendessen, Ritual mit neuem Pivot.

## Stand K2-2026-11-17b (17. Nov.)
- Lobby: Start-Menü „Play“ (Holzschild links über dem Shop, Taste P). Zettel mit „Play alone“ (sofort allein los)
  und Liste der Spieler in dieser Lobby mit „Invite“. Der Eingeladene bekommt oben eine Karte („Play together“ /
  „No thanks“, 30 s). Bei Ja fahren beide zusammen (TeleportData mode = "Duo", eigener reservierter Server).
  Ist niemand sonst da: Knopf „Invite a friend to this lobby“ (SocialService:PromptGameInvite).
  Code: `src/lobby/server/PlayMenu.lua`, `src/lobby/client/PlayMenu.client.lua`. Die Autos gibt es weiter.
- Getestet in Studio (lobby.project.json): Menü und Karte sehen richtig aus, „Play alone“ zeigt in Studio den Hinweis
  „only works in the real Roblox game“. NICHT getestet: echter Teleport und Einladung mit zwei echten Spielern.
- Hochgeladen (17. Nov., mit OK des Users, per Studio „Publish As → Overwrite“): Lobby → „Beta-Gästehaus“
  (Startort, ersetzt das versehentliche ganze Spiel), ganzes Spiel → „Spiel“. Beide Stand K2-2026-11-17b.
  Zielgruppe unverändert: „Only available to you and your collaborators“ (Playtest). Freunde: File → Manage
  Audience → „Invite early testers“.

## Stand K2-2026-11-17a (17. Nov.)
- Haustür: Nach dem Verstecken knallte nur das Geräusch, die Tür blieb offen (Axt-Runde: man konnte raus).
  Jetzt schwingt sie zu (`Night.lua`, Ende von hideRound) und wird zu Beginn der Axt-Runde sicherheitshalber geschlossen.
- Flucht durch den Wald (Kapitel 3) leichter und klarer:
  - Lenkhilfe (`steerAlongPath` in `client/Kapitel3.lua`): Solange man läuft, dreht sich der Blick sanft in
    Wegrichtung (16 Studs voraus). Nur mit W kommt man den ganzen Weg entlang, ohne an den unsichtbaren Wänden
    zu schrammen. Getestet: nur W gedrückt, nicht gesprungen/geduckt/ausgewichen, trotzdem bis zur Brücke.
  - Wegmarker: Holzpflöcke mit hellem Rückstrahler (Neon), abwechselnd links/rechts alle 20 Studs (`TrailMarkers`).
    Optik NICHT selbst gesehen (Screenshots im Play-Modus bleiben dunkel).
  - Werte (`Kapitel3Data.lua`): Sarp 9.5, Biest 10.5, MAX_GAP 24, Start 3 s Schonzeit (12 Studs Abstand),
    eine zweite Chance (er reißt einen, fällt 16 Studs zurück), Stolpern 0.5 s mit Tempo 8, Schlamm 13.5,
    Bach 12, Tasten-Hinweis 22 Studs vorher, Ausweichen 1.8 s.
- Neuer Teststart „Kapitel 3 – Wald“ (`wald`): gleich an der Luke, ohne Ritual.
- Messung: Die Spielfigur rennt mit echter Tastatur sauber (17 von 17). Ein scheinbares Ruckeln kam nur vom
  Testaufbau (ControlModule ausgeschaltet + Humanoid:Move), nicht vom Spiel.

## Stand K2-2026-11-16c (17. Nov.)
- Neuer Ort **„Spiel“** (Place-ID 120897114277259) im selben Universe angelegt und einmal mit dem ganzen Spiel
  veröffentlicht. `Config.GAME_PLACE_ID` zeigt darauf, `Config.LOBBY_PLACE_ID` = 129277862104777 (Beta-Gästehaus).
- Rückweg zur Lobby: `src/kapitel2/server/BackToLobby.lua`. Nach dem Ende von Kapitel 3 (8 s) automatisch, beim
  Game Over Knopf „Back to lobby“ (RemoteEvent `BackToLobby`). Geht nur live, nicht im Studio.
- **Gestoppt auf Wunsch des Users (17. Nov.):** Lobby noch NICHT nach Beta-Gästehaus übertragen, nichts für Freunde
  freigegeben. Erst Bugs fixen. Achtung: Beta-Gästehaus enthält gerade aus Versehen das ganze Spiel (Version 13),
  wird später durch die Lobby ersetzt.

## Stand K2-2026-11-16b (16. Nov.)
- Gelände im Keller: Es wölbte sich durch die 1 Stud dicken Steinwände (Waschkeller bis 5 Studs hoch, kleiner
  im Vorratskeller, Heizungsraum, Kriechkeller). Ursache: 4er-Raster des Geländes, nur 2 Studs Rand beim Ausheben.
  Jetzt (Mansion.lua, buildTerrainAndTunnel): zusätzlich 5 Studs Rand – an Seiten unter dem Haus (Erdgeschossboden
  darüber, geprüft per Streifen im 1-Stud-Raster) bis 2.4 unter den Hof, an Außenseiten nur unter 6.4.
  WICHTIG: Gelände-Zellen nie zweimal teilweise ausheben – das leert sie ganz (gab Löcher draußen am Haus).
- Loch im Hof südlich vom Haus (zwischen Ritualraum und Heizungsraum, gab es schon vorher) aufgefüllt.
- Tunnel: 7 statt 5.4 breit ausgehoben, an den Knicken eine Luftkugel. Ein paar kleine Erdbuckel (bis 2.4) an den
  Tunnelwänden bleiben – das ist eine Erdhöhle ohne Wände.
- Messung (Studio): Keller 0 Stellen mit Gelände (1-Stud-Raster bis unter die Decke), draußen 0 tiefe Löcher
  (vorher 2), flache Mulden 50 (vorher 66). EG/OG: kein Gelände in Räumen.
- Keller schöner: Deckenbalken, kaputte Glühbirnen (ohne Licht), Spinnweben, Pfützen, zwei Fässer, Kartoffelsäcke,
  Kohle + Schaufel + Druckanzeige am Kessel, Holzstapel, Eimer mit Bürste, Bodenabfluss. Fundorte/Kisten/Axt gleich.
- Teile in Kapitel 2: 17.361 (+107 gegenüber 13k), Schattenlichter 23.

## Stand K2-2026-11-16a (16. Nov.)
- Türen „kaputt, man kommt nicht durch“: Ursache war die feste Spielfigur (PlayerFigure) mit 3,4 Studs breitem
  Oberkörper bei 3,2–3,6 Studs breiten Türen. Jetzt stößt in Kapitel 2/3 nur der HumanoidRootPart (1,9) mit der
  Welt zusammen; alle anderen Körperteile liegen in der Kollisionsgruppe „PlayerBody“ (kollidiert nicht mit
  Default). Beim Sterben gehen sie zurück auf Default (sonst fallen sie durch den Boden). Code: Kapitel2.lua.
- Glaswand: Über einer Glastür begann die Scheibe auf Kniehöhe → Scheibe steckte in der Wintergarten-Tür. Behoben.
- Getestet: Figur läuft schräg und seitlich versetzt durch alle 25 Türen (beide Richtungen), keine Fehler.
- Kapitel 1 unverändert (dort gilt die Kollisionsgruppe nicht).

## Stand K2-2026-11-13l (14. Nov.)
- Türen: Die E-Abfrage hing am Türblatt (schwenkt beim Öffnen 3 Studs in den Raum). Roblox zeigt pro Taste nur
  die nächste Abfrage → man erwischte oft die Nachbartür. Jetzt sitzt sie an einem unsichtbaren Teil
  „DoorPromptAnchor“ fest in der Türöffnung (Reichweite 6).
- Eine Tür geht nicht mehr zu, solange ein Spieler in der Öffnung steht (Hinweis „Step out of the doorway first.“).
- „Haus besichtigen“: alle Türen sind von Anfang an ganz offen.
- Geprüft in Studio: Öffnungen offener Türen sind frei (nichts mit Kollision drin), alle 25 Türen reagieren auf E,
  in der Öffnung wird Schließen verweigert. Hinweis für Tests: Abfragen reagieren nur, wenn sie im Bild sind.

## Stand K2-2026-11-13k (13. Nov.)
- Küche: Unterschränke mit Türen, Füllung, Schubladen, Knäufen und Sockel (keine dünnen Linien mehr);
  neuer Hängeschrank mit Glas und Tellern (`Furniture.wallCabinet`); Spüle mit Drehgriffen und Abfluss;
  gusseiserner Herd (Herdplatte, Kochstellen, Topfdeckel, Backofen- und Feuertür mit Glut, rundes Ofenrohr,
  Geschirrtuch, Steinplatte); 50er-Kühlschrank mit zwei Türen, Chromgriffen, Gitter und Radio obendrauf;
  Brett mit Brot, Becher und Emaille-Hängelampe am Küchentisch (Platz für Chemikalien bleibt frei).
- Esszimmer: Gläser und Servietten an allen Plätzen, Servierhaube und Brotkorb, Kronleuchter (nur Deko),
  Anrichte an der Wand zur Küche (`Furniture.sideboard`) mit Kerzenleuchtern, Terrine, Tellern, Spiegel darüber.
- Arbeitsplatte (3.2) und Küchentisch (2.9) gleich hoch wie vorher → Fundorte der Bombenteile stimmen weiter.
- Teile in Kapitel 2: 17.254 (+185), Schattenlichter 23. Getestet in Studio („Haus besichtigen“), keine Fehler.

## Stand K2-2026-11-13j (13. Nov.)
- Elternschlafzimmer: Bett stand frei vor dem Erker → Kopfteil jetzt an der Ostwand, Nachttische daneben.
- Sofas: dünne Streifen weg (Tuch-Falten, Ziernaht, Staubstreifen, Armlehnen-Scheiben).
- Betten (alle): Fußteil, Pfosten mit Knäufen, umgeschlagenes Laken, seitlich hängende Decke, im breiten Bett 2 Kissen.
- Wintergarten: echte Topfpflanzen (`Furniture.plant`: palm, fern, tall, leafy) statt der toten Klötze → Grafik-Wunsch erledigt.
- Ganzes Haus: Holz-Stuckleiste („Cornice“) oben an allen tapezierten Wänden (nicht im Keller).
- Leistung: Lampen draußen (Straßenlaternen Kapitel 1) ohne Schatten → 23 statt 44 Schattenlichter.
  Teile in Kapitel 2: 17.069 (vorher 16.591, +3 %; vor keepRadius 20.291). Bau dauert 0,8 s.

## Stand K2-2026-11-13i (13. Nov.)
- Testmenü: neuer Eintrag **„Haus besichtigen“** (id `haus`, TestStarts.lua). Man steht in der Halle mit Kerze,
  kein Gespräch, keine Nacht, kein Sarp. Alle Türen sind aufgeschlossen, die Bretter an Tür 1 haben keine Kollision,
  Betten bleiben aus (sonst würde die Nacht starten). Code: Kapitel2.lua, Block `tour`.
- Getestet in Studio: Start, Kerze, keine Nacht, Tür 1 geht auf, keine Fehler.

## 1. Prompt zum Einfügen in den neuen Chat

```text
Ich arbeite mit dir an meinem Roblox-Horrorspiel „Guesthouse“ (im Code auch „Die letzte Nacht“,
Fears-to-Fathom-Stil, allein oder zu zweit, gebaut mit Rojo). Das Spiel ist auf Englisch.
Ich bin Anfänger und nutze einen Mac – erkläre bitte alles in einfachem Deutsch, in kurzen Schritten.

Das Projekt liegt bei mir in `~/Documents/roblox-neu` (GitHub: bhb1011-creator/roblox).
Lies zuerst `handoff.md` im Repo (Stand, Dateien, Regeln, offene Punkte), danach
`docs/konzept/wagners.md` (Geschichte Kapitel 2).

Regeln:
- Arbeite NUR auf dem Branch `claude/optimistic-bardeen-4tmohk`, committe und pushe dort.
  Kein Pull Request, außer ich verlange ihn.
- Schick mir KEINE Screenshots, Bilder oder Dateien, außer ich verlange es.
- Zähle bei jeder Änderung `Config.BUILD` in `src/shared/Config.lua` hoch und nenne mir
  danach Version + Commit-Hash.
- Den ElevenLabs-Wasserzeichen-Ton NICHT entfernen.
- Keine DLC-Hintergrundgeschichte erzählen (Sarp wurde von der Familie erschaffen,
  Richard stand lange auf ihrer Seite – das kommt erst im DLC).
- Ich teste selbst: in `~/Documents/roblox-neu` `git pull`, dann
  `~/Downloads/rojo serve spiel.project.json --port 34872` (ganzes Spiel) bzw.
  `~/Downloads/rojo serve lobby.project.json --port 34872` (Lobby mit Shop), in Studio „Connect“ und „Play“.
- Kapitel 1 bleibt wie es ist (nur bei Fehlern oder auf Wunsch ändern).
- Design: ruhig, mit Charakter, passend zur Umgebung – KEIN „KI-Look“ (keine Emojis, kein Neon, keine bunten Rahmen).
  Knöpfe mindestens 48 px hoch (Handy).
- Sei ehrlich: sag klar, was ungetestet ist.
  Arbeite gründlich und sag, wenn etwas fertig ist.

Stand: Version `K2-2026-11-13h`. Kapitel 1, 2 und 3 sind gebaut und laufen am Stück (`spiel.project.json`).
Alle Figuren sind realistische KI-Figuren (Familie Wagner, Sarp in drei Stufen, feste Spielerfiguren).
Gerade in Arbeit: Shop und Spielfluss (Plan: `plan_shop_spielfluss.md`). In der Lobby stehen schon:
Shop-Hütte (Kleidung auf Bügeln/Regal, Sportwagen daneben, Skins nur im Menü), Kiosk für Snacks,
Shop-Menü im Handelsposten-Stil (Bretterwand, Papierkarten, Stempel, Bundle-Plakate, Pass-/Münz-Logos,
Anprobe, Münzen ODER Robux, durchgestrichene Rabatte, Animationen). Münzen/Besitz im DataStore.
Offen: Robux-Produkte im Creator Hub anlegen (alle IDs 0), Gratis-Automat, Angebote, Abzeichen-Anzeige,
Kleidung im Spiel tragen, Snacks im Spiel, Tod/Revive, Abfahrt; Lobby/Duo/Handy echt testen.
(erledigt in 13j) Grafik-Wunsch: Pflanzen im Gartenhaus/Wintergarten der Wagners (`Mansion.lua`, Raum "winter").
Danach Audio (ab 24. November kann ich wieder Sounds hochladen).
Für Menü-Design gibt es aktivierte Plugins (UI Design Review, Design, Icons8) – nutze sie.
Roblox Studio ist per MCP verbunden – du kannst Studio direkt steuern und testen
(lokale Testdatei: `rojo build lobby.project.json -o ~/Documents/X.rbxl`, öffnen mit
`/Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio -launchIntentString '{"task":"EditFile","localplacefile":"<Pfad>"}'`).
Fang damit an, dass du die Dateien liest und mir in 5 Sätzen sagst, wo wir stehen.
```

---

## 00000000000000000000000000. NEU 13. November (Version K2-2026-11-13h): Möbel detaillierter (Runde 1: Halle + Wohnzimmer)

- `Furniture.lua`: Teppich (Zierlinien, Mittelmuster, Fransen), Tisch (Kante, Zarge, gedrechselte Beine), Stuhl
  (Sprossenlehne, Pfosten mit Knauf, Sitzkissen, Streben), Sofa unter Tuch (Polster-Rollen, Falten, Staub) bzw. offen
  (Kissen, Rückenkissen mit Knöpfen, Rollarmlehnen, Füße), Regal (Kranz, Sockel, Bücher mit Goldbändern, schief,
  gestapelt, Lücken; Gläser mit Deckel/Schnur), Bild (Innenleiste, gemalte Landschaft mit Mond, Schildchen),
  Kamin (Pfeiler, Schlussstein, Ziegel, Ruß, Rost mit Scheiten, Steinplatte, Kaminbesteck, Sims, stehengebliebene Uhr,
  Kerzenstummel). Weil die Funktionen überall im Haus benutzt werden, wird es im ganzen Haus detaillierter.
- Zierteile ohne Kollision (`DECO`); alte Kollisionsformen bleiben (Tischbein-/Stuhllehnen-Kern unsichtbar).
  Wegfindung (Nav) unverändert: Hindernisse kommen von Platten/Sitzen/Sofas wie vorher.
- Gemessen Kapitel 2: 14.893 → 16.591 Teile (+1.700, immer noch weniger als vor 13g mit 20.291).
- Geprüft: ohne Fehler, keine kaputten Maße, Kaminteile am Kamin. NICHT als Bild geprüft.
- Nächste Möbel-Runden: Esszimmer/Küche (Herd, Spüle, Kühlschrank), Schlafzimmer (Bett, Schrank, Nachttisch),
  Kinderzimmer (Puppe, Puppenhaus, Schaukelpferd), Klavier/Arbeitszimmer, Bad, Keller.

---

## 0000000000000000000000000. NEU 13. November (Version K2-2026-11-13g): Kapitel 2 schlanker, Bomben-Teile detailliert, Handy weg

- Kapitel 2 baut nur noch die Umgebung im Umkreis von 450 Studs ums Haus: `World.build({ keepRadius = 450 })`
  (`Kapitel2.lua`). Ohne Einstellung baut `World.lua` wie bisher (Kapitel 1 unverändert, gleiche Zufallsfolge).
  Gemessen in Studio, Start „Kapitel 2 – Haustür“: vorher 20.291 Teile, jetzt 14.893 (–27 %), Boden nur noch ums Haus.
- Bomben-Teile neu (`Escape.lua`, BUILDERS): Chemikalien-Kiste mit Eckleisten, Holzwolle, 3 verschiedenen Flaschen
  (Glas, Flüssigkeit, Korken, Etikett) und Warnzettel; Pulverfass mit Dauben, Bauch, zwei Eisenringen, Deckel, Spund,
  verschüttetem Pulver und Etikett; Ladung mit Nägeln, Pulverbeutel, zwei Flaschen, Klebeband, Draht und geschwungener
  Lunte (Spitze heißt weiter „Fuse“ für die Funken); Schlüssel mit Loch, Kragen und Bart. Maße/Unterkanten wie vorher.
  Geprüft: Modelle bauen ohne Fehler, liegen auf. NICHT als Bild geprüft (Studio hat das Fenster nicht gezeichnet).
- Handy aus der Inventarleiste entfernt (ließ sich nicht öffnen). Das Licht bleibt auf Taste F.

---

## 000000000000000000000000. NEU 13. November (Version K2-2026-11-13f): Tag-Schalter im Testmenü

- Spiel-Testmenü: Knopf „Tag (T)“ unten links neben „Test (O)“ bzw. Taste T. Macht alles hell wie am Mittag
  (Uhrzeit 13, wenig Nebel, Farbfilter/Unschärfe aus), nur auf dem eigenen Bildschirm, wird jedes Bild erzwungen.
  Nochmal T = altes Licht zurück. Zum Prüfen der Umgebung auf Fehler. In Studio gesehen (Kapitel 2, Haustür hell);
  Zurückschalten nicht geprüft.
- Notiert: Pflanzen im Gartenhaus/Wintergarten (siehe „Offen“ oben).

---

## 00000000000000000000000. NEU 13. November (Version K2-2026-11-13e): `rojo serve` startet jetzt das Spiel

- Einfach `rojo serve` (ohne Dateinamen) nimmt `default.project.json` – das ist jetzt das ganze Spiel mit Kapitel-Testmenü
  (Kopie von `spiel.project.json`). Die Lobby heißt jetzt `lobby.project.json` (`rojo serve lobby.project.json`).
  Bei Änderungen an `spiel.project.json` auch `default.project.json` anpassen.

---

## 0000000000000000000000. NEU 13. November (Version K2-2026-11-13d): gemeinsame Testdatei wieder entfernt

- `alles.project.json` (Lobby + Spiel, Version 13c) lud nicht richtig und ist wieder raus (Commit zurückgenommen).
  Spiel testen wie früher mit `spiel.project.json`: Testmenü kommt sofort, vorher wird nichts geladen.
- Lobby gilt vorerst als fertig.

---

## 000000000000000000000. NEU 13. November (Version K2-2026-11-13b): Start im Lobby-Testmenü

- In Studio startet die Lobby jetzt mit offenem Testmenü, Mauszeiger frei (unsichtbarer Modal-Knopf). Neuer Eintrag
  „Zur Lobby“ schließt es, Taste O öffnet es wieder. In Studio geprüft.
- Figuren im Shop als Bild geprüft: groß, mit etwas Abstand nach oben.

---

## 00000000000000000000. NEU 13. November (Version K2-2026-11-13a): Lobby-Testmenü, größere Figuren im Shop

- Neues Testmenü in der Lobby (nur Studio, Taste O oder Knopf oben in der Mitte): jeden Shop-/Kiosk-Reiter direkt
  öffnen, +5,000 Münzen, Käufe zurücksetzen. Dateien: `src/lobby/client/LobbyTestMenu.client.lua`,
  `src/lobby/server/TestMenu.lua` (RemoteEvent `LobbyTestAction`, nur in Studio).
- Figuren im Shop größer: Kamera geht bei hohen Modellen näher ran (füllen ~96 % der Bildhöhe statt ~83 %),
  Vorschau rechts höher. Figuren-Modelle geprüft: laden ohne Fehler (Spieler1, Sarp2), Maße stimmen.
- UNGETESTET als Bild: Studio hat beim Test kein 3D mehr gezeichnet (auch die Welt nicht) – bitte ansehen.
- Im Output: „rbxassetid://203785492 … Asset type does not match“ – nicht aus unserem Code (nicht im Repo, nicht im
  Spielbaum gefunden), vermutlich von Roblox selbst.

---

## 0000000000000000000. NEU 12. November (Version K2-2026-11-12n): Rebirth raus, Sportwagen gerade

- Rebirth-Produkt aus `Config.PRODUCTS` entfernt (Kiosk zeigt es nicht mehr). Das alte DataStore-Feld `Rebirths` bleibt
  nur für alte Spielstände drin.
- Sportwagen neben der Shop-Hütte steht jetzt gerade, längs auf dem Podest (vorher schräg, -120°). In Studio geprüft.

---

## 000000000000000000. NEU 12. November (Version K2-2026-11-12m): Logos und Menü überarbeitet – in Studio geprüft

- Logo-Code liegt jetzt in eigenem Modul `src/shared/ShopLogos.lua` (`ShopLogos.draw(view, id, big)`), Shop ruft es auf.
- Logos: Funkeln als weicher 4-Zacken-Stern (statt weißem X), Blitz beim Boost als echter Zickzack, Bandenden mit
  Schwalbenschwanz-Kerbe innerhalb des Abzeichens, Herzen heller mit Herzschlag-Linie darunter, weicherer Schein an
  Truhe und Taschenlampe. Alle 10 Logos in Studio als Bild geprüft, keine Fehler.
- Menü: kleines Fenster zeigt jetzt die Beschreibung (Foto niedriger), Kaffeefleck verdeckt nicht mehr den Namen,
  Reiter-Etiketten kräftiger. Nur in Studio: Attribut `TestOpen` an `VipShop` öffnet den Shop (z. B. "Passes").
- Geprüft im kleinen Fenster (Studio-Ansicht); großes Fenster/Handy nicht extra geprüft.

---

## 00000000000000000. NEU 12. November (Version K2-2026-11-12l): noch mehr Details an den Logos – UNGETESTET

- Details an allen Logos: Nieten im Metallrand, feine gravierte Schräglinien, Naht und kleine Sterne am Banner,
  Funkeln; Münzen mit Riffelung und geprägtem Stern. Pro Logo: Herzschlag-Linie (3 Hearts), Bewegungslinien (2x Coins),
  Schalter und Staub im Lichtkegel (Flashlight), Wimpern und Spiegelung (Supervision), Fahrtwind, Scheinwerferlicht und
  „VIP“-Nummernschild (VIP Car), Lichtschein und Edelsteine an der Truhe (5,000), Funken (Boost).
- **Nicht in Studio geprüft** (Test wurde unterbrochen) – als Erstes ansehen: Laufen Logos ohne Fehler, passt alles
  ins Abzeichen? (`Lobby_Shop_Logos3.rbxl` wurde gebaut.)

---

## 0000000000000000. NEU 12. November (Version K2-2026-11-12k): bessere Logos, auch für Münzen

- Logos (`LOGOS`, `ICONS`, `coinsIcon`, `passLogo`) jetzt wie geprägtes Metall: Schatten, optional Strahlenkranz,
  Metallrand mit Glanzverlauf, dunkler Innenring, Gesicht mit Verlauf, Kopfzeile („GAME PASS“/„COINS“), Glanzlicht,
  Banner mit gefalteten Enden. Symbole mit Schattierung. Neu: Logos für die Münz-Pakete (200 Bronze, 500 Silber,
  1,500 Gold mit Münztürmen, 5,000 lila mit Schatztruhe) und den Coin Boost (Münze „2x“ mit Blitz).
- Design-Plugins (UI Design Review, Design, Icons8) sind beim User aktiviert, laden aber erst in einer neuen Sitzung.
- In Studio als Bild geprüft (Pässe, Münzen).

---

## 000000000000000. NEU 12. November (Version K2-2026-11-12j): Logos für die Gamepässe

- User meinte mit „Poster“ die **Pässe**: jeder Pass hat jetzt ein Logo im Abzeichen-Stil (`LOGOS`, `ICONS`, `passLogo`
  in `Shop.client.lua`): rundes Emblem mit Farbverlauf und Ring, gezeichnetes Symbol (3 Herzen, Münze „2x“, Taschenlampe
  mit Lichtkegel, Auge mit Strahlen, Auto mit Sternen), Banner mit Namen. Auf den Karten und groß in der Vorschau.
  Bundle-Plakate bleiben. In Studio als Bild geprüft.

---

## 00000000000000. NEU 12. November (Version K2-2026-11-12i): Bundle-Plakate

- Bundles (Starter, Golden, Sarp VIP, Everything, 3 Kleidungs-Sets) haben eigene Plakate (`POSTERS` +
  `decoratePoster` in `Shop.client.lua`): Farbverlauf, Titel-Schrift (Garamond/Creepster/Bangers/Oswald), Spruch,
  Verzierung (Strahlenkranz, Krallenspuren, Sterne mit Mond, Streifen), Innenrahmen; die 3D-Figuren stehen im unteren
  Teil. Auf den Karten und groß in der Vorschau rechts. In Studio als Bild geprüft.

---

## 0000000000000. NEU 12. November (Version K2-2026-11-12h): Rabatte durchgestrichen, Menü lebendig

- **Rabatte:** `prices(entry)` liefert aktuelle und alte Preise; `struck(old, new)` zeigt den alten Preis durchgestrichen
  und blass (RichText `<s>`), auf Karten und Kauf-Knöpfen. Alte Preise: Kleidungs-Sets = Summe der Teile (Notiz
  „Save x%“), Everything Bundle = beide Packs einzeln, Starter Pack beim ersten Kauf 50 statt 99 R$.
- **Bewegung** (aus bei `GuiService.ReducedMotionEnabled`): `alive()` – Knöpfe/Karten/Reiter wachsen beim Darüberfahren,
  geben beim Drücken nach, federn zurück; Lichtschimmer über Kauf-Knöpfe und Shop-Knopf (`addShine`, Inhalt der Knöpfe in
  eigenem „Content“-Rahmen, damit die Anordnung den Schimmer nicht verschiebt); Fenster federt beim Öffnen auf; Laternenlicht
  oben flackert; Münzzahl zählt hoch/runter, Messingschild hüpft; „OWNED“-Stempel knallt beim Kauf auf die Karte.
- Getestet: läuft in Studio ohne Fehler. Nicht als Bild geprüft.

---

## 000000000000. NEU 12. November (Version K2-2026-11-12g): Shop mit Charakter (Handelsposten)

- User: „zu clean“. `Shop.client.lua` jetzt im Stil eines alten Handelspostens im Wald: Fenster = dunkle Bretterwand
  (`planks`) mit Nägeln und Vignette, Holzschild mit Namen, Messingschild mit Münzen, Reiter als Papieretiketten
  (leicht schief), Karten als vergilbte Papierkarten mit Klebeband, gelbe Notizzettel („Save 249 R$“), roter Stempel
  „OWNED“, rechts ein Quittungs-Zettel (Schreibmaschine, gestrichelte Linie, Kaffeefleck), Knöpfe: Messing (Münzen),
  grüner Filz (Robux), Papier (leise). HUD-Knopf als schiefes Holzschild.
- **Wichtig:** Rahmen mit ViewportFrames nicht drehen (die 3D-Bilder drehen nicht mit) – nur Deko (Klebeband, Zettel,
  Stempel, Etiketten) ist schief. Kinder zeichnen bei `ZIndexBehavior.Sibling` immer über dem Elternteil (kein
  „Schatten“-Kind hinter einer Karte).
- Geprüft in Studio bei 800×600 über Messwerte (keine Fehler, alles im Fenster, Knöpfe 48 px). **Nicht als Bild geprüft**
  (Bildschirm gesperrt).

---

## 00000000000. NEU 12. November (Version K2-2026-11-12f): Menü-Design und große Knöpfe

- `Shop.client.lua` neu gestaltet (Skill `roblox-ui`): warmer Lichtverlauf hinter jedem 3D-Bild (Frame mit UIGradient,
  durchsichtiges Vorschaufenster darüber – kein Gradient direkt auf dem ViewportFrame, der färbt das Modell), kleines
  Holzpodest unter den Modellen, gezeichnete Münze (`coinIcon`) statt Emoji/Wort, Preise als „Münze 1,800 or R$ 349“,
  Abzeichen-Pillen („Save 249 R$“), Meldungen als Leiste unten.
- **Tippen:** alles Antippbare ist mind. 48 px hoch (`T.touch`): Kauf-Knöpfe, Schließen (48×48), Münz-Box, Reiter (44),
  Shop-Knopf unten links (150×54).
- **Kleine Bildschirme:** kein Herunterskalieren mehr; `applyLayout()` ordnet nach der echten Größe an (kompakt unter
  860×520: schmalere Ränder, 2 Spalten, Knöpfe nebeneinander wenn Platz). Bei Größenänderung wird neu angeordnet.
- Getestet in Studio bei 1081×402 (wie Handy quer): alles sichtbar, Knöpfe 48 px. Nicht getestet: echtes Handy, Hochformat.

---

## 0000000000. NEU 12. November (Version K2-2026-11-12d): Shop-Hütte, Kiosk, ruhiges Menü mit Anprobe

- **Showroom gelöscht.** Stattdessen `ShopHut.lua`: Holzhütte mit Satteldach, Veranda und Schild „SHOP“ auf der Ostseite
  (Mitte 62/10, Tür nach Westen). Innen: Verkäufer „Tailor“ (Tag `ShopHutPrompt`), Kleiderständer mit den 4 Jacken auf
  Bügeln, Wandregal mit den 8 Accessoires, Spiegel, Sessel mit Pflanze. **Skins nur im Menü (User, 12.11.):** keine
  Skin-Figuren in der Hütte; in den Schaufenstern stehen Tafeln „SUITS & SKINS“ / „CLOTHING SETS“, die den Katalog am
  passenden Reiter öffnen (Attribut `ShopTab`). Fenster ohne Glas-Material (hinter Glas sind Schilder unsichtbar). Jedes Stück: „Try on“ (`ShowroomItemPrompt`). Sportwagen daneben auf einer Steinfläche (60/31) mit zwei Spots.
- **Kiosk:** das frühere Kassenhäuschen heißt „KIOSK“ (`KioskPrompt`), der große Kiosk (`ShopPrompt`) öffnet dasselbe
  Kiosk-Menü: Snacks (Münzen oder Robux) und Extras (Wiederbelebungen, alte `Config.PRODUCTS`). Altes Kassen-Fenster entfernt.
- **Katalog:** Crimson Count und Obsidian King aus dem Shop gestrichen (Rezepte bleiben in `Skins.lua`). Sarp VIP Pack =
  Gilded Horror + Sportwagen + Abzeichen. Kleidung hat jetzt auch Robux-Preise. Neue Kleidungs-Sets (`OUTFITS`): Hiker,
  Night Walk, Road Trip (günstiger als einzeln, Münzen oder Robux).
- **Shadow Sarp:** rote, leuchtende Augen (`glowingEyes`, gemessen am Kopf).
- **Menü neu (`Shop.client.lua`):** warmes Dunkelbraun, Schreibmaschinen-Titel, Reiter statt bunter Seitenleiste, keine
  Emojis, Karten mit 3D-Bildern, rechts Anprobe an der eigenen Figur (Auswahl probiert sofort an, sammelt sich bis „Reset“,
  mit der Maus drehbar). Immer zwei Knöpfe: Münzen und Robux. Ohne Anzug trägt die Anprobe-Figur ein schlichtes dunkles
  Outfit. Snacks/Pässe/Münzen als kleine gebaute 3D-Modelle.
- **Getestet in Studio (12.11.):** Hütte, Auto, Kiosk, Menü (Shop + Kiosk), Anprobe, Kauf eines Sets mit Münzen, Ablehnungen.
  **Nicht getestet:** Robux (IDs 0), Duo, Handy; Kleidungs-Anprobe sitzt nur ungefähr (Jacken über dem Körper).

---

## 000000000. NEU 11. November (Version K2-2026-11-11j): VIP-Shop und Showroom in der Lobby

- **Skins (11h):** goldener Smoking (`GoldSuit` mit `tuxedo`) für Richard, Tommy und die Spieler, Perlenkette
  (`jewelry`) für Mrs. Wagner und Lucy, silberner Smoking, Gilded Horror verfeinert (Krone, Schulterpanzer,
  Medaillon, Kette, Rubin-Gürtel), Shadow Sarp ganz schwarz (auch Kopf). Anzug-Teile messen die Körperform mit
  Strahlen → Figur muss beim `Skins.apply` im workspace stehen.
- **Ein Modell für beide Spieler:** mit Anzug-Skin nutzt `PlayerFigure.template` immer Spieler1.
- **Lobby (`default.project.json`):** jetzt mit `Wagners`, `Sarp`, `Shop.Kleidung`.
  - `Showroom.lua`: Pavillon auf der Ostseite (x 45–73, z −10–48), Familie im Golden Pack, Spieler-Anzüge,
    4 Sarp-Skins, Sportwagen auf Drehscheibe, 12 Kleidungsstücke, 2 Shop-Terminals, „View in shop“ an jedem Stück.
    Drehen nur beim Client (Tag `ShowroomSpin`).
  - `ShopService.lua` + `PlayerData.lua`: Münzen, Besitz, Snacks, getragene Skins (DataStore, Attribute `Coins`,
    `ShopData`, `PlayerSkin`). Ohne DataStore in Studio: 5000 Test-Münzen (nicht gespeichert).
  - `Purchases.lua`: ProcessReceipt für Kasse UND Shop-Produkte. **Alle Robux-IDs sind noch 0** → Robux-Knöpfe
    sagen „Robux purchases open soon!“. IDs im Creator Hub anlegen und in `ShopCatalog.lua` eintragen.
  - `Shop.client.lua`: VIP-Shop-Menü (Featured, Skins, Clothing, Snacks, Passes, Coins), 3D-Vorschau, Kaufen mit
    Münzen, Anziehen. Öffnen: Knopf unten links, Terminals, Kiosk-Verkäufer (Snacks), `VipShop:SetAttribute("Open", ...)`.
  - Beim Einsteigen ins Auto wird der getragene Anzug angezogen (`CarQueue.lua`).
- **Getestet in Studio** (lokale Datei, Lobby-Skripte von GitHub geladen): Showroom baut fehlerfrei (894 Teile,
  ~1 s), Menü und Vorschau sichtbar, Kaufen/Anziehen/Ablehnungen geprüft, Anzug am Spieler geprüft.
  **Nicht getestet:** echte Robux-Käufe, DataStore im veröffentlichten Spiel, Duo, Handy/kleine Bildschirme.
- **Bekannt:** Richard und Sarp2 erscheinen in Studio-Play grau (Texture Pack lädt nicht, Upload-Zeitüberschreitungen);
  in Vorschaufenstern nutzt der Shop darum `ShopCatalog.FIGURE_TEXTURES`.
- **Noch offen aus dem Plan:** Gratis-Automat, Tagesangebot/Wochenend-Angebote, Abzeichen-Anzeige, Kleidung anziehen,
  Snacks im Spiel benutzen, Münzen fürs Durchspielen (Spiel-Ort), Tod/Revive, Abfahrt-Ablauf.

---

## 00000000. NEU 11. November (Version K2-2026-11-11a): Echte Tannen in allen Kapiteln, dichterer Wald

- `ReplicatedStorage.Natur` jetzt in **allen** Projektdateien (`spiel`, `kapitel2`, `level`, `default`) → echte Tannen überall.
- **Dichter:** `Forest.treeFactor()` = 1,8, wenn echte Tannen da sind (sonst 1). Kapitel 1 (Straße + Waldweg), Kapitel 3
  (Fluchtweg: 5 statt 3 Baumreihen, enger; Hütte: 468 statt 260 Bäume) und die Lobby streuen damit mehr Bäume.
- **Leistung:** Durchsichtige Nadeln kosten Grafikkarte, wenn hunderte Bäume im offenen Blick sind. Gemessen in Studio
  (Mac, Grafikzeit pro Bild): Kapitel 3 alt 14,2/11,2 ms → neu 13,6/14,2 ms, 60 FPS (ok). Kapitel 1 mit überall echten
  Tannen: 41 FPS (alt 60) – darum stehen **weit entfernte Bäume** (Kapitel 1: 55–170 Studs von der Straße, Lobby: der
  Außenbereich) als einfache Klotz-Tannen (`Forest.builders.blockPine`, undurchsichtig, im Nebel kaum zu sehen).
  **Nach dieser Änderung ist Kapitel 1 nicht neu gemessen** (Studio drosselt auf 15 FPS, wenn das Fenster nicht vorne ist).
- **11b:** Lobby noch dichter: `LOBBY_EXTRA = 1,5` in `Forest.lua` (Tannen rund um den Parkplatz und an der Zufahrt:
  190→513 und 130→351 statt 342/234). Nicht in Studio getestet (weder Aussehen noch Bildrate).
- **11c (Lobby):** Dichter Waldring direkt hinter dem Zaun (`ring` in `Forest.build`, 468 echte Tannen 28–44 Studs + 260 Büsche):
  man sieht nicht mehr in die Ferne. **Berge:** `Environment.buildMountains` stellt 26 Berge in zwei Reihen (950–1650 Studs)
  rund um den Parkplatz – Vorlage `assets/natur/Berg.model.json` (kostenloses Creator-Store-Modell „Meshes/Mountain“,
  Asset 3121332379, MeshPart mit Textur). Schild „GRILLPLATZ“ → „CAMPFIRE“. In Studio angesehen (sieht gut aus);
  Bildrate nicht gemessen (Studio drosselt im Hintergrund auf 15 FPS).
- **11d (Lobby):** 420 große einfache Büsche (`buildBush(..., scale)` 1,4–2,2) im Band 15–90 Studs hinter dem Zaun:
  man sieht unter den Ästen nicht mehr durch. In Studio angesehen.
- **11e (Kapitel 1 + Auto):** Wald an der Straße wie in der Lobby: echte Tannen 300→380 (×1,8), dahinter 520 große
  Büsche (26–75 Studs) und 180 große Büsche am Waldweg, ferne Blocktannen 480→620 (×1,8). Keine Berge in Kapitel 1
  (der Nachtnebel verschluckt alles ab ~300 Studs, man würde sie nicht sehen). **Auto innen neu** (`CutsceneCar.lua`,
  außen gleich): Leder-/Stoffsitze mit Wangen, Nähten und runden Kopfstützen, Armaturenbrett mit Lederauflage,
  Holzleiste, Ambientelicht, Chrom-Lüftungsdüsen, Tacho mit echter Skala (Nadel dreht sich jetzt um die Uhrmitte),
  Infodisplay, Touchscreen-Radio, Klimabedienung, Lenkrad mit 32 Segmenten, Tasten und Airbag, Lenkstockhebel,
  Zündschlüssel, Türverkleidungen (Holz, Lautsprecher, Fensterschalter, Fächer mit Flasche/Karte), Dachkonsole,
  Sonnenblenden, Haltegriffe, Hutablage, Kaffeebecher, Parkschein, Duftbaum. Lenkrad sitzt etwas tiefer (3,92), damit
  man den Tacho darüber sieht. Radio heißt jetzt „PINE RADIO“. Fahrerblick in Studio angesehen (Testbau);
  Beifahrer-/Rückbank-Ansicht und Wald nicht angesehen, Bildrate nicht gemessen.
- **11f (Licht):** Straßenlaternen in Kapitel 1 haben jetzt `Shadows = true` – vorher schien ihr Licht durch das
  Autodach in den Innenraum. Innenlicht im Auto: Deckenleuchte heller (Range 10, Brightness 1,4) mit Schatten,
  Leselicht vorne mit Schatten, zwei Leselichter hinten an (warm, mit Schatten). Nicht in Studio angesehen
  (Studio war beim Test in einem anderen Tab); Bildrate mit den Laternen-Schatten nicht gemessen.
- **11g (Shop-Ausstellung):** Neues Projekt **`showcase.project.json`** (Ausstellungsplatte zum Ansehen, ändert am Spiel
  nichts): `rojo serve showcase.project.json --port 34872`, Connect, Play. Inhalt: Spieler (normal/Silber/Gold),
  Familie Wagner (normal/Gold), Sarp (normal, 3 VIP-Skins „Gilded Horror“, „Crimson Count“, „Obsidian King“,
  „Shadow Sarp“, Gold), **Sportwagen** auf Drehscheibe, **12 Kleidungsstücke** auf drehenden Säulen, Schilder mit Preisen.
  - Neue Module: `src/shared/ShopCatalog.lua` (alle Preise/Daten), `src/shared/Skins.lua` (Skins als **Rezepte**:
    Material/Farbe + angeschweißte Teile wie Krone, Kette, Umhang, Krawatte + Glitzer/Rauch/Licht; Figuren behalten
    Gelenke), `src/shared/SportsCar.lua` (Sportwagen aus ~280 Teilen, Radhäuser, LED, Flügel, Diffusor, Innenraum),
    `src/showcase/server/Showcase.server.lua`.
  - Kleidung: mit dem Studio-**Mesh-Generator** erzeugt (feste Asset-IDs) → `assets/shop/Kleidung/*.model.json`
    (Skript `tools/make_shop_items.py`). Noch nicht an Figuren anziehbar (Jacken bräuchten Layered Clothing).
  - **KI-Avatar- und Textur-Generator liefen am 11.11. nicht** („AvatarCreation job failed“, „Failed to re-texture“,
    Bildschirm des Users war gesperrt). Darum Skins als Rezepte; KI-Varianten später möglich.
  - In Studio per Code getestet (Wald_Test, Edit-Modus): alles baut ohne Fehler/Warnungen (874 Teile), Figuren stehen
    genau auf den Podesten, Schilder zeigen zum Besucher, Kronen/Kette/Krawatte am Hals, Umhänge bis über die Füße.
    **Nicht angesehen** (keine Bilder möglich, Bildschirm gesperrt) – Aussehen muss der User prüfen.
- Teile: Kapitel 1 22.838 → ~13.000, Kapitel 3 18.147 → ~13.000.
- Messen: in Studio beim Spielen **Shift+F5** (Bildrate) – unter 60 FPS am Straßenrand in Kapitel 1 → `Forest.MESH_DENSITY`
  in `src/shared/Forest.lua` senken (z. B. 1,4).

## 0000000. NEU 10. November (Version K2-2026-11-10i): Grafik-Probe Lobby (echte Tannen) + Lobby auf Englisch

- **Echte Tannen in der Lobby:** 8 Tannen-Modelle (MeshParts mit SurfaceAppearance) aus dem kostenlosen Creator-Store-Paket
  „Ponderosa Pine Tree Pack“ von Letaij (Asset 130515502281374). Datei: `assets/natur/Tannen.model.json`, erzeugt von
  `tools/make_tree_models.py` (dort stehen Asset-Nummern und Maße). Rojo → `ReplicatedStorage.Natur.Tannen`
  (**nur in `default.project.json`** eingebunden).
- `src/shared/Forest.lua`: `buildPine`/`buildSimplePine` nehmen die echten Tannen, wenn `ReplicatedStorage.Natur.Tannen` da ist
  (`buildMeshPine`), sonst die alten Klotz-Tannen. Kapitel 1–3 sind unverändert, solange ihre Projektdateien `Natur` nicht
  einbinden. Zum Umstellen: `"Natur": { "$path": "assets/natur" }` unter `ReplicatedStorage` in `spiel.project.json` /
  `kapitel2.project.json` / `level.project.json` eintragen (noch nicht gemacht, nicht getestet).
- Wald der Lobby: 13.688 → 3.425 Teile. In Studio geprüft (gebaute Datei, Play): Tannen stehen, keine Fehler.
  **Nicht gemessen:** Bildrate (FPS), vor allem auf Handys – die Nadeln sind durchsichtige Texturen.
- **Was nicht geht:** `SurfaceAppearance.ColorMap` lässt sich im laufenden Spiel nicht per Skript setzen – solche Modelle
  müssen als Datei (model.json/rbxm) über Rojo kommen. Die KI-Erzeugung (`generate_mesh`) taugt nicht für Bäume
  (Ergebnis: Comic-Klotzbaum); für Bäume den Creator Store nehmen.
- **Lobby-Texte Englisch:** Schilder, Kiosk/Kasse (jetzt „CHECKOUT“), Bestenliste („LEADERBOARD“), Auto-Anzeigen, Shop-Texte
  in `Config.lua` (`SOLO`/`DUO`, Revive, Snacks). `Config.GAME_TITLE` ist weiter „Die letzte Nacht“.
- Studio-Hinweis: Ist das Studio-Fenster minimiert, liefert `screen_capture` nur ein schwarzes Bild.

## 000000. NEU 10. November (Version K2-2026-11-10h): Spieltexte auf Englisch

- Alle Texte, die Spieler sehen (Hinweise, Aufgaben, Knöpfe, Tür-/Gegenstands-Beschriftungen, Kapitelkarten,
  Game Over, Inventar, Quick-Time-Events), sind jetzt Englisch – Kapitel 1, 2 und 3. **Neue Texte bitte gleich
  auf Englisch schreiben.** Untertitel stehen in englischen Anführungszeichen (“ ”).
- **Absichtlich Deutsch geblieben:** Testmenü (Taste O), Audio-Prüfung (Taste J), Meldungen im Output, interne
  Namen (Räume, Verstecke `name = "Schrank"` usw. – das sind Schlüssel im Code) und der Spieltitel `Config.GAME_TITLE = "Die letzte Nacht"` (steht auch auf der ENDE-Karte in Kapitel 3).
- In Studio geprüft: Texte in Kapitel 1 (Fahrt, Auswahl) und Kapitel 3 (Hütte). **Nicht geprüft:** jeder einzelne
  Hinweis in Kapitel 2 im Spiel, und ob „SPACE“ in den runden Quick-Time-Knopf passt (vorher „LEER“).

## 00000. NEU 10. November (Version K2-2026-11-10g): Prüfung in Studio, Leistung Kapitel 3

- Claude hat jetzt Zugriff auf Roblox Studio (MCP) und hat alle drei Kapitel im laufenden Spiel angesehen.
- **Leistung:** Beginnt Kapitel 3, wird die alte Welt (`workspace.Level1`: Straße, Wald, Haus) nach `ServerStorage`
  gelegt (`storeOldWorld` in `src/kapitel2/server/Kapitel3.lua`). Vorher ~44.000 Teile gleichzeitig, jetzt ~18.000.
  In Studio getestet mit den Teststarts „kapitel3“ und „huette“ (keine Fehler). **Nicht getestet:** der normale Weg
  durch die Tür hinter dem Regal und ein Durchlauf zu zweit.
- Übrige erzeugte Figur aus dem Workspace von Place1 nach `ServerStorage.KI_Spieler_Originale` verschoben
  (`Gen_Spieler1_Rest_aus_Workspace`). Der Studio-Ort muss dafür gespeichert werden.
- **Offen (gefunden, nicht behoben):**
  - Sprachaufnahmen `erzaehler_21`, `erzaehler_22`, `sarp_07_my_name` laden nicht („Asset is not approved“).
  - Meldung `rbxassetid://203785492 … Asset type does not match` beim Start: kommt weder im Code noch im Ort vor
    (vermutlich Studio/Plugin, nicht das Spiel).
  - Grafik: Die Welt besteht nur aus Klötzen (keine MeshParts außer den Figuren). Plan: Möbel/Bäume/Auto als
    erzeugte Modelle, eigene Oberflächen – Wohnzimmer als Probe.

## 0000. NEU 10. November (Version K2-2026-11-10f)

- **Animationen für die KI-Figuren geprüft und angepasst:**
  - Spielerfiguren: normale Roblox-Animationen (Animate-Skript) laufen, Arme hängen beim Stehen, schwingen beim Laufen.
  - Sarp1 (Kapitel 1): Gehanimation jetzt `913402848` (die alte `507777826` bewegt die Arme nicht, sie blieben
    abgespreizt). Kopf-Neigen am Autofenster geht jetzt auch bei der KI-Figur (über den Halsanker, `Cutscene.client.lua`).
  - Sarp2 (Haus, `Night.lua` → `sarpWalk`, auch für die Patrouille in `Escape.lua`): Gang mit Hüfte, Knien, pendelnden
    Armen und Ellbogen, Schritt passt zum Tempo (3,2 Studs pro Doppelschritt).
  - Biest: `Beast.pose` passt zu den neuen Gelenken (in Studio gemessen und angeschaut).

### Version K2-2026-11-10e

- **Sarp als KI-Figuren** (`assets/sarp`, Rojo → `ReplicatedStorage.Sarp`): `Sarp1` (der Fremde, Kapitel 1, `Stranger.lua`,
  behält Roblox-Gelenke für die Zwischensequenz-Animationen), `Sarp2` (das Monster im Haus, `SarpStage2.lua`, Motor6D,
  Fliegen, Glühen, verdrehter Hals), `Biest` (Kapitel 3/Kapitel 1, `Beast.lua`: 15,5 Studs, Gelenke unter den alten Namen,
  unsichtbare `Root` 0,5 über den Füßen, `Beast.HEAD` wird gesetzt, Maul über FaceControls). Gemeinsames Vorbereiten:
  `src/shared/RealFigure.lua`. Fehlt eine Datei → alte gebaute Figur.
- **Charakterliste** (Testmenü, `charaktere`): alle 9 Figuren mit Namensschild, Kamera fährt durch (`Figuren.runList`).
- **Lobby:** beim Einsteigen ins Auto wird man zur Spielerfigur (Fahrersitz = 1, sonst 2), beim Aussteigen wieder eigener
  Avatar (`CarQueue.lua`, `default.project.json` hat jetzt `ReplicatedStorage.Spieler`).
- **Wichtig:** Kommen neue .rbxm-Figuren dazu, während Rojo verbunden ist, fehlt ihnen die Form (MeshId) – einmal
  Disconnect/Connect, dann ist alles da.
- `Wagners.fromStudio`: Gegenstände in der Hand werden immer in der Welt angebracht (sonst sitzen sie schief).
- Kleid beim Laufen geprüft (Mrs. Wagner, Lucy): nichts sticht durch.
- In Studio getestet: Sarp2 und Biest mit echtem Code (Größe, Gelenke, Laufpose), Charakterliste im Play-Modus.
  Nicht getestet: Sarp1 in der echten Kapitel-1-Zwischensequenz, Biest-Jagd in Kapitel 3, Lobby-Einsteigen.

### Version K2-2026-11-10c

- **Feste Spielfiguren** statt eigenem Avatar: `assets/spieler/Spieler1.rbxm` (Fahrer: junger Mann, dunkelblaue Jeansjacke – seit 10e, vorher olivgrün wie Sarp) und
  `Spieler2.rbxm` (Beifahrerin: junge Frau, grauer Hoodie), KI-erzeugt, 5,6 bzw. 5,3 Studs. Rojo → `ReplicatedStorage.Spieler`
  (spiel, kapitel2, level). `src/shared/PlayerFigure.lua`: `load(player)` tauscht kurz `StarterPlayer.StarterCharacter`
  und ruft `LoadCharacter` (benutzt in `ForestWalk.spawnWalker`, `Figuren.lua`); `template(player)` für die Auto-Puppen in
  Kapitel 1 (`Main.server.lua` buildPuppet). Zuordnung: Attribut `Figur` (Beifahrer = 2, sonst nach Reihenfolge).
  Fehlt der Ordner → eigener Avatar wie früher.
- In Studio getestet: Figur lädt als Spielfigur, läuft mit Laufanimation (Beine schwingen, normales Tempo).
  Nicht getestet: im echten Spielablauf (Ich-Sicht, Auto-Puppe in Kapitel 1, Duo).
- Originale liegen in der neuen Studio-Baseplate unter ServerStorage.KI_Spieler_Originale (nur in dieser Sitzung, nicht gespeichert).

### Version K2-2026-11-10a

- **Blick natürlicher** (`Scene.lua` updateNecks): Ziel wird von der Körpermitte aus gemessen, Oberkörper (Waist)
  dreht 35 % mit (max. 35°), Kopf den Rest (max. 60°), Neigung max. 25°, ruhigeres Nachziehen. Bei „puppet“ (Kapitel 3)
  werden Hals und Taille einmal gerade gestellt.
- **Richard zeigt zur Treppe** (`actions.point` in `Kapitel2.lua`): Arm auf der Treppenseite, weich gehoben (Tween),
  wirklich in Treppenrichtung, nach ~4 s wieder runter.
- **Laufwege** (`walkPath` in `Kapitel2.lua`, gilt für alle Szenen über `ctx.walkPath`): Ecken als Bögen (max. 1,6 Studs),
  allmähliches Drehen, weiches Anlaufen/Abbremsen, Schritte nach Strecke, Knie beugen sich.
- **Kerze** neu und detailliert: `src/shared/CandleModel.lua` (Messingteller mit Rand und Fingerring, Tülle, Wachstropfen,
  Docht mit Glut, Flamme aus Hülle/Kern/blauem Fuß). Benutzt für die Kerze im eigenen Bild (`Scene.lua`), an der Spielerhand
  (`giveCandle`) und bei Mrs. Wagner (`holdCandle`). Die Flamme im eigenen Bild züngelt.
- **Nicht in Studio getestet** (Studio war nicht verbunden): alles aus diesem Abschnitt.
- Handy: kein sichtbares Handy, nur Handylicht (Taste F schaltet Kerze + Handylicht).

## 000. NEU: Realistische Familie (Version K2-2026-11-09j)

- **09i/09j:** Sprechen sichtbar: `Speech.onSay` (Speech.lua) meldet jeden Satz; `Scene.lua` (updateNecks) lässt den Kopf
  des Sprechers im Satzrhythmus nicken/neigen und bewegt den Mund (FaceControls `JawDrop`, `Left/RightLowerLipDepressor`).
  Die KI-Köpfe haben FaceControls, die das Gesicht direkt im Modell bewegen (ohne Gesichtsknochen) – Neu-Erzeugen war
  nicht nötig. Stimmen-Emitter für Lucy/Tommy waren falsch zugeordnet (behoben).

- **09h:** Lucy neu erzeugt (altes Nachthemd hatte fleckige beige-rosa Textur). Alte Version in Place1 unter
  ServerStorage.KI_Figuren_Originale.Gen_Lucy_alt_fleckig.

- **09g:** Figuren-Dateien verschlankt (ohne Kleidungs-Käfige/WrapTarget, Metall-Texturen, InitialPoses, Ragdoll-Teile;
  ~200 statt ~550 KB je Figur). Sie liegen jetzt in **ReplicatedStorage.Wagners** (nicht mehr ServerStorage), damit
  `src/kapitel2/client/FigurenVorladen.client.lua` sie schon beim Spielstart (während Kapitel 1) vorladen kann.
  Meldungen „Asset content representation is being generated“ = Roblox verarbeitet frisch hochgeladene Dateien noch;
  verschwinden von selbst. Originale (ungekürzt) liegen in Place1 unter ServerStorage.KI_Figuren_Originale.


- Mrs. Wagner, Mr. Wagner, Lucy und Tommy sind jetzt **KI-Avatare** (Roblox `generate_avatar` über das Studio-MCP),
  gespeichert als `assets/figuren/*.rbxm`. Rojo legt sie nach `ServerStorage.Wagners` (in `spiel.project.json`
  und `kapitel2.project.json`). `Wagners.build*` nimmt automatisch diese Figuren, sonst die alten Klotz-Figuren.
- `Wagners.fromStudio`: Größe angleichen (`FIGURE_HEIGHT`), Gelenke (AnimationConstraint an Knochen) → Motor6D,
  Rig-Attachments umbenannt (sonst löst der Humanoid Hals/Schultern), Arme aus der T-Haltung nach unten (`relaxArms`),
  Kerze/Puppe/Bild erst nach dem Einsetzen in die Welt anbringen.
- `FigurenMeshes.lua`: Modell-IDs aller Körperteile. Falls Rojo beim Live-Sync die MeshId nicht setzen darf,
  baut `repairMeshes` die Teile per `AssetService:CreateMeshPartAsync` neu.
- In Studio getestet (per MCP, Edit-Modus): Laden, Größe, Gelenke, Sitzen, Gegenstände in der Hand, Reparatur ohne MeshIds.
  **Nicht getestet:** echter Rojo-Live-Sync der .rbxm-Dateien und das Spiel im Play-Modus.
- Sarp ist noch die alte Figur (kommt als Nächstes).

## 00. NEU am 9. November (Version K2-2026-11-09e)

- **Ganzes Spiel am Stück:** `spiel.project.json` (beim User auf Port 34872). Kapitel 1 → 2 → 3 ohne Neustart.
  Kapitel 2 wartet auf das Ende von Kapitel 1 (`Cutscene.Finished`), räumt Kapitel 1 weg und startet.
- **Testmenü (nur Studio, Taste O, Knopf unten links):** `src/spiel/` + `src/shared/TestStarts.lua`. Startpunkte:
  Kapitel 1, Haustür, nach dem Verstecken, Flucht, Schlüssel, Ritual, Hütte, **Figuren ansehen** (Familie auf einer Bühne,
  Kamera fährt von Figur zu Figur; N = nächste, B = frei). `Config.TEST_AUTOSTART` = sofort dort starten (ohne Menü).
- **Inventarleiste** unten in der Mitte: `src/shared/Inventory.lua` (Kerze, Axt, Chemikalien, Pulver, Schlüssel, Handy).
- **Stimmung/Leistung:** `src/shared/Mood.lua` (Vignette, Schatten nur für die nächsten 8 Lichter, schaltet selten um),
  `Parts.optimize` (kleine Teile ohne Schatten, kein CanTouch), neues Licht in `World.lua` (kühler, Nebel sichtbar).
- **Figuren:** echte Katalog-Haare (`HAIR` in `Wagners.lua`, Sarp in `Stranger.lua`), Fallback = alte Klötze.
  Mrs. Wagner und Lucy: rote Mundwinkel, **bodenlanges Kleid/Nachthemd** (`longDress`), Beine schwingen nicht (`StepScale` 0),
  untere Stufen werden beim Sitzen/Knien ausgeblendet (`DressLower`).
- In Studio getestet (vom Claude-Agenten per Bildschirmsteuerung): Kapitel 1 (Ende „weiterfahren“) und Übergang zu Kapitel 2
  ohne Skriptfehler; Figuren-Ansicht. **Nicht** getestet: Laufen, Klopfen und alles danach (Tastatur ging nicht, Bildschirm gesperrt).

## 0. NEU seit 6. November: Kapitel 3 und Audio

### Wichtige Änderungen gegenüber unten
- Rojo liegt beim User jetzt in `~/Downloads/rojo`, Projektordner `~/Documents/roblox-neu`.
- Regeln: keine Screenshots/Dateien schicken; `Config.BUILD` bei jeder Änderung hochzählen;
  Sounds sind jetzt dran (die alte Regel „Audio ganz am Ende“ ist erledigt).
- Kapitel 2 ist fertig und geht nahtlos in Kapitel 3 über.
- `Config.TEST_START_KAPITEL2 = ""` (Anfang Kapitel 2) (weitere: `""`, `"nachVerstecken"`, `"tuer1"`, `"huette"` = direkt bei der Hütte).

### Änderungen 9. November (K2-2026-11-09a)
- Verfolgung: dichtere Atmosphäre (`brighten(true, "chase")`), zwei Nebel-Emitter ziehen mit dem Spieler mit, mehr Bodennebel am Weg (`ForestDressing.lua`).
- Ritual: Familie dreht die Köpfe nicht mehr (kein `rig.stare` mehr gesetzt), Köpfe bleiben gesenkt.
- Hütte: umgekippter Stuhl neu gebaut (lag schief halb im Boden), liegt jetzt flach auf der Lehne.
- Ab 24. November kann der User wieder Sounds hochladen; Sammeldateien bis dahin vorbereiten.

### Kapitel 3 – Ablauf
1. Karte „KAPITEL 3“, Ritual im Ritualraum (Familie flüstert im Chor, Kamerafahrt, Familie schaut auf einen Punkt, nicht in die Kamera).
2. Quick-Time-Events (dodge/struggle/timing, bewusst leicht), Partner wird ggf. getötet, Flucht.
3. Sarp verwandelt sich ins Biest → Verfolgung durch den Wald (`Data.OBSTACLES`): über Stämme springen (Leertaste),
   unter Stämmen rutschen (C), Schlamm/Bach bremsen, Biest rammt einen Baum, Hinterhalt aus dem Gebüsch (A/D),
   Atem im Nacken, Blitz/Donner, rotes Leuchten wirft den Schatten nach vorn. Biest bleibt sichtbar, aber mit Abstand (MAX_GAP 22).
4. Hängebrücke über eine Felsschlucht; das Biest stürzt in der Mitte ab.
5. Kurve → **Sarps Hütte** an einer Schotterstraße (`SarpHut.lua`, sehr detailliert, Tür auf/zu, dunkel).
6. Altes Telefon, Zettel „EMERGENCY 911“, Tasten in der Welt anklicken → Polizei-Anruf.
7. Optionale Halluzinations-Jumpscares am **Spiegel** und am **Foto**; mindestens einer muss gesehen werden, bevor das Bett geht.
8. Bett → „Etwas später …“, Blaulicht, Klopfen, Polizeiauto fährt weg, „ENDE“.

### Kapitel-3-Dateien
| Datei | Zweck |
|---|---|
| `src/kapitel2/server/Kapitel3.lua` | Server: Ablauf, Wald/Weg/Schlucht/Terrain, Brücke, Hütte, Telefon, Bett, Ende, Teststart `huette` |
| `src/kapitel2/client/Kapitel3.lua` (~4000 Z.) | Client: Kamera, Rig-Animationen, QTE, Verfolgung + Hindernisse, Telefon-UI, Jumpscares, Polizeiauto, Ende |
| `src/kapitel2/server/SarpHut.lua` | Die Hütte + Hof |
| `src/kapitel2/server/ForestDressing.lua` | Farne, Pilze, Steine, Nebel usw. am Weg |
| `src/shared/Kapitel3Data.lua` | Gemeinsame Werte (Weg, Hindernisse, QTE-Zeiten, Ende-Zeitplan) |
| `src/shared/Kapitel2Dialogue.lua` | Texte, auch `KAPITEL3` (Polizei-Anruf usw.) |
| `tools/make_kapitel3_audio.py` | Erzeugt die selbstgemachten Kapitel-3-Sounds nach `assets/audio/kapitel3` (numpy + ffmpeg) |

**Nichts davon wurde in echtem Studio getestet** – nur Syntax-Prüfung und eigene Mock-Tests.

### Audio – Stand 8. November
- IDs stehen in `Config.SOUNDS` (leer = Sound fällt weg). Listen von IDs = mehrere Ebenen gleichzeitig (Flüster-Chor).
- Sprachdateien Sarp (01–19) und Erzähler (01–29) sind hochgeladen und eingetragen (`Config.VOICE_LINES`).
  Die Kapitel-3-Sätze (`k3_*`, Polizei-Anruf usw.) haben noch **keine** Aufnahmen.
- Aus `assets/audio/kapitel3` (55 Dateien) ist **noch nichts hochgeladen**. Einige Slots nutzen Toolbox-IDs vom User.
- Aus `assets/audio` fehlen noch: knock, twig_snap, house_creak, forest_wind_loop, leaves_rustle, tree_creak,
  swing_creak_loop, shutter_rattle_loop, radio_voices, owl_hoot, wolf_howl, raven_caw, fox_scream,
  heartbeat_loop, scared_breath_loop, step_gravel, step_dirt, step_wood.
- **Upload-Grenze:** Uploads klappen gerade nicht („Hochladen fehlgeschlagen“). Der User hat sich mit Ausweis verifiziert.
  Erster Upload war am 24. Okt. Löschen gibt keinen Platz zurück.
- **Geplante Lösung (noch nicht gebaut):** viele kurze Sounds zu wenigen **Sammeldateien** zusammenschneiden und im Spiel
  per `Sound.PlaybackRegion` nur das passende Stück abspielen. Schleifen (Feuer, Sirene …) bleiben einzelne Dateien.
  Alternative: Sounds aus der Studio-Toolbox (ohne Schloss = öffentlich) – zählen nicht zur Grenze.

---

## 2. Ziel des Projekts

- Roblox-Horrorspiel „Die letzte Nacht“ (Arbeitstitel), Fears-to-Fathom-Stil, **Solo oder Duo**.
- Gebaut mit **Rojo** (Code in `src/`), Teile sind getrennt testbar:
  - Lobby: `default.project.json` (`rojo serve`)
  - Kapitel 1 „Die Fahrt“: `level.project.json` (Port 34873)
  - Kapitel 2 „Die Wagners“: `kapitel2.project.json` (Port 34872 beim User, README nennt 34874)
  - Am Ende sollen Lobby und Kapitel zusammengeführt werden (noch nicht gemacht).
- Der User ist Anfänger auf dem Mac, testet mit `~/Desktop/rojo serve kapitel2.project.json --port 34872`, dann in Studio **Connect** und **Play**.

### Geschichte (vom User festgelegt)
- Sarp ist ein Dämon, die Familie Wagner ist besessen. Anfangs wirkt Sarp böse, später stellt sich
  heraus, dass die Wagners böse sind. Am Ende muss man fliehen.
- **Für den DLC (NICHT in Kapitel 2 erzählen):** Sarp wurde von der Familie erschaffen. Richard war
  die ganze Zeit auf ihrer Seite, erkennt jetzt, dass es nicht mehr gut ist, und lässt die Spieler gehen.
- Kapitel 2 endet, wenn man aus dem Haus ausbricht (nur die Spieler selbst; über den Ritualraum).

### Regeln und Vorlieben des Users
- Nur auf Branch `claude/optimistic-bardeen-4tmohk` entwickeln und pushen. **Kein PR**, außer verlangt.
- Commits enden mit den Attribution-Zeilen, die die Umgebung vorgibt (`Co-Authored-By …` und
  `Claude-Session: https://claude.ai/code/session_01GviBXdi7ntk81fPhdjJLgL`). Keine Modell-IDs in Commit-Texten außerhalb dieser Zeilen.
- **Vorschau-Bilder nur auf Wunsch** (Ausnahme: Baupläne hat er ausdrücklich verlangt).
- **Audio kommt ganz am Ende**, erst Gameplay. Die Sound-Slots in `src/shared/Config.lua` (`Config.SOUNDS`) sind leer, Dateien liegen in `assets/audio`, ein paar Stimmen in `assets/voice`.
- Den ElevenLabs-Wasserzeichen-Ton soll ich **nicht** entfernen (wurde abgelehnt).
- Antworten auf Deutsch, einfach, mit konkreten Testschritten.

---

## 3. Status (was fertig und eingebaut ist)

### Kapitel 2 – Ablauf
1. **Ankunft:** Klopfen, Mrs. Wagner (Kerze), Mr. Wagner, Hereinbitten, Haus erkunden, Kerzen, Schlafen gehen (03:17).
2. **Erste Nacht** (`Night.lua`): Mrs. weckt euch, Abendessen (Familie sitzt am Tisch, Kinder Lucy und Tommy), Klopfen, Familie flieht, **Verstecken** (22 s; Schrank, Tisch, Vorhang), Sarp (zweite Gestalt) sucht, Jumpscare bei Fund, bis zu 5 Runden.
3. **Axt:** Richard schickt einen in den Keller; die Axt liegt jede Nacht an einem von **6 Plätzen** im Keller (Server-Output: `[Kapitel2] Die Axt liegt: …`). Damit **Tür 1** aufbrechen (jetzt: die Tür zu **Großmutters Zimmer** im langen Flur oben).
4. Währenddessen läuft Sarp patrouillierend, verfolgt (sieht Spieler mit Licht, 26 Studs), Schaden 25 / Treffer; F = Licht aus, dann sieht er einen nicht.
5. **Die Flucht** (`Escape.lua`, startet, wenn jemand Großmutters Zimmer betritt):
   - Richard am Pult erklärt (ohne Spoiler), jeder bekommt eine **rote Kerze**, keine Taschenlampe mehr.
   - Suchen: **Chemikalien** und **Schießpulver**, je 2 Stück an 2 von 6 möglichen Plätzen (auf Tischen/Kisten); nimmt man eins, verschwindet das andere. Zu zweit trägt jeder nur eins. Liste oben links.
   - **Sarp ist die Hauptgefahr:** läuft durchs ganze Haus (EG, Keller, langer Flur oben), bemerkt rotes Licht (26), im Dunkeln 12, schleichend 8, hört, wer nicht schleicht (16). Großmutters Zimmer ist sicher.
   - **Familie** (Mrs., Lucy, Tommy) taucht seltener auf (erst nach 45 s, dann alle 40–65 s), packt einen → **Quick-Time-Event** (10× tippen in 4 s: E, Leertaste oder Knopf). Misslingt es: −1 Herz. Packt sie einen, kommt Sarp zu dieser Stelle.
   - Am Pult ablegen → zusammenbauen → Ladung an den Safe → **Richard geht vorher raus** → Lunte mit der Kerze anzünden → 5 s verstecken → **Explosion** (Safetür fliegt weg, Kerzen weg, Sarp rennt hoch, läuft nur einmal durch das Zimmer).
   - Danach **11 rote Kerzen** als Weg, Schlüssel aus dem Safe, **Schleichen (C)**, Sarp tödlich im EG.
   - Schlüssel öffnet das **Regal vor dem Geheimgang** (Vorratskeller) → **Ritualraum** → Bild sofort schwarz („Der Ritualraum … Fortsetzung folgt“).
6. **Herzen:** 3 pro Spieler für das ganze Kapitel (Attribut `Hearts`, oben rechts ♥♥♥). −1 bei Sarp-Treffer/Gefundenwerden, Familie-Griff, Explosion ohne Versteck, Sterben. Bei 0: **Game Over** (Knopf „Nochmal versuchen“ → wieder 3 Herzen).
7. **Verstecke** überall im Haus (Schränke in Gästezimmer, langem Flur, Salon, Wohnzimmer, Waschkeller + Esszimmer + drei in Großmutters Zimmer). Raus: **E / Leertaste / Knopf „[E] Rauskommen“** (Remote `LeaveHide`). Versteckt man sich vor Sarps Augen, schaut er dort nach.

### Tasten
E = Aktion/Verstecken/Rauskommen/QTE, F = Kerze/Licht an/aus, C = Schleichen (nur Flucht), Leertaste = QTE/Rauskommen.

### Teststart
`Config.TEST_START_KAPITEL2` in `src/shared/Config.lua` – **steht gerade auf `"tuer1"`** (man erscheint direkt in Großmutters Zimmer bei Richard).
- `""` = normaler Start vor der Haustür
- `"nachVerstecken"` = direkt nach dem Verstecken im Esszimmer (Richard, Axt)
- `"tuer1"` = Flucht

### Wichtig: Nichts davon wurde in echtem Roblox Studio getestet
Alles lief nur in meiner Mock-Testumgebung (siehe Abschnitt 7). Der User testet gerade.

---

## 4. Aktive / wichtige Dateien

| Datei | Zweck |
|---|---|
| `src/kapitel2/server/Kapitel2.lua` (~1100 Zeilen) | Start, Remotes (`SceneEvent`, `SceneChoice`, `Light`, `Sneak`, `LeaveHide`, `Qte`, `Restart`), Spawn, Kerze (normal/rot/none), Herzen/Game Over, Türen, Betten, Szenen; Teststart |
| `src/kapitel2/server/Night.lua` (~1350) | Erste Nacht: Aufwachen, Essen, Verstecken, Axt, Tür 1 aufbrechen, Patrouille, Familie-Erscheinungen; ruft am Ende `Escape.run` |
| `src/kapitel2/server/Escape.lua` (~1320) | Die Flucht: Items, Pult/Safe/Bombe, Explosion, Sarp-Jagd/Suche, Familie + QTE, Kerzenweg, Schlüssel, Regal, Ritualraum |
| `src/kapitel2/server/Mansion.lua` (~1730) | Das Haus (Räume, Wände, Türen, Möbel), `Mansion.point`, `Mansion.escape` (Safe, Pult, Verstecke, Fundorte, Wege), `Mansion.axeSpots`, `Mansion.hideSpots` |
| `src/kapitel2/server/Furniture.lua`, `HouseInterior.lua` | Möbel (Bett, Schrank, Versteck-Schrank, Pult …), Treppe/Halle/Kerzen |
| `src/kapitel2/server/Wagners.lua` | NPCs (Mrs., Mr., Lucy, Tommy), Sitzen/Aufstehen, Laufen |
| `src/kapitel2/server/SarpStage2.lua` | Sarps zweite Gestalt (Modell + Kopfdrehung) |
| `src/kapitel2/client/Scene.lua` (~1240) | Anzeige: Kerze/Licht, Herzen, Game Over, QTE, Aufgabenliste, Schleichen, Jumpscare, Nachrichten vom Server |
| `src/shared/Kapitel2Dialogue.lua` | Alle Texte (Englisch gesprochen): Szenen, `NIGHT_*`, `ESCAPE_INTRO`, `ESCAPE`, `FAMILY_ANGRY`, `SARP_*` |
| `src/shared/Config.lua` | Sounds (leer), Stimmen, `TEST_START_KAPITEL2` |
| `src/level/server/House.lua`, `World.lua`, `ForestWalk.lua` | Von Kapitel 1 mitgenutzt (Hof, Welt, Spawn); `House.lua` hat ein Loch im Hof über der Kellertreppe |
| `docs/konzept/wagners.md` | Konzept: Geschichte, Nacht, Flucht, Balance |
| `docs/konzept/hausplan_flucht.png` | Bauplan: Fundorte (C = Chemikalien, P = Pulver), Verstecke (V), Kerzenweg, Großmutters Zimmer |
| `docs/konzept/hausplan_keller_axt.png`, `hausplan_nacht.png` | Axt-Plätze, Verstecke im Esszimmer |

Koordinaten im Haus: `Mansion.point(x, y, höhe)` mit Plan-Koordinaten; Stockwerke `Mansion.FLOORS` = `K` (-8.3), `E` (1.712), `O` (11.6).

---

## 5. Änderungen in dieser Session (grob chronologisch)

- Frühere Phasen (Kurzfassung): Haus gebaut und mehrfach auf Überlagerungen geprüft, Treppe neu (steiler, Platz vor der ersten Stufe), Kellergeländer, Türen/Betten/Schlafen, NPC-Figuren (wieder „blockig wie die Kinder“), Fehlerausgabe auf dem Ladebildschirm, Konversation robuster.
- **Erste Nacht** gebaut: Wecken, Essen, Klopfen, Verstecken (Schrank/Tisch/Vorhang), Sarp Stufe 2, Jumpscares, Axt, Tür 1 → schwarz.
- Sarp als Patrouille mit lauten Schritten, Verfolgung + Schaden, F = Licht aus, Familie erscheint komisch.
- Kerzenlicht heller, Teststart `"nachVerstecken"`.
- Familie sitzt richtig am Tisch (`Wagners.sit/stand`).
- **Überlagerungen** behoben: Rasenplatte schwebte in der Kellertreppe (`House.lua` Loch), schwebende Fußleiste, Betten/Schrank/Badewanne in Wänden, Tapete-Probleme, flackernde Flächen (26 → 1).
- **Axt** an 6 zufälligen Kellerplätzen; Bauplan dazu.
- **Familie** erscheint nur an geprüften freien Stellen, blendet ein/aus, dreht sich mit.
- **Flucht** komplett gebaut (`Escape.lua`), neue Texte, rote Kerzen, Schleichen (C), Bauplan `hausplan_flucht`.
- Teststart `"tuer1"` direkt in den Raum.
- **Raumtausch:** Tür 1 = Großmutters großes Zimmer (rot/gedämpft beleuchtet, Pult, Safe unter dem Bild, 3 Verstecke), kleines Galerie-Zimmer = abgeschlossene Kammer.
- Sarp = Hauptgefahr (ganzes Haus), Familie mit **QTE**, Verstecke per Taste verlassen.
- **Herzen/Game Over**, Familie seltener + Sarp kommt zur Griff-Stelle, Verstecke im ganzen Haus, Richard geht vor der Explosion, 2× jedes Item auf Möbeln, weniger Kerzen, sichtbarer E-Knopf.
- `/session-start-hook` wurde angefangen (Rojo und Luau als mögliche Abhängigkeiten geprüft), aber **vom User abgebrochen – es existiert kein Hook**.

---

## 6. Fehler, die passiert sind (und wie sie gelöst wurden)

Echte Roblox-Fehler (vom User gemeldet):
- `Tile` ist kein Material → `CeramicTiles`. Die Mock-Umgebung prüft Enums jetzt gegen `api.json`.
- „Infinite yield … Kapitel2“ → Remotes werden zuerst angelegt, Bau in `xpcall`, Status auf dem Ladebildschirm.
- TTS **FilteredText**: „You'll meet them tomorrow“ wurde gefiltert → umformuliert („You'll see them at breakfast“). **Risiko:** auch „black powder“ könnte gefiltert werden.
- Treppe: User meldete mehrfach „nicht behoben“; echte Ursache: kein Platz vor der ersten Stufe → neues Design (steiler, ab z -10.6, Rampe).
- Kellergeländer ragte in die Küche; Hügel-Terrain im Keller; schwebende Möbel/Bilder vor Fenstern → per Analyse-Skripten behoben.
- NPC-Look: „zu rund/natürlich“ → zurück zum früheren blockigen Stil.

Fehler in meinem Code / Tests:
- `if not completed or handleCatch()` kurzgeschlossen → `handleCatch()` vorher aufrufen.
- Endlosschleifen in der Mock-Umgebung (synchrones `task.spawn`) → `STOP_AT`.
- Sarp jagte trotz Licht aus → Dunkle Spieler werden nie erkannt.
- Neu in dieser Session: `enterEscape` war beim Aufruf noch `nil` (Wartschleife eingebaut); Schlüssel-Prompt war zu früh aktiv; Sarp-Rundgang wählte Punkte auf falschem Stockwerk (jetzt `nearestOnFloor`); Game-Over wurde durch „retry“-Nachricht überschrieben (jetzt `restart = true`); fehlendes `MaxHealth` im Mock.
- Teststart `"tuer1"` setzte erst in die Halle → jetzt direkt im Raum.

Bekannte Einschränkungen der Mock-Tests: `PivotTo` auf Modellen, `Humanoid.MoveDirection`, Raycasts und Pathfinding sind nicht echt.

---

## 7. Test- und Hilfswerkzeuge (WICHTIG: gehen mit der Sitzung verloren)

Die Werkzeuge lagen nur im Scratchpad dieser Sitzung (`/tmp/claude-0/…/scratchpad`) und sind im neuen Chat **weg**:
- `luau` / `luau-analyze` / `luau-compile` (aus `https://github.com/luau-lang/luau/releases/latest/download/luau-ubuntu.zip`)
- `rojo` (Linux-Binary, `https://github.com/rojo-rbx/rojo/releases/download/v7.4.4/rojo-7.4.4-linux-x86_64.zip`; `rokit.toml` nennt 7.7.1)
- `preview/` mit Mock-Roblox-API (`mock4–6.luau`), `build.py` (setzt Module + Test-Ende zusammen), Analyse-Skripte (`zfight`, `floating`, `checks`, `pierce`), `mansion.html` (three.js-Renderer), `plan_escape.py` (Bauplan → PNG)
- `api.json` (Roblox-API-Dump für Enum-Prüfung)

Was im neuen Chat ohne den Mock noch geht:
- Syntax prüfen: `luau-compile --null datei.lua`, `luau-analyze datei.lua`
- Bauen: `rojo build kapitel2.project.json -o k2.rbxl`
- Alles Spielerische nur noch **in Studio** testen (User) oder einen neuen Mock schreiben.
- Die Baupläne (`docs/konzept/*.html/png`) liegen im Repo; die Generator-Skripte (`plan_*.py`) nicht.

---

## 8. Nächste Schritte

- **Kapitel 1 bleibt vorerst so, wie es ist** (Entscheidung des Users, 11. November, Stand `K2-2026-11-11f`: dichter Wald,
  neuer Auto-Innenraum, Laternen mit Schatten, Innenlicht). Nicht weiter daran bauen, außer der User meldet Fehler aus
  seinem Test oder wünscht ausdrücklich etwas Neues. Testen: `rojo serve spiel.project.json` (NICHT nur `rojo serve` –
  das startet die Lobby), dann Testmenü Taste 1.

- **ALS NÄCHSTES: Shop, Tod, Münzen, Abfahrt** – alle Wünsche des Users (11. November) stehen genau in
  `plan_shop_spielfluss.md`: 2 Herzen (Gamepass 3 Hearts), Game Over → Lobby oder Revive 30 R$ (auch für den Freund
  bezahlen, Fenster beim Freund), im Spiel nur Herzen kaufbar, Münzen + 2×-Münzpass, Snacks (Münzen oder Robux),
  Supervision-Pass, starke Taschenlampe, Skins, Abfahrt 3 s / 20 s mit schwarzem Bildschirm und Cancel, Parkplatz
  sperren (offene Frage), Lobby-Auto mit Innenraum aus Kapitel 1. Noch nichts davon gebaut.

- **Später: Grafik-Auswahl „Hoch / Niedrig“** (Wunsch des Users, 11. November). Spieler wählen im Menü: Hoch = dichter Wald
  mit echten Tannen wie jetzt, Niedrig = weniger Tannen (nur auf diesem Gerät ausblenden, z. B. per
  `LocalTransparencyModifier`) für schwache Handys. Die Bäume baut der Server – die Auswahl muss also auf dem Client wirken.

1. **User-Rückmeldung aus dem Studio-Test abwarten** und Fehler beheben. Besonders prüfen:
   - Laufen NPCs/Sarp mit `PathfindingService` sinnvoll (Türen, Treppen, nicht durch Wände)?
   - Funktioniert `Humanoid.MoveDirection` auf dem Server für „Sarp hört einen“?
   - Safe-Tür fliegt weg (Welds/Velocity), Rauch, Explosion sichtbar?
   - ProximityPrompts (Verstecke, Items, Pult, Safe, Regal), QTE, Herzen/Game Over, Sneak-Knopf.
   - Balance: Sarps Tempo (3.4 Patrouille, 7.2 Jagd), Familie-Häufigkeit, Sichtweiten.
   - TTS-Filter für neue Sätze.
2. **Fortsetzung** nach dem Ritualraum (User will das als Nächstes, Ideen vorher erfragen): mutierter Sarp, Ende von Kapitel 2 (nur Spieler brechen aus, Story-Wahrheit bleibt für DLC).
3. Später / offen:
   - **Audio** füllen (Slots in `Config.SOUNDS`, u. a. neu: `fuse`, `explosion`, `sarpRoar`, `scream`, `heavyKnock`, `doorBurst`, `sarpStep`, `sarpBreath`, `jumpscare`), ElevenLabs-Stimmen.
   - Herzen auch über **Kapitel 1 und Lobby** speichern (jetzt nur Kapitel 2, Attribut `Hearts`).
   - Lobby und Kapitel zusammenführen.
   - `Config.TEST_START_KAPITEL2` wieder auf `""` setzen, wenn Testphase vorbei ist.
   - `sarp_07` (offen aus früherer Planung).
   - Optional: SessionStart-Hook (`.claude/hooks/session-start.sh`) für Rojo/Luau – war angefangen, wurde abgebrochen.

## 25c (25.11.2026): schneller Start aus der Lobby

Countdown 3 s statt 10, Schwarzblende nach 3 s, Wechsel ins Spiel direkt danach (CarQueue.depart), das Auto faehrt im Hintergrund weiter. Achtung: Studio "Beta-Gaestehaus" mit `rojo serve` enthaelt das Spiel, nicht die Lobby: vor dem Hochladen immer das richtige Projekt nehmen. Echter Wechsel und Duo sind nicht getestet.

Hochgeladen (25.11., mit OK des Users, privat): Lobby -> Beta-Gaestehaus, Spiel -> Spiel, beide 25c. Inhalt danach aus der Cloud geprueft. Zielgruppe unveraendert (PRIVATE).

## 25d (25.11.2026): 13 Punkte nach dem Spielen
- Kapitel 1: Nachtlicht und Dunst (World.setupLighting(drive)), Scheinwerfer weicher. Nur ohne keepRadius.
- Haus etwas dunkler (Scene.lua HOUSE_*), Sarps Aura schwach (SarpStage2.addAura, kein Umriss mehr).
- Bett: erst Bettkante, dann aufs Kissen (Kapitel2.lieDown, Client "bed"), Decke ueber dem Koerper, Figur wird ausgemessen.
- Sofas neu (Furniture.sofa, pillow), Sitzgruppe zum Kamin gedreht.
- Kerze: ctx.setCandleAway (Essen, Bett, Versteck), Wagners.dropCandle (Mrs. Wagner beim Essen, beim Ritual).
- Sarps Gang: sarpGait/poseSarp/settleSarp in Night.lua. Axt weg, sobald Tuer 1 offen ist.
- Familie ist sicher weg, bevor Richard kommt (flee/richardComes). Richard laeuft in Grossmutters Zimmer (Escape.lua).
- Verfolgung: 534 Baeume und 68 Huegel am Rand (Kapitel3.buildForest).
- Schlussszene: Figuren + zwei Polizisten (Kapitel3.buildOfficer, Client buildArrest, END_CAR, END_ROAD).

## 26a (26.11.2026): Schlussszene und Waldrand angesehen
- Polizei-Szene im Studio angesehen: zweite Kamera (am Auto) stand direkt hinter dem wartenden Polizisten, jetzt weiter hinten und hoeher (Client Kapitel3, road * (-10.4, 6.2, -18.8)).
- Waldrand bei der Verfolgung angesehen (Seiten, hinter der Luke): ueberall zu.
- Wald: 14.200 Teile, davon ca. 1.070 neue Randbaeume (+8 %). Echte FPS nicht gemessen (Studio lief im Hintergrund).
- Nicht hochgeladen, online ist 25c.

## 27a (27.11.2026): Figuren in der Polizei-Szene standen im Boden
- Ursache: beim Polizisten (Wagners.newBody) ist HipHeight negativ (-1.08), footOffsetOf ergab 0 statt 3.45.
- buildArrest misst jetzt jede Figur aus (Wurzel bis tiefste Sohle) und setzt FootOffset. Gemessen: alle Fuesse 0-0.06 ueber dem Boden.
- Nicht hochgeladen, online ist 25c.

## 27b (27.11.2026): Polizei-Szene schoener, Auto auf den Raedern
- Auto steckte 1,4 Studs im Boden: mit PrimaryPart lag der Drehpunkt in der Karosserie (WorldPivot wurde ignoriert). Jetzt body.PivotOffset = (0,-2,0), Abstand zum Boden 0,08.
- Kamera 1: schraeg von vorne links an der Motorhaube vorbei zur Veranda, faehrt langsam heran, Blick folgt weich dem ersten Spieler.
- Kamera 2: von der Motorhaube am Auto entlang zur hinteren Tuer, faehrt langsam heran.
- Wartender Polizist steht jetzt auf der Strassenseite vor dem Auto (R3(-6.8,-6)), nicht mehr im Bild.
- Im Studio angesehen (alle drei Einstellungen). Nicht hochgeladen, online ist 25c.

## 27c (27.11.2026): Polizisten als echte KI-Figuren
- Zwei KI-Polizisten (generate_avatar, npc): `assets/figuren/Polizist.rbxm` (begleitet die Spieler) und `Polizist2.rbxm`
  (wartet am Auto). Rojo → `ReplicatedStorage.Wagners`. WrapTargets entfernt (ca. 170 KB pro Datei).
- Server `buildOfficer(parent, figureName)` nimmt die KI-Figur ueber RealFigure (5,9 bzw. 5,8 Studs), sonst die alte gebaute.
  Nachricht "rest" schickt `officer` und `officer2`, Client nimmt fuer OfficerB `officer2` (sonst Kopie des ersten).
- Im Studio gemessen: beide Polizisten als neue Figuren in der Szene, Fuesse 0,00 ueber dem Boden, Raeder 0,08.
- NICHT angesehen (Mac war gesperrt): Aussehen der beiden Polizisten, Gang und Kopfdrehung.
- Wichtig: neue .rbxm-Figuren bei laufendem Rojo → einmal Disconnect/Connect, sonst fehlt die Form.

## 27d (27.11.2026): Sound-Sammeldateien (nur 5 Uploads)
- Alle 66 leeren Plaetze in Config.SOUNDS liegen jetzt in fuenf Sammeldateien `assets/audio/banks/sammel_1.mp3` … `sammel_5.mp3`
  (zusammen ca. 7,5 Minuten, 9 MB), gebaut von `tools/make_sound_banks.py`. Lage jedes Sounds: `src/shared/SoundPieces.lua` (automatisch).
- Schleifen liegen dreimal hintereinander, geschleift wird im mittleren Stueck (nahtlos, auch bei MP3-Versatz).
- `src/shared/SoundBank.lua`: `find(key)` -> ID der Sammeldatei + Stueck, `apply(sound, piece)` setzt PlaybackRegion/LoopRegion.
  Eingebaut in makeSound von Kapitel 1 (Cutscene), Kapitel 2 (Scene, auch Ambience) und Kapitel 3. Eigene ID in Config.SOUNDS hat Vorrang.
- Kapitel 3: `play`/`playAt` loeschen lange Stuecke (Musik am Ende, Donner) nicht mehr nach 10 s.
- 6 fehlende Sounds neu berechnet (scream_distant, heavy_knock, door_burst, fuse, explosion, secret_door_open) in `make_kapitel3_audio.py`.
- OFFEN: Die 5 Dateien hochladen und die IDs in `Config.SOUND_BANKS` eintragen. Bis dahin bleiben die Ersatz-Sounds.
- Im Studio geprueft (mit Platzhalter-ID): Stuecke und Schleifen werden richtig gesetzt, keine Fehler. Gehoert noch nichts.

## 27e (27.11.2026): Sammeldateien hochgeladen
- IDs in `Config.SOUND_BANKS`: 114057724828351, 73018740795233, 92944685604052, 95725948456743, 108798063630506.
- In Studio geprueft: alle fuenf laden (AssetFetchStatus.Success), Laengen 133.6 / 59.5 / 63.6 / 117.0 / 85.9 s = wie gebaut.
- Noch NICHT im Spiel angehoert (Zeitpunkte, Lautstaerke, nahtlose Schleifen).

## 29a (29.11.2026): neue Stimmen (ElevenLabs v3) eingebaut
- 82 Aufnahmen in `assets/voice/v3` (Sarp 32 inkl. `sarp2_*` Monster, Erzaehler/Spieler 50). `k2_hurt` wird nicht benutzt.
- Zwei Sammeldateien: `assets/audio/banks/stimmen_1.mp3` (Sarp, 88 s) und `stimmen_2.mp3` (Erzaehler, 241 s),
  gebaut von `tools/make_voice_banks.py`, Lage in `src/shared/VoicePieces.lua`.
- `Config.VOICE_BANKS`: sobald die IDs drin sind, ersetzt jede neue Aufnahme die alte gleichen Namens (Merge am Ende von Config.lua).
  Speech.lua spielt dann nur das Stueck (PlaybackRegion).
- Saetze ohne `voice`-Feld (Sarp-Fluestern, Sarp-Alarm, Kapitel-3-Sarp, Spieler-Saetze der Flucht, Tunnel) bekommen ihre
  Aufnahme ueber `Kapitel2Dialogue.VOICE_FOR_TEXT` (Kapitel2.lua say).
- FEHLER BEHOBEN: Kapitel 2/3 haben eine eigene Speech-Kopie, die nie vorgeladen hat -> dort sprach immer die Roblox-Stimme.
  Jetzt laedt Speech beim ersten Satz selbst (`preloaded`-Flag).
- Im Studio geprueft (Platzhalter-ID): Zuordnung, Stuecke, Abspielen in der Huette. Noch NICHT mit den echten Dateien gehoert.
- ACHTUNG: `sammel_4.mp3` (95725948456743, Huetten-Sounds) meldet im Spiel „Asset is not approved“.

## 29b (29.11.2026): Stimmen-Dateien hochgeladen
- `Config.VOICE_BANKS`: stimmen_1 = 72531451586630 (Sarp), stimmen_2 = 87520085669984 (Erzaehler). Laden im Spiel (geprueft).
- `sammel_4` (Huetten-Sounds, 95725948456743) wurde von Roblox wegen Regelverstoss gesperrt -> ID herausgenommen,
  dort laufen wieder die Ersatz-Sounds. Verdacht: `hallucinationFade` (schrilles Pfeifen), evtl. die sehr lauten Schreck-Toene.

## 29c (29.11.2026): sammel_4 neu gebaut
- Ohne `hallucinationFade` (schrilles Pfeifen, bleibt Ersatz-Sound), `mirrorScare`/`photoScare` 7 dB leiser und ab 6 kHz weicher
  (`LEAVE_OUT`/`SOFTEN` in `tools/make_sound_banks.py`). Stellen in sammel_1/2/3/5 unveraendert (geprueft).
- OFFEN: `assets/audio/banks/sammel_4.mp3` neu hochladen, ID in `Config.SOUND_BANKS[4]` eintragen.

## 29d (29.11.2026): neue sammel_4 eingetragen
- `Config.SOUND_BANKS[4]` = 86798705489566 (neu gebaut). Laedt im Spiel ohne „not approved“ (geprueft). Roblox kann aber spaeter noch sperren.

## 29e (29.11.2026): Stimmen der Eltern
- 64 Saetze (mrs_* 30, mr_* 34) mit ElevenLabs v3 erzeugt, dritte Sammeldatei `assets/audio/banks/stimmen_3.mp3` (198 s).
- Zuordnung ueber `Kapitel2Dialogue.VOICE_FOR_TEXT` (alle Texte gefunden), auch Familie-Angriff/-Fluestern laufen ueber say.
- OFFEN: stimmen_3.mp3 hochladen, ID in `Config.VOICE_BANKS[3]`. Kinder und Polizei: Stimmen fehlen noch.

## 29f (29.11.2026)
- `Config.VOICE_BANKS[3]` = 132875299672166 (stimmen_3, Eltern). Laedt in Bearbeitung und im Spiel (197,5 s).

Hochgeladen (29.11.2026, auf Wunsch des Users, privat): Spiel -> Ort „Spiel“ (120897114277259), Stand K2-2026-11-29f
(gebaut mit `rojo build spiel.project.json`). Cloud: updateTime 2026-11-29T16:56Z, Universe weiter PRIVATE.
Lobby unverändert seit 25c, nicht neu hochgeladen.

## 29g (29.11.2026): neue Stimmen wieder abgeschaltet
- User: im echten Spiel falsche Saetze, abgeschnitten/vermischt, stumm, verzerrt, Roblox-Stimme nur manchmal.
- Vermutung (nicht bewiesen, ich kann nichts hoeren): lange Sammeldateien (1,5–4 min) werden gestreamt, PlaybackRegion springt dann ungenau.
- `Config.VOICE_BANKS` geleert (IDs im Kommentar). Damit wie vorher: alte Aufnahmen Kapitel 1, sonst Roblox-Stimme.
- Die Sound-Sammeldateien (`SOUND_BANKS`, 1–2 min) nutzen dieselbe Technik und koennten dasselbe Problem haben – vom User noch nicht gemeldet.
- Nicht hochgeladen: online ist noch 29f (mit den kaputten Stimmen).

## 29h (29.11.2026): nur noch Roblox-Stimmen
- Entscheidung des Users: keine eigenen Sprachaufnahmen mehr, alle Figuren sprechen mit der Roblox-Text-to-Speech.
- `Config.USE_RECORDINGS = false` leert alle `VOICE_LINES`-IDs (auch die alten Kapitel-1-Aufnahmen). Dateien bleiben im Repo.
- Spieler-Antworten bleiben nur Untertitel (`PLAYER_TTS = false`).
- Nicht im Studio getestet (Allowlist), nur Code gelesen. Nicht hochgeladen.

Hochgeladen (29.11.2026, auf Wunsch, privat): 29h auf Ort „Spiel“ (nur Config.lua geaendert, im verbundenen Studio-Ort
eingesetzt und byte-genau geprueft, dann File → Publish). Aus der Cloud neu geladen: BUILD 29h, USE_RECORDINGS = false.
updateTime 2026-11-29T17:11Z, Universe PRIVATE. Studio hat danach den Ort aus der Cloud als Live-Bearbeitung geoeffnet –
dort KEIN Rojo verbinden.

## 30a/30b (30.11.2026): Shop-Karten mit Logos statt 3D-Figuren
- `src/shared/ShopLogos.lua`: 17 neue Abzeichen-Logos im Stil der Pass-Logos (aus Frames gezeichnet, kein Laden):
  4 Skins (SilverSuit, GoldSuit, GildedHorror, ShadowSarp), SportsCar, 12 Kleidungsstuecke (4 Jacken, Schal, Beanie, Cap,
  Handschuhe, Brille, Stiefel, Stirnlampe, Rucksack). Hintergrundfarben so gewaehlt, dass jedes Teil absticht (in Studio geprueft).
- `Shop.client.lua` makeCard: Karten von Skin/Clothing/Car zeigen das Logo (`thumbLogo`) und kommen nicht mehr in die `thumbQueue`
  (kein 3D-Aufbau pro Karte; im echten Shop gemessen: Karten-Viewports haben 0 Teile).
- Detailansicht rechts (Anprobe, drehbare Figur) bleibt: beim Anklicken zeigt sie sofort das grosse Logo als Platzhalter (`previewLogoFor`),
  die Figur mit dem Teil ersetzt es, sobald sie steht.
- Vorbereiten im Hintergrund (`card.warmOnly`, Worker-Schleife nach makeCard): beim Oeffnen eines Reiters werden die Figuren der Karten
  unsichtbar in den Zwischenspeicher gebaut, genau mit dem Zustand, den das Anklicken ergibt. Gemessen im echten Shop in Studio:
  Figur steht 7–9 ms nach dem Klick (Golden Suit, Beanie), Platzhalter-Logo danach weg, Karten-Viewports 0 Teile. Outfit-Sets, Packs, Starter Pack und Snacks laden ihre Karten noch in 3D.
- In Studio mit echtem Shop geprueft (Lobby gebaut, Shop geoeffnet): Karten zeigen sofort die Logos. NICHT geprueft: Anprobe-Ansicht
  (Studio-Screenshots zeigen keine ViewportFrames, auch ein Test-Wuerfel blieb unsichtbar).
- Lobby-Ort noch nicht hochgeladen (Shop gehoert zur Lobby, online ist dort noch 25c).
- Hinweis: rojo liegt jetzt unter /opt/homebrew/bin/rojo (nicht mehr ~/Downloads/rojo).

## K2-2026-12-01a – Robux-Pässe und -Produkte angelegt
- Per Open Cloud im Universe 10775593182 angelegt: 5 Gamepässe und 35 Entwicklerprodukte, Preise wie im Code (Revive 30 R$, 3× Revive 60 R$).
- IDs stehen in `src/shared/ShopCatalog.lua` (passId/productId/firstTimeProductId) und `Config.PRODUCTS`.
- Alle haben das Platzhalter-Bild `assets/shop/pass_platzhalter.png` – im Creator Hub gegen echte Bilder tauschen.
- Golden Pack: Roblox-Filter hat die Beschreibung mit „Wagner family“ zu ### gemacht → bei Roblox geändert auf „Golden suits for everyone, a gold badge and the sports car.“
- Geprüft: GetProductInfo für Stichproben (Revive, Golden Pack, Starter-Erstkauf, 3 Hearts, VIP Car) liefert Name und Preis richtig.
- NICHT getestet: echter Kauf in Studio/online (ProcessReceipt, Pass-Besitz). Lobby ist noch nicht neu hochgeladen (online 25c) – erst wenn der User es sagt.

Hochgeladen (01.12.2026, auf Wunsch des Users, privat): Lobby -> Ort „Beta Guesthouse“ (129277862104777) und Spiel -> Ort „Spiel“ (120897114277259),
beide Stand K2-2026-12-01a (gebaut mit `rojo build lobby.project.json` / `spiel.project.json`, Dateien in ~/Documents/Veroeffentlichen).
Aus der Cloud geprüft: BUILD 12-01a, Revive-Produkt 3738191543 (30 R$), Pass „3 Hearts“ 2104942729, SilverSuit productId 3738192111,
ShopLogos und Lobby-Client in der Lobby vorhanden, USE_RECORDINGS = false im Spiel. Universe weiter PRIVATE.
- Beim Überschreiben der Lobby war ein zweites Studio-Fenster „Beta-Gästehaus“ (Team-Create-Sitzung) im Weg: erst schließen, dann „Publish As“.
- NICHT getestet: echter Kauf online, Wechsel Lobby → Spiel online, Duo.

## K2-2026-12-02b – Shop: Logos für Bundles, eigene Anprobe-Seite, Seitenwechsel setzt zurück (02.12.2026)
- Bundles, Packs, Starter Pack und Kleidungs-Sets zeigen auf den Karten ein Logo (`ShopLogos`: StarterPack,
  GoldenPack, SarpVip, Everything, HikerSet, NightWalkSet, RoadTripSet); 3D lädt erst beim Anklicken.
- Detailansicht zeigt jedes Teil allein an der eigenen Figur (getragener Anzug + nur dieses Teil), nichts sammelt sich.
- Neue Seite „Try On“ (Shop-Reiter, auch der Spiegel in der Hütte öffnet sie): Anzug + Kleidung zusammen anprobieren,
  „Reset to my look“. Beim Seitenwechsel ist alles wieder ausgezogen, der Zettel rechts schließt sich.
- Podest unter den Figuren flackerte (gleiche Höhe wie Füße und Rand) – jetzt leicht versetzt.
- Starter-Pack-Vorschau zeigte den Rucksack (ist nicht drin) – jetzt die Mütze.
- Coin Boost nicht mehr kaufbar („Coming soon“): Server hatte keinen Kauf-Handler, Robux wären ohne Gegenwert gewesen.
- Rangliste in der Lobby: „Coming soon“ (das Spiel zählt noch keine Siege).
- Getestet in Studio (LobbyTest.rbxl, Play): Logos, Anprobe, Zurücksetzen beim Seitenwechsel, Spiegel → Try On,
  Podest-Höhen gemessen. 3D-Fenster selbst nur über Messwerte geprüft (Studio-Aufnahme zeigt keine ViewportFrames).
- OFFEN (großer Punkt): Das Spiel (Place „Spiel“) liest die Shop-Daten nicht. Pässe (3 Hearts, 2x Coins, Strong
  Flashlight, Supervision, VIP Car), Snacks, Wiederbelebungen und Skins wirken im Spiel noch nicht, Münzen gibt es
  für Siege noch nicht. VIP Car (Lack/Radio/Hupe) fehlt auch in der Lobby. Nicht hochgeladen.

## K2-2026-12-02c – Shop-Käufe wirken im Spiel (UNTERBROCHEN am 02.12.2026, morgen weiter)
- Neu: `src/kapitel2/server/ShopPerks.lua` (+ `ShopPerksStart.server.lua`) lädt im Spiel die Shop-Daten
  (PlayerData liegt jetzt in `src/shared/PlayerData.lua`, Lobby-Datei leitet nur weiter).
- Herzen: 2, mit Pass „3 Hearts“ 3 (Attribut MaxHearts; Anzeige in Scene.lua passt sich an).
- Game Over: „Revive“ nimmt eine gekaufte Wiederbelebung, sonst Kauf 30 R$ (ProcessReceipt im Spiel, nur
  Revive-Produkte). Partner kann mit Knopf „Revive <Name>“ wiederbeleben. Kostenlos „Try again“ nur in Studio.
- Snacks: Leiste rechts (Tasten 1–5), max. 3 pro Runde. Energy Bar +20 % (20 s), Coffee +10 % (60 s, Text
  geändert – es gibt kein Sprinten), Mint Gum (Sarp hört nur halb so weit, Escape.lua), Gummy Bears (Pfeil zum
  nächsten Ding mit Prompt), X-Ray (Sarp/Familie rot durch Wände). Client: `src/kapitel2/client/ShopPerks.client.lua`.
- Pässe: Supervision (Dinge mit „Take“ leuchten, 60 Studs), Strong Flashlight (Handylicht Kapitel 1 heller),
  2x Coins (150 bzw. 300 Münzen am Ende von Kapitel 3, `ShopPerks.rewardWin`).
- Skins/Kleidung: Anzug + Kleidung an der Spielfigur (`src/shared/Outfit.lua`, geschweißt; Schuhe = Füße aus Leder),
  Sarp-Skin (erster Spieler) in SarpStage2, Familie in Gold wenn jemand den Golden Suit trägt (Wagners.fromStudio).
  Lobby: Kleidung „Wear“ ging vorher gar nicht (Server lehnte ab) – jetzt erlaubt; im Lobby-Auto angezogen.
- Lobby: Abzeichen GOLD / SARP VIP über dem Kopf (`ShopBadges.lua`). Sportwagen und Pass VIP Car = „Coming soon“
  (keine Wirkung vorhanden), Pack-Texte angepasst. Deutsche Prompt-Texte im Spiel übersetzt (Hide, Take, Knock …).
- GETESTET (SpielTest, Teststart tuer1): Laden, Herzen 3, Snacks (Tempo 8→9,6 und zurück, X-Ray 5 Feinde, Axt
  leuchtet, Pfeil), 3-Snack-Grenze, 3× sterben → Game Over → Revive (1 übrig) → weiter mit 3 Herzen, Kleidung/Anzug
  an der Figur, Shadow/Gilded Sarp, Familie Gold. Keine Skriptfehler.
- NOCH NICHT GETESTET / OFFEN: Lobby (Kleidung anziehen, Abzeichen) – LobbyTest war gerade am Öffnen;
  Revive-Kauf mit Robux, Partner-Revive im Duo, Münzen am Spielende, Aussehen der Kleidung (nur Daten geprüft),
  Handy-Layout. Sportwagen/VIP Car bauen. Nicht hochgeladen.


## K2-2026-12-03a – Sportwagen als Fahrauto in Kapitel 1 (Test)
- `src/shared/SportsCar.lua` neu und detaillierter: Platz für Roblox-Figuren (Dach 5.3), Innenraum mit Schalensitzen, Lenkrad mit Wippen, Tacho/Drehzahl, Radio-Bildschirm, Konsole, Pedale, Türverkleidung, Motor durch die Heckscheibe. 441 Teile (normales Auto 572).
- `options.rig = true` baut das Fahrauto (Root, WheelWeld/SteeringWeld, Indicator, BlinkerArrow, RadioText, Nadeln). Augen/Hüfte als Attribute `EyeDriver`/`HipDriver` usw.; Cutscene.client liest sie (sonst LevelRoute-Werte).
- Schalter `Config.SPORTS_CAR_DRIVE = true` (Main.server in level). false = wieder normales Auto.
- Getestet in SpielTest: Fahrt läuft, Räder drehen, Tacho geht, keine Fehler, FPS wie beim normalen Auto.
- Offen: Duo (Puppe auf dem Beifahrersitz) nicht getestet; Sarp am Fenster nicht genau angeschaut; später nur für Besitzer des Sportwagens statt für alle?

## K2-2026-12-03b – Tester-Zugang, Sportwagen nur für Besitzer
- `Config.TESTERS = { 3087936531 }` (ice_9648 = Ben). PlayerData ergänzt für Tester bei jedem Laden/Speichern: alles im Shop besessen (29 Sachen inkl. Sportwagen und aller Pässe), 9 von jedem Snack, 9 Revives, mind. 100.000 Münzen. Attribut `Tester` am Spieler. Wird im DataStore mitgespeichert (nur für Tester).
- `Config.SPORTS_CAR_DRIVE` entfernt. Kapitel 1 (level Main.server, `buildCar`) baut das Auto erst, wenn die Spieler da sind: Sportwagen, wenn jemand in der Gruppe `Owned.SportsCar` hat, sonst das normale Auto.
- Shop-Eintrag Sportwagen bleibt "coming soon" (andere können ihn nicht kaufen).
- Getestet in Studio: Tester → Sportwagen + alles besessen; ohne Tester → normales Auto, 0 Sachen. Lobby: Tester-Daten da, Sarp-Skin anziehen klappt.

## K2-2026-12-03c – Testmenü: Shop-Sachen auswählen
- Testmenü (nur Studio, SpielTest) hat jetzt 2 Spalten: links Start, rechts „Shop-Sachen“.
- Rechts: Auto (Sportwagen/normal), Skin Spieler, Skin Sarp, Kleidung je Platz, Pässe an/aus. Klick = nächste Möglichkeit.
- Erst rechts wählen, dann links Start. Gilt nur für die Sitzung (PlayerData.setSessionEquipped), nichts gespeichert.
- Dateien: shared/TestShop.lua (neu), spiel/server/TestStart, spiel/client/TestMenu, Kapitel1 Main (Attribut TestCar), PlayerData.
- Getestet: Kapitel 2 mit Gold-Anzug + Cap/Brille/Rucksack/Lederjacke an der Figur, MaxHearts aus = 2; Kapitel 1 normales Auto trotz Besitz. Sportwagen über Menü nicht extra getestet (gleicher Aufruf wie vorher).

## K2-2026-12-03d – Fußraum enger (beide Autos)
- Normales Auto (CutsceneCar): schräge Fußstütze (ToeBoard) + FootwellFill bis z -1.3, Radkasten-Blenden (KickPanel), Pedale bei z -1.36, Fußmatten kürzer.
- Sportwagen: ToeBoard bis z -1.75, Radkästen ragen in den Fußraum (WheelTub), Pedale/Fußstütze bei z -1.68, Fußraumlicht unterm Armaturenbrett.
- Geprüft: Seitenschnitt und Fahrersicht in Edit, Kapitel-1-Fahrt mit Sportwagen ohne Fehler. LobbyTest: SportsCar/Config/PlayerData/TestShop aktualisiert, Showroom nicht angesehen.

## K2-2026-12-04a – Sportwagen ohne Scheiben
- Frontscheibe, Seitenscheiben und Heckscheibe entfernt (Glas hat gespiegelt). Säulen, Dichtungen, Lamellen bleiben.
- Außenspiegel und Innenspiegel ohne Spiegelung (matt). Normales Auto hatte schon keine Scheiben.
- Lobby-Auto (lobby/server/Car.lua) hat noch Glas – nicht geändert.
- Geprüft in SpielTest: Fahrersicht frei, Kapitel-1-Fahrt mit Sportwagen ohne Fehler. Außenansicht nicht angesehen.
- SpielTest.rbxl ist auf 04a gespeichert. LobbyTest.rbxl ist noch auf 03d-Stand (SportsCar dort noch mit Glas).

## Offen (Stand 4. Dez.)
- Alles auf GitHub (Push am 4. Dez. geklappt).
- Nicht getestet: Sportwagen im Lobby-Showroom, Duo-Partner im Sportwagen, Sarp-/Familien-Skins in späteren Kapiteln über das Testmenü.
- Optional: Lobby-Auto (`lobby/server/Car.lua`) auch ohne Glas; LobbyTest auf 04a bringen.
- Nichts davon ist auf Roblox hochgeladen (echter Stand dort: K2-2026-11-17b). Hochladen nur privat und nur, wenn Ben es sagt.
- Tipps fürs Testen: SpielTest in Studio öffnen → Play → rechts Shop-Sachen wählen → links Start. Hot-Reload per
  `python3 -m http.server 8765 --bind 127.0.0.1` in `src` + `HttpService:GetAsync` in Edit, dann `save_place`.

## K2-2026-12-05a – Name, Englisch, Lobby-Auto (Commit c23b03d)
- Name „Projekt Sarp: Guesthouse“, Texte englisch, Lobby-Auto bleibt stehen (Innenraum aus Kapitel 1), Überlagerungen behoben.

## K2-2026-12-05b – Lobby (Commit 7a66bd6)
- 2 Lobby-Musikstücke (`LobbyMusic.client`, `Config.LOBBY_MUSIC`), Lagerfeuer-Knistern (Camp.lua).
- Kiosk-Regale mit echten Waren (`shared/ShopModels.lua`), Preisschilder, „Look closer“ öffnet den Artikel.
- Revive-Abzeichen (ShopLogos `Revive`/`Revive3`, Erste-Hilfe-Koffer). Anprobe: immer nur ein Teil. Wohnwagen-Räder.

## K2-2026-12-05c – Kapitel 2 Anfang und Verstecke (Commit 15ac8e3)
- Kapitel2.lua: Margarete öffnet nach 7 s selbst (`AUTO_OPEN_AFTER`), unsichtbarer Halbkreis-Zaun (`FENCE_RADIUS` 13) bis man drin ist, Mondlicht vor der Tür (PorchMoonlight).
- Bis zur Nacht zu: Keller, Flur hinten, Wohnzimmer, Spielzimmer („Not now. Your room is upstairs.“); `fallAsleep()` schließt wieder auf.
- Leiser: Sarps Schritte, Atmen, Herzschlag.
- Verstecke: Kamera im Schrank / unter dem Tisch / hinter dem Vorhang, dunkle Seitenränder (HidePeek). Partner im Versteck unsichtbar (Attribut `Hiding`).
- Sarp: Weg um Tisch und Stühle herum, schaut nur besetzte Verstecke lange an, leere nur manchmal kurz.
- Kapitel 1: gelbe Leuchtstreifen im Auto weg, Gartentor im Zaun vor dem Haus, keine Wegsteine mehr auf dem Hof.
- Geprüft: Zaun, Licht, Tür, Sperren (Konsole), die 3 Versteck-Ansichten (Bilder), Weg vor der Veranda.
- Nicht geprüft: Verstecken per Taste E (Prompt ließ sich im Test nicht auslösen), Sarps Laufweg live, Partner-Unsichtbarkeit (2 Spieler), Aufschließen in der Nacht, Lautstärke mit Ohren.

## K2-2026-12-05d – Parkplatz (Commit 3cef4f0)
- 6 Buchten à 10 Studs (`Config.BAY_HALF_WIDTH`), x = ±43/±53/±63. Innen je eine VIP-Bucht (Solo und Duo) mit Sportwagen, goldene Linien, Schild „VIP SOLO/DUO – Sports Car owners only“.
- Einsteigen nur mit `Owned.SportsCar` (CarQueue `ownsSportsCar`), sonst Meldung. Gilt für jeden Sitz.
- Namensschild: „★ VIP“ für Sportwagen-Besitzer ohne SARP VIP (ShopBadges).
- Aussteigen jetzt vorne am Auto (seitlich steht das Nachbarauto).
- Geprüft in LobbyTest: Buchten, Sportwagen steht richtig, Schild. Nicht geprüft: Einsteigen mit/ohne Besitz, Fahrt aus der VIP-Bucht.

## Vorschaubilder (5. Dez.)
- `assets/store/vorschau_*_1920x1080.png`: Sarp im Türrahmen, Esszimmer, Auto innen, Haus außen (aus Bens Downloads, auf 16:9 zugeschnitten).

## Offen (Stand 5. Dez.)
- Online auf Roblox ist noch K2-2026-12-01a. Hochladen nur privat und nur, wenn Ben es sagt; Public klickt Ben selbst.
- Vor dem Veröffentlichen: Maturity-&-Compliance-Fragebogen im Creator Hub (macht Ben).
- Testen siehe Liste „Nicht geprüft“ oben.
