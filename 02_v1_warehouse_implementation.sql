/* =========================================================
   FIT5137 Assignment 2
   Data Warehouse Implementation
   Version 1 - Highest Level of Aggregation
   ========================================================= */


/* =========================================================
   SECTION 1: CREATE VERSION-1 DIMENSION AND FACT TABLES
   ========================================================= */


/* ---------------------------------------------------------
   Booking Dimensions
   --------------------------------------------------------- */

CREATE TABLE A2_TIMEDIM (
    TIMEID NUMBER PRIMARY KEY,
    MONTH NUMBER,
    MONTHNAME VARCHAR2(20),
    YEAR NUMBER
);

CREATE TABLE A2_FACULTYDIM (
    FACULTYID VARCHAR2(20) PRIMARY KEY,
    FACULTYNAME VARCHAR2(100)
);

CREATE TABLE A2_AGEGROUPDIM (
    AGEGROUPID NUMBER PRIMARY KEY,
    AGEGROUPDESCRIPTION VARCHAR2(50),
    MINAGE NUMBER,
    MAXAGE NUMBER
);

CREATE TABLE A2_CARBODYTYPEDIM (
    CARBODYTYPEID NUMBER PRIMARY KEY,
    CARBODYTYPE VARCHAR2(50),
    NUMSEATS NUMBER
);


/* ---------------------------------------------------------
   Booking Fact
   Grain:
   Month x Faculty x Passenger Age Group x Car Body Type

   Measure:
   Number of booking records
   --------------------------------------------------------- */

CREATE TABLE A2_BOOKINGFACT (
    TIMEID NUMBER,
    FACULTYID VARCHAR2(20),
    AGEGROUPID NUMBER,
    CARBODYTYPEID NUMBER,
    NUMBEROFBOOKINGS NUMBER,

    CONSTRAINT PK_A2_BOOKINGFACT PRIMARY KEY
        (TIMEID, FACULTYID, AGEGROUPID, CARBODYTYPEID),

    CONSTRAINT FK_A2_BF_TIME FOREIGN KEY (TIMEID)
        REFERENCES A2_TIMEDIM(TIMEID),

    CONSTRAINT FK_A2_BF_FACULTY FOREIGN KEY (FACULTYID)
        REFERENCES A2_FACULTYDIM(FACULTYID),

    CONSTRAINT FK_A2_BF_AGEGROUP FOREIGN KEY (AGEGROUPID)
        REFERENCES A2_AGEGROUPDIM(AGEGROUPID),

    CONSTRAINT FK_A2_BF_CARBODY FOREIGN KEY (CARBODYTYPEID)
        REFERENCES A2_CARBODYTYPEDIM(CARBODYTYPEID)
);


/* ---------------------------------------------------------
   Maintenance Dimensions
   --------------------------------------------------------- */

CREATE TABLE A2_MAINTTYPEDIM (
    MAINTENANCETYPEID VARCHAR2(20) PRIMARY KEY,
    MAINTENANCEDESCRIPTION VARCHAR2(100)
);

CREATE TABLE A2_RESEARCHCENTERDIM (
    CENTERID VARCHAR2(20) PRIMARY KEY,
    CENTERNAME VARCHAR2(100)
);


/* ---------------------------------------------------------
   Maintenance Team Group Dimension

   Maintenance teams may belong to more than one research
   centre. GROUPLIST stores the unique centre combination.

   WEIGHTFACTOR represents the reciprocal of the number of
   research centres in the group and can be used to avoid
   double counting in allocated analysis.
   --------------------------------------------------------- */

CREATE TABLE A2_TEAMGROUPDIM (
    TEAMGROUPID NUMBER PRIMARY KEY,
    GROUPLIST VARCHAR2(200),
    WEIGHTFACTOR NUMBER
);


/* ---------------------------------------------------------
   Bridge between team groups and research centres.
   Resolves the many-to-many relationship.
   --------------------------------------------------------- */

CREATE TABLE A2_TEAMCENTERBRIDGE (
    TEAMGROUPID NUMBER,
    CENTERID VARCHAR2(20),

    CONSTRAINT PK_A2_TEAMCENTERBRIDGE
        PRIMARY KEY (TEAMGROUPID, CENTERID),

    CONSTRAINT FK_A2_TCB_GROUP
        FOREIGN KEY (TEAMGROUPID)
        REFERENCES A2_TEAMGROUPDIM(TEAMGROUPID),

    CONSTRAINT FK_A2_TCB_CENTER
        FOREIGN KEY (CENTERID)
        REFERENCES A2_RESEARCHCENTERDIM(CENTERID)
);


