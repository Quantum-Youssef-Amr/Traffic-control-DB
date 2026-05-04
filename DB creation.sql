DROP DATABASE TRAFFIC_CONTROL;

CREATE DATABASE TRAFFIC_CONTROL;

CREATE TABLE
    Person (
        PersonID INT PRIMARY KEY IDENTITY (1, 1),
        FirstName VARCHAR(50) NOT NULL,
        LastName VARCHAR(50) NOT NULL,
        Email VARCHAR(50) Not NULL,
        EmailPassword VARBINARY(256) NOT NULL
    );

CREATE TABLE
    Users (
        PersonID INT PRIMARY KEY FOREIGN KEY REFERENCES Person (PersonID),
        UserType VARCHAR(50) NOT NULL CONSTRAINT CHK_UserType CHECK (UserType IN ('Regular', 'Premium', 'Admin')) DEFAULT 'Regular',
        UserStatus VARCHAR(50) NOT NULL CONSTRAINT CHK_UserStatus CHECK (UserStatus IN ('Active', 'Suspended', 'Banned')) DEFAULT 'Active'
    );

CREATE TABLE
    Drivers (
        PersonID INT PRIMARY KEY FOREIGN KEY REFERENCES Person (PersonID),
        NationalID VARCHAR(16) NOT NULL,
        DriverStatus VARCHAR(50) NOT NULL CONSTRAINT CHK_Status CHECK (DriverStatus IN ('Offline', 'Online')) DEFAULT 'Offline'
    );

CREATE TABLE
    DriverLocation (
        DriverPersonID INT PRIMARY KEY FOREIGN KEY REFERENCES Driver (PersonID),
        DriverLocation GEOGRAPHY NOT NULL
    );

CREATE TABLE
    Vehicles (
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
    RideRequests (
        RequestID INT PRIMARY KEY IDENTITY (1, 1),
        UserPersonID INT NOT NULL FOREIGN KEY REFERENCES Users (PersonID),
        RequestTime DATETIME NOT NULL DEFAULT GETDATE (),
        PickUpLocation GEOGRAPHY NOT NULL,
        DropOffLocation GEOGRAPHY NOT NULL,
        EstimatedFare DECIMAL(10, 2) NOT NULL DEFAULT 0.0,
        CONSTRAINT CHK_PositiveFare CHECK (EstimatedFare >= 0),
        CONSTRAINT CHK_Status CHECK (
            RequestStatus IN (
                'Pending',
                'Matched',
                'InProgress',
                'Complete',
                'Cancelled'
            )
        )
    );

CREATE TABLE
    Trips (
        TripID INT PRIMARY KEY IDENTITY (1, 1),
        UserPersonID INT FOREIGN KEY REFERENCES Users (PersonID),
        RequestID INT FOREIGN KEY REFERENCES RideRequests (RequestID),
        DriverID INT FOREIGN KEY REFERENCES Drivers (PersonID),
        VehicleID INT FOREIGN KEY REFERENCES Vehicles (VehicleID),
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

CREATE TABLE
    Payments (
        PaymentID INT PRIMARY KEY IDENTITY (1, 1),
        TripID INT FOREIGN KEY REFERENCES Trips (TripID),
        PaidAt DATETIME NOT NULL DEFAULT GETDATE (),
        PaymentMethod VARCHAR(50) NOT NULL CONSTRAINT CHK_Method CHECK (PaymentMethod In ('Cash', 'Credit')) DEFAULT 'Cash',
        Amount DECIMAL(10, 2) NOT NULL CONSTRAINT CHK_Amount CHECK (Amount > 0)
    );

CREATE TABLE
    Ratings (
        RatingID INT PRIMARY KEY IDENTITY (1, 1),
        UserID INT FOREIGN KEY REFERENCES Users (PersonID),
        DriverID INT FOREIGN KEY REFERENCES Drivers (PersonID),
        CreatedAt DATETIME NOT NULL DEFAULT GETDATE (),
        Score INT NOT NULL CONSTRAINT CHK_Score CHECK (
            Score > 0
            AND Score < 6
        ) DEFAULT 1,
        CONSTRAINT CHK_NoSelfRating CHECK (UserID <> DriverID)
    );