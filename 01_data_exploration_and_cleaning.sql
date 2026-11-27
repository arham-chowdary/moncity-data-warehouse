-- =========================================================
-- FIT5137 Assignment 2 - MonCity Data Warehouse
-- C2: Operational Database Exploration and Data Cleaning
-- Student Schema: S36402893
-- =========================================================


-- =========================================================
-- 1. FACULTY AND PASSENGER DATA EXPLORATION
-- =========================================================

-- Inspect the FACULTY source table and understand available faculty records.
SELECT *
FROM MonCity.FACULTY;

-- Inspect the PASSENGER source table and its attributes.
SELECT *
FROM MonCity.PASSENGER;

-- Check referential integrity between PASSENGER and FACULTY.
-- This identifies passengers whose FACULTYID does not exist in FACULTY.
SELECT p.*
FROM MonCity.PASSENGER p
LEFT JOIN MonCity.FACULTY f
    ON p.FACULTYID = f.FACULTYID
WHERE f.FACULTYID IS NULL;

-- Profile the number of passengers associated with each faculty.
SELECT FACULTYID, COUNT(*) AS TOTAL_PASSENGERS
FROM MonCity.PASSENGER
GROUP BY FACULTYID
ORDER BY FACULTYID;

-- Check whether PASSENGERID contains duplicate primary-key values.
SELECT PASSENGERID, COUNT(*) AS OCCURRENCES
FROM MonCity.PASSENGER
GROUP BY PASSENGERID
HAVING COUNT(*) > 1;

-- Check PASSENGER for missing mandatory attribute values.
SELECT *
FROM MonCity.PASSENGER
WHERE PASSENGERID IS NULL
   OR PASSENGERNAME IS NULL
   OR PASSENGERROLE IS NULL
   OR PASSENGERGENDER IS NULL
   OR PASSENGERAGE IS NULL
   OR FACULTYID IS NULL;

-- Profile passenger age to understand the source data range
-- before creating the warehouse age-group dimension.
SELECT
    MIN(PASSENGERAGE) AS MIN_AGE,
    MAX(PASSENGERAGE) AS MAX_AGE,
    AVG(PASSENGERAGE) AS AVG_AGE
FROM MonCity.PASSENGER;

-- Examine passenger-role distribution.
SELECT PASSENGERROLE, COUNT(*) AS TOTAL
FROM MonCity.PASSENGER
GROUP BY PASSENGERROLE
ORDER BY PASSENGERROLE;

-- Examine passenger-gender distribution.
SELECT PASSENGERGENDER, COUNT(*) AS TOTAL
FROM MonCity.PASSENGER
GROUP BY PASSENGERGENDER
ORDER BY PASSENGERGENDER;


-- =========================================================
-- 2. CAR DATA EXPLORATION
-- =========================================================

-- Inspect all self-driving car records.
SELECT *
FROM MonCity.CAR;

-- Examine car body types and their associated seating capacities.
SELECT CARBODYTYPE,
       NUMSEATS,
       COUNT(*) AS TOTAL
FROM MonCity.CAR
GROUP BY CARBODYTYPE, NUMSEATS
ORDER BY CARBODYTYPE, NUMSEATS;

-- Check for duplicate vehicle registration numbers.
SELECT REGISTRATIONNO, COUNT(*) AS OCCURRENCES
FROM MonCity.CAR
GROUP BY REGISTRATIONNO
HAVING COUNT(*) > 1;

-- Check CAR records for missing values.
SELECT *
FROM MonCity.CAR
WHERE REGISTRATIONNO IS NULL
   OR CARMODEL IS NULL
   OR MANUFACTURINGYEAR IS NULL
   OR CARBODYTYPE IS NULL
   OR NUMSEATS IS NULL;


-- =========================================================
-- 3. BOOKING DATA EXPLORATION
-- =========================================================

-- Inspect booking transactions.
SELECT *
FROM MonCity.BOOKING;

-- Check for duplicate BOOKINGID values.
-- This identified duplicate booking T1218.
SELECT BOOKINGID, COUNT(*) AS OCCURRENCES
FROM MonCity.BOOKING
GROUP BY BOOKINGID
HAVING COUNT(*) > 1;

