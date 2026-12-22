local _, addon = ...
local L = addon.Locale.deDE

-- # Main Options screen #
-- used in FrameSort - 1.2.3 version header, %s is the version number
L["FrameSort - %s"] = "FrameSort - %s"
L["There are some issues that may prevent FrameSort from working correctly."] = "Es gibt einige Probleme, die möglicherweise verhindern, dass FrameSort korrekt funktioniert."
L["Please go to the Health Check panel to view more details."] = "Bitte öffne den Bereich 'Statusprüfung', um weitere Details zu sehen."
L["Role"] = "Rolle"
L["Spec"] = "Spec"
L["Group"] = "Gruppe"
L["Alphabetical"] = "Alphabetisch"
L["Arena - 2v2"] = "Arena - 2v2"
L["Arena - 3v3"] = "Arena - 3v3"
L["Arena - 3v3 & 5v5"] = "Arena - 3v3 & 5v5"
L["Enemy Arena (see addons panel for supported addons)"] = "Feindliche Arena (siehe Addons-Bereich für unterstützte Addons)"
L["Dungeon (mythics, 5-mans, delves)"] = "Dungeon (Mythisch, 5er, Tiefen)"
L["Raid (battlegrounds, raids)"] = "Raid (Schlachtfelder, Schlachtzüge)"
L["World (non-instance groups)"] = "Welt (nicht instanzierte Gruppen)"
L["Player"] = "Spieler"
L["Sort"] = "Sortieren"
L["Top"] = "Oben"
L["Middle"] = "Mitte"
L["Bottom"] = "Unten"
L["Hidden"] = "Versteckt"
L["Group"] = "Gruppe"
L["Reverse"] = "Umkehren"
L["Sort your frames while in 2v2 arena matches."] = "Sortiert deine Frames in 2v2-Arenakämpfen."
L["Sort your frames while in arena matches larger than 2v2."] = "Sortiert deine Frames in Arenakämpfen, die größer als 2v2 sind."
L["Sort the enemy frames created by supported arena addons."] = "Sortiert die gegnerischen Frames unterstützter Arena-Addons."
L["Sort your frames while in dungeons, mythic+, and delves."] = "Sortiert deine Frames in Dungeons, Mythisch+ und Tiefen."
L["Sort your frames while in raids and battlegrounds."] = "Sortiert deine Frames in Schlachtzügen und auf Schlachtfeldern."
L["Sort your frames while in a group out in the world."] = "Sortiert deine Frames in einer Gruppe draußen in der Welt."
L["Place your own frame at the top of the group."] = "Platziert dein eigenes Frame oben in der Gruppe."
L["Place your own frame in the middle of the group."] = "Platziert dein eigenes Frame in der Mitte der Gruppe."
L["Place your own frame at the bottom of the group."] = "Platziert dein eigenes Frame unten in der Gruppe."
L["Hide your own frame, leaving only your group members."] = "Blendet dein eigenes Frame aus, sodass nur deine Gruppenmitglieder übrig bleiben."
L["Sort by the unit id, e.g. party1 > party2 > party3."] = "Sortiert nach Einheiten-ID, z. B. party1 > party2 > party3."
L["Sort by role and spec, using the order from the Ordering panel."] = "Sortiert nach Rolle und Spezialisierung, in der Reihenfolge aus dem Bereich Reihenfolge."
L["Sort by role (tank, healer, dps), using the order from the Ordering panel."] = "Sortiert nach Rolle (Tank, Heiler, DD), in der Reihenfolge aus dem Bereich Reihenfolge."
L["Sort by name in alphabetical order."] = "Sortiert alphabetisch nach Namen."
L["Reverse the sort order, so the last frame becomes the first."] = "Kehrt die Sortierreihenfolge um, das letzte Frame wird zum ersten."
L["Enemy roles"] = "Gegnerrollen"
L["Enemy roles (preview)"] = "Gegnerrollen (Vorschau)"
L["Click the role for each enemy below."] = "Klicke unten auf die Rolle für jeden Gegner."
L["Enemy %d"] = "Gegner %d"
L["DPS"] = "DD"
L["None"] = "Keine"
L["Spec (optional)"] = "Spezialisierung (optional)"
L["Specs are used by %s."] = "Spezialisierungen werden von %s verwendet."
L["Click a lit role again to clear it. Click a dimmed one to confirm it."] = "Klicke erneut auf eine leuchtende Rolle, um sie zu löschen. Klicke auf eine abgedunkelte, um sie zu bestätigen."
L["Frames update when combat ends."] = "Frames werden nach dem Kampf aktualisiert."
L["Clear"] = "Löschen"
L["Show the enemy roles window at the start of each arena round"] = "Gegnerrollen-Fenster zu Beginn jeder Arenarunde anzeigen"
L["Open at the start of each round"] = "Zu Beginn jeder Runde öffnen"
L["Close once every enemy has a role"] = "Schließen, wenn alle Rollen gesetzt sind"
L["Also pick specs (for other addons)"] = "Spezialisierungen wählen (für Addons)"
L["Open enemy roles window"] = "Gegnerrollen-Fenster öffnen"
L["From 12.1.5 onwards addons can't read enemy specs, so we've implemented a manual workaround."] = "Ab 12.1.5 können Addons die Spezialisierungen der Gegner nicht mehr auslesen, daher haben wir eine manuelle Übergangslösung eingebaut."

