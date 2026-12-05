# SPCA Animal Shelter Database

A relational database and Oracle APEX app for SPCA Selangor, an animal welfare organisation. It replaces scattered manual records for animals, medical care, adoptions, volunteers, donations and sponsorships.

Database course group project. I was the group leader. The business rules came from an interview with SPCA Selangor's marketing manager.

**Tech:** Oracle SQL, PL/SQL, Oracle APEX, Lucidchart (ERD)

## Files
- `schema.sql`: 12 tables with PKs, FKs, constraints and the adoption trigger
- `queries.sql`: joins, aggregates, nested queries, UPDATE and INSERT ALL
- `erd.png`: normalised ERD
- `apex_app.png`: APEX CRUD app (dummy data)

## Design
- **Tables:** STAFF, EVENT, SPONSOR, DONOR, VOLUNTEER, VOLUNTEER_ACTIVITY, TASK, ADOPTER, ANIMAL, ANIMAL_HEALTH_RECORD, ANIMAL_MEDICAL_HISTORY, RECEIPT
- **Normalisation:** UNF → 3NF. The volunteer duty repeating group was split out into VOLUNTEER_ACTIVITY.
- **Business rules enforced:**
  - Every payment links to a receipt.
  - An animal is adoptable only after 3 vaccinations and neutering.
- **Trigger:** `trg_check_adoption_status` blocks giving an animal an adopter unless `prepared_for_adoption = 'Y'`.
- **Testing:** FK integrity, PK uniqueness, NOT NULL, dependency on DROP, data types, and the trigger.
- **App:** APEX pages to search, sort, add, edit, delete and download records for every table. FK columns use SQL select lists.

![ERD](erd.png)
![APEX app](apex_app.png)

## Run
Run `schema.sql`, then `queries.sql`, in Oracle (APEX SQL Workshop or SQL*Plus).