-- Inspect both occurrences of the duplicate booking.
SELECT *
FROM MonCity.BOOKING
WHERE BOOKINGID = 'T1218';

-- Check BOOKING records for missing mandatory values.
SELECT *
FROM MonCity.BOOKING
WHERE BOOKINGID IS NULL
   OR REGISTRATIONNO IS NULL
   OR BOOKINGDATE IS NULL
   OR DEPARTUREZONE IS NULL
   OR DESTINATIONZONE IS NULL
   OR PASSENGERID IS NULL;

-- Validate BOOKING vehicle references against CAR.
SELECT b.*
FROM MonCity.BOOKING b
LEFT JOIN MonCity.CAR c
    ON b.REGISTRATIONNO = c.REGISTRATIONNO
WHERE c.REGISTRATIONNO IS NULL;

-- Validate BOOKING passenger references against PASSENGER.
SELECT b.*
FROM MonCity.BOOKING b
LEFT JOIN MonCity.PASSENGER p
    ON b.PASSENGERID = p.PASSENGERID
WHERE p.PASSENGERID IS NULL;

-- Profile bookings by departure zone.
SELECT DEPARTUREZONE, COUNT(*) AS TOTAL
FROM MonCity.BOOKING
GROUP BY DEPARTUREZONE
ORDER BY DEPARTUREZONE;

-- Profile bookings by destination zone.
SELECT DESTINATIONZONE, COUNT(*) AS TOTAL
FROM MonCity.BOOKING
GROUP BY DESTINATIONZONE
ORDER BY DESTINATIONZONE;

-- Identify the booking date range available in the source system.
SELECT
    MIN(BOOKINGDATE) AS EARLIEST_BOOKING,
    MAX(BOOKINGDATE) AS LATEST_BOOKING
FROM MonCity.BOOKING;


-- =========================================================
-- 4. MAINTENANCE DATA EXPLORATION
-- =========================================================

-- Inspect individual vehicle maintenance records.
SELECT *
FROM MonCity.MAINTENANCE;

-- Check for duplicate MAINTENANCEID values.
SELECT MAINTENANCEID, COUNT(*) AS OCCURRENCES
FROM MonCity.MAINTENANCE
GROUP BY MAINTENANCEID
HAVING COUNT(*) > 1;

-- Check MAINTENANCE records for missing mandatory values.
SELECT *
FROM MonCity.MAINTENANCE
WHERE MAINTENANCEID IS NULL
   OR REGISTRATIONNO IS NULL
   OR MAINTENANCEDATE IS NULL
   OR MAINTENANCETYPE IS NULL
   OR MAINTENANCECOST IS NULL
   OR TEAMID IS NULL;

-- Profile maintenance-cost values to identify unreasonable values.
-- This revealed a minimum cost of -200.
SELECT
    MIN(MAINTENANCECOST) AS MIN_COST,
    MAX(MAINTENANCECOST) AS MAX_COST,
    AVG(MAINTENANCECOST) AS AVG_COST
FROM MonCity.MAINTENANCE;

-- Explicitly identify negative maintenance costs.
SELECT *
FROM MonCity.MAINTENANCE
WHERE MAINTENANCECOST < 0;

-- Validate vehicle references in MAINTENANCE.
SELECT m.*
FROM MonCity.MAINTENANCE m
LEFT JOIN MonCity.CAR c
    ON m.REGISTRATIONNO = c.REGISTRATIONNO
WHERE c.REGISTRATIONNO IS NULL;

-- Validate maintenance-type references.
SELECT m.*
FROM MonCity.MAINTENANCE m
LEFT JOIN MonCity.MAINTENANCETYPE mt
    ON m.MAINTENANCETYPE = mt.MAINTENANCETYPE
WHERE mt.MAINTENANCETYPE IS NULL;

-- Validate maintenance-team references.
SELECT m.*
FROM MonCity.MAINTENANCE m
LEFT JOIN MonCity.MAINTENANCETEAM t
    ON m.TEAMID = t.TEAMID
WHERE t.TEAMID IS NULL;

-- Identify the maintenance date range.
SELECT
    MIN(MAINTENANCEDATE) AS EARLIEST_MAINTENANCE,
    MAX(MAINTENANCEDATE) AS LATEST_MAINTENANCE