/* ---------------------------------------------------------
   Maintenance Fact
   Grain:
   Maintenance Type x Car Body Type x Team Group

   Measures:
   Number of maintenance records
   Total maintenance cost
   --------------------------------------------------------- */

CREATE TABLE A2_MAINTENANCEFACT (
    MAINTENANCETYPEID VARCHAR2(20),
    CARBODYTYPEID NUMBER,
    TEAMGROUPID NUMBER,
    NUMBEROFMAINTENANCERECORDS NUMBER,
    TOTALMAINTENANCECOST NUMBER,

    CONSTRAINT PK_A2_MAINTFACT PRIMARY KEY
        (MAINTENANCETYPEID, CARBODYTYPEID, TEAMGROUPID),

    CONSTRAINT FK_A2_MF_MAINTTYPE FOREIGN KEY (MAINTENANCETYPEID)
        REFERENCES A2_MAINTTYPEDIM(MAINTENANCETYPEID),

    CONSTRAINT FK_A2_MF_CARBODY FOREIGN KEY (CARBODYTYPEID)
        REFERENCES A2_CARBODYTYPEDIM(CARBODYTYPEID),

    CONSTRAINT FK_A2_MF_TEAMGROUP FOREIGN KEY (TEAMGROUPID)
        REFERENCES A2_TEAMGROUPDIM(TEAMGROUPID)
);


/* ---------------------------------------------------------
   Accident Dimensions
   --------------------------------------------------------- */

CREATE TABLE A2_CARDIM (
    CARID NUMBER PRIMARY KEY,
    REGISTRATIONNO VARCHAR2(20) UNIQUE
);

CREATE TABLE A2_ACCIDENTZONEDIM (
    ACCIDENTZONEID NUMBER PRIMARY KEY,
    ACCIDENTZONE VARCHAR2(20)
);

CREATE TABLE A2_ERRORDIM (
    ERRORID NUMBER PRIMARY KEY,
    ERRORCODE VARCHAR2(20)
);

CREATE TABLE A2_DAMAGESEVERITYDIM (
    DAMAGESEVERITYID NUMBER PRIMARY KEY,
    DAMAGESEVERITY VARCHAR2(50)
);


/* ---------------------------------------------------------
   Accident Fact
   Grain:
   Car x Accident Zone x Error Code x Damage Severity

   Measure:
   Number of accident participations
   --------------------------------------------------------- */

CREATE TABLE A2_ACCIDENTFACT (
    CARID NUMBER,
    ACCIDENTZONEID NUMBER,
    ERRORID NUMBER,
    DAMAGESEVERITYID NUMBER,
    NUMBEROFACCIDENTS NUMBER,

    CONSTRAINT PK_A2_ACCIDENTFACT PRIMARY KEY
        (CARID, ACCIDENTZONEID, ERRORID, DAMAGESEVERITYID),

    CONSTRAINT FK_A2_AF_CAR FOREIGN KEY (CARID)
        REFERENCES A2_CARDIM(CARID),

    CONSTRAINT FK_A2_AF_ZONE FOREIGN KEY (ACCIDENTZONEID)
        REFERENCES A2_ACCIDENTZONEDIM(ACCIDENTZONEID),

    CONSTRAINT FK_A2_AF_ERROR FOREIGN KEY (ERRORID)
        REFERENCES A2_ERRORDIM(ERRORID),

    CONSTRAINT FK_A2_AF_DAMAGE FOREIGN KEY (DAMAGESEVERITYID)
        REFERENCES A2_DAMAGESEVERITYDIM(DAMAGESEVERITYID)
);


/* =========================================================
   SECTION 2: POPULATE BOOKING DIMENSIONS
   ========================================================= */


/* ---------------------------------------------------------
   Time Dimension
   TIMEID is represented as YYYYMM so each month in each year
   is stored separately.
   --------------------------------------------------------- */

INSERT INTO A2_TIMEDIM (
    TIMEID,
    MONTH,
    MONTHNAME,
    YEAR
)
SELECT DISTINCT
    TO_NUMBER(TO_CHAR(BOOKINGDATE, 'YYYYMM')),
    EXTRACT(MONTH FROM BOOKINGDATE),
    TRIM(TO_CHAR(BOOKINGDATE, 'Month')),
    EXTRACT(YEAR FROM BOOKINGDATE)
FROM A2_BOOKING_CLEAN;

COMMIT;


/* ---------------------------------------------------------
   Faculty Dimension
   Includes an Unknown member to preserve cleaned passengers
   whose original faculty reference was invalid.
   --------------------------------------------------------- */

