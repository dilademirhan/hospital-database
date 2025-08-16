IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Department')
BEGIN
    CREATE TABLE Department (
        DepartmentID INT PRIMARY KEY,
        DepartmentName VARCHAR(30) NOT NULL,
        Location VARCHAR(30) NOT NULL,
        PhoneNo VARCHAR(15) NOT NULL
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Clinic')
BEGIN
    CREATE TABLE Clinic (
        ClinicID VARCHAR(15) PRIMARY KEY,
        ClinicName VARCHAR(30) NOT NULL,
        DepartmentID INT NOT NULL,
        FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID) ON DELETE CASCADE
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Doctors')
BEGIN
    CREATE TABLE Doctors (
        DoctorID CHAR(9) PRIMARY KEY,
        Name VARCHAR(30) NOT NULL,    
        Surname VARCHAR(30) NOT NULL, 
		Gender CHAR(1) CHECK (Gender IN ('F', 'M')) NOT NULL,
        ExperienceYears INT NOT NULL,
        Specialization VARCHAR(30) NOT NULL,
		ClinicID VARCHAR(15) NOT NULL,
        FOREIGN KEY (ClinicID) REFERENCES Clinic(ClinicID) ON DELETE CASCADE
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Patients')
BEGIN
    CREATE TABLE Patients (
		PatientID CHAR(9) PRIMARY KEY, 
        Name VARCHAR(30) NOT NULL,     
        Surname VARCHAR(30) NOT NULL, 
        BirthDate DATE NOT NULL CHECK (BirthDate <= DATEADD(YEAR, -18, CAST(GETDATE() AS DATE))),
        Gender CHAR(1) CHECK (Gender IN ('F', 'M')) NOT NULL,
		Occupation VARCHAR(30) NOT NULL,
        PhoneNo VARCHAR(15) NOT NULL
        
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Appointment')
BEGIN
    CREATE TABLE Appointment (
        AppointmentID INT PRIMARY KEY,
        PatientID CHAR(9) NOT NULL, 
        DoctorID CHAR(9) NOT NULL,   
        AppointmentDate DATE NOT NULL,
        AppointmentTime TIME(0) NOT NULL,
        Status VARCHAR(20) CHECK (Status IN ('Cancelled', 'Scheduled', 'Completed')) DEFAULT 'Scheduled',
        FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID) ON DELETE CASCADE, 
        FOREIGN KEY (PatientID) REFERENCES Patients(PatientID)  
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Diseases')
BEGIN
    CREATE TABLE Diseases (
        DiseaseID INT PRIMARY KEY,
        PatientID CHAR(9) NOT NULL,
        DoctorID CHAR(9), -- NULL deðer kabul edilebilir olmalý
        DiseaseName VARCHAR(30) NOT NULL,
        DiagnoseDate DATE NOT NULL CHECK (DiagnoseDate <= CAST(GETDATE() AS DATE)),
        FOREIGN KEY (PatientID) REFERENCES Patients(PatientID) ON DELETE CASCADE,
        FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID) ON DELETE SET NULL
    );
END;