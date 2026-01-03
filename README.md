# Colors of Wine

Eine Flutter-Web-App zur Verwaltung einer Bibliothek mit Weinbeschreibungen.

## Features

- **Drei Kategorien:**
  - Meine Weine
  - Importierte Beschreibungen
  - Favoriten

- **Mehrsprachigkeit:**
  - Deutsch (Standard)
  - Englisch

- **Visualisierungen:**
  - Farbkreis zur Darstellung der WeinFarbe
  - Balkendiagramm für Restzucker (basierend auf der Restzucker-Skala)

- **Weindetails:**
  - Vollständige Beschreibungen (Farbe, Nase, Gaumen, Abgang)
  - Vinifikation & Ausbau
  - Speiseempfehlungen
  - Alkoholgehalt, Restzucker, Säure

## Installation

1. Stellen Sie sicher, dass Flutter installiert ist (mindestens SDK 3.0.0)

2. Abhängigkeiten installieren:
```bash
flutter pub get
```

3. Lokalisierungen generieren:
```bash
flutter gen-l10n
```

## Ausführung als Web-App

```bash
flutter run -d chrome
```

Oder für eine Produktionsversion:

```bash
flutter build web
```

Die generierten Dateien befinden sich im `build/web` Verzeichnis.

## Projektstruktur

```
lib/
  ├── data/
  │   └── sample_wines.dart      # Beispieldaten aus der PDF
  ├── l10n/                      # Lokalisierungsdateien
  │   ├── app_de.arb
  │   └── app_en.arb
  ├── models/
  │   └── wine.dart              # Wein-Modell
  ├── providers/
  │   └── wine_provider.dart     # State Management
  ├── screens/
  │   ├── home_screen.dart       # Hauptbildschirm mit Navigation
  │   ├── wine_list_screen.dart  # Liste der Weine
  │   └── wine_detail_screen.dart # Weindetails
  ├── theme/
  │   └── app_theme.dart         # App-Design
  ├── widgets/
  │   ├── wine_color_circle.dart # Farbkreis-Visualisierung
  │   └── restzucker_chart.dart  # Restzucker-Balkendiagramm
  └── main.dart                  # Einstiegspunkt
```

## Beispieldaten

Die App enthält bereits 8 Beispielweine aus der PDF-Datei in der Kategorie "Importierte Beschreibungen":

1. Chardonnay 2023 - Gerhard Markowitsch
2. Tignanello 2021 - Marchesi Antinori
3. Riesling VDP.Gutswein 2021 - Dr. Bürklin-Wolf
4. Château Ducru-Beaucaillou 2019
5. TBA - Kracher
6. Les Mougeottes Pinot Noir 2024
7. Zweigelt 2022 - Paul Achs
8. Brut Rosé Reserve NV - Fred Loimer

## Technologie-Stack

- Flutter 3.0+
- Provider (State Management)
- fl_chart (für Visualisierungen)
- flutter_localizations (Mehrsprachigkeit)
