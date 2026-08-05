CREATE DATABASE ProductionMonitoring;
go
use ProductionMonitoring
go

CREATE TABLE Lines (
    LineID VARCHAR(10) PRIMARY KEY,
    LineName VARCHAR(100),
    Plant VARCHAR(100)
);

CREATE TABLE Products (
    ProductID VARCHAR(10) PRIMARY KEY,
    Name VARCHAR(100),
    Category VARCHAR(50),
    PlannedOutput INT,
    CostPerUnit DECIMAL(10,2)
);

CREATE TABLE Machines (
    MachineID VARCHAR(10) PRIMARY KEY,
    LineID VARCHAR(10) FOREIGN KEY REFERENCES Lines(LineID),
    Name VARCHAR(100),
    Status VARCHAR(50),
    DowntimeCause VARCHAR(100),
    RepairTime DECIMAL(5,2),
    UtilizationRate DECIMAL(5,2)
);

CREATE TABLE Shifts (
    ShiftID VARCHAR(10) PRIMARY KEY,
    LineID VARCHAR(10) FOREIGN KEY REFERENCES Lines(LineID),
    Date DATE,
    ShiftName VARCHAR(20),
    TotalLaborHours DECIMAL(5,2),
    IdleHours DECIMAL(5,2)
);

CREATE TABLE Resources (
    ResourceID VARCHAR(10) PRIMARY KEY,
    LineID VARCHAR(10) FOREIGN KEY REFERENCES Lines(LineID),
    Type VARCHAR(50),
    PlannedUsage DECIMAL(10,2),
    ActualUsage DECIMAL(10,2),
    Cost DECIMAL(10,2)
);

CREATE TABLE Production (
    ProductionID VARCHAR(10) PRIMARY KEY,
    LineID VARCHAR(10) FOREIGN KEY REFERENCES Lines(LineID),
    ProductID VARCHAR(10) FOREIGN KEY REFERENCES Products(ProductID),
    Date DATE,
    Shift VARCHAR(20),
    Output INT,
    DefectiveUnits INT,
    DowntimeHours DECIMAL(5,2)
);

BULK INSERT Lines
FROM 'C:\Data_analytics\ProductionMonitoringBI\02_Clean_Data\lines_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

select * from Lines

BULK INSERT Products
FROM 'C:\Data_analytics\ProductionMonitoringBI\02_Clean_Data\products_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Machines
FROM 'C:\Data_analytics\ProductionMonitoringBI\02_Clean_Data\machines_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Shifts
FROM 'C:\Data_analytics\ProductionMonitoringBI\02_Clean_Data\shifts_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Resources
FROM 'C:\Data_analytics\ProductionMonitoringBI\02_Clean_Data\resources_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Production
FROM 'C:\Data_analytics\ProductionMonitoringBI\02_Clean_Data\production_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

SELECT 'Lines' AS TableName, COUNT(*) AS Rawcount FROM Lines
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Machines', COUNT(*) FROM Machines
UNION ALL
SELECT 'Shifts', COUNT(*) FROM Shifts
UNION ALL
SELECT 'Resources', COUNT(*) FROM Resources
UNION ALL
SELECT 'Production', COUNT(*) FROM Production;


-- Any Production rows pointing to a LineID or ProductID that doesn't exist?
SELECT DISTINCT p.LineID
FROM Production p
LEFT JOIN Lines l ON p.LineID = l.LineID
WHERE l.LineID IS NULL;

-- Checking the remaining duplicates in Production
SELECT LineID, ProductID, Date, Shift, COUNT(*) AS Occurrences
FROM Production
GROUP BY LineID, ProductID, Date, Shift
HAVING COUNT(*) > 1;

-- Out-of-range / impossible values
SELECT * FROM Production WHERE Output < 0 OR DefectiveUnits < 0 OR DefectiveUnits > Output;

