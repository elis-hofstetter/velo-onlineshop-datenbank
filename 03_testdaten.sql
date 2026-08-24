-- =============================================================
-- Velo-Onlineshop - Testdaten
--
-- Konsistenter Beispieldatenbestand: 15 Personen, 20 Adressen,
-- 15 Produkte in 6 Kategorien, 15 Bestellungen mit Positionen,
-- Adressen und Versandvorgaengen.
--
-- Voraussetzung: 01_schema.sql und 02_trigger.sql wurden ausgefuehrt.
-- =============================================================

USE DB_Projekt;
-- 1. Personen (15 Personen)
INSERT INTO Person (Personen_ID, Vorname, Nachname) VALUES
    (1,  'Max',      'Mustermann'),
    (2,  'Erika',    'Muster'),
    (3,  'Hans',     'Meyer'),
    (4,  'Anna',     'Schmidt'),
    (5,  'Peter',    'Keller'),
    (6,  'Julia',    'Weiss'),
    (7,  'Thomas',   'Brunner'),
    (8,  'Sandra',   'Huber'),
    (9,  'Michael',  'Fischer'),
    (10, 'Laura',    'Weber'),
    (11, 'Daniel',   'Schneider'),
    (12, 'Nina',     'Steiner'),
    (13, 'Markus',   'Bauer'),
    (14, 'Lisa',     'Gerber'),
    (15, 'Stefan',   'Zimmermann');

-- 2. Adressen (20 Adressen inkl. Lager-Adressen)
INSERT INTO Adresse (Adressen_ID, Land, Stadt, Strasse, Postleitzahl) VALUES
    (1,  'CH', 'Zürich',      'Bahnhofstrasse 1',    '8001'),
    (2,  'CH', 'Bern',        'Bundesgasse 22',      '3011'),
    (3,  'CH', 'Basel',       'Marktplatz 5',        '4001'),
    (4,  'CH', 'Luzern',      'Seestrasse 9',        '6006'),
    (5,  'CH', 'St. Gallen',  'Gallusstrasse 12',    '9000'),
    (6,  'CH', 'Winterthur',  'Industriestrasse 3',  '8404'),
    (7,  'CH', 'Lausanne',    'Avenue du Marché 7',  '1003'),
    (8,  'CH', 'Zürich',      'Lagerstrasse 10',     '8050'),
    (9,  'CH', 'Basel',       'Industrieweg 5',      '4053'),
    (10, 'CH', 'Genf',        'Rue du Rhône 15',     '1204'),
    (11, 'CH', 'Lugano',      'Via Nassa 8',         '6900'),
    (12, 'CH', 'Thun',        'Hauptgasse 3',        '3600'),
    (13, 'CH', 'Chur',        'Grabenstrasse 21',    '7000'),
    (14, 'CH', 'Aarau',       'Bahnhofplatz 1',      '5000'),
    (15, 'CH', 'Solothurn',   'Hauptgasse 45',       '4500'),
    (16, 'CH', 'Fribourg',    'Rue de Romont 12',    '1700'),
    (17, 'CH', 'Neuchâtel',   'Avenue du Premier 8', '2000'),
    (18, 'CH', 'Schaffhausen','Vordergasse 55',      '8200'),
    (19, 'CH', 'Zug',         'Bahnhofstrasse 20',   '6300'),
    (20, 'CH', 'Baden',       'Weite Gasse 15',      '5400');

-- 3. Kunden und Mitarbeiter (Rollen)
INSERT INTO Kunde (Personen_ID) VALUES
    (1), (2), (3), (6), (7), (8), (9), (10), (11), (12);

INSERT INTO Mitarbeiter (Personen_ID) VALUES
    (4), (5), (6), (13), (14), (15);

-- 4. Person-Adresse Zuordnung
INSERT INTO Person_Adresse (Personen_ID, Adressen_ID) VALUES
    (1,  1),  (1, 2),
    (2,  3),
    (3,  4),
    (4,  5),
    (5,  5),
    (6,  2),
    (7,  10), (7, 11),
    (8,  12),
    (9,  13),
    (10, 14),
    (11, 15),
    (12, 16),
    (13, 17),
    (14, 18),
    (15, 19);

-- 5. Kreditkonten
INSERT INTO Kreditkonto (IBAN, Personen_ID) VALUES
    ('CH00123456780000000001', 1),
    ('CH00123456780000000002', 1),
    ('CH00123456780000000003', 2),
    ('CH00123456780000000004', 6),
    ('CH00123456780000000005', 7),
    ('CH00123456780000000006', 8),
    ('CH00123456780000000007', 9),
    ('CH00123456780000000008', 10),
    ('CH00123456780000000009', 11),
    ('CH00123456780000000010', 12);