FROM MonCity.MAINTENANCE;


-- =========================================================
-- 5. ACCIDENT DATA EXPLORATION
-- =========================================================

-- Inspect accident records.
SELECT *
FROM MonCity.ACCIDENTINFO;

-- Check for duplicate accident identifiers.
SELECT ACCIDENTID, COUNT(*) AS OCCURRENCES
FROM MonCity.ACCIDENTINFO
GROUP BY ACCIDENTID
HAVING COUNT(*) > 1;

-- Check accident records for missing values.
-- This identified a record with a missing ACCIDENTID.
SELECT *
FROM MonCity.ACCIDENTINFO
WHERE ACCIDENTID IS NULL
   OR ACCIDENTZONE IS NULL
   OR CAR_DAMAGE_SEVERITY IS NULL
   OR ERRORCODE IS NULL;

-- Count accident records with missing identifiers.
SELECT COUNT(*) AS MISSING_ACCIDENT_IDS
FROM MonCity.ACCIDENTINFO
WHERE ACCIDENTID IS NULL;

-- Profile accident records by damage severity.
SELECT CAR_DAMAGE_SEVERITY, COUNT(*) AS TOTAL
FROM MonCity.ACCIDENTINFO
GROUP BY CAR_DAMAGE_SEVERITY
ORDER BY CAR_DAMAGE_SEVERITY;

-- Profile accident records by zone.
SELECT ACCIDENTZONE, COUNT(*) AS TOTAL
FROM MonCity.ACCIDENTINFO
GROUP BY ACCIDENTZONE
ORDER BY ACCIDENTZONE;

-- Validate ERRORCODE references used by ACCIDENTINFO.
-- This identifies error codes not present in the ERROR master table.
SELECT a.*
FROM MonCity.ACCIDENTINFO a
LEFT JOIN MonCity.ERROR e
    ON a.ERRORCODE = e.ERRORCODE
WHERE e.ERRORCODE IS NULL;


-- =========================================================
-- 6. ERROR MASTER DATA EXPLORATION
-- =========================================================

-- Inspect available accident error codes and descriptions.
SELECT *
FROM MonCity.ERROR;

-- Display error messages clearly to inspect text-quality issues.
SELECT
    ERRORCODE,
    '[' || ERRORMESSAGE || ']' AS ERROR_MESSAGE
FROM MonCity.ERROR
ORDER BY ERRORCODE;

-- Search for spelling and formatting inconsistencies in error messages.
-- This identified issues such as 'systeem' and 'Unknow'.
SELECT *
FROM MonCity.ERROR
WHERE ERRORMESSAGE LIKE '%systeem%'
   OR ERRORMESSAGE LIKE '%Unknow %'
   OR ERRORMESSAGE LIKE '%:%';


-- =========================================================
-- 7. CAR-ACCIDENT BRIDGE EXPLORATION
-- =========================================================

-- Inspect the bridge linking cars to accidents.
SELECT *
FROM MonCity.CARACCIDENT;

-- Check for duplicate car-accident combinations.
SELECT REGISTRATIONNO,
       ACCIDENTID,
       COUNT(*) AS OCCURRENCES
FROM MonCity.CARACCIDENT
GROUP BY REGISTRATIONNO, ACCIDENTID
HAVING COUNT(*) > 1;

-- Validate accident references in CARACCIDENT.
SELECT ca.*
FROM MonCity.CARACCIDENT ca
LEFT JOIN MonCity.ACCIDENTINFO a
    ON ca.ACCIDENTID = a.ACCIDENTID
WHERE a.ACCIDENTID IS NULL;

-- Validate car references in CARACCIDENT.
SELECT ca.*
FROM MonCity.CARACCIDENT ca
LEFT JOIN MonCity.CAR c
    ON ca.REGISTRATIONNO = c.REGISTRATIONNO
WHERE c.REGISTRATIONNO IS NULL;

-- Check CARACCIDENT bridge for NULL key values.
SELECT *
FROM MonCity.CARACCIDENT
WHERE REGISTRATIONNO IS NULL
   OR ACCIDENTID IS NULL;


-- =========================================================
-- 8. MAINTENANCE TEAM / RESEARCH CENTRE RELATIONSHIP
-- =========================================================