-- # Sorting Method screen #
L["Sorting Method"] = "Sortiermethode"
L["Secure"] = "Sicher"
L["SortingMethod_Secure_Description"] = [[
Passt die Position jedes einzelnen Frames an und verursacht keine Bugs/Sperren/'Taint' im UI.
\n
Vorteile:
 - Kann Frames anderer Addons sortieren.
 - Kann Abstände zwischen Frames anwenden.
 - Kein Taint (technischer Begriff dafür, dass Addons den Blizzard-UI-Code stören).
\n
Nachteile:
 - Fragile Kartenhaus-Situation, um Blizzards Spaghetti-Code zu umgehen.
 - Kann durch WoW-Patches kaputtgehen und den Entwickler in den Wahnsinn treiben.
]]
L["Traditional"] = "Traditionell"
L["SortingMethod_Traditional_Description"] = [[
Dies ist der Standard-Sortiermodus, den Addons und Makros seit über 10 Jahren verwenden.
Er ersetzt die interne Blizzard-Sortiermethode durch unsere eigene.
Dies entspricht dem Skript 'SetFlowSortFunction', jedoch mit FrameSort-Konfiguration.
\n
Vorteile:
 - Stabiler/zuverlässiger, da Blizzards interne Sortiermethoden genutzt werden.
\n
Nachteile:
 - Sortiert nur die Blizzard-Gruppenframes, sonst nichts.
 - Führt zu Lua-Fehlern; das ist normal und kann ignoriert werden.
 - Kann keine Abstände zwischen Frames anwenden.
]]
L["Please reload after changing these settings."] = "Bitte nach Änderung dieser Einstellungen neu laden."
L["Reload"] = "Neu laden"

-- # Ordering screen #
L["Ordering"] = "Reihenfolge"
L["Specify the ordering you wish to use when sorting by spec."] = "Lege die Reihenfolge fest, die beim Sortieren nach Spezialisierung verwendet werden soll."
L["Tanks"] = "Tanks"
L["Healers"] = "Heiler"
L["Casters"] = "Zauberwirker"
L["Hunters"] = "Jäger"
L["Melee"] = "Nahkämpfer"

