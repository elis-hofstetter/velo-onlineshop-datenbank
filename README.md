# Velo-Onlineshop: Relationales Datenbanksystem

Entwurf und Implementierung einer normalisierten MySQL-Datenbank für einen fiktiven
Velo-Onlinehändler. Abgebildet sind die Kernprozesse Einkauf, Lagerhaltung,
Bestellabwicklung und Versand.

Semesterarbeit im Modul Datenbanken an der FHNW (Wirtschaftsinformatik, HS 2025),
entstanden als Gruppenarbeit von Elis Hofstetter, Bedirhan Özsoy und Claudio Nicolosi.
Note 6.0

## Umfang

- **17 Tabellen**, darunter vier Zwischentabellen für N:M-Beziehungen
- **Referentielle Integrität** über Fremdschlüssel mit bewusst gewählten
  `ON DELETE`-Strategien (`RESTRICT` für Stammdaten, `CASCADE` für abhängige Detaildaten)
- **Zwei Trigger**, die Geschäftsregeln erzwingen, welche sich nicht über Constraints
  abbilden lassen
- **15 Abfragen** in drei Komplexitätsstufen
- **Konsistenter Testdatenbestand** über alle Tabellen

## Aufbau des Repositorys

```
sql/
├── 01_schema.sql      Tabellen, Schlüssel, Constraints, ENUMs
├── 02_trigger.sql     Zwei Trigger für Geschäftsregeln
├── 03_testdaten.sql   Beispieldaten für alle Tabellen
└── 04_abfragen.sql    15 Abfragen, nach Komplexität gegliedert
docs/
├── er-modell.png              ER-Diagramm
└── Projektdokumentation.pdf   Vollständige Dokumentation
```

## Einrichtung