-- Inspect the BELONGTO bridge between maintenance teams
-- and research centres.
SELECT *
FROM MonCity.BELONGTO;

-- Check for duplicate team-centre combinations.
SELECT TEAMID,
       CENTERID,
       COUNT(*) AS OCCURRENCES
FROM MonCity.BELONGTO
GROUP BY TEAMID, CENTERID
HAVING COUNT(*) > 1;

-- Validate TEAMID references in BELONGTO.
SELECT b.*
FROM MonCity.BELONGTO b
LEFT JOIN MonCity.MAINTENANCETEAM t
    ON b.TEAMID = t.TEAMID
WHERE t.TEAMID IS NULL;

-- Validate CENTERID references in BELONGTO.
SELECT b.*
FROM MonCity.BELONGTO b
LEFT JOIN MonCity.RESEARCHCENTER r
    ON b.CENTERID = r.CENTERID
WHERE r.CENTERID IS NULL;

-- Check BELONGTO for NULL bridge keys.
SELECT *
FROM MonCity.BELONGTO
WHERE TEAMID IS NULL
   OR CENTERID IS NULL;


-- =========================================================
-- 9. RESEARCH CENTRE DATA QUALITY CHECKS
-- =========================================================

SELECT *
FROM MonCity.RESEARCHCENTER;

-- Check for duplicate research-centre identifiers.
SELECT CENTERID, COUNT(*) AS OCCURRENCES
FROM MonCity.RESEARCHCENTER
GROUP BY CENTERID
HAVING COUNT(*) > 1;

-- Check research-centre records for missing values.
SELECT *
FROM MonCity.RESEARCHCENTER
WHERE CENTERID IS NULL
   OR CENTERNAME IS NULL
   OR PHONE IS NULL
   OR OPENINGHOUR IS NULL;


-- =========================================================
-- 10. MAINTENANCE TEAM DATA QUALITY CHECKS
-- =========================================================

SELECT *
FROM MonCity.MAINTENANCETEAM;

-- Check for duplicate maintenance-team identifiers.
SELECT TEAMID, COUNT(*) AS OCCURRENCES
FROM MonCity.MAINTENANCETEAM
GROUP BY TEAMID
HAVING COUNT(*) > 1;

-- Check maintenance-team records for missing values.
SELECT *
FROM MonCity.MAINTENANCETEAM
WHERE TEAMID IS NULL
   OR TEAMLEADER IS NULL
   OR PHONE IS NULL;


-- =========================================================
-- 11. MAINTENANCE TYPE DATA QUALITY CHECKS
-- =========================================================

SELECT *
FROM MonCity.MAINTENANCETYPE;

-- Check for duplicate maintenance-type identifiers.
SELECT MAINTENANCETYPE, COUNT(*) AS OCCURRENCES
FROM MonCity.MAINTENANCETYPE
GROUP BY MAINTENANCETYPE
HAVING COUNT(*) > 1;

-- Check maintenance-type records for missing values.
SELECT *
FROM MonCity.MAINTENANCETYPE
WHERE MAINTENANCETYPE IS NULL
   OR MAINTENANCEDESCRIPTION IS NULL;


-- =========================================================
-- 12. ADDITIONAL MASTER-DATA VALIDATION
-- =========================================================

-- Check for duplicate ERROR codes.
SELECT ERRORCODE, COUNT(*) AS OCCURRENCES
FROM MonCity.ERROR
GROUP BY ERRORCODE
HAVING COUNT(*) > 1;

-- Check ERROR for missing values.
SELECT *
FROM MonCity.ERROR
WHERE ERRORCODE IS NULL
   OR ERRORMESSAGE IS NULL;

-- Check for duplicate FACULTY identifiers.
SELECT FACULTYID, COUNT(*) AS OCCURRENCES
FROM MonCity.FACULTY
GROUP BY FACULTYID
HAVING COUNT(*) > 1;

-- Check FACULTY records for missing values.
SELECT *
FROM MonCity.FACULTY
WHERE FACULTYID IS NULL
   OR FACULTYNAME IS NULL
   OR ZONE IS NULL;


-- =========================================================
-- 13. FURTHER INVESTIGATION OF IDENTIFIED ANOMALIES
-- =========================================================