-- # Spec Priority screen # --
L["Spec Priority"] = "Spezialisierungspriorität"
L["Spec Type"] = "Spezialisierungstyp"
L["Choose a spec type, then drag and drop to control priority."] = "Wähle einen Spezialisierungstyp und passe die Priorität per Drag & Drop an."
L["Tank"] = "Tank"
L["Healer"] = "Heiler"
L["Caster"] = "Zauberwirker"
L["Hunter"] = "Jäger"
L["Melee"] = "Nahkämpfer"
L["Reset this type"] = "Diesen Typ zurücksetzen"
L["Spec query note"] = [[
Bitte beachte, dass die Spezialisierungsinformationen vom Server abgefragt werden, was pro Spieler 1–2 Sekunden dauert.
\n
Das bedeutet, dass es einen kurzen Moment dauern kann, bis wir korrekt sortieren können.
]]

-- # Auto Leader screen #
L["Auto Leader"] = "Automatischer Anführer"
L["Auto promote healers to leader in solo shuffle."] = "Heiler im Solo Shuffle automatisch zum Anführer befördern."
L["Why? So healers can configure target marker icons and re-order party1/2 to their preference."] =
    "Warum? Damit Heiler Zielmarkierungen konfigurieren und party1/2 nach ihren Vorlieben umsortieren können."

-- # Blizzard Keybindings screen (FrameSort's section) #
L["Targeting"] = "Anvisieren"
L["Target frame 1 (top frame)"] = "Ziel Frame 1 (oberstes Frame)"
L["Target frame 2"] = "Ziel Frame 2"
L["Target frame 3"] = "Ziel Frame 3"
L["Target frame 4"] = "Ziel Frame 4"
L["Target frame 5"] = "Ziel Frame 5"
L["Target bottom frame"] = "Ziel unterstes Frame"
L["Target 1 frame above bottom"] = "Ziel 1 Frame über dem untersten"
L["Target 2 frames above bottom"] = "Ziel 2 Frames über dem untersten"
L["Target 3 frames above bottom"] = "Ziel 3 Frames über dem untersten"
L["Target 4 frames above bottom"] = "Ziel 4 Frames über dem untersten"
L["Target frame 1's pet"] = "Ziel Haustier von Frame 1"
L["Target frame 2's pet"] = "Ziel Haustier von Frame 2"
L["Target frame 3's pet"] = "Ziel Haustier von Frame 3"
L["Target frame 4's pet"] = "Ziel Haustier von Frame 4"
L["Target frame 5's pet"] = "Ziel Haustier von Frame 5"
L["Target enemy frame 1"] = "Ziel Feind-Frame 1"
L["Target enemy frame 2"] = "Ziel Feind-Frame 2"
L["Target enemy frame 3"] = "Ziel Feind-Frame 3"
L["Target enemy frame 1's pet"] = "Ziel Haustier von Feind-Frame 1"
L["Target enemy frame 2's pet"] = "Ziel Haustier von Feind-Frame 2"
L["Target enemy frame 3's pet"] = "Ziel Haustier von Feind-Frame 3"
L["Focus enemy frame 1"] = "Fokus auf Feind-Frame 1"
L["Focus enemy frame 2"] = "Fokus auf Feind-Frame 2"
L["Focus enemy frame 3"] = "Fokus auf Feind-Frame 3"
L["Target the next frame"] = "Nächstes Frame anvisieren"
L["Target the previous frame"] = "Vorheriges Frame anvisieren"
L["Cycle to the next frame"] = "Zum nächsten Frame wechseln"
L["Cycle to the previous frame"] = "Zum vorherigen Frame wechseln"
L["Cycle to the next dps"] = "Zum nächsten DPS wechseln"
L["Cycle to the previous dps"] = "Zum vorherigen DPS wechseln"
L["Show or hide the enemy roles window"] = "Gegnerrollen-Fenster ein- oder ausblenden"

