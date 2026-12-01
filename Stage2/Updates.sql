USE HospitalHRDB;

-- 1. מסך ניהול עובדים - עדכון סטטוס עובד ל-"On Leave" עבור עובדים מחלקה מסוימת
-- * **Update Query 1 (מסך ניהול עובדים):** מעדכן את הסטטוס של כל העובדים במחלקת חדר המיון (Emergency - DepartmentID = 2) ל-"On Leave" בעקבות שינוי ארגוני.
UPDATE EMPLOYEE 
SET Status = 'On Leave' 
WHERE DepartmentID = 1 
  AND Status = 'Active';


-- 2. מסך שכר ותגמולים - עדכון שכר ברוטו (העלאת שכר גלובלית) לתפקיד רופא
-- * **Update Query 2 (מסך שכר ותגמולים):** מעדכן את שכר הבסיס בטבלת התפקידים (ROLE) עבור רופאים (RoleID = 2) בתוספת של 10%, ומעדכן בהתאמה את נתוני השכר הפעילים בטבלת השכר (PAYROLL).
UPDATE PAYROLL p
JOIN EMPLOYEE e ON p.EmployeeID = e.EmployeeID
SET p.GrossSalary = p.GrossSalary + 1000,
    p.NetSalary = p.NetSalary + 800
WHERE e.RoleID = 2
  AND p.PayPeriodEnd >= '2025-11-01';


-- 3. מסך שיבוץ ולוח זמנים - דחיית/עדכון סוג משמרת למשמרות חירום בתאריך מסוים
-- * **Update Query 3 (מסך שיבוץ משמרות):** מעדכן את סוג המשמרת ל-"Night" עבור כל המשמרות המתוכננות במחלקת הילדים 
UPDATE SHIFT 
SET ShiftType = 'Night' 
WHERE DepartmentID = 1 
  AND ShiftDate = (SELECT min_date FROM (SELECT MIN(ShiftDate) AS min_date FROM SHIFT WHERE DepartmentID = 1) AS tmp);