-- Examine expected maintenance-cost patterns for each maintenance type.
-- This supports correcting M2000 from -200 to 200 because other
-- M002 records consistently use a positive cost of 200.
SELECT
    MAINTENANCETYPE,
    MAINTENANCECOST,
    COUNT(*) AS TOTAL
FROM MonCity.MAINTENANCE
GROUP BY MAINTENANCETYPE, MAINTENANCECOST
ORDER BY MAINTENANCETYPE, MAINTENANCECOST;

-- Join maintenance types to descriptions to strengthen
-- the evidence for the maintenance-cost correction.
SELECT
    mt.MAINTENANCETYPE,
    mt.MAINTENANCEDESCRIPTION,
    m.MAINTENANCECOST,
    COUNT(*) AS TOTAL
FROM MonCity.MAINTENANCE m
JOIN MonCity.MAINTENANCETYPE mt
    ON m.MAINTENANCETYPE = mt.MAINTENANCETYPE
GROUP BY
    mt.MAINTENANCETYPE,
    mt.MAINTENANCEDESCRIPTION,
    m.MAINTENANCECOST
ORDER BY mt.MAINTENANCETYPE, m.MAINTENANCECOST;

-- Profile accident counts by error code.
-- This exposed the invalid Error010 value.
SELECT
    ERRORCODE,
    COUNT(*) AS TOTAL
FROM MonCity.ACCIDENTINFO
GROUP BY ERRORCODE
ORDER BY ERRORCODE;

-- Investigate accident A2000 and compare its Error010 value
-- against the valid ERROR master-data codes.
SELECT
    a.ACCIDENTID,
    a.ACCIDENTZONE,
    a.CAR_DAMAGE_SEVERITY,
    a.ERRORCODE,
    e.ERRORCODE AS VALID_ERRORCODE,
    e.ERRORMESSAGE
FROM MonCity.ACCIDENTINFO a
CROSS JOIN MonCity.ERROR e
WHERE a.ACCIDENTID = 'A2000'
ORDER BY e.ERRORCODE;

-- Check whether invalid faculty values are caused by
-- leading or trailing whitespace.
SELECT
    FACULTYID,
    LENGTH(FACULTYID) AS ORIGINAL_LENGTH,
    LENGTH(TRIM(FACULTYID)) AS TRIMMED_LENGTH
FROM MonCity.PASSENGER
WHERE FACULTYID <> TRIM(FACULTYID);

-- Check faculty codes for case inconsistency.
SELECT FACULTYID, COUNT(*) AS TOTAL
FROM MonCity.PASSENGER
GROUP BY FACULTYID
HAVING FACULTYID <> UPPER(FACULTYID);


-- =========================================================
-- 14. CREATE CLEAN WORKING TABLES
-- =========================================================

-- Confirm the Oracle schema used for Assignment 2.
SELECT USER AS CURRENT_SCHEMA
FROM DUAL;

-- Review existing user tables before creating A2 working tables.
SELECT TABLE_NAME
FROM USER_TABLES
ORDER BY TABLE_NAME;


-- =========================================================
-- 15. CLEANING ISSUE 1:
-- INVALID PASSENGER -> FACULTY REFERENCE
-- =========================================================

-- Create a working copy so the original MonCity source is not modified.
CREATE TABLE A2_PASSENGER_CLEAN AS
SELECT *
FROM MonCity.PASSENGER;

-- Confirm that all source passenger records were copied.
SELECT COUNT(*)
FROM A2_PASSENGER_CLEAN;

-- Replace the invalid faculty value 'Alienware' for passenger U163
-- with a controlled 'Unknown' category rather than inventing
-- a valid faculty assignment.
UPDATE A2_PASSENGER_CLEAN
SET FACULTYID = 'Unknown'
WHERE PASSENGERID = 'U163'
  AND FACULTYID = 'Alienware';

COMMIT;

-- Verify the corrected passenger record.
SELECT *
FROM A2_PASSENGER_CLEAN
WHERE PASSENGERID = 'U163';

-- Validate that no remaining invalid faculty references exist,
-- excluding the deliberately controlled 'Unknown' value.
SELECT p.*
FROM A2_PASSENGER_CLEAN p
LEFT JOIN MonCity.FACULTY f
    ON p.FACULTYID = f.FACULTYID
