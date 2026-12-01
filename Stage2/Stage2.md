
-- -------------------------------------------------------------------------
-- 1. מסך ניהול עובדים ופרטים אישיים
-- README Description:
-- * **שאילתה 1 (ניהול עובדים):** שולפת את הפרטים האישיים של העובדים בשילוב עם שם המחלקה ותואר התפקיד שלהם, ומציגה תמונת מצב מפורטת לצורך מסך הניהול (ללא מזהים בלבד, אלא עם נתונים מפורשים).
-- -------------------------------------------------------------------------
SELECT 
    e.FirstName, 
    e.LastName, 
    d.DepartmentName, 
    r.RoleName, 
    e.Status
FROM EMPLOYEE e
JOIN DEPARTMENT d ON e.DepartmentID = d.DepartmentID
JOIN ROLE r ON e.RoleID = r.RoleID
ORDER BY e.LastName, e.FirstName;

-- -------------------------------------------------------------------------
-- 2. מסך שיבוץ ולוח זמנים מחלקתי
-- README Description:
-- * **שאילתה 2 (לוח זמנים ושיבוצים):** מציגה את המשמרות המחלקתיות תוך כדי פירוק מתקדם של תאריך המשמרת לשנה, חודש ויום נפרדים, וממוינת מהחדש ישן.
-- -------------------------------------------------------------------------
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

-- -------------------------------------------------------------------------
-- 3. מסך מעקב הכשרות וקורסים לעובד
-- README Description:
-- * **שאילתה 3 (מעקב הכשרות):** עוקבת אחר הקורסים המקצועיים שעברו העובדים, כולל שם הספק, תאריך השלמת הקורס והציון הסופי שהתקבל.
-- -------------------------------------------------------------------------
SELECT 
    e.FirstName, 
    e.LastName, 
    tc.CourseName, 
    tc.Provider, 
    et.Grade, 
    et.CompletionDate
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
JOIN TRAININGCOURSE tc ON et.CourseID = tc.CourseID
ORDER BY et.CompletionDate DESC;

-- -------------------------------------------------------------------------
-- 4. מסך שכר ותגמולים היסטורי
-- README Description:
-- * **שאילתה 4 (היסטוריית שכר):** מציגה את נתוני השכר ההיסטוריים (ברוטו ונטו) של העובדים עבור תקופות השכר השונות במערכת.
-- -------------------------------------------------------------------------
SELECT 
    e.FirstName, 
    e.LastName, 
    p.PayPeriodStart, 
    p.PayPeriodEnd, 
    p.GrossSalary, 
    p.NetSalary
FROM EMPLOYEE e
JOIN PAYROLL p ON e.EmployeeID = p.EmployeeID
ORDER BY p.PayPeriodStart DESC;

-- =========================================================================
-- PAIRWISE EQUIVALENT QUERIES (Queries 5-8: Form A vs Form B)
-- Note: Queries 5a & 5b, 6a & 6b, 7a & 7b, 8a & 8b return identical results.
-- =========================================================================

-- -------------------------------------------------------------------------
-- 5א / 5ב. איתור עובדים שביצעו לפחות משמרת אחת
-- * מחזירות תוצאות זהות לחלוטין!
-- README Description:
-- * **שאילתות 5א ו-5b:** מאתרות את כל העובדים ששובצו וביצעו לפחות משמרת אחת במערכת. נבחנו בשתי גישות שונות (מימוש באמצעות JOIN מול שימוש ב-IN Subquery) להשוואת מבנה וביצועים.
-- -------------------------------------------------------------------------

-- Query 5a (JOIN version)
SELECT DISTINCT 
    e.EmployeeID, 
    e.FirstName, 
    e.LastName
FROM EMPLOYEE e
JOIN EMPLOYEESHIFT es ON e.EmployeeID = es.EmployeeID
ORDER BY e.EmployeeID;

-- Query 5b (Subquery version - Equivalent to 5a)
SELECT 
    e.EmployeeID, 
    e.FirstName, 
    e.LastName
FROM EMPLOYEE e
WHERE e.EmployeeID IN (
    SELECT es.EmployeeID 
    FROM EMPLOYEESHIFT es
)
ORDER BY e.EmployeeID;


-- -------------------------------------------------------------------------
-- 6א / 6b. הצגת מחלקות שיש להן משמרות פעילות
-- * מחזירות תוצאות זהות לחלוטין!
-- README Description:
-- * **שאילתות 6a ו-6b:** מציגות את המחלקות שקיימות להן משמרות פעילות במערכת, באמצעות השוואה בין מבנה JOIN מול בדיקת קיום תנאי בשיטת EXISTS.
-- -------------------------------------------------------------------------

-- Query 6a (JOIN version)
SELECT DISTINCT 
    d.DepartmentID, 
    d.DepartmentName, 
    d.Phone
FROM DEPARTMENT d
JOIN SHIFT s ON d.DepartmentID = s.DepartmentID
ORDER BY d.DepartmentID;

-- Query 6b (EXISTS version - Equivalent to 6a)
SELECT 
    d.DepartmentID, 
    d.DepartmentName, 
    d.Phone
FROM DEPARTMENT d
WHERE EXISTS (
    SELECT 1 
    FROM SHIFT s 
    WHERE s.DepartmentID = d.DepartmentID
)
ORDER BY d.DepartmentID;


-- -------------------------------------------------------------------------
-- 7א / 7b. סיכום מספר העובדים בכל מחלקה
-- * מחזירות תוצאות זהות לחלוטין!
-- README Description:
-- * **שאילתות 7a ו-7b:** מסכמות את סגן העובדים המשויכים לכל מחלקה (כולל מחלקות ריקות), מוצגות באמצעות GROUP BY ישיר מול שימוש בטבלה נגזרת (Derived Table).
-- -------------------------------------------------------------------------

-- Query 7a (GROUP BY version)
SELECT 
    d.DepartmentName, 
    COUNT(e.EmployeeID) AS EmployeeCount
FROM DEPARTMENT d
LEFT JOIN EMPLOYEE e ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentID, d.DepartmentName
ORDER BY EmployeeCount DESC;

-- Query 7b (Derived Table version - Equivalent to 7a)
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
) AS dept_summary
ORDER BY EmployeeCount DESC;


-- -------------------------------------------------------------------------
-- 8א / 8b. קורסים שבהם עובדים קיבלו ציון עובר מעל 80
-- * מחזירות תוצאות זהות לחלוטין!
-- README Description:
-- * **שאילתות 8a ו-8b:** שולפות את נתוני ההכשרות שבהם עובדים הגיעו לציון גבוה מ-80, באמצעות השוואה בין ריבוי JOIN-ים לבין תת-שאילתא סקלרית (Scalar Subquery) בתוך שורת ה-SELECT.
-- -------------------------------------------------------------------------

-- Query 8a (Multi-JOIN version)
SELECT 
    e.FirstName, 
    e.LastName, 
    tc.CourseName, 
    et.Grade
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
JOIN TRAININGCOURSE tc ON et.CourseID = tc.CourseID
WHERE et.Grade > 80
ORDER BY et.Grade DESC;

-- Query 8b (Nested Subquery version - Equivalent to 8a)
SELECT 
    e.FirstName, 
    e.LastName, 
    (SELECT tc.CourseName FROM TRAININGCOURSE tc WHERE tc.CourseID = et.CourseID) AS CourseName, 
    et.Grade
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
WHERE et.Grade > 80
ORDER BY et.Grade DESC;