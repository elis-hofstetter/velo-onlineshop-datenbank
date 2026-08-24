USE DB_Projekt;

-- =============================================
-- LEVEL 1: EINFACHE QUERIES
-- (Keine oder einfache Joins, einfache Filter)
-- =============================================

-- Query 1: Produkte die teurer als 1000 sind
-- Zeigt alle Produkte an, deren Preis über 1000 liegt. Dies hilft, hochpreisige Artikel schnell zu identifizieren.
SELECT Produkt_Name, Produkt_Preis
FROM Produkt
WHERE Produkt_Preis > 1000;

-- Query 2: Offene Bestellungen anzeigen
-- Listet alle Bestellungen auf, die noch nicht versendet oder storniert wurden. Nützlich für die tägliche Arbeitsplanung.
SELECT Bestell_ID, Bestell_Datum, Bestell_Status
FROM Bestellung
WHERE Bestell_Status = 'OFFEN';

-- Query 3: Lieferanten und zugehörige Lager
-- Listet auf, welcher Lieferant an welches Lager liefert. Zeigt die logistischen Verknüpfungen.
SELECT l.Name AS Lieferant, la.Name AS Lager
FROM Lieferant l JOIN Lager la ON l.Lager_ID = la.Lager_ID;


-- =============================================
-- LEVEL 2: MITTELSCHWERE QUERIES
-- (Mehrere Joins, einfache Aggregationen)
-- =============================================

-- Query 4: Wohnorte der Kunden
-- Zeigt an, in welcher Stadt die Kunden wohnen. Dient der geografischen Kundenanalyse.
SELECT p.Vorname, p.Nachname, a.Stadt
FROM Person p
JOIN Person_Adresse pa ON p.Personen_ID = pa.Personen_ID
JOIN Adresse a ON pa.Adressen_ID = a.Adressen_ID;

-- Query 5: Versanddetails mit Dienstleister und Typ
-- Zeigt für versendete Bestellungen den Dienstleister und die Versandart an. Wichtig für die Sendungsverfolgung.
SELECT v.Bestell_ID, vd.Name AS Dienstleister, vt.Name AS Versandart, v.Versand_Datum
FROM Versand v
JOIN Versanddienstleister vd ON v.Versanddienstleister_ID = vd.Versanddienstleister_ID
JOIN Versandtyp vt ON v.Versandtyp_ID = vt.Versandtyp_ID;

-- Query 6: Bestellübersicht mit Kunden- und Mitarbeiternamen
-- Zeigt Details zu Bestellungen inklusive der Namen von Kunde und zuständigem Mitarbeiter. Verbindet drei Tabellen für eine komplette Übersicht.
SELECT b.Bestell_ID, b.Bestell_Datum, k.Nachname AS Kunde, m.Nachname AS Mitarbeiter
FROM Bestellung b 
JOIN Person k ON b.Kunden_ID = k.Personen_ID
JOIN Person m ON b.Mitarbeiter_ID = m.Personen_ID
ORDER BY b.Bestell_Datum DESC;

-- Query 7: Lieferadressen der Bestellungen
-- Listet die spezifischen Lieferadressen für getätigte Bestellungen auf. Unterscheidet Liefer- von Rechnungsadressen.
SELECT b.Bestell_ID, a.Strasse, a.Stadt, ba.Adresstyp
FROM Bestellung b
JOIN Bestellung_Adresse ba ON b.Bestell_ID = ba.Bestell_ID
JOIN Adresse a ON ba.Adressen_ID = a.Adressen_ID
WHERE ba.Adresstyp = 'Lieferadresse';

-- Query 8: Kunden die noch kein Kreditkonto hinterlegt haben
-- Findet Kunden, für die noch keine IBAN im System gespeichert ist. Wichtig für die Stammdatenpflege.
SELECT p.Vorname, p.Nachname
FROM Person p 
JOIN Kunde k ON p.Personen_ID = k.Personen_ID
LEFT JOIN Kreditkonto kk ON p.Personen_ID = kk.Personen_ID
WHERE kk.IBAN IS NULL;