INSERT INTO A2_FACULTYDIM (
    FACULTYID,
    FACULTYNAME
)
SELECT
    FACULTYID,
    FACULTYNAME
FROM MonCity.FACULTY;

INSERT INTO A2_FACULTYDIM (
    FACULTYID,
    FACULTYNAME
)
VALUES (
    'Unknown',
    'Unknown Faculty'
);

COMMIT;


/* ---------------------------------------------------------
   Passenger Age Group Dimension

   Young adults:        18-35
   Middle-aged adults:  36-59
   Old-aged adults:     60+
   --------------------------------------------------------- */

INSERT INTO A2_AGEGROUPDIM
    (AGEGROUPID, AGEGROUPDESCRIPTION, MINAGE, MAXAGE)
VALUES
    (1, 'Young adults', 18, 35);

INSERT INTO A2_AGEGROUPDIM
    (AGEGROUPID, AGEGROUPDESCRIPTION, MINAGE, MAXAGE)
VALUES
    (2, 'Middle-aged adults', 36, 59);

INSERT INTO A2_AGEGROUPDIM
    (AGEGROUPID, AGEGROUPDESCRIPTION, MINAGE, MAXAGE)
VALUES
    (3, 'Old-aged adults', 60, 999);

COMMIT;


/* ---------------------------------------------------------
   Car Body Type Dimension
   --------------------------------------------------------- */

INSERT INTO A2_CARBODYTYPEDIM
    (CARBODYTYPEID, CARBODYTYPE, NUMSEATS)
VALUES
    (1, 'Bus', 40);

INSERT INTO A2_CARBODYTYPEDIM
    (CARBODYTYPEID, CARBODYTYPE, NUMSEATS)
VALUES
    (2, 'Mini Bus', 20);

INSERT INTO A2_CARBODYTYPEDIM
    (CARBODYTYPEID, CARBODYTYPE, NUMSEATS)
VALUES
    (3, 'People Mover', 10);

COMMIT;


/* =========================================================
   SECTION 3: POPULATE BOOKING FACT
   ========================================================= */


/* ---------------------------------------------------------
   Aggregate cleaned booking records according to the
   Version-1 booking fact grain.
   --------------------------------------------------------- */

INSERT INTO A2_BOOKINGFACT (
    TIMEID,
    FACULTYID,
    AGEGROUPID,
    CARBODYTYPEID,
    NUMBEROFBOOKINGS
)
SELECT
    TO_NUMBER(TO_CHAR(b.BOOKINGDATE, 'YYYYMM')) AS TIMEID,
    p.FACULTYID,

    CASE
        WHEN p.PASSENGERAGE BETWEEN 18 AND 35 THEN 1
        WHEN p.PASSENGERAGE BETWEEN 36 AND 59 THEN 2
        WHEN p.PASSENGERAGE >= 60 THEN 3
    END AS AGEGROUPID,

    CASE
        WHEN c.CARBODYTYPE = 'Bus' THEN 1
        WHEN c.CARBODYTYPE = 'Mini Bus' THEN 2
        WHEN c.CARBODYTYPE = 'People Mover' THEN 3
    END AS CARBODYTYPEID,

    COUNT(*) AS NUMBEROFBOOKINGS

FROM A2_BOOKING_CLEAN b

JOIN A2_PASSENGER_CLEAN p
    ON b.PASSENGERID = p.PASSENGERID

JOIN MonCity.CAR c
    ON b.REGISTRATIONNO = c.REGISTRATIONNO

GROUP BY
    TO_NUMBER(TO_CHAR(b.BOOKINGDATE, 'YYYYMM')),
    p.FACULTYID,

    CASE
        WHEN p.PASSENGERAGE BETWEEN 18 AND 35 THEN 1
        WHEN p.PASSENGERAGE BETWEEN 36 AND 59 THEN 2
        WHEN p.PASSENGERAGE >= 60 THEN 3
    END,

    CASE
        WHEN c.CARBODYTYPE = 'Bus' THEN 1
        WHEN c.CARBODYTYPE = 'Mini Bus' THEN 2
        WHEN c.CARBODYTYPE = 'People Mover' THEN 3
    END;

COMMIT;


/* Validate booking fact population.
   Expected total cleaned booking count = 10000. */

SELECT
    COUNT(*) AS FACT_ROWS,
    SUM(NUMBEROFBOOKINGS) AS TOTAL_BOOKINGS
FROM A2_BOOKINGFACT;


/* =========================================================
   SECTION 4: POPULATE MAINTENANCE DIMENSIONS AND BRIDGE
   ========================================================= */


