USE HospitalHRDB;

-- ==========================================
-- 8 SELECT QUERIES (Non-trivial, Multi-table)
-- ==========================================

-- 1. מסך ניהול עובדים ופרטים אישיים (מציג שם מלא, מחלקה, תפקיד וסטטוס)
SELECT 
    e.FirstName, 
    e.LastName, 
    d.DepartmentName, 
    r.RoleName, 
    e.Status
FROM EMPLOYEE e
JOIN DEPARTMENT d ON e.DepartmentID = d.DepartmentID
JOIN ROLE r ON e.RoleID = r.RoleID;

-- 2. מסך שיבוץ ולוח זמנים מחלקתי (כולל פירוק תאריך לשנה, חודש ויום)
SELECT 
    d.DepartmentName, 
    d.Building, 
    s.ShiftDate,
    YEAR(s.ShiftDate) AS ShiftYear,
    MONTH(s.ShiftDate) AS ShiftMonth,
    DAY(s.ShiftDate) AS ShiftDay,
    s.ShiftType
FROM SHIFT s
JOIN DEPARTMENT d ON s.DepartmentID = d.DepartmentID
ORDER BY s.ShiftDate DESC;

-- 3. מסך מעקב הכשרות וקורסים לעובד (עם ציון וספק הקורס)
SELECT 
    e.FirstName, 
    e.LastName, 
    tc.CourseName, 
    tc.Provider, 
    et.Grade, 
    et.CompletionDate
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
JOIN TRAININGCOURSE tc ON et.CourseID = tc.CourseID;

-- 4. מסך שכר ותגמולים היסטורי (שכר ברוטו ונטו לתקופה)
SELECT 
    e.FirstName, 
    e.LastName, 
    p.PayPeriodStart, 
    p.PayPeriodEnd, 
    p.GrossSalary, 
    p.NetSalary
FROM EMPLOYEE e
JOIN PAYROLL p ON e.EmployeeID = p.EmployeeID;

-- ==========================================
-- 4 השאילתות הכפולות (נכתבות בשתי צורות: JOIN מול Subquery/EXISTS)
-- ==========================================

-- 5א. שאילתות כפולות - צורה א' (בעזרת JOIN): איתור עובדים שביצעו לפחות משמרת אחת
SELECT DISTINCT 
    e.EmployeeID, 
    e.FirstName, 
    e.LastName
FROM EMPLOYEE e
JOIN EMPLOYEESHIFT es ON e.EmployeeID = es.EmployeeID;

-- 5ב. שאילתות כפולות - צורה ב' (בעזרת IN / Subquery): אותה תוצאה בדיוק, נבחן איזו מהן יעילה יותר
SELECT 
    e.EmployeeID, 
    e.FirstName, 
    e.LastName
FROM EMPLOYEE e
WHERE e.EmployeeID IN (
    SELECT es.EmployeeID 
    FROM EMPLOYEESHIFT es
);

-- 6א. שאילתות כפולות - צורה א' (בעזרת JOIN): הצגת מחלקות שיש להן משמרות פעילות
SELECT DISTINCT 
    d.DepartmentID, 
    d.DepartmentName, 
    d.Phone
FROM DEPARTMENT d
JOIN SHIFT s ON d.DepartmentID = s.DepartmentID;

-- 6ב. שאילתות כפולות - צורה ב' (בעזרת EXISTS): אותה תוצאה עם תת-שאילתא מותנית
SELECT 
    d.DepartmentID, 
    d.DepartmentName, 
    d.Phone
FROM DEPARTMENT d
WHERE EXISTS (
    SELECT 1 
    FROM SHIFT s 
    WHERE s.DepartmentID = d.DepartmentID
);

-- 7א. שאילתות כפולות - צורה א' (בעזרת GROUP BY וקיבוץ): סיכום מספר העובדים בכל מחלקה
SELECT 
    d.DepartmentName, 
    COUNT(e.EmployeeID) AS EmployeeCount
FROM DEPARTMENT d
LEFT JOIN EMPLOYEE e ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentID, d.DepartmentName;

-- 7ב. שאילתות כפולות - צורה ב' (בעזרת Subquery מתוך טבלה נגזרת - Derived Table):
SELECT 
    dept_summary.DepartmentName, 
    dept_summary.EmpCount AS EmployeeCount
FROM (
    SELECT 
        d.DepartmentName, 
        COUNT(e.EmployeeID) AS EmpCount
    FROM DEPARTMENT d
    LEFT JOIN EMPLOYEE e ON d.DepartmentID = e.DepartmentID
    GROUP BY d.DepartmentID, d.DepartmentName
) AS dept_summary;

-- 8א. שאילתות כפולות - צורה א' (בעזרת JOIN מרובה): קורסים שבהם עובדים קיבלו ציון עובר (מעל 80)
SELECT 
    e.FirstName, 
    e.LastName, 
    tc.CourseName, 
    et.Grade
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
JOIN TRAININGCOURSE tc ON et.CourseID = tc.CourseID
WHERE et.Grade > 80;

-- 8ב. שאילתות כפולות - צורה ב' (בעזרת מסנן בתוך ה-WHERE עם Subquery מקונן):
SELECT 
    e.FirstName, 
    e.LastName, 
    (SELECT tc.CourseName FROM TRAININGCOURSE tc WHERE tc.CourseID = et.CourseID) AS CourseName, 
    et.Grade
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
WHERE et.Grade > 80;