-- 6. Kategorien
INSERT INTO Kategorie (Kategorie_ID, Name) VALUES
    (1, 'Mountainbike'),
    (2, 'E-Bike'),
    (3, 'City-Bike'),
    (4, 'Rennrad'),
    (5, 'Kinderfahrrad'),
    (6, 'Zubehör');

-- 7. Lager (mit Adressen-Referenz)
INSERT INTO Lager (Lager_ID, Name, Adressen_ID) VALUES
    (1, 'Hauptlager', 8);

-- 8. Lieferanten (alle liefern zum Hauptlager)
INSERT INTO Lieferant (Lieferanten_ID, Name, Lager_ID) VALUES
    (1, 'BikeSupply GmbH',    1),
    (2, 'Bikeworld AG',       1),
    (3, 'ProBikes AG',        1),
    (4, 'BikeStore GmbH',     1),
    (5, 'VeloTech SA',        1),
    (6, 'SwissBike Partners', 1);

-- 9. Produkte (mit Lieferanten-Referenz)
INSERT INTO Produkt (Produkt_ID, Produkt_Name, Produkt_Preis, Kategorie_ID, Lieferanten_ID) VALUES
    (1,  'Mountainbike Fastline',       699.00, 1, 1),
    (2,  'E-Bike Standard',            2399.00, 2, 2),
    (3,  'City-Bike Classic',           499.00, 3, 3),
    (4,  'Mountainbike Trailrunner',    999.00, 1, 3),
    (5,  'E-Bike goFast',              3499.00, 2, 4),
    (6,  'Rennrad SpeedPro',           1299.00, 4, 1),
    (7,  'Rennrad Aero Elite',         2199.00, 4, 2),
    (8,  'Kinderrad Mini 16',           199.00, 5, 5),
    (9,  'Kinderrad Junior 20',         279.00, 5, 5),
    (10, 'E-Bike City Comfort',        1899.00, 2, 6),
    (11, 'Mountainbike Enduro Pro',    1599.00, 1, 4),
    (12, 'City-Bike Urban',             599.00, 3, 3),
    (13, 'Fahrradhelm ProSafe',          89.00, 6, 6),
    (14, 'Fahrradschloss SecureLock',    49.00, 6, 6),
    (15, 'Fahrradtasche TourPack',       79.00, 6, 5);

-- 10. Lagerbestände (alle Produkte im Hauptlager)
INSERT INTO Lager_Produkt (Lager_ID, Produkt_ID, Bestandsmenge, Minimale_Bestandsmenge) VALUES
    (1, 1,   50, 10),
    (1, 2,  100, 25),
    (1, 3,   15,  5),
    (1, 4,   40, 10),
    (1, 5,  200, 50),
    (1, 6,   35, 10),
    (1, 7,   15,  5),
    (1, 8,   45, 15),
    (1, 9,   40, 12),
    (1, 10,  43,  8),
    (1, 11,  20,  8),
    (1, 12,  30, 10),
    (1, 13, 180, 50),
    (1, 14, 270, 70),
    (1, 15, 115, 35);

-- 11. Versanddienstleister
INSERT INTO Versanddienstleister (Versanddienstleister_ID, Name) VALUES
    (1, 'DHL'),
    (2, 'DPD'),
    (3, 'Post CH'),
    (4, 'UPS');

-- 12. Versandtypen
INSERT INTO Versandtyp (Versandtyp_ID, Name) VALUES
    (1, 'Standard'),
    (2, 'Express'),
    (3, 'Abholung'),
    (4, 'Same-Day');

