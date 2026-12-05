-- Sample queries (Oracle)

-- Sponsors that gave more than RM2,000
SELECT S.sponsor_id, S.company_name
FROM SPONSOR S
JOIN RECEIPT R ON S.sponsor_id = R.sponsor_id
WHERE R.amount_in_rm > 2000;

-- Transactions before 2025
SELECT receipt_id, transaction_date, transaction_type, amount_in_rm
FROM RECEIPT
WHERE transaction_date < TO_DATE('2025-01-01', 'YYYY-MM-DD');

-- Donors with or without receipts (LEFT / RIGHT / FULL JOIN work the same way)
SELECT D.donor_id, D.donor_name, R.receipt_id, R.amount_in_rm
FROM DONOR D
LEFT JOIN RECEIPT R ON D.donor_id = R.donor_id;

-- Transaction summary
SELECT SUM(amount_in_rm)   AS total_amount,
       COUNT(amount_in_rm) AS total_receipts,
       MAX(amount_in_rm)   AS highest_amount,
       MIN(amount_in_rm)   AS lowest_amount
FROM RECEIPT;

-- Volunteers who served more than 3 hours at an event
SELECT * FROM VOLUNTEER
WHERE volunteer_id IN (
    SELECT volunteer_id FROM TASK WHERE duration_in_hour > 3
);

-- Animals ready for adoption
SELECT A.animal_id, A.animal_name, A.animal_type
FROM ANIMAL A
JOIN ANIMAL_HEALTH_RECORD H ON A.animal_id = H.animal_id
WHERE H.prepared_for_adoption = 'Y' AND A.adopter_id IS NULL;

-- Set the fixed RM80 Pet Care Programme fee for all volunteers
UPDATE RECEIPT
SET amount_in_rm = 80
WHERE volunteer_id IS NOT NULL;

-- Insert multiple rows
INSERT ALL
    INTO DONOR VALUES ('B001', 'Donor One', 'donor1@example.com', '0120000001', 'Petaling Jaya')
    INTO DONOR VALUES ('B002', 'Donor Two', 'donor2@example.com', '0120000002', 'Shah Alam')
SELECT * FROM DUAL;