/* ---------------------------------------------------------
   Maintenance Type Dimension
   --------------------------------------------------------- */

INSERT INTO A2_MAINTTYPEDIM (
    MAINTENANCETYPEID,
    MAINTENANCEDESCRIPTION
)
SELECT
    MAINTENANCETYPE,
    MAINTENANCEDESCRIPTION
FROM MonCity.MAINTENANCETYPE;

COMMIT;


/* ---------------------------------------------------------
   Research Centre Dimension
   --------------------------------------------------------- */

INSERT INTO A2_RESEARCHCENTERDIM (
    CENTERID,
    CENTERNAME
)
SELECT
    CENTERID,
    CENTERNAME
FROM MonCity.RESEARCHCENTER;

COMMIT;


/* ---------------------------------------------------------
   Team Group Dimension

   LISTAGG creates the complete centre membership list for
   each maintenance team.

   Teams sharing the same centre combination share the same
   TEAMGROUPID.

   Weight factor = 1 / number of centres in the group.
   --------------------------------------------------------- */

INSERT INTO A2_TEAMGROUPDIM (
    TEAMGROUPID,
    GROUPLIST,
    WEIGHTFACTOR
)
WITH TEAM_GROUPS AS (
    SELECT
        TEAMID,
        LISTAGG(CENTERID, ',')
            WITHIN GROUP (ORDER BY CENTERID) AS GROUPLIST,
        COUNT(*) AS CENTER_COUNT
    FROM MonCity.BELONGTO
    GROUP BY TEAMID
),
UNIQUE_GROUPS AS (
    SELECT DISTINCT
        GROUPLIST,
        CENTER_COUNT
    FROM TEAM_GROUPS
)
SELECT
    DENSE_RANK() OVER (ORDER BY GROUPLIST) AS TEAMGROUPID,
    GROUPLIST,
    1 / CENTER_COUNT AS WEIGHTFACTOR
FROM UNIQUE_GROUPS;

COMMIT;


/* ---------------------------------------------------------
   Team-Centre Bridge

   Links each unique team group to every research centre
   contained in that group.
   --------------------------------------------------------- */

INSERT INTO A2_TEAMCENTERBRIDGE (
    TEAMGROUPID,
    CENTERID
)
WITH TEAM_GROUPS AS (
    SELECT
        TEAMID,
        LISTAGG(CENTERID, ',')
            WITHIN GROUP (ORDER BY CENTERID) AS GROUPLIST
    FROM MonCity.BELONGTO
    GROUP BY TEAMID
),
GROUP_MAP AS (
    SELECT
        tg.TEAMID,
        d.TEAMGROUPID
    FROM TEAM_GROUPS tg
    JOIN A2_TEAMGROUPDIM d
        ON tg.GROUPLIST = d.GROUPLIST
)
SELECT DISTINCT
    gm.TEAMGROUPID,
    b.CENTERID
FROM GROUP_MAP gm
JOIN MonCity.BELONGTO b
    ON gm.TEAMID = b.TEAMID;

COMMIT;


/* =========================================================
   SECTION 5: POPULATE MAINTENANCE FACT
   ========================================================= */


/* ---------------------------------------------------------
   Maintenance Fact population.

   Team membership is converted into its corresponding
   TEAMGROUPID before aggregation. This avoids multiplying
   maintenance records through the many-to-many bridge.
   --------------------------------------------------------- */

INSERT INTO A2_MAINTENANCEFACT (
    MAINTENANCETYPEID,
    CARBODYTYPEID,
    TEAMGROUPID,
    NUMBEROFMAINTENANCERECORDS,
    TOTALMAINTENANCECOST
)
WITH TEAM_GROUPS AS (
    SELECT
        TEAMID,
        LISTAGG(CENTERID, ',')
            WITHIN GROUP (ORDER BY CENTERID) AS GROUPLIST
    FROM MonCity.BELONGTO
    GROUP BY TEAMID
)
SELECT
    m.MAINTENANCETYPE,
    cb.CARBODYTYPEID,
    tgdim.TEAMGROUPID,
    COUNT(*) AS NUMBEROFMAINTENANCERECORDS,
    SUM(m.MAINTENANCECOST) AS TOTALMAINTENANCECOST

FROM A2_MAINTENANCE_CLEAN m

JOIN MonCity.CAR c
    ON m.REGISTRATIONNO = c.REGISTRATIONNO

JOIN A2_CARBODYTYPEDIM cb
    ON c.CARBODYTYPE = cb.CARBODYTYPE
   AND c.NUMSEATS = cb.NUMSEATS

