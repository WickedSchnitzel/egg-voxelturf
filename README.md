# Voxel Turf Pterodactyl Egg

Dieses Pterodactyl Egg ermöglicht die automatische Installation und Verwaltung eines Voxel Turf Dedicated Servers unter Linux Debian.

## Übersicht

- **Spiel**: Voxel Turf
- **Typ**: Dedicated Server
- **Plattform**: Linux Debian
- **Installation**: SteamCMD (App ID: 526340)
- **Docker Image**: `ghcr.io/parkervcp/games:debian`

## Funktionen

- Automatische Installation über SteamCMD
- Konfigurierbare Server-Einstellungen
- Unterstützung für öffentliche und private Server
- Steam-Integration
- Automatische Updates
- Dateivalidierung

## Installation

### Automatische Installation (SteamCMD)

1. Laden Sie die `egg-voxelturf.json` Datei herunter
2. Öffnen Sie Ihr Pterodactyl Panel
3. Navigieren Sie zu **Nests → Import Egg**
4. Wählen Sie die heruntergeladene JSON-Datei aus
5. Konfigurieren Sie die Egg-Einstellungen nach Bedarf
6. **Wichtig**: Stellen Sie sicher, dass Port `5728/UDP` als Allocation verfügbar ist
7. Erstellen Sie einen neuen Server mit diesem Egg

**Hinweis**: Die automatische Installation über SteamCMD (App-ID 526340) installiert Version 1.9.4 vom Default-Branch.

**Verfügbare Branches**:
- **(leer/default)** - Neueste stabile Version (v1.9.4, empfohlen)
- **beta** - Beta-Versionen zum Testen
- **experimental** - Experimentelle Versionen
- **oldversionX.XX** - Ältere Versionen (z.B. `oldversion1.9.2`)

### Manuelle Installation (optional)

Falls Sie eine spezifische Version benötigen oder Probleme mit SteamCMD haben:

1. **Laden Sie die Linux-Version des Clients herunter** mit SteamCMD:
   ```bash
   # Auf Windows:
   steamcmd.exe +@sSteamCmdForcePlatformType linux +login anonymous +force_install_dir "C:\VoxelTurfLinux" +app_update 404530 +quit
   
   # Auf Linux:
   ./steamcmd.sh +login anonymous +force_install_dir ~/voxelturf_linux +app_update 404530 +quit
   ```

2. **Komprimieren Sie die Dateien** aus dem Installationsordner als ZIP

3. **Laden Sie die ZIP-Datei in Pterodactyl hoch**:
   - Stoppen Sie den Server
   - File Manager → Upload → ZIP hochladen
   - Entpacken Sie die Dateien im Server-Hauptverzeichnis
   - Stellen Sie sicher, dass `vtserver` (ohne .exe) im Hauptverzeichnis liegt

4. **Starten Sie den Server**

**Wichtig**: Verwenden Sie die **Linux-Version** (`vtserver`), nicht die Windows-Version (`vtserver.exe`)!

## Konfigurationsvariablen

### Erforderliche Variablen

- **Server Name**: Name des Servers in der Serverliste
- **Save Game Name**: Name der Spielstand-Datei

### Server-Einstellungen

- **Public Game**: `ON` für öffentlich, `OFF` für privat
- **Difficulty**: Schwierigkeitsgrad (0-2)
- **Max Players**: Maximale Spieleranzahl (1-32)
- **Game Mode**: Spielmodus (`Turf` oder `Creative`)
- **Map Width/Height**: Kartengröße in Blöcken (512-8192)
- **Random Seed**: Weltgenerierungs-Seed (leer für zufällig)
- **New Game**: ⚠️ **WARNUNG**: `ON` löscht bestehende Spielstände! Nur für ersten Start verwenden. Danach auf `OFF` setzen.

### Workshop Mods

- **Workshop Mods**: Komma-getrennte Liste von Steam Workshop Item IDs (z.B. `1139738481,1146791667,1147901316`)
  - Leer lassen, um keine Mods zu installieren
  - Workshop IDs finden Sie in der Steam Workshop URL

### Admin-Konfiguration

- **Admin SteamID**: Ihre SteamID3 für Admin-Rechte (z.B. `145678` aus `[U:1:145678]`)
  - Finden Sie unter https://steamid.co/
  - Wird automatisch in `settings/globalpermissions.txt` konfiguriert

### Erweiterte Optionen

- **Automatic Updates**: Automatische Updates aktivieren
- **Validate Server Files**: Dateivalidierung bei Updates
- **Branch Name**: Server-Zweig (`public`, `beta` oder leer)

## Startkommando

Das Egg verwendet das folgende Startkommando:

```bash
./vtserver --serverName "{{SERVER_NAME}}" --saveGame "{{SAVE_GAME}}" --publicGame {{PUBLIC_GAME}} --dedicated ON --difficulty {{DIFFICULTY}} --maxPlayers {{MAX_PLAYERS}} --newGame {{NEW_GAME}} --gameMode "{{GAME_MODE}}" --genmap {{MAP_WIDTH}} {{MAP_HEIGHT}} --randomSeed "{{RANDOM_SEED}}" --port {{SERVER_PORT}} --steam
```

**Wichtig**: Der Server läuft im `--dedicated ON` Modus (headless, ohne GUI).

## Systemanforderungen

### Minimale Anforderungen

- **RAM**: 2 GB
- **CPU**: 2 Kerne
- **Speicher**: 5 GB freier Speicherplatz
- **Betriebssystem**: Linux Debian 10+

### Empfohlene Anforderungen

- **RAM**: 4 GB
- **CPU**: 4 Kerne
- **Speicher**: 10 GB freier Speicherplatz

