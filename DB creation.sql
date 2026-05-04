DELETE TRAFFIC_CONTROL;

CREATE DATABASE TRAFFIC_CONTROL;

CREATE TABLE
    Users (
        PersonID INT PRIMARY KEY IDENTITY(1,1),
        UserType VARCHAR(50),
        UserStatus VARCHAR(50)
    );

CREATE TABLE
    RideRequest (
        RequestID INT PRIMARY KEY IDENTITY (1, 1),
        UserPersonID INT NOT NULL FOREIGN KEY REFERENCES Users (PersonID),
        RequestTime TIME NOT NULL,
        PickUpLocation VARCHAR(50) NOT NULL,
        DropOffLocation VARCHAR(50) NOT NULL,
        EstimatedFare DECIMAL(10, 2) NOT NULL DEFAULT 0.0,
        CONSTRAINT CHK_PositiveFare CHECK (EstimatedFare >= 0),
        RequestStatus VARCHAR(50) CONSTRAINT CHK_Status CHECK (RequestStatus IN ('InProgress', 'Complete')) DEFAULT 'InProgress'
    );

CREATE TABLE
    Trip (
        TripID INT PRIMARY KEY IDENTITY (1, 1),
        UserPersonID INT FOREIGN KEY REFERENCES Users (PersonID),
        RequestID INT FOREIGN KEY REFERENCES RideRequest (RequestID),
        DriverID INT FOREIGN KEY REFERENCES Driver (PersonID),
        VehicleID INT FOREIGN KEY REFERENCES Vehicle (VehicleID),
        TripStatus VARCHAR(50) CONSTRAINT CHK_Status CHECK (
            TripStatus IN (
                'InProgress',
                'Complete',
                'Cancelled',
                'Pending',
                'NoShow'
            )
        ) DEFAULT 'InProgress',
        PickupTime TIME NOT NULL,
        DropOffTime TIME NOT NULL,
        CONSTRAINT CHK_TimeOrder CHECK (DropOffTime > PickupTime),
        PickupLocation VARCHAR(50) NOT NULL,
        DistanceInKM DECIMAL(8, 2) NOT NULL,
        CONSTRAINT CHK_PositiveDistance CHECK (DistanceInKM > 0),
        DurationMin DECIMAL(10, 2) NOT NULL,
        CONSTRAINT CHK_PositiveDuration CHECK (DurationMin > 0),
        BaseFee DECIMAL(10, 2) NOT NULL,
        TotalFee DECIMAL(10, 2) NOT NULL,
        CONSTRAINT CHK_PositiveFees CHECK (
            BaseFee >= 0
            AND TotalFee >= BaseFee
        )
    );