-- 13. Bestellungen (15 Bestellungen)
INSERT INTO Bestellung (Bestell_ID, Kunden_ID, Mitarbeiter_ID, Bestell_Datum, Bestell_Status) VALUES
    (1,  1,  4,  '2025-01-10 10:15:00', 'OFFEN'),
    (2,  2,  5,  '2025-01-11 14:30:00', 'VERSENDET'),
    (3,  1,  6,  '2025-01-12 09:05:00', 'STORNIERT'),
    (4,  7,  4,  '2025-01-15 11:20:00', 'VERSENDET'),
    (5,  8,  5,  '2025-01-18 16:45:00', 'VERSENDET'),
    (6,  9,  13, '2025-01-20 09:30:00', 'OFFEN'),
    (7,  10, 14, '2025-01-22 13:15:00', 'VERSENDET'),
    (8,  11, 15, '2025-01-25 10:00:00', 'OFFEN'),
    (9,  12, 4,  '2025-02-01 14:20:00', 'VERSENDET'),
    (10, 1,  5,  '2025-02-05 11:45:00', 'VERSENDET'),
    (11, 7,  6,  '2025-02-10 15:30:00', 'OFFEN'),
    (12, 2,  13, '2025-02-15 09:00:00', 'STORNIERT'),
    (13, 8,  14, '2025-02-20 12:30:00', 'VERSENDET'),
    (14, 3,  15, '2025-02-25 16:00:00', 'OFFEN'),
    (15, 6,  4,  '2025-03-01 10:30:00', 'VERSENDET');

-- 14. Bestelladressen (Liefer-/Rechnungsadresse)
INSERT INTO Bestellung_Adresse (Bestell_ID, Adressen_ID, Adresstyp) VALUES
    (1,  1,  'Rechnungsadresse'),
    (1,  2,  'Lieferadresse'),
    (2,  3,  'Rechnungsadresse'),
    (2,  3,  'Lieferadresse'),
    (3,  1,  'Rechnungsadresse'),
    (3,  4,  'Lieferadresse'),
    (4,  10, 'Rechnungsadresse'),
    (4,  11, 'Lieferadresse'),
    (5,  12, 'Rechnungsadresse'),
    (5,  12, 'Lieferadresse'),
    (6,  13, 'Rechnungsadresse'),
    (6,  13, 'Lieferadresse'),
    (7,  14, 'Rechnungsadresse'),
    (7,  14, 'Lieferadresse'),
    (8,  15, 'Rechnungsadresse'),
    (8,  15, 'Lieferadresse'),
    (9,  16, 'Rechnungsadresse'),
    (9,  16, 'Lieferadresse'),
    (10, 1,  'Rechnungsadresse'),
    (10, 2,  'Lieferadresse'),
    (11, 10, 'Rechnungsadresse'),
    (11, 10, 'Lieferadresse'),
    (12, 3,  'Rechnungsadresse'),
    (12, 3,  'Lieferadresse'),
    (13, 12, 'Rechnungsadresse'),
    (13, 12, 'Lieferadresse'),
    (14, 4,  'Rechnungsadresse'),
    (14, 4,  'Lieferadresse'),
    (15, 2,  'Rechnungsadresse'),
    (15, 2,  'Lieferadresse');

-- 15. Bestellpositionen
INSERT INTO Bestell_Position (Bestell_ID, Produkt_ID, Bestell_Menge) VALUES
    (1,  1,  1),
    (1,  5,  3),
    (2,  2,  2),
    (2,  4,  1),
    (3,  3,  1),
    (4,  6,  1),
    (4,  13, 2),
    (4,  14, 1),
    (5,  8,  2),
    (5,  9,  1),
    (6,  10, 1),
    (6,  15, 1),
    (7,  7,  1),
    (7,  13, 1),
    (8,  11, 1),
    (8,  14, 2),
    (9,  12, 2),
    (9,  15, 3),
    (10, 5,  1),
    (10, 13, 2),
    (11, 1,  1),
    (11, 6,  1),
    (12, 2,  1),
    (13, 10, 1),
    (13, 13, 1),
    (13, 14, 1),
    (14, 3,  2),
    (14, 15, 1),
    (15, 7,  1),
    (15, 14, 2);

-- 16. Versandvorgänge
INSERT INTO Versand (Versand_ID, Bestell_ID, Versandtyp_ID, Versanddienstleister_ID, Versand_Datum) VALUES
    (1,  1,  1, 1, '2025-01-11 08:00:00'),
    (2,  2,  2, 2, '2025-01-12 16:45:00'),
    (3,  2,  1, 1, '2025-01-13 09:20:00'),
    (4,  4,  1, 3, '2025-01-16 10:00:00'),
    (5,  5,  2, 1, '2025-01-19 08:30:00'),
    (6,  7,  1, 2, '2025-01-23 14:00:00'),
    (7,  9,  4, 4, '2025-02-01 16:00:00'),
    (8,  10, 1, 3, '2025-02-06 09:15:00'),
    (9,  13, 2, 1, '2025-02-21 11:30:00'),
    (10, 15, 1, 2, '2025-03-02 10:45:00');  


