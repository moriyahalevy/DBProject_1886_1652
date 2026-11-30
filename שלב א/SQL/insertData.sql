USE hospitalhrdb;
INSERT INTO DEPARTMENT (DepartmentID, DepartmentName, Building, Phone) VALUES
(1, 'Emergency Medicine', 'Building A', '03-5550101'),
(2, 'Pediatrics', 'Building B', '03-5550102'),
(3, 'Cardiology', 'Building C', '03-5550103'),
(4, 'Human Resources', 'Building D', '03-5550104');

INSERT INTO ROLE (RoleID, RoleName, BaseSalary, Description) VALUES
(1, 'Registered Nurse', 14500.00, 'Provides clinical nursing care in hospital units'),
(2, 'Attending Physician', 28000.00, 'Senior specialist doctor leading medical care'),
(3, 'HR Coordinator', 12000.00, 'Manages recruitment, onboarding, and staff records'),
(4, 'Shift Supervisor', 17500.00, 'Coordinates shift schedules and floor operations');

INSERT INTO TRAININGCOURSE (CourseID, CourseName, Provider, DurationHours) VALUES
(101, 'Advanced Cardiac Life Support (ACLS)', 'National Medical Center', 16),
(102, 'Pediatric Emergency Care', 'Children Health Institute', 20),
(103, 'Hospital Safety & Infection Control', 'Ministry of Health', 8),
(104, 'Healthcare HR & Labor Compliance', 'Health Leadership Academy', 12);

INSERT INTO EMPLOYEE (EmployeeID, FirstName, LastName, BirthDate, HireDate, Status, DepartmentID, RoleID) VALUES
(1001, 'Noa', 'Cohen', '1992-04-15', '2020-02-01', 'Active', 1, 1),
(1002, 'Daniel', 'Levi', '1985-09-23', '2017-06-15', 'Active', 3, 2),
(1003, 'Maya', 'Mizrahi', '1995-12-03', '2022-01-10', 'Active', 4, 3),
(1004, 'Omer', 'Biton', '1989-07-19', '2019-11-01', 'Active', 2, 4),
(1005, 'Tamar', 'Avraham', '1993-02-28', '2021-08-20', 'Active', 1, 1);

INSERT INTO SHIFT (ShiftID, ShiftDate, ShiftType, DepartmentID) VALUES
(201, '2026-12-01', 'Morning', 1),
(202, '2026-12-01', 'Night', 1),
(203, '2026-12-02', 'Morning', 2),
(204, '2026-12-02', 'Evening', 3);

INSERT INTO PAYROLL (PayrollID, EmployeeID, PayPeriodStart, PayPeriodEnd, GrossSalary, NetSalary, Bonus) VALUES
(301, 1001, '2026-11-01', '2026-11-30', 16000.00, 12400.00, 1500.00),
(302, 1002, '2026-11-01', '2026-11-30', 30500.00, 21200.00, 2500.00),
(303, 1003, '2026-11-01', '2026-11-30', 12000.00, 9800.00, 0.00),
(304, 1004, '2026-11-01', '2026-11-30', 18500.00, 14100.00, 1000.00),
(305, 1005, '2026-11-01', '2026-11-30', 14500.00, 11300.00, 0.00);

INSERT INTO EMPLOYEESHIFT (ShiftID, EmployeeID, AttendanceStatus) VALUES
(201, 1001, 'Present'),
(202, 1005, 'Present'),
(203, 1004, 'Present'),
(204, 1002, 'Present');

INSERT INTO EMPLOYEETRAINING (CourseID, EmployeeID, CompletionDate, Grade) VALUES
(101, 1001, '2024-05-12', 94.50),
(101, 1002, '2023-10-04', 98.00),
(102, 1004, '2025-01-22', 91.00),
(103, 1005, '2024-11-18', 89.50),
(104, 1003, '2025-03-09', 96.00);