-- # Keybindings screen #
L["Keybindings"] = "Tastenbelegungen"
L["Keybindings_Description"] = [[
Du findest die FrameSort-Tastenbelegungen im normalen WoW-Bereich für Tastenbelegungen.
\n
Wofür sind die Tastenbelegungen nützlich?
Damit kannst du Spieler anhand ihrer visuellen Reihenfolge anvisieren statt nach ihrer
Gruppenposition (party1/2/3/etc.)
\n
Beispiel: Eine 5er-Dungeon-Gruppe nach Rolle sortiert könnte so aussehen:
  - Tank, party3
  - Heiler, player
  - DPS, party1
  - DPS, party4
  - DPS, party2
\n
Wie du siehst, unterscheidet sich die visuelle Darstellung von der tatsächlichen Gruppenposition, was
das Anvisieren verwirrend macht.
Wenn du /target party1 verwendest, wird der DPS-Spieler an Position 3 anvisiert statt der Tank.
\n
FrameSort-Tastenbelegungen zielen anhand der visuellen Frame-Position statt der Gruppennummer.
'Frame 1' wählt also den Tank, 'Frame 2' den Heiler, 'Frame 3' den DPS an Position 3 usw.
]]

-- # Macros screen # --
L["Macros"] = "Makros"
-- "|4macro:macros;" is a special command to pluralise the word "macro" to "macros" when %d is greater than 1
L["FrameSort has found %d |4macro:macros; to manage."] = "FrameSort hat %d |4Makro:Makros; zum Verwalten gefunden."
L['FrameSort will dynamically update variables within macros that contain the "#FrameSort" header.'] = 'FrameSort aktualisiert dynamisch Variablen in Makros, die die Kopfzeile "#FrameSort" enthalten.'
L["Below are some examples on how to use this."] = "Unten findest du einige Beispiele zur Verwendung."

L["Macro_Example1"] = [[#showtooltip
#FrameSort Mouseover, Target, Healer
/cast [@mouseover,help][@target,help][@healer,exists] Blessing of Sanctuary]]

L["Macro_Example2"] = [[#showtooltip
#FrameSort Frame1, Frame2, Player
/cast [mod:ctrl,@frame1][mod:shift,@frame2][mod:alt,@player][] Dispel]]

L["Macro_Example3"] = [[#FrameSort EnemyHealer, EnemyHealer
/cast [@doesntmatter] Shadowstep;
/cast [@placeholder] Kick;]]

-- %d is the number for example 1/2/3
L["Example %d"] = "Beispiel %d"
L["Discord Bot Blurb"] = [[
Brauchst du Hilfe beim Erstellen eines Makros?
\n
Schau auf dem FrameSort-Discord vorbei und nutze unseren KI-gestützten Hilfe-Bot!
\n
Schreibe einfach '@help' mit deiner Frage im Kanal #bot.
]]

-- # Macro Variables screen # --
L["Macro Variables"] = "Makrovariablen"
L["The first DPS that's not you."] = "Der erste DPS, der nicht du selbst bist."
L["Add a number to choose the Nth target, e.g., DPS2 selects the 2nd DPS."] = "Füge eine Zahl hinzu, um das n-te Ziel zu wählen, z. B. wählt DPS2 den 2. DPS."
L["Variables are case-insensitive so 'fRaMe1', 'Dps', 'enemyhealer', etc., will all work."] =
    "Variablen sind nicht groß-/kleinschreibungssensitiv, daher funktionieren 'fRaMe1', 'Dps', 'enemyhealer' usw."
L["From 12.1.5 onward the enemy role variables (EnemyTank, EnemyHealer, EnemyDPS, and their abbreviations) use the roles you mark in the enemy roles window. Macros only update out of combat."] = "Ab 12.1.5 verwenden die Gegnerrollen-Variablen (EnemyTank, EnemyHealer, EnemyDPS und ihre Abkürzungen) die Rollen, die du im Gegnerrollen-Fenster markierst. Makros werden nur außerhalb des Kampfes aktualisiert."
L["Need to save on macro characters? Use abbreviations to shorten them:"] = "Du willst Zeichen im Makro sparen? Verwende Abkürzungen, um sie zu verkürzen:"
L['Use "X" to tell FrameSort to ignore an @unit selector:'] = 'Verwende "X", damit FrameSort einen @unit-Selektor ignoriert:'
L["Skip_Example"] = [[
#FS X X EnemyHealer
/cast [mod:shift,@focus][@mouseover,harm][@enemyhealer,exists][] Spell;]]

