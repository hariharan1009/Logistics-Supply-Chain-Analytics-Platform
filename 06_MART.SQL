-- USE CONTEXT
USE WAREHOUSE LOGISTICS_WH;
USE DATABASE LOGISTICS_DB;
USE SCHEMA LOGISTICS_MART;


-- STEP 1 : CREATE DIMENSION TABLES

CREATE OR REPLACE DYNAMIC TABLE DIM_VEHICLE
TARGET_LAG = '1 minute'
WAREHOUSE = LOGISTICS_WH
AS

SELECT

    vehicleId,
    vehicleType,
    capacity,
    availabilityStatus

FROM LOGISTICS_CORE.VEHICLE_CORE;



CREATE OR REPLACE DYNAMIC TABLE DIM_DRIVER
TARGET_LAG = '1 minute'
WAREHOUSE = LOGISTICS_WH
AS

SELECT

    driverId,
    driverName,
    licenseNumber,
    contactNumber

FROM LOGISTICS_CORE.DRIVER_CORE;



CREATE OR REPLACE DYNAMIC TABLE DIM_WAREHOUSE
TARGET_LAG = '1 minute'
WAREHOUSE = LOGISTICS_WH
AS

SELECT

    warehouseId,
    warehouseName,
    city,
    storageCapacity

FROM LOGISTICS_CORE.WAREHOUSE_CORE;



CREATE OR REPLACE DYNAMIC TABLE DIM_DATE
TARGET_LAG = '1 minute'
WAREHOUSE = LOGISTICS_WH
AS

SELECT DISTINCT

    dispatchDate,
    deliveryDate

FROM LOGISTICS_CORE.SHIPMENT_CORE;



-- STEP 2 : CREATE FACT TABLE

CREATE OR REPLACE DYNAMIC TABLE FACT_SHIPMENT
TARGET_LAG = '1 minute'
WAREHOUSE = LOGISTICS_WH
AS

SELECT

    shipmentId,
    sourceLocation,
    destinationLocation,
    shipmentStatus,
    dispatchDate,
    deliveryDate,
    vehicleId,
    loadWeight,
    capacity,

    CASE

        WHEN shipmentStatus = 'Delayed'
        THEN 'ALERT'

        ELSE 'NORMAL'

    END AS delayedShipmentAlert,


    CASE

        WHEN shipmentStatus = 'Delivered'
        THEN 'READ_ONLY'

        ELSE 'EDITABLE'

    END AS deliveryEditStatus

FROM LOGISTICS_CORE.SHIPMENT_CORE;



CREATE OR REPLACE DYNAMIC TABLE FACT_FUEL_TRANSACTION
TARGET_LAG = '1 minute'
WAREHOUSE = LOGISTICS_WH
AS

SELECT

    transactionId,
    vehicleId,
    fuelAmount,
    fuelCost,
    transactionDate,

    CASE

        WHEN fuelCost > 0
        THEN 'VALID'

        ELSE 'INVALID'

    END AS fuelValidationStatus

FROM LOGISTICS_CORE.FUEL_TRANSACTION_CORE;



SHOW DYNAMIC TABLES;



-- STEP 3 : CREATE STAR SCHEMA VIEW

CREATE OR REPLACE VIEW LOGISTICS_STAR_SCHEMA_VIEW AS

SELECT

    f.shipmentId,
    f.sourceLocation,
    f.destinationLocation,
    f.shipmentStatus,
    f.delayedShipmentAlert,
    f.deliveryEditStatus,

    v.vehicleType,
    v.capacity,

    w.warehouseName,
    w.city,

    d.dispatchDate,
    d.deliveryDate

FROM FACT_SHIPMENT f

LEFT JOIN DIM_VEHICLE v
ON f.vehicleId = v.vehicleId

LEFT JOIN DIM_WAREHOUSE w
ON w.warehouseId = f.shipmentId

LEFT JOIN DIM_DATE d
ON f.dispatchDate = d.dispatchDate;



-- STEP 4 : CREATE MATERIALIZED VIEW

CREATE OR REPLACE MATERIALIZED VIEW FUEL_COST_ANALYSIS_MV AS

SELECT

    vehicleId,

    COUNT(transactionId) AS totalTransactions,

    SUM(fuelAmount) AS totalFuelAmount,

    SUM(fuelCost) AS totalFuelCost,

    AVG(fuelCost) AS averageFuelCost

FROM LOGISTICS_CORE.FUEL_TRANSACTION_CORE

GROUP BY vehicleId;



-- STEP 5 : CREATE AGGREGATE VIEW

CREATE OR REPLACE VIEW WAREHOUSE_UTILIZATION_VIEW AS

SELECT

    city,

    COUNT(warehouseId) AS totalWarehouses,

    SUM(storageCapacity) AS totalStorageCapacity,

    AVG(storageCapacity) AS averageStorageCapacity

FROM DIM_WAREHOUSE

GROUP BY city;



-- STEP 6 : CREATE SEMI-STRUCTURED VIEW

CREATE OR REPLACE VIEW FUEL_JSON_VIEW AS

SELECT

    transactionId,
    vehicleId,
    fuelAmount,
    fuelCost,
    transactionDate

FROM LOGISTICS_CORE.FUEL_TRANSACTION_CORE;



-- STEP 7 : CREATE ALERT VIEW

CREATE OR REPLACE VIEW DELAYED_SHIPMENT_ALERT_VIEW AS

SELECT

    shipmentId,
    shipmentStatus,
    delayedShipmentAlert

FROM FACT_SHIPMENT

WHERE delayedShipmentAlert = 'ALERT';



-- STEP 8 : VERIFY OBJECTS

SHOW DYNAMIC TABLES;

SHOW VIEWS;

SHOW MATERIALIZED VIEWS;



-- STEP 9 : VERIFY DATA

SELECT * FROM FACT_SHIPMENT LIMIT 10;

SELECT * FROM FACT_FUEL_TRANSACTION LIMIT 10;

SELECT * FROM DIM_VEHICLE LIMIT 10;

SELECT * FROM DIM_DRIVER LIMIT 10;

SELECT * FROM DIM_WAREHOUSE LIMIT 10;

SELECT * FROM DIM_DATE LIMIT 10;


SELECT * FROM LOGISTICS_STAR_SCHEMA_VIEW LIMIT 10;

SELECT * FROM FUEL_COST_ANALYSIS_MV LIMIT 10;

SELECT * FROM WAREHOUSE_UTILIZATION_VIEW LIMIT 10;

SELECT * FROM FUEL_JSON_VIEW LIMIT 10;

SELECT * FROM DELAYED_SHIPMENT_ALERT_VIEW LIMIT 10;