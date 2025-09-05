
CREATE TABLE Patients (
    PatientID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Gender ENUM('Female', 'Male', 'Others') NOT NULL,
    DOB DATE,
    ContactInfo VARCHAR(255)
);

INSERT INTO Patients (Name, DOB, Gender, ContactInfo) VALUES
('Ravi Kumar', '1988-03-25', 'Male', '9876543210'),
('Ananya Sharma', '1995-12-14', 'Female', '9123456789'),
('Karan Mehta', '1972-07-02', 'Male', '9988776655'),
('Priya Nair', '1983-09-19', 'Female', '9765432101'),
('Aditya Verma', '2001-05-08', 'Others', '9090909090');

SELECT * FROM Patients;


CREATE TABLE Doctors (
    DoctorID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(120) NOT NULL,
    Specialty VARCHAR(120) NOT NULL,
    AvailableSlots INT DEFAULT 0
);

INSERT INTO Doctors (Name, Specialty, AvailableSlots) VALUES
('Dr. Neha Gupta', 'Neurology', 4),
('Dr. Arjun Rao', 'Pediatrics', 6),
('Dr. Sneha Iyer', 'Oncology', 3),
('Dr. Manish Kapoor', 'General Medicine', 5);

SELECT * FROM Doctors;


CREATE TABLE Appointments (
    AppointmentID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    AppointmentDate DATETIME NOT NULL,
    Status ENUM('Scheduled', 'Completed', 'Cancelled', 'No Show') DEFAULT 'Scheduled',
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID)
);


INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status) VALUES
(1, 1, '2025-09-20 10:30:00', 'Scheduled'),
(2, 2, '2025-09-21 15:00:00', 'Completed'),
(3, 3, '2025-09-22 09:15:00', 'Cancelled'),
(4, 4, '2025-09-23 11:45:00', 'Scheduled');

SELECT * FROM Appointments;



CREATE TABLE TreatmentTypes (
    TreatmentTypeID INT AUTO_INCREMENT PRIMARY KEY,
    TreatmentName VARCHAR(120) NOT NULL,
    Cost DECIMAL(10,2) DEFAULT 0.00
);

INSERT INTO TreatmentTypes (TreatmentName, Cost) VALUES
('Ultrasound', 300.00),
('CT Scan', 1200.00),
('ECG', 150.00),
('Physiotherapy', 200.00),
('Vaccination', 80.00);

SELECT * FROM TreatmentTypes;


CREATE TABLE Treatments (
    TreatmentID INT AUTO_INCREMENT PRIMARY KEY,
    AppointmentID INT NOT NULL,
    TreatmentTypeID INT NOT NULL,
    Notes TEXT,
    FOREIGN KEY (AppointmentID) REFERENCES Appointments(AppointmentID),
    FOREIGN KEY (TreatmentTypeID) REFERENCES TreatmentTypes(TreatmentTypeID)
);

INSERT INTO Treatments (AppointmentID, TreatmentTypeID, Notes) VALUES
(1, 3, 'Routine ECG due to chest discomfort'),
(1, 5, 'Flu vaccination provided'),
(2, 2, 'CT Scan ordered for headache investigation');

SELECT * FROM Treatments;



CREATE TABLE Billing (
    BillID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT NOT NULL,
    TotalAmount DECIMAL(10,2) DEFAULT 0.00,
    PaymentStatus ENUM('Paid', 'Pending', 'Partial') DEFAULT 'Pending',
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID)
);

INSERT INTO Billing (PatientID, TotalAmount, PaymentStatus) VALUES
(1, 430.00, 'Pending'),
(2, 1200.00, 'Paid'),
(3, 200.00, 'Partial');

SELECT * FROM Billing;




DELIMITER $$


