-- SPCA Selangor animal shelter database (Oracle / Oracle APEX)
-- 12 tables in 3NF + adoption-eligibility trigger

CREATE TABLE STAFF (
    staff_id        VARCHAR2(10) PRIMARY KEY,
    manager_id      VARCHAR2(10) REFERENCES STAFF(staff_id),   -- unary: staff manages staff
    staff_name      VARCHAR2(100) NOT NULL,
    staff_phone     VARCHAR2(20)  NOT NULL,
    department      VARCHAR2(50)  NOT NULL,
    position        VARCHAR2(50)  NOT NULL
);

CREATE TABLE EVENT (
    event_id            VARCHAR2(10) PRIMARY KEY,
    event_name          VARCHAR2(50)  NOT NULL,
    event_type          VARCHAR2(50)  NOT NULL,
    event_date          DATE          NOT NULL,
    event_location      VARCHAR2(250) NOT NULL,
    collaborator        VARCHAR2(100),
    participant_number  NUMBER        NOT NULL
);

CREATE TABLE SPONSOR (
    sponsor_id      VARCHAR2(10) PRIMARY KEY,
    event_id        VARCHAR2(10) REFERENCES EVENT(event_id),
    company_name    VARCHAR2(100) NOT NULL,
    company_phone   VARCHAR2(20)  NOT NULL,
    company_email   VARCHAR2(100) NOT NULL
);

CREATE TABLE DONOR (
    donor_id        VARCHAR2(10) PRIMARY KEY,
    donor_name      VARCHAR2(100) NOT NULL,
    donor_email     VARCHAR2(100) NOT NULL,
    donor_phone     VARCHAR2(20)  NOT NULL,
    donor_address   VARCHAR2(250) NOT NULL
);

CREATE TABLE VOLUNTEER (
    volunteer_id    VARCHAR2(10) PRIMARY KEY,
    volunteer_name  VARCHAR2(100) NOT NULL,
    volunteer_email VARCHAR2(100) NOT NULL,
    volunteer_phone VARCHAR2(20)  NOT NULL,
    volunteer_age   NUMBER        NOT NULL
);

CREATE TABLE VOLUNTEER_ACTIVITY (
    volunteer_id          VARCHAR2(10) REFERENCES VOLUNTEER(volunteer_id),
    duty_date             DATE,
    volunteering_activity VARCHAR2(50) NOT NULL,
    PRIMARY KEY (volunteer_id, duty_date)
);

CREATE TABLE TASK (
    volunteer_id      VARCHAR2(10) REFERENCES VOLUNTEER(volunteer_id),
    event_id          VARCHAR2(10) REFERENCES EVENT(event_id),
    duration_in_hour  NUMBER NOT NULL,
    PRIMARY KEY (volunteer_id, event_id)
);

CREATE TABLE ADOPTER (
    adopter_id      VARCHAR2(10) PRIMARY KEY,
    staff_id        VARCHAR2(10) NOT NULL REFERENCES STAFF(staff_id),  -- interviewer
    adopter_name    VARCHAR2(100) NOT NULL,
    adopter_ic      VARCHAR2(20)  NOT NULL,
    adopter_address VARCHAR2(250) NOT NULL,
    adopter_phone   VARCHAR2(20)  NOT NULL
);

CREATE TABLE ANIMAL (
    animal_id       VARCHAR2(10) PRIMARY KEY,
    adopter_id      VARCHAR2(10) REFERENCES ADOPTER(adopter_id),
    volunteer_id    VARCHAR2(10) REFERENCES VOLUNTEER(volunteer_id),  -- caretaker
    animal_name     VARCHAR2(50) NOT NULL,
    animal_age      NUMBER       NOT NULL,
    animal_gender   CHAR(1)      NOT NULL CHECK (animal_gender IN ('M', 'F')),
    animal_type     VARCHAR2(10) NOT NULL CHECK (animal_type IN ('Cat', 'Dog')),
    checkin_date    DATE         NOT NULL
);

CREATE TABLE ANIMAL_HEALTH_RECORD (
    animal_id                 VARCHAR2(10) PRIMARY KEY REFERENCES ANIMAL(animal_id),
    staff_id                  VARCHAR2(10) NOT NULL REFERENCES STAFF(staff_id),
    checkin_health_condition  VARCHAR2(250) NOT NULL,
    vaccination_count         NUMBER  DEFAULT 0 NOT NULL,
    neutered                  CHAR(1) DEFAULT 'N' NOT NULL CHECK (neutered IN ('Y', 'N')),
    prepared_for_adoption     CHAR(1) DEFAULT 'N' NOT NULL CHECK (prepared_for_adoption IN ('Y', 'N')),
    -- eligible only if vaccinated 3 times and neutered
    CHECK (prepared_for_adoption = 'N' OR (vaccination_count >= 3 AND neutered = 'Y'))
);

CREATE TABLE ANIMAL_MEDICAL_HISTORY (
    animal_id               VARCHAR2(10) REFERENCES ANIMAL(animal_id),
    illness_date            DATE,
    staff_id                VARCHAR2(10) NOT NULL REFERENCES STAFF(staff_id),
    illness                 VARCHAR2(100) NOT NULL,
    recovery_date           DATE,
    illness_duration_in_day NUMBER,
    quarantine              CHAR(1) DEFAULT 'N' NOT NULL CHECK (quarantine IN ('Y', 'N')),
    PRIMARY KEY (animal_id, illness_date)
);

CREATE TABLE RECEIPT (
    receipt_id          VARCHAR2(10) PRIMARY KEY,
    sponsor_id          VARCHAR2(10),
    donor_id            VARCHAR2(10),
    adopter_id          VARCHAR2(10),
    volunteer_id        VARCHAR2(10) UNIQUE,   -- one PCP fee receipt per volunteer
    transaction_date    DATE         NOT NULL,
    transaction_type    VARCHAR2(20) NOT NULL,  -- Sponsorship / Donation / Adoption / Volunteering
    amount_in_rm        NUMBER(10,2) NOT NULL,
    transaction_method  VARCHAR2(20) NOT NULL,
    sponsorship_type    VARCHAR2(20),           -- One-time / Monthly / Annually
    donation_area       VARCHAR2(50),
    CONSTRAINT fk_receipt_sponsor   FOREIGN KEY (sponsor_id)   REFERENCES SPONSOR(sponsor_id),
    CONSTRAINT fk_receipt_donor     FOREIGN KEY (donor_id)     REFERENCES DONOR(donor_id),
    CONSTRAINT fk_receipt_adopter   FOREIGN KEY (adopter_id)   REFERENCES ADOPTER(adopter_id),
    CONSTRAINT fk_receipt_volunteer FOREIGN KEY (volunteer_id) REFERENCES VOLUNTEER(volunteer_id)
);

-- An animal can only be given an adopter once prepared_for_adoption = 'Y'
CREATE OR REPLACE TRIGGER trg_check_adoption_status
BEFORE INSERT OR UPDATE ON ANIMAL
FOR EACH ROW
WHEN (NEW.adopter_id IS NOT NULL)
DECLARE
    v_prepared CHAR(1);
BEGIN
    SELECT prepared_for_adoption INTO v_prepared
    FROM ANIMAL_HEALTH_RECORD
    WHERE animal_id = :NEW.animal_id;

    IF v_prepared = 'N' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Animal is not prepared for adoption and cannot have an adopter.');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20003, 'Animal has no health record and cannot have an adopter.');
END;
/