WHERE f.FACULTYID IS NULL
  AND p.FACULTYID <> 'Unknown';


-- =========================================================
-- 16. CLEANING ISSUE 2:
-- EXACT DUPLICATE BOOKING RECORD
-- =========================================================

-- Create a clean working copy of BOOKING.
CREATE TABLE A2_BOOKING_CLEAN AS
SELECT *
FROM MonCity.BOOKING;

-- Confirm source row count before cleaning.
SELECT COUNT(*)
FROM A2_BOOKING_CLEAN;

-- Inspect duplicate booking T1218 before cleaning.
SELECT *
FROM A2_BOOKING_CLEAN
WHERE BOOKINGID = 'T1218';

-- Remove only additional copies of an exact duplicate record.
-- ROW_NUMBER keeps one occurrence and deletes rn > 1.
DELETE FROM A2_BOOKING_CLEAN
WHERE ROWID IN (
    SELECT rid
    FROM (
        SELECT ROWID AS rid,
               ROW_NUMBER() OVER (
                   PARTITION BY BOOKINGID, REGISTRATIONNO, BOOKINGDATE,
                                DEPARTUREZONE, DESTINATIONZONE, PASSENGERID
                   ORDER BY ROWID
               ) AS rn
        FROM A2_BOOKING_CLEAN
    )
    WHERE rn > 1
);

COMMIT;

-- Verify that T1218 now appears only once.
SELECT *
FROM A2_BOOKING_CLEAN
WHERE BOOKINGID = 'T1218';

-- Confirm the cleaned booking row count.
SELECT COUNT(*) AS TOTAL_ROWS
FROM A2_BOOKING_CLEAN;

-- Final duplicate-key validation.
SELECT BOOKINGID, COUNT(*) AS OCCURRENCES
FROM A2_BOOKING_CLEAN
GROUP BY BOOKINGID
HAVING COUNT(*) > 1;


-- =========================================================
-- 17. CLEANING ISSUE 3:
-- INVALID NEGATIVE MAINTENANCE COST
-- =========================================================

-- Create a clean working copy of MAINTENANCE.
CREATE TABLE A2_MAINTENANCE_CLEAN AS
SELECT *
FROM MonCity.MAINTENANCE;

SELECT COUNT(*) AS TOTAL_ROWS
FROM A2_MAINTENANCE_CLEAN;

-- Inspect maintenance record M2000 before correction.
SELECT *
FROM A2_MAINTENANCE_CLEAN
WHERE MAINTENANCEID = 'M2000';

-- Correct the anomalous -200 value to 200.
-- The correction is supported by the observed cost pattern
-- for maintenance type M002 in the source data.
UPDATE A2_MAINTENANCE_CLEAN
SET MAINTENANCECOST = 200
WHERE MAINTENANCEID = 'M2000'
  AND MAINTENANCECOST = -200;

COMMIT;

-- Verify the corrected M2000 record.
SELECT *
FROM A2_MAINTENANCE_CLEAN
WHERE MAINTENANCEID = 'M2000';

-- Confirm that no negative maintenance costs remain.
SELECT *
FROM A2_MAINTENANCE_CLEAN
WHERE MAINTENANCECOST < 0;


-- =========================================================
-- 18. CLEANING ISSUE 4:
-- MISSING ACCIDENT IDENTIFIER
-- =========================================================

-- Create a clean working copy of ACCIDENTINFO.
CREATE TABLE A2_ACCIDENTINFO_CLEAN AS
SELECT *
FROM MonCity.ACCIDENTINFO;

SELECT COUNT(*) AS TOTAL_ROWS
FROM A2_ACCIDENTINFO_CLEAN;

-- Display the accident record with the missing key before cleaning.
SELECT *
FROM A2_ACCIDENTINFO_CLEAN
WHERE ACCIDENTID IS NULL;

-- Preserve the record by assigning a controlled unknown identifier
-- rather than deleting the accident and losing fact information.
UPDATE A2_ACCIDENTINFO_CLEAN
SET ACCIDENTID = 'UNKNOWN_ACCIDENT'
WHERE ACCIDENTID IS NULL;

COMMIT;