-- # Spacing screen #
L["Spacing"] = "Abstand"
L["Add some spacing between party, raid, and arena frames."] = "Fügt Abstände zwischen Gruppen-, Schlachtzugs- und Arena-Frames hinzu."
L["This only applies to Blizzard frames."] = "Gilt nur für Blizzard-Frames."
L["Party"] = "Gruppe"
L["Raid"] = "Schlachtzug"
L["Group"] = "Gruppe"
L["Enemy Arena"] = "Feindliche Arena"
L["Horizontal"] = "Horizontal"
L["Vertical"] = "Vertikal"

-- # Addons screen #
L["Addons"] = "Addons"
L["Addons_Supported_Description"] = [[
FrameSort unterstützt Folgendes:
\n
  - Blizzard: Gruppe, Schlachtzug, Arena.
\n
  - ElvUI: Gruppe, Arena.
\n
  - sArena: Arena.
\n
  - Gladius: Arena.
\n
  - GladiusEx: Gruppe, Arena.
\n
  - Cell: Gruppe, Schlachtzug (nur bei kombinierten Gruppen).
\n
  - Shadowed Unit Frames: Gruppe, Arena.
\n
  - Grid2: Gruppe, Schlachtzug.
\n
  - BattleGroundEnemies: Gruppe, Arena.
\n
  - Gladdy: Arena.
\n
  - Arena Core: 0.9.1.7+.
\n
]]

-- # Api screen #
L["Api"] = "API"
L["Want to integrate FrameSort into your addons, scripts, and Weak Auras?"] = "Möchtest du FrameSort in deine Addons, Skripte und WeakAuras integrieren?"
L["Here are some examples."] = "Hier sind einige Beispiele."
L["Retrieved an ordered array of party/raid unit tokens."] = "Rufe ein geordnetes Array von Gruppen-/Schlachtzug-Unit-Tokens ab."
L["Retrieved an ordered array of arena unit tokens."] = "Rufe ein geordnetes Array von Arena-Unit-Tokens ab."
L["Register a callback function to run after FrameSort sorts frames."] = "Registriere eine Callback-Funktion, die nach dem Sortieren der Frames durch FrameSort ausgeführt wird."
L["Retrieve an ordered array of party frames."] = "Rufe ein geordnetes Array von Gruppen-Frames ab."
L["Change a FrameSort setting."] = "Ändere eine FrameSort-Einstellung."
L["Get the frame number of a unit."] = "Ruft die Rahmennummer einer Einheit ab."
L["Retrieve the enemy roles and specs, in frame order."] = "Ruft die Gegnerrollen und Spezialisierungen in Frame-Reihenfolge ab."
L["Ask FrameSort to show the enemy spec dropdown, for addons that read the specs."] = "Bitte FrameSort, die Spezialisierungs-Auswahl der Gegner anzuzeigen, für Addons, die die Spezialisierungen lesen."
L["View a full listing of all API methods on GitHub."] = "Eine vollständige Auflistung aller API-Methoden findest du auf GitHub."

-- # Discord screen #
L["Discord"] = "Discord"
L["Need help with something?"] = "Brauchst du Hilfe?"
L["Talk directly with the developer on Discord."] = "Sprich direkt mit dem Entwickler auf Discord."

