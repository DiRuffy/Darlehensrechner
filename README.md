# Darlehensrechner (Flutter Web)

Ein moderner Immobilien- und Baufinanzierungsrechner entwickelt mit **Flutter Web**.

## Funktionen

- **Gesamtes Nettogehalt & automatischer Marktzinssatz**: Berechnet automatisch einen marktüblichen Sollzinssatz (orientiert an aktuellen deutschen Baufinanzierungskonditionen für 10 bzw. 15 Jahre Sollzinsbindung) unter Berücksichtigung von Nettogehalt/Bonität und Beleihungsauslauf – jederzeit manuell anpassbar.
- **Automatische Darlehenssumme**: Berechnung aus Gesamter Kaufsumme inkl. Nebenkosten abzüglich Eigenkapital (inkl. Beleihungsauslauf & Eigenkapitalquote).
- **Netto-Rate & Cashflow**: Berücksichtigt monatliche Mieteinnahmen (Kaltmiete) und nicht umlegbare Kosten (z. B. Hausverwaltung, Instandhaltung – Standardwert **120 €**).
- **3-Spalten Tilgungsvergleich**: Direkter Vergleich zwischen **1,0 %**, **1,5 %** und **2,0 % Tilgung** inkl. monatlicher Bankrate, Netto-Rate, getilgtem Betrag, Zinskosten und **Restschuld nach 10 oder 15 Jahren**.

## Lokal starten & bauen

```bash
flutter pub get
flutter run -d chrome
```

Für den Produktions-Build (Web):

```bash
flutter build web --release
```

## Firebase Hosting Deployment

```bash
firebase use <DEINE-PROJECT-ID>
firebase deploy --only hosting
```