JOIN TEAM_GROUPS tg
    ON m.TEAMID = tg.TEAMID

JOIN A2_TEAMGROUPDIM tgdim
    ON tg.GROUPLIST = tgdim.GROUPLIST

GROUP BY
    m.MAINTENANCETYPE,
    cb.CARBODYTYPEID,
    tgdim.TEAMGROUPID;

COMMIT;


/* Validate maintenance fact population.

   Expected:
   Maintenance records = 1001
   Total maintenance cost = 302900
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS FACT_ROWS,
    SUM(NUMBEROFMAINTENANCERECORDS) AS TOTAL_MAINTENANCE_RECORDS,
    SUM(TOTALMAINTENANCECOST) AS TOTAL_MAINTENANCE_COST
FROM A2_MAINTENANCEFACT;


/* =========================================================
   SECTION 6: POPULATE ACCIDENT DIMENSIONS
   ========================================================= */


/* ---------------------------------------------------------
   Car Dimension
   --------------------------------------------------------- */

INSERT INTO A2_CARDIM (
    CARID,
    REGISTRATIONNO
)
SELECT
    ROW_NUMBER() OVER (ORDER BY REGISTRATIONNO) AS CARID,
    REGISTRATIONNO
FROM MonCity.CAR;

COMMIT;


/* ---------------------------------------------------------
   Accident Zone Dimension
   --------------------------------------------------------- */

INSERT INTO A2_ACCIDENTZONEDIM
    (ACCIDENTZONEID, ACCIDENTZONE)
VALUES
    (1, 'ZoneA');

INSERT INTO A2_ACCIDENTZONEDIM
    (ACCIDENTZONEID, ACCIDENTZONE)
VALUES
    (2, 'ZoneB');

INSERT INTO A2_ACCIDENTZONEDIM
    (ACCIDENTZONEID, ACCIDENTZONE)
VALUES
    (3, 'ZoneC');

INSERT INTO A2_ACCIDENTZONEDIM
    (ACCIDENTZONEID, ACCIDENTZONE)
VALUES
    (4, 'ZoneD');

COMMIT;


/* ---------------------------------------------------------
   Error Dimension

   Uses cleaned error data so UNKNOWN_ERROR is included.
   --------------------------------------------------------- */

INSERT INTO A2_ERRORDIM (
    ERRORID,
    ERRORCODE
)
SELECT
    ROW_NUMBER() OVER (ORDER BY ERRORCODE) AS ERRORID,
    ERRORCODE
FROM A2_ERROR_CLEAN;

COMMIT;


/* ---------------------------------------------------------
   Damage Severity Dimension
   --------------------------------------------------------- */

INSERT INTO A2_DAMAGESEVERITYDIM (
    DAMAGESEVERITYID,
    DAMAGESEVERITY
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY CAR_DAMAGE_SEVERITY
    ) AS DAMAGESEVERITYID,
    CAR_DAMAGE_SEVERITY

FROM (
    SELECT DISTINCT
        CAR_DAMAGE_SEVERITY
    FROM A2_ACCIDENTINFO_CLEAN
);

COMMIT;


/* ---------------------------------------------------------
   Unknown Car Member

   Some accident records cannot be linked to a valid car.
   Rather than discarding these records, they are assigned
   to an Unknown car member.
   --------------------------------------------------------- */

INSERT INTO A2_CARDIM (
    CARID,
    REGISTRATIONNO
)
VALUES (
    0,
    'Unknown'
);

COMMIT;


/* =========================================================
   SECTION 7: POPULATE ACCIDENT FACT
   ========================================================= */


/* ---------------------------------------------------------
   Accident Fact population.

   Part 1:
   Accidents linked to valid cars through CARACCIDENT.

   Part 2:
   Accident records without a valid car relationship are
   assigned to CARID = 0 (Unknown).

   Multi-car accidents are represented once for each car
   involved because the fact grain includes Car.
   --------------------------------------------------------- */

INSERT INTO A2_ACCIDENTFACT (
    CARID,
    ACCIDENTZONEID,
    ERRORID,
    DAMAGESEVERITYID,
    NUMBEROFACCIDENTS
)
SELECT
    CARID,
    ACCIDENTZONEID,
    ERRORID,
    DAMAGESEVERITYID,
    COUNT(*) AS NUMBEROFACCIDENTS

