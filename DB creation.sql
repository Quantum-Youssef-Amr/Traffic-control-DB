DELETE TRAFFIC_CONTROL;

CREATE DATABASE TRAFFIC_CONTROL;

CREATE TABLE
    Users (
        PersonID INT PRIMARY KEY IDENTITY (1, 1),
        UserType VARCHAR(50),
        UserStatus VARCHAR(50)
    );

CREATE TABLE
    Driver (
        PersonID INT PRIMARY KEY IDENTITY (1, 1),
        NationalID VARCHAR(16) NOT NULL,
        DriverStatus VARCHAR(50) NOT NULL CONSTRAINT CHK_Status CHECK (DriverStatus IN ('Offline', 'Online')) DEFAULT 'Offline'
    );

CREATE TABLE
    DriverLocation (
        DriverPersonID INT FOREIGN KEY REFERENCES Driver (PersonID),
        DriverLocation GEOGRAPHY NOT NULL
    );

CREATE TABLE
    Vehicle (
        VehicleID INT PRIMARY KEY IDENTITY (1, 1),
        DriverPersonID INT NOT NULL FOREIGN KEY REFERENCES Driver (PersonID),
        VehicleType VARCHAR(50) NOT NULL,
        Brand VARCHAR(50) NOT NULL,
        Model VARCHAR(50) NOT NULL,
        Color VARCHAR(50) NOT NULL DEFAULT 'Black',
        PlateNumber VARCHAR(7) NOT NULL,
        Capacity Int NOT NULL CONSTRAINT CHK_Cap CHECK (Capacity > 0)
    );

CREATE TABLE
    RideRequest (
        RequestID INT PRIMARY KEY IDENTITY (1, 1),
        UserPersonID INT NOT NULL FOREIGN KEY REFERENCES Users (PersonID),
        RequestTime TIME NOT NULL,
        PickUpLocation GEOGRAPHY NOT NULL,
        DropOffLocation GEOGRAPHY NOT NULL,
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
        PickupLocation GEOGRAPHY NOT NULL,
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