Vorausgesetzt ist ein MySQL-Server (getestet mit MySQL 8). Die Skripte in dieser
Reihenfolge ausführen:

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_trigger.sql
mysql -u root -p < sql/03_testdaten.sql
```

`01_schema.sql` legt die Datenbank `DB_Projekt` selbst an. Anschliessend lassen sich
die Abfragen aus `04_abfragen.sql` einzeln ausführen.

## Datenmodell

![ER-Modell des Velo-Onlineshops](docs/er-modell.png)

### Entwurfsentscheidungen

**Rollenmodell über Supertyp/Subtyp.** `Kunde` und `Mitarbeiter` sind eigene Tabellen,
deren Primärschlüssel gleichzeitig Fremdschlüssel auf `Person` ist. Personendaten werden
damit nur einmal gespeichert, und eine Person kann beide Rollen gleichzeitig haben. Im
Testdatenbestand trifft das auf Personen-ID 6 zu.

**Adresse als gemeinsam genutzte Entität.** Adressen stehen nicht als Textfelder in
`Person` oder `Bestellung`, sondern zentral in einer eigenen Tabelle. Eine Adressänderung
wirkt dadurch konsistent auf alle verknüpften Datensätze, statt an mehreren Stellen
nachgepflegt werden zu müssen.

**N:M-Beziehungen mit eigenen Attributen.** Vier Zwischentabellen bilden Beziehungen ab,
die selbst fachliche Daten tragen: `Bestell_Position` die bestellte Menge,
`Lager_Produkt` den Bestand und den Mindestbestand, `Bestellung_Adresse` den Adresstyp,
`Person_Adresse` die Zuordnung. Zusammengesetzte Primärschlüssel verhindern Duplikate.

**Adresstyp statt zweier Fremdschlüssel.** Liefer- und Rechnungsadresse werden über
`Bestellung_Adresse` mit einem `Adresstyp`-ENUM unterschieden. Das erlaubt mehrere
Adressen pro Bestellung, ohne die Bestelltabelle strukturell zu ändern.

**Versand als eigene Entität.** Eine Bestellung kann mehrere Versandvorgänge haben, was
Teillieferungen abbildbar macht.

## Geschäftsregeln auf Datenbankebene

Wo möglich sind Regeln über Constraints umgesetzt: `CHECK` verhindert negative Preise und
Mengen, `UNIQUE` sichert die Eindeutigkeit von IBAN und Lageradresse, `ENUM` begrenzt
Bestellstatus und Adresstyp auf definierte Werte.

Zwei Regeln lassen sich so nicht ausdrücken, weil sie andere Tabellen prüfen müssen.
Dafür sind die Trigger da:

**Lieferadresse-Pflicht bei Statuswechsel.** Eine Bestellung darf den Status `OFFEN` nur
verlassen, wenn ihr mindestens eine Lieferadresse zugeordnet ist. Die Regel greift
bewusst erst beim Statuswechsel, damit eine Bestellung zunächst angelegt und danach
vervollständigt werden kann.

**Versand nur mit Bestellposition.** Ein Versanddatensatz kann nur angelegt werden, wenn
die zugehörige Bestellung mindestens ein Produkt enthält. Das schliesst den Versand
leerer Bestellungen auf Datenbankebene aus.

## Abfragen

Die 15 Abfragen in `04_abfragen.sql` sind nach Komplexität gegliedert und jeweils
kommentiert. Beispiele:

| Stufe | Fragestellung | Technik |
|-------|---------------|---------|
| 1 | Welche Bestellungen sind noch offen? | Einfacher Filter |
| 2 | Welche Kunden haben noch kein Kreditkonto hinterlegt? | `LEFT JOIN` mit `IS NULL` |
| 2 | Welchen Wert hat der gesamte Lagerbestand? | `SUM` über zwei Tabellen |
| 3 | Welche Produkte verkaufen sich am besten? | `GROUP BY` mit `SUM` |
| 3 | Welche Kategorien liegen im Durchschnitt über 500? | `GROUP BY` mit `HAVING` |
| 3 | Welche Mitarbeiter haben mehr als zwei Bestellungen bearbeitet? | Self-Join-Konstellation über `Person` |

Bemerkenswert an Abfrage 6: Kunde und Mitarbeiter stehen beide in `Person`, weshalb die
Tabelle zweimal mit unterschiedlichen Aliassen eingebunden wird.

## Bewusste Einschränkungen

Der Umfang wurde eingegrenzt, um das Modell konsistent zu halten. Nicht abgebildet sind:

- **Zahlungsabwicklung.** Kontodaten sind reine Stammdaten; Transaktionen, Zahlungsstatus
  und Rückerstattungen fehlen.
- **Produktvarianten** wie Rahmenhöhe oder Farbe, die eigene Tabellen für Bestand und
  Preis je Variante erfordern würden.
- **Warenkorb und Sessions.** Der Fokus liegt auf bestätigten Bestellungen.
- **Rabatte, Gutscheine und Preisregeln.**
- **Steuern, Währungen und länderspezifische Logik.**
- **Retouren und Erstattungen.**
- **Versandkostenberechnung** nach Zonen, Gewicht oder Sperrgut.

## Was ich heute anders lösen würde

- **`Bestell_Position` speichert keinen Preis.** Der Preis wird über `Produkt` ermittelt.
  Ändert sich ein Produktpreis, verändern sich damit rückwirkend auch die Werte alter
  Bestellungen. Sauber wäre ein `Positions_Preis` in der Bestellposition, der den Preis
  zum Bestellzeitpunkt festhält.
- **Keine Indizes ausser den automatisch erzeugten.** Bei den Fremdschlüsseln legt MySQL
  Indizes selbst an, aber Spalten wie `Bestell_Datum` oder `Bestell_Status`, nach denen
  regelmässig gefiltert wird, hätten von expliziten Indizes profitiert.
- **Der Lagerbestand wird nicht fortgeschrieben.** `Lager_Produkt.Bestandsmenge` ist ein
  statischer Wert; eine Bestellung reduziert ihn nicht. Ein weiterer Trigger oder eine
  Tabelle für Lagerbewegungen wäre der nächste Schritt.

## Dokumentation

Die vollständige Projektdokumentation liegt unter
[`docs/Projektdokumentation.pdf`](docs/Projektdokumentation.pdf) und enthält die
Anforderungsanalyse nach Entitäten, das relationale Schema mit allen Schlüsseln sowie
die Begründung der Entwurfsentscheidungen.