FROM (

    /* Accidents linked to known cars */

    SELECT
        cd.CARID,
        zd.ACCIDENTZONEID,
        ed.ERRORID,
        dd.DAMAGESEVERITYID

    FROM MonCity.CARACCIDENT ca

    JOIN A2_ACCIDENTINFO_CLEAN a
        ON ca.ACCIDENTID = a.ACCIDENTID

    JOIN A2_CARDIM cd
        ON ca.REGISTRATIONNO = cd.REGISTRATIONNO

    JOIN A2_ACCIDENTZONEDIM zd
        ON a.ACCIDENTZONE = zd.ACCIDENTZONE

    JOIN A2_ERRORDIM ed
        ON a.ERRORCODE = ed.ERRORCODE

    JOIN A2_DAMAGESEVERITYDIM dd
        ON a.CAR_DAMAGE_SEVERITY = dd.DAMAGESEVERITY


    UNION ALL


    /* Accidents without a valid car relationship */

    SELECT
        0 AS CARID,
        zd.ACCIDENTZONEID,
        ed.ERRORID,
        dd.DAMAGESEVERITYID

    FROM A2_ACCIDENTINFO_CLEAN a

    JOIN A2_ACCIDENTZONEDIM zd
        ON a.ACCIDENTZONE = zd.ACCIDENTZONE

    JOIN A2_ERRORDIM ed
        ON a.ERRORCODE = ed.ERRORCODE

    JOIN A2_DAMAGESEVERITYDIM dd
        ON a.CAR_DAMAGE_SEVERITY = dd.DAMAGESEVERITY

    WHERE NOT EXISTS (
        SELECT 1
        FROM MonCity.CARACCIDENT ca
        WHERE ca.ACCIDENTID = a.ACCIDENTID
    )

)

GROUP BY
    CARID,
    ACCIDENTZONEID,
    ERRORID,
    DAMAGESEVERITYID;

COMMIT;


/* =========================================================
   SECTION 8: VERSION-1 FACT TABLE VALIDATION
   ========================================================= */


/* Booking Fact Validation
   Expected:
   2853 aggregated rows
   10000 total bookings
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS FACT_ROWS,
    SUM(NUMBEROFBOOKINGS) AS TOTAL_BOOKINGS
FROM A2_BOOKINGFACT;


/* Maintenance Fact Validation
   Expected:
   60 aggregated rows
   1001 maintenance records
   302900 total maintenance cost
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS FACT_ROWS,
    SUM(NUMBEROFMAINTENANCERECORDS) AS TOTAL_MAINTENANCE_RECORDS,
    SUM(TOTALMAINTENANCECOST) AS TOTAL_MAINTENANCE_COST
FROM A2_MAINTENANCEFACT;


/* Accident Fact Validation
   Expected:
   552 aggregated fact rows
   1002 accident participations

   Note:
   1002 represents car-accident participations rather than
   unique accident IDs because some accidents involve more
   than one car.
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS FACT_ROWS,
    SUM(NUMBEROFACCIDENTS) AS TOTAL_ACCIDENT_COUNT
FROM A2_ACCIDENTFACT;


/* =========================================================
   SECTION 9: REQUIRED WAREHOUSE QUESTIONS
   ========================================================= */


/* ---------------------------------------------------------
   Question 1:
   How many booking records were made by passengers
   from the IT faculty in July using a bus?

   Expected result: 82
   --------------------------------------------------------- */

SELECT
    SUM(bf.NUMBEROFBOOKINGS) AS TOTAL_BOOKINGS

FROM A2_BOOKINGFACT bf

JOIN A2_TIMEDIM t
    ON bf.TIMEID = t.TIMEID

JOIN A2_FACULTYDIM f
    ON bf.FACULTYID = f.FACULTYID

JOIN A2_CARBODYTYPEDIM c
    ON bf.CARBODYTYPEID = c.CARBODYTYPEID

WHERE f.FACULTYNAME = 'Information Technology'
  AND t.MONTH = 7
  AND c.CARBODYTYPE = 'Bus';


/* ---------------------------------------------------------
   Question 2:
   How many booking records were made by each passenger
   age group?

   Expected:
   Young adults       = 4085
   Middle-aged adults = 5062
   Old-aged adults    = 853
   --------------------------------------------------------- */

SELECT
    ag.AGEGROUPDESCRIPTION,
    SUM(bf.NUMBEROFBOOKINGS) AS TOTAL_BOOKINGS

FROM A2_BOOKINGFACT bf

JOIN A2_AGEGROUPDIM ag
    ON bf.AGEGROUPID = ag.AGEGROUPID

GROUP BY
    ag.AGEGROUPID,
    ag.AGEGROUPDESCRIPTION

ORDER BY
    ag.AGEGROUPID;