## Port-Konfiguration

- **Server Port**: `5728/UDP` (Standard)
  - Dies ist der Hauptport für Spielverbindungen
  - Muss in Pterodactyl als Allocation konfiguriert werden
  - Kann über `--port` Parameter geändert werden
- **Client Ports**: `6000-7000/UDP` (für verbundene Clients)

**Wichtig**: Stellen Sie sicher, dass Port 5728/UDP in Pterodactyl als Allocation zugewiesen ist. Das Spiel verwendet UDP, nicht TCP!

## Workshop Mods Installation

Das Egg unterstützt die automatische Installation von Steam Workshop Mods während der Server-Installation.

### Workshop Mod IDs finden

1. Besuchen Sie den [Voxel Turf Steam Workshop](https://steamcommunity.com/app/404530/workshop/)
2. Wählen Sie die gewünschten Mods aus
3. Die Workshop ID finden Sie in der URL: `https://steamcommunity.com/sharedfiles/filedetails/?id=WORKSHOP_ID`

### Mods installieren

Geben Sie die Workshop IDs komma-getrennt in das Feld **Workshop Mods** ein:

```
1139738481,1146791667,1147901316
```

Die Mods werden automatisch während der Installation heruntergeladen und im `mods/` Verzeichnis verlinkt.

### Mods nachträglich hinzufügen

Um Mods nach der Installation hinzuzufügen:
1. Aktualisieren Sie das **Workshop Mods** Feld
2. Führen Sie eine Neuinstallation des Servers durch

## Wichtige Hinweise

1. **⚠️ NEW GAME WARNUNG**: Die Option "New Game" ist standardmäßig auf `OFF`. Setzen Sie sie nur auf `ON` wenn Sie eine **neue Welt erstellen** möchten. `ON` **überschreibt bestehende Spielstände unwiderruflich**!
2. **Admin-Rechte**: Geben Sie Ihre SteamID3 im Feld "Admin SteamID" ein für automatische Konfiguration. Alternativ bearbeiten Sie `settings/globalpermissions.txt` manuell.
3. **SteamID finden**: Ihre SteamID3 können Sie unter https://steamid.co/ finden.
4. **Speicherorte**: Spielstände werden im Server-Verzeichnis gespeichert.
5. **Logs**: Server-Logs finden Sie im `logs/` Verzeichnis.
6. **Workshop Mods**: Mods werden im `mods/` Verzeichnis als symbolischer Link zu `workshop/steamapps/workshop/content/404530/` gespeichert.
7. **Server Status**: Der Server erstellt `logs/server_status.txt` mit Statusinformationen (alle 30 Sekunden aktualisiert).
8. **Orderly Shutdown**: Der Server verwendet SIGHUP für sauberes Herunterfahren (speichert automatisch).

## Erweiterte Server-Features

### Server Status Monitoring

Der Server erstellt automatisch die Datei `logs/server_status.txt`, die alle 30 Sekunden aktualisiert wird. Diese enthält:
- Timestamp
- Server ID
- Aktuelle Spieleranzahl
- Maximale Spieleranzahl
- Öffentlich/Privat Status
- Server-Name
- Spielmodus
- Server-Version

Beispiel-Ausgabe:
```
# timestamp ; serverid ; players ; maxplayers ; public ; serverName ; gamemode ; serverversion
1520494242 ; 3837146104 ; 0 ; 8 ; false ; "" ; "Build" ; 1.1.0-Beta1-g76v
```

### Custom Server Scripts (serverscript.lua)

Sie können eine `serverscript.lua` Datei im Spielstand-Verzeichnis platzieren, um:
- Custom Mods zu schreiben
- Spielern beim Login Items zu geben
- Message of the Day (MOTD) zu setzen
- Automatische Server-Neustarts zu planen
- Spieler zu anderen Servern umzuleiten

**Beispiel - MOTD setzen:**
```lua
turf.NetworkHandler.getInstance():setMessageOfTheDay("Willkommen auf meinem Server!")
```

**Beispiel - Periodischer Neustart:**
Das Spiel unterstützt automatische Neustarts über Lua-Skripte, um die Map zu bereinigen und Bugs zu beheben.

### Sauberes Herunterfahren

Der Server akzeptiert SIGHUP-Signale für ein ordentliches Herunterfahren:
- Speichert automatisch den Spielstand
- Informiert verbundene Clients über die Wiederverbindung
- Verhindert Datenverlust

## Fehlersuche

### Häufige Probleme

1. **Installation schlägt fehl**:
   - Überprüfen Sie die Internetverbindung
   - Stellen Sie sicher, dass Steam Server erreichbar sind
   - Aktivieren Sie "Validate Server Files" und starten Sie neu

2. **Server startet nicht**:
   - Überprüfen Sie die Logs auf Fehlermeldungen
   - Stellen Sie sicher, dass alle Ports korrekt weitergeleitet sind
   - Prüfen Sie die Systemressourcen

3. **Verbindungsprobleme**:
   - Stellen Sie sicher, dass "Public Game" auf `ON` gesetzt ist
   - Überprüfen Sie die Firewall-Einstellungen
   - Kontrollieren Sie die Port-Weiterleitung

## Support

Für weitere Unterstützung:
- Konsultieren Sie die [Voxel Turf Wiki](https://wiki.voxelturf.net/)
- Besuchen Sie die [Pterodactyl Dokumentation](https://pterodactyl.io/)
- Überprüfen Sie die Server-Logs für spezifische Fehlermeldungen

## Lizenz

Dieses Egg wird unter der MIT Lizenz bereitgestellt.
