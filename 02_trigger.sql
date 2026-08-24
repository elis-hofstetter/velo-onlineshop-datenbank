-- =============================================================
-- Velo-Onlineshop - Trigger
--
-- Zwei Geschaeftsregeln, die sich nicht ueber Constraints abbilden
-- lassen und deshalb auf Datenbankebene erzwungen werden:
--   1) Statuswechsel einer Bestellung nur mit Lieferadresse
--   2) Versand nur fuer Bestellungen mit mindestens einer Position
--
-- Voraussetzung: 01_schema.sql wurde ausgefuehrt.
-- =============================================================

USE DB_Projekt;
DELIMITER $$

CREATE TRIGGER trg_bestellung_muss_lieferadresse_haben
BEFORE UPDATE ON Bestellung
FOR EACH ROW
BEGIN
    IF NEW.Bestell_Status <> 'OFFEN' THEN
        IF NOT EXISTS (
            SELECT 1
            FROM Bestellung_Adresse
            WHERE Bestell_ID = NEW.Bestell_ID
              AND Adresstyp = 'Lieferadresse'
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bestellung muss mindestens eine Lieferadresse haben.';
        END IF;
    END IF;
END$$

DELIMITER ;


DELIMITER $$

CREATE TRIGGER trg_versand_nur_mit_bestellposition
BEFORE INSERT ON Versand
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Bestell_Position
        WHERE Bestell_ID = NEW.Bestell_ID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Versand nicht erlaubt: Bestellung hat keine Positionen.';
    END IF;
END$$

DELIMITER ;