CREATE PROCEDURE BookAppointment (
    IN p_PatientID INT,
    IN p_DoctorID INT,
    IN p_AppointmentDate DATETIME
)
BEGIN
    DECLARE availableSlots INT;

    SELECT AvailableSlots INTO availableSlots
    FROM Doctors
    WHERE DoctorID = p_DoctorID;

    IF availableSlots > 0 THEN
        INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status)
        VALUES (p_PatientID, p_DoctorID, p_AppointmentDate, 'Scheduled');

        UPDATE Doctors
        SET AvailableSlots = AvailableSlots - 1
        WHERE DoctorID = p_DoctorID;

        SELECT '✅ Appointment successfully booked!' AS Result;
    ELSE
        SELECT '❌ No available slots for this doctor.' AS Result;
    END IF;
END $$

DELIMITER ;

CALL BookAppointment(1, 2, '2025-09-13');
SELECT * FROM Appointments;


DELIMITER $$


CREATE PROCEDURE GenerateBill (IN p_PatientID INT)
BEGIN
    DECLARE totalCost DECIMAL(10,2);

    SELECT SUM(tt.Cost) INTO totalCost
    FROM Treatments t
    JOIN Appointments a ON t.AppointmentID = a.AppointmentID
    JOIN TreatmentTypes tt ON t.TreatmentTypeID = tt.TreatmentTypeID
    WHERE a.PatientID = p_PatientID;

    IF totalCost IS NULL THEN
        SET totalCost = 0.00;
    END IF;

    INSERT INTO Billing (PatientID, TotalAmount, PaymentStatus)
    VALUES (p_PatientID, totalCost, 'Pending');

    SELECT CONCAT('Bill Created. Total Due: $', totalCost) AS Info;
END $$

DELIMITER ;

CALL GenerateBill(1);


DELIMITER $$


CREATE TRIGGER trg_DecrementAvailableSlots
AFTER INSERT ON Appointments
FOR EACH ROW
BEGIN
    UPDATE Doctors
    SET AvailableSlots = AvailableSlots - 1
    WHERE DoctorID = NEW.DoctorID;
END $$

DELIMITER ;

INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, Status)
VALUES (1, 1, '2025-09-18 11:00:00', 'Scheduled');

SELECT * FROM Doctors;


DELIMITER $$


CREATE TRIGGER trg_UpdateBillingAfterTreatment
AFTER INSERT ON Treatments
FOR EACH ROW
BEGIN
    DECLARE totalCost DECIMAL(10,2);
    DECLARE patientId INT;

    SELECT PatientID INTO patientId
    FROM Appointments
    WHERE AppointmentID = NEW.AppointmentID;

    SELECT SUM(tt.Cost) INTO totalCost
    FROM Treatments t
    JOIN Appointments a ON t.AppointmentID = a.AppointmentID
    JOIN TreatmentTypes tt ON t.TreatmentTypeID = tt.TreatmentTypeID
    WHERE a.PatientID = patientId;

    UPDATE Billing
    SET TotalAmount = totalCost
    WHERE PatientID = patientId;
END $$

DELIMITER ;

INSERT INTO Treatments (AppointmentID, TreatmentTypeID, Notes) VALUES
(1, 1, 'Follow-up x-ray for monitoring');

SELECT * FROM Billing;

-- Example Queries



SELECT 
    a.AppointmentID,
    p.Name AS PatientName,
    d.Name AS DoctorName,
    d.Specialty,
    a.AppointmentDate,
    a.Status
FROM Appointments a
JOIN Patients p ON a.PatientID = p.PatientID
JOIN Doctors d ON a.DoctorID = d.DoctorID;

SELECT 
    p.PatientID,
    p.Name AS PatientName,
    b.TotalAmount,
    b.PaymentStatus
FROM Billing b
JOIN Patients p ON b.PatientID = p.PatientID;


-- Show treatments done by a specific doctor
SELECT 
    d.Name AS DoctorName,
    p.Name AS PatientName,
    tt.TreatmentName,
    tt.Cost,
    t.Notes,
    a.AppointmentDate
FROM Treatments t
JOIN TreatmentTypes tt ON t.TreatmentTypeID = tt.TreatmentTypeID
JOIN Appointments a ON t.AppointmentID = a.AppointmentID
JOIN Patients p ON a.PatientID = p.PatientID
JOIN Doctors d ON a.DoctorID = d.DoctorID
WHERE d.DoctorID = 2;
