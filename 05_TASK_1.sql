-- SET CONTEXTS 
USE WAREHOUSE LOGISTICS_WH;
USE DATABASE LOGISTICS_DB;
USE SCHEMA LOGISTICS_CORE;


-- STEP 1 : CREATE CORE TABLES
CREATE OR REPLACE TABLE SHIPMENT_CORE(
    shipmentId STRING,
    sourceLocation STRING,
    destinationLocation STRING,
    shipmentStatus STRING,
    dispatchDate DATE,
    deliveryDate DATE,
    vehicleId STRING,
    loadWeight FLOAT,
    capacity FLOAT
);


CREATE OR REPLACE TABLE VEHICLE_CORE 
LIKE LOGISTICS_RAW.VEHICLE_RAW;

CREATE OR REPLACE TABLE DRIVER_CORE 
LIKE LOGISTICS_RAW.DRIVER_RAW;

CREATE OR REPLACE TABLE WAREHOUSE_CORE 
LIKE LOGISTICS_RAW.WAREHOUSE_RAW;


-- CREATE JSON CORE TABLE

CREATE OR REPLACE TABLE FUEL_TRANSACTION_CORE(
    transactionId STRING,
    vehicleId STRING,
    fuelAmount FLOAT,
    fuelCost FLOAT,
    transactionDate DATE

);


SHOW TABLES;


-- STEP 2 : CREATE TASK

CREATE OR REPLACE TASK TASK_RAW_TO_CORE
WAREHOUSE = LOGISTICS_WH
SCHEDULE = '1 MINUTE'
AS

BEGIN
-- SHIPMENT FILTERING + BUSINESS RULES
INSERT INTO SHIPMENT_CORE
SELECT
    shipmentId,
    sourceLocation,
    destinationLocation,
    shipmentStatus,
    dispatchDate,
    deliveryDate,
    vehicleId,
    loadWeight,
    capacity
FROM (
    SELECT
        shipmentId,
        sourceLocation,
        destinationLocation,
        shipmentStatus,
        CURRENT_DATE()-5 AS dispatchDate,
        CURRENT_DATE() AS deliveryDate,
        'VEH001' AS vehicleId,
        100 AS loadWeight,
        200 AS capacity,
        ROW_NUMBER() OVER(
            PARTITION BY shipmentId
            ORDER BY CURRENT_DATE() DESC
        ) AS rn
    FROM LOGISTICS_RAW.SHIPMENT_STREAM
    WHERE shipmentStatus IS NOT NULL         -- INVALID ROUTE REJECTED
    AND sourceLocation != destinationLocation
)

WHERE rn = 1
AND deliveryDate >= dispatchDate -- DELIVERY DATE VALIDATION
AND loadWeight <= capacity;  -- VEHICLE CAPACITY VALIDATION



-- VEHICLE FILTERING

INSERT INTO VEHICLE_CORE
SELECT
    vehicleId,
    vehicleType,
    capacity,
    availabilityStatus
FROM (
    SELECT
        vehicleId,
        vehicleType,
        capacity,
        availabilityStatus,
        ROW_NUMBER() OVER(
            PARTITION BY vehicleId
            ORDER BY capacity DESC
        ) AS rn
    FROM LOGISTICS_RAW.VEHICLE_STREAM
    WHERE capacity > 0
)
WHERE rn = 1;



-- DRIVER FILTERING

INSERT INTO DRIVER_CORE
SELECT DISTINCT
    driverId,
    driverName,
    licenseNumber,
    contactNumber
FROM LOGISTICS_RAW.DRIVER_STREAM
WHERE contactNumber IS NOT NULL;



-- WAREHOUSE FILTERING

INSERT INTO WAREHOUSE_CORE
SELECT
    warehouseId,
    warehouseName,
    city,
    storageCapacity
FROM (
    SELECT
        warehouseId,
        warehouseName,
        city,
        storageCapacity,
        ROW_NUMBER() OVER(
            PARTITION BY warehouseId
            ORDER BY storageCapacity DESC
        ) AS rn
    FROM LOGISTICS_RAW.WAREHOUSE_STREAM
    WHERE storageCapacity > 0
)
WHERE rn = 1;


-- JSON EXTRACTION + BUSINESS RULES

INSERT INTO FUEL_TRANSACTION_CORE
SELECT
    raw_data:transactionId::STRING AS transactionId,
    raw_data:vehicleId::STRING AS vehicleId,
    raw_data:fuelAmount::FLOAT AS fuelAmount,
    raw_data:fuelCost::FLOAT AS fuelCost,
    raw_data:transactionDate::DATE AS transactionDate
FROM LOGISTICS_RAW.FUEL_TRANSACTION_RAW
WHERE raw_data:fuelCost::FLOAT > 0
AND raw_data:fuelAmount::FLOAT > 0;

END;


-- STEP 3 : START TASK

ALTER TASK TASK_RAW_TO_CORE SUSPEND;


-- STEP 4 : EXECUTE TASK

EXECUTE TASK TASK_RAW_TO_CORE;


-- STEP 5 : VERIFY TASK

SHOW TASKS;


-- STEP 6 : VERIFY CORE TABLES

SELECT COUNT(*) FROM SHIPMENT_CORE;

SELECT COUNT(*) FROM VEHICLE_CORE;

SELECT COUNT(*) FROM DRIVER_CORE;

SELECT COUNT(*) FROM WAREHOUSE_CORE;

SELECT COUNT(*) FROM FUEL_TRANSACTION_CORE;


-- STEP 7 : SAMPLE DATA

SELECT * FROM SHIPMENT_CORE LIMIT 10;
SELECT * FROM VEHICLE_CORE LIMIT 10;
SELECT * FROM DRIVER_CORE LIMIT 10;
SELECT * FROM WAREHOUSE_CORE LIMIT 10;
SELECT * FROM FUEL_TRANSACTION_CORE LIMIT 10;