-- Query 9: Anzahl Produkte in der Kategorie 'Mountainbike'
-- Zählt, wie viele verschiedene Mountainbike-Modelle im Sortiment geführt werden. Dient der Sortimentsanalyse.
SELECT COUNT(p.Produkt_ID) AS "Anzahl Mountainbikes"
FROM Produkt p JOIN Kategorie k ON p.Kategorie_ID = k.Kategorie_ID
WHERE k.Name = 'Mountainbike';

-- Query 10: Gesamtwert aller Produkte im Lager
-- Berechnet den totalen finanziellen Wert aller aktuell gelagerten Produkte. Wichtig für die Inventur und Bilanzierung.
SELECT SUM(p.Produkt_Preis * lp.Bestandsmenge) AS "Gesamtwert Lager"
FROM Produkt p JOIN Lager_Produkt lp ON p.Produkt_ID = lp.Produkt_ID;


-- =============================================
-- LEVEL 3: KOMPLEXE QUERIES
-- (Group By, Having, Komplexe Aggregationen)
-- =============================================

-- Query 11: Teuerstes und günstigstes Produkt pro Kategorie
-- Findet für jede Produktkategorie den höchsten und niedrigsten Preis. Zeigt die Preisspanne innerhalb der Kategorien.
SELECT k.Name AS Kategorie, MAX(p.Produkt_Preis) AS Teuerstes, MIN(p.Produkt_Preis) AS Guenstigstes
FROM Kategorie k JOIN Produkt p ON k.Kategorie_ID = p.Kategorie_ID
GROUP BY k.Kategorie_ID, k.Name
ORDER BY Teuerstes DESC;

-- Query 12: Meistverkaufte Produkte nach Menge
-- Summiert die bestellten Mengen pro Produkt. Identifiziert die Bestseller im Sortiment.
SELECT p.Produkt_Name, SUM(bp.Bestell_Menge) AS "Verkaufte Menge"
FROM Bestell_Position bp JOIN Produkt p ON bp.Produkt_ID = p.Produkt_ID
GROUP BY p.Produkt_ID, p.Produkt_Name
ORDER BY SUM(bp.Bestell_Menge) DESC;

-- Query 13: Anzahl Bestellungen pro Kunde
-- Ermittelt, wie oft jeder Kunde bereits bestellt hat. Hilft dabei, Stammkunden zu erkennen.
SELECT p.Nachname, p.Vorname, COUNT(b.Bestell_ID) AS "Anzahl Bestellungen"
FROM Person p 
JOIN Kunde k ON p.Personen_ID = k.Personen_ID
LEFT JOIN Bestellung b ON k.Personen_ID = b.Kunden_ID
GROUP BY p.Personen_ID, p.Nachname, p.Vorname
ORDER BY COUNT(b.Bestell_ID) DESC;

-- Query 14: Kategorien mit einem Durchschnittspreis über 500
-- Filtert Kategorien heraus, deren Produkte im Schnitt teurer als 500 sind. Identifiziert Hochpreissegmente.
SELECT k.Name, AVG(p.Produkt_Preis) AS Durchschnittspreis
FROM Kategorie k JOIN Produkt p ON k.Kategorie_ID = p.Kategorie_ID
GROUP BY k.Kategorie_ID, k.Name
HAVING AVG(p.Produkt_Preis) > 500
ORDER BY Durchschnittspreis DESC;

-- Query 15: Mitarbeiter die mehr als 2 Bestellungen bearbeitet haben
-- Zeigt Mitarbeiter an, die besonders viele Bestellungen abgewickelt haben. Dient der Leistungsanalyse.
SELECT p.Nachname, COUNT(b.Bestell_ID) AS "Bearbeitete Bestellungen"
FROM Mitarbeiter m 
JOIN Person p ON m.Personen_ID = p.Personen_ID
JOIN Bestellung b ON m.Personen_ID = b.Mitarbeiter_ID
GROUP BY p.Personen_ID, p.Nachname
HAVING COUNT(b.Bestell_ID) > 2;