-- # Health Check screen -- #
L["Health Check"] = "Statusprüfung"
L["Try this"] = "Versuche dies"
L["Any known issues with configuration or conflicting addons will be shown below."] = "Alle bekannten Probleme mit der Konfiguration oder Konflikte mit Addons werden unten angezeigt."
L["N/A"] = "k. A."
L["Passed!"] = "Bestanden!"
L["Failed"] = "Fehlgeschlagen"
L["(unknown)"] = "(unbekannt)"
L["(user macro)"] = "(Benutzer-Makro)"
L["Using grouped layout for Cell raid frames"] = "Gruppiertes Layout für Cell-Schlachtzugsframes verwendet"
L["Please check the 'Combined Groups (Raid)' option in Cell -> Layouts"] = "Bitte aktiviere die Option 'Combined Groups (Raid)' in Cell -> Layouts"
L["Can detect frames"] = "Kann Frames erkennen"
L["FrameSort currently supports frames from these addons: %s"] = "FrameSort unterstützt derzeit Frames folgender Addons: %s"
L["Keep Groups Together setting disabled"] = "Einstellung 'Gruppen zusammenhalten' deaktiviert"
L["Change the raid display mode to one of the 'Combined Groups' options via Edit Mode"] = "Ändere den Schlachtzugs-Anzeigemodus im Bearbeitungsmodus auf eine der Optionen 'Combined Groups'"
L["Disable the 'Keep Groups Together' raid profile setting"] = "Deaktiviere die Schlachtzugsprofil-Einstellung 'Keep Groups Together'."
L["Only using Blizzard frames with Traditional mode"] = "Es werden nur Blizzard-Frames im traditionellen Modus verwendet"
L["Traditional mode can't sort your other frame addons: '%s'"] = "Der traditionelle Modus kann deine anderen Frame-Addons nicht sortieren: '%s'"
L["Using Secure sorting mode when spacing is being used"] = "Sicherer Sortiermodus bei Verwendung von Abständen"
L["Traditional mode can't apply spacing, consider removing spacing or using the Secure sorting method"] =
    "Der traditionelle Modus kann keine Abstände anwenden; entferne die Abstände oder verwende die sichere Sortiermethode"
L["Blizzard sorting functions not tampered with"] = "Blizzard-Sortierfunktionen wurden nicht verändert"
L['"%s" may cause conflicts, consider disabling it'] = '"%s" kann Konflikte verursachen; deaktiviere es ggf.'
L["No conflicting addons"] = "Keine in Konflikt stehenden Addons"

-- # Log Screen -- #
L["Log"] = "Protokoll"
L["Enable Logging"] = "Protokollierung aktivieren"
L["FrameSort log to help with diagnosing issues."] = "FrameSort-Protokoll zur Unterstützung bei der Fehlerdiagnose."
L["Copy Log"] = "Protokoll kopieren"

-- # Notifications -- #
L["Can't do that during combat."] = "Das ist im Kampf nicht möglich."

-- # Nameplates screen #
L["Nameplates"] = "Namensplaketten"
L["Friendly Nameplates"] = "Freundliche Namensplaketten"
L["Enemy Nameplates"] = "Feindliche Namensplaketten"
L["NameplatesBlurb"] = [[
Ersetzt den Nameplate-Text von Blizzard und Platynator durch FrameSort-Variablen.
\n
Unterstützte Variablen:
  - $framenumber
  - $name
  - $unit
  - $spec
\n
Beispiele:
  - Frame - $framenumber
  - $framenumber - $spec
  - $name - $spec
]]

-- # Miscellaneous screen #
L["Miscellaneous"] = "Verschiedenes"
L["Various tweaks you can apply."] = "Verschiedene Anpassungen, die du vornehmen kannst."
L["Player top of role"] = "Spieler an oberster Position der Rolle"
L["Places you at the top of your corresponding role (healer/tank/dps)."] = "Platziert dich an die oberste Position deiner entsprechenden Rolle (Heiler/Tank/DPS)."
L["Keep pets in their group"] = "Haustiere in ihrer Gruppe behalten"
L["Experimental. Shows each pet with its owner's group on Blizzard raid frames, instead of in a separate block after the last group. Needs the Secure sorting method."] = "Experimentell. Zeigt jedes Haustier in den Blizzard-Schlachtzugsframes bei der Gruppe seines Besitzers an, statt in einem separaten Block nach der letzten Gruppe. Benötigt die Sortiermethode \"Sicher\"."

-- # Language screen #
L["Language"] = "Sprache"
L["Auto"] = "Automatisch"
L["Specify the language we use."] = "Lege die verwendete Sprache fest."
