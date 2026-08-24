-- =============================================================
-- Velo-Onlineshop - Datenbankschema (DDL)
-- 17 Tabellen, Primaer- und Fremdschluessel, Constraints, ENUMs
--
-- Ausfuehren in dieser Reihenfolge:
--   01_schema.sql -> 02_trigger.sql -> 03_testdaten.sql -> 04_abfragen.sql
-- =============================================================

CREATE DATABASE DB_Projekt;

USE DB_Projekt;

CREATE TABLE Person (
    Personen_ID  INT AUTO_INCREMENT PRIMARY KEY,
    Vorname      VARCHAR(50) NOT NULL,
    Nachname     VARCHAR(50) NOT NULL
);

CREATE TABLE Adresse (
    Adressen_ID  INT AUTO_INCREMENT PRIMARY KEY,
    Land         VARCHAR(50) NOT NULL,
    Stadt        VARCHAR(100) NOT NULL,
    Strasse      VARCHAR(100) NOT NULL,
    Postleitzahl VARCHAR(10) NOT NULL
);

CREATE TABLE Kategorie (
    Kategorie_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name         VARCHAR(100) NOT NULL
);

CREATE TABLE Versanddienstleister (
    Versanddienstleister_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name                    VARCHAR(100) NOT NULL
);

CREATE TABLE Versandtyp (
    Versandtyp_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name          VARCHAR(50) NOT NULL
);

CREATE TABLE Kunde (
    Personen_ID INT PRIMARY KEY,
    CONSTRAINT fk_kunde_person
        FOREIGN KEY (Personen_ID) REFERENCES Person(Personen_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Mitarbeiter (
    Personen_ID INT PRIMARY KEY,
    CONSTRAINT fk_mitarbeiter_person
        FOREIGN KEY (Personen_ID) REFERENCES Person(Personen_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE Kreditkonto (
    Kreditkonto_ID INT AUTO_INCREMENT PRIMARY KEY,
    IBAN           VARCHAR(34) NOT NULL,
    Personen_ID    INT NOT NULL,
    CONSTRAINT uq_kreditkonto_iban UNIQUE (IBAN),
    CONSTRAINT fk_kreditkonto_person
        FOREIGN KEY (Personen_ID) REFERENCES Person(Personen_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Lager (
    Lager_ID    INT AUTO_INCREMENT PRIMARY KEY,
    Name        VARCHAR(100) NOT NULL,
    Adressen_ID INT NOT NULL,
    CONSTRAINT uq_lager_adresse UNIQUE (Adressen_ID),
    CONSTRAINT fk_lager_adresse
        FOREIGN KEY (Adressen_ID) REFERENCES Adresse(Adressen_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Lieferant (
    Lieferanten_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name           VARCHAR(100) NOT NULL,
    Lager_ID       INT NOT NULL,
    CONSTRAINT fk_lieferant_lager
        FOREIGN KEY (Lager_ID) REFERENCES Lager(Lager_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Bestellung (
    Bestell_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Kunden_ID      INT NOT NULL,
    Mitarbeiter_ID INT NOT NULL,
    Bestell_Datum  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Bestell_Status ENUM('OFFEN','VERSENDET','STORNIERT') DEFAULT 'OFFEN',
    CONSTRAINT fk_bestellung_kunde
        FOREIGN KEY (Kunden_ID) REFERENCES Kunde(Personen_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bestellung_mitarbeiter
        FOREIGN KEY (Mitarbeiter_ID) REFERENCES Mitarbeiter(Personen_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Produkt (
    Produkt_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Produkt_Name   VARCHAR(100) NOT NULL,
    Produkt_Preis  DECIMAL(10,2) NOT NULL CHECK (Produkt_Preis >= 0),
    Kategorie_ID   INT NOT NULL,
    Lieferanten_ID INT NOT NULL,
    CONSTRAINT fk_produkt_kategorie
        FOREIGN KEY (Kategorie_ID) REFERENCES Kategorie(Kategorie_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_produkt_lieferant
        FOREIGN KEY (Lieferanten_ID) REFERENCES Lieferant(Lieferanten_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE Versand (
    Versand_ID              INT AUTO_INCREMENT PRIMARY KEY,
    Bestell_ID              INT NOT NULL,
    Versandtyp_ID           INT NOT NULL,
    Versanddienstleister_ID INT NOT NULL,
    Versand_Datum           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_versand_bestellung
        FOREIGN KEY (Bestell_ID) REFERENCES Bestellung(Bestell_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_versand_typ
        FOREIGN KEY (Versandtyp_ID) REFERENCES Versandtyp(Versandtyp_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_versand_dienstleister
        FOREIGN KEY (Versanddienstleister_ID) REFERENCES Versanddienstleister(Versanddienstleister_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Person hat Adresse (M:N)
CREATE TABLE Person_Adresse (
    Personen_ID INT NOT NULL,
    Adressen_ID INT NOT NULL,
    PRIMARY KEY (Personen_ID, Adressen_ID),
    CONSTRAINT fk_person_adresse_person
        FOREIGN KEY (Personen_ID) REFERENCES Person(Personen_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_person_adresse_adresse
        FOREIGN KEY (Adressen_ID) REFERENCES Adresse(Adressen_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Produkt in Lager mit Beständen (M:N)
CREATE TABLE Lager_Produkt (
    Lager_ID               INT NOT NULL,
    Produkt_ID             INT NOT NULL,
    Bestandsmenge          INT UNSIGNED NOT NULL DEFAULT 0,
    Minimale_Bestandsmenge INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (Lager_ID, Produkt_ID),
    CONSTRAINT fk_lager_produkt_lager
        FOREIGN KEY (Lager_ID) REFERENCES Lager(Lager_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_lager_produkt_produkt
        FOREIGN KEY (Produkt_ID) REFERENCES Produkt(Produkt_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (Bestandsmenge >= 0),
    CHECK (Minimale_Bestandsmenge >= 0)
);

-- Bestellpositionen (M:N Bestellung–Produkt)
CREATE TABLE Bestell_Position (
    Bestell_ID    INT NOT NULL,
    Produkt_ID    INT NOT NULL,
    Bestell_Menge INT UNSIGNED NOT NULL,
    PRIMARY KEY (Bestell_ID, Produkt_ID),
    CONSTRAINT fk_bestell_position_bestellung
        FOREIGN KEY (Bestell_ID) REFERENCES Bestellung(Bestell_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_bestell_position_produkt
        FOREIGN KEY (Produkt_ID) REFERENCES Produkt(Produkt_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (Bestell_Menge > 0)
);

-- Adressen pro Bestellung (Liefer-/Rechnungsadresse)
CREATE TABLE Bestellung_Adresse (
    Bestell_ID  INT NOT NULL,
    Adressen_ID INT NOT NULL,
    Adresstyp   ENUM('Lieferadresse','Rechnungsadresse','Sonstige') NOT NULL,
    PRIMARY KEY (Bestell_ID, Adressen_ID, Adresstyp),
    CONSTRAINT fk_bestellung_adresse_bestellung
        FOREIGN KEY (Bestell_ID) REFERENCES Bestellung(Bestell_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_bestellung_adresse_adresse
        FOREIGN KEY (Adressen_ID) REFERENCES Adresse(Adressen_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);