/* ---------------------------------------------------------
   Question 3:
   How many maintenance records include at least one
   maintenance team from research centre CE04?

   Expected result: 627
   --------------------------------------------------------- */

SELECT
    SUM(mf.NUMBEROFMAINTENANCERECORDS)
        AS TOTAL_MAINTENANCE_RECORDS

FROM A2_MAINTENANCEFACT mf

WHERE mf.TEAMGROUPID IN (
    SELECT
        tcb.TEAMGROUPID
    FROM A2_TEAMCENTERBRIDGE tcb
    WHERE tcb.CENTERID = 'CE04'
);


/* ---------------------------------------------------------
   Question 4:
   What is the total maintenance cost of each maintenance
   type for a Mini Bus?

   Expected:
   System Upgrade                    = 7300
   Hardware Upgrade:Sensor           = 14400
   Hardware Upgrade:Lidar system     = 17700
   Battery replacement               = 18400
   Regular maintenance               = 31000
   --------------------------------------------------------- */

SELECT
    mt.MAINTENANCEDESCRIPTION,
    SUM(mf.TOTALMAINTENANCECOST)
        AS TOTAL_MAINTENANCE_COST

FROM A2_MAINTENANCEFACT mf

JOIN A2_MAINTTYPEDIM mt
    ON mf.MAINTENANCETYPEID = mt.MAINTENANCETYPEID

JOIN A2_CARBODYTYPEDIM cb
    ON mf.CARBODYTYPEID = cb.CARBODYTYPEID

WHERE cb.CARBODYTYPE = 'Mini Bus'

GROUP BY
    mt.MAINTENANCETYPEID,
    mt.MAINTENANCEDESCRIPTION

ORDER BY
    mt.MAINTENANCETYPEID;


/* ---------------------------------------------------------
   Question 5:
   How many accidents occurred in ZoneA for Car01?

   Expected result: 10
   --------------------------------------------------------- */

SELECT
    SUM(af.NUMBEROFACCIDENTS) AS TOTAL_ACCIDENTS

FROM A2_ACCIDENTFACT af

JOIN A2_CARDIM c
    ON af.CARID = c.CARID

JOIN A2_ACCIDENTZONEDIM az
    ON af.ACCIDENTZONEID = az.ACCIDENTZONEID

WHERE c.REGISTRATIONNO = 'Car01'
  AND az.ACCIDENTZONE = 'ZoneA';


/* ---------------------------------------------------------
   Question 6:
   What is the number of accidents for each error code
   at ZoneB for Car06?

   Expected:
   Error001 = 2
   Error003 = 3
   Error004 = 1
   Error005 = 1
   --------------------------------------------------------- */

SELECT
    e.ERRORCODE,
    SUM(af.NUMBEROFACCIDENTS) AS TOTAL_ACCIDENTS

FROM A2_ACCIDENTFACT af

JOIN A2_CARDIM c
    ON af.CARID = c.CARID

JOIN A2_ACCIDENTZONEDIM az
    ON af.ACCIDENTZONEID = az.ACCIDENTZONEID

JOIN A2_ERRORDIM e
    ON af.ERRORID = e.ERRORID

WHERE c.REGISTRATIONNO = 'Car06'
  AND az.ACCIDENTZONE = 'ZoneB'

GROUP BY
    e.ERRORID,
    e.ERRORCODE

ORDER BY
    e.ERRORCODE;


/* ---------------------------------------------------------
   Question 7:
   How many accidents with severe damage were inflicted
   on Car05?

   Expected result: 7
   --------------------------------------------------------- */

SELECT
    SUM(af.NUMBEROFACCIDENTS)
        AS TOTAL_SEVERE_ACCIDENTS

FROM A2_ACCIDENTFACT af

JOIN A2_CARDIM c
    ON af.CARID = c.CARID

JOIN A2_DAMAGESEVERITYDIM ds
    ON af.DAMAGESEVERITYID = ds.DAMAGESEVERITYID

WHERE c.REGISTRATIONNO = 'Car05'
  AND ds.DAMAGESEVERITY = 'Severe damage';


/* =========================================================
   SECTION 10: CROSS-CHECK AGAINST CLEANED OPERATIONAL DATA
   ========================================================= */


/* ---------------------------------------------------------
   Cross-check Question 1
   Expected result: 82
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS SOURCE_TOTAL_BOOKINGS

FROM A2_BOOKING_CLEAN b

JOIN A2_PASSENGER_CLEAN p
    ON b.PASSENGERID = p.PASSENGERID

JOIN MonCity.CAR c
    ON b.REGISTRATIONNO = c.REGISTRATIONNO

WHERE p.FACULTYID = 'FIT'
  AND EXTRACT(MONTH FROM b.BOOKINGDATE) = 7
  AND c.CARBODYTYPE = 'Bus';


/* ---------------------------------------------------------
   Cross-check Question 2
   Expected:
   Young adults       = 4085
   Middle-aged adults = 5062
   Old-aged adults    = 853
   --------------------------------------------------------- */