-- Verify that the missing accident identifier has been addressed.
SELECT *
FROM A2_ACCIDENTINFO_CLEAN
WHERE ACCIDENTID = 'UNKNOWN_ACCIDENT'
   OR ACCIDENTID IS NULL;


-- =========================================================
-- 19. CLEANING ISSUE 5:
-- INVALID ACCIDENT ERROR-CODE REFERENCE
-- =========================================================

-- Inspect the invalid Error010 record.
SELECT *
FROM A2_ACCIDENTINFO_CLEAN
WHERE ERRORCODE = 'Error010';

-- Replace the invalid error code with a controlled unknown category.
-- This preserves the accident record without assigning it
-- an unsupported valid error category.
UPDATE A2_ACCIDENTINFO_CLEAN
SET ERRORCODE = 'UNKNOWN_ERROR'
WHERE ACCIDENTID = 'A2000'
  AND ERRORCODE = 'Error010';

COMMIT;

-- Verify that A2000 was corrected and Error010 no longer remains.
SELECT *
FROM A2_ACCIDENTINFO_CLEAN
WHERE ACCIDENTID = 'A2000'
   OR ERRORCODE = 'Error010';


-- =========================================================
-- 20. CLEANING ISSUE 6:
-- ERROR MASTER-DATA TEXT QUALITY AND UNKNOWN MEMBER
-- =========================================================

-- Create a clean working copy of the ERROR master table.
CREATE TABLE A2_ERROR_CLEAN AS
SELECT *
FROM MonCity.ERROR;

SELECT COUNT(*) AS TOTAL_ROWS
FROM A2_ERROR_CLEAN;

-- Add a controlled unknown member to support accident records
-- whose original ERRORCODE does not have a valid master-data match.
INSERT INTO A2_ERROR_CLEAN (
    ERRORCODE,
    ERRORMESSAGE
)
VALUES (
    'UNKNOWN_ERROR',
    'Unknown or invalid error code'
);

COMMIT;

-- Verify the additional unknown member.
SELECT *
FROM A2_ERROR_CLEAN
ORDER BY ERRORCODE;

-- Correct obvious spelling and formatting errors in descriptions.
UPDATE A2_ERROR_CLEAN
SET ERRORMESSAGE = 'Lidar system failed: Unable to locate'
WHERE ERRORCODE = 'Error004';

UPDATE A2_ERROR_CLEAN
SET ERRORMESSAGE = 'Unknown issue: please contact with maintenance team'
WHERE ERRORCODE = 'Error005';

COMMIT;

-- Verify the corrected descriptions.
SELECT *
FROM A2_ERROR_CLEAN
WHERE ERRORCODE IN ('Error004', 'Error005')
ORDER BY ERRORCODE;


-- =========================================================
-- 21. FINAL DATA-CLEANING VALIDATION
-- =========================================================

-- Confirm that all non-Unknown passenger faculty values
-- now have a matching FACULTY record.
SELECT p.*
FROM A2_PASSENGER_CLEAN p
LEFT JOIN MonCity.FACULTY f
    ON p.FACULTYID = f.FACULTYID
WHERE f.FACULTYID IS NULL
  AND p.FACULTYID <> 'Unknown';

-- Confirm no duplicate booking IDs remain.
SELECT BOOKINGID, COUNT(*) AS OCCURRENCES
FROM A2_BOOKING_CLEAN
GROUP BY BOOKINGID
HAVING COUNT(*) > 1;

-- Confirm no negative maintenance costs remain.
SELECT *
FROM A2_MAINTENANCE_CLEAN
WHERE MAINTENANCECOST < 0;

-- Confirm no accident records have a NULL accident identifier.
SELECT *
FROM A2_ACCIDENTINFO_CLEAN
WHERE ACCIDENTID IS NULL;

-- Confirm the invalid Error010 code no longer exists in cleaned accidents.
SELECT *
FROM A2_ACCIDENTINFO_CLEAN
WHERE ERRORCODE = 'Error010';

-- Review the final corrected / controlled ERROR master-data records.
SELECT *
FROM A2_ERROR_CLEAN
WHERE ERRORCODE IN ('Error004', 'Error005', 'UNKNOWN_ERROR')
ORDER BY ERRORCODE;