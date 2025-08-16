--Trigger 1 CheckAppointmentTime
--Working hours
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime) VALUES (2501, '707247198', '353448537', '2025-01-15', '16:20:00');
--Working days
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime) VALUES (2502, '624814820', '918893540', '2025-01-18', '15:20:00');
--For overlap
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime) VALUES (2502, '624814820', '963781450', '2025-01-17', '09:50:00');

--Trigger 2 CancelingRule
UPDATE Appointment
SET Status = 'Cancelled'
WHERE AppointmentID = 28;

--Trigger 3 PreventMoreThanThreeAppointments
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime) VALUES (2503, '394806549', '723599997', '2025-03-18', '10:20:00');
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime) VALUES (2504, '394806549', '345586901', '2025-03-18', '10:40:00');
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime) VALUES (2505, '394806549', '872829098', '2025-03-18', '11:20:00');
INSERT INTO Appointment (AppointmentID, PatientID, DoctorID, AppointmentDate, AppointmentTime) VALUES (2506, '394806549', '168177143', '2025-03-18', '11:40:00');

--Trigger 4 PreventDoctorsAsPatients
INSERT INTO Patients (PatientID, Name, Surname, BirthDate, Gender, Occupation, PhoneNo) VALUES ('582811660', 'Shirley', 'Ramos', '1986-05-17', 'F', 'Doctor', '5009001517');