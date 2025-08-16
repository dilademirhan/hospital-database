IF NOT EXISTS (SELECT * FROM sys.triggers WHERE name = 'CheckAppointmentOverlap')
BEGIN
    EXEC('
    CREATE TRIGGER CheckAppointmentOverlap
    ON Appointment
    AFTER INSERT
    AS
    BEGIN 
        IF EXISTS (
    SELECT 1
    FROM Appointment A, Inserted I
    WHERE 
        A.AppointmentDate = I.AppointmentDate
        AND A.AppointmentID <> I.AppointmentID
        AND (A.DoctorID = I.DoctorID OR A.PatientID = I.PatientID)
        AND ABS(DATEDIFF(MINUTE, A.AppointmentTime, I.AppointmentTime)) < 10
        )
        BEGIN
            RAISERROR (''The doctor or patient already has an appointment in 10 minutes. Please select a different time.'', 16, 1);
            ROLLBACK TRANSACTION;
        END

        -- Check working hours and weekdays
        IF EXISTS (
            SELECT 1
            FROM Inserted I
            WHERE CAST(I.AppointmentTime AS TIME) < ''09:00''
               OR CAST(I.AppointmentTime AS TIME) > ''16:00''
               OR DATEPART(WEEKDAY, I.AppointmentDate) IN (1, 7) -- Sunday (1) and Saturday (7)
        )
        BEGIN
            RAISERROR (''Appointments must be within working hours and on weekdays.'', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END;
    ')
END;

IF NOT EXISTS (SELECT * FROM sys.triggers WHERE name = 'CancelingRule')
BEGIN
    EXEC('
    CREATE TRIGGER CancelingRule
    ON Appointment
    AFTER UPDATE
    AS
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM Inserted I
            JOIN Deleted D ON I.AppointmentID = D.AppointmentID
            WHERE D.Status != ''Scheduled'' AND I.Status != D.Status
        )
        BEGIN
            RAISERROR (''Status updates are only allowed from Scheduled state.'', 16, 1);
            ROLLBACK TRANSACTION;
        END;
    END;
    ')
END;

IF NOT EXISTS (SELECT * FROM sys.triggers WHERE name = 'PreventMoreThanThreeAppointments')
BEGIN
    EXEC('
    CREATE TRIGGER PreventMoreThanThreeAppointments
    ON Appointment
    AFTER INSERT
    AS
    BEGIN
        -- Ayný gün bir hasta için toplam randevu sayýsýný kontrol et
        IF EXISTS (
            SELECT I.PatientID, I.AppointmentDate
            FROM Inserted I
            JOIN Appointment A
              ON I.PatientID = A.PatientID 
              AND I.AppointmentDate = A.AppointmentDate
            GROUP BY I.PatientID, I.AppointmentDate
            HAVING COUNT(*) > 3
        )
        BEGIN
            RAISERROR (''A patient can not make more than 3 appointments on the same day.'', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
    ');
END;

IF NOT EXISTS (SELECT * FROM sys.triggers WHERE name = 'PreventDoctorsAsPatients')
BEGIN
    EXEC('
    CREATE TRIGGER PreventDoctorsAsPatients
    ON Patients
    AFTER INSERT
    AS
    BEGIN
        -- Check if a doctor is being registered as a patient
        IF EXISTS (
            SELECT 1 
            FROM Inserted I
            JOIN Doctors D ON D.DoctorID = I.PatientID
        )
        BEGIN
            RAISERROR (''Doctors can not register as patients.'', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END;
    ')
END;