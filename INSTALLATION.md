# fylr-plugin-tray-activitystatistic - Installation & Konfiguration

## Überblick

Das Plugin `fylr-plugin-tray-activitystatistic` zeigt Aktivitätsstatistiken im Tray-Icon an und wird automatisch alle 10 Sekunden aktualisiert.

## Features

- **Tray-Icon**: Zeigt die Gesamtzahl der Aktivitäten der letzten 24 Stunden
- **Click-Popup**: Detaillierte Statistiken für 1h, 6h, 12h und 24h
- **Event-Kategorien**: Bearbeitungen (UPDATE), Neuanlagen (INSERT), Löschungen (DELETE)
- **Auto-Refresh**: Aktualisierung alle 10 Sekunden
- **Multi-Language**: Deutsch und Englisch

## Installation

### 1. Plugin-ZIP hochladen

Die ZIP-Datei `tray-activitystatistic.zip` enthält alle notwendigen Dateien und kann direkt in Fylr geladen werden:

```bash
# Location der kompilierten ZIP:
/srv/fylr/config/fylr/extensionplugins/fylr-plugin-tray-activitystatistic/build/tray-activitystatistic.zip
```

### 2. Upload in Fylr

1. Öffnen Sie die Fylr-Verwaltung
2. Navigieren Sie zu: **Plugins**
3. Klicken Sie auf **Plugin hinzufügen**
4. Laden Sie die `tray-activitystatistic.zip` hoch
5. Das Plugin wird automatisch aktiviert

### 3. Verifikation

Nach der Installation sollte im Tray (oben rechts im Fylr-Header) ein neuer Button mit einer Zahl erscheinen.

## Verwendung

### Tray-Button
- Zeigt die aktuelle Gesamtzahl der Aktivitäten
- Wird alle 10 Sekunden aktualisiert

### Popup (Click auf Tray-Button)
Zeigt detaillierte Statistiken:
```
Aktivitätsstatistik
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Letzte Stunde
  • Bearbeitungen: 5
  • Neuanlagen: 2
  • Löschungen: 1

Letzte 6 Stunden
  • Bearbeitungen: 25
  • Neuanlagen: 8
  • Löschungen: 3
  
Letzte 12 Stunden
  • Bearbeitungen: 45
  • Neuanlagen: 15
  • Löschungen: 5

Letzte 24 Stunden
  • Bearbeitungen: 89
  • Neuanlagen: 32
  • Löschungen: 12
```

## API-Integration

Das Plugin nutzt die Fylr-Event-API:

```
GET /api/v1/event/list?
  limit=1000&
  offset=0&
  type=OBJECT_UPDATE,OBJECT_INSERT,OBJECT_DELETE&
  date_from=<ISO8601>&
  date_to=<ISO8601>&
  user_type=easydb&
  sort=_id.DESC
```

**Parameter:**
- `limit`: Max. 1000 Events pro Abfrage
- `offset`: Pagination (aktuell 0)
- `type`: Filtert die 3 Ereignistypen
- `date_from`/`date_to`: Zeitfenster (ISO 8601 mit Timezone)
- `user_type`: nur "easydb" Events
- `sort`: Sortierung nach ID (DESC)

## Lokalisierung

Das Plugin unterstützt zwei Sprachen:
- **Deutsch (de-DE)**
- **Englisch (en-US)**

Sprache folgt den Fylr-Einstellungen des aktuellen Benutzers.

## Troubleshooting

### Button zeigt "0"
- Wahrscheinlich gibt es keine Events in der API
- Überprüfen Sie, ob Events in der Datenbank vorhanden sind
- Browser-Konsole: Öffnen Sie die Developer Tools (F12) und prüfen Sie auf Fehler

### Popup öffnet sich nicht
- Überprüfen Sie die Browser-Konsole auf JavaScript-Fehler
- Stellen Sie sicher, dass die CSS-Datei geladen wurde
- Versuchen Sie, die Seite zu aktualisieren (F5)

### Events werden nicht aktualisiert
- Das Auto-Refresh läuft alle 10 Sekunden
- Überprüfen Sie die Netzwerk-Registerkarte (Network-Tab) für API-Fehler
- Kontrollieren Sie die Fylr-Server-Logs

## Entwickler-Informationen

### Build

```bash
cd /srv/fylr/config/fylr/extensionplugins/fylr-plugin-tray-activitystatistic

# Alle Dateien kompilieren
make build

# ZIP für Distribution erstellen
make zip

# Validierung gegen Manifest
make check

# Clean Build-Artefakte
make clean
```

### Struktur

```
webfrontend/
  ├── tray-activitystatistic.coffee    # Haupt-Implementierung
  └── tray-activitystatistic.css       # Styling

l10n/
  └── tray-activitystatistic.csv       # Translations (key, de-DE, en-US)

manifest.yml                            # Plugin-Deklaration
build.yml                               # Build-Konfiguration
```

### Abhängigkeiten

Das Plugin basiert auf:
- **Fylr**: API v1+, TrayApp-Framework
- **CoffeeScript**: 1.12.8 (kompiliert zu JavaScript)
- **CUI**: Fylr's UI-Framework

Externe Dependencies: Keine

## Nächste Schritte / Erweiterungen

Mögliche zukünftige Features:
- [ ] Farb-Markierung nach Event-Typ (rot für Delete, gelb für Insert, etc.)
- [ ] Konfigurierbare Refresh-Rate (aktuell 10s)
- [ ] Event-Filtering nach Objekttypen
- [ ] Verbindung zu Event-Log/Audit-Trail
- [ ] Benachrichtigungen bei Aktivitäts-Schwellwerten
- [ ] Real-time WebSocket-Updates
- [ ] Trend-Anzeige (Pfeile nach oben/unten)

## Support & Feedback

Für Fragen oder Verbesserungsvorschläge:
- Öffnen Sie ein Issue auf GitHub
- Kontaktieren Sie den Maintainer

---

**Version**: 1.0  
**Letzter Build**: 2026-12-08  
**Plugin-Name**: tray-activitystatistic  
**Maintainer**: Programmfabrik