SELECT
    CASE
        WHEN p.PASSENGERAGE BETWEEN 18 AND 35
            THEN 'Young adults'
        WHEN p.PASSENGERAGE BETWEEN 36 AND 59
            THEN 'Middle-aged adults'
        WHEN p.PASSENGERAGE >= 60
            THEN 'Old-aged adults'
    END AS AGE_GROUP,

    COUNT(*) AS SOURCE_TOTAL_BOOKINGS

FROM A2_BOOKING_CLEAN b

JOIN A2_PASSENGER_CLEAN p
    ON b.PASSENGERID = p.PASSENGERID

GROUP BY
    CASE
        WHEN p.PASSENGERAGE BETWEEN 18 AND 35
            THEN 'Young adults'
        WHEN p.PASSENGERAGE BETWEEN 36 AND 59
            THEN 'Middle-aged adults'
        WHEN p.PASSENGERAGE >= 60
            THEN 'Old-aged adults'
    END

ORDER BY
    MIN(p.PASSENGERAGE);


/* ---------------------------------------------------------
   Cross-check Question 3
   Expected result: 627

   EXISTS ensures each maintenance record is counted once,
   even where a maintenance team belongs to multiple centres.
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS SOURCE_TOTAL_MAINTENANCE_RECORDS

FROM A2_MAINTENANCE_CLEAN m

WHERE EXISTS (
    SELECT 1
    FROM MonCity.BELONGTO b
    WHERE b.TEAMID = m.TEAMID
      AND b.CENTERID = 'CE04'
);


/* ---------------------------------------------------------
   Cross-check Question 4
   --------------------------------------------------------- */

SELECT
    mt.MAINTENANCEDESCRIPTION,
    SUM(m.MAINTENANCECOST)
        AS SOURCE_TOTAL_MAINTENANCE_COST

FROM A2_MAINTENANCE_CLEAN m

JOIN MonCity.CAR c
    ON m.REGISTRATIONNO = c.REGISTRATIONNO

JOIN MonCity.MAINTENANCETYPE mt
    ON m.MAINTENANCETYPE = mt.MAINTENANCETYPE

WHERE c.CARBODYTYPE = 'Mini Bus'

GROUP BY
    mt.MAINTENANCETYPE,
    mt.MAINTENANCEDESCRIPTION

ORDER BY
    mt.MAINTENANCETYPE;


/* ---------------------------------------------------------
   Cross-check Question 5
   Expected result: 10
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS SOURCE_TOTAL_ACCIDENTS

FROM MonCity.CARACCIDENT ca

JOIN A2_ACCIDENTINFO_CLEAN a
    ON ca.ACCIDENTID = a.ACCIDENTID

WHERE ca.REGISTRATIONNO = 'Car01'
  AND a.ACCIDENTZONE = 'ZoneA';


/* ---------------------------------------------------------
   Cross-check Question 6
   Expected:
   Error001 = 2
   Error003 = 3
   Error004 = 1
   Error005 = 1
   --------------------------------------------------------- */

SELECT
    a.ERRORCODE,
    COUNT(*) AS SOURCE_TOTAL_ACCIDENTS

FROM MonCity.CARACCIDENT ca

JOIN A2_ACCIDENTINFO_CLEAN a
    ON ca.ACCIDENTID = a.ACCIDENTID

WHERE ca.REGISTRATIONNO = 'Car06'
  AND a.ACCIDENTZONE = 'ZoneB'

GROUP BY
    a.ERRORCODE

ORDER BY
    a.ERRORCODE;


/* ---------------------------------------------------------
   Cross-check Question 7
   Expected result: 7
   --------------------------------------------------------- */

SELECT
    COUNT(*) AS SOURCE_TOTAL_SEVERE_ACCIDENTS

FROM MonCity.CARACCIDENT ca

JOIN A2_ACCIDENTINFO_CLEAN a
    ON ca.ACCIDENTID = a.ACCIDENTID

WHERE ca.REGISTRATIONNO = 'Car05'
  AND a.CAR_DAMAGE_SEVERITY = 'Severe damage';


/* =========================================================
   END OF VERSION-1 DATA WAREHOUSE IMPLEMENTATION
   ========================================================= */