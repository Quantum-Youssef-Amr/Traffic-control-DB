DELETE TRAFFIC_CONTROL;

CREATE DATABASE TRAFFIC_CONTROL;

CREATE TABLE Trip(
    TripID INT PRIMARY KEY IDENTITY(1,1),
    UserPersonID INT,
    RequestID INT,
    DriverID INT,
    VehicleID INT,
    TripStatus VARCHAR(50) 
        CONSTRAINT CHK_Status CHECK (TripStatus IN ('InProgress', 'Complete'))
        DEFAULT 'InProgress',
    PickupTime TIME NOT NULL,
    DropOffTime TIME NOT NULL,
    CONSTRAINT CHK_TimeOrder CHECK (DropOffTime > PickupTime),
    PickupLocation VARCHAR(50) NOT NULL,
    DistanceInKM DECIMAL(8,2) NOT NULL,
    DurationMin DECIMAL(10,2) NOT NULL,
    BaseFee DECIMAL(10,2) NOT NULL,
    TotalFee DECIMAL(10,2) NOT NULL,
    CONSTRAINT CHK_PositiveFees CHECK (BaseFee >= 0 AND TotalFee >= BaseFee),
    CONSTRAINT CHK_PositiveDistance CHECK (DistanceInKM > 0),
    CONSTRAINT CHK_PositiveDuration CHECK (DurationMin > 